-- Document Registry Service database: draft DDL for review, not a migration.
-- Fixed number format and complete document_type/status catalogs remain open.
CREATE SCHEMA IF NOT EXISTS app;

CREATE TABLE app.document_card (
    document_id uuid PRIMARY KEY,
    document_type text NOT NULL,
    document_number text,
    document_date date NOT NULL,
    author_sender text,
    owner_organization_id uuid NOT NULL,
    status text NOT NULL,
    responsible_employee_id uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

-- Number is assigned to a Contract or Accession object by Document Registry.
CREATE TABLE app.internal_registration_number (
    registration_id uuid PRIMARY KEY,
    registered_object_type text NOT NULL,
    registered_object_id uuid NOT NULL,
    owner_organization_id uuid NOT NULL,
    document_type text NOT NULL,
    assigned_number text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_internal_number_object
        UNIQUE (registered_object_type, registered_object_id),
    CONSTRAINT uq_internal_number_scope
        UNIQUE (owner_organization_id, document_type, assigned_number)
);

CREATE TABLE app.external_legal_number (
    external_number_id uuid PRIMARY KEY,
    registered_object_type text NOT NULL,
    registered_object_id uuid NOT NULL,
    owner_organization_id uuid NOT NULL,
    document_type text NOT NULL,
    external_number text NOT NULL,
    source text NOT NULL,
    registered_at date NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_external_number_scope
        UNIQUE (owner_organization_id, document_type, external_number)
);

-- Cross-service references (object IDs and employee IDs) have no cross-database FK.
-- ContractDocumentReference is owned and persisted by Contract Service, not here.
-- No files, contents, attachments, versions, correspondence, or EDI are stored.
