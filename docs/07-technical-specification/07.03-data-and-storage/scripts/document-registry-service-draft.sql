-- Document Registry Service database: draft DDL for review, not a migration.
-- Internal contract numbers are manually entered and owned by Contract / Participation & Accession.
-- DocumentCard field requiredness is not specified by FR-047; user-supplied fields
-- remain nullable text fields in the prototype; no enum catalog/status machine is introduced.
CREATE SCHEMA IF NOT EXISTS app;
-- Infrastructure schema/tables are supplied by shared-infrastructure-v1.0.4.sql (ADR-144).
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
-- Reservation rows and final identities use the SAME legal uniqueness constraint.
-- Scope and payload canonicalization are verified by the service before calling these functions.
CREATE TABLE app.legal_number_reservation (
    operation_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL,
    owner_organization_id uuid NOT NULL,
    request_payload jsonb NOT NULL CHECK (jsonb_typeof(request_payload)='object' AND COALESCE(length(btrim(request_payload->>'reservationFingerprint')),0)>0),
    -- Immutable canonical intent; reservationFingerprint is attached by service after owner verification.
    state text NOT NULL CHECK (state IN ('RESERVED','COMMITTED','ABORTED')),
    created_at timestamptz NOT NULL DEFAULT now(),
    CHECK (request_payload ?& ARRAY['contractId','ownerOrganizationId','contractVersion','conclusionDate','reservationFingerprint'])
);
CREATE TABLE app.external_legal_number (
    reservation_id uuid REFERENCES app.legal_number_reservation(operation_id),
    external_number_id uuid NOT NULL,
    CONSTRAINT pk_external_legal_number PRIMARY KEY (external_number_id),
    registered_object_type text NOT NULL,
    registered_object_id uuid NOT NULL,
    document_type text NOT NULL,
    customer_registration_key text NOT NULL CHECK (length(btrim(customer_registration_key)) > 0),
    customer_organization_id uuid, -- global ID at registration, if known
    executor_organization_id uuid NOT NULL,
    conclusion_date date NOT NULL,
    external_number text NOT NULL,
    -- Application canonicalizes explicit no-number marker to б/н; blank is invalid.
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_external_legal_number_value CHECK (char_length(btrim(external_number)) > 0),
    CONSTRAINT ck_external_legal_number_object_type
        CHECK (registered_object_type IN ('TRANSPORT_ORGANIZATION', 'ACCESSION_AGREEMENT')),
    CONSTRAINT uq_external_legal_number_legal_identity
        UNIQUE (customer_registration_key, executor_organization_id, document_type, conclusion_date, external_number),
    CONSTRAINT uq_external_legal_number_object
        UNIQUE (external_number_id, registered_object_type, registered_object_id)
);

-- Each party records its own source and external-number date against the shared legal identity.
CREATE TABLE app.external_legal_number_registration (
    registration_id uuid NOT NULL,
    CONSTRAINT pk_external_legal_number_registration PRIMARY KEY (registration_id),
    external_number_id uuid NOT NULL REFERENCES app.external_legal_number(external_number_id),
    registering_organization_id uuid NOT NULL,
    source text NOT NULL,
    external_number_date date NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_external_legal_number_registration_source CHECK (char_length(btrim(source)) > 0),
    CONSTRAINT uq_external_legal_number_registration_party UNIQUE (external_number_id, registering_organization_id)
);

-- Supports party-scoped retrieval of registrations for a confirmed contract object.
CREATE INDEX ix_external_legal_number_object_party
    ON app.external_legal_number_registration (registering_organization_id, external_number_id);

-- Cross-service references (object IDs and employee IDs) have no cross-database FK.
-- ContractDocumentReference is owned and persisted by Contract Service, not here.
-- Internal contract numbering is outside Document Registry; no NumberSeries or internal number table exists.
-- No files, contents, attachments, versions, correspondence, or EDI are stored.

-- A-04: all keys are reserved in ONE transaction; an exception rolls back the
-- whole batch. Duplicate canonical numbers in one request are rejected by UNIQUE.
-- Payload must be the authoritative immutable Contract intent (not a client DTO).
CREATE OR REPLACE FUNCTION app.reserve_contract_legal_numbers(p_operation uuid, p_payload jsonb)
RETURNS void LANGUAGE plpgsql AS $$
DECLARE
    v_existing app.legal_number_reservation%ROWTYPE;
    v_number jsonb;
    v_number_id uuid;
    v_contract uuid := (p_payload->>'contractId')::uuid;
    v_owner uuid := (p_payload->>'ownerOrganizationId')::uuid;
