-- Contract Service database. Draft only; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.contract (
    contract_id uuid PRIMARY KEY,
    contract_type text NOT NULL CHECK (contract_type = 'TRANSPORT_ORGANIZATION'),
    creation_mode text NOT NULL DEFAULT 'NEW' CHECK (creation_mode IN ('NEW','CONCLUDED')),
    proposed_external_numbers jsonb NOT NULL DEFAULT '[]'::jsonb CHECK (jsonb_typeof(proposed_external_numbers) = 'array'),
    internal_number text,
    owner_organization_id uuid NOT NULL,
    name text NOT NULL,
    subject text NOT NULL,
    conclusion_date date,
    registration_date date,
    effective_date date,
    valid_from date NOT NULL,
    valid_to date,
    actual_termination_date date,
    status text NOT NULL CHECK (status IN ('DRAFT','ON_APPROVAL','APPROVED','SIGNED','COMPLETED','CANCELLED')),
    signed_at timestamptz,
    customer_legal_details jsonb, -- structured draft source only for an unlinked CUSTOMER
    customer_counterparty_id uuid NOT NULL,
    customer_organization_id uuid, -- global ID captured at creation; current ID resolved via Counterparty
    executor_organization_id uuid NOT NULL,
    contract_version integer NOT NULL DEFAULT 1 CHECK (contract_version > 0),
    approval_revision integer NOT NULL DEFAULT 1 CHECK (approval_revision > 0),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_contract_customer_legal_details CHECK (customer_legal_details IS NULL OR (
        jsonb_typeof(customer_legal_details)='object'
        AND customer_legal_details ?& ARRAY['subjectType','countryCode','registrationKey','inn','legalName','legalAddress']
        AND customer_legal_details - ARRAY['subjectType','countryCode','registrationKey','inn','legalName','legalAddress']='{}'::jsonb
        AND jsonb_typeof(customer_legal_details->'subjectType')='string'
        AND customer_legal_details->>'subjectType' IN ('LEGAL_ENTITY','SOLE_PROPRIETOR')
        AND jsonb_typeof(customer_legal_details->'countryCode')='string'
        AND customer_legal_details->>'countryCode'='RU'
        AND jsonb_typeof(customer_legal_details->'registrationKey')='string'
        AND char_length(btrim(customer_legal_details->>'registrationKey')) BETWEEN 1 AND 20
        AND jsonb_typeof(customer_legal_details->'inn')='string' AND length(btrim(customer_legal_details->>'inn'))>0
        AND jsonb_typeof(customer_legal_details->'legalName')='string' AND length(btrim(customer_legal_details->>'legalName'))>0
        AND jsonb_typeof(customer_legal_details->'legalAddress')='string' AND length(btrim(customer_legal_details->>'legalAddress'))>0
    )),
    CONSTRAINT ck_contract_term CHECK (valid_to IS NULL OR valid_to >= valid_from),
    CONSTRAINT ck_contract_termination CHECK (actual_termination_date IS NULL OR actual_termination_date >= valid_from),
    CONSTRAINT ck_contract_parties_different CHECK (customer_organization_id <> executor_organization_id),
    CONSTRAINT ck_contract_owner_is_party CHECK (owner_organization_id = executor_organization_id),
    CONSTRAINT ck_contract_internal_number_nonempty CHECK (internal_number IS NULL OR char_length(btrim(internal_number)) > 0),
    CONSTRAINT ck_contract_concluded_no_workflow CHECK (creation_mode <> 'CONCLUDED' OR status NOT IN ('ON_APPROVAL','APPROVED')),
    CONSTRAINT ck_contract_signed_no_proposals CHECK (status NOT IN ('SIGNED','COMPLETED') OR proposed_external_numbers = '[]'::jsonb),
    CONSTRAINT ck_contract_signed_internal_number CHECK (status NOT IN ('SIGNED', 'COMPLETED') OR internal_number IS NOT NULL),
    CONSTRAINT ck_contract_signed_conclusion_date CHECK (status NOT IN ('SIGNED', 'COMPLETED') OR conclusion_date IS NOT NULL),
    CONSTRAINT ck_contract_signed_at_consistency CHECK ((status IN ('SIGNED', 'COMPLETED')) = (signed_at IS NOT NULL))
);
-- Durable coordination intent; only the Contract service writes via markContractSigned.
CREATE TABLE app.contract_signing_operation (
    operation_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id),
    contract_version integer NOT NULL CHECK (contract_version > 0),
    conclusion_date date NOT NULL,
    customer_registration_key text NOT NULL CHECK (length(btrim(customer_registration_key)) BETWEEN 1 AND 20 AND customer_registration_key=btrim(customer_registration_key)),
    proposed_numbers jsonb NOT NULL CHECK (jsonb_typeof(proposed_numbers) = 'array'),
    reservation_fingerprint text NOT NULL CHECK (length(btrim(reservation_fingerprint))>0),
    state text NOT NULL CHECK (state IN ('PREPARING','RESERVED','COMMITTED','ABORTED')),
    settled_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    CHECK (settled_at IS NULL OR (state IN ('COMMITTED','ABORTED') AND settled_at>=created_at))
);
CREATE UNIQUE INDEX uq_contract_signing_active ON app.contract_signing_operation(contract_id)
    WHERE state IN ('PREPARING','RESERVED');
