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
        (tenant_state = 'TERMINATED' AND terminated_at IS NOT NULL AND decommissioned_at IS NULL
            AND (activated_at IS NULL OR activated_at <= terminated_at))
        OR
        (tenant_state = 'DECOMMISSIONED' AND terminated_at IS NOT NULL AND decommissioned_at IS NOT NULL
            AND (activated_at IS NULL OR activated_at <= terminated_at) AND terminated_at <= decommissioned_at)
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

-- Stable tenant-scoped preparation; a transient failure remains RUNNING.
ALTER TABLE app.provisioning_operation ADD COLUMN idempotency_record_id uuid UNIQUE;
ALTER TABLE app.provisioning_operation ADD CONSTRAINT uq_provisioning_operation_tenant UNIQUE (operation_id,tenant_id);
ALTER TABLE app.provisioning_operation ADD CONSTRAINT ck_provisioning_time CHECK (completed_at IS NULL OR completed_at >= started_at);
ALTER TABLE app.provisioning_operation ADD CONSTRAINT ck_provisioning_failure CHECK ((state='FAILED')=(failure_code IS NOT NULL));
ALTER TABLE app.tenant_database_placement ADD CONSTRAINT fk_placement_operation_tenant FOREIGN KEY(last_operation_id,tenant_id) REFERENCES app.provisioning_operation(operation_id,tenant_id) ON DELETE RESTRICT;
CREATE UNIQUE INDEX uq_provisioning_open_tenant ON app.provisioning_operation(tenant_id) WHERE state IN ('ACCEPTED','RUNNING');

CREATE TABLE app.tenant_type_preparation (
    preparation_ref uuid PRIMARY KEY,
    tenant_id uuid NOT NULL REFERENCES app.tenant(tenant_id) ON DELETE RESTRICT,
    participation_id uuid NOT NULL,
    tenant_version bigint NOT NULL CHECK(tenant_version>0),
    target_tenant_type text NOT NULL CHECK(target_tenant_type='USER'),
    state text NOT NULL CHECK(state IN ('PENDING','READY','CANCELLED','FAILED')),
    idempotency_record_id uuid NOT NULL UNIQUE,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    CHECK ((state='PENDING')=(completed_at IS NULL))
);
CREATE UNIQUE INDEX uq_type_preparation_open ON app.tenant_type_preparation(tenant_id,participation_id,tenant_version) WHERE state IN ('PENDING','READY');
CREATE TABLE app.tenant_command_operation (
    operation_ref uuid PRIMARY KEY,
    tenant_id uuid NOT NULL REFERENCES app.tenant(tenant_id) ON DELETE RESTRICT,
    operation_type text NOT NULL CHECK(operation_type IN ('CHANGE_TYPE','TERMINATE')),
    status text NOT NULL CHECK(status IN ('PENDING','COMPLETED','REJECTED')),
    idempotency_record_id uuid NOT NULL UNIQUE,
    expected_version bigint NOT NULL CHECK(expected_version>0),
    correlation_id uuid NOT NULL,
    preparation_ref uuid REFERENCES app.tenant_type_preparation(preparation_ref) ON DELETE RESTRICT,
    audit_event_id uuid,
    audit_ack_at timestamptz,
    authoritative_decision_ref uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    result jsonb,
    CHECK (audit_ack_at IS NULL OR audit_event_id IS NOT NULL),
    CHECK ((status='PENDING' AND completed_at IS NULL) OR (status<>'PENDING' AND completed_at IS NOT NULL AND result IS NOT NULL))
);
CREATE UNIQUE INDEX uq_tenant_command_open ON app.tenant_command_operation(tenant_id,operation_type) WHERE status='PENDING';

CREATE FUNCTION app.guard_tenant_transition() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NEW.tenant_id IS DISTINCT FROM OLD.tenant_id OR NEW.organization_id IS DISTINCT FROM OLD.organization_id OR
    NEW.created_at IS DISTINCT FROM OLD.created_at OR (OLD.tenant_type='OWNER')<>(NEW.tenant_type='OWNER') THEN
   RAISE EXCEPTION 'Tenant identity and OWNER type immutable' USING ERRCODE='23514';
 END IF;
 IF OLD.tenant_state IN ('TERMINATED','DECOMMISSIONED') AND NEW IS DISTINCT FROM OLD THEN
   RAISE EXCEPTION 'Terminated tenant cannot be reopened in stage 0' USING ERRCODE='23514';
 END IF;
 IF NEW.tenant_state='DECOMMISSIONED' OR (OLD.tenant_state='ACTIVE' AND NEW.tenant_state='CREATING') OR
    (OLD.setup_state='READY' AND NEW.setup_state<>'READY') OR
    (OLD.activated_at IS NOT NULL AND NEW.activated_at IS DISTINCT FROM OLD.activated_at) THEN
   RAISE EXCEPTION 'Invalid stage-0 tenant transition' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END; $$;
CREATE TRIGGER trg_tenant_transition BEFORE UPDATE ON app.tenant FOR EACH ROW EXECUTE FUNCTION app.guard_tenant_transition();
