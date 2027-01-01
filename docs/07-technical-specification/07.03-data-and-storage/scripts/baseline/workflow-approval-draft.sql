-- Workflow & Approval Service database. Draft only; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

-- Versioned, immutable-after-publication process definitions.
-- Stage 0 seeds only CONTRACT_PARTY_APPROVAL_V1 v1; future stages may add
-- definitions and transition kinds without changing the execution core.
CREATE TABLE app.process_definition (
    process_definition_code text NOT NULL,
    process_definition_version integer NOT NULL CHECK (process_definition_version > 0),
    definition_state text NOT NULL CHECK (definition_state IN ('DRAFT', 'PUBLISHED', 'RETIRED')),
    definition_hash text,
    published_at timestamptz,
    PRIMARY KEY (process_definition_code, process_definition_version),
    CHECK (
        (definition_state = 'DRAFT' AND published_at IS NULL)
        OR (definition_state IN ('PUBLISHED', 'RETIRED') AND published_at IS NOT NULL AND definition_hash IS NOT NULL AND length(btrim(definition_hash)) > 0)
    )
);

CREATE TABLE app.process_step_definition (
    process_definition_code text NOT NULL,
    process_definition_version integer NOT NULL,
    step_definition_code text NOT NULL,
    step_type_code text NOT NULL,
    step_type_version integer NOT NULL CHECK (step_type_version > 0),
    execution_mode text NOT NULL CHECK (execution_mode IN ('SEQUENTIAL', 'PARALLEL')),
    decision_policy_code text,
    assignment_policy_code text,
    PRIMARY KEY (process_definition_code, process_definition_version, step_definition_code),
    FOREIGN KEY (process_definition_code, process_definition_version)
        REFERENCES app.process_definition (process_definition_code, process_definition_version) ON DELETE RESTRICT
);

CREATE TABLE app.process_transition_definition (
    transition_definition_id uuid PRIMARY KEY,
    process_definition_code text NOT NULL,
    process_definition_version integer NOT NULL,
    from_step_definition_code text NOT NULL,
    to_step_definition_code text NOT NULL,
    transition_type text NOT NULL CHECK (transition_type IN ('SEQUENTIAL', 'PARALLEL', 'CONDITIONAL')),
    condition_code text,
    condition_version integer,
    priority integer NOT NULL DEFAULT 1 CHECK (priority > 0),
    FOREIGN KEY (process_definition_code, process_definition_version, from_step_definition_code)
        REFERENCES app.process_step_definition (process_definition_code, process_definition_version, step_definition_code) ON DELETE RESTRICT,
    FOREIGN KEY (process_definition_code, process_definition_version, to_step_definition_code)
        REFERENCES app.process_step_definition (process_definition_code, process_definition_version, step_definition_code) ON DELETE RESTRICT,
    CHECK (
        (transition_type = 'CONDITIONAL' AND condition_code IS NOT NULL AND length(btrim(condition_code)) > 0 AND condition_version IS NOT NULL AND condition_version > 0)
        OR (transition_type <> 'CONDITIONAL' AND condition_code IS NULL AND condition_version IS NULL)
    ),
    UNIQUE (process_definition_code, process_definition_version, from_step_definition_code, priority),
    UNIQUE (transition_definition_id, process_definition_code, process_definition_version)
);

-- Published process definitions and their step/transition rows are immutable.
-- A published definition may only be marked RETIRED; its content and child rows remain unchanged.
CREATE OR REPLACE FUNCTION app.guard_published_process_definition()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        IF OLD.definition_state <> 'DRAFT' THEN
            RAISE EXCEPTION 'published process definition cannot be deleted';
        END IF;
        RETURN OLD;
    END IF;

    IF OLD.definition_state <> 'DRAFT' THEN
        IF NOT (
            OLD.definition_state = 'PUBLISHED'
            AND NEW.definition_state = 'RETIRED'
            AND NEW.process_definition_code = OLD.process_definition_code
            AND NEW.process_definition_version = OLD.process_definition_version
            AND NEW.definition_hash IS NOT DISTINCT FROM OLD.definition_hash
            AND NEW.published_at IS NOT DISTINCT FROM OLD.published_at
        ) THEN
            RAISE EXCEPTION 'published process definition is immutable';
        END IF;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_process_definition_immutable
BEFORE UPDATE OR DELETE ON app.process_definition
FOR EACH ROW EXECUTE FUNCTION app.guard_published_process_definition();

CREATE OR REPLACE FUNCTION app.guard_process_definition_children()
RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    v_code text;
    v_version integer;
    v_state text;