CREATE UNIQUE INDEX uq_contract_signing_committed ON app.contract_signing_operation(contract_id) WHERE state='COMMITTED';
CREATE OR REPLACE FUNCTION app.guard_contract_creation()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.status <> 'DRAFT' OR NEW.signed_at IS NOT NULL THEN
        RAISE EXCEPTION 'Contract must be created in DRAFT' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END;
$$;
CREATE TRIGGER trg_contract_creation_draft BEFORE INSERT ON app.contract
FOR EACH ROW EXECUTE FUNCTION app.guard_contract_creation();

CREATE OR REPLACE FUNCTION app.bump_contract_version()
RETURNS trigger
LANGUAGE plpgsql
AS $contract_version$
BEGIN
    NEW.contract_version := OLD.contract_version + 1;
    NEW.updated_at := now();
    RETURN NEW;
END;
$contract_version$;

CREATE TRIGGER trg_contract_bump_version
BEFORE UPDATE ON app.contract
FOR EACH ROW
EXECUTE FUNCTION app.bump_contract_version();

CREATE OR REPLACE FUNCTION app.enforce_contract_signed_number_immutability()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.creation_mode IS DISTINCT FROM OLD.creation_mode
       OR NEW.contract_id IS DISTINCT FROM OLD.contract_id
       OR NEW.contract_type IS DISTINCT FROM OLD.contract_type
       OR NEW.owner_organization_id IS DISTINCT FROM OLD.owner_organization_id
       OR NEW.customer_counterparty_id IS DISTINCT FROM OLD.customer_counterparty_id
       OR NEW.customer_organization_id IS DISTINCT FROM OLD.customer_organization_id
       OR NEW.executor_organization_id IS DISTINCT FROM OLD.executor_organization_id THEN
        RAISE EXCEPTION 'Contract owner and parties are immutable'
            USING ERRCODE = '23514';
    END IF;
    IF NEW.status IS DISTINCT FROM OLD.status AND NOT (
        (OLD.status = 'DRAFT' AND NEW.status = 'CANCELLED')
        OR (OLD.status = 'DRAFT' AND OLD.creation_mode = 'NEW' AND NEW.status = 'ON_APPROVAL')
        OR (OLD.status = 'DRAFT' AND OLD.creation_mode = 'CONCLUDED' AND NEW.status = 'SIGNED')
        OR (OLD.status = 'ON_APPROVAL' AND NEW.status IN ('DRAFT','APPROVED','CANCELLED'))
        OR (OLD.status = 'APPROVED' AND NEW.status IN ('SIGNED','CANCELLED'))
        OR (OLD.status = 'SIGNED' AND NEW.status = 'COMPLETED')
    ) THEN RAISE EXCEPTION 'Invalid contract transition' USING ERRCODE='23514'; END IF;
    IF OLD.status = 'ON_APPROVAL' AND NEW.status = 'DRAFT'
        AND NEW.approval_revision <> OLD.approval_revision + 1 THEN
        RAISE EXCEPTION 'Return for rework requires new revision' USING ERRCODE='23514';
    END IF;
    IF OLD.status<>'SIGNED' AND EXISTS (
        SELECT 1 FROM app.contract_signing_operation op WHERE op.contract_id=OLD.contract_id AND op.state IN ('PREPARING','RESERVED')
    ) AND NEW.status<>'SIGNED' THEN
        RAISE EXCEPTION 'Conflicting change while signing operation is pending' USING ERRCODE='23514';
    END IF;
    IF NEW.status = 'SIGNED' AND OLD.status <> 'SIGNED'
        AND NOT EXISTS (
            SELECT 1 FROM app.contract_signing_operation op
            WHERE op.contract_id=OLD.contract_id AND op.contract_version=OLD.contract_version
              AND ((OLD.proposed_external_numbers='[]'::jsonb AND op.state='PREPARING')
                   OR (OLD.proposed_external_numbers<>'[]'::jsonb AND op.state='RESERVED'))
              AND op.conclusion_date=NEW.conclusion_date
              AND op.proposed_numbers=OLD.proposed_external_numbers
        ) THEN
        RAISE EXCEPTION 'Signing with proposed numbers requires confirmed reservation; all signing requires exact prepared operation' USING ERRCODE='23514';
    END IF;
    -- An accepted launch binds the exact card version, including while still DRAFT.
    IF OLD.status='DRAFT' AND EXISTS (SELECT 1 FROM app.contract_approval_cycle ac WHERE ac.contract_id=OLD.contract_id AND ac.approval_revision=OLD.approval_revision AND ac.phase IN ('LAUNCH_PENDING','ACTIVE','CANCEL_PENDING')) THEN
        IF NEW.status NOT IN ('ON_APPROVAL','CANCELLED') OR
           (to_jsonb(NEW)-ARRAY['status','contract_version','updated_at']) IS DISTINCT FROM (to_jsonb(OLD)-ARRAY['status','contract_version','updated_at']) THEN
            RAISE EXCEPTION 'Card version is frozen during approval launch' USING ERRCODE='23514';
        END IF;
    END IF;
    IF NEW.customer_legal_details IS DISTINCT FROM OLD.customer_legal_details AND (OLD.status<>'DRAFT' OR NEW.status<>'DRAFT' OR EXISTS (SELECT 1 FROM app.contract_approval_cycle ac WHERE ac.contract_id=OLD.contract_id AND ac.phase IN ('LAUNCH_PENDING','ACTIVE','CANCEL_PENDING'))) THEN
        RAISE EXCEPTION 'Customer legal details editable only in unfrozen DRAFT' USING ERRCODE='23514';
    END IF;
    IF OLD.status IN ('ON_APPROVAL', 'APPROVED') THEN
        IF NEW.name IS DISTINCT FROM OLD.name
           OR NEW.subject IS DISTINCT FROM OLD.subject
           OR NEW.registration_date IS DISTINCT FROM OLD.registration_date
           OR NEW.effective_date IS DISTINCT FROM OLD.effective_date
           OR NEW.valid_from IS DISTINCT FROM OLD.valid_from
           OR NEW.valid_to IS DISTINCT FROM OLD.valid_to
           OR (NEW.approval_revision IS DISTINCT FROM OLD.approval_revision AND NOT (OLD.status = 'ON_APPROVAL' AND NEW.status = 'DRAFT' AND NEW.approval_revision = OLD.approval_revision + 1)) THEN
            RAISE EXCEPTION 'Only internal_number, conclusion_date and proposed external numbers may change after approval submission'
                USING ERRCODE = '23514';
        END IF;
    END IF;
    IF OLD.status = 'CANCELLED' OR OLD.status = 'COMPLETED' THEN
        IF (to_jsonb(NEW)-ARRAY['contract_version','updated_at']) IS DISTINCT FROM (to_jsonb(OLD)-ARRAY['contract_version','updated_at']) THEN
            RAISE EXCEPTION 'Terminal contract content is immutable' USING ERRCODE = '23514';
        END IF;
    END IF;
    IF NEW.actual_termination_date IS DISTINCT FROM OLD.actual_termination_date
       AND NOT (OLD.status='SIGNED' AND NEW.status='COMPLETED') THEN
        RAISE EXCEPTION 'Actual termination date may change only upon completion' USING ERRCODE = '23514';
    END IF;
    IF OLD.signed_at IS NOT NULL THEN
        IF NEW.internal_number IS DISTINCT FROM OLD.internal_number
           OR NEW.signed_at IS DISTINCT FROM OLD.signed_at
           OR NEW.name IS DISTINCT FROM OLD.name
           OR NEW.subject IS DISTINCT FROM OLD.subject
           OR NEW.conclusion_date IS DISTINCT FROM OLD.conclusion_date
           OR NEW.registration_date IS DISTINCT FROM OLD.registration_date
           OR NEW.effective_date IS DISTINCT FROM OLD.effective_date
           OR NEW.valid_from IS DISTINCT FROM OLD.valid_from
           OR NEW.valid_to IS DISTINCT FROM OLD.valid_to
           OR NEW.approval_revision IS DISTINCT FROM OLD.approval_revision
           OR NEW.customer_counterparty_id IS DISTINCT FROM OLD.customer_counterparty_id
       OR NEW.customer_organization_id IS DISTINCT FROM OLD.customer_organization_id
           OR NEW.executor_organization_id IS DISTINCT FROM OLD.executor_organization_id THEN
            RAISE EXCEPTION 'Signed contract terms and parties are immutable'
                USING ERRCODE = '23514';
        END IF;
        IF NEW.status IS DISTINCT FROM OLD.status
           AND NOT (OLD.status = 'SIGNED' AND NEW.status = 'COMPLETED') THEN
            RAISE EXCEPTION 'Invalid status change for signed contract'
                USING ERRCODE = '23514';
        END IF;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_contract_signed_number_immutability
