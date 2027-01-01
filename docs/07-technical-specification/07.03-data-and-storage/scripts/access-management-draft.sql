-- Access Management Authority DB (outside tenant B3). Reference schema, not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

-- Platform-managed catalogs. Prototype seeds only three system roles.
CREATE TABLE app.permission (
    permission_code text PRIMARY KEY,
    resource_code text NOT NULL,
    action_code text NOT NULL,
    description text NOT NULL,
    CONSTRAINT uq_permission_resource_action UNIQUE (resource_code, action_code)
);

CREATE TABLE app.role (
    role_code text PRIMARY KEY,
    role_name text NOT NULL,
    role_scope text NOT NULL DEFAULT 'SYSTEM'
        CHECK (role_scope IN ('SYSTEM')),
    is_system boolean NOT NULL DEFAULT true CHECK (is_system)
);

CREATE TABLE app.role_permission (
    role_code text NOT NULL REFERENCES app.role(role_code) ON DELETE RESTRICT,
    permission_code text NOT NULL REFERENCES app.permission(permission_code) ON DELETE RESTRICT,
    PRIMARY KEY (role_code, permission_code)
);

-- Role assignment changes are pending until required audit acknowledgement.
CREATE TABLE app.role_assignment (
    role_assignment_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    user_id uuid NOT NULL,
    role_code text NOT NULL REFERENCES app.role(role_code) ON DELETE RESTRICT,
    affiliation_id uuid NOT NULL,
    assigned_by_user_id uuid,
    assigned_by_service_id text,
    state text NOT NULL CHECK (state IN ('PENDING_AUDIT', 'ACTIVE', 'REVOKING', 'REVOKED', 'CANCELLED')),
    cancelled_at timestamptz,
    CHECK ((assigned_by_user_id IS NULL) <> (assigned_by_service_id IS NULL)),
    CHECK ((state = 'CANCELLED') = (cancelled_at IS NOT NULL)),
    CHECK (state <> 'REVOKED' OR role_code <> 'ADMINISTRATOR' OR revocation_audit_acknowledged_at IS NOT NULL),
    assigned_at timestamptz NOT NULL DEFAULT now(),
    audit_acknowledged_at timestamptz,
    revocation_started_at timestamptz,
    revocation_audit_acknowledged_at timestamptz,
    revoked_at timestamptz,
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    CONSTRAINT ck_role_assignment_state_timestamps CHECK (
        (state IN ('PENDING_AUDIT','CANCELLED') AND audit_acknowledged_at IS NULL
            AND revocation_started_at IS NULL AND revocation_audit_acknowledged_at IS NULL AND revoked_at IS NULL)
        OR
        (state = 'ACTIVE' AND audit_acknowledged_at IS NOT NULL
            AND revocation_started_at IS NULL AND revocation_audit_acknowledged_at IS NULL AND revoked_at IS NULL)
        OR
        (state = 'REVOKING' AND audit_acknowledged_at IS NOT NULL
            AND revocation_started_at IS NOT NULL AND revocation_audit_acknowledged_at IS NULL AND revoked_at IS NULL)
        OR
        (state = 'REVOKED' AND audit_acknowledged_at IS NOT NULL
            AND revocation_started_at IS NOT NULL AND revoked_at IS NOT NULL
            AND audit_acknowledged_at <= revocation_started_at
            AND revocation_started_at <= revoked_at
            AND (revocation_audit_acknowledged_at IS NULL OR (revocation_started_at <= revocation_audit_acknowledged_at AND revocation_audit_acknowledged_at <= revoked_at)))
    )
);
CREATE UNIQUE INDEX uq_role_assignment_current
    ON app.role_assignment (organization_id, user_id, affiliation_id, role_code)
    WHERE state IN ('PENDING_AUDIT', 'ACTIVE', 'REVOKING');
CREATE INDEX ix_role_assignment_user
    ON app.role_assignment (organization_id, user_id, state);

CREATE TABLE app.client_grant (
    client_grant_id uuid PRIMARY KEY,
    executor_organization_id uuid NOT NULL,
    client_organization_id uuid NOT NULL,
    contract_basis_id uuid NOT NULL,
    participation_id uuid NOT NULL,
    participation_generation bigint NOT NULL CHECK (participation_generation > 0),
    state text NOT NULL CHECK (state IN ('ACTIVE', 'REVOKING', 'REVOKED')),
    access_version bigint NOT NULL DEFAULT 1 CHECK (access_version > 0),
    granted_by_user_id uuid NOT NULL,
    granted_at timestamptz NOT NULL DEFAULT now(),
    audit_acknowledged_at timestamptz,
    revocation_started_at timestamptz,
    revocation_audit_acknowledged_at timestamptz,
    revoked_at timestamptz,
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    CONSTRAINT ck_client_grant_different_parties
        CHECK (executor_organization_id <> client_organization_id),
    CONSTRAINT ck_client_grant_state_timestamps CHECK (
        (state = 'ACTIVE' AND audit_acknowledged_at IS NOT NULL
            AND revocation_started_at IS NULL AND revocation_audit_acknowledged_at IS NULL AND revoked_at IS NULL)
        OR
        (state = 'REVOKING' AND audit_acknowledged_at IS NOT NULL
            AND revocation_started_at IS NOT NULL AND revocation_audit_acknowledged_at IS NULL AND revoked_at IS NULL)
        OR
        (state = 'REVOKED' AND audit_acknowledged_at IS NOT NULL
            AND revocation_started_at IS NOT NULL AND revocation_audit_acknowledged_at IS NOT NULL AND revoked_at IS NOT NULL
            AND audit_acknowledged_at <= revocation_started_at
            AND revocation_started_at <= revocation_audit_acknowledged_at
            AND revocation_audit_acknowledged_at <= revoked_at)
    )
);
CREATE UNIQUE INDEX uq_client_grant_current_pair
    ON app.client_grant (executor_organization_id, client_organization_id)
    WHERE state IN ('ACTIVE', 'REVOKING');