BEGIN
    IF TG_OP = 'DELETE' THEN
        v_code := OLD.process_definition_code;
        v_version := OLD.process_definition_version;
    ELSE
        v_code := NEW.process_definition_code;
        v_version := NEW.process_definition_version;
    END IF;

    SELECT definition_state INTO v_state
    FROM app.process_definition
    WHERE process_definition_code = v_code
      AND process_definition_version = v_version
    FOR SHARE;

    IF v_state IS DISTINCT FROM 'DRAFT' THEN
        RAISE EXCEPTION 'steps and transitions of a published process definition are immutable';
    END IF;

    IF TG_OP = 'UPDATE' THEN
        SELECT definition_state INTO v_state
        FROM app.process_definition
        WHERE process_definition_code = OLD.process_definition_code
          AND process_definition_version = OLD.process_definition_version
        FOR SHARE;
        IF v_state IS DISTINCT FROM 'DRAFT' THEN
            RAISE EXCEPTION 'steps and transitions of a published process definition are immutable';
        END IF;
    END IF;

    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_process_step_definition_immutable
BEFORE INSERT OR UPDATE OR DELETE ON app.process_step_definition
FOR EACH ROW EXECUTE FUNCTION app.guard_process_definition_children();

CREATE TRIGGER trg_process_transition_definition_immutable
BEFORE INSERT OR UPDATE OR DELETE ON app.process_transition_definition
FOR EACH ROW EXECUTE FUNCTION app.guard_process_definition_children();

CREATE TABLE app.process_instance (
    process_instance_id uuid PRIMARY KEY,
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    contract_id uuid NOT NULL,
    approval_revision integer NOT NULL,
    process_definition_code text NOT NULL,
    process_definition_version integer NOT NULL,
    state text NOT NULL,
    started_by_user_id uuid NOT NULL,
    started_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    outcome text CHECK (outcome IN ('APPROVED','REFUSED')),
    CHECK (completed_at IS NULL OR completed_at >= started_at),
    CHECK (state <> 'COMPLETED' OR outcome IS NOT DISTINCT FROM 'APPROVED'),
    CHECK (state <> 'REJECTED' OR outcome IS NOT DISTINCT FROM 'REFUSED'),
    CONSTRAINT ck_process_instance_version
        CHECK (approval_revision > 0 AND process_definition_version > 0),
    CONSTRAINT uq_process_contract_revision UNIQUE (contract_id, approval_revision),
    CONSTRAINT uq_process_instance_contract UNIQUE (process_instance_id, contract_id),
    CONSTRAINT uq_process_instance_contract_revision UNIQUE (process_instance_id, contract_id, approval_revision),
    CONSTRAINT uq_process_instance_definition UNIQUE (process_instance_id, process_definition_code, process_definition_version),
    CONSTRAINT fk_process_instance_definition FOREIGN KEY (process_definition_code, process_definition_version)
        REFERENCES app.process_definition (process_definition_code, process_definition_version) ON DELETE RESTRICT,
    CONSTRAINT ck_process_instance_state
        CHECK (state IN ('STARTED', 'RUNNING', 'COMPLETED', 'REJECTED', 'CANCELLED'))
);
CREATE INDEX ix_process_instance_contract
    ON app.process_instance (contract_id, started_at DESC);

CREATE TABLE app.process_route (
    route_id uuid PRIMARY KEY,
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    process_instance_id uuid NOT NULL
        REFERENCES app.process_instance (process_instance_id) ON DELETE RESTRICT,
    organization_id uuid NOT NULL,
    route_state text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    CONSTRAINT ck_process_route_state
        CHECK (route_state IN ('PENDING', 'ACTIVE', 'COMPLETED', 'REJECTED', 'CANCELLED')),
    CONSTRAINT uq_process_route_party
        UNIQUE (process_instance_id, organization_id),
    CONSTRAINT uq_process_route_instance UNIQUE (route_id, process_instance_id)
);

