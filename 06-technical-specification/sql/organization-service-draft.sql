-- Organization Service database. Draft only; not a migration bundle.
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
    CONSTRAINT ck_organization_country_ru CHECK (country_code = 'RU'),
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
CREATE INDEX ix_organization_inn ON app.organization (inn);

CREATE TABLE app.identity_verification (
    verification_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL REFERENCES app.organization(organization_id) ON DELETE RESTRICT,
    result text NOT NULL CHECK (result IN ('PASSED', 'FAILED')),
    responsible_user_id uuid NOT NULL,
    checked_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_identity_verification_org_checked
    ON app.identity_verification (organization_id, checked_at DESC);

-- Responsible user is a cross-service reference; no FK to Workforce DB.
-- Verify registration-key normalization, uniqueness scope and legal formats against FR-001..004 before migration.