BEFORE UPDATE ON app.contract
FOR EACH ROW
EXECUTE FUNCTION app.enforce_contract_signed_number_immutability();

CREATE OR REPLACE FUNCTION app.prevent_signed_contract_child_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $fn$
DECLARE
    v_contract_id uuid;
    v_signed_at timestamptz;
    v_status text;
BEGIN
    IF TG_OP = 'UPDATE' AND NEW.contract_id IS DISTINCT FROM OLD.contract_id THEN
        RAISE EXCEPTION 'Contract child cannot be reassigned to another contract'
            USING ERRCODE = '23514';
    END IF;
    IF TG_OP = 'DELETE' THEN
        v_contract_id := OLD.contract_id;
    ELSE
        v_contract_id := NEW.contract_id;
    END IF;
    SELECT signed_at, status INTO STRICT v_signed_at, v_status
      FROM app.contract
     WHERE contract_id = v_contract_id
     FOR UPDATE;
    IF v_signed_at IS NOT NULL OR v_status IN ('CANCELLED','COMPLETED') THEN
        RAISE EXCEPTION 'Signed or terminal contract content is immutable'
            USING ERRCODE = '23514';
    END IF;
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$fn$;

CREATE OR REPLACE FUNCTION app.prevent_approved_contract_content_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $fn$
DECLARE
    v_contract_id uuid;
    v_status text;
