-- Upgrade v1.0.3 -> v1.0.4, additive; execute by Service Migrator as Owner only after external admission has been closed and old writers fenced.
-- No scope, generation or OPEN state is invented. Existing outbox, inbox, receipt, history and idempotency rows stay unchanged.
-- Apply explicit Runtime profile with infra.configure_delivery_runtime before granting CONNECT; install verified local fence CLOSED, then OPEN only with Authority authorization.
BEGIN;

-- v1.0.4: local admission barrier and protected delivery entry points.
-- Provisioner/Migrator install scope and generation only after authoritative verification.
-- A missing record, CLOSED state or generation mismatch is a denial.
CREATE TABLE infra.local_write_fence (
 storage_scope text PRIMARY KEY CHECK (length(btrim(storage_scope))>0),
 recovery_generation bigint NOT NULL CHECK (recovery_generation>=1),
 admission_state text NOT NULL DEFAULT 'CLOSED' CHECK (admission_state IN ('OPEN','CLOSED')),
 recovery_incident_id uuid,
 manifest_digest text CHECK (manifest_digest ~ '^[0-9a-f]{64}$'),
 CHECK (manifest_digest IS NULL OR recovery_incident_id IS NOT NULL),
 CHECK (admission_state='CLOSED' OR recovery_incident_id IS NULL OR manifest_digest IS NOT NULL)
);
-- Scope and generation are trusted configuration, never supplied by the end user.
-- Call inside the SAME transaction as the protected data access/effect.
-- Shared row lock conflicts with the trusted owner's closing/update transaction.
CREATE FUNCTION infra.lock_local_write_fence(p_scope text,p_generation bigint)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 PERFORM 1 FROM infra.local_write_fence
 WHERE storage_scope=p_scope AND recovery_generation=p_generation AND admission_state='OPEN' FOR SHARE;
 RETURN FOUND;
END $$;

-- No generation is allocated here. Only the trusted owner may install/open from verified Authority evidence.
-- Opening a restored copy solely because its persisted row says OPEN is prohibited.
CREATE FUNCTION infra.set_local_write_fence(p_scope text,p_generation bigint,p_state text,p_incident uuid,p_manifest text)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF p_scope IS NULL OR p_generation IS NULL OR p_generation<1 OR p_state IS NULL OR p_state NOT IN ('OPEN','CLOSED') THEN
  RAISE EXCEPTION 'Invalid local fence' USING ERRCODE='23514';
 END IF;
 INSERT INTO infra.local_write_fence AS f(storage_scope,recovery_generation,admission_state,recovery_incident_id,manifest_digest)
 VALUES(p_scope,p_generation,p_state,p_incident,p_manifest)
 ON CONFLICT(storage_scope) DO UPDATE SET recovery_generation=EXCLUDED.recovery_generation,
 admission_state=EXCLUDED.admission_state,recovery_incident_id=EXCLUDED.recovery_incident_id,manifest_digest=EXCLUDED.manifest_digest
 WHERE EXCLUDED.recovery_generation>=f.recovery_generation
 AND (f.recovery_incident_id IS NULL OR EXCLUDED.recovery_incident_id IS NOT NULL)
 AND (EXCLUDED.recovery_generation=f.recovery_generation OR
      (f.admission_state='CLOSED' AND EXCLUDED.admission_state='CLOSED'));
 IF NOT FOUND THEN RAISE EXCEPTION 'Fence generation regression or change while open' USING ERRCODE='23514'; END IF;
END $$;

-- Validate the local gate for the immutable event scope before acquiring the delivery row.
CREATE FUNCTION infra.delivery_fence_open(p_event uuid,p_generation bigint)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE v_scope text;
BEGIN
 SELECT service_scope INTO v_scope FROM infra.outbox_event WHERE event_id=p_event;
 IF NOT FOUND THEN RETURN false; END IF;
 RETURN infra.lock_local_write_fence(v_scope,p_generation);
