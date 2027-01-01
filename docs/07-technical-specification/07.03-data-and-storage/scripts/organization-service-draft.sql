-- Organization Service database. Draft only; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.organization (
    organization_id uuid PRIMARY KEY,
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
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
        CHECK (length(trim(registration_key)) > 0 AND registration_key = trim(registration_key)),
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

-- Registration requests retain submitted identity data independently of Organization.
CREATE TABLE app.identity_registration_request (
    registration_request_id uuid PRIMARY KEY,
    subject_type text NOT NULL,
    country_code char(2) NOT NULL,
    registration_key varchar(20) NOT NULL,
    inn varchar(12) NOT NULL,
    legal_name text NOT NULL,
    legal_address text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    source_owner_organization_id uuid,
    source_counterparty_id uuid,
    CONSTRAINT ck_identity_request_source_pair CHECK ((source_owner_organization_id IS NULL) = (source_counterparty_id IS NULL)),
    CONSTRAINT ck_identity_request_subject_type
        CHECK (subject_type IN ('LEGAL_ENTITY', 'SOLE_PROPRIETOR')),
    CONSTRAINT ck_identity_request_country_ru CHECK (country_code = 'RU'),
    CONSTRAINT ck_identity_request_registration_key_not_empty
        CHECK (length(trim(registration_key)) > 0 AND registration_key = trim(registration_key)),
    CONSTRAINT ck_identity_request_inn_not_empty
        CHECK (length(trim(inn)) > 0),
    CONSTRAINT ck_identity_request_legal_name_not_empty
        CHECK (length(trim(legal_name)) > 0),
    CONSTRAINT ck_identity_request_legal_address_not_empty
        CHECK (length(trim(legal_address)) > 0)
);
CREATE INDEX ix_identity_request_registration_key
    ON app.identity_registration_request (country_code, subject_type, registration_key);

CREATE TABLE app.identity_verification (
    verification_id uuid PRIMARY KEY,
    registration_request_id uuid NOT NULL
        REFERENCES app.identity_registration_request(registration_request_id) ON DELETE RESTRICT,
    result text NOT NULL CHECK (result IN ('PASSED', 'FAILED')),
    responsible_user_id uuid NOT NULL,
    checked_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_identity_verification_request UNIQUE (registration_request_id)
);
CREATE INDEX ix_identity_verification_request_checked
    ON app.identity_verification (registration_request_id, checked_at DESC);

CREATE TABLE app.identity_match_decision (
    decision_id uuid PRIMARY KEY,
    registration_request_id uuid NOT NULL
        REFERENCES app.identity_registration_request(registration_request_id) ON DELETE RESTRICT,
    decision_type text NOT NULL
        CHECK (decision_type IN ('MATCH_EXISTING', 'REGISTER_NEW')),
    registration_basis_type text,
    matched_organization_id uuid
        REFERENCES app.organization(organization_id) ON DELETE RESTRICT,
    resulting_organization_id uuid NOT NULL
        REFERENCES app.organization(organization_id) ON DELETE RESTRICT,
    responsible_user_id uuid NOT NULL,
    decided_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_identity_match_decision_request UNIQUE (registration_request_id),
    CONSTRAINT ck_identity_decision_basis CHECK (
        (decision_type = 'MATCH_EXISTING' AND registration_basis_type IS NULL)
        OR (decision_type = 'REGISTER_NEW' AND registration_basis_type IS NOT NULL
            AND registration_basis_type IN ('OWNER_INITIALIZATION','ACCESSION_AGREEMENT','CLIENT_ACCESS'))
    ),
    CONSTRAINT ck_identity_decision_target
        CHECK (
            (decision_type = 'MATCH_EXISTING' AND matched_organization_id IS NOT NULL AND resulting_organization_id = matched_organization_id)
            OR
            (decision_type = 'REGISTER_NEW' AND matched_organization_id IS NULL)
        )
);
CREATE UNIQUE INDEX uq_identity_owner_initialization ON app.identity_match_decision (registration_basis_type) WHERE registration_basis_type = 'OWNER_INITIALIZATION';
CREATE INDEX ix_identity_decision_request
    ON app.identity_match_decision (registration_request_id, decided_at DESC);

-- responsible_user_id is a cross-service reference; no FK to Workforce DB.
-- No automatic identity matching or merging is implemented.
-- API trims outer spaces before validation and comparison; no legal-format/check-digit validation in Stage 0. Verification PASSED and source-pair evidence are validated under the request lock by the service before commit. Cross-service references have no physical FK.

-- Durable outcome of an operation admitted by Access Management, in the owning database.
-- PENDING is retained upon unknown outcome; no TTL deletion or automatic cancellation.
CREATE TABLE app.protected_operation_outcome (
    operation_id uuid PRIMARY KEY,
    grant_id uuid NOT NULL,
    access_version bigint NOT NULL CHECK (access_version > 0),
    caller_service_id text NOT NULL CHECK (length(btrim(caller_service_id)) > 0),
    resource_scope text NOT NULL CHECK (length(btrim(resource_scope)) > 0),
    recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
    outcome text NOT NULL CHECK (outcome IN ('PENDING','CONFIRMED_COMPLETED','CONFIRMED_CANCELLED')),
    evidence_id text,
    created_at timestamptz NOT NULL DEFAULT now(),
    resolved_at timestamptz,
    CHECK ((outcome='PENDING') = (resolved_at IS NULL)),
    CHECK ((outcome='PENDING' AND evidence_id IS NULL) OR
        (outcome <> 'PENDING' AND evidence_id IS NOT NULL AND length(btrim(evidence_id)) > 0))
);
-- Bind the admission before protected effects; persist confirmed write outcomes atomically with
-- business changes, read/stream outcomes only after completion of delivery; no-effect only with
-- authoritative proof that further execution/delivery cannot occur. Restore requires current fencing/evidence.

CREATE TABLE app.organization_link_route (
 organization_id uuid NOT NULL REFERENCES app.organization ON DELETE RESTRICT,
 owner_organization_id uuid NOT NULL, counterparty_id uuid NOT NULL, placement_id uuid NOT NULL,
 link_version bigint NOT NULL CHECK(link_version>0), recovery_generation bigint NOT NULL CHECK(recovery_generation>0),
 operation_id uuid NOT NULL UNIQUE, state text NOT NULL CHECK(state IN ('PENDING','ACTIVE','CLOSED')),
 updated_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY(organization_id,owner_organization_id,counterparty_id,link_version)
);
CREATE INDEX ix_org_route ON app.organization_link_route(organization_id,state);
CREATE TABLE app.organization_route_inventory (
 operation_id uuid PRIMARY KEY, placement_id uuid NOT NULL, recovery_generation bigint NOT NULL CHECK(recovery_generation>0),
 owner_service_id text NOT NULL CHECK(owner_service_id IN ('Counterparty','Tenant Lifecycle')),
 inventory_digest text NOT NULL CHECK(inventory_digest ~ '^[0-9a-f]{64}$'), confirmed_at timestamptz NOT NULL
);
-- Complete inventory requires authoritative placement set and verified counterparty inventories; old generation cannot prove completeness.
-- Serialize route intent and global update by organization; pending routes block final fan-out resolution. No FK to other databases.
