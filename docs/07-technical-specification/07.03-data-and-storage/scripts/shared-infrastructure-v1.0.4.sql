-- Shared infrastructure DDL v1.0.4 in scope of 06.06.06; local per authoritative service/storage scope.
-- 06.04.13: source and recipient recovery generations, per-address obligations, durable receipts.
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE infra.outbox_event (
    event_id uuid NOT NULL,
    event_type text NOT NULL,
    schema_version integer NOT NULL,
    occurred_at timestamptz NOT NULL,
    producer_service_id text NOT NULL,
    actor_subject text,
    organization_id uuid,
    tenant_id uuid,
    service_scope text NOT NULL CHECK (length(btrim(service_scope))>0),
    source_recovery_generation bigint NOT NULL CHECK (source_recovery_generation>=1),
    subject_change_id uuid,
    payload_digest text NOT NULL CHECK (payload_digest ~ '^[0-9a-f]{64}$'),
    routing_state text NOT NULL DEFAULT 'UNRESOLVED' CHECK (routing_state IN ('UNRESOLVED','RESOLVED')),
    aggregate_type text NOT NULL,
    aggregate_id uuid NOT NULL,
    aggregate_version bigint NOT NULL,
    operation_id uuid NOT NULL,
    correlation_id uuid NOT NULL,
    causation_id uuid,
    payload jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT pk_outbox_event PRIMARY KEY (event_id),
    CONSTRAINT ck_outbox_event_schema_version CHECK (schema_version >= 1),
    CONSTRAINT ck_outbox_event_aggregate_version CHECK (aggregate_version >= 1),
    CONSTRAINT ck_outbox_event_payload_object CHECK (jsonb_typeof(payload) = 'object')
);

-- Delivery state is tracked per exact recipient service + storage scope; no shared runtime tables.
CREATE TABLE infra.outbox_delivery (
    event_id uuid NOT NULL,
    recipient_service_id text NOT NULL,
    recipient_storage_scope text NOT NULL CHECK (length(btrim(recipient_storage_scope))>0),
    recipient_recovery_generation bigint NOT NULL CHECK (recipient_recovery_generation>=1),
    claim_token uuid,
    claim_source_generation bigint CHECK(claim_source_generation>=1),
    receipt jsonb CHECK(jsonb_typeof(receipt)='object'),
    recovery_evidence_id uuid,
    delivery_status text NOT NULL DEFAULT 'PENDING',
    attempt_count integer NOT NULL DEFAULT 0,
    next_attempt_at timestamptz NOT NULL DEFAULT now(),
    claimed_by text,
    claim_until timestamptz,
    last_attempt_at timestamptz,
    delivered_at timestamptz,
    quarantined_at timestamptz,
    last_error_code text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT pk_outbox_delivery PRIMARY KEY (event_id, recipient_service_id, recipient_storage_scope),
    CONSTRAINT fk_outbox_delivery_event FOREIGN KEY (event_id)
        REFERENCES infra.outbox_event (event_id) ON DELETE RESTRICT,
    CONSTRAINT ck_outbox_delivery_status
        CHECK (delivery_status IN ('PENDING', 'CLAIMED', 'DELIVERED', 'QUARANTINED')),
    CONSTRAINT ck_outbox_delivery_attempt_count CHECK (attempt_count >= 0),
    CONSTRAINT ck_outbox_delivery_claim CHECK (
        (delivery_status = 'CLAIMED' AND claimed_by IS NOT NULL AND claim_until IS NOT NULL AND claim_token IS NOT NULL AND claim_source_generation IS NOT NULL)
        OR
        (delivery_status <> 'CLAIMED' AND claimed_by IS NULL AND claim_until IS NULL AND claim_token IS NULL AND claim_source_generation IS NULL)
    ),
    CONSTRAINT ck_outbox_delivery_delivered_at
        CHECK ((delivery_status = 'DELIVERED') = (delivered_at IS NOT NULL) AND (delivery_status = 'DELIVERED') = (receipt IS NOT NULL)),
    CONSTRAINT ck_outbox_delivery_quarantined_at
        CHECK ((delivery_status = 'QUARANTINED') = (quarantined_at IS NOT NULL))
);

