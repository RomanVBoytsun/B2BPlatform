-- Access Management Service database. Draft only; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.role_assignment (
    role_assignment_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    user_id uuid NOT NULL,
    role_code text NOT NULL,
    assigned_by_user_id uuid NOT NULL,
    assigned_at timestamptz NOT NULL DEFAULT now(),
    revoked_at timestamptz,
    CONSTRAINT ck_role_assignment_role
        CHECK (role_code IN ('ADMINISTRATOR', 'MANAGER', 'EMPLOYEE')),
    CONSTRAINT ck_role_assignment_period
        CHECK (revoked_at IS NULL OR revoked_at >= assigned_at)
);
CREATE UNIQUE INDEX uq_role_assignment_active
    ON app.role_assignment (organization_id, user_id, role_code)
    WHERE revoked_at IS NULL;
CREATE INDEX ix_role_assignment_user
    ON app.role_assignment (organization_id, user_id);

CREATE TABLE app.client_grant (
    client_grant_id uuid PRIMARY KEY,
    executor_organization_id uuid NOT NULL,
    client_organization_id uuid NOT NULL,
    contract_basis_id uuid NOT NULL,
    state text NOT NULL,
    access_version bigint NOT NULL DEFAULT 1,
    granted_by_user_id uuid NOT NULL,
    granted_at timestamptz NOT NULL DEFAULT now(),
    revoked_at timestamptz,
    CONSTRAINT ck_client_grant_different_parties
        CHECK (executor_organization_id <> client_organization_id),
    CONSTRAINT ck_client_grant_state
        CHECK (state IN ('ACTIVE', 'REVOKING', 'REVOKED')),
    CONSTRAINT ck_client_grant_version
        CHECK (access_version > 0)
);
CREATE UNIQUE INDEX uq_client_grant_active_pair
    ON app.client_grant (executor_organization_id, client_organization_id)
    WHERE state IN ('ACTIVE', 'REVOKING');
CREATE INDEX ix_client_grant_client
    ON app.client_grant (client_organization_id, state);

CREATE TABLE app.operation_permit (
    operation_id uuid PRIMARY KEY,
    client_grant_id uuid NOT NULL,
    access_version bigint NOT NULL,
    caller_service_id text NOT NULL,
    operation_kind text NOT NULL,
    state text NOT NULL,
    acquired_at timestamptz NOT NULL DEFAULT now(),
    released_at timestamptz,
    CONSTRAINT fk_operation_permit_grant
        FOREIGN KEY (client_grant_id)
        REFERENCES app.client_grant (client_grant_id)
        ON DELETE RESTRICT,
    CONSTRAINT ck_operation_permit_state
        CHECK (state IN ('ACQUIRED', 'RELEASED')),
    CONSTRAINT ck_operation_permit_release
        CHECK ((state = 'ACQUIRED' AND released_at IS NULL) OR
               (state = 'RELEASED' AND released_at IS NOT NULL))
);
CREATE INDEX ix_operation_permit_active_grant
    ON app.operation_permit (client_grant_id, access_version)
    WHERE state = 'ACQUIRED';

-- organization_id/user_id/contract_basis_id are cross-service references, not FKs.
-- Confirm the precise uniqueness/history model against ADR-029/131 before migration.
