-- Participation & Accession Service database. Draft only; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.accession_agreement (
    accession_agreement_id uuid PRIMARY KEY,
    owner_organization_id uuid NOT NULL,
    joining_counterparty_id uuid NOT NULL,
    joining_registration_key text NOT NULL CHECK (length(btrim(joining_registration_key)) > 0),
    joining_organization_id uuid, -- global ID captured at registration; resolve current ID via Counterparty
    internal_number text,
    conclusion_date date,
    signed_at timestamptz,
    CONSTRAINT ck_accession_internal_number_nonempty CHECK (internal_number IS NULL OR char_length(btrim(internal_number)) > 0),
    CONSTRAINT ck_accession_signed_internal_number CHECK (signed_at IS NULL OR (internal_number IS NOT NULL AND conclusion_date IS NOT NULL)),
    effective_date date NOT NULL,
    termination_date date,
    state text NOT NULL DEFAULT 'REGISTERED',
    registered_at timestamptz NOT NULL DEFAULT now(),
    version integer NOT NULL DEFAULT 1 CHECK (version > 0),
    terminated_at timestamptz,
    CONSTRAINT ck_accession_different_parties
        CHECK (owner_organization_id <> joining_organization_id),
    CONSTRAINT ck_accession_termination_date
        CHECK (termination_date IS NULL OR termination_date >= effective_date),
    CONSTRAINT ck_accession_state
        CHECK (state IN ('REGISTERED', 'TERMINATED')),
    CONSTRAINT ck_accession_termination_consistency
        CHECK (
            (state = 'REGISTERED' AND termination_date IS NULL AND terminated_at IS NULL)
            OR
            (state = 'TERMINATED' AND termination_date IS NOT NULL AND terminated_at IS NOT NULL AND signed_at IS NOT NULL)
        )
);
-- The manually entered internal_number is stored directly on app.accession_agreement.
-- Only owner_organization_id may set/change it before signed_at; signed agreements require a non-empty value.

CREATE OR REPLACE FUNCTION app.enforce_accession_signed_number_immutability()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.state = 'TERMINATED' AND NEW IS DISTINCT FROM OLD THEN
        RAISE EXCEPTION 'Terminated agreement is immutable' USING ERRCODE = '23514';
    END IF;
    IF NEW.owner_organization_id IS DISTINCT FROM OLD.owner_organization_id
       OR NEW.joining_registration_key IS DISTINCT FROM OLD.joining_registration_key
       OR NEW.joining_counterparty_id IS DISTINCT FROM OLD.joining_counterparty_id
       OR NEW.joining_organization_id IS DISTINCT FROM OLD.joining_organization_id
       OR NEW.effective_date IS DISTINCT FROM OLD.effective_date THEN
        RAISE EXCEPTION 'Accession agreement parties are immutable'
            USING ERRCODE = '23514';
    END IF;
    IF OLD.signed_at IS NOT NULL
       AND (
           NEW.internal_number IS DISTINCT FROM OLD.internal_number
           OR NEW.signed_at IS DISTINCT FROM OLD.signed_at
           OR NEW.conclusion_date IS DISTINCT FROM OLD.conclusion_date
           OR NEW.effective_date IS DISTINCT FROM OLD.effective_date
           OR NEW.owner_organization_id IS DISTINCT FROM OLD.owner_organization_id
           OR NEW.joining_registration_key IS DISTINCT FROM OLD.joining_registration_key
       OR NEW.joining_counterparty_id IS DISTINCT FROM OLD.joining_counterparty_id
       OR NEW.joining_organization_id IS DISTINCT FROM OLD.joining_organization_id
       ) THEN
        RAISE EXCEPTION 'Signed accession agreement terms and number are immutable'
            USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_accession_signed_number_immutability
BEFORE UPDATE ON app.accession_agreement
FOR EACH ROW
EXECUTE FUNCTION app.enforce_accession_signed_number_immutability();

CREATE INDEX ix_accession_joining_org
    ON app.accession_agreement (owner_organization_id, joining_counterparty_id, effective_date DESC);

