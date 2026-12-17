-- Document Registry Service database: draft DDL for review, not a migration.
CREATE SCHEMA IF NOT EXISTS app;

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

-- owner_organization_id, responsible_employee_id and contract_id are cross-service references.
-- Do not create cross-database foreign keys. Document type/status catalog and number format require approval.