END $$;

-- Claim one exact due obligation. Caller chooses candidates using bounded due-row scans.
-- Recovery generation and remote recipient admission are verified against Authority before the call/send.
CREATE FUNCTION infra.claim_delivery(p_event uuid,p_recipient text,p_scope text,p_dispatch_generation bigint,
 p_recipient_generation bigint,p_worker text,p_lease interval)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE v_token uuid:=gen_random_uuid();
BEGIN
 IF p_worker IS NULL OR length(btrim(p_worker))=0 OR p_lease IS NULL OR p_lease<=interval '0' THEN
  RAISE EXCEPTION 'Invalid claim parameters' USING ERRCODE='23514';
 END IF;
 IF NOT infra.delivery_fence_open(p_event,p_dispatch_generation) THEN RETURN NULL; END IF;
 PERFORM 1 FROM infra.outbox_delivery d
 WHERE d.event_id=p_event AND d.recipient_service_id=p_recipient AND d.recipient_storage_scope=p_scope
 AND d.recipient_recovery_generation=p_recipient_generation
 AND ((d.delivery_status='PENDING' AND d.next_attempt_at<=clock_timestamp()) OR
      (d.delivery_status='CLAIMED' AND d.claim_until<=clock_timestamp()))
 FOR UPDATE SKIP LOCKED;
 IF NOT FOUND THEN RETURN NULL; END IF;
 UPDATE infra.outbox_delivery SET delivery_status='CLAIMED',claim_token=v_token,
 claim_source_generation=p_dispatch_generation,claimed_by=p_worker,claim_until=clock_timestamp()+p_lease,
 attempt_count=attempt_count+1,last_attempt_at=clock_timestamp(),updated_at=clock_timestamp()
 WHERE event_id=p_event AND recipient_service_id=p_recipient AND recipient_storage_scope=p_scope;
 RETURN v_token;
END $$;

-- Same signature as v1.0.3. A current fence is also required now.
CREATE OR REPLACE FUNCTION infra.complete_delivery(p_event uuid,p_recipient text,p_scope text,p_token uuid,p_dispatch_generation bigint,p_recipient_generation bigint,p_receipt jsonb)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF NOT infra.delivery_fence_open(p_event,p_dispatch_generation) THEN RETURN false; END IF;
 UPDATE infra.outbox_delivery SET delivery_status='DELIVERED',delivered_at=clock_timestamp(),receipt=p_receipt,
  claim_token=NULL,claim_source_generation=NULL,claimed_by=NULL,claim_until=NULL,updated_at=clock_timestamp()
 WHERE event_id=p_event AND recipient_service_id=p_recipient AND recipient_storage_scope=p_scope
   AND delivery_status='CLAIMED' AND claim_token=p_token AND claim_source_generation=p_dispatch_generation
   AND recipient_recovery_generation=p_recipient_generation AND claim_until>clock_timestamp();
 RETURN FOUND;
END $$;

CREATE FUNCTION infra.retry_delivery(p_event uuid,p_recipient text,p_scope text,p_token uuid,p_dispatch_generation bigint,
 p_recipient_generation bigint,p_next_attempt timestamptz,p_error text)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF p_next_attempt IS NULL OR p_error IS NULL OR length(btrim(p_error))=0 THEN
  RAISE EXCEPTION 'Retry requires schedule and error code' USING ERRCODE='23514';
 END IF;
 IF NOT infra.delivery_fence_open(p_event,p_dispatch_generation) THEN RETURN false; END IF;
 UPDATE infra.outbox_delivery SET delivery_status='PENDING',next_attempt_at=p_next_attempt,last_error_code=p_error,
 claim_token=NULL,claim_source_generation=NULL,claimed_by=NULL,claim_until=NULL,updated_at=clock_timestamp()
 WHERE event_id=p_event AND recipient_service_id=p_recipient AND recipient_storage_scope=p_scope
 AND delivery_status='CLAIMED' AND claim_token=p_token AND claim_source_generation=p_dispatch_generation
 AND recipient_recovery_generation=p_recipient_generation AND claim_until>clock_timestamp();
 RETURN FOUND;
