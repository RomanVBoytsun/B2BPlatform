-- Recovery Control DB only: outside replaced B3 set. Draft, not live fencing or deployment.
CREATE SCHEMA IF NOT EXISTS app;
CREATE TABLE app.recovery_authority (
 singleton boolean PRIMARY KEY CHECK(singleton),
 generation bigint NOT NULL CHECK(generation>0),
 updated_at timestamptz NOT NULL DEFAULT now()
);
-- No automatic initial value: provision only through trusted installation/authority reconciliation.
CREATE TABLE app.recovery_incident (
 incident_id uuid PRIMARY KEY,
 scope_type text NOT NULL CHECK(scope_type IN ('PLACEMENT','TENANT','PLATFORM')),
 target_id uuid,
 generation bigint UNIQUE CHECK(generation>0),
 state text NOT NULL CHECK(state IN ('CLOSING','QUARANTINED','AUTHORIZED','RESUMED')),
 manifest_digest text CHECK(manifest_digest ~ '^[0-9a-f]{64}$'),
 version bigint NOT NULL CHECK(version>0),
 operator_id uuid NOT NULL,
 operator_organization_id uuid NOT NULL,
 correlation_id uuid NOT NULL,
 created_at timestamptz NOT NULL DEFAULT now(),
 CHECK ((scope_type='PLATFORM')=(target_id IS NULL)),
 CHECK (state NOT IN ('AUTHORIZED','RESUMED') OR (generation IS NOT NULL AND manifest_digest IS NOT NULL))
);
CREATE TABLE app.recovery_scope_member (
 incident_id uuid NOT NULL REFERENCES app.recovery_incident ON DELETE RESTRICT,
 placement_id uuid NOT NULL,
 owner_service_id text NOT NULL CHECK(length(btrim(owner_service_id))>0),
 PRIMARY KEY(incident_id,placement_id),
 UNIQUE(incident_id,placement_id,owner_service_id)
);
-- Persist the current per-placement fence separately from the replaceable data.
CREATE TABLE app.recovery_scope_fence (
 placement_id uuid PRIMARY KEY,
 generation bigint NOT NULL CHECK(generation>0),
 incident_id uuid REFERENCES app.recovery_incident ON DELETE RESTRICT,
 admission_closed boolean NOT NULL,
 updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(incident_id,placement_id) REFERENCES app.recovery_scope_member(incident_id,placement_id) ON DELETE RESTRICT
);
CREATE TABLE app.recovery_evidence (
 evidence_id uuid PRIMARY KEY,
 incident_id uuid NOT NULL REFERENCES app.recovery_incident ON DELETE RESTRICT,
 generation bigint CHECK(generation>0),
 gate text NOT NULL CHECK(gate IN ('ADMISSION_CLOSED','OLD_WRITERS_FENCED','UNKNOWN_COMMITS_RECONCILED','GENERATION_ALLOCATED','RESTORE_ISOLATED','AUDIT_RECONCILED','HISTORY_RECONCILED','OUTBOX_INBOX_RECONCILED','OWNERS_READY','LOCAL_GENERATION_INSTALLED')),
 owner_service_id text NOT NULL,
 placement_id uuid,
 digest text NOT NULL CHECK(digest ~ '^[0-9a-f]{64}$'),
 verified_at timestamptz NOT NULL,
 CHECK (generation IS NOT NULL OR gate IN ('ADMISSION_CLOSED','OLD_WRITERS_FENCED','UNKNOWN_COMMITS_RECONCILED')),
 CHECK ((gate='GENERATION_ALLOCATED')=(placement_id IS NULL)),
 FOREIGN KEY(incident_id,placement_id,owner_service_id) REFERENCES app.recovery_scope_member(incident_id,placement_id,owner_service_id) ON DELETE RESTRICT,
 UNIQUE(evidence_id,incident_id)
);
CREATE TABLE app.recovery_evidence_generation_binding (
 evidence_id uuid PRIMARY KEY,
 incident_id uuid NOT NULL,
 generation bigint NOT NULL CHECK(generation>0),
 FOREIGN KEY(evidence_id,incident_id) REFERENCES app.recovery_evidence(evidence_id,incident_id) ON DELETE RESTRICT
);
CREATE TABLE app.recovery_resume_authorization (
 incident_id uuid PRIMARY KEY REFERENCES app.recovery_incident ON DELETE RESTRICT,
 generation bigint NOT NULL CHECK(generation>0),
 manifest_digest text NOT NULL CHECK(manifest_digest ~ '^[0-9a-f]{64}$'),
 operator_id uuid NOT NULL,
 operator_organization_id uuid NOT NULL,
 authorized_at timestamptz NOT NULL,
 resumed_at timestamptz,
 CHECK(resumed_at IS NULL OR resumed_at>=authorized_at)
);
-- Authority transactions serialize incident/overlapping scope, generation allocation, evidence and authorization.
-- A digest is only a binding to independently verified immutable evidence. No SQL row alone opens writers.
-- Current admission uses scope fence + exclusive live writer generation; enforcement is required at each owner.
-- Never bootstrap generation from an old backup; no automatic opening after complete authority loss.

