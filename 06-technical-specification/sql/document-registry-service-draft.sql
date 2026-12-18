-- Document Registry Service database: draft DDL for review, not a migration.
-- NumberSeries is a DDD aggregate. Its physical sequence/counter representation
-- is intentionally not defined until the fixed number format/rules are approved (S08-Q01).
-- DocumentCard field requiredness is not specified by FR-047; user-supplied fields
-- remain nullable in this draft pending confirmation (S08-Q02).
CREATE SCHEMA IF NOT EXISTS app;

CREATE TABLE app.document_card (
    document_id uuid PRIMARY KEY,
    document_type text,
    document_number text,
    document_date date,
    author_sender text,
    owner_organization_id uuid NOT NULL,
    status text,
    responsible_employee_id uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

-- Immutable result of NumberSeries allocation.
-- The allocation scope is organization + confirmed registered object type.
CREATE TABLE app.internal_registration_number (
    registration_id uuid PRIMARY KEY,
    registered_object_type text NOT NULL,
    registered_object_id uuid NOT NULL,
    owner_organization_id uuid NOT NULL,
    assigned_number text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_internal_number_object
        UNIQUE (registered_object_type, registered_object_id),
    CONSTRAINT uq_internal_number_scope
        UNIQUE (owner_organization_id, registered_object_type, assigned_number)
);

-- External legal number is registered for a confirmed contract object.
-- Its document/contract kind is derived by Document Registry from the owner-confirmed
-- registered_object_type, not accepted as caller-supplied document_type.
CREATE TABLE app.external_legal_number (
    external_number_id uuid PRIMARY KEY,
    registered_object_type text NOT NULL,
    registered_object_id uuid NOT NULL,
    owner_organization_id uuid NOT NULL,
    external_number text NOT NULL,
    source text NOT NULL,
    registered_at date NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_external_number_scope
        UNIQUE (owner_organization_id, registered_object_type, external_number),
    CONSTRAINT uq_external_number_object
        UNIQUE (registered_object_type, registered_object_id)
);

-- Cross-service references (object IDs and employee IDs) have no cross-database FK.
-- ContractDocumentReference is owned and persisted by Contract Service, not here.
-- NumberSeries has no physical sequence table until S08-Q01 is resolved.
-- No files, contents, attachments, versions, correspondence, or EDI are stored.
