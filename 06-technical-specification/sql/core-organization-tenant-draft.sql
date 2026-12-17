-- B2BPlatform PostgreSQL 18.7
-- Draft physical model for review. Not a migration bundle.
-- Apply only after approval of this schema and validation against ADR-127.

CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.organization (
    organization_id uuid PRIMARY KEY,
    subject_type text NOT NULL,
    country_code char(2) NOT NULL,
    registration_key varchar(20) NOT NULL,
    inn varchar(12) NOT NULL,
    legal_name text NOT NULL,
    legal_address text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_organization_subject_type
        CHECK (subject_type IN ('LEGAL_ENTITY', 'SOLE_PROPRIETOR')),
    CONSTRAINT ck_organization_country_ru
        CHECK (country_code = 'RU'),
    CONSTRAINT ck_organization_registration_key_not_empty
        CHECK (length(trim(registration_key)) > 0),
    CONSTRAINT ck_organization_inn_not_empty
        CHECK (length(trim(inn)) > 0),
    CONSTRAINT ck_organization_legal_name_not_empty
        CHECK (length(trim(legal_name)) > 0),
    CONSTRAINT ck_organization_legal_address_not_empty
        CHECK (length(trim(legal_address)) > 0),
    CONSTRAINT uq_organization_registration
        UNIQUE (country_code, subject_type, registration_key)
);

CREATE INDEX ix_organization_inn
    ON app.organization (inn);

CREATE TABLE app.identity_verification (
    verification_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    result text NOT NULL,
    responsible_user_id uuid NOT NULL,
    checked_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_identity_verification_organization
        FOREIGN KEY (organization_id)
        REFERENCES app.organization (organization_id)
        ON DELETE RESTRICT,
    CONSTRAINT ck_identity_verification_result
        CHECK (result IN ('PASSED', 'FAILED'))
);

CREATE INDEX ix_identity_verification_organization_checked
    ON app.identity_verification (organization_id, checked_at DESC);

-- Tenant Lifecycle central catalog.
-- database_key is an opaque placement key; never store connection strings/secrets here.
CREATE TABLE app.tenant (
    tenant_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL UNIQUE,
    tenant_type text NOT NULL,
    tenant_state text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    activated_at timestamptz,
    terminated_at timestamptz,
    CONSTRAINT ck_tenant_type
        CHECK (tenant_type IN ('CLIENT', 'USER')),
    CONSTRAINT ck_tenant_state
        CHECK (tenant_state IN ('CREATING', 'ACTIVE', 'TERMINATED', 'DECOMMISSIONED')),
    CONSTRAINT ck_tenant_activated_state
        CHECK (tenant_state <> 'ACTIVE' OR activated_at IS NOT NULL),
    CONSTRAINT ck_tenant_terminated_state
        CHECK (tenant_state NOT IN ('TERMINATED', 'DECOMMISSIONED') OR terminated_at IS NOT NULL)
);

CREATE TABLE app.tenant_database_placement (
    placement_id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    organization_id uuid NOT NULL,
    service_id varchar(100) NOT NULL,
    database_key varchar(200) NOT NULL,
    placement_state text NOT NULL,
    schema_version varchar(100),
    last_operation_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_tenant_database_placement_tenant
        FOREIGN KEY (tenant_id)
        REFERENCES app.tenant (tenant_id)
        ON DELETE RESTRICT,
    CONSTRAINT uq_tenant_database_placement_org_service
        UNIQUE (organization_id, service_id),
    CONSTRAINT ck_tenant_database_placement_state
        CHECK (placement_state IN ('PENDING', 'PROVISIONING', 'READY', 'FAILED'))
);

CREATE INDEX ix_tenant_database_placement_tenant
    ON app.tenant_database_placement (tenant_id);

-- Organization and Tenant IDs are cross-service references.
-- No cross-database foreign key is defined by design.