BEGIN
    IF TG_TABLE_NAME = 'contract_party' AND TG_OP IN ('UPDATE', 'DELETE') THEN
        RAISE EXCEPTION 'Contract parties are immutable after creation'
            USING ERRCODE = '23514';
    END IF;
    IF TG_OP = 'UPDATE' AND NEW.contract_id IS DISTINCT FROM OLD.contract_id THEN
        RAISE EXCEPTION 'Contract child cannot be reassigned to another contract'
            USING ERRCODE = '23514';
    END IF;
    IF TG_OP = 'DELETE' THEN
        v_contract_id := OLD.contract_id;
    ELSE
        v_contract_id := NEW.contract_id;
    END IF;
    SELECT status INTO STRICT v_status
      FROM app.contract
     WHERE contract_id = v_contract_id
     FOR UPDATE;
    IF v_status IN ('ON_APPROVAL', 'APPROVED', 'SIGNED', 'COMPLETED','CANCELLED') OR EXISTS (SELECT 1 FROM app.contract_approval_cycle ac WHERE ac.contract_id=v_contract_id AND ac.phase IN ('LAUNCH_PENDING','ACTIVE','CANCEL_PENDING')) OR EXISTS (SELECT 1 FROM app.contract_signing_operation op WHERE op.contract_id=v_contract_id AND op.state IN ('PREPARING','RESERVED')) THEN
        RAISE EXCEPTION 'Contract content is frozen after approval submission'
            USING ERRCODE = '23514';
    END IF;
    IF TG_OP = 'DELETE' THEN
        RETURN OLD;
    END IF;
    RETURN NEW;
END;
$fn$;

CREATE OR REPLACE FUNCTION app.prevent_contract_content_truncate()
RETURNS trigger
LANGUAGE plpgsql
AS $fn$
BEGIN
    RAISE EXCEPTION 'Contract content tables cannot be truncated'
        USING ERRCODE = '23514';
    RETURN NULL;
END;
$fn$;

CREATE INDEX ix_contract_customer_status ON app.contract (owner_organization_id, customer_counterparty_id, status);
CREATE INDEX ix_contract_executor_status ON app.contract (executor_organization_id, status);

CREATE TABLE app.contract_party (
    contract_party_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    party_organization_id uuid,
    party_counterparty_id uuid,
    party_role text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')),
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_contract_party_reference CHECK ((party_role = 'CUSTOMER' AND party_counterparty_id IS NOT NULL) OR (party_role = 'EXECUTOR' AND party_counterparty_id IS NULL AND party_organization_id IS NOT NULL)),
    CONSTRAINT uq_contract_party_role UNIQUE (contract_id, party_role),
    CONSTRAINT uq_contract_party_org UNIQUE (contract_id, party_organization_id)
);

CREATE TRIGGER trg_contract_party_signed_immutable
BEFORE INSERT OR UPDATE OR DELETE ON app.contract_party
FOR EACH ROW EXECUTE FUNCTION app.prevent_signed_contract_child_mutation();

CREATE TRIGGER trg_contract_party_approval_frozen
BEFORE INSERT OR UPDATE OR DELETE ON app.contract_party
FOR EACH ROW EXECUTE FUNCTION app.prevent_approved_contract_content_mutation();

CREATE TRIGGER trg_contract_party_no_truncate
BEFORE TRUNCATE ON app.contract_party
FOR EACH STATEMENT EXECUTE FUNCTION app.prevent_contract_content_truncate();

CREATE OR REPLACE FUNCTION app.enforce_contract_party_role_scope()
RETURNS trigger
LANGUAGE plpgsql
AS $party_scope$
DECLARE
    v_customer uuid;
    v_counterparty uuid;
    v_executor uuid;
BEGIN
    SELECT customer_organization_id, customer_counterparty_id, executor_organization_id
      INTO STRICT v_customer, v_counterparty, v_executor
      FROM app.contract
     WHERE contract_id = NEW.contract_id
     FOR KEY SHARE;

    IF (NEW.party_role = 'CUSTOMER' AND (NEW.party_organization_id IS DISTINCT FROM v_customer OR NEW.party_counterparty_id IS DISTINCT FROM v_counterparty))
       OR (NEW.party_role = 'EXECUTOR' AND NEW.party_organization_id IS DISTINCT FROM v_executor) THEN
        RAISE EXCEPTION 'ContractParty organization does not match its contract role'
            USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$party_scope$;

CREATE TRIGGER trg_contract_party_role_scope
BEFORE INSERT OR UPDATE OF contract_id, party_organization_id, party_counterparty_id, party_role
ON app.contract_party
FOR EACH ROW EXECUTE FUNCTION app.enforce_contract_party_role_scope();

-- The manually entered internal_number is stored directly on app.contract.
-- It may be absent/edited by owner_organization_id until SIGNED; signing requires a non-empty value.

