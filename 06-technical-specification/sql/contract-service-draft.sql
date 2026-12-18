-- Contract Service database. Draft only; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.contract (
    contract_id uuid PRIMARY KEY,
    contract_type text NOT NULL CHECK (contract_type = 'TRANSPORT_ORGANIZATION'),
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

CREATE TABLE app.contract_party (
    contract_party_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    party_organization_id uuid NOT NULL,
    party_role text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')),
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_contract_party_role UNIQUE (contract_id, party_role),
    CONSTRAINT uq_contract_party_org UNIQUE (contract_id, party_organization_id)
);

-- One internal number per contract and numbering organization.
-- Under ADR-127 each organization has its own Contract Service database;
-- the local projection contains the number assigned to this database's organization.
CREATE TABLE app.contract_internal_number (
    contract_internal_number_id uuid NOT NULL,
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    numbering_organization_id uuid NOT NULL,
    assigned_number text NOT NULL,
    assigned_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT pk_contract_internal_number PRIMARY KEY (contract_internal_number_id),
    CONSTRAINT uq_contract_internal_number_party UNIQUE (contract_id, numbering_organization_id),
    CONSTRAINT uq_contract_internal_number_value UNIQUE (numbering_organization_id, assigned_number)
);
CREATE INDEX ix_contract_internal_number_contract
    ON app.contract_internal_number (contract_id);

CREATE TABLE app.contract_party_snapshot (
    snapshot_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    party_role text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')),
    snapshot_data jsonb NOT NULL,
    captured_at timestamptz NOT NULL,
    CONSTRAINT uq_contract_party_snapshot UNIQUE (contract_id, party_role)
);

CREATE TABLE app.contract_representative (
    representative_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    party_role text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')),
    representative_data jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_contract_representative_party
    ON app.contract_representative (contract_id, party_role);

CREATE TABLE app.contract_signatory (
    signatory_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    party_role text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')),
    signatory_data jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_contract_signatory_party
    ON app.contract_signatory (contract_id, party_role);

CREATE TABLE app.contract_terms (
    contract_id uuid PRIMARY KEY REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    terms_data jsonb NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE app.contract_responsible (
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    party_role text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')),
    employee_id uuid NOT NULL,
    assigned_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (contract_id, party_role)
);
CREATE INDEX ix_contract_responsible_employee ON app.contract_responsible (employee_id);

CREATE TABLE app.contract_document_reference (
    contract_document_reference_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    document_card_id uuid NOT NULL,
    linked_by_user_id uuid NOT NULL,
    linked_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_contract_document_reference UNIQUE (contract_id, document_card_id)
);
CREATE INDEX ix_contract_document_reference_document
    ON app.contract_document_reference (document_card_id);

CREATE TABLE app.contract_history (
    history_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    change_type text NOT NULL,
    previous_status text,
    new_status text,
    initiated_by_user_id uuid NOT NULL,
    operation_id uuid NOT NULL,
    occurred_at timestamptz NOT NULL DEFAULT now(),
    change_context jsonb
);
CREATE INDEX ix_contract_history_contract_time
    ON app.contract_history (contract_id, occurred_at DESC);

-- Organization, Employee, User, DocumentCard and Workflow IDs are cross-service references; no cross-database FKs.
-- Party-scoped internal numbers are issued by Document Registry and stored in contract_internal_number.
-- Each organization-specific Contract DB stores only the number assigned to its organization under ADR-127; no client-supplied number is accepted.
-- External legal number, source and date are owned by Document Registry and are not persisted here.
-- Representatives/signatories and party snapshots store only details actually present in the contract;
-- exact JSON attributes must be mapped from approved W138-W139 content, not invented.
-- Contract terms contain W140 subject and main terms only; no unapproved structured logistics schema.
-- Workflow owns approval routes/steps; Contract applies its confirmed result and owns contract status.
-- Contract completion does not revoke ClientGrant.
-- Snapshot rows are immutable after SIGNED; history rows are append-only.
