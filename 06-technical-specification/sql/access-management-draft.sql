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
-- Seed the three fixed roles and approved base permission matrix (06.27); owner-only capabilities remain separately scoped.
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
-- Lock pair first, then operation, then grant. No remote calls while holding locks.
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
