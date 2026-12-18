-- Document Registry Service database: draft DDL for review, not a migration.
-- NumberSeries is a DDD aggregate. Its physical sequence/counter representation
-- is intentionally not defined until fixed number formats/rules are approved (S08-Q01).
-- DocumentCard field requiredness is not specified by FR-047; user-supplied fields
-- remain nullable in this draft pending confirmation (S08-Q02).
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;
-- Physical Outbox and Idempotency-Key tables are not defined in this domain draft;
-- their common/service-specific DDL placement remains open under S08-Q05.

CREATE TABLE app.document_card (
    document_id uuid NOT NULL,
    CONSTRAINT pk_document_card PRIMARY KEY (document_id),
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

-- Indexes for confirmed Document Registry list/read scenarios.
CREATE INDEX ix_document_card_owner_organization_id_document_type
    ON app.document_card (owner_organization_id, document_type);

-- Immutable result of NumberSeries allocation.
-- Each contracting party may have its own number for the same contract object.
CREATE TABLE app.internal_registration_number (
    registration_id uuid NOT NULL,
    CONSTRAINT pk_internal_registration_number PRIMARY KEY (registration_id),
    registered_object_type text NOT NULL,
    registered_object_id uuid NOT NULL,
    numbering_organization_id uuid NOT NULL,
    assigned_number text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_internal_registration_object_type
        CHECK (registered_object_type IN ('TRANSPORT_ORGANIZATION', 'ACCESSION_AGREEMENT')),
    CONSTRAINT uq_internal_registration_number_object_party
        UNIQUE (registered_object_type, registered_object_id, numbering_organization_id),
    CONSTRAINT uq_internal_registration_number_scope
        UNIQUE (numbering_organization_id, registered_object_type, assigned_number)
);

-- External legal number is registered by one of the confirmed contracting parties.
-- registered_object_type is confirmed by the owner service; document_type is derived
-- server-side from the confirmed contract/document kind, never supplied by the caller.
-- FR-049 uniqueness: registering organization + document type + external number.
-- No additional one-number-per-contract constraint is imposed.
CREATE TABLE app.external_legal_number (
    external_number_id uuid NOT NULL,
    CONSTRAINT pk_external_legal_number PRIMARY KEY (external_number_id),
    registered_object_type text NOT NULL,
    registered_object_id uuid NOT NULL,
    registering_organization_id uuid NOT NULL,
    document_type text NOT NULL,
    external_number text NOT NULL,
    source text NOT NULL,
    registered_at date NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_external_legal_number_object_type
        CHECK (registered_object_type IN ('TRANSPORT_ORGANIZATION', 'ACCESSION_AGREEMENT')),
    CONSTRAINT uq_external_legal_number_scope
        UNIQUE (registering_organization_id, document_type, external_number)
);

-- Supports party-scoped retrieval of external numbers for a confirmed contract object.
CREATE INDEX ix_external_legal_number_object_party
    ON app.external_legal_number
       (registered_object_type, registered_object_id, registering_organization_id);

-- Cross-service references (object IDs and employee IDs) have no cross-database FK.
-- ContractDocumentReference is owned and persisted by Contract Service, not here.
-- NumberSeries has no physical sequence table until S08-Q01 is resolved.
-- No files, contents, attachments, versions, correspondence, or EDI are stored.