CREATE INDEX ix_client_grant_client
    ON app.client_grant (client_organization_id, state);
CREATE INDEX ix_client_grant_executor
    ON app.client_grant (executor_organization_id, state);

CREATE TABLE app.operation_permit (
    operation_id uuid PRIMARY KEY,
    client_grant_id uuid NOT NULL REFERENCES app.client_grant(client_grant_id) ON DELETE RESTRICT,
    access_version bigint NOT NULL CHECK (access_version > 0),
    caller_service_id text NOT NULL CHECK (length(btrim(caller_service_id)) > 0),
    operation_kind text NOT NULL CHECK (length(btrim(operation_kind)) > 0),
    resource_scope text NOT NULL CHECK (length(btrim(resource_scope)) > 0),
    participation_id uuid NOT NULL,
    participation_generation bigint NOT NULL CHECK (participation_generation > 0),
    recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
    affiliation_id uuid,
    actor_user_id uuid,
    actor_organization_id uuid,
    request_digest text NOT NULL CHECK (request_digest ~ '^[0-9a-f]{64}$'),
    CHECK ((actor_user_id IS NULL) = (actor_organization_id IS NULL)),
    state text NOT NULL CHECK (state IN ('ACQUIRED', 'RELEASED')),
    acquired_at timestamptz NOT NULL DEFAULT now(),
    released_at timestamptz,
    reconciliation_state text NOT NULL DEFAULT 'NOT_REQUIRED'
        CHECK (reconciliation_state IN ('NOT_REQUIRED', 'PENDING', 'CONFIRMED_COMPLETED', 'CONFIRMED_CANCELLED')),
    reconciled_at timestamptz,
    reconciliation_evidence_id text,
    CONSTRAINT ck_operation_permit_release
        CHECK (released_at IS NULL OR released_at >= acquired_at),
    CHECK ((state = 'ACQUIRED' AND released_at IS NULL) OR
               (state = 'RELEASED' AND released_at IS NOT NULL)),
    CONSTRAINT ck_operation_permit_reconciliation
        CHECK (
            (reconciliation_state IN ('NOT_REQUIRED', 'PENDING') AND reconciled_at IS NULL AND reconciliation_evidence_id IS NULL)
            OR
            (reconciliation_state IN ('CONFIRMED_COMPLETED', 'CONFIRMED_CANCELLED') AND reconciled_at IS NOT NULL AND reconciliation_evidence_id IS NOT NULL AND length(btrim(reconciliation_evidence_id)) > 0 AND state = 'RELEASED')
        )
);
CREATE INDEX ix_operation_permit_active_grant
    ON app.operation_permit (client_grant_id, access_version)
    WHERE state = 'ACQUIRED';
CREATE INDEX ix_operation_permit_reconciliation
    ON app.operation_permit (reconciliation_state, acquired_at)
    WHERE state = 'ACQUIRED';

-- References to User, Organization, Contract and calling services are cross-service IDs, not FKs.
-- System role catalog is platform-owned and immutable to organizations.
-- Organization-defined roles are a later-stage capability; no organization role CRUD is implemented in the prototype.
-- The schema intentionally separates Role, Permission and RolePermission so later-stage role capabilities do not require redesigning the system catalog.
-- Seed the three fixed roles and approved base permission matrix (06.02.05. Access Management Service); owner-only capabilities remain separately scoped.
-- A REVOKED ClientGrant is historical and is never reactivated; re-grant creates a new row/ID.
-- Permit is not released by TTL alone; reconciliation requires confirmed operation outcome from the owning service.

-- Durable activation decision, separate from revocation and permit history.
-- Pending Grant projection and terminal no-effect reconciliation are service-owned.
CREATE TABLE app.client_grant_activation_operation (
    operation_id uuid PRIMARY KEY,
    reserved_grant_id uuid NOT NULL UNIQUE,
    executor_organization_id uuid NOT NULL,
    client_organization_id uuid,
    client_counterparty_id uuid NOT NULL,
    contract_basis_id uuid NOT NULL,
    request_digest text NOT NULL CHECK (request_digest ~ '^[0-9a-f]{64}$'),
    expected_audit_event_id uuid NOT NULL UNIQUE,
    actor_user_id uuid NOT NULL,
    recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
    outcome text NOT NULL CHECK (outcome IN ('PENDING','COMMITTED','NO_EFFECT')),
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    participation_id uuid,
    participation_generation bigint CHECK (participation_generation > 0),
    committed_grant_id uuid,
    audit_receipt_id uuid,
    revocation_operation_id uuid,
    cancel_requested boolean NOT NULL DEFAULT false,
    basis_bindings_sealed_at timestamptz,
    CHECK (outcome <> 'COMMITTED' OR basis_bindings_sealed_at IS NOT NULL),
    CHECK ((participation_id IS NULL) = (participation_generation IS NULL)),
    CHECK ((outcome = 'COMMITTED') = (committed_grant_id IS NOT NULL)),
    CHECK (outcome <> 'COMMITTED' OR (committed_grant_id = reserved_grant_id AND audit_receipt_id IS NOT NULL AND participation_id IS NOT NULL)),
    created_at timestamptz NOT NULL DEFAULT now(),
    resolved_at timestamptz,
    CHECK (executor_organization_id <> client_organization_id),
    CHECK (outcome <> 'COMMITTED' OR client_organization_id IS NOT NULL),
    CHECK (resolved_at IS NULL OR resolved_at >= created_at),
    CHECK ((outcome = 'PENDING' AND resolved_at IS NULL)
        OR (outcome IN ('COMMITTED','NO_EFFECT') AND resolved_at IS NOT NULL))
);
CREATE UNIQUE INDEX uq_client_grant_activation_pending_pair
    ON app.client_grant_activation_operation (executor_organization_id, client_organization_id)
    WHERE outcome = 'PENDING' AND client_organization_id IS NOT NULL;