END $$;

CREATE FUNCTION infra.quarantine_delivery(p_event uuid,p_recipient text,p_scope text,p_token uuid,p_dispatch_generation bigint,
 p_recipient_generation bigint,p_error text)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF p_error IS NULL OR length(btrim(p_error))=0 THEN RAISE EXCEPTION 'Quarantine requires error code' USING ERRCODE='23514'; END IF;
 IF NOT infra.delivery_fence_open(p_event,p_dispatch_generation) THEN RETURN false; END IF;
 UPDATE infra.outbox_delivery SET delivery_status='QUARANTINED',quarantined_at=clock_timestamp(),last_error_code=p_error,
 claim_token=NULL,claim_source_generation=NULL,claimed_by=NULL,claim_until=NULL,updated_at=clock_timestamp()
 WHERE event_id=p_event AND recipient_service_id=p_recipient AND recipient_storage_scope=p_scope
 AND delivery_status='CLAIMED' AND claim_token=p_token AND claim_source_generation=p_dispatch_generation
 AND recipient_recovery_generation=p_recipient_generation AND claim_until>clock_timestamp();
 RETURN FOUND;
END $$;

-- Controlled owner-only requeue after verified reconciliation; no new event and no generation rewrite.
-- The documented reason is persisted; an unverified/UNKNOWN recovery binding cannot authorize replay.
CREATE FUNCTION infra.requeue_delivery(p_event uuid,p_recipient text,p_scope text,p_dispatch_generation bigint,
 p_recipient_generation bigint,p_attempt_count integer,p_reason text)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
BEGIN
 IF p_reason IS NULL OR length(btrim(p_reason))=0 THEN RAISE EXCEPTION 'Requeue requires reason' USING ERRCODE='23514'; END IF;
 IF NOT infra.delivery_fence_open(p_event,p_dispatch_generation) THEN RETURN false; END IF;
 UPDATE infra.outbox_delivery d SET delivery_status='PENDING',quarantined_at=NULL,next_attempt_at=clock_timestamp(),
 last_error_code=p_reason,updated_at=clock_timestamp()
 FROM infra.outbox_event e
 WHERE d.event_id=p_event AND e.event_id=d.event_id AND e.routing_state='RESOLVED'
 AND d.recipient_service_id=p_recipient AND d.recipient_storage_scope=p_scope
 AND d.delivery_status='QUARANTINED' AND d.recipient_recovery_generation=p_recipient_generation AND d.attempt_count=p_attempt_count
 AND ((d.recovery_evidence_id IS NULL AND e.source_recovery_generation=p_dispatch_generation)
      OR EXISTS(SELECT 1 FROM infra.delivery_recovery_binding b WHERE b.evidence_id=d.recovery_evidence_id
       AND b.decision='REPLAY_ALLOWED' AND b.dispatch_source_generation=p_dispatch_generation));
 RETURN FOUND;
END $$;

REVOKE ALL ON infra.local_write_fence FROM PUBLIC;
REVOKE ALL ON FUNCTION infra.lock_local_write_fence(text,bigint),infra.set_local_write_fence(text,bigint,text,uuid,text),
 infra.delivery_fence_open(uuid,bigint),infra.claim_delivery(uuid,text,text,bigint,bigint,text,interval),
 infra.complete_delivery(uuid,text,text,uuid,bigint,bigint,jsonb),infra.retry_delivery(uuid,text,text,uuid,bigint,bigint,timestamptz,text),
 infra.quarantine_delivery(uuid,text,text,uuid,bigint,bigint,text),infra.requeue_delivery(uuid,text,text,bigint,bigint,integer,text) FROM PUBLIC;
