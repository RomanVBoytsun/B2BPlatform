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
    outcome text,
    CONSTRAINT ck_process_instance_version
        CHECK (approval_revision > 0 AND process_definition_version > 0),
    CONSTRAINT uq_process_contract_revision UNIQUE (contract_id, approval_revision),
    CONSTRAINT uq_process_instance_contract UNIQUE (process_instance_id, contract_id),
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
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    route_id uuid NOT NULL,
    process_instance_id uuid NOT NULL,
    process_definition_code text NOT NULL,
    process_definition_version integer NOT NULL,
    step_definition_code text NOT NULL,
    sequence_number integer NOT NULL,
    parallel_group text,
    assigned_user_id uuid NOT NULL,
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
