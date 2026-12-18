-- Document Registry Service database: draft DDL for review, not a migration.
-- Internal contract numbers are manually entered and owned by Contract / Participation & Accession.
-- DocumentCard field requiredness is not specified by FR-047; user-supplied fields
-- remain nullable text fields in the prototype; no enum catalog/status machine is introduced.
CREATE SCHEMA IF NOT EXISTS app;
-- Infrastructure schema/tables are supplied by shared-infrastructure-v1.0.2.sql (ADR-144).
-- Apply this domain DDL through document-registry-service-bundle.psql.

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

-- Internal contract numbers are entered manually and owned by Contract / Participation & Accession.
-- Document Registry does not generate, allocate or persist internal contract numbers.

-- External legal number is registered by one of the confirmed contracting parties.
-- registered_object_type is confirmed by the owner service; document_type is derived
-- server-side from the confirmed contract/document kind, never supplied by the caller.
-- FR-049: legal identity uses both parties, type, legal date and number (explicit б/н).
-- ADR-146: apply in authoritative owner database only. Same key and same object returns existing row; different object conflicts. Application must resolve conflict atomically and authorize reads. Canonical no-number value is б/н.
CREATE TABLE app.external_legal_number (
    external_number_id uuid NOT NULL,
    CONSTRAINT pk_external_legal_number PRIMARY KEY (external_number_id),
    registered_object_type text NOT NULL,
    registered_object_id uuid NOT NULL,
    registering_organization_id uuid NOT NULL,
    document_type text NOT NULL,
    customer_organization_id uuid NOT NULL,
    executor_organization_id uuid NOT NULL,
    external_number text NOT NULL,
    -- Application canonicalizes explicit no-number marker to б/н; blank is invalid.
    source text NOT NULL,
    external_number_date date NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_external_legal_number_value CHECK (char_length(btrim(external_number)) > 0),
    CONSTRAINT ck_external_legal_number_source CHECK (char_length(btrim(source)) > 0),
    CONSTRAINT ck_external_legal_number_object_type
        CHECK (registered_object_type IN ('TRANSPORT_ORGANIZATION', 'ACCESSION_AGREEMENT')),
    CONSTRAINT uq_external_legal_number_scope
        UNIQUE (customer_organization_id, executor_organization_id, document_type, external_number_date, external_number)
);

-- Supports party-scoped retrieval of external numbers for a confirmed contract object.
CREATE INDEX ix_external_legal_number_object_party
    ON app.external_legal_number
       (registered_object_type, registered_object_id, registering_organization_id);

-- Cross-service references (object IDs and employee IDs) have no cross-database FK.
-- ContractDocumentReference is owned and persisted by Contract Service, not here.
-- Internal contract numbering is outside Document Registry; no NumberSeries or internal number table exists.
-- No files, contents, attachments, versions, correspondence, or EDI are stored.