BEGIN
    IF jsonb_typeof(p_payload) IS DISTINCT FROM 'object'
       OR jsonb_typeof(p_payload->'contractVersion') IS DISTINCT FROM 'number'
       OR COALESCE(p_payload->>'contractVersion','') !~ '^[1-9][0-9]*$'
       OR NOT (p_payload ?& ARRAY['contractId','ownerOrganizationId','customerRegistrationKey','customerOrganizationId','conclusionDate','numbers','reservationFingerprint'])
       OR COALESCE(length(btrim(p_payload->>'reservationFingerprint')),0)=0
       OR p_operation IS NULL OR v_contract IS NULL OR v_owner IS NULL
       OR COALESCE(btrim(p_payload->>'customerRegistrationKey'),'') = ''
       OR p_payload->>'conclusionDate' IS NULL THEN
        RAISE EXCEPTION 'Invalid reservation context' USING ERRCODE='23514';
    END IF;
    IF jsonb_typeof(p_payload->'numbers') IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION 'Nonempty reservation required' USING ERRCODE='23514';
    END IF;
    IF jsonb_array_length(p_payload->'numbers') = 0 THEN
        RAISE EXCEPTION 'Nonempty reservation required' USING ERRCODE='23514';
    END IF;
    INSERT INTO app.legal_number_reservation(operation_id,contract_id,owner_organization_id,request_payload,state)
    VALUES(p_operation,v_contract,v_owner,p_payload,'RESERVED')
    ON CONFLICT(operation_id) DO NOTHING;
    IF NOT FOUND THEN
        SELECT * INTO v_existing FROM app.legal_number_reservation WHERE operation_id=p_operation FOR UPDATE;
        IF v_existing.state = 'ABORTED' OR v_existing.request_payload IS DISTINCT FROM p_payload THEN
            RAISE EXCEPTION 'Reservation identity conflict' USING ERRCODE='23514';
        END IF;
        RETURN;
    END IF;
    -- Stable ordering reduces deadlock risk for competing multi-key reservations.
    FOR v_number IN SELECT value FROM jsonb_array_elements(p_payload->'numbers') ORDER BY value->>'externalNumber'
    LOOP
        v_number_id := gen_random_uuid();
        INSERT INTO app.external_legal_number(reservation_id,external_number_id,registered_object_type,registered_object_id,
            document_type,customer_registration_key,customer_organization_id,executor_organization_id,conclusion_date,external_number)
        VALUES(p_operation,v_number_id,'TRANSPORT_ORGANIZATION',v_contract,'TRANSPORT_ORGANIZATION',
            p_payload->>'customerRegistrationKey',(p_payload->>'customerOrganizationId')::uuid,v_owner,
            (p_payload->>'conclusionDate')::date,v_number->>'externalNumber');
        INSERT INTO app.external_legal_number_registration(registration_id,external_number_id,registering_organization_id,source,external_number_date)
        VALUES(gen_random_uuid(),v_number_id,v_owner,v_number->>'source',(v_number->>'externalNumberDate')::date);
    END LOOP;
END;
$$;

-- The service must directly verify an authoritative durable terminal outcome from Contract,
-- matching operation, contract, owner, version, conclusion date and reservationFingerprint.
-- Under one transaction lock the batch, apply settlement, insert one minimal audit
-- Outbox event+delivery per newly published registration (or technical abort fact), then commit.
-- For abort before reserve the service also persists the verified immutable context in request_payload.
-- No new audit fact on a terminal replay; ACK only after commit.
-- Abort before reserve leaves a tombstone; no TTL can release a key.
CREATE OR REPLACE FUNCTION app.settle_contract_legal_numbers(p_operation uuid,p_contract uuid,p_owner uuid,p_outcome text,p_context jsonb)
RETURNS void LANGUAGE plpgsql AS $$
DECLARE v_batch app.legal_number_reservation%ROWTYPE;
BEGIN
    IF jsonb_typeof(p_context) IS DISTINCT FROM 'object'
       OR NOT (p_context ?& ARRAY['contractId','ownerOrganizationId','contractVersion','conclusionDate','reservationFingerprint'])
       OR (p_context->>'contractId')::uuid IS DISTINCT FROM p_contract
       OR (p_context->>'ownerOrganizationId')::uuid IS DISTINCT FROM p_owner
       OR COALESCE(p_context->>'contractVersion','') !~ '^[1-9][0-9]*$'
       OR p_context->>'conclusionDate' IS NULL
       OR COALESCE(length(btrim(p_context->>'reservationFingerprint')),0)=0 THEN
        RAISE EXCEPTION 'Invalid verified settlement context' USING ERRCODE='23514';
    END IF;
    IF p_outcome IS NULL OR p_outcome NOT IN ('COMMITTED','ABORTED') THEN
        RAISE EXCEPTION 'Invalid outcome' USING ERRCODE='23514';
    END IF;
    IF p_outcome='ABORTED' THEN
        INSERT INTO app.legal_number_reservation(operation_id,contract_id,owner_organization_id,request_payload,state)
        VALUES(p_operation,p_contract,p_owner,p_context,'ABORTED') ON CONFLICT(operation_id) DO NOTHING;
    END IF;
    SELECT * INTO v_batch FROM app.legal_number_reservation WHERE operation_id=p_operation FOR UPDATE;
    IF NOT FOUND OR v_batch.contract_id<>p_contract OR v_batch.owner_organization_id<>p_owner THEN
        RAISE EXCEPTION 'Unknown or mismatched reservation' USING ERRCODE='23514';
    END IF;
    IF NOT (v_batch.request_payload @> jsonb_build_object('contractId',p_context->'contractId','ownerOrganizationId',p_context->'ownerOrganizationId','contractVersion',p_context->'contractVersion','conclusionDate',p_context->'conclusionDate','reservationFingerprint',p_context->'reservationFingerprint')) THEN
        RAISE EXCEPTION 'Settlement context conflict' USING ERRCODE='23514';
    END IF;
    IF v_batch.state=p_outcome THEN RETURN; END IF;
    IF v_batch.state<>'RESERVED' THEN
        RAISE EXCEPTION 'Terminal reservation outcome conflict' USING ERRCODE='23514';
    END IF;
    IF p_outcome='COMMITTED' THEN
        UPDATE app.external_legal_number SET reservation_id=NULL WHERE reservation_id=p_operation;
    ELSE
        DELETE FROM app.external_legal_number_registration WHERE external_number_id IN
            (SELECT external_number_id FROM app.external_legal_number WHERE reservation_id=p_operation);
        DELETE FROM app.external_legal_number WHERE reservation_id=p_operation;
    END IF;
    UPDATE app.legal_number_reservation SET state=p_outcome WHERE operation_id=p_operation;