CREATE TABLE app.process_step (
    step_id uuid PRIMARY KEY,
    task_reference_id uuid NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    route_id uuid NOT NULL,
    process_instance_id uuid NOT NULL,
    process_definition_code text NOT NULL,
    process_definition_version integer NOT NULL,
    step_definition_code text NOT NULL,
    sequence_number integer NOT NULL,
    parallel_group text,
    assigned_user_id uuid NOT NULL,
    assigned_display_name text NOT NULL CHECK (length(btrim(assigned_display_name))>0),
    assigned_role_code text,
    state text NOT NULL,
    opened_at timestamptz,
    closed_at timestamptz,
    CONSTRAINT fk_process_step_route_instance FOREIGN KEY (route_id, process_instance_id)
        REFERENCES app.process_route (route_id, process_instance_id) ON DELETE RESTRICT,
    CONSTRAINT uq_process_step_instance UNIQUE (step_id, process_instance_id),
    CONSTRAINT fk_process_step_instance_definition FOREIGN KEY (process_instance_id, process_definition_code, process_definition_version)
        REFERENCES app.process_instance (process_instance_id, process_definition_code, process_definition_version) ON DELETE RESTRICT,
    CONSTRAINT fk_process_step_definition FOREIGN KEY (process_definition_code, process_definition_version, step_definition_code)
        REFERENCES app.process_step_definition (process_definition_code, process_definition_version, step_definition_code) ON DELETE RESTRICT,
    CONSTRAINT ck_process_step_order
        CHECK (sequence_number > 0),
    CONSTRAINT uq_process_step_route_assignee
        UNIQUE (route_id, step_definition_code, assigned_user_id),
    CONSTRAINT ck_process_step_state
        CHECK (state IN ('PENDING', 'ACTIVE', 'APPROVED', 'CONFIRMED', 'REJECTED', 'CANCELLED'))
);
CREATE TABLE app.process_transition_execution (
    transition_execution_id uuid PRIMARY KEY,
    process_instance_id uuid NOT NULL,
    process_definition_code text NOT NULL,
    process_definition_version integer NOT NULL,
    transition_definition_id uuid NOT NULL,
    from_step_id uuid NOT NULL,
    to_step_id uuid,
    evaluation_outcome text NOT NULL CHECK (evaluation_outcome IN ('SELECTED', 'NOT_SELECTED', 'ERROR')),
    condition_result boolean,
    evaluated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_transition_execution_instance_definition
        FOREIGN KEY (process_instance_id, process_definition_code, process_definition_version)
        REFERENCES app.process_instance (process_instance_id, process_definition_code, process_definition_version) ON DELETE RESTRICT,
    CONSTRAINT fk_transition_execution_definition
        FOREIGN KEY (transition_definition_id, process_definition_code, process_definition_version)
        REFERENCES app.process_transition_definition (transition_definition_id, process_definition_code, process_definition_version) ON DELETE RESTRICT,
    CONSTRAINT fk_transition_execution_from_step
        FOREIGN KEY (from_step_id, process_instance_id)
        REFERENCES app.process_step (step_id, process_instance_id) ON DELETE RESTRICT,
    CONSTRAINT fk_transition_execution_to_step
        FOREIGN KEY (to_step_id, process_instance_id)
        REFERENCES app.process_step (step_id, process_instance_id) ON DELETE RESTRICT,
    CHECK (
        (evaluation_outcome = 'SELECTED' AND to_step_id IS NOT NULL)
        OR (evaluation_outcome IN ('NOT_SELECTED', 'ERROR') AND to_step_id IS NULL)
    )
);

CREATE INDEX ix_process_step_route_state
    ON app.process_step (route_id, state);
CREATE UNIQUE INDEX uq_process_route_final_approver
    ON app.process_step (route_id)
    WHERE step_definition_code = 'PARTY_APPROVAL';

CREATE TABLE app.approval_decision (
    decision_id uuid PRIMARY KEY,
    step_id uuid NOT NULL,
    process_instance_id uuid NOT NULL,
    contract_id uuid NOT NULL,
    decision_type text NOT NULL,
    participant_user_id uuid NOT NULL,
    comment text,
    decided_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_approval_decision_step_instance FOREIGN KEY (step_id, process_instance_id)
        REFERENCES app.process_step (step_id, process_instance_id) ON DELETE RESTRICT,
    CONSTRAINT fk_approval_decision_instance_contract FOREIGN KEY (process_instance_id, contract_id)
        REFERENCES app.process_instance (process_instance_id, contract_id) ON DELETE RESTRICT,
    CONSTRAINT ck_approval_decision_type
        CHECK (decision_type IN ('APPROVE', 'CONFIRM', 'REJECT')),
    CONSTRAINT uq_approval_decision_per_step
        UNIQUE (step_id)
);
CREATE INDEX ix_process_step_instance ON app.process_step (process_instance_id);
CREATE INDEX ix_approval_decision_instance_contract ON app.approval_decision (process_instance_id, contract_id);
CREATE INDEX ix_approval_decision_contract
    ON app.approval_decision (contract_id, decided_at);

-- Each aggregate version is incremented on every successful local change in the same transaction as its Outbox record.
-- A process is bound to approval_revision, not the mutable contract_version. Local composite FKs enforce step, process and contract consistency.
-- Contract/user/organization identifiers are cross-service references.
-- Stage 0 seed: CONTRACT_PARTY_APPROVAL_V1 v1 with PARTY_REVIEW and PARTY_APPROVAL step definitions and sequential/parallel transitions. Do not hard-code this definition as the only allowed process in schema constraints.
-- Conditional transitions are represented by allow-listed condition_code values; arbitrary scripts/expressions are not stored or executed.