CREATE INDEX ix_outbox_delivery_status_next_attempt_at
    ON infra.outbox_delivery (delivery_status, next_attempt_at);
CREATE INDEX ix_outbox_delivery_claim_until
    ON infra.outbox_delivery (claim_until)
    WHERE delivery_status = 'CLAIMED';

-- Inbox receipt is committed atomically with the consumer's local business effect.
CREATE TABLE infra.inbox_event (
    event_id uuid NOT NULL,
    event_type text NOT NULL,
    schema_version integer NOT NULL,
    producer_service_id text NOT NULL,
    source_storage_scope text NOT NULL CHECK(length(btrim(source_storage_scope))>0),
    recipient_storage_scope text NOT NULL CHECK(length(btrim(recipient_storage_scope))>0),
    source_recovery_generation bigint NOT NULL CHECK(source_recovery_generation>=1),
    recipient_recovery_generation bigint NOT NULL CHECK(recipient_recovery_generation>=1),
    payload_digest text NOT NULL CHECK(payload_digest ~ '^[0-9a-f]{64}$'),
    disposition text NOT NULL CHECK(disposition IN ('APPLIED','NO_EFFECT')),
    receipt_id uuid NOT NULL UNIQUE,
    received_at timestamptz NOT NULL DEFAULT now(),
    processed_at timestamptz NOT NULL,
    operation_id uuid NOT NULL,
    correlation_id uuid NOT NULL,
    causation_id uuid,
    CONSTRAINT pk_inbox_event PRIMARY KEY (event_id),
    CONSTRAINT ck_inbox_event_schema_version CHECK (schema_version >= 1)
);

CREATE INDEX ix_inbox_event_received_at ON infra.inbox_event (received_at);

-- Idempotency scope is local to this service DB: confirmed initiator + operation + key.
-- Store only the minimum result needed to replay the original response.
CREATE TABLE infra.idempotency_record (
    idempotency_record_id uuid NOT NULL,
    initiator_type text NOT NULL,
    initiator_id text NOT NULL,
    operation_id text NOT NULL,
    idempotency_key text NOT NULL,
    request_fingerprint text NOT NULL,
    record_status text NOT NULL,
    response_status smallint,
    response_body jsonb,
    resource_id uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    expires_at timestamptz,
    CONSTRAINT pk_idempotency_record PRIMARY KEY (idempotency_record_id),
    CONSTRAINT ck_idempotency_record_initiator_type
        CHECK (initiator_type IN ('USER', 'SERVICE')),
    CONSTRAINT ck_idempotency_record_status
        CHECK (record_status IN ('IN_PROGRESS', 'COMPLETED')),
    CONSTRAINT ck_idempotency_record_completion CHECK (
        (record_status = 'IN_PROGRESS' AND completed_at IS NULL)
        OR
        (record_status = 'COMPLETED' AND completed_at IS NOT NULL AND response_status IS NOT NULL)
    ),
    CONSTRAINT uq_idempotency_record_scope
        UNIQUE (initiator_type, initiator_id, operation_id, idempotency_key)
);

CREATE INDEX ix_idempotency_record_expires_at
    ON infra.idempotency_record (expires_at)
    WHERE expires_at IS NOT NULL;
-- Source: event fields/digest immutable after commit; only routing_state can advance.
-- Source routing obligations frozen before first send; unresolved route remains durable and diagnosable.
-- Claim: compare token, current generation, row and exact receipt before marking delivered.
-- Recipient: unique event_id per physical DB, compare producer/scope/generation/digest on duplicate.
-- A no-effect disposition is a verified durable outcome, not an authorization failure or unknown.
-- Audit specialized submission uses the same local Inbox fields (payloadDigest of AuditEventSubmission,
-- receipt_id=audit_event_id, disposition=APPLIED), not a domain envelope or transport receipt.