CREATE TABLE app.delivery_recovery_evidence (
 evidence_id uuid PRIMARY KEY,
 incident_id uuid NOT NULL REFERENCES app.recovery_incident ON DELETE RESTRICT,
 FOREIGN KEY(evidence_id,incident_id) REFERENCES app.recovery_evidence(evidence_id,incident_id) ON DELETE RESTRICT,
 manifest_digest text NOT NULL CHECK(manifest_digest ~ '^[0-9a-f]{64}$'),
 event_id uuid NOT NULL, payload_digest text NOT NULL CHECK(payload_digest ~ '^[0-9a-f]{64}$'),
 producer_service text NOT NULL, source_storage_scope text NOT NULL,
 source_recovery_generation bigint NOT NULL CHECK(source_recovery_generation>0),
 dispatch_source_generation bigint NOT NULL CHECK(dispatch_source_generation>0),
 recipient_service_id text NOT NULL, recipient_storage_scope text NOT NULL,
 original_recipient_generation bigint NOT NULL CHECK(original_recipient_generation>0),
 recipient_recovery_generation bigint NOT NULL CHECK(recipient_recovery_generation>0),
 decision text NOT NULL CHECK(decision IN ('REPLAY_ALLOWED','EFFECT_PRESERVED','UNKNOWN')),
 UNIQUE(incident_id,event_id,recipient_service_id,recipient_storage_scope)
);
-- Evidence is immutable and bound to verified OUTBOX_INBOX_RECONCILED gate, incident, current fences and authorized manifest; never trust row alone.

-- Stored proofs attest an independently verified operation, not physical fencing by themselves.
CREATE FUNCTION app.reject_recovery_history_mutation() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN RAISE EXCEPTION 'Immutable recovery history' USING ERRCODE='23514'; END $$;
CREATE TRIGGER recovery_evidence_history BEFORE UPDATE OR DELETE OR TRUNCATE ON app.recovery_evidence FOR EACH STATEMENT EXECUTE FUNCTION app.reject_recovery_history_mutation();
CREATE TRIGGER recovery_binding_history BEFORE UPDATE OR DELETE OR TRUNCATE ON app.recovery_evidence_generation_binding FOR EACH STATEMENT EXECUTE FUNCTION app.reject_recovery_history_mutation();
CREATE TRIGGER delivery_recovery_history BEFORE UPDATE OR DELETE OR TRUNCATE ON app.delivery_recovery_evidence FOR EACH STATEMENT EXECUTE FUNCTION app.reject_recovery_history_mutation();
CREATE TRIGGER recovery_members_history BEFORE UPDATE OR DELETE OR TRUNCATE ON app.recovery_scope_member FOR EACH STATEMENT EXECUTE FUNCTION app.reject_recovery_history_mutation();
CREATE TRIGGER recovery_incident_history BEFORE DELETE OR TRUNCATE ON app.recovery_incident FOR EACH STATEMENT EXECUTE FUNCTION app.reject_recovery_history_mutation();
CREATE TRIGGER recovery_authority_history BEFORE DELETE OR TRUNCATE ON app.recovery_authority FOR EACH STATEMENT EXECUTE FUNCTION app.reject_recovery_history_mutation();
CREATE TRIGGER recovery_fence_history BEFORE DELETE OR TRUNCATE ON app.recovery_scope_fence FOR EACH STATEMENT EXECUTE FUNCTION app.reject_recovery_history_mutation();
CREATE TRIGGER recovery_authorization_history BEFORE DELETE OR TRUNCATE ON app.recovery_resume_authorization FOR EACH STATEMENT EXECUTE FUNCTION app.reject_recovery_history_mutation();

