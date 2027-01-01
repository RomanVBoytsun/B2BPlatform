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
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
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
    is_current_position boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_employment_employee_org
        FOREIGN KEY (organization_id, employee_id)
        REFERENCES app.employee(organization_id, employee_id) ON DELETE RESTRICT,
    CONSTRAINT fk_employment_position_org
        FOREIGN KEY (organization_id, position_id)
        REFERENCES app.position(organization_id, position_id) ON DELETE RESTRICT,
    CONSTRAINT ck_employment_period
        CHECK (effective_to IS NULL OR effective_to >= effective_from),
    CHECK (NOT is_current_position OR effective_to IS NULL)
);
CREATE UNIQUE INDEX uq_employment_current_position ON app.employment (organization_id, employee_id) WHERE is_current_position;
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
    admission_closed boolean NOT NULL DEFAULT true,
    admission_generation bigint NOT NULL DEFAULT 1 CHECK (admission_generation > 0),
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
    CONSTRAINT ck_account_reference_closed CHECK (account_state = 'ACTIVE' OR admission_closed),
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
    account_reference_id uuid NOT NULL REFERENCES app.account_reference(account_reference_id) ON DELETE RESTRICT,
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

-- GLOBAL: scoped user registration, retained independently of active affiliation.
CREATE TABLE app.user_employee_link (
    user_id uuid NOT NULL REFERENCES app.platform_user(user_id) ON DELETE RESTRICT,
    organization_id uuid NOT NULL,
    employee_id uuid NOT NULL,
    person_id uuid NOT NULL REFERENCES app.person(person_id) ON DELETE RESTRICT,
    PRIMARY KEY (user_id, organization_id, employee_id)
);
-- GLOBAL: verified operator decisions; only evidence references, never identity documents or secrets.
CREATE TABLE app.employee_identity_decision (
    decision_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    employee_id uuid NOT NULL,
    person_id uuid NOT NULL REFERENCES app.person(person_id) ON DELETE RESTRICT,
    decision_kind text NOT NULL CHECK (decision_kind IN ('REGISTER','MATCH')),
    operator_id uuid NOT NULL,
    evidence_reference text NOT NULL CHECK (length(trim(evidence_reference)) > 0),
    confirmed_at timestamptz NOT NULL,
    applied_at timestamptz
);
CREATE TABLE app.account_recovery_verification (
    verification_id uuid PRIMARY KEY,
    account_reference_id uuid NOT NULL REFERENCES app.account_reference(account_reference_id) ON DELETE RESTRICT,
    operator_id uuid NOT NULL,
    evidence_reference text NOT NULL CHECK (length(trim(evidence_reference)) > 0),
    confirmed_at timestamptz NOT NULL,
    expires_at timestamptz NOT NULL CHECK (expires_at > confirmed_at),
    consumed_by_operation_id uuid UNIQUE,
    consumed_at timestamptz,
    CHECK ((consumed_at IS NULL) = (consumed_by_operation_id IS NULL)),
    CHECK (consumed_at IS NULL OR (consumed_at >= confirmed_at AND consumed_at < expires_at))
);
-- GLOBAL: stable correlation is generated before external create; never derived from email.
CREATE TABLE app.account_operation (
    operation_id uuid PRIMARY KEY,
    person_id uuid NOT NULL REFERENCES app.person(person_id) ON DELETE RESTRICT,
    organization_id uuid NOT NULL,
    actor_id uuid NOT NULL,
    operation_type text NOT NULL CHECK (operation_type IN ('CREATE_OR_LINK','CHANGE_STATE','RECOVERY')),
    state text NOT NULL CHECK (state IN ('ACCEPTED','RUNNING','SUCCEEDED','FAILED')),
    request_digest text NOT NULL CHECK (request_digest ~ '^[0-9a-f]{64}$'),
    technical_external_id uuid UNIQUE,
    command_context jsonb NOT NULL, -- scoped IDs and non-secret request fields
    account_reference_id uuid REFERENCES app.account_reference(account_reference_id) ON DELETE RESTRICT,
    target_state text CHECK (target_state IN ('ACTIVE','BLOCKED','TERMINATED','REPLACED')),
    reconciliation_required boolean NOT NULL DEFAULT false,
    phase text NOT NULL,
    error_code text,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    CHECK ((state IN ('SUCCEEDED','FAILED')) = (completed_at IS NOT NULL)),
    CHECK (state <> 'SUCCEEDED' OR account_reference_id IS NOT NULL),
    CHECK (NOT reconciliation_required OR state = 'RUNNING')
);
ALTER TABLE app.account_recovery_verification ADD FOREIGN KEY (consumed_by_operation_id)
    REFERENCES app.account_operation(operation_id) ON DELETE RESTRICT;