-- Specialized AuditReceipt: source verifies the authenticated response before storing it.
-- Exact match uses the immutable source envelope and normalized AuditEventSubmission.
CREATE FUNCTION infra.audit_receipt_matches(p_event_id uuid,p_receipt jsonb)
RETURNS boolean LANGUAGE sql STABLE AS $$
 SELECT COALESCE((
  SELECT e.event_type='audit.event-submission.v1' AND e.schema_version=1
   AND jsonb_typeof(p_receipt)='object'
   AND p_receipt->'accepted'='true'::jsonb
   AND (p_receipt->>'receiptId') ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
   AND (p_receipt->>'acceptedAt') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-5][0-9](\.[0-9]{1,6})?Z$'
   AND p_receipt->'eventId'=to_jsonb(e.event_id)
   AND p_receipt->'producerServiceId'=to_jsonb(e.producer_service_id)
   AND p_receipt->'operationId'=to_jsonb(e.operation_id)
   AND p_receipt->'objectId'=to_jsonb(e.aggregate_id)
   AND p_receipt->'organizationId'=to_jsonb(e.organization_id)
   AND p_receipt->'sourceScope'=to_jsonb(e.service_scope)
   AND p_receipt->'recoveryGeneration'=to_jsonb(e.source_recovery_generation)
   AND p_receipt->'payloadDigest'=to_jsonb(e.payload_digest)
   AND e.payload->'eventId'=to_jsonb(e.event_id)
   AND e.payload->'operationId'=to_jsonb(e.operation_id)
   AND e.payload->'objectId'=to_jsonb(e.aggregate_id)
   AND e.payload->'organizationId'=to_jsonb(e.organization_id)
   AND e.payload->'sourceScope'=to_jsonb(e.service_scope)
   AND e.payload->'recoveryGeneration'=to_jsonb(e.source_recovery_generation)
   AND (p_receipt->'phase') IS NOT DISTINCT FROM (e.payload->'phase')
   AND (p_receipt->'requestDigest') IS NOT DISTINCT FROM (e.payload->'requestDigest')
   AND ((e.payload?'phase')=(e.payload?'requestDigest'))
   AND (NOT (e.payload?'phase') OR (e.payload->>'phase' IN ('PREPARATION','FINAL_OUTCOME') AND (e.payload->>'requestDigest') ~ '^[0-9a-f]{64}$'))
   AND (p_receipt - ARRAY['receiptId','eventId','accepted','acceptedAt','producerServiceId','operationId','objectId','organizationId','sourceScope','payloadDigest','recoveryGeneration','phase','requestDigest'])='{}'::jsonb
  FROM infra.outbox_event e WHERE e.event_id=p_event_id
 ),false);
$$;
CREATE FUNCTION infra.guard_audit_delivery_receipt() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NEW.recipient_service_id='independent-audit-service' AND NEW.delivery_status='DELIVERED'
    AND NOT infra.audit_receipt_matches(NEW.event_id,NEW.receipt) THEN
  RAISE EXCEPTION 'AuditReceipt does not match durable source context' USING ERRCODE='23514';
 END IF;
 IF TG_OP='UPDATE' AND OLD.recipient_service_id='independent-audit-service' AND OLD.delivery_status='DELIVERED'
    AND (NEW.event_id,NEW.recipient_service_id,NEW.recipient_storage_scope,NEW.delivery_status,NEW.receipt)
       IS DISTINCT FROM (OLD.event_id,OLD.recipient_service_id,OLD.recipient_storage_scope,OLD.delivery_status,OLD.receipt) THEN
  RAISE EXCEPTION 'Accepted AuditReceipt cannot be replaced or reset' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER guard_audit_delivery_receipt BEFORE INSERT OR UPDATE ON infra.outbox_delivery
 FOR EACH ROW EXECUTE FUNCTION infra.guard_audit_delivery_receipt();