-- Durable result and cancellation records; no cross-service FK.
CREATE TABLE app.approval_result_operation (
    workflow_operation_id uuid PRIMARY KEY,
    process_instance_id uuid NOT NULL UNIQUE REFERENCES app.process_instance(process_instance_id),
    contract_id uuid NOT NULL,
    approval_revision integer NOT NULL CHECK (approval_revision > 0),
    outcome text NOT NULL CHECK (outcome IN ('APPROVED','REFUSED')),
    customer_route_completed boolean NOT NULL,
    executor_route_completed boolean NOT NULL,
    audit_event_id uuid NOT NULL UNIQUE,
    audit_submission jsonb NOT NULL CHECK (jsonb_typeof(audit_submission) = 'object'),
    audit_accepted_at timestamptz,
    audit_receipt jsonb,
    delivery_state text NOT NULL CHECK (delivery_state IN ('AWAITING_AUDIT','AWAITING_CONTRACT','APPLIED','NOT_APPLIED')),
    contract_result jsonb,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_approval_result_instance_contract FOREIGN KEY (process_instance_id,contract_id,approval_revision)
        REFERENCES app.process_instance(process_instance_id,contract_id,approval_revision),
    CHECK (outcome <> 'APPROVED' OR (customer_route_completed AND executor_route_completed)),
    CHECK (outcome <> 'REFUSED' OR NOT (customer_route_completed AND executor_route_completed)),
    CHECK (audit_submission->>'eventId' IS NOT DISTINCT FROM audit_event_id::text),
    CHECK (audit_submission->>'operationId' IS NOT DISTINCT FROM workflow_operation_id::text),
    CHECK (audit_receipt IS NULL OR (audit_receipt->>'eventId' IS NOT DISTINCT FROM audit_event_id::text AND audit_receipt->'accepted' IS NOT DISTINCT FROM 'true'::jsonb)),
    CHECK ((audit_accepted_at IS NULL) = (audit_receipt IS NULL)),
    CHECK (delivery_state NOT IN ('AWAITING_CONTRACT','APPLIED') OR audit_receipt IS NOT NULL),
    CHECK ((delivery_state IN ('APPLIED','NOT_APPLIED')) = (contract_result IS NOT NULL))
);
CREATE TABLE app.approval_cancellation (
    operation_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL,
    owner_organization_id uuid NOT NULL,
    approval_revision integer NOT NULL CHECK (approval_revision > 0),
    process_instance_id uuid REFERENCES app.process_instance(process_instance_id),
    closed_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE(contract_id,approval_revision),
    FOREIGN KEY(process_instance_id,contract_id,approval_revision) REFERENCES app.process_instance(process_instance_id,contract_id,approval_revision)
);

-- The service serializes launch/cancel BEFORE lookup using the same transaction-scoped
-- lock, including the case where the process does not yet exist. Then lock instance,
-- route and step in that order. No network calls with SQL locks held.
CREATE OR REPLACE FUNCTION app.lock_approval_revision(p_contract uuid,p_revision integer)
RETURNS void LANGUAGE sql AS $$
SELECT pg_advisory_xact_lock(hashtextextended(p_contract::text || ':' || p_revision::text,0))
$$;
CREATE OR REPLACE FUNCTION app.guard_approval_launch() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    PERFORM app.lock_approval_revision(NEW.contract_id,NEW.approval_revision);
    IF EXISTS (SELECT 1 FROM app.approval_cancellation c WHERE c.contract_id=NEW.contract_id AND c.approval_revision=NEW.approval_revision) THEN
        RAISE EXCEPTION 'Cancelled approval revision' USING ERRCODE='23514';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM app.process_definition d WHERE d.process_definition_code=NEW.process_definition_code AND d.process_definition_version=NEW.process_definition_version AND d.definition_state='PUBLISHED') THEN
        RAISE EXCEPTION 'Definition is not published' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER trg_approval_launch BEFORE INSERT ON app.process_instance
FOR EACH ROW EXECUTE FUNCTION app.guard_approval_launch();

CREATE OR REPLACE FUNCTION app.guard_approval_decision_insert() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE p app.process_instance%ROWTYPE; s app.process_step%ROWTYPE;
BEGIN
    SELECT * INTO p FROM app.process_instance WHERE process_instance_id=NEW.process_instance_id FOR UPDATE;
    IF NOT FOUND OR p.state NOT IN ('STARTED','RUNNING') OR p.outcome IS NOT NULL OR p.contract_id<>NEW.contract_id THEN
        RAISE EXCEPTION 'Approval cycle is closed' USING ERRCODE='23514';
    END IF;
    PERFORM 1 FROM app.process_route r JOIN app.process_step st ON st.route_id=r.route_id
      WHERE st.step_id=NEW.step_id AND st.process_instance_id=NEW.process_instance_id AND r.route_state='ACTIVE' FOR UPDATE OF r;
    IF NOT FOUND THEN RAISE EXCEPTION 'Route is not active' USING ERRCODE='23514'; END IF;
    SELECT * INTO s FROM app.process_step WHERE step_id=NEW.step_id AND process_instance_id=NEW.process_instance_id FOR UPDATE;
    IF NOT FOUND OR s.state<>'ACTIVE' OR s.assigned_user_id<>NEW.participant_user_id
       OR NOT ((s.step_definition_code='PARTY_REVIEW' AND NEW.decision_type IN ('CONFIRM','REJECT'))
          OR (s.step_definition_code='PARTY_APPROVAL' AND NEW.decision_type IN ('APPROVE','REJECT'))) THEN
        RAISE EXCEPTION 'Invalid decision or assignment' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER trg_approval_decision_insert BEFORE INSERT ON app.approval_decision