-- GLOBAL: durable admission slots. These are reservations, not authorization.
-- GLOBAL: confirmed basis for the next Account after termination/replacement.
-- Only protected Workforce operator procedure; no raw evidence.
CREATE TABLE app.account_replacement_basis (
    account_basis_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    employee_id uuid NOT NULL, -- exact cross-database B3 reference
    person_id uuid NOT NULL REFERENCES app.person(person_id) ON DELETE RESTRICT,
    previous_account_reference_id uuid NOT NULL REFERENCES app.account_reference(account_reference_id) ON DELETE RESTRICT,
    operator_id uuid NOT NULL,
    evidence_reference text NOT NULL CHECK (length(trim(evidence_reference)) > 0),
    confirmed_at timestamptz NOT NULL DEFAULT now(),
    operation_id uuid UNIQUE REFERENCES app.account_operation(operation_id) ON DELETE RESTRICT,
    bound_at timestamptz,
    CHECK ((operation_id IS NULL) = (bound_at IS NULL)),
    CHECK (bound_at IS NULL OR bound_at >= confirmed_at)
);
CREATE INDEX ix_account_replacement_basis_scope ON app.account_replacement_basis(organization_id, employee_id, person_id, previous_account_reference_id);
CREATE UNIQUE INDEX uq_account_replacement_basis_unbound ON app.account_replacement_basis(organization_id, employee_id, person_id, previous_account_reference_id) WHERE operation_id IS NULL;
-- Validate exact Employee/Person/scope and last terminal Account under Person slot.
-- Bind once atomically with reservation and AccountOperation; do not release on timeout or FAILED.
-- No direct user insert/update, exposure of evidence_reference or unchecked cross-database links.