-- Call under the owner's local transition lock; exact receipt id is the operation's stored expectation.
CREATE FUNCTION infra.confirmed_audit_ack(p_event_id uuid,p_operation_id uuid,p_producer text,p_receipt_id uuid)
RETURNS boolean LANGUAGE sql STABLE AS $$
 SELECT EXISTS(
  SELECT 1 FROM infra.outbox_event e JOIN infra.outbox_delivery d USING(event_id)
  WHERE e.event_id=p_event_id AND e.operation_id=p_operation_id AND e.producer_service_id=p_producer
   AND d.recipient_service_id='independent-audit-service' AND d.delivery_status='DELIVERED'
   AND d.receipt->'receiptId'=to_jsonb(p_receipt_id)
   AND infra.audit_receipt_matches(e.event_id,d.receipt)
 );
$$;

-- 06.05.11: immutable history, exact address binding, conditional worker completion.
-- Local evidence is persisted only after authenticated Recovery Authority verification;
-- it is not a substitute for current admission/fencing or a cross-DB FK.
ALTER TABLE infra.outbox_delivery ADD COLUMN original_recipient_recovery_generation bigint CHECK(original_recipient_recovery_generation>=1);
ALTER TABLE infra.outbox_delivery ALTER COLUMN original_recipient_recovery_generation SET NOT NULL;
CREATE TABLE infra.delivery_recovery_binding (
 evidence_id uuid PRIMARY KEY,
 incident_id uuid NOT NULL,
 manifest_digest text NOT NULL CHECK(manifest_digest ~ '^[0-9a-f]{64}$'),
 event_id uuid NOT NULL,
 recipient_service_id text NOT NULL,
 recipient_storage_scope text NOT NULL,
 payload_digest text NOT NULL CHECK(payload_digest ~ '^[0-9a-f]{64}$'),
 producer_service_id text NOT NULL,
 source_storage_scope text NOT NULL,
 source_recovery_generation bigint NOT NULL CHECK(source_recovery_generation>0),
 dispatch_source_generation bigint NOT NULL CHECK(dispatch_source_generation>=source_recovery_generation),
 original_recipient_generation bigint NOT NULL CHECK(original_recipient_generation>0),
 recipient_recovery_generation bigint NOT NULL CHECK(recipient_recovery_generation>=original_recipient_generation),
 decision text NOT NULL CHECK(decision IN ('REPLAY_ALLOWED','EFFECT_PRESERVED','UNKNOWN')),
 verified_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(event_id,recipient_service_id,recipient_storage_scope)
  REFERENCES infra.outbox_delivery(event_id,recipient_service_id,recipient_storage_scope) ON DELETE RESTRICT
);
CREATE TABLE infra.outbox_delivery_history (
 evidence_id uuid PRIMARY KEY REFERENCES infra.delivery_recovery_binding ON DELETE RESTRICT,
 event_id uuid NOT NULL,
 recipient_service_id text NOT NULL,
 recipient_storage_scope text NOT NULL,
 recipient_recovery_generation bigint NOT NULL,
 receipt jsonb NOT NULL CHECK(jsonb_typeof(receipt)='object'),
 delivered_at timestamptz NOT NULL,
 archived_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(event_id,recipient_service_id,recipient_storage_scope)
  REFERENCES infra.outbox_delivery(event_id,recipient_service_id,recipient_storage_scope) ON DELETE RESTRICT
);
CREATE FUNCTION infra.reject_history_mutation() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN RAISE EXCEPTION 'Immutable infrastructure history' USING ERRCODE='23514'; END $$;
CREATE TRIGGER guard_event_truncate BEFORE TRUNCATE ON infra.outbox_event FOR EACH STATEMENT EXECUTE FUNCTION infra.reject_history_mutation();
CREATE TRIGGER guard_delivery_truncate BEFORE TRUNCATE ON infra.outbox_delivery FOR EACH STATEMENT EXECUTE FUNCTION infra.reject_history_mutation();
CREATE TRIGGER guard_inbox_history BEFORE UPDATE OR DELETE OR TRUNCATE ON infra.inbox_event FOR EACH STATEMENT EXECUTE FUNCTION infra.reject_history_mutation();
CREATE TRIGGER guard_idempotency_truncate BEFORE TRUNCATE ON infra.idempotency_record FOR EACH STATEMENT EXECUTE FUNCTION infra.reject_history_mutation();
CREATE TRIGGER guard_recovery_binding_history BEFORE UPDATE OR DELETE OR TRUNCATE ON infra.delivery_recovery_binding FOR EACH STATEMENT EXECUTE FUNCTION infra.reject_history_mutation();
CREATE TRIGGER guard_delivery_history BEFORE UPDATE OR DELETE OR TRUNCATE ON infra.outbox_delivery_history FOR EACH STATEMENT EXECUTE FUNCTION infra.reject_history_mutation();