CREATE UNIQUE INDEX uq_client_grant_activation_pending_counterparty
    ON app.client_grant_activation_operation (executor_organization_id, client_counterparty_id)
    WHERE outcome = 'PENDING';
-- All grant and activation writers must serialize on the same directed pair.
CREATE TABLE app.client_grant_pair_admission (
    executor_organization_id uuid NOT NULL,
    client_organization_id uuid NOT NULL,
    PRIMARY KEY (executor_organization_id, client_organization_id),
    CHECK (executor_organization_id <> client_organization_id)
);
-- Lock eligibility guards in stable (kind,id) order, then pair, operation, grant. No remote calls while holding locks.
-- COMMITTED requires exact audit receipt and protected FR-026 predicates, with
-- grant fact and outbox in the same transaction. NO_EFFECT requires proven absence
-- of committed effect; retain terminal operation history and reject late ACK.
-- These structures alone do not enforce cross-table transitions or remote predicate protection.
-- Existing PENDING_AUDIT rows require explicit migration/reconciliation before cutover.

-- Immutable audit context for a new revocation; no cross-service FK.
CREATE TABLE app.client_grant_revocation_context (
    operation_id uuid PRIMARY KEY,
    client_grant_id uuid NOT NULL UNIQUE REFERENCES app.client_grant(client_grant_id),
    executor_organization_id uuid NOT NULL,
    client_organization_id uuid NOT NULL,
    actor_reference text NOT NULL CHECK (length(btrim(actor_reference)) > 0),
    access_version bigint NOT NULL CHECK (access_version > 0),
    recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
    request_digest text NOT NULL CHECK (request_digest ~ '^[0-9a-f]{64}$'),
    expected_audit_event_id uuid NOT NULL UNIQUE,
    audit_receipt_id uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    CHECK (executor_organization_id <> client_organization_id)
);
-- Insert in the same local transaction as REVOKING, under pair admission lock.
-- Service verifies pair/version against grant; history is immutable.

-- Local pair integrity for revocation context and activation admission.
ALTER TABLE app.client_grant ADD CONSTRAINT uq_client_grant_id_pair UNIQUE (client_grant_id, executor_organization_id, client_organization_id);
ALTER TABLE app.client_grant_revocation_context ADD CONSTRAINT fk_revocation_grant_pair FOREIGN KEY (client_grant_id, executor_organization_id, client_organization_id) REFERENCES app.client_grant (client_grant_id, executor_organization_id, client_organization_id) ON DELETE RESTRICT;
ALTER TABLE app.client_grant_activation_operation ADD CONSTRAINT fk_activation_pair FOREIGN KEY (executor_organization_id, client_organization_id) REFERENCES app.client_grant_pair_admission (executor_organization_id, client_organization_id) ON DELETE RESTRICT;