FOR EACH ROW EXECUTE FUNCTION app.guard_approval_decision_insert();
CREATE OR REPLACE FUNCTION app.guard_approval_history() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'Approval history is immutable' USING ERRCODE='23514';
END; $$;
CREATE TRIGGER trg_approval_decision_immutable BEFORE UPDATE OR DELETE ON app.approval_decision
FOR EACH ROW EXECUTE FUNCTION app.guard_approval_history();
CREATE TRIGGER trg_approval_decision_no_truncate BEFORE TRUNCATE ON app.approval_decision
FOR EACH STATEMENT EXECUTE FUNCTION app.guard_approval_history();
CREATE TRIGGER trg_approval_cancellation_immutable BEFORE UPDATE OR DELETE ON app.approval_cancellation
FOR EACH ROW EXECUTE FUNCTION app.guard_approval_history();
CREATE TRIGGER trg_approval_cancellation_no_truncate BEFORE TRUNCATE ON app.approval_cancellation
FOR EACH STATEMENT EXECUTE FUNCTION app.guard_approval_history();

-- All mutations use the service transaction: lock revision/instance, validate routes,
-- assignments, current actor and Contract authority, insert decision, update transitions,
-- states, versions, result intent and Outbox atomically. No general-purpose write API.
-- Audit receipt is recorded only after matching the persisted eventId and authenticated receipt;
-- APPLIED/NOT_APPLIED only with authoritative Contract result. Terminal replays never mutate history.

CREATE OR REPLACE FUNCTION app.guard_approval_cancellation_insert() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE p app.process_instance%ROWTYPE;
BEGIN
    PERFORM app.lock_approval_revision(NEW.contract_id, NEW.approval_revision);
    SELECT * INTO p FROM app.process_instance WHERE contract_id=NEW.contract_id AND approval_revision=NEW.approval_revision FOR UPDATE;
    IF FOUND AND (NEW.process_instance_id IS DISTINCT FROM p.process_instance_id OR p.state NOT IN ('CANCELLED','REJECTED','COMPLETED')) THEN
        RAISE EXCEPTION 'Cancellation requires closed matching cycle' USING ERRCODE='23514';
    END IF;
    IF NOT FOUND AND NEW.process_instance_id IS NOT NULL THEN
        RAISE EXCEPTION 'Unknown process instance' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER trg_approval_cancellation_insert BEFORE INSERT ON app.approval_cancellation
FOR EACH ROW EXECUTE FUNCTION app.guard_approval_cancellation_insert();
CREATE OR REPLACE FUNCTION app.guard_approval_result_update() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Approval outcome is durable' USING ERRCODE='23514'; END IF;
    IF (to_jsonb(NEW)-ARRAY['audit_accepted_at','audit_receipt','delivery_state','contract_result']) IS DISTINCT FROM
       (to_jsonb(OLD)-ARRAY['audit_accepted_at','audit_receipt','delivery_state','contract_result'])
       OR (OLD.audit_receipt IS NOT NULL AND (NEW.audit_receipt IS DISTINCT FROM OLD.audit_receipt OR NEW.audit_accepted_at IS DISTINCT FROM OLD.audit_accepted_at))
       OR (OLD.delivery_state IN ('APPLIED','NOT_APPLIED') AND to_jsonb(NEW) IS DISTINCT FROM to_jsonb(OLD))
       OR (OLD.delivery_state='AWAITING_CONTRACT' AND NEW.delivery_state='AWAITING_AUDIT') THEN
        RAISE EXCEPTION 'Immutable approval result or evidence' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER trg_approval_result_immutable BEFORE UPDATE OR DELETE ON app.approval_result_operation
FOR EACH ROW EXECUTE FUNCTION app.guard_approval_result_update();
CREATE TRIGGER trg_approval_result_no_truncate BEFORE TRUNCATE ON app.approval_result_operation
FOR EACH STATEMENT EXECUTE FUNCTION app.guard_approval_history();

-- Protect concrete assignments after route activation; decisions remain append-only.
CREATE OR REPLACE FUNCTION app.guard_approval_step_assignment() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE route_status text; pid uuid;
BEGIN
    IF TG_OP='INSERT' THEN pid:=NEW.process_instance_id; ELSE pid:=OLD.process_instance_id; END IF;
    PERFORM 1 FROM app.process_instance WHERE process_instance_id=pid FOR UPDATE;
    IF TG_OP='INSERT' THEN
        SELECT route_state INTO route_status FROM app.process_route WHERE route_id=NEW.route_id FOR UPDATE;
        IF route_status IS DISTINCT FROM 'PENDING' THEN RAISE EXCEPTION 'Assignment requires pending route' USING ERRCODE='23514'; END IF;
    ELSE
        SELECT route_state INTO route_status FROM app.process_route WHERE route_id=OLD.route_id FOR UPDATE;
        IF TG_OP='DELETE' OR (to_jsonb(NEW)-ARRAY['version','state','opened_at','closed_at']) IS DISTINCT FROM (to_jsonb(OLD)-ARRAY['version','state','opened_at','closed_at']) THEN
            IF route_status IS DISTINCT FROM 'PENDING' THEN RAISE EXCEPTION 'Active route assignment is immutable' USING ERRCODE='23514'; END IF;
        END IF;
    END IF;
    IF TG_OP='DELETE' THEN RETURN OLD; END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER trg_approval_step_assignment BEFORE INSERT OR UPDATE OR DELETE ON app.process_step