CREATE FUNCTION app.guard_recovery_member() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 PERFORM 1 FROM app.recovery_incident WHERE incident_id=NEW.incident_id AND state='CLOSING' FOR UPDATE;
 IF NOT FOUND OR EXISTS(SELECT 1 FROM app.recovery_evidence WHERE incident_id=NEW.incident_id) THEN
  RAISE EXCEPTION 'Recovery scope already frozen' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER recovery_member_insert BEFORE INSERT ON app.recovery_scope_member FOR EACH ROW EXECUTE FUNCTION app.guard_recovery_member();

CREATE FUNCTION app.guard_recovery_evidence() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE i app.recovery_incident%ROWTYPE;
BEGIN
 SELECT * INTO STRICT i FROM app.recovery_incident WHERE incident_id=NEW.incident_id FOR UPDATE;
 IF i.state NOT IN ('CLOSING','QUARANTINED') OR i.manifest_digest IS NOT NULL OR NEW.generation IS DISTINCT FROM i.generation THEN
  RAISE EXCEPTION 'Evidence must bind current incident before manifest seal' USING ERRCODE='23514';
 END IF;
 IF NEW.gate='GENERATION_ALLOCATED' AND (NEW.owner_service_id<>'tenant-lifecycle-service' OR i.generation IS NULL
  OR NOT EXISTS(SELECT 1 FROM app.recovery_authority WHERE singleton AND generation=i.generation)) THEN
  RAISE EXCEPTION 'Generation proof requires actual authority allocation' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER recovery_evidence_insert BEFORE INSERT ON app.recovery_evidence FOR EACH ROW EXECUTE FUNCTION app.guard_recovery_evidence();

CREATE FUNCTION app.guard_recovery_binding() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NOT EXISTS (SELECT 1 FROM app.recovery_evidence e JOIN app.recovery_incident i USING(incident_id)
   WHERE e.evidence_id=NEW.evidence_id AND e.incident_id=NEW.incident_id
   AND e.generation IS NULL AND i.generation=NEW.generation AND i.state='QUARANTINED' AND i.manifest_digest IS NULL) THEN
  RAISE EXCEPTION 'Invalid pre-generation evidence binding' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER recovery_binding_insert BEFORE INSERT ON app.recovery_evidence_generation_binding FOR EACH ROW EXECUTE FUNCTION app.guard_recovery_binding();

CREATE FUNCTION app.recovery_gate_covered(p_incident uuid,p_gate text,p_generation bigint)
RETURNS boolean LANGUAGE sql STABLE AS $$
 SELECT CASE WHEN p_gate='GENERATION_ALLOCATED' THEN EXISTS(
  SELECT 1 FROM app.recovery_evidence WHERE incident_id=p_incident AND gate=p_gate AND generation=p_generation AND placement_id IS NULL
 ) ELSE EXISTS(SELECT 1 FROM app.recovery_scope_member WHERE incident_id=p_incident)
 AND NOT EXISTS(
  SELECT 1 FROM app.recovery_scope_member m WHERE m.incident_id=p_incident AND NOT EXISTS(
   SELECT 1 FROM app.recovery_evidence e
   WHERE e.incident_id=m.incident_id AND e.placement_id=m.placement_id AND e.owner_service_id=m.owner_service_id AND e.gate=p_gate
   AND (e.generation IS NOT DISTINCT FROM p_generation OR (e.generation IS NULL AND EXISTS(
    SELECT 1 FROM app.recovery_evidence_generation_binding b WHERE b.evidence_id=e.evidence_id AND b.incident_id=p_incident AND b.generation=p_generation
   )))
  )
 ) END;