CREATE FUNCTION infra.guard_event_history() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Retain Outbox events' USING ERRCODE='23514'; END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.routing_state<>'UNRESOLVED' THEN RAISE EXCEPTION 'Resolve route after durable obligations' USING ERRCODE='23514'; END IF;
 ELSIF (to_jsonb(NEW)-'routing_state') IS DISTINCT FROM (to_jsonb(OLD)-'routing_state')
   OR (OLD.routing_state='RESOLVED' AND NEW.routing_state<>'RESOLVED') THEN
  RAISE EXCEPTION 'Immutable event or resolved route' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER guard_event_history BEFORE INSERT OR UPDATE OR DELETE ON infra.outbox_event FOR EACH ROW EXECUTE FUNCTION infra.guard_event_history();

CREATE FUNCTION infra.guard_idempotency_history() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION 'No automatic idempotency cleanup in prototype' USING ERRCODE='23514'; END IF;
 IF OLD.record_status='COMPLETED' AND NEW IS DISTINCT FROM OLD THEN
  RAISE EXCEPTION 'Immutable completed idempotency result' USING ERRCODE='23514';
 END IF;
 IF (NEW.idempotency_record_id,NEW.initiator_type,NEW.initiator_id,NEW.operation_id,NEW.idempotency_key,NEW.request_fingerprint,NEW.created_at)
  IS DISTINCT FROM (OLD.idempotency_record_id,OLD.initiator_type,OLD.initiator_id,OLD.operation_id,OLD.idempotency_key,OLD.request_fingerprint,OLD.created_at) THEN
  RAISE EXCEPTION 'Immutable idempotency identity' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER guard_idempotency_history BEFORE UPDATE OR DELETE ON infra.idempotency_record FOR EACH ROW EXECUTE FUNCTION infra.guard_idempotency_history();

CREATE FUNCTION infra.guard_recovery_binding() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 PERFORM 1 FROM infra.outbox_delivery d JOIN infra.outbox_event e USING(event_id)
 WHERE d.event_id=NEW.event_id AND d.recipient_service_id=NEW.recipient_service_id AND d.recipient_storage_scope=NEW.recipient_storage_scope
 AND d.original_recipient_recovery_generation=NEW.original_recipient_generation
 AND e.payload_digest=NEW.payload_digest AND e.producer_service_id=NEW.producer_service_id
 AND e.service_scope=NEW.source_storage_scope AND e.source_recovery_generation=NEW.source_recovery_generation
 AND NEW.recipient_recovery_generation>=d.recipient_recovery_generation
 FOR UPDATE OF d;
 IF NOT FOUND THEN RAISE EXCEPTION 'Recovery evidence differs from original obligation' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER guard_recovery_binding BEFORE INSERT ON infra.delivery_recovery_binding FOR EACH ROW EXECUTE FUNCTION infra.guard_recovery_binding();

