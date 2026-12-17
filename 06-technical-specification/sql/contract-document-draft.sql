-- B2BPlatform PostgreSQL 18.7
-- Draft DDL for Contract and Document Registry service databases.
-- Cross-service references are identifiers only; no cross-database FK.

CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.contract (
    contract_id uuid PRIMARY KEY,
    contract_type text NOT NULL,
    contract_number text,
    internal_number text NOT NULL,
    name text NOT NULL,
    subject text NOT NULL,
    conclusion_date date,
    registration_date date,
    effective_date date,
    valid_from date NOT NULL,
    valid_to date,
    actual_termination_date date,
    status text NOT NULL,
    customer_organization_id uuid NOT NULL,
    executor_organization_id uuid NOT NULL,
    contract_version bigint NOT NULL DEFAULT 1,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_contract_type
        CHECK (contract_type = 'TRANSPORT_ORGANIZATION'),
    CONSTRAINT ck_contract_status
        CHECK (status IN ('DRAFT', 'ON_APPROVAL', 'APPROVED', 'SIGNED', 'COMPLETED', 'CANCELLED')),
    CONSTRAINT ck_contract_term
        CHECK (valid_to IS NULL OR valid_to >= valid_from),
    CONSTRAINT ck_contract_termination
        CHECK (actual_termination_date IS NULL OR actual_termination_date >= valid_from),
    CONSTRAINT ck_contract_parties_different
        CHECK (customer_organization_id <> executor_organization_id),
    CONSTRAINT ck_contract_version_positive
        CHECK (contract_version > 0),
    CONSTRAINT uq_contract_internal_number
        UNIQUE (internal_number)
);

CREATE INDEX ix_contract_customer_status
    ON app.contract (customer_organization_id, status);

CREATE INDEX ix_contract_executor_status
    ON app.contract (executor_organization_id, status);

CREATE TABLE app.contract_party_snapshot (
    snapshot_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL,
    party_organization_id uuid NOT NULL,
    party_role text NOT NULL,
    snapshot_data jsonb NOT NULL,
    captured_at timestamptz NOT NULL,
    CONSTRAINT fk_contract_party_snapshot_contract
        FOREIGN KEY (contract_id) REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    CONSTRAINT ck_contract_party_role
        CHECK (party_role IN ('CUSTOMER', 'EXECUTOR')),
    CONSTRAINT uq_contract_party_snapshot
        UNIQUE (contract_id, party_role)
);

CREATE TABLE app.contract_responsible (
    contract_id uuid NOT NULL,
    party_role text NOT NULL,
    employee_id uuid NOT NULL,
    PRIMARY KEY (contract_id, party_role),
    CONSTRAINT fk_contract_responsible_contract
        FOREIGN KEY (contract_id) REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    CONSTRAINT ck_contract_responsible_role
        CHECK (party_role IN ('CUSTOMER', 'EXECUTOR'))
);

-- Separate Document Registry database: shown in the same draft file for review only.
-- Deploy the following table to the Document Registry service DB, not Contract DB.
CREATE TABLE app.document_card (
    document_id uuid PRIMARY KEY,
    document_type text NOT NULL,
    number text,
    document_date date NOT NULL,
    author_sender text,
    owner_organization_id uuid NOT NULL,
    status text NOT NULL,
    responsible_employee_id uuid,
    contract_id uuid,
    internal_number text,
    external_number text,
    external_number_source text,
    external_number_date date,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX uq_document_internal_number
    ON app.document_card (owner_organization_id, document_type, internal_number)
    WHERE internal_number IS NOT NULL;

CREATE UNIQUE INDEX uq_document_external_number
    ON app.document_card (owner_organization_id, document_type, external_number)
    WHERE external_number IS NOT NULL;

CREATE INDEX ix_document_card_contract
    ON app.document_card (contract_id);

-- Do not deploy Contract and DocumentCard in the same physical database.
-- The shared app schema above is a textual grouping only; split into each service's B3 database.
-- Snapshot JSON shape, status vocabulary, number formats, and document type codes remain subject to approval.