-- Authoritative per-kind basis identity. Global Account and Organization identity are
-- not partitioned by initiating organization. Scope and owner are immutable for a generation.
CREATE TABLE app.eligibility_basis (
    basis_type text NOT NULL CHECK (basis_type IN ('PARTICIPATION','ACCOUNT','AFFILIATION','CONTRACT_CONCLUSION','ORGANIZATION_IDENTITY','COUNTERPARTY_LINK','TENANT_LIFECYCLE','SETUP_READINESS')),
    basis_id uuid NOT NULL,
    generation bigint NOT NULL CHECK (generation > 0),
    organization_id uuid NOT NULL,
    owner_service_id text NOT NULL CHECK (length(btrim(owner_service_id)) > 0),
    subject_scope jsonb NOT NULL CHECK (jsonb_typeof(subject_scope) = 'object'),
    version bigint NOT NULL CHECK (version > 0),
    state text NOT NULL CHECK (state IN ('OPEN','CLOSED')),
    recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
    evidence_reference text NOT NULL CHECK (length(btrim(evidence_reference)) > 0),
    last_operation_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    closed_at timestamptz,
    PRIMARY KEY (basis_type,basis_id,generation),
    CHECK ((state='CLOSED') = (closed_at IS NOT NULL))
);
CREATE UNIQUE INDEX uq_eligibility_one_open ON app.eligibility_basis(basis_type,basis_id) WHERE state='OPEN';
-- Permanent guard: highest generation/version; tombstone may precede positive assertion.
CREATE TABLE app.eligibility_basis_guard (
    basis_type text NOT NULL,
    basis_id uuid NOT NULL,
    highest_generation bigint NOT NULL CHECK (highest_generation > 0),
    PRIMARY KEY (basis_type,basis_id)
);
CREATE TABLE app.eligibility_command (
    operation_id uuid PRIMARY KEY,
    basis_type text NOT NULL,
    basis_id uuid NOT NULL,
    generation bigint NOT NULL CHECK (generation > 0),
    owner_service_id text NOT NULL,
    command_type text NOT NULL CHECK (command_type IN ('OPEN','CLOSE')),
    expected_version bigint NOT NULL CHECK (expected_version >= 0),
    request_digest text NOT NULL CHECK (request_digest ~ '^[0-9a-f]{64}$'),
    outcome text NOT NULL CHECK (outcome IN ('APPLIED','NO_EFFECT')),
    result_snapshot jsonb NOT NULL CHECK (jsonb_typeof(result_snapshot)='object'),
    recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
    created_at timestamptz NOT NULL DEFAULT now()
);
-- Immutable exact basis generations for one activation.
CREATE TABLE app.client_grant_activation_basis (
    operation_id uuid NOT NULL REFERENCES app.client_grant_activation_operation(operation_id) ON DELETE RESTRICT,
    basis_role text NOT NULL,
    basis_type text NOT NULL,
    basis_id uuid NOT NULL,
    generation bigint NOT NULL CHECK(generation > 0),
    bound_version bigint NOT NULL CHECK(bound_version > 0),
    bound_recovery_generation bigint NOT NULL CHECK(bound_recovery_generation > 0),
    bound_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY(operation_id,basis_role),
    FOREIGN KEY(basis_type,basis_id,generation) REFERENCES app.eligibility_basis(basis_type,basis_id,generation) ON DELETE RESTRICT,
    CHECK ((basis_role='GRANTOR_PARTICIPATION' AND basis_type='PARTICIPATION')
        OR (basis_role='INITIATOR_ACCOUNT' AND basis_type='ACCOUNT')
        OR (basis_role='INITIATOR_AFFILIATION' AND basis_type='AFFILIATION')
        OR (basis_role='CONTRACT_CONCLUSION' AND basis_type='CONTRACT_CONCLUSION')
        OR (basis_role IN ('GRANTOR_IDENTITY','CLIENT_IDENTITY') AND basis_type='ORGANIZATION_IDENTITY')
        OR (basis_role='COUNTERPARTY_LINK' AND basis_type='COUNTERPARTY_LINK')
        OR (basis_role='CLIENT_TENANT' AND basis_type='TENANT_LIFECYCLE')
        OR (basis_role='CLIENT_SETUP' AND basis_type='SETUP_READINESS'))
);
CREATE INDEX ix_client_grant_activation_basis_generation ON app.client_grant_activation_basis(basis_type,basis_id,generation);
-- Application must acquire the eligibility guards before pair and operation locks.
CREATE FUNCTION app.guard_client_grant_activation_basis() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    activation app.client_grant_activation_operation%ROWTYPE;
    basis app.eligibility_basis%ROWTYPE;
BEGIN
    IF TG_OP <> 'INSERT' THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Activation basis is immutable';
    END IF;
    SELECT * INTO activation FROM app.client_grant_activation_operation WHERE operation_id=NEW.operation_id FOR UPDATE;
    IF NOT FOUND OR activation.outcome<>'PENDING' OR activation.basis_bindings_sealed_at IS NOT NULL OR activation.cancel_requested THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Activation basis may only be bound before sealing';
    END IF;
    SELECT * INTO basis FROM app.eligibility_basis WHERE basis_type=NEW.basis_type AND basis_id=NEW.basis_id AND generation=NEW.generation;
    IF NOT FOUND OR basis.state<>'OPEN' OR basis.version<>NEW.bound_version OR basis.recovery_generation<>NEW.bound_recovery_generation
        OR NOT EXISTS (SELECT 1 FROM app.eligibility_basis_guard g WHERE g.basis_type=NEW.basis_type AND g.basis_id=NEW.basis_id AND g.highest_generation=NEW.generation) THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Activation basis is not the exact current open generation';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_client_grant_activation_basis_guard
    BEFORE INSERT OR UPDATE OR DELETE ON app.client_grant_activation_basis
    FOR EACH ROW EXECUTE FUNCTION app.guard_client_grant_activation_basis();

CREATE FUNCTION app.guard_client_grant_activation_commit() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP='INSERT' THEN
        IF NEW.outcome<>'PENDING' OR NEW.basis_bindings_sealed_at IS NOT NULL THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Activation begins pending and unsealed';
        END IF;
        RETURN NEW;
    END IF;
    IF OLD.basis_bindings_sealed_at IS NOT NULL AND NEW.basis_bindings_sealed_at IS DISTINCT FROM OLD.basis_bindings_sealed_at THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Activation basis seal is immutable';
    END IF;
    IF (OLD.basis_bindings_sealed_at IS NULL AND NEW.basis_bindings_sealed_at IS NOT NULL)
       OR (NEW.outcome='COMMITTED' AND OLD.outcome IS DISTINCT FROM NEW.outcome) THEN
        IF OLD.outcome<>'PENDING' OR NEW.cancel_requested OR
            (SELECT count(*) FROM app.client_grant_activation_basis WHERE operation_id=NEW.operation_id)<>9 OR EXISTS (
            SELECT 1 FROM app.client_grant_activation_basis b
            JOIN app.eligibility_basis e USING(basis_type,basis_id,generation)
            LEFT JOIN app.eligibility_basis_guard g USING(basis_type,basis_id)
            WHERE b.operation_id=NEW.operation_id AND
              (e.state<>'OPEN' OR e.version<b.bound_version OR g.highest_generation IS DISTINCT FROM b.generation)
        ) THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Incomplete, lost or cancelled activation basis';
        END IF;
        IF NEW.outcome='COMMITTED' AND OLD.basis_bindings_sealed_at IS NULL THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Seal must precede audit preparation and commit';
        END IF;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_client_grant_activation_commit_guard
    BEFORE INSERT OR UPDATE OF basis_bindings_sealed_at,outcome ON app.client_grant_activation_operation
    FOR EACH ROW EXECUTE FUNCTION app.guard_client_grant_activation_commit();