CREATE TABLE app.contract_party_snapshot (
    snapshot_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    party_role text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')),
    snapshot_data jsonb NOT NULL,
    captured_at timestamptz NOT NULL,
    CONSTRAINT ck_contract_party_snapshot_shape CHECK (
        jsonb_typeof(snapshot_data) = 'object'
        AND snapshot_data ?& ARRAY['organizationId','subjectType','countryCode','registrationKey','inn','legalName','legalAddress']
        AND (jsonb_typeof(snapshot_data->'organizationId') = 'string' OR (party_role = 'CUSTOMER' AND jsonb_typeof(snapshot_data->'organizationId') = 'null'))
        AND jsonb_typeof(snapshot_data->'subjectType') = 'string'
        AND snapshot_data->>'subjectType' IN ('LEGAL_ENTITY','SOLE_PROPRIETOR')
        AND snapshot_data->>'countryCode' = 'RU'
        AND jsonb_typeof(snapshot_data->'registrationKey') = 'string'
        AND char_length(btrim(snapshot_data->>'registrationKey')) > 0
        AND jsonb_typeof(snapshot_data->'inn') = 'string'
        AND char_length(btrim(snapshot_data->>'inn')) > 0
        AND jsonb_typeof(snapshot_data->'legalName') = 'string'
        AND char_length(btrim(snapshot_data->>'legalName')) > 0
        AND jsonb_typeof(snapshot_data->'legalAddress') = 'string'
        AND char_length(btrim(snapshot_data->>'legalAddress')) > 0
        AND snapshot_data - ARRAY['organizationId','subjectType','countryCode','registrationKey','inn','legalName','legalAddress'] = '{}'::jsonb
    ),
    CONSTRAINT uq_contract_party_snapshot UNIQUE (contract_id, party_role)
);

CREATE TRIGGER trg_contract_party_snapshot_signed_immutable
BEFORE INSERT OR UPDATE OR DELETE ON app.contract_party_snapshot
FOR EACH ROW EXECUTE FUNCTION app.prevent_signed_contract_child_mutation();

CREATE TRIGGER trg_contract_party_snapshot_no_truncate
BEFORE TRUNCATE ON app.contract_party_snapshot
FOR EACH STATEMENT EXECUTE FUNCTION app.prevent_contract_content_truncate();

