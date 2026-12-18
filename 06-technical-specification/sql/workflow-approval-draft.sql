-- Workflow & Approval Service database. Draft only; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.process_instance (
    process_instance_id uuid PRIMARY KEY,
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    contract_id uuid NOT NULL,
    approval_revision integer NOT NULL,
    process_definition_code text NOT NULL CHECK (process_definition_code = 'CONTRACT_PARTY_APPROVAL_V1'),
    process_definition_version integer NOT NULL CHECK (process_definition_version = 1),
    state text NOT NULL,
    started_by_user_id uuid NOT NULL,
    started_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    outcome text,
    CONSTRAINT ck_process_instance_version
        CHECK (approval_revision > 0 AND process_definition_version > 0),
    CONSTRAINT uq_process_contract_revision UNIQUE (contract_id, approval_revision),
    CONSTRAINT uq_process_instance_contract UNIQUE (process_instance_id, contract_id),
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
    CONSTRAINT ck_process_step_order
        CHECK (sequence_number > 0),
    CONSTRAINT ck_process_step_definition
        CHECK (
            (step_definition_code = 'PARTY_REVIEW' AND sequence_number = 1 AND parallel_group = 'REVIEW')
            OR (step_definition_code = 'PARTY_APPROVAL' AND sequence_number = 2 AND parallel_group IS NULL)
        ),
    CONSTRAINT uq_process_step_route_assignee
        UNIQUE (route_id, step_definition_code, assigned_user_id),
    CONSTRAINT ck_process_step_state
        CHECK (state IN ('PENDING', 'ACTIVE', 'APPROVED', 'CONFIRMED', 'REJECTED', 'CANCELLED'))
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
-- Fixed route CONTRACT_PARTY_APPROVAL_V1: PARTY_REVIEW (parallel, sequence 1, all CONFIRM) then PARTY_APPROVAL (single assignee, sequence 2, APPROVE).
