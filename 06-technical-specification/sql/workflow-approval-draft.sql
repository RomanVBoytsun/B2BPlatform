-- Workflow & Approval Service database. Draft only; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.process_instance (
    process_instance_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL,
    contract_version bigint NOT NULL,
    process_definition_code text NOT NULL,
    process_definition_version integer NOT NULL,
    state text NOT NULL,
    started_by_user_id uuid NOT NULL,
    started_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    outcome text,
    CONSTRAINT ck_process_instance_version
        CHECK (contract_version > 0 AND process_definition_version > 0),
    CONSTRAINT ck_process_instance_state
        CHECK (state IN ('STARTED', 'RUNNING', 'COMPLETED', 'REJECTED', 'CANCELLED'))
);
CREATE INDEX ix_process_instance_contract
    ON app.process_instance (contract_id, started_at DESC);

CREATE TABLE app.process_route (
    route_id uuid PRIMARY KEY,
    process_instance_id uuid NOT NULL
        REFERENCES app.process_instance (process_instance_id) ON DELETE RESTRICT,
    organization_id uuid NOT NULL,
    route_state text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    CONSTRAINT ck_process_route_state
        CHECK (route_state IN ('PENDING', 'ACTIVE', 'COMPLETED', 'REJECTED', 'CANCELLED')),
    CONSTRAINT uq_process_route_party
        UNIQUE (process_instance_id, organization_id)
);

CREATE TABLE app.process_step (
    step_id uuid PRIMARY KEY,
    route_id uuid NOT NULL REFERENCES app.process_route (route_id) ON DELETE RESTRICT,
    step_definition_code text NOT NULL,
    sequence_number integer,
    parallel_group text,
    assigned_user_id uuid,
    assigned_role_code text,
    state text NOT NULL,
    opened_at timestamptz,
    closed_at timestamptz,
    CONSTRAINT ck_process_step_order
        CHECK (sequence_number IS NULL OR sequence_number > 0),
    CONSTRAINT ck_process_step_state
        CHECK (state IN ('PENDING', 'ACTIVE', 'APPROVED', 'CONFIRMED', 'REJECTED', 'CANCELLED'))
);
CREATE INDEX ix_process_step_route_state
    ON app.process_step (route_id, state);

CREATE TABLE app.approval_decision (
    decision_id uuid PRIMARY KEY,
    step_id uuid NOT NULL REFERENCES app.process_step (step_id) ON DELETE RESTRICT,
    process_instance_id uuid NOT NULL
        REFERENCES app.process_instance (process_instance_id) ON DELETE RESTRICT,
    contract_id uuid NOT NULL,
    decision_type text NOT NULL,
    participant_user_id uuid NOT NULL,
    comment text,
    decided_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_approval_decision_type
        CHECK (decision_type IN ('APPROVE', 'CONFIRM', 'REJECT')),
    CONSTRAINT uq_approval_decision_per_step
        UNIQUE (step_id)
);
CREATE INDEX ix_approval_decision_contract
    ON app.approval_decision (contract_id, decided_at);

-- Contract/user/organization identifiers are cross-service references.
-- Fixed route definitions, re-decision rules and assignment model require approval before migration.