$$;
CREATE FUNCTION app.recovery_barrier_complete(p_incident uuid,p_generation bigint)
RETURNS boolean LANGUAGE sql STABLE AS $$
 SELECT p_generation IS NOT NULL AND NOT EXISTS(
  SELECT 1 FROM unnest(ARRAY['ADMISSION_CLOSED','OLD_WRITERS_FENCED','UNKNOWN_COMMITS_RECONCILED','GENERATION_ALLOCATED','RESTORE_ISOLATED','AUDIT_RECONCILED','HISTORY_RECONCILED','OUTBOX_INBOX_RECONCILED','OWNERS_READY','LOCAL_GENERATION_INSTALLED']) g(gate)
  WHERE NOT app.recovery_gate_covered(p_incident,g.gate,p_generation)
 );
$$;
CREATE FUNCTION app.guard_recovery_authority() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NEW.singleton<>OLD.singleton OR NEW.generation::numeric<>OLD.generation::numeric+1 THEN
  RAISE EXCEPTION 'Authority generation must advance exactly once' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER recovery_authority_update BEFORE UPDATE ON app.recovery_authority FOR EACH ROW EXECUTE FUNCTION app.guard_recovery_authority();

CREATE FUNCTION app.guard_recovery_fence() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE i app.recovery_incident%ROWTYPE; previous_state text;
BEGIN
 IF TG_OP='UPDATE' THEN
  IF NEW.placement_id<>OLD.placement_id OR NEW.generation<OLD.generation THEN RAISE EXCEPTION 'Fence identity/generation regression' USING ERRCODE='23514'; END IF;
  IF OLD.incident_id IS NOT NULL AND NEW.incident_id IS DISTINCT FROM OLD.incident_id THEN
   SELECT state INTO previous_state FROM app.recovery_incident WHERE incident_id=OLD.incident_id;
   IF previous_state<>'RESUMED' THEN RAISE EXCEPTION 'Overlapping active recovery incidents' USING ERRCODE='23514'; END IF;
  END IF;
 END IF;
 IF NEW.incident_id IS NULL THEN
  IF TG_OP='UPDATE' OR NOT NEW.admission_closed THEN RAISE EXCEPTION 'Unproven initial fence' USING ERRCODE='23514'; END IF;
  RETURN NEW;
 END IF;
 SELECT * INTO STRICT i FROM app.recovery_incident WHERE incident_id=NEW.incident_id FOR UPDATE;
 IF i.generation IS NOT NULL AND NEW.generation<>i.generation THEN RAISE EXCEPTION 'Fence generation differs from incident' USING ERRCODE='23514'; END IF;
 IF NOT NEW.admission_closed AND (i.state NOT IN ('AUTHORIZED','RESUMED') OR NOT EXISTS(
  SELECT 1 FROM app.recovery_resume_authorization a WHERE a.incident_id=i.incident_id AND a.generation=i.generation AND a.manifest_digest=i.manifest_digest
 )) THEN RAISE EXCEPTION 'Fence opens only after exact authorization' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER recovery_fence_guard BEFORE INSERT OR UPDATE ON app.recovery_scope_fence FOR EACH ROW EXECUTE FUNCTION app.guard_recovery_fence();