CREATE TABLE app.account_operation_slot (
    person_id uuid PRIMARY KEY REFERENCES app.person(person_id) ON DELETE RESTRICT,
    operation_id uuid NOT NULL UNIQUE REFERENCES app.account_operation(operation_id) ON DELETE RESTRICT,
    request_digest text NOT NULL CHECK (request_digest ~ '^[0-9a-f]{64}$'),
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE app.affiliation_history (
    affiliation_id uuid PRIMARY KEY,
    user_id uuid NOT NULL REFERENCES app.platform_user(user_id) ON DELETE RESTRICT,
    organization_id uuid NOT NULL,
    employee_id uuid NOT NULL,
    employment_id uuid NOT NULL,
    account_reference_id uuid NOT NULL REFERENCES app.account_reference(account_reference_id) ON DELETE RESTRICT,
    state text NOT NULL CHECK (state IN ('PENDING','ACTIVE','CLOSING','TERMINATED','CANCELLED')),
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    created_at timestamptz NOT NULL DEFAULT now(),
    ended_at timestamptz,
    CHECK ((state IN ('TERMINATED','CANCELLED')) = (ended_at IS NOT NULL))
);
CREATE UNIQUE INDEX uq_affiliation_nonterminal ON app.affiliation_history(user_id)
    WHERE state IN ('PENDING','ACTIVE','CLOSING');
CREATE TABLE app.affiliation_slot (
    user_id uuid PRIMARY KEY REFERENCES app.platform_user(user_id) ON DELETE RESTRICT,
    affiliation_id uuid NOT NULL UNIQUE REFERENCES app.affiliation_history(affiliation_id) ON DELETE RESTRICT,
    organization_id uuid NOT NULL,
    employee_id uuid NOT NULL,
    employment_id uuid NOT NULL,
    operation_id uuid NOT NULL UNIQUE,
    affiliation_state text NOT NULL CHECK (affiliation_state IN ('PENDING','ACTIVE','CLOSING')),
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0)
);
-- Slot acquisition and release must be serialized by the owning service.
-- Unknown external outcomes retain reservations. No TTL release.
-- GLOBAL or B3 in the DB owning the corresponding operation intent (no cross-DB FK).
CREATE TABLE app.workforce_operation (
    operation_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    actor_id uuid NOT NULL,
    operation_type text NOT NULL CHECK (operation_type IN ('CONFIRM_IDENTITY','ESTABLISH_AFFILIATION','TERMINATE_AFFILIATION','TERMINATE_EMPLOYMENT','CREATE_USER')),
    aggregate_id uuid NOT NULL,
    expected_version bigint CHECK (expected_version > 0),
    request_digest text NOT NULL CHECK (request_digest ~ '^[0-9a-f]{64}$'),
    -- References and dates only, never secrets or raw identity evidence.
    command_context jsonb NOT NULL,
    state text NOT NULL CHECK (state IN ('ACCEPTED','RUNNING','SUCCEEDED','FAILED')),
    phase text NOT NULL,
    reconciliation_required boolean NOT NULL DEFAULT false,
    result_reference uuid,
    error_code text,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    CHECK ((state IN ('SUCCEEDED','FAILED')) = (completed_at IS NOT NULL)),
    CHECK (NOT reconciliation_required OR state = 'RUNNING')
);
-- At least one primary employment while a worker has active periods: serialized by locking Employee
-- and validated within the same transaction; the partial index forbids two primary periods.
-- Slot/history updates, closed admission and operation intent are atomic in GLOBAL DB.
-- Account actual state is independently confirmed; admission_closed=true denies even while state=ACTIVE.
-- Multiple stores use durable intents, scoped versions and reconciliation, not distributed SQL.

CREATE TABLE app.invitation_proof (
 proof_id uuid PRIMARY KEY, purpose text NOT NULL CHECK(purpose IN ('INITIAL_ADMIN','EXISTING_ADMIN_INFORMATION')),
 verification_session_id uuid NOT NULL UNIQUE, confirmation_operation_id uuid NOT NULL UNIQUE,
 request_digest text NOT NULL CHECK(request_digest ~ '^[0-9a-f]{64}$'), invitation_id uuid NOT NULL, tenant_id uuid NOT NULL, owner_organization_id uuid NOT NULL, target_organization_id uuid NOT NULL,
 candidate_version bigint NOT NULL CHECK(candidate_version>0), generation bigint NOT NULL CHECK(generation>0), fence bigint NOT NULL CHECK(fence>0),
 subject_id uuid NOT NULL, expires_at timestamptz NOT NULL, verified_at timestamptz NOT NULL,
 state text NOT NULL CHECK(state IN ('VALID','REVOKED')), CHECK(expires_at>verified_at),
 UNIQUE(invitation_id,generation,subject_id)
);
-- Workforce owns restricted proof; Tenant Lifecycle authoritative consumption and fence. Before revocation confirm closure at Tenant; unknown is fail closed.