CREATE FUNCTION infra.delivery_receipt_matches(p_event_id uuid,p_recipient text,p_scope text,p_generation bigint,p_receipt jsonb)
RETURNS boolean LANGUAGE sql STABLE AS $$
 SELECT COALESCE((SELECT
  CASE WHEN e.event_type='audit.event-submission.v1' THEN
    p_recipient='independent-audit-service' AND infra.audit_receipt_matches(e.event_id,p_receipt)
  ELSE jsonb_typeof(p_receipt)='object'
    AND (p_receipt->>'receiptId') ~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    AND p_receipt->'eventId'=to_jsonb(e.event_id)
    AND p_receipt->'producerService'=to_jsonb(e.producer_service_id)
    AND p_receipt->'serviceScope'=to_jsonb(e.service_scope)
    AND p_receipt->'sourceRecoveryGeneration'=to_jsonb(e.source_recovery_generation)
    AND p_receipt->'recipientServiceId'=to_jsonb(p_recipient)
    AND p_receipt->'recipientStorageScope'=to_jsonb(p_scope)
    AND p_receipt->'recipientRecoveryGeneration'=to_jsonb(p_generation)
    AND p_receipt->'payloadDigest'=to_jsonb(e.payload_digest)
    AND p_receipt->>'disposition' IN ('APPLIED','NO_EFFECT')
    AND (p_receipt->>'processedAt') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-5][0-9](\.[0-9]{1,6})?Z$'
    AND (p_receipt-ARRAY['receiptId','eventId','producerService','serviceScope','sourceRecoveryGeneration','recipientServiceId','recipientStorageScope','recipientRecoveryGeneration','payloadDigest','disposition','processedAt'])='{}'::jsonb
  END FROM infra.outbox_event e WHERE e.event_id=p_event_id),false);