FOR EACH ROW EXECUTE FUNCTION app.guard_approval_step_assignment();

-- task_reference_id is allocated once with a step; no task-created event until first activation (opened_at).
-- All source state changes increment step version in the same transaction as the event obligation.
CREATE OR REPLACE FUNCTION app.guard_task_reference_version() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.task_reference_id IS DISTINCT FROM OLD.task_reference_id THEN
        RAISE EXCEPTION 'Stable task reference cannot change' USING ERRCODE='23514';
    END IF;
    IF NEW.version < OLD.version OR
       ((NEW.state,NEW.opened_at,NEW.closed_at) IS DISTINCT FROM (OLD.state,OLD.opened_at,OLD.closed_at) AND NEW.version <= OLD.version) THEN
        RAISE EXCEPTION 'Step version must increase on state change' USING ERRCODE='23514';
    END IF;
    IF OLD.opened_at IS NOT NULL AND NEW.opened_at IS DISTINCT FROM OLD.opened_at THEN
        RAISE EXCEPTION 'First activation is immutable' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER trg_task_reference_version BEFORE UPDATE ON app.process_step
FOR EACH ROW EXECUTE FUNCTION app.guard_task_reference_version();

-- Local lifecycle invariants for approval execution. Cross-service authority and
-- authenticated receipts are checked by the application before local writes.
CREATE OR REPLACE FUNCTION app.guard_approval_lifecycle() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE old_state text; new_state text;
BEGIN
    IF TG_OP='DELETE' THEN
        RAISE EXCEPTION 'Approval execution history is retained' USING ERRCODE='23514';
    END IF;
    IF TG_TABLE_NAME='process_instance' THEN
        IF (to_jsonb(NEW)-ARRAY['version','state','outcome','completed_at']) IS DISTINCT FROM
           (to_jsonb(OLD)-ARRAY['version','state','outcome','completed_at'])
           OR (OLD.outcome IS NOT NULL AND NEW.outcome IS DISTINCT FROM OLD.outcome) THEN
            RAISE EXCEPTION 'Approval instance identity and outcome are immutable' USING ERRCODE='23514';
        END IF;
        old_state:=OLD.state; new_state:=NEW.state;
        IF old_state<>new_state AND NOT ((old_state='STARTED' AND new_state IN ('RUNNING','CANCELLED'))
            OR (old_state='RUNNING' AND new_state IN ('COMPLETED','REJECTED','CANCELLED'))) THEN
            RAISE EXCEPTION 'Invalid process transition' USING ERRCODE='23514';
        END IF;
    ELSE
        IF (to_jsonb(NEW)-ARRAY['version','route_state','completed_at']) IS DISTINCT FROM
           (to_jsonb(OLD)-ARRAY['version','route_state','completed_at']) THEN
            RAISE EXCEPTION 'Approval route identity is immutable' USING ERRCODE='23514';
        END IF;
        old_state:=OLD.route_state; new_state:=NEW.route_state;
        IF old_state<>new_state AND NOT ((old_state='PENDING' AND new_state IN ('ACTIVE','CANCELLED'))
            OR (old_state='ACTIVE' AND new_state IN ('COMPLETED','REJECTED','CANCELLED'))) THEN
            RAISE EXCEPTION 'Invalid route transition' USING ERRCODE='23514';
        END IF;
    END IF;
    IF old_state IN ('COMPLETED','REJECTED','CANCELLED') AND to_jsonb(NEW) IS DISTINCT FROM to_jsonb(OLD) THEN
        RAISE EXCEPTION 'Closed approval aggregate is immutable' USING ERRCODE='23514';
    END IF;
    IF NEW.version < OLD.version OR
       ((to_jsonb(NEW)-'version') IS DISTINCT FROM (to_jsonb(OLD)-'version') AND NEW.version <= OLD.version) THEN
        RAISE EXCEPTION 'Approval aggregate version must increase on change' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER trg_process_lifecycle BEFORE UPDATE OR DELETE ON app.process_instance
FOR EACH ROW EXECUTE FUNCTION app.guard_approval_lifecycle();
CREATE TRIGGER trg_route_lifecycle BEFORE UPDATE OR DELETE ON app.process_route
FOR EACH ROW EXECUTE FUNCTION app.guard_approval_lifecycle();
CREATE TRIGGER trg_instance_no_truncate BEFORE TRUNCATE ON app.process_instance FOR EACH STATEMENT EXECUTE FUNCTION app.guard_approval_history();
CREATE TRIGGER trg_route_no_truncate BEFORE TRUNCATE ON app.process_route FOR EACH STATEMENT EXECUTE FUNCTION app.guard_approval_history();
CREATE TRIGGER trg_step_no_truncate BEFORE TRUNCATE ON app.process_step FOR EACH STATEMENT EXECUTE FUNCTION app.guard_approval_history();