CREATE FUNCTION app.guard_recovery_incident() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF TG_OP='INSERT' THEN
  IF NEW.state<>'CLOSING' OR NEW.generation IS NOT NULL OR NEW.manifest_digest IS NOT NULL THEN RAISE EXCEPTION 'Initial incident must be CLOSING' USING ERRCODE='23514'; END IF;
  RETURN NEW;
 END IF;
 IF (NEW.incident_id,NEW.scope_type,NEW.target_id,NEW.operator_id,NEW.operator_organization_id,NEW.correlation_id,NEW.created_at)
  IS DISTINCT FROM (OLD.incident_id,OLD.scope_type,OLD.target_id,OLD.operator_id,OLD.operator_organization_id,OLD.correlation_id,OLD.created_at)
  OR NEW.version::numeric<>OLD.version::numeric+1 OR (OLD.generation IS NOT NULL AND NEW.generation IS DISTINCT FROM OLD.generation)
  OR (OLD.manifest_digest IS NOT NULL AND NEW.manifest_digest IS DISTINCT FROM OLD.manifest_digest)
  OR OLD.state='RESUMED' THEN RAISE EXCEPTION 'Immutable/monotone incident context' USING ERRCODE='23514'; END IF;
 IF NOT ((OLD.state='CLOSING' AND NEW.state IN ('CLOSING','QUARANTINED')) OR
   (OLD.state='QUARANTINED' AND NEW.state IN ('QUARANTINED','AUTHORIZED')) OR (OLD.state='AUTHORIZED' AND NEW.state='RESUMED')) THEN
  RAISE EXCEPTION 'Invalid incident transition' USING ERRCODE='23514';
 END IF;
 IF OLD.state='CLOSING' AND NEW.state='QUARANTINED' AND (
  NOT app.recovery_gate_covered(NEW.incident_id,'ADMISSION_CLOSED',NULL) OR
  EXISTS(SELECT 1 FROM app.recovery_scope_member m WHERE m.incident_id=NEW.incident_id AND NOT EXISTS(
   SELECT 1 FROM app.recovery_scope_fence f WHERE f.placement_id=m.placement_id AND f.incident_id=m.incident_id AND f.admission_closed
  ))) THEN RAISE EXCEPTION 'Quarantine requires closed scope' USING ERRCODE='23514'; END IF;
 IF OLD.generation IS NULL AND NEW.generation IS NOT NULL AND
  (NEW.state<>'QUARANTINED' OR NOT EXISTS(SELECT 1 FROM app.recovery_authority WHERE singleton AND generation=NEW.generation)
   OR NOT app.recovery_gate_covered(NEW.incident_id,'ADMISSION_CLOSED',NULL)
   OR NOT app.recovery_gate_covered(NEW.incident_id,'OLD_WRITERS_FENCED',NULL)
   OR NOT app.recovery_gate_covered(NEW.incident_id,'UNKNOWN_COMMITS_RECONCILED',NULL)) THEN
  RAISE EXCEPTION 'Generation requires all preliminary gates' USING ERRCODE='23514';
 END IF;
 IF NEW.manifest_digest IS NOT NULL AND (NEW.generation IS NULL OR NOT app.recovery_barrier_complete(NEW.incident_id,NEW.generation)) THEN
  RAISE EXCEPTION 'Manifest seal requires full barrier' USING ERRCODE='23514';
 END IF;
 IF NEW.state IN ('AUTHORIZED','RESUMED') AND NOT EXISTS(
  SELECT 1 FROM app.recovery_resume_authorization a WHERE a.incident_id=NEW.incident_id AND a.generation=NEW.generation AND a.manifest_digest=NEW.manifest_digest
 ) THEN RAISE EXCEPTION 'Missing exact resume authorization' USING ERRCODE='23514'; END IF;
 IF NEW.state='RESUMED' AND (EXISTS(SELECT 1 FROM app.recovery_scope_member m WHERE m.incident_id=NEW.incident_id AND NOT EXISTS(
   SELECT 1 FROM app.recovery_scope_fence f WHERE f.placement_id=m.placement_id AND f.incident_id=m.incident_id AND f.generation=NEW.generation AND NOT f.admission_closed
  )) OR NOT EXISTS(SELECT 1 FROM app.recovery_resume_authorization WHERE incident_id=NEW.incident_id AND resumed_at IS NOT NULL)) THEN
  RAISE EXCEPTION 'RESUMED requires exclusive installation confirmation and all open fences' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER recovery_incident_guard BEFORE INSERT OR UPDATE ON app.recovery_incident FOR EACH ROW EXECUTE FUNCTION app.guard_recovery_incident();