$$;
CREATE FUNCTION infra.guard_delivery_transition() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE route text; source_gen bigint; src_type text; b infra.delivery_recovery_binding%ROWTYPE; historical_gen bigint;
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Retain delivery obligations' USING ERRCODE='23514'; END IF;
 IF TG_OP='INSERT' THEN
  SELECT routing_state INTO route FROM infra.outbox_event WHERE event_id=NEW.event_id FOR UPDATE;
  IF route IS DISTINCT FROM 'UNRESOLVED' OR NEW.delivery_status<>'PENDING' OR NEW.attempt_count<>0 OR NEW.recovery_evidence_id IS NOT NULL THEN
   RAISE EXCEPTION 'Obligations are created before route freeze and in PENDING' USING ERRCODE='23514';
  END IF;
  IF NEW.original_recipient_recovery_generation IS NOT NULL AND NEW.original_recipient_recovery_generation<>NEW.recipient_recovery_generation THEN
   RAISE EXCEPTION 'Initial recipient generation mismatch' USING ERRCODE='23514';
  END IF;
  NEW.original_recipient_recovery_generation:=NEW.recipient_recovery_generation;
  RETURN NEW;
 END IF;
 IF (NEW.event_id,NEW.recipient_service_id,NEW.recipient_storage_scope,NEW.original_recipient_recovery_generation,NEW.created_at)
 IS DISTINCT FROM (OLD.event_id,OLD.recipient_service_id,OLD.recipient_storage_scope,OLD.original_recipient_recovery_generation,OLD.created_at)
 OR NEW.attempt_count<OLD.attempt_count OR NEW.recipient_recovery_generation<OLD.recipient_recovery_generation THEN
  RAISE EXCEPTION 'Immutable obligation identity or decreasing generation' USING ERRCODE='23514';
 END IF;
 SELECT routing_state,source_recovery_generation,event_type INTO route,source_gen,src_type FROM infra.outbox_event WHERE event_id=NEW.event_id;
 IF NEW.recovery_evidence_id IS NOT NULL THEN
  SELECT * INTO b FROM infra.delivery_recovery_binding WHERE evidence_id=NEW.recovery_evidence_id
  AND event_id=NEW.event_id AND recipient_service_id=NEW.recipient_service_id AND recipient_storage_scope=NEW.recipient_storage_scope
  AND recipient_recovery_generation=NEW.recipient_recovery_generation;
  IF NOT FOUND THEN RAISE EXCEPTION 'Unbound recovery evidence' USING ERRCODE='23514'; END IF;
 END IF;
 IF (OLD.recovery_evidence_id IS NOT NULL AND NEW.recovery_evidence_id IS NULL)
 OR (OLD.delivery_status='CLAIMED' AND NEW.recovery_evidence_id IS DISTINCT FROM OLD.recovery_evidence_id) THEN
  RAISE EXCEPTION 'Recovery proof cannot disappear or change during claim' USING ERRCODE='23514';
 END IF;
 IF NEW.recipient_recovery_generation<>OLD.recipient_recovery_generation THEN
  IF b.evidence_id IS NULL OR b.decision NOT IN ('REPLAY_ALLOWED','EFFECT_PRESERVED') OR NEW.recovery_evidence_id IS NOT DISTINCT FROM OLD.recovery_evidence_id
     OR OLD.delivery_status='CLAIMED' THEN RAISE EXCEPTION 'Recipient generation change requires reconciled unclaimed obligation' USING ERRCODE='23514'; END IF;
 END IF;
 IF OLD.delivery_status='DELIVERED' THEN
  IF NEW IS NOT DISTINCT FROM OLD THEN RETURN NEW; END IF;
  IF b.evidence_id IS NULL OR NEW.recovery_evidence_id IS NOT DISTINCT FROM OLD.recovery_evidence_id THEN
   RAISE EXCEPTION 'Delivered evidence cannot be overwritten' USING ERRCODE='23514';
  END IF;
  IF b.decision='EFFECT_PRESERVED' AND NEW.delivery_status='DELIVERED' AND NEW.receipt=OLD.receipt AND NEW.delivered_at=OLD.delivered_at THEN RETURN NEW; END IF;
  IF src_type='audit.event-submission.v1' THEN RAISE EXCEPTION 'Retain accepted AuditReceipt without replay' USING ERRCODE='23514'; END IF;
  IF b.decision='REPLAY_ALLOWED' AND NEW.delivery_status='PENDING' THEN
   INSERT INTO infra.outbox_delivery_history(evidence_id,event_id,recipient_service_id,recipient_storage_scope,recipient_recovery_generation,receipt,delivered_at)
   VALUES(b.evidence_id,OLD.event_id,OLD.recipient_service_id,OLD.recipient_storage_scope,OLD.recipient_recovery_generation,OLD.receipt,OLD.delivered_at);
   RETURN NEW;
  END IF;
  RAISE EXCEPTION 'Invalid recovery transition from DELIVERED' USING ERRCODE='23514';
 END IF;
 IF NEW.delivery_status='CLAIMED' THEN
  IF route<>'RESOLVED' OR NEW.claim_until<=clock_timestamp() OR NEW.attempt_count<>OLD.attempt_count+1
   OR (OLD.delivery_status='CLAIMED' AND (OLD.claim_until>clock_timestamp() OR NEW.claim_token=OLD.claim_token))
   OR OLD.delivery_status NOT IN ('PENDING','CLAIMED')
   OR (OLD.delivery_status='PENDING' AND OLD.next_attempt_at>clock_timestamp())
   OR (NEW.claim_source_generation<>source_gen AND (b.evidence_id IS NULL OR b.dispatch_source_generation<>NEW.claim_source_generation))
   OR (b.evidence_id IS NOT NULL AND (b.decision<>'REPLAY_ALLOWED' OR b.dispatch_source_generation<>NEW.claim_source_generation)) THEN
   RAISE EXCEPTION 'Invalid claim, frozen route, lease or generation' USING ERRCODE='23514';
  END IF;
 ELSIF NEW.delivery_status='DELIVERED' THEN
  -- A restored source may have lost its ACK while the recipient retained the effect.
  -- Only an authenticated EFFECT_PRESERVED binding permits recording the historical receipt without send.
  IF OLD.delivery_status IN ('PENDING','QUARANTINED') AND b.evidence_id IS NOT NULL
     AND b.decision='EFFECT_PRESERVED' AND NEW.recovery_evidence_id IS DISTINCT FROM OLD.recovery_evidence_id THEN
   IF src_type='audit.event-submission.v1' THEN
    historical_gen:=NEW.recipient_recovery_generation;
   ELSE
    IF jsonb_typeof(NEW.receipt->'recipientRecoveryGeneration') IS DISTINCT FROM 'number'
      OR COALESCE(NEW.receipt->>'recipientRecoveryGeneration','') !~ '^[1-9][0-9]*$' THEN
     RAISE EXCEPTION 'Invalid historical receipt generation' USING ERRCODE='23514';
    END IF;
    IF (NEW.receipt->>'recipientRecoveryGeneration')::numeric NOT BETWEEN OLD.original_recipient_recovery_generation AND NEW.recipient_recovery_generation THEN
     RAISE EXCEPTION 'Historical receipt outside obligation generation' USING ERRCODE='23514';
    END IF;
    historical_gen:=(NEW.receipt->>'recipientRecoveryGeneration')::bigint;
   END IF;
   IF NOT infra.delivery_receipt_matches(NEW.event_id,NEW.recipient_service_id,NEW.recipient_storage_scope,historical_gen,NEW.receipt) THEN
    RAISE EXCEPTION 'Preserved receipt does not match obligation' USING ERRCODE='23514';
   END IF;
   RETURN NEW;
  END IF;
  IF OLD.delivery_status<>'CLAIMED' OR OLD.claim_until<=clock_timestamp()
     OR NOT infra.delivery_receipt_matches(NEW.event_id,NEW.recipient_service_id,NEW.recipient_storage_scope,NEW.recipient_recovery_generation,NEW.receipt) THEN
   RAISE EXCEPTION 'Delivery requires live claim and exact receipt' USING ERRCODE='23514';
  END IF;
 ELSIF OLD.delivery_status='QUARANTINED' AND NEW.delivery_status='PENDING' THEN
  -- Owner verifies and records the reason before conditional requeue; not a new event.
  IF NEW.last_error_code IS NULL OR (b.evidence_id IS NOT NULL AND b.decision<>'REPLAY_ALLOWED') THEN
   RAISE EXCEPTION 'Quarantine replay requires documented reason and known outcome' USING ERRCODE='23514';
  END IF;
 ELSIF NOT ((OLD.delivery_status='PENDING' AND NEW.delivery_status IN ('PENDING','QUARANTINED'))
   OR (OLD.delivery_status='CLAIMED' AND NEW.delivery_status IN ('PENDING','QUARANTINED'))
   OR (OLD.delivery_status='QUARANTINED' AND NEW.delivery_status='QUARANTINED')) THEN
  RAISE EXCEPTION 'Invalid delivery transition' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER guard_delivery_transition BEFORE INSERT OR UPDATE OR DELETE ON infra.outbox_delivery FOR EACH ROW EXECUTE FUNCTION infra.guard_delivery_transition();

-- Worker calls after verifying current source/recipient fences and authenticated receipt.
-- No success for stale token, generation, expired lease or already completed claim.
CREATE FUNCTION infra.complete_delivery(p_event uuid,p_recipient text,p_scope text,p_token uuid,p_dispatch_generation bigint,p_recipient_generation bigint,p_receipt jsonb)
RETURNS boolean LANGUAGE plpgsql AS $$
BEGIN
 UPDATE infra.outbox_delivery SET delivery_status='DELIVERED',delivered_at=clock_timestamp(),receipt=p_receipt,
  claim_token=NULL,claim_source_generation=NULL,claimed_by=NULL,claim_until=NULL,updated_at=clock_timestamp()
 WHERE event_id=p_event AND recipient_service_id=p_recipient AND recipient_storage_scope=p_scope
   AND delivery_status='CLAIMED' AND claim_token=p_token AND claim_source_generation=p_dispatch_generation
   AND recipient_recovery_generation=p_recipient_generation AND claim_until>clock_timestamp();
 RETURN FOUND;
END $$;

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