ALTER TABLE app.process_instance ADD CONSTRAINT ck_process_completed_time
    CHECK ((state IN ('COMPLETED','REJECTED','CANCELLED')) = (completed_at IS NOT NULL));
ALTER TABLE app.process_route ADD CONSTRAINT ck_route_completed_time
    CHECK ((route_state IN ('COMPLETED','REJECTED','CANCELLED')) = (completed_at IS NOT NULL)
        AND (completed_at IS NULL OR completed_at >= created_at));
ALTER TABLE app.process_step ADD CONSTRAINT ck_step_lifecycle_time
    CHECK ((state NOT IN ('CONFIRMED','APPROVED','REJECTED','CANCELLED') AND closed_at IS NULL)
        OR (state IN ('CONFIRMED','APPROVED','REJECTED','CANCELLED') AND closed_at IS NOT NULL)),
    ADD CONSTRAINT ck_step_activation_time
    CHECK ((state='PENDING' AND opened_at IS NULL)
        OR (state='CANCELLED')
        OR (state IN ('ACTIVE','CONFIRMED','APPROVED','REJECTED') AND opened_at IS NOT NULL)),
    ADD CONSTRAINT ck_step_time_order CHECK (opened_at IS NULL OR closed_at IS NULL OR closed_at >= opened_at),
    ADD CONSTRAINT ck_step_decision_kind CHECK (
        (state<>'CONFIRMED' OR step_definition_code='PARTY_REVIEW')
        AND (state<>'APPROVED' OR step_definition_code='PARTY_APPROVAL'));

CREATE OR REPLACE FUNCTION app.guard_step_lifecycle() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP='INSERT' THEN
        IF NEW.state NOT IN ('PENDING','ACTIVE') THEN
            RAISE EXCEPTION 'New step cannot be terminal' USING ERRCODE='23514';
        END IF;
        RETURN NEW;
    END IF;
    IF OLD.state IN ('CONFIRMED','APPROVED','REJECTED','CANCELLED') AND to_jsonb(NEW) IS DISTINCT FROM to_jsonb(OLD) THEN
        RAISE EXCEPTION 'Closed approval step is immutable' USING ERRCODE='23514';
    END IF;
    IF OLD.state<>NEW.state AND NOT ((OLD.state='PENDING' AND NEW.state IN ('ACTIVE','CANCELLED'))
       OR (OLD.state='ACTIVE' AND NEW.state IN ('CONFIRMED','APPROVED','REJECTED','CANCELLED'))) THEN
        RAISE EXCEPTION 'Invalid approval step transition' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER trg_step_lifecycle BEFORE INSERT OR UPDATE ON app.process_step
FOR EACH ROW EXECUTE FUNCTION app.guard_step_lifecycle();

-- The service locks the process before mutating routes/steps. Deferred checks
-- see the final local transaction, including decisions and result evidence.
CREATE OR REPLACE FUNCTION app.check_approval_execution() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE p app.process_instance%ROWTYPE; a app.approval_result_operation%ROWTYPE;
        routes integer; positive integer; refused integer;