CREATE TABLE app.contract_representative (
    representative_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    party_role text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')),
    representative_data jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_contract_representative_party
    ON app.contract_representative (contract_id, party_role);

CREATE TRIGGER trg_contract_representative_signed_immutable
BEFORE INSERT OR UPDATE OR DELETE ON app.contract_representative
FOR EACH ROW EXECUTE FUNCTION app.prevent_signed_contract_child_mutation();

CREATE TRIGGER trg_contract_representative_no_truncate
BEFORE TRUNCATE ON app.contract_representative
FOR EACH STATEMENT EXECUTE FUNCTION app.prevent_contract_content_truncate();

CREATE TRIGGER trg_contract_representative_approval_frozen
BEFORE INSERT OR UPDATE OR DELETE ON app.contract_representative
FOR EACH ROW EXECUTE FUNCTION app.prevent_approved_contract_content_mutation();

CREATE TABLE app.contract_signatory (
    signatory_id uuid PRIMARY KEY,
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    party_role text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')),
    signatory_data jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_contract_signatory_party
    ON app.contract_signatory (contract_id, party_role);

CREATE TRIGGER trg_contract_signatory_signed_immutable
BEFORE INSERT OR UPDATE OR DELETE ON app.contract_signatory
FOR EACH ROW EXECUTE FUNCTION app.prevent_signed_contract_child_mutation();

CREATE TRIGGER trg_contract_signatory_no_truncate
BEFORE TRUNCATE ON app.contract_signatory
FOR EACH STATEMENT EXECUTE FUNCTION app.prevent_contract_content_truncate();

CREATE TRIGGER trg_contract_signatory_approval_frozen
BEFORE INSERT OR UPDATE OR DELETE ON app.contract_signatory
FOR EACH ROW EXECUTE FUNCTION app.prevent_approved_contract_content_mutation();

CREATE TABLE app.contract_terms (
    contract_id uuid PRIMARY KEY REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    subject text NOT NULL CHECK (char_length(btrim(subject)) > 0),
    main_conditions text NOT NULL CHECK (char_length(btrim(main_conditions)) > 0),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_contract_terms_signed_immutable
BEFORE INSERT OR UPDATE OR DELETE ON app.contract_terms
FOR EACH ROW EXECUTE FUNCTION app.prevent_signed_contract_child_mutation();

CREATE TRIGGER trg_contract_terms_no_truncate
BEFORE TRUNCATE ON app.contract_terms
FOR EACH STATEMENT EXECUTE FUNCTION app.prevent_contract_content_truncate();

CREATE TRIGGER trg_contract_terms_approval_frozen
BEFORE INSERT OR UPDATE OR DELETE ON app.contract_terms
FOR EACH ROW EXECUTE FUNCTION app.prevent_approved_contract_content_mutation();

CREATE TABLE app.contract_responsible (
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id) ON DELETE RESTRICT,
    party_role text NOT NULL CHECK (party_role IN ('CUSTOMER','EXECUTOR')),
    employee_id uuid NOT NULL,
    display_name text NOT NULL CHECK (length(btrim(display_name))>0),
    assigned_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (contract_id, party_role)
);
CREATE TRIGGER trg_contract_responsible_signed_immutable
BEFORE INSERT OR UPDATE OR DELETE ON app.contract_responsible
FOR EACH ROW EXECUTE FUNCTION app.prevent_signed_contract_child_mutation();

CREATE TRIGGER trg_contract_responsible_approval_frozen
BEFORE INSERT OR UPDATE OR DELETE ON app.contract_responsible
FOR EACH ROW EXECUTE FUNCTION app.prevent_approved_contract_content_mutation();

CREATE TRIGGER trg_contract_responsible_no_truncate
BEFORE TRUNCATE ON app.contract_responsible
FOR EACH STATEMENT EXECUTE FUNCTION app.prevent_contract_content_truncate();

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
    initiated_by_type text NOT NULL CHECK (initiated_by_type IN ('USER','SYSTEM')),
    initiated_by_user_id uuid,
    operation_id uuid NOT NULL,
    occurred_at timestamptz NOT NULL DEFAULT now(),
    change_context jsonb,
    CONSTRAINT ck_contract_history_initiator CHECK (
        (initiated_by_type='USER' AND initiated_by_user_id IS NOT NULL)
        OR (initiated_by_type='SYSTEM' AND initiated_by_user_id IS NULL
            AND previous_status IS NOT DISTINCT FROM 'SIGNED'
            AND new_status IS NOT DISTINCT FROM 'COMPLETED')
    )
);
CREATE INDEX ix_contract_history_contract_time
    ON app.contract_history (contract_id, occurred_at DESC);
CREATE UNIQUE INDEX uq_contract_history_completion
    ON app.contract_history (contract_id)
    WHERE previous_status='SIGNED' AND new_status='COMPLETED';

CREATE OR REPLACE FUNCTION app.prevent_contract_history_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $fn$
BEGIN
    RAISE EXCEPTION 'Contract history is append-only'
        USING ERRCODE = '23514';
    RETURN NULL;
END;
$fn$;

CREATE TRIGGER trg_contract_history_append_only
BEFORE UPDATE OR DELETE ON app.contract_history
FOR EACH ROW EXECUTE FUNCTION app.prevent_contract_history_mutation();

CREATE TRIGGER trg_contract_history_no_truncate
BEFORE TRUNCATE ON app.contract_history
FOR EACH STATEMENT EXECUTE FUNCTION app.prevent_contract_history_mutation();

-- Organization, Employee, User, DocumentCard and Workflow IDs are cross-service references; no cross-database FKs.
-- The contract's manually entered internal_number is stored directly on app.contract; Document Registry does not issue or store it.
-- One internal_number belongs to owner_organization_id; it may be absent/edited until signing and is frozen with the signed contract.
-- External legal number, source and date are owned by Document Registry and are not persisted here.
-- Representatives/signatories and party snapshots store only details actually present in the contract;
-- exact JSON attributes must be mapped from approved W138-W139 content, not invented.
-- Contract terms contain W140 subject and main terms only; no unapproved structured logistics schema.
-- Workflow owns approval routes/steps; Contract applies its confirmed result and owns contract status.
-- Contract completion does not revoke ClientGrant.
-- Contract terms, parties, representatives, signatories, responsible assignments and snapshots are frozen after approval submission or signing as defined by their guards; history rows are append-only.

-- Durable document registration with independent status polling and same external idempotency key.
CREATE TABLE app.contract_document_registration_operation (
  operation_id uuid PRIMARY KEY,
  contract_id uuid NOT NULL REFERENCES app.contract(contract_id),
  owner_organization_id uuid NOT NULL,
  initiated_by_user_id uuid NOT NULL,
  idempotency_key text NOT NULL,
  request_fingerprint text NOT NULL,
  document_card_id uuid,
  state text NOT NULL CHECK (state IN ('ACCEPTED','LINK_PENDING','LINKED','FAILED')),
  version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT uq_contract_document_register_key UNIQUE (owner_organization_id, initiated_by_user_id, idempotency_key),
  CONSTRAINT ck_contract_document_linked CHECK ((state IN ('LINK_PENDING','LINKED')) = (document_card_id IS NOT NULL))
);
CREATE INDEX ix_contract_doc_register_contract ON app.contract_document_registration_operation(contract_id, state);
-- Signing operation is the owner of the durable COMMITTED/ABORTED fact.
-- Registry holds authoritative legal-number reservations and settlement, without TTL.
-- Never release a reservation or mark FAILED on an unknown remote outcome.

-- Durable Contract-side approval coordination (one intent per revision).
-- Owner and parties are verified prior to insertion; the authoritative customer ID
-- is captured from Counterparty, not blindly copied from a client.
CREATE TABLE app.contract_approval_cycle (
    contract_id uuid NOT NULL REFERENCES app.contract(contract_id),
    approval_revision integer NOT NULL CHECK (approval_revision > 0),
    launch_operation_id uuid NOT NULL UNIQUE,
    launch_contract_version integer NOT NULL CHECK (launch_contract_version>0),
    initiated_by_user_id uuid NOT NULL,
    customer_organization_id uuid NOT NULL,
    executor_organization_id uuid NOT NULL,
    process_instance_id uuid UNIQUE,
    phase text NOT NULL CHECK (phase IN ('LAUNCH_PENDING','ACTIVE','CANCEL_PENDING','TERMINAL')),
    cancellation_operation_id uuid UNIQUE,
    cancellation_receipt jsonb,
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY(contract_id,approval_revision),
    CHECK (customer_organization_id<>executor_organization_id),
    CHECK (phase<>'ACTIVE' OR process_instance_id IS NOT NULL),
    CHECK (phase<>'CANCEL_PENDING' OR cancellation_operation_id IS NOT NULL),
    CHECK (cancellation_receipt IS NULL OR cancellation_operation_id IS NOT NULL)
);
CREATE OR REPLACE FUNCTION app.guard_contract_approval_launch_version() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE c app.contract%ROWTYPE;
BEGIN
    SELECT * INTO c FROM app.contract WHERE contract_id=NEW.contract_id FOR UPDATE;
    IF TG_OP='INSERT' THEN
        IF NOT FOUND OR c.status<>'DRAFT' OR c.creation_mode<>'NEW' OR NEW.phase<>'LAUNCH_PENDING'
           OR c.approval_revision<>NEW.approval_revision OR c.contract_version<>NEW.launch_contract_version THEN
            RAISE EXCEPTION 'Approval launch requires exact NEW DRAFT version' USING ERRCODE='23514';
        END IF;
    ELSIF NEW.launch_contract_version IS DISTINCT FROM OLD.launch_contract_version THEN
        RAISE EXCEPTION 'Launch card version is immutable' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_contract_approval_launch_version BEFORE INSERT OR UPDATE ON app.contract_approval_cycle
FOR EACH ROW EXECUTE FUNCTION app.guard_contract_approval_launch_version();
-- All launch, cancel and apply-result transactions serialize via SELECT ... FOR UPDATE
-- on app.contract BEFORE reading/writing this intent and rechecking current revision.
-- LAUNCH_PENDING is committed before Workflow call; ACTIVE + ON_APPROVAL + Outbox/history
-- are one transaction. CANCEL_PENDING excludes apply-result; CANCELLED + receipt + Outbox
-- follow confirmed Workflow closure. No remote call while holding a SQL lock.
-- applyApprovalResult stores the stable workflowOperationId, complete request fingerprint
-- and original response in infra.idempotency_record atomically with contract/history/Outbox;
-- replay returns that result before evaluating current revision, after service/scope checks.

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

-- 06.05.07: protect the immutable signing context and terminal facts.
-- The service locks the Contract row before the intent; remote evidence, actor,
-- exact owner scope and canonical fingerprint are verified outside DB locks.
CREATE FUNCTION app.guard_contract_signing_operation() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE c app.contract%ROWTYPE;
BEGIN
    IF TG_OP='DELETE' THEN
        RAISE EXCEPTION 'Signing history is durable' USING ERRCODE='23514';
    END IF;
    SELECT * INTO c FROM app.contract WHERE contract_id=NEW.contract_id FOR UPDATE;
    IF TG_OP='INSERT' THEN
        IF NOT FOUND OR NEW.state<>'PREPARING' OR NEW.settled_at IS NOT NULL
           OR NEW.contract_version<>c.contract_version OR NEW.proposed_numbers<>c.proposed_external_numbers
           OR NOT ((c.creation_mode='CONCLUDED' AND c.status='DRAFT') OR (c.creation_mode='NEW' AND c.status='APPROVED')) THEN
            RAISE EXCEPTION 'Invalid initial signing context' USING ERRCODE='23514';
        END IF;
        RETURN NEW;
    END IF;
    IF (NEW.operation_id,NEW.contract_id,NEW.contract_version,NEW.conclusion_date,NEW.proposed_numbers,NEW.customer_registration_key,NEW.reservation_fingerprint,NEW.created_at)
       IS DISTINCT FROM (OLD.operation_id,OLD.contract_id,OLD.contract_version,OLD.conclusion_date,OLD.proposed_numbers,OLD.customer_registration_key,OLD.reservation_fingerprint,OLD.created_at) THEN
        RAISE EXCEPTION 'Signing context is immutable' USING ERRCODE='23514';
    END IF;
    IF (OLD.settled_at IS NOT NULL AND NEW.settled_at IS DISTINCT FROM OLD.settled_at)
        OR (OLD.settled_at IS NULL AND NEW.settled_at IS NOT NULL AND OLD.state NOT IN ('COMMITTED','ABORTED')) THEN
        RAISE EXCEPTION 'Settlement acknowledgment is immutable' USING ERRCODE='23514';
    END IF;
    IF NEW.state=OLD.state THEN RETURN NEW; END IF;
    IF OLD.state='PREPARING' AND NEW.state='RESERVED' THEN
        IF OLD.proposed_numbers='[]'::jsonb OR c.contract_version<>OLD.contract_version THEN
            RAISE EXCEPTION 'Reservation requires nonempty exact intent' USING ERRCODE='23514';
        END IF;
    ELSIF NEW.state='COMMITTED' AND
          ((OLD.state='PREPARING' AND OLD.proposed_numbers='[]'::jsonb) OR (OLD.state='RESERVED' AND OLD.proposed_numbers<>'[]'::jsonb)) THEN
        IF c.status<>'SIGNED' OR c.contract_version<>OLD.contract_version+1 OR c.conclusion_date IS DISTINCT FROM OLD.conclusion_date
           OR c.proposed_external_numbers<>'[]'::jsonb THEN
            RAISE EXCEPTION 'Signing commit requires corresponding local SIGNED' USING ERRCODE='23514';
        END IF;
    ELSIF OLD.state IN ('PREPARING','RESERVED') AND NEW.state='ABORTED' THEN
        IF c.status IN ('SIGNED','COMPLETED') THEN
            RAISE EXCEPTION 'Cannot abort a signed contract intent' USING ERRCODE='23514';
        END IF;
    ELSE
        RAISE EXCEPTION 'Invalid or terminal signing transition' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_contract_signing_operation_guard
    BEFORE INSERT OR UPDATE OR DELETE ON app.contract_signing_operation
    FOR EACH ROW EXECUTE FUNCTION app.guard_contract_signing_operation();

-- SIGNED and the corresponding COMMITTED operation must be durable together.
CREATE FUNCTION app.require_committed_signing_operation() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.status='SIGNED' AND OLD.status<>'SIGNED' AND NOT EXISTS (
        SELECT 1 FROM app.contract_signing_operation op WHERE op.contract_id=NEW.contract_id
          AND op.contract_version=OLD.contract_version AND op.conclusion_date=NEW.conclusion_date
          AND op.proposed_numbers=OLD.proposed_external_numbers AND op.state='COMMITTED'
          AND EXISTS (SELECT 1 FROM app.contract_party_snapshot ps WHERE ps.contract_id=NEW.contract_id AND ps.party_role='CUSTOMER' AND btrim(ps.snapshot_data->>'registrationKey')=op.customer_registration_key)
          AND EXISTS (SELECT 1 FROM app.contract_party_snapshot ps WHERE ps.contract_id=NEW.contract_id AND ps.party_role='EXECUTOR' AND ps.snapshot_data->>'organizationId'=NEW.executor_organization_id::text)
    ) THEN
        RAISE EXCEPTION 'SIGNED must commit together with the corresponding signing intent and both party snapshots' USING ERRCODE='23514';
    END IF;
    RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER trg_contract_signed_operation
    AFTER UPDATE ON app.contract DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION app.require_committed_signing_operation();

-- Card registration is coordinated by Contract; remote outcome is verified by service.
CREATE FUNCTION app.guard_contract_document_registration() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP='DELETE' THEN
        RAISE EXCEPTION 'Document registration history is durable' USING ERRCODE='23514';
    ELSIF TG_OP='INSERT' THEN
        IF NEW.state<>'ACCEPTED' OR NEW.document_card_id IS NOT NULL THEN
            RAISE EXCEPTION 'Registration must begin ACCEPTED without a card' USING ERRCODE='23514';
        END IF;
        RETURN NEW;
    END IF;
    IF (NEW.operation_id,NEW.contract_id,NEW.owner_organization_id,NEW.initiated_by_user_id,NEW.idempotency_key,NEW.request_fingerprint,NEW.created_at)
       IS DISTINCT FROM (OLD.operation_id,OLD.contract_id,OLD.owner_organization_id,OLD.initiated_by_user_id,OLD.idempotency_key,OLD.request_fingerprint,OLD.created_at)
       OR (OLD.document_card_id IS NOT NULL AND NEW.document_card_id IS DISTINCT FROM OLD.document_card_id) THEN
        RAISE EXCEPTION 'Document registration context and known card are immutable' USING ERRCODE='23514';
    END IF;
    IF OLD.state IN ('FAILED','LINKED') THEN
        IF NEW IS DISTINCT FROM OLD THEN RAISE EXCEPTION 'Terminal registration outcome is immutable' USING ERRCODE='23514'; END IF;
        RETURN NEW;
    END IF;
    IF NEW.state<>OLD.state THEN
        IF NEW.version<=OLD.version OR NOT (
            (OLD.state='ACCEPTED' AND NEW.state IN ('LINK_PENDING','LINKED','FAILED'))
            OR (OLD.state='LINK_PENDING' AND NEW.state='LINKED')
        ) THEN RAISE EXCEPTION 'Invalid document registration transition' USING ERRCODE='23514'; END IF;
        IF NEW.state='LINKED' AND NOT EXISTS (
            SELECT 1 FROM app.contract_document_reference r WHERE r.contract_id=NEW.contract_id AND r.document_card_id=NEW.document_card_id
        ) THEN RAISE EXCEPTION 'LINKED requires actual local reference' USING ERRCODE='23514'; END IF;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_contract_document_registration_guard
    BEFORE INSERT OR UPDATE OR DELETE ON app.contract_document_registration_operation
    FOR EACH ROW EXECUTE FUNCTION app.guard_contract_document_registration();