-- Re-check exact subject scope, current permission, audit receipt and recovery admission under the same locks.
-- A newer generation cannot substitute an immutable binding. Recovery requires reconciliation.

-- Role operation history and precise expected audit receipt.
CREATE TABLE app.role_assignment_operation (
    operation_id uuid PRIMARY KEY,
    assignment_id uuid NOT NULL REFERENCES app.role_assignment(role_assignment_id) ON DELETE RESTRICT,
    operation_type text NOT NULL CHECK (operation_type IN ('ASSIGN','REVOKE')),
    outcome text NOT NULL CHECK (outcome IN ('PENDING','COMMITTED','NO_EFFECT')),
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    expected_audit_event_id uuid NOT NULL UNIQUE,
    ack_required boolean NOT NULL,
    audit_receipt_id uuid,
    request_digest text NOT NULL CHECK (request_digest ~ '^[0-9a-f]{64}$'),
    recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
    created_at timestamptz NOT NULL DEFAULT now(),
    resolved_at timestamptz,
    CHECK ((outcome='PENDING') = (resolved_at IS NULL)),
    CHECK (outcome <> 'COMMITTED' OR NOT ack_required OR audit_receipt_id IS NOT NULL)
);
CREATE UNIQUE INDEX uq_role_assignment_operation_pending ON app.role_assignment_operation(assignment_id) WHERE outcome='PENDING';
-- One immutable initial role fact per organization; never reset on role loss.
CREATE TABLE app.initial_administrator_guard (
    organization_id uuid PRIMARY KEY
);
CREATE TABLE app.initial_administrator_operation (
    operation_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES app.initial_administrator_guard(organization_id),
    tenant_id uuid NOT NULL,
    reservation_id uuid NOT NULL UNIQUE,
    user_id uuid NOT NULL,
    affiliation_id uuid NOT NULL,
    invitation_id uuid,
    acceptance_sequence bigint CHECK (acceptance_sequence > 0),
    setup_evidence_reference text NOT NULL CHECK (length(btrim(setup_evidence_reference)) > 0),
    request_digest text NOT NULL CHECK (request_digest ~ '^[0-9a-f]{64}$'),
    recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
    outcome text NOT NULL CHECK (outcome IN ('PENDING','COMMITTED','NO_EFFECT')),
    expected_audit_event_id uuid UNIQUE,
    audit_receipt_id uuid,
    assignment_id uuid REFERENCES app.role_assignment(role_assignment_id),
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    created_at timestamptz NOT NULL DEFAULT now(),
    resolved_at timestamptz,
    CHECK ((invitation_id IS NULL) = (acceptance_sequence IS NULL)),
    CHECK ((outcome='PENDING') = (resolved_at IS NULL)),
    CHECK ((outcome='COMMITTED') = (assignment_id IS NOT NULL)),
    CHECK (outcome <> 'COMMITTED' OR (expected_audit_event_id IS NOT NULL AND audit_receipt_id IS NOT NULL))
);
CREATE UNIQUE INDEX uq_initial_administrator_pending ON app.initial_administrator_operation(organization_id) WHERE outcome='PENDING';
CREATE TABLE app.initial_administrator_fact (
    organization_id uuid PRIMARY KEY REFERENCES app.initial_administrator_guard(organization_id),
    operation_id uuid NOT NULL UNIQUE REFERENCES app.initial_administrator_operation(operation_id),
    assignment_id uuid NOT NULL UNIQUE REFERENCES app.role_assignment(role_assignment_id),
    assigned_at timestamptz NOT NULL
);
-- The authenticated owner confirms operation outcome before storing evidence and releasing.
CREATE TABLE app.permit_reconciliation_evidence (
    operation_id uuid PRIMARY KEY REFERENCES app.operation_permit(operation_id) ON DELETE RESTRICT,
    grant_id uuid NOT NULL REFERENCES app.client_grant(client_grant_id) ON DELETE RESTRICT,
    access_version bigint NOT NULL CHECK (access_version > 0),
    caller_service_id text NOT NULL,
    resource_scope text NOT NULL,
    recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
    outcome text NOT NULL CHECK (outcome IN ('CONFIRMED_COMPLETED','CONFIRMED_CANCELLED')),
    evidence_id text NOT NULL CHECK (length(btrim(evidence_id)) > 0),
    verified_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE app.client_grant_activation_operation ADD CONSTRAINT fk_activation_committed_grant
    FOREIGN KEY (committed_grant_id,executor_organization_id,client_organization_id)
    REFERENCES app.client_grant(client_grant_id,executor_organization_id,client_organization_id) ON DELETE RESTRICT;
ALTER TABLE app.client_grant_activation_operation ADD CONSTRAINT fk_activation_revocation
    FOREIGN KEY (revocation_operation_id) REFERENCES app.client_grant_revocation_context(operation_id) ON DELETE RESTRICT;
-- A single local transaction keeps basis state, immutable command result, Grant, audit receipts
-- and permit consistent. Lock basis guards in stable (kind,id) order, then pair, operation,
-- Grant and permit; all writes use same order. Enforce closed-generation tombstones in service.
-- Evidence lookup and all remote calls happen outside local locks; revalidate bound version and
-- generation locally before commit. No cross-service FK and no distributed ACID.

ALTER TABLE app.client_grant ADD CONSTRAINT uq_grant_period_binding
    UNIQUE (client_grant_id,participation_id,participation_generation);
ALTER TABLE app.operation_permit ADD CONSTRAINT fk_permit_grant_period
    FOREIGN KEY (client_grant_id,participation_id,participation_generation)
    REFERENCES app.client_grant(client_grant_id,participation_id,participation_generation) ON DELETE RESTRICT;
ALTER TABLE app.operation_permit ADD CONSTRAINT uq_permit_context
    UNIQUE (operation_id,client_grant_id,access_version,recovery_generation);
ALTER TABLE app.permit_reconciliation_evidence ADD CONSTRAINT fk_evidence_permit_context
    FOREIGN KEY (operation_id,grant_id,access_version,recovery_generation)
    REFERENCES app.operation_permit(operation_id,client_grant_id,access_version,recovery_generation) ON DELETE RESTRICT;

-- 06.04.11: direct Participation access (not a fictitious ClientGrant).
CREATE TABLE app.participation_operation_permit (
 operation_id uuid PRIMARY KEY,
 participation_id uuid NOT NULL,
 participation_generation bigint NOT NULL CHECK(participation_generation>0),
 owner_organization_id uuid NOT NULL,
 joining_organization_id uuid NOT NULL CHECK(joining_organization_id<>owner_organization_id),
 caller_service_id text NOT NULL CHECK(caller_service_id='communication-service'),
 actor_id uuid,
 affiliation_id uuid,
 resource_scope text NOT NULL,
 operation_kind text NOT NULL,
 recovery_generation bigint NOT NULL CHECK(recovery_generation>0),
 request_digest text NOT NULL,
 state text NOT NULL CHECK(state IN ('ACQUIRED','RELEASED')),
 acquired_at timestamptz NOT NULL DEFAULT now(),
 released_at timestamptz,
 outcome text CHECK(outcome IN ('CONFIRMED_COMPLETED','CONFIRMED_CANCELLED')),
 evidence_id uuid UNIQUE,
 CHECK ((state='ACQUIRED' AND released_at IS NULL AND outcome IS NULL AND evidence_id IS NULL)
 OR (state='RELEASED' AND released_at IS NOT NULL AND outcome IS NOT NULL AND evidence_id IS NOT NULL))
);
CREATE INDEX ix_participation_permit_active ON app.participation_operation_permit(participation_id,participation_generation) WHERE state='ACQUIRED';
-- Acquire and close of Participation lock same app.eligibility_basis_guard row (PARTICIPATION,id)
-- and verify current generation; denial on closed/unverified/recovering basis. Closing admits no
-- new permits; drain both the direct Participation and related ClientGrant permits before final
-- termination, with owner outcome proof; no TTL release or cross-B3 FK.

-- 06.05.06: local monotonic lifecycle guards. The service must acquire the
-- eligibility guards, pair/operation and Grant in the prescribed order before writing.
-- Exact actor/permission/scope, receipt authenticity and recovery admission remain service checks.
CREATE FUNCTION app.guard_client_grant_transition() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP='DELETE' THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Grant period history cannot be deleted';
    ELSIF TG_OP='INSERT' THEN
        IF NEW.state<>'ACTIVE' OR NEW.access_version<>1 THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='New Grant begins ACTIVE at access version 1';
        END IF;
        RETURN NEW;
    END IF;
    IF (NEW.client_grant_id,NEW.executor_organization_id,NEW.client_organization_id,NEW.contract_basis_id,
        NEW.participation_id,NEW.participation_generation,NEW.granted_by_user_id,NEW.granted_at,NEW.audit_acknowledged_at)
       IS DISTINCT FROM
       (OLD.client_grant_id,OLD.executor_organization_id,OLD.client_organization_id,OLD.contract_basis_id,
        OLD.participation_id,OLD.participation_generation,OLD.granted_by_user_id,OLD.granted_at,OLD.audit_acknowledged_at) THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Grant period identity is immutable';
    END IF;
    IF OLD.state='REVOKED' THEN
        IF NEW IS DISTINCT FROM OLD THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Revoked Grant is immutable';
        END IF;
    ELSIF NEW.state=OLD.state THEN
        IF NEW.access_version<>OLD.access_version OR NEW.revocation_started_at IS DISTINCT FROM OLD.revocation_started_at THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Access version or start of revocation cannot be rewritten';
        END IF;
    ELSIF OLD.state='ACTIVE' AND NEW.state='REVOKING' THEN
        IF NEW.access_version<>OLD.access_version OR NEW.version<=OLD.version THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Start of revocation must preserve access version';
        END IF;
    ELSIF OLD.state='REVOKING' AND NEW.state='REVOKED' THEN
        IF NEW.access_version<>OLD.access_version+1 OR NEW.version<=OLD.version
            OR NEW.revocation_started_at IS DISTINCT FROM OLD.revocation_started_at
            OR EXISTS (SELECT 1 FROM app.operation_permit p WHERE p.client_grant_id=OLD.client_grant_id AND p.state='ACQUIRED')
            OR NOT EXISTS (SELECT 1 FROM app.client_grant_revocation_context c
                WHERE c.client_grant_id=OLD.client_grant_id AND c.access_version=OLD.access_version
                  AND c.executor_organization_id=OLD.executor_organization_id AND c.client_organization_id=OLD.client_organization_id
                  AND c.audit_receipt_id IS NOT NULL) THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Final revocation requires drain, receipt and next access version';
        END IF;
    ELSE
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Invalid Grant transition';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_client_grant_transition
    BEFORE INSERT OR UPDATE OR DELETE ON app.client_grant
    FOR EACH ROW EXECUTE FUNCTION app.guard_client_grant_transition();

CREATE FUNCTION app.guard_operation_permit_transition() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    period_generation bigint;
    grant_row app.client_grant%ROWTYPE;
BEGIN
    IF TG_OP='DELETE' THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Permit history cannot be deleted';
    ELSIF TG_OP='INSERT' THEN
        -- Lock the same durable participation guard used by close, then the Grant.
        SELECT highest_generation INTO period_generation FROM app.eligibility_basis_guard
            WHERE basis_type='PARTICIPATION' AND basis_id=NEW.participation_id FOR UPDATE;
        IF NOT FOUND OR period_generation<>NEW.participation_generation OR NOT EXISTS (
            SELECT 1 FROM app.eligibility_basis e WHERE e.basis_type='PARTICIPATION'
            AND e.basis_id=NEW.participation_id AND e.generation=NEW.participation_generation AND e.state='OPEN') THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Participation generation is not open';
        END IF;
        SELECT * INTO grant_row FROM app.client_grant WHERE client_grant_id=NEW.client_grant_id FOR UPDATE;
        IF NOT FOUND OR grant_row.state<>'ACTIVE' OR grant_row.access_version<>NEW.access_version
            OR grant_row.participation_id<>NEW.participation_id OR grant_row.participation_generation<>NEW.participation_generation
            OR NEW.state<>'ACQUIRED' OR NEW.reconciliation_state<>'NOT_REQUIRED' THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='No new permit for this Grant or version';
        END IF;
        RETURN NEW;
    END IF;
    IF (NEW.operation_id,NEW.client_grant_id,NEW.access_version,NEW.caller_service_id,NEW.operation_kind,
        NEW.resource_scope,NEW.participation_id,NEW.participation_generation,NEW.recovery_generation,
        NEW.affiliation_id,NEW.actor_user_id,NEW.actor_organization_id,NEW.request_digest,NEW.acquired_at)
       IS DISTINCT FROM
       (OLD.operation_id,OLD.client_grant_id,OLD.access_version,OLD.caller_service_id,OLD.operation_kind,
        OLD.resource_scope,OLD.participation_id,OLD.participation_generation,OLD.recovery_generation,
        OLD.affiliation_id,OLD.actor_user_id,OLD.actor_organization_id,OLD.request_digest,OLD.acquired_at) THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Permit context is immutable';
    END IF;
    IF OLD.state='RELEASED' AND NEW IS DISTINCT FROM OLD THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Released permit is immutable';
    END IF;
    IF OLD.reconciliation_state='PENDING' AND NEW.reconciliation_state='NOT_REQUIRED' THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Pending reconciliation cannot be discarded';
    END IF;
    IF NEW.state='RELEASED' AND NEW.reconciliation_state='PENDING' THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Unknown reconciliation cannot release permit';
    END IF;
    IF NEW.reconciliation_state IN ('CONFIRMED_COMPLETED','CONFIRMED_CANCELLED') AND NOT EXISTS (
        SELECT 1 FROM app.permit_reconciliation_evidence e WHERE e.operation_id=NEW.operation_id
        AND e.grant_id=NEW.client_grant_id AND e.access_version=NEW.access_version
        AND e.caller_service_id=NEW.caller_service_id AND e.resource_scope=NEW.resource_scope
        AND e.recovery_generation=NEW.recovery_generation AND e.outcome=NEW.reconciliation_state
        AND e.evidence_id=NEW.reconciliation_evidence_id) THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Reconciled release requires matching evidence';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_operation_permit_transition
    BEFORE INSERT OR UPDATE OR DELETE ON app.operation_permit
    FOR EACH ROW EXECUTE FUNCTION app.guard_operation_permit_transition();

CREATE FUNCTION app.guard_revocation_context() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    g app.client_grant%ROWTYPE;
BEGIN
    IF TG_OP='DELETE' THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Revocation history cannot be deleted';
    ELSIF TG_OP='INSERT' THEN
        SELECT * INTO g FROM app.client_grant WHERE client_grant_id=NEW.client_grant_id FOR UPDATE;
        IF NOT FOUND OR g.state NOT IN ('ACTIVE','REVOKING') OR g.access_version<>NEW.access_version
            OR NEW.audit_receipt_id IS NOT NULL THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Invalid initial revocation context';
        END IF;
    ELSE
        IF (NEW.operation_id,NEW.client_grant_id,NEW.executor_organization_id,NEW.client_organization_id,
            NEW.actor_reference,NEW.access_version,NEW.recovery_generation,NEW.request_digest,
            NEW.expected_audit_event_id,NEW.created_at) IS DISTINCT FROM
           (OLD.operation_id,OLD.client_grant_id,OLD.executor_organization_id,OLD.client_organization_id,
            OLD.actor_reference,OLD.access_version,OLD.recovery_generation,OLD.request_digest,
            OLD.expected_audit_event_id,OLD.created_at)
           OR (OLD.audit_receipt_id IS NOT NULL AND NEW.audit_receipt_id IS DISTINCT FROM OLD.audit_receipt_id) THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Revocation context and receipt are immutable';
        END IF;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_revocation_context_immutable BEFORE INSERT OR UPDATE OR DELETE ON app.client_grant_revocation_context
    FOR EACH ROW EXECUTE FUNCTION app.guard_revocation_context();

-- Context and REVOKING must coexist at transaction completion; insertion order is not constrained.
CREATE FUNCTION app.require_revocation_context() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM app.client_grant g WHERE g.client_grant_id=NEW.client_grant_id AND g.state='REVOKING')
       AND NOT EXISTS (SELECT 1 FROM app.client_grant_revocation_context c JOIN app.client_grant g
           ON g.client_grant_id=c.client_grant_id AND g.access_version=c.access_version
           WHERE c.client_grant_id=NEW.client_grant_id) THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Revocation context required in same transaction';
    END IF;
    IF TG_TABLE_NAME='client_grant_revocation_context' AND EXISTS (
        SELECT 1 FROM app.client_grant g WHERE g.client_grant_id=NEW.client_grant_id AND g.state='ACTIVE') THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Revocation context cannot coexist with ACTIVE at commit';
    END IF;
    RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER trg_require_revocation_context
    AFTER INSERT OR UPDATE ON app.client_grant DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION app.require_revocation_context();