CREATE TABLE app.participation (
    participation_id uuid PRIMARY KEY,
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    organization_id uuid NOT NULL,
    accession_agreement_id uuid NOT NULL
        REFERENCES app.accession_agreement(accession_agreement_id) ON DELETE RESTRICT,
    participation_type text NOT NULL CHECK (participation_type = 'USER'),
    state text NOT NULL DEFAULT 'PENDING',
    effective_from date,
    created_at timestamptz NOT NULL DEFAULT now(),
    effective_to date,
    activated_at timestamptz,
    terminated_at timestamptz,
    CONSTRAINT ck_participation_state
        CHECK (state IN ('PENDING', 'ACTIVE', 'TERMINATED')),
    CONSTRAINT ck_participation_period
        CHECK (effective_to IS NULL OR effective_to >= effective_from),
    CONSTRAINT ck_participation_activation
        CHECK (
            (state = 'PENDING' AND effective_from IS NULL AND effective_to IS NULL AND activated_at IS NULL AND terminated_at IS NULL)
            OR
            (state = 'ACTIVE' AND effective_from IS NOT NULL AND activated_at IS NOT NULL AND effective_to IS NULL AND terminated_at IS NULL)
            OR
            (state = 'TERMINATED' AND terminated_at IS NOT NULL AND effective_to IS NOT NULL
             AND ((effective_from IS NULL AND activated_at IS NULL) OR (effective_from IS NOT NULL AND activated_at IS NOT NULL)))
        )
);
CREATE UNIQUE INDEX uq_participation_active_org_type
    ON app.participation (organization_id, participation_type)
    WHERE state = 'ACTIVE';
CREATE INDEX ix_participation_org_state
    ON app.participation (organization_id, state);
CREATE INDEX ix_participation_agreement
    ON app.participation (accession_agreement_id, created_at DESC);
CREATE UNIQUE INDEX uq_participation_open_agreement ON app.participation (accession_agreement_id) WHERE state IN ('PENDING','ACTIVE');
CREATE INDEX ix_participation_history ON app.participation (organization_id, created_at DESC, participation_id DESC);

-- Tenant readiness is verified through Tenant Lifecycle API/event, not a cross-DB FK.
-- Access Management owns ClientGrant revocation; Tenant Lifecycle owns tenant type/state.
-- The internal_number is manually entered by the Owner and stored in this organization's AccessionAgreement. Document Registry does not issue or store it.
-- Historical participation periods are retained; repeat participation uses a new period record.
-- responsible organization/user references are cross-service references; no cross-database FKs.

-- A-02: a REGISTERED agreement is not necessarily signed.
-- Application serializes activation and termination by locking agreement first,
-- checks calendar effectiveness in configured business timezone, identity, TenantReady and Audit ACK.
CREATE OR REPLACE FUNCTION app.enforce_participation_signed_basis()
RETURNS trigger
LANGUAGE plpgsql
AS $signed_basis$
DECLARE
    basis app.accession_agreement%ROWTYPE;
BEGIN
    IF NEW.state NOT IN ('PENDING','ACTIVE') THEN
        RETURN NEW;
    END IF;
    SELECT * INTO STRICT basis
      FROM app.accession_agreement
     WHERE accession_agreement_id = NEW.accession_agreement_id
     FOR UPDATE;
    IF basis.state <> 'REGISTERED'
       OR basis.terminated_at IS NOT NULL
       OR basis.termination_date IS NOT NULL
       OR basis.signed_at IS NULL
       OR basis.internal_number IS NULL
       OR btrim(basis.internal_number) = ''
       OR basis.conclusion_date IS NULL THEN
        RAISE EXCEPTION 'Pending or active participation requires signed, non-terminated agreement'
            USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$signed_basis$;

CREATE TRIGGER trg_participation_signed_basis
BEFORE INSERT OR UPDATE OF state, accession_agreement_id
ON app.participation
FOR EACH ROW EXECUTE FUNCTION app.enforce_participation_signed_basis();

-- Durable execution context for critical participation commands; not a generic workflow service.
CREATE TABLE app.accession_operation (
    operation_ref uuid PRIMARY KEY,
    accession_agreement_id uuid NOT NULL REFERENCES app.accession_agreement(accession_agreement_id) ON DELETE RESTRICT,
    participation_id uuid REFERENCES app.participation(participation_id) ON DELETE RESTRICT,
    idempotency_record_id uuid NOT NULL UNIQUE,
    actor_id uuid NOT NULL,
    actor_organization_id uuid NOT NULL,
    correlation_id uuid NOT NULL,
    operation_type text NOT NULL CHECK (operation_type IN ('ACTIVATE','TERMINATE')),
    status text NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING','COMPLETED','CANCELLED','REJECTED')),
    audit_event_id uuid UNIQUE,
    audit_ack_at timestamptz,
    target_type_ready_at timestamptz,
    admission_opened_at timestamptz,
    admission_closed_at timestamptz,
    outgoing_revocations_completed_at timestamptz,
    tenant_reconciled_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    result jsonb,
    CHECK (audit_ack_at IS NULL OR audit_event_id IS NOT NULL),
    CHECK ((status = 'PENDING' AND completed_at IS NULL) OR
           (status <> 'PENDING' AND completed_at IS NOT NULL AND result IS NOT NULL)),
    CHECK (status <> 'COMPLETED' OR
           (audit_ack_at IS NOT NULL AND
            ((operation_type = 'ACTIVATE' AND participation_id IS NOT NULL AND target_type_ready_at IS NOT NULL AND admission_opened_at IS NOT NULL)
             OR (operation_type = 'TERMINATE' AND tenant_reconciled_at IS NOT NULL AND (participation_id IS NULL OR admission_closed_at IS NOT NULL AND outgoing_revocations_completed_at IS NOT NULL)))))
);
CREATE UNIQUE INDEX uq_accession_pending_operation
    ON app.accession_operation (accession_agreement_id, operation_type) WHERE status='PENDING';