-- Invitation verification/delivery: restricted target Workforce B3 only; no raw token, personal address or challenge in global identity records.
CREATE TABLE app.invitation_secret (
 invitation_id uuid PRIMARY KEY, tenant_id uuid NOT NULL, owner_organization_id uuid NOT NULL, target_organization_id uuid NOT NULL,
 counterparty_id uuid NOT NULL, candidate_id uuid NOT NULL, candidate_version bigint NOT NULL CHECK(candidate_version>0),
 generation bigint NOT NULL CHECK(generation>0), fence bigint NOT NULL CHECK(fence>0),
 purpose text NOT NULL CHECK(purpose IN ('INITIAL_ADMIN','EXISTING_ADMIN_INFORMATION')),
 token_hmac bytea NOT NULL CHECK(octet_length(token_hmac)=32), key_version integer NOT NULL CHECK(key_version>0),
 recipient_ciphertext bytea NOT NULL CHECK(octet_length(recipient_ciphertext)>0), recipient_key_version integer NOT NULL CHECK(recipient_key_version>0),
 delivery_operation_id uuid NOT NULL UNIQUE, message_correlation_id uuid NOT NULL UNIQUE,
 delivery_state text NOT NULL CHECK(delivery_state IN ('PENDING','SENT','UNKNOWN','FAILED_NO_EFFECT')),
 sent_at timestamptz, delivery_retry_ciphertext bytea, delivery_retry_key_version integer, delivery_retry_expires_at timestamptz,
 CHECK((delivery_state='SENT')=(sent_at IS NOT NULL)),
 CHECK((delivery_retry_ciphertext IS NULL AND delivery_retry_key_version IS NULL AND delivery_retry_expires_at IS NULL) OR
 (delivery_retry_ciphertext IS NOT NULL AND delivery_retry_key_version>0 AND delivery_retry_key_version IS NOT NULL AND delivery_retry_expires_at IS NOT NULL AND delivery_state IN ('PENDING','UNKNOWN')))
);
CREATE TABLE app.invitation_email_verification (
 verification_session_id uuid PRIMARY KEY, invitation_id uuid NOT NULL REFERENCES app.invitation_secret(invitation_id) ON DELETE RESTRICT,
 start_operation_id uuid NOT NULL UNIQUE, challenge_id uuid NOT NULL UNIQUE, challenge_message_id uuid NOT NULL UNIQUE,
 session_hmac bytea NOT NULL CHECK(octet_length(session_hmac)=32), challenge_hmac bytea NOT NULL CHECK(octet_length(challenge_hmac)=32),
 session_retry_ciphertext bytea, challenge_retry_ciphertext bytea, retry_key_version integer CHECK(retry_key_version>0),
 CHECK ((session_retry_ciphertext IS NULL AND challenge_retry_ciphertext IS NULL) OR retry_key_version IS NOT NULL),
 key_version integer NOT NULL CHECK(key_version>0), expires_at timestamptz NOT NULL,
 attempts integer NOT NULL DEFAULT 0 CHECK(attempts>=0), state text NOT NULL CHECK(state IN ('PENDING','VERIFIED','CLOSED')),
 verified_at timestamptz, subject_id uuid, confirmation_operation_id uuid UNIQUE,
 CHECK(state<>'VERIFIED' OR (verified_at IS NOT NULL AND subject_id IS NOT NULL AND confirmation_operation_id IS NOT NULL)),
 CHECK(verified_at IS NULL OR verified_at<expires_at),
 CHECK(state='PENDING' OR (session_retry_ciphertext IS NULL AND challenge_retry_ciphertext IS NULL))
);
CREATE UNIQUE INDEX uq_invitation_email_open ON app.invitation_email_verification(invitation_id) WHERE state='PENDING';
ALTER TABLE app.invitation_proof ADD FOREIGN KEY(verification_session_id) REFERENCES app.invitation_email_verification(verification_session_id) ON DELETE RESTRICT;
-- Restricted session, challenge and immutable context checked before proof creation. Secrets removed from retry storage on sent/revocation.
-- No client-supplied confirmation flag; proof recorded only after successful challenge and binding to server-confirmed subject.
-- Secret HMAC keys/encryption keys live outside DB in existing restricted secret control; no raw secret in logs, audit or ordinary Outbox.