BEGIN
    SELECT * INTO p FROM app.process_instance WHERE process_instance_id=NEW.process_instance_id FOR UPDATE;
    IF NOT FOUND OR (p.process_definition_code,p.process_definition_version) IS DISTINCT FROM ('CONTRACT_PARTY_APPROVAL_V1'::text,1) THEN RETURN NULL; END IF;
    SELECT count(*),count(*) FILTER (WHERE route_state='COMPLETED'),count(*) FILTER (WHERE route_state='REJECTED')
      INTO routes,positive,refused FROM app.process_route WHERE process_instance_id=p.process_instance_id;
    IF routes<>2 THEN RAISE EXCEPTION 'Fixed process requires exactly two routes' USING ERRCODE='23514'; END IF;
    IF EXISTS (
        SELECT 1 FROM app.process_route r WHERE r.process_instance_id=p.process_instance_id
        AND ((r.route_state IN ('COMPLETED','REJECTED','CANCELLED') AND EXISTS (
            SELECT 1 FROM app.process_step s WHERE s.route_id=r.route_id AND s.state IN ('PENDING','ACTIVE')))
         OR (r.route_state='COMPLETED' AND (
            NOT EXISTS (SELECT 1 FROM app.process_step s WHERE s.route_id=r.route_id AND s.step_definition_code='PARTY_REVIEW')
            OR NOT EXISTS (SELECT 1 FROM app.process_step s WHERE s.route_id=r.route_id AND s.step_definition_code='PARTY_APPROVAL' AND s.state='APPROVED')
            OR EXISTS (SELECT 1 FROM app.process_step s WHERE s.route_id=r.route_id AND s.step_definition_code='PARTY_REVIEW' AND s.state<>'CONFIRMED')))
         OR (r.route_state='REJECTED' AND NOT EXISTS (
            SELECT 1 FROM app.process_step s WHERE s.route_id=r.route_id AND s.state='REJECTED')))
    ) THEN RAISE EXCEPTION 'Route state disagrees with its steps' USING ERRCODE='23514'; END IF;
    IF EXISTS (
        SELECT 1 FROM app.process_step s
        LEFT JOIN app.approval_decision d ON d.step_id=s.step_id
        WHERE s.process_instance_id=p.process_instance_id AND
        (CASE s.state WHEN 'CONFIRMED' THEN d.decision_type IS DISTINCT FROM 'CONFIRM'
            WHEN 'APPROVED' THEN d.decision_type IS DISTINCT FROM 'APPROVE'
            WHEN 'REJECTED' THEN d.decision_type IS DISTINCT FROM 'REJECT'
            ELSE d.step_id IS NOT NULL END)
    ) THEN RAISE EXCEPTION 'Step state disagrees with durable decision' USING ERRCODE='23514'; END IF;
    IF EXISTS (
        SELECT 1 FROM app.process_step s WHERE s.process_instance_id=p.process_instance_id
        AND s.step_definition_code='PARTY_APPROVAL' AND s.state IN ('ACTIVE','APPROVED','REJECTED')
        AND (NOT EXISTS (SELECT 1 FROM app.process_step r WHERE r.route_id=s.route_id AND r.step_definition_code='PARTY_REVIEW')
             OR EXISTS (SELECT 1 FROM app.process_step r WHERE r.route_id=s.route_id AND r.step_definition_code='PARTY_REVIEW' AND r.state<>'CONFIRMED'))
    ) THEN RAISE EXCEPTION 'Final approval requires all reviews confirmed' USING ERRCODE='23514'; END IF;
    SELECT * INTO a FROM app.approval_result_operation WHERE process_instance_id=p.process_instance_id;
    IF p.outcome IS NOT NULL AND (a.workflow_operation_id IS NULL OR a.outcome IS DISTINCT FROM p.outcome) THEN
        RAISE EXCEPTION 'Local outcome requires matching durable result' USING ERRCODE='23514';
    END IF;
    IF a.workflow_operation_id IS NOT NULL AND (
        a.outcome IS DISTINCT FROM p.outcome
        OR (a.customer_route_completed::integer+a.executor_route_completed::integer)<>positive
        OR (a.outcome='APPROVED' AND positive<>2)
        OR (a.outcome='REFUSED' AND refused<>1)
        OR (a.delivery_state='APPLIED' AND a.outcome='APPROVED' AND p.state<>'COMPLETED')
        OR (a.delivery_state='APPLIED' AND a.outcome='REFUSED' AND p.state<>'REJECTED')
    ) THEN RAISE EXCEPTION 'Durable approval result disagrees with actual routes or instance' USING ERRCODE='23514'; END IF;
    IF p.state='COMPLETED' AND (positive<>2 OR a.delivery_state IS DISTINCT FROM 'APPLIED' OR a.outcome IS DISTINCT FROM 'APPROVED') THEN
        RAISE EXCEPTION 'Completed process requires both routes and confirmed applied result' USING ERRCODE='23514';
    END IF;
    IF p.state IN ('COMPLETED','REJECTED','CANCELLED') AND EXISTS (
        SELECT 1 FROM app.process_route WHERE process_instance_id=p.process_instance_id AND route_state IN ('PENDING','ACTIVE')
    ) THEN RAISE EXCEPTION 'Closed process has unfinished routes' USING ERRCODE='23514'; END IF;
    RETURN NULL;
END; $$;
CREATE CONSTRAINT TRIGGER trg_check_approval_instance AFTER INSERT OR UPDATE ON app.process_instance
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION app.check_approval_execution();
CREATE CONSTRAINT TRIGGER trg_check_approval_route AFTER INSERT OR UPDATE ON app.process_route
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION app.check_approval_execution();
CREATE CONSTRAINT TRIGGER trg_check_approval_step AFTER INSERT OR UPDATE ON app.process_step
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION app.check_approval_execution();
CREATE CONSTRAINT TRIGGER trg_check_approval_decision AFTER INSERT ON app.approval_decision
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION app.check_approval_execution();
CREATE CONSTRAINT TRIGGER trg_check_approval_result AFTER INSERT OR UPDATE ON app.approval_result_operation
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION app.check_approval_execution();

CREATE TABLE app.protected_operation_outcome (
  operation_id uuid PRIMARY KEY,
  grant_id uuid NOT NULL,
  access_version bigint NOT NULL CHECK (access_version > 0),
  caller_service_id text NOT NULL,
  resource_scope text NOT NULL,
  recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
  outcome text NOT NULL CHECK (outcome IN ('CONFIRMED_COMPLETED','CONFIRMED_CANCELLED','UNKNOWN')),
  evidence_id uuid,
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT ck_protected_outcome_evidence CHECK
    ((outcome = 'UNKNOWN' AND evidence_id IS NULL) OR (outcome <> 'UNKNOWN' AND evidence_id IS NOT NULL))
);
-- One local durable outcome before release; UNKNOWN retains permit; verify immutable context, fencing and actual response completion.
