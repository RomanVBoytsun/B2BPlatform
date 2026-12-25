-- Tenant Lifecycle Service Central Owner DB draft; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.tenant (
    tenant_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL UNIQUE,
    tenant_type text NOT NULL CHECK (tenant_type IN ('OWNER', 'CLIENT', 'USER')),
    tenant_state text NOT NULL CHECK (tenant_state IN ('CREATING', 'ACTIVE', 'TERMINATED', 'DECOMMISSIONED')),
    setup_state text NOT NULL DEFAULT 'NOT_STARTED'
        CHECK (setup_state IN ('NOT_STARTED', 'IN_PROGRESS', 'READY')),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    activated_at timestamptz,
    terminated_at timestamptz,
    decommissioned_at timestamptz,
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    CONSTRAINT uq_tenant_id_organization UNIQUE (tenant_id, organization_id),
    CONSTRAINT ck_tenant_active_ready
        CHECK (tenant_state <> 'ACTIVE' OR setup_state = 'READY'),
    CONSTRAINT ck_tenant_lifecycle_timestamps CHECK (
        (tenant_state = 'CREATING' AND activated_at IS NULL AND terminated_at IS NULL AND decommissioned_at IS NULL)
        OR
        (tenant_state = 'ACTIVE' AND activated_at IS NOT NULL AND terminated_at IS NULL AND decommissioned_at IS NULL)
        OR
        (tenant_state = 'TERMINATED' AND activated_at IS NOT NULL AND terminated_at IS NOT NULL AND decommissioned_at IS NULL
            AND activated_at <= terminated_at)
        OR
        (tenant_state = 'DECOMMISSIONED' AND activated_at IS NOT NULL AND terminated_at IS NOT NULL AND decommissioned_at IS NOT NULL
            AND activated_at <= terminated_at AND terminated_at <= decommissioned_at)
    )
);

CREATE TABLE app.tenant_database_placement (
    placement_id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    organization_id uuid NOT NULL,
    service_id varchar(32) NOT NULL,
    database_name varchar(63) NOT NULL UNIQUE,
    placement_state text NOT NULL
        CHECK (placement_state IN ('PROVISIONING', 'READY', 'MAINTENANCE', 'FAILED')),
    last_operation_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_placement_tenant_org FOREIGN KEY (tenant_id, organization_id)
        REFERENCES app.tenant(tenant_id, organization_id) ON DELETE RESTRICT,
    CONSTRAINT uq_tenant_database_placement_org_service UNIQUE (organization_id, service_id)
);
CREATE INDEX ix_tenant_database_placement_tenant
    ON app.tenant_database_placement (tenant_id);

CREATE TABLE app.provisioning_operation (
    operation_id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL REFERENCES app.tenant(tenant_id) ON DELETE RESTRICT,
    state text NOT NULL CHECK (state IN ('ACCEPTED', 'RUNNING', 'SUCCEEDED', 'FAILED')),
    started_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    failure_code text,
    CONSTRAINT ck_provisioning_operation_completion
        CHECK (
            (state IN ('ACCEPTED', 'RUNNING') AND completed_at IS NULL)
            OR
            (state IN ('SUCCEEDED', 'FAILED') AND completed_at IS NOT NULL)
        )
);
CREATE INDEX ix_provisioning_operation_tenant
    ON app.provisioning_operation (tenant_id, started_at DESC);

-- Tenant Lifecycle owns tenant and placement catalog.
-- database_name is computed by trusted server-side provisioning; it is not client input.
-- No credentials, connection strings, host/port or migration schema version are stored here.
-- Service Migrator applies migrations; schema version is read from each service DB migration history.
-- Provisioner performs technical provisioning and cannot change Tenant business state.
-- Organization, Workforce, Participation and Access Management references are cross-service IDs; no cross-database FKs.
-- DECOMMISSIONED does not imply physical data deletion.