-- idempotency_record_id references the stable local infrastructure record; no TTL while pending.
-- A PENDING period without outgoing grants records confirmed no-op restriction/drain results;
-- never close another period.

CREATE FUNCTION app.enforce_participation_transition() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF OLD.state = 'TERMINATED' AND NEW IS DISTINCT FROM OLD THEN
        RAISE EXCEPTION 'Terminated period is immutable' USING ERRCODE='23514';
    END IF;
    IF OLD.state = 'ACTIVE' AND NEW.state = 'PENDING' THEN
        RAISE EXCEPTION 'Cannot reopen pending period' USING ERRCODE='23514';
    END IF;
    IF NEW.organization_id IS DISTINCT FROM OLD.organization_id OR
       NEW.accession_agreement_id IS DISTINCT FROM OLD.accession_agreement_id OR
       NEW.participation_type IS DISTINCT FROM OLD.participation_type OR
       NEW.created_at IS DISTINCT FROM OLD.created_at THEN
        RAISE EXCEPTION 'Period identity is immutable' USING ERRCODE='23514';
    END IF;
    IF OLD.activated_at IS NOT NULL AND
       (NEW.activated_at IS DISTINCT FROM OLD.activated_at OR NEW.effective_from IS DISTINCT FROM OLD.effective_from) THEN
        RAISE EXCEPTION 'Activation dates are immutable' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER trg_participation_transition BEFORE UPDATE ON app.participation
FOR EACH ROW EXECUTE FUNCTION app.enforce_participation_transition();

CREATE FUNCTION app.enforce_accession_termination() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.state='TERMINATED' AND (NEW.signed_at IS NULL OR EXISTS (
      SELECT 1 FROM app.participation WHERE accession_agreement_id=NEW.accession_agreement_id AND state IN ('PENDING','ACTIVE')
    )) THEN
      RAISE EXCEPTION 'Terminate related period before terminating signed agreement in same transaction' USING ERRCODE='23514';
    END IF;
    RETURN NEW;
END; $$;
CREATE TRIGGER trg_accession_termination BEFORE UPDATE OF state ON app.accession_agreement
FOR EACH ROW EXECUTE FUNCTION app.enforce_accession_termination();

-- Durable outcome of an operation admitted by Access Management, in the owning database.
-- PENDING is retained upon unknown outcome; no TTL deletion or automatic cancellation.
CREATE TABLE app.protected_operation_outcome (
    operation_id uuid PRIMARY KEY,
    grant_id uuid NOT NULL,
    access_version bigint NOT NULL CHECK (access_version > 0),
    caller_service_id text NOT NULL CHECK (length(btrim(caller_service_id)) > 0),
    resource_scope text NOT NULL CHECK (length(btrim(resource_scope)) > 0),
    recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
    outcome text NOT NULL CHECK (outcome IN ('PENDING','CONFIRMED_COMPLETED','CONFIRMED_CANCELLED')),
    evidence_id text,
    created_at timestamptz NOT NULL DEFAULT now(),
    resolved_at timestamptz,
    CHECK ((outcome='PENDING') = (resolved_at IS NULL)),
    CHECK ((outcome='PENDING' AND evidence_id IS NULL) OR
        (outcome <> 'PENDING' AND evidence_id IS NOT NULL AND length(btrim(evidence_id)) > 0))
);
-- Bind the admission before protected effects; persist confirmed write outcomes atomically with
-- business changes, read/stream outcomes only after completion of delivery; no-effect only with
-- authoritative proof that further execution/delivery cannot occur. Restore requires current fencing/evidence.