CREATE CONSTRAINT TRIGGER trg_require_revoking_state
    AFTER INSERT OR UPDATE ON app.client_grant_revocation_context DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION app.require_revocation_context();

-- Reconciliation proof is retained and cannot be altered once recorded.
CREATE FUNCTION app.guard_permit_evidence_history() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP<>'INSERT' THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Permit reconciliation evidence is immutable';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM app.operation_permit p WHERE p.operation_id=NEW.operation_id
        AND p.state='ACQUIRED' AND p.client_grant_id=NEW.grant_id AND p.access_version=NEW.access_version
        AND p.caller_service_id=NEW.caller_service_id AND p.resource_scope=NEW.resource_scope
        AND p.recovery_generation=NEW.recovery_generation) THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Evidence does not match acquired permit';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_permit_evidence_history BEFORE INSERT OR UPDATE OR DELETE ON app.permit_reconciliation_evidence
    FOR EACH ROW EXECUTE FUNCTION app.guard_permit_evidence_history();

-- Direct Participation permit has the same irreversible lifecycle but no ClientGrant.
CREATE FUNCTION app.guard_direct_participation_permit() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    period_generation bigint;
BEGIN
    IF TG_OP='DELETE' THEN
        RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Participation permit history cannot be deleted';
    ELSIF TG_OP='INSERT' THEN
        SELECT highest_generation INTO period_generation FROM app.eligibility_basis_guard
            WHERE basis_type='PARTICIPATION' AND basis_id=NEW.participation_id FOR UPDATE;
        IF NOT FOUND OR period_generation<>NEW.participation_generation OR NEW.state<>'ACQUIRED'
            OR NOT EXISTS (SELECT 1 FROM app.eligibility_basis e WHERE e.basis_type='PARTICIPATION'
                AND e.basis_id=NEW.participation_id AND e.generation=NEW.participation_generation AND e.state='OPEN') THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Direct participation permit requires current open period';
        END IF;
    ELSE
        IF (NEW.operation_id,NEW.participation_id,NEW.participation_generation,NEW.owner_organization_id,
            NEW.joining_organization_id,NEW.caller_service_id,NEW.actor_id,NEW.affiliation_id,NEW.resource_scope,
            NEW.operation_kind,NEW.recovery_generation,NEW.request_digest,NEW.acquired_at) IS DISTINCT FROM
           (OLD.operation_id,OLD.participation_id,OLD.participation_generation,OLD.owner_organization_id,
            OLD.joining_organization_id,OLD.caller_service_id,OLD.actor_id,OLD.affiliation_id,OLD.resource_scope,
            OLD.operation_kind,OLD.recovery_generation,OLD.request_digest,OLD.acquired_at)
            OR (OLD.state='RELEASED' AND NEW IS DISTINCT FROM OLD) THEN
            RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='Participation permit context and terminal result are immutable';
        END IF;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_direct_participation_permit BEFORE INSERT OR UPDATE OR DELETE ON app.participation_operation_permit
    FOR EACH ROW EXECUTE FUNCTION app.guard_direct_participation_permit();

-- Addressable read-only restoration of a card's latest activation, including pre-identity PENDING.
CREATE INDEX ix_client_grant_activation_card_history ON app.client_grant_activation_operation(executor_organization_id,client_counterparty_id,created_at DESC,operation_id DESC);
