-- Tenant Lifecycle Service central catalog database. Draft only; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.tenant (
    tenant_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL UNIQUE,
    tenant_type text NOT NULL CHECK (tenant_type IN ('CLIENT', 'USER')),
    tenant_state text NOT NULL CHECK (tenant_state IN ('CREATING', 'ACTIVE', 'TERMINATED', 'DECOMMISSIONED')),
    created_at timestamptz NOT NULL DEFAULT now(),
    activated_at timestamptz,
    terminated_at timestamptz,
    CONSTRAINT ck_tenant_activated_state
        CHECK (tenant_state <> 'ACTIVE' OR activated_at IS NOT NULL),
    CONSTRAINT ck_tenant_terminated_state
        CHECK (tenant_state NOT IN ('TERMINATED', 'DECOMMISSIONED') OR terminated_at IS NOT NULL)
);

CREATE TABLE app.tenant_database_placement (
    placement_id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL REFERENCES app.tenant(tenant_id) ON DELETE RESTRICT,
    organization_id uuid NOT NULL,
    service_id varchar(100) NOT NULL,
    database_key varchar(200) NOT NULL,
    placement_state text NOT NULL CHECK (placement_state IN ('PENDING', 'PROVISIONING', 'READY', 'FAILED')),
    schema_version varchar(100),
    last_operation_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_tenant_database_placement_org_service UNIQUE (organization_id, service_id)
);
CREATE INDEX ix_tenant_database_placement_tenant ON app.tenant_database_placement (tenant_id);

-- database_key is opaque placement metadata. Never store connection strings or secrets.
-- organization_id is a cross-service reference to Organization DB; no cross-database FK.
-- Confirm placement cardinality and catalogue ownership against ADR-127 before migration.
