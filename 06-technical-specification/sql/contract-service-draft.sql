-- Contract Service database: draft DDL for review, not a migration.
CREATE SCHEMA IF NOT EXISTS app;

CREATE TABLE app.contract (
    contract_id uuid PRIMARY KEY,
    contract_type text NOT NULL CHECK (contract_type = 'TRANSPORT_ORGANIZATION'),
    contract_number text,
    internal_number text NOT NULL UNIQUE,
    name text NOT NULL,
    subject text NOT NULL,
    conclusion_date date,
    registration_date date,
    effective_date date,
    valid_from date NOT NULL,
    valid_to date,
    actual_termination_date date,
    status text NOT NULL CHECK (status IN ('DRAFT','ON_APPROVAL','APPROVED','SIGNED','COMPLETED','CANCELLED')),
    customer_organization_id uuid NOT NULL,
    executor_organization_id uuid NOT NULL,
    contract_version bigint NOT NULL DEFAULT 1 CHECK (contract_version > 0),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_contract_term CHECK (valid_to IS NULL OR valid_to >= valid_from),
    CONSTRAINT ck_contract_termination CHECK (actual_termination_date IS NULL OR actual_termination_date >= valid_from),
    CONSTRAINT ck_contract_parties_different CHECK (customer_organization_id <> executor_organization_id)
);

CREATE INDEX ix_contract_customer_status ON app.contract (customer_organization_id, status);
CREATE INDEX ix_contract_executor_status ON app.contract (executor_organization_id, status);

CREATE TABLE app.contract_party_snapshot (
    snapshot_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    party_organization_id uuid NOT NULL,
    party_role text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')),
    snapshot_data jsonb NOT NULL,
    captured_at timestamptz NOT NULL,
    CONSTRAINT uq_contract_party_snapshot UNIQUE (contract_id, party_role)
);

CREATE TABLE app.contract_responsible (
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    party_role text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')),
    employee_id uuid NOT NULL,
    PRIMARY KEY (contract_id, party_role)
);

-- Cross-service organization_id and employee_id are references only; no cross-DB FK.
-- Snapshot JSON structure, exact status rules, numbering and update permissions require approval.
