-- B2BPlatform PostgreSQL 18.7
-- Draft DDL for review; not a migration bundle.
-- Verify schema placement and role grants against ADR-127 before applying.

CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.employee (
    employee_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    surname text NOT NULL,
    given_name text NOT NULL,
    patronymic text,
    email text NOT NULL,
    phone text NOT NULL,
    person_id uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_employee_surname_not_empty CHECK (length(trim(surname)) > 0),
    CONSTRAINT ck_employee_given_name_not_empty CHECK (length(trim(given_name)) > 0),
    CONSTRAINT ck_employee_email_not_empty CHECK (length(trim(email)) > 0),
    CONSTRAINT ck_employee_phone_not_empty CHECK (length(trim(phone)) > 0)
);

CREATE INDEX ix_employee_org_name
    ON app.employee (organization_id, surname, given_name);

CREATE INDEX ix_employee_org_email
    ON app.employee (organization_id, lower(email));

CREATE INDEX ix_employee_org_phone
    ON app.employee (organization_id, phone);

CREATE TABLE app.position (
    position_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    name text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_position_name_not_empty CHECK (length(trim(name)) > 0),
    CONSTRAINT uq_position_org_name UNIQUE (organization_id, name)
);

CREATE TABLE app.employment (
    employment_id uuid PRIMARY KEY,
    employee_id uuid NOT NULL,
    organization_id uuid NOT NULL,
    position_id uuid NOT NULL,
    effective_from date NOT NULL,
    effective_to date,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_employment_employee
        FOREIGN KEY (employee_id) REFERENCES app.employee(employee_id) ON DELETE RESTRICT,
    CONSTRAINT fk_employment_position
        FOREIGN KEY (position_id) REFERENCES app.position(position_id) ON DELETE RESTRICT,
    CONSTRAINT ck_employment_period
        CHECK (effective_to IS NULL OR effective_to >= effective_from)
);

CREATE INDEX ix_employment_employee_period
    ON app.employment (employee_id, effective_from DESC);

CREATE INDEX ix_employment_org_position
    ON app.employment (organization_id, position_id);

-- One current employment per employee is NOT imposed here:
-- verify whether multiple concurrent employments are allowed by FR/ADR before adding a partial unique index.

CREATE TABLE app.user_identity_link (
    identity_link_id uuid PRIMARY KEY,
    user_id uuid NOT NULL,
    issuer text NOT NULL,
    subject text NOT NULL,
    linked_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_user_identity_issuer_subject UNIQUE (issuer, subject)
);

CREATE INDEX ix_user_identity_link_user
    ON app.user_identity_link (user_id);

-- Role assignment and ClientGrant physical schemas are intentionally not emitted here:
-- their final role matrix and full lifecycle constraints remain under review.
