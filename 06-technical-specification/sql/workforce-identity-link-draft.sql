-- Workforce & Identity Link Service: combined reference DDL, not a deployment bundle.
-- GLOBAL section belongs to the dedicated Workforce DB; B3 section is applied per organization.
-- Do not deploy the combined file as a single tenant database.
-- No password, password hash, OIDC token or session data is stored here.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

-- GLOBAL: canonical identity
CREATE TABLE app.person (
    person_id uuid PRIMARY KEY,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

-- B3: personnel; no cross-database foreign keys
CREATE TABLE app.employee (
    employee_id uuid PRIMARY KEY,
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    organization_id uuid NOT NULL,
    surname text NOT NULL,
    given_name text NOT NULL,
    patronymic text,
    email text NOT NULL,
    phone text NOT NULL,
    person_id uuid, -- opaque reference to global Workforce Person
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_employee_surname_not_empty CHECK (length(trim(surname)) > 0),
    CONSTRAINT ck_employee_given_name_not_empty CHECK (length(trim(given_name)) > 0),
    CONSTRAINT ck_employee_email_not_empty CHECK (length(trim(email)) > 0),
    CONSTRAINT ck_employee_phone_not_empty CHECK (length(trim(phone)) > 0),
    CONSTRAINT uq_employee_org_id UNIQUE (organization_id, employee_id)
);
CREATE INDEX ix_employee_org_name
    ON app.employee (organization_id, surname, given_name);
CREATE INDEX ix_employee_org_email
    ON app.employee (organization_id, lower(email));
CREATE INDEX ix_employee_org_phone
    ON app.employee (organization_id, phone);
CREATE INDEX ix_employee_person
    ON app.employee (person_id) WHERE person_id IS NOT NULL;

CREATE TABLE app.position (
    position_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    name text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_position_name_not_empty CHECK (length(trim(name)) > 0),
    CONSTRAINT uq_position_org_name UNIQUE (organization_id, name),
    CONSTRAINT uq_position_org_id UNIQUE (organization_id, position_id)
);

CREATE TABLE app.employment (
    employment_id uuid PRIMARY KEY,
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    employee_id uuid NOT NULL,
    organization_id uuid NOT NULL,
    position_id uuid NOT NULL,
    effective_from date NOT NULL,
    effective_to date,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_employment_employee_org
        FOREIGN KEY (organization_id, employee_id)
        REFERENCES app.employee(organization_id, employee_id) ON DELETE RESTRICT,
    CONSTRAINT fk_employment_position_org
        FOREIGN KEY (organization_id, position_id)
        REFERENCES app.position(organization_id, position_id) ON DELETE RESTRICT,
    CONSTRAINT ck_employment_period
        CHECK (effective_to IS NULL OR effective_to >= effective_from)
);
CREATE INDEX ix_employment_employee_period
    ON app.employment (employee_id, effective_from DESC);
CREATE INDEX ix_employment_org_position
    ON app.employment (organization_id, position_id);

-- GLOBAL: platform identity and account
CREATE TABLE app.platform_user (
    user_id uuid PRIMARY KEY,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

-- User-to-Person relationship is represented without imposing unapproved cardinality.
CREATE TABLE app.user_person_link (
    user_person_link_id uuid PRIMARY KEY,
    user_id uuid NOT NULL REFERENCES app.platform_user(user_id) ON DELETE RESTRICT,
    person_id uuid NOT NULL REFERENCES app.person(person_id) ON DELETE RESTRICT,
    linked_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (user_id, person_id)
);
CREATE INDEX ix_user_person_link_user ON app.user_person_link (user_id);
CREATE INDEX ix_user_person_link_person ON app.user_person_link (person_id);

CREATE TABLE app.account_reference (
    account_reference_id uuid PRIMARY KEY,
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    person_id uuid NOT NULL REFERENCES app.person(person_id) ON DELETE RESTRICT,
    external_account_id text NOT NULL,
    account_state text NOT NULL
        CHECK (account_state IN ('ACTIVE', 'BLOCKED', 'TERMINATED', 'REPLACED')),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    terminated_at timestamptz,
    CONSTRAINT ck_account_reference_external_id_not_empty
        CHECK (length(trim(external_account_id)) > 0),
    CONSTRAINT ck_account_reference_terminated_at
        CHECK (
            (account_state IN ('TERMINATED', 'REPLACED') AND terminated_at IS NOT NULL)
            OR
            (account_state IN ('ACTIVE', 'BLOCKED') AND terminated_at IS NULL)
        ),
    CONSTRAINT uq_account_reference_external_id UNIQUE (external_account_id)
);
-- FR-009: one Person can have at most one current Account; BLOCKED remains current until terminated/replaced.
-- This is not a Person-to-User uniqueness rule.
CREATE UNIQUE INDEX uq_account_reference_one_current_per_person
    ON app.account_reference (person_id)
    WHERE account_state IN ('ACTIVE', 'BLOCKED');

CREATE TABLE app.external_identity_link (
    identity_link_id uuid PRIMARY KEY,
    user_id uuid NOT NULL REFERENCES app.platform_user(user_id) ON DELETE RESTRICT,
    issuer text NOT NULL,
    subject text NOT NULL,
    account_reference_id uuid REFERENCES app.account_reference(account_reference_id) ON DELETE RESTRICT,
    linked_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_identity_issuer_not_empty CHECK (length(trim(issuer)) > 0),
    CONSTRAINT ck_identity_subject_not_empty CHECK (length(trim(subject)) > 0),
    CONSTRAINT uq_external_identity_issuer_subject UNIQUE (issuer, subject)
);
CREATE INDEX ix_external_identity_link_user
    ON app.external_identity_link (user_id);

-- Account credentials, password hashes, OIDC sessions and tokens remain in Keycloak.
-- RoleAssignment and permissions belong to Access Management and are not stored here.
-- No uniqueness constraint is imposed on Person-User or concurrent Employment periods.
-- Cross-service organization references are identifiers only; no cross-database FKs.

-- GLOBAL: durable admission slots. These are reservations, not authorization.
CREATE TABLE app.account_operation_slot (
    person_id uuid PRIMARY KEY REFERENCES app.person(person_id) ON DELETE RESTRICT,
    operation_id uuid NOT NULL UNIQUE,
    request_digest text NOT NULL CHECK (request_digest ~ '^[0-9a-f]{64}$'),
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE app.affiliation_slot (
    user_id uuid PRIMARY KEY REFERENCES app.platform_user(user_id) ON DELETE RESTRICT,
    organization_id uuid NOT NULL,
    employee_id uuid NOT NULL,
    employment_id uuid NOT NULL,
    operation_id uuid NOT NULL UNIQUE,
    affiliation_state text NOT NULL CHECK (affiliation_state IN ('PENDING','ACTIVE','CLOSING')),
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0)
);
-- Slot acquisition and release must be serialized by the owning service.
-- Unknown external outcomes retain reservations. No TTL release.
-- Terminal operation history, external correlation and migration are not implemented by these tables.