-- Owner executes this explicitly for the trusted service Runtime identity; no CREATEROLE and no owner membership.
-- Revoke prior broader grants (including column UPDATE) during upgrade. Inherited grant checks fail closed.
CREATE FUNCTION infra.configure_delivery_runtime(p_runtime name)
RETURNS void LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE cols text;
BEGIN
 IF p_runtime IS NULL OR NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname=p_runtime AND NOT rolsuper AND NOT rolcreaterole) THEN
  RAISE EXCEPTION 'Invalid Runtime identity' USING ERRCODE='23514';
 END IF;
 SELECT string_agg(quote_ident(attname),',') INTO cols FROM pg_attribute
 WHERE attrelid='infra.outbox_delivery'::regclass AND attnum>0 AND NOT attisdropped;
 EXECUTE format('REVOKE ALL ON infra.outbox_delivery,infra.local_write_fence,infra.delivery_recovery_binding,infra.outbox_delivery_history FROM %I',p_runtime);
 EXECUTE format('REVOKE UPDATE (%s), INSERT (%s), REFERENCES (%s), SELECT (%s) ON infra.outbox_delivery FROM %I',cols,cols,cols,cols,p_runtime);
 EXECUTE format('GRANT USAGE ON SCHEMA infra TO %I',p_runtime);
 EXECUTE format('GRANT SELECT ON infra.outbox_delivery TO %I',p_runtime);
 EXECUTE format('GRANT INSERT (event_id,recipient_service_id,recipient_storage_scope,recipient_recovery_generation) ON infra.outbox_delivery TO %I',p_runtime);
 EXECUTE format('GRANT EXECUTE ON FUNCTION infra.lock_local_write_fence(text,bigint),infra.claim_delivery(uuid,text,text,bigint,bigint,text,interval),infra.complete_delivery(uuid,text,text,uuid,bigint,bigint,jsonb),infra.retry_delivery(uuid,text,text,uuid,bigint,bigint,timestamptz,text),infra.quarantine_delivery(uuid,text,text,uuid,bigint,bigint,text) TO %I',p_runtime);
 EXECUTE format('REVOKE EXECUTE ON FUNCTION infra.set_local_write_fence(text,bigint,text,uuid,text),infra.requeue_delivery(uuid,text,text,bigint,bigint,integer,text),infra.delivery_fence_open(uuid,bigint),infra.configure_delivery_runtime(name) FROM %I',p_runtime);
 IF has_any_column_privilege(p_runtime,'infra.outbox_delivery','UPDATE') OR has_table_privilege(p_runtime,'infra.outbox_delivery','DELETE,TRUNCATE')
 OR has_any_column_privilege(p_runtime,'infra.local_write_fence','INSERT,UPDATE') OR has_table_privilege(p_runtime,'infra.local_write_fence','DELETE,TRUNCATE')
 OR has_any_column_privilege(p_runtime,'infra.delivery_recovery_binding','INSERT,UPDATE') OR has_table_privilege(p_runtime,'infra.delivery_recovery_binding','DELETE,TRUNCATE')
 OR has_any_column_privilege(p_runtime,'infra.outbox_delivery_history','INSERT,UPDATE') OR has_table_privilege(p_runtime,'infra.outbox_delivery_history','DELETE,TRUNCATE')
 OR has_function_privilege(p_runtime,'infra.set_local_write_fence(text,bigint,text,uuid,text)','EXECUTE')
 OR has_function_privilege(p_runtime,'infra.requeue_delivery(uuid,text,text,bigint,bigint,integer,text)','EXECUTE')
 OR has_function_privilege(p_runtime,'infra.configure_delivery_runtime(name)','EXECUTE') THEN
  RAISE EXCEPTION 'Runtime still has inherited or direct protected privileges' USING ERRCODE='23514';
 END IF;
END $$;
REVOKE ALL ON FUNCTION infra.configure_delivery_runtime(name) FROM PUBLIC;

COMMIT;