END;
$$;

-- Only this view (and own registering organization scope) is exposed by public reads.
CREATE VIEW app.registered_external_legal_number AS
SELECT * FROM app.external_legal_number WHERE reservation_id IS NULL;

-- State and identity guards. The application role must not bypass these guards.
CREATE OR REPLACE FUNCTION app.guard_legal_number_reservation() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN RAISE EXCEPTION 'Reservation tombstone is durable' USING ERRCODE='23514'; END IF;
    IF NEW.operation_id IS DISTINCT FROM OLD.operation_id OR NEW.contract_id IS DISTINCT FROM OLD.contract_id
       OR NEW.owner_organization_id IS DISTINCT FROM OLD.owner_organization_id
       OR NEW.request_payload IS DISTINCT FROM OLD.request_payload
       OR (OLD.state <> 'RESERVED' AND NEW.state IS DISTINCT FROM OLD.state) THEN
        RAISE EXCEPTION 'Immutable reservation identity or terminal state' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER tr_guard_legal_number_reservation BEFORE UPDATE OR DELETE ON app.legal_number_reservation
FOR EACH ROW EXECUTE FUNCTION app.guard_legal_number_reservation();

CREATE OR REPLACE FUNCTION app.guard_external_legal_number() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF OLD.reservation_id IS NULL THEN RAISE EXCEPTION 'Published legal number is immutable' USING ERRCODE='23514'; END IF;
    IF TG_OP='DELETE' THEN RETURN OLD; END IF;
    IF NEW.reservation_id IS NOT NULL OR (to_jsonb(NEW)-'reservation_id') IS DISTINCT FROM (to_jsonb(OLD)-'reservation_id') THEN
        RAISE EXCEPTION 'Only publication of unchanged reserved number is allowed' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER tr_guard_external_legal_number BEFORE UPDATE OR DELETE ON app.external_legal_number
FOR EACH ROW EXECUTE FUNCTION app.guard_external_legal_number();

CREATE OR REPLACE FUNCTION app.guard_external_legal_number_registration() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP='UPDATE' OR EXISTS (SELECT 1 FROM app.external_legal_number n WHERE n.external_number_id=OLD.external_number_id AND n.reservation_id IS NULL) THEN
        RAISE EXCEPTION 'Published party registration is immutable' USING ERRCODE='23514';
    END IF;
    RETURN OLD;
END; $$;
CREATE TRIGGER tr_guard_external_legal_number_registration BEFORE UPDATE OR DELETE ON app.external_legal_number_registration
FOR EACH ROW EXECUTE FUNCTION app.guard_external_legal_number_registration();

CREATE TABLE app.protected_operation_outcome (
  operation_id uuid PRIMARY KEY,
  grant_id uuid NOT NULL,
  access_version bigint NOT NULL CHECK (access_version > 0),
  caller_service_id text NOT NULL,
  resource_scope text NOT NULL,
  recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
  outcome text NOT NULL CHECK (outcome IN ('CONFIRMED_COMPLETED','CONFIRMED_CANCELLED','UNKNOWN')),
  evidence_id uuid,
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT ck_protected_outcome_evidence CHECK
    ((outcome = 'UNKNOWN' AND evidence_id IS NULL) OR (outcome <> 'UNKNOWN' AND evidence_id IS NOT NULL))
);
-- One local durable outcome before release; UNKNOWN retains permit; verify immutable context, fencing and actual response completion.