-- Authority transaction: application validates authenticated physical proofs before this call.
CREATE FUNCTION app.allocate_recovery_generation(p_incident uuid,p_expected bigint,p_version bigint) RETURNS bigint LANGUAGE plpgsql AS $$
DECLARE g bigint; i app.recovery_incident%ROWTYPE;
BEGIN
 SELECT generation INTO STRICT g FROM app.recovery_authority WHERE singleton FOR UPDATE;
 SELECT * INTO STRICT i FROM app.recovery_incident WHERE incident_id=p_incident FOR UPDATE;
 IF i.generation IS NOT NULL THEN
  IF i.generation=p_expected::numeric+1 THEN RETURN i.generation; END IF;
  RAISE EXCEPTION 'Allocation context mismatch' USING ERRCODE='23514';
 END IF;
 IF g<>p_expected OR i.version<>p_version OR i.state<>'QUARANTINED' OR NOT app.recovery_gate_covered(p_incident,'ADMISSION_CLOSED',NULL)
 OR NOT app.recovery_gate_covered(p_incident,'OLD_WRITERS_FENCED',NULL) OR NOT app.recovery_gate_covered(p_incident,'UNKNOWN_COMMITS_RECONCILED',NULL)
 OR EXISTS(SELECT 1 FROM app.recovery_scope_member m WHERE m.incident_id=p_incident AND NOT EXISTS(
  SELECT 1 FROM app.recovery_scope_fence f WHERE f.placement_id=m.placement_id AND f.incident_id=p_incident AND f.admission_closed
 )) THEN RAISE EXCEPTION 'Allocation prerequisites missing' USING ERRCODE='23514'; END IF;
 UPDATE app.recovery_authority SET generation=g+1,updated_at=clock_timestamp() WHERE singleton;
 UPDATE app.recovery_incident SET generation=g+1,version=version+1 WHERE incident_id=p_incident;
 INSERT INTO app.recovery_evidence_generation_binding(evidence_id,incident_id,generation)
 SELECT evidence_id,incident_id,g+1 FROM app.recovery_evidence WHERE incident_id=p_incident AND generation IS NULL;
 UPDATE app.recovery_scope_fence SET generation=g+1,updated_at=clock_timestamp() WHERE incident_id=p_incident;
 RETURN g+1;
END $$;

CREATE FUNCTION app.guard_resume_authorization() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE i app.recovery_incident%ROWTYPE;
BEGIN
 SELECT * INTO STRICT i FROM app.recovery_incident WHERE incident_id=NEW.incident_id FOR UPDATE;
 IF TG_OP='UPDATE' THEN
  IF (to_jsonb(NEW)-'resumed_at') IS DISTINCT FROM (to_jsonb(OLD)-'resumed_at') OR OLD.resumed_at IS NOT NULL OR NEW.resumed_at IS NULL OR i.state<>'AUTHORIZED'
   THEN RAISE EXCEPTION 'Immutable resume authorization' USING ERRCODE='23514'; END IF;
 ELSE
  IF i.state<>'QUARANTINED' OR NEW.generation IS DISTINCT FROM i.generation OR NEW.manifest_digest IS DISTINCT FROM i.manifest_digest
   OR NEW.resumed_at IS NOT NULL OR NOT app.recovery_barrier_complete(i.incident_id,i.generation)
   OR EXISTS(SELECT 1 FROM app.recovery_scope_member m WHERE m.incident_id=i.incident_id AND NOT EXISTS(
    SELECT 1 FROM app.recovery_scope_fence f WHERE f.placement_id=m.placement_id AND f.incident_id=i.incident_id AND f.generation=i.generation AND f.admission_closed
   )) THEN RAISE EXCEPTION 'Resume authorization requires exact sealed barrier and closed fences' USING ERRCODE='23514'; END IF;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER recovery_resume_guard BEFORE INSERT OR UPDATE ON app.recovery_resume_authorization FOR EACH ROW EXECUTE FUNCTION app.guard_resume_authorization();

CREATE FUNCTION app.guard_delivery_recovery_evidence() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NOT EXISTS(SELECT 1 FROM app.recovery_evidence e JOIN app.recovery_incident i USING(incident_id)
  WHERE e.evidence_id=NEW.evidence_id AND i.incident_id=NEW.incident_id AND e.gate='OUTBOX_INBOX_RECONCILED'
  AND e.generation=i.generation AND i.state='QUARANTINED' AND i.manifest_digest=NEW.manifest_digest AND e.placement_id IS NOT NULL
  AND (e.owner_service_id=NEW.producer_service OR e.owner_service_id=NEW.recipient_service_id)
  AND NEW.dispatch_source_generation>=NEW.source_recovery_generation
  AND NEW.recipient_recovery_generation>=NEW.original_recipient_generation
  AND (NEW.dispatch_source_generation=i.generation OR NEW.recipient_recovery_generation=i.generation)
 ) THEN RAISE EXCEPTION 'Delivery proof lacks matching sealed incident/generation/owner' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER recovery_delivery_evidence_guard BEFORE INSERT ON app.delivery_recovery_evidence FOR EACH ROW EXECUTE FUNCTION app.guard_delivery_recovery_evidence();
