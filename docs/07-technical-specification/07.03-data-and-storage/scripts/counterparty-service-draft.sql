-- Counterparty Service database. Prototype model; draft only, not a migration bundle.
-- Local fields remain private to owner_organization_id regardless of ClientGrant state.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.local_counterparty (
    counterparty_id uuid PRIMARY KEY,
    owner_organization_id uuid NOT NULL,
    organization_id uuid,
    local_name text NOT NULL,
    country_code text NOT NULL,
    registration_numbers jsonb NOT NULL DEFAULT '[]'::jsonb,
    legal_address text,
    postal_address text,
    interaction_description text,
    responsible_employee_id uuid,
    internal_comment text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    CONSTRAINT ck_counterparty_not_owner CHECK (organization_id IS NULL OR organization_id <> owner_organization_id),
    CONSTRAINT ck_counterparty_local_name
        CHECK (length(trim(local_name)) > 0),
    CONSTRAINT ck_counterparty_registration_numbers_array
        CHECK (jsonb_typeof(registration_numbers) = 'array'),
    CONSTRAINT ck_counterparty_country_code
        CHECK (country_code = 'RU')
);
CREATE INDEX ix_counterparty_owner_name
    ON app.local_counterparty (owner_organization_id, lower(local_name));
CREATE UNIQUE INDEX uq_counterparty_owner_org
    ON app.local_counterparty (owner_organization_id, organization_id)
    WHERE organization_id IS NOT NULL;

-- One linked local card per confirmed global Organization within an owner organization.
-- Unlinked cards are not deduplicated by name/address and remain independent.

CREATE TABLE app.contact_person (
    contact_person_id uuid PRIMARY KEY,
    counterparty_id uuid NOT NULL
        REFERENCES app.local_counterparty(counterparty_id) ON DELETE RESTRICT,
    full_name text NOT NULL CHECK (char_length(btrim(full_name)) > 0),
    position_title text,
    phone text,
    email text,
    comment text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_contact_person_counterparty
    ON app.contact_person (counterparty_id, full_name);

-- Candidate for first client administrator; one selected contact per card.
ALTER TABLE app.contact_person ADD CONSTRAINT uq_contact_card_id UNIQUE (counterparty_id, contact_person_id);
CREATE TABLE app.admin_candidate (
  counterparty_id uuid PRIMARY KEY REFERENCES app.local_counterparty(counterparty_id) ON DELETE RESTRICT,
  contact_person_id uuid NOT NULL,
  version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
  updated_at timestamptz NOT NULL DEFAULT now(),
  updated_by uuid NOT NULL,
  CONSTRAINT fk_admin_candidate_contact FOREIGN KEY (counterparty_id, contact_person_id)
    REFERENCES app.contact_person(counterparty_id, contact_person_id) ON DELETE RESTRICT ON UPDATE RESTRICT
);
-- Parent card CAS and invitation/assignment fencing are mandatory before changing candidate.
CREATE TABLE app.counterparty_contract_reference (
    counterparty_contract_reference_id uuid PRIMARY KEY,
    counterparty_id uuid NOT NULL
        REFERENCES app.local_counterparty(counterparty_id) ON DELETE RESTRICT,
    contract_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_counterparty_contract_reference UNIQUE (counterparty_id, contract_id)
);
CREATE INDEX ix_counterparty_contract_reference_contract
    ON app.counterparty_contract_reference (contract_id);

CREATE TABLE app.counterparty_document_reference (
    counterparty_document_reference_id uuid PRIMARY KEY,
    counterparty_id uuid NOT NULL
        REFERENCES app.local_counterparty(counterparty_id) ON DELETE RESTRICT,
    document_card_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT uq_counterparty_document_reference UNIQUE (counterparty_id, document_card_id)
);
CREATE INDEX ix_counterparty_document_reference_document
    ON app.counterparty_document_reference (document_card_id);

CREATE TABLE app.client_grant_projection (
    owner_organization_id uuid NOT NULL,
    client_organization_id uuid NOT NULL,
    grant_id uuid NOT NULL,
    grant_state text NOT NULL CHECK (grant_state IN ('PENDING_AUDIT', 'ACTIVE', 'REVOKING', 'REVOKED')),
    access_version bigint NOT NULL CHECK (access_version > 0),
    aggregate_version bigint NOT NULL CHECK (aggregate_version > 0),
    source_event_id uuid NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (owner_organization_id, client_organization_id),
    CONSTRAINT uq_client_grant_projection_grant UNIQUE (grant_id)
);
CREATE INDEX ix_client_grant_projection_client
    ON app.client_grant_projection (client_organization_id, grant_state);

CREATE TABLE app.protected_operation_outcome (
  operation_id uuid PRIMARY KEY,
  grant_id uuid NOT NULL,
  access_version bigint NOT NULL CHECK (access_version > 0),
  caller_service_id text NOT NULL,
  resource_scope text NOT NULL,
  recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
  outcome text NOT NULL CHECK (outcome IN ('CONFIRMED_COMPLETED','CONFIRMED_CANCELLED','UNKNOWN')),
  evidence_id uuid,
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT ck_counterparty_outcome_evidence CHECK
    ((outcome = 'UNKNOWN' AND evidence_id IS NULL) OR (outcome <> 'UNKNOWN' AND evidence_id IS NOT NULL))
);
-- Local contacts are private to the card owner; ClientGrant does not expose them to another organization.
-- owner_organization_id, organization_id, responsible_employee_id, contract_id, document_card_id and grant_id are cross-service references; no cross-database FKs.
-- clientFlag is computed from the single client_grant_projection, joined by owner_organization_id and confirmed organization_id; absent row without authoritative confirmation => UNKNOWN (clientFlag null). No duplicate flag or Grant columns in local_counterparty.
-- Only authoritatively confirmed ACTIVE sets clientFlag=true; UNKNOWN stays null. REVOKING/REVOKED/PENDING_AUDIT set it false.
-- Compare aggregate_version/access_version only for the same grant_id; a new grant or absent projection requires authoritative reconciliation by pair. Inbox deduplicates events; serialize projection changes per pair.
-- Organization identity is checked through Organization Service before organization_id is linked.
-- Global legal/registration details are read-only from Organization Service; no editable duplicate is stored.
-- No bank details are stored. registration_numbers is an array of confirmed local registration identifiers.

CREATE OR REPLACE FUNCTION app.prevent_counterparty_identity_change()
RETURNS trigger LANGUAGE plpgsql AS $identity$
BEGIN
    IF NEW.counterparty_id IS DISTINCT FROM OLD.counterparty_id
       OR NEW.owner_organization_id IS DISTINCT FROM OLD.owner_organization_id
       OR (OLD.organization_id IS NOT NULL AND NEW.organization_id IS DISTINCT FROM OLD.organization_id) THEN
        RAISE EXCEPTION 'Confirmed counterparty identity is immutable' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END;
$identity$;
CREATE TRIGGER trg_counterparty_identity_immutable
BEFORE UPDATE ON app.local_counterparty
FOR EACH ROW EXECUTE FUNCTION app.prevent_counterparty_identity_change();

CREATE OR REPLACE FUNCTION app.prevent_contact_identity_change()
RETURNS trigger LANGUAGE plpgsql AS $contact_guard$
BEGIN
  IF NEW.contact_person_id IS DISTINCT FROM OLD.contact_person_id
     OR NEW.counterparty_id IS DISTINCT FROM OLD.counterparty_id THEN
    RAISE EXCEPTION 'Contact identity is immutable' USING ERRCODE = '23514';
  END IF;
  RETURN NEW;
END;
$contact_guard$;
CREATE TRIGGER trg_contact_identity_immutable
BEFORE UPDATE ON app.contact_person FOR EACH ROW
EXECUTE FUNCTION app.prevent_contact_identity_change();

CREATE TABLE app.organization_link_route_intent (
 operation_id uuid PRIMARY KEY, owner_organization_id uuid NOT NULL, counterparty_id uuid NOT NULL,
 organization_id uuid NOT NULL, placement_id uuid NOT NULL, link_version bigint NOT NULL CHECK(link_version>0),
 recovery_generation bigint NOT NULL CHECK(recovery_generation>0), state text NOT NULL CHECK(state IN ('PENDING','ACTIVE','CLOSED')),
 UNIQUE(counterparty_id,link_version)
);
-- Local link activation and intent are atomic; register PENDING remotely before local effect, confirm outcome after commit; retry same operation.

-- Durable coordination of the approved user invite command in the owner's existing B3.
-- The shared infra.idempotency_record is installed before service migrations.
CREATE TABLE app.invitation_request_operation (
    operation_id uuid PRIMARY KEY,
    counterparty_id uuid NOT NULL REFERENCES app.local_counterparty(counterparty_id) ON DELETE RESTRICT,
    idempotency_record_id uuid NOT NULL UNIQUE REFERENCES infra.idempotency_record(idempotency_record_id) ON DELETE RESTRICT,
    actor_user_id uuid NOT NULL,
    expected_card_version bigint NOT NULL CHECK(expected_card_version > 0),
    candidate_id uuid NOT NULL,
    candidate_version bigint NOT NULL CHECK(candidate_version > 0),
    target_organization_id uuid NOT NULL,
    action text NOT NULL CHECK(action IN ('ISSUE','REISSUE')),
    invitation_id uuid NOT NULL UNIQUE,
    previous_invitation_id uuid,
    tenant_id uuid NOT NULL,
    purpose text NOT NULL CHECK(purpose IN ('INITIAL_ADMIN','EXISTING_ADMIN_INFORMATION')),
    close_operation_id uuid UNIQUE,
    previous_generation bigint CHECK(previous_generation > 0),
    previous_fence bigint CHECK(previous_fence > 0),
    issue_generation bigint CHECK(issue_generation > 0),
    issue_fence bigint CHECK(issue_fence > 0),
    recovery_generation bigint NOT NULL CHECK(recovery_generation > 0),
    outcome text NOT NULL CHECK(outcome IN ('PENDING','COMMITTED','NO_EFFECT')),
    created_at timestamptz NOT NULL DEFAULT now(),
    resolved_at timestamptz,
    CHECK ((action='REISSUE' AND previous_invitation_id IS NOT NULL AND previous_generation IS NOT NULL AND previous_fence IS NOT NULL AND close_operation_id IS NOT NULL) OR (action='ISSUE' AND previous_invitation_id IS NULL AND previous_generation IS NULL AND previous_fence IS NULL AND close_operation_id IS NULL)),
    CHECK ((issue_generation IS NULL) = (issue_fence IS NULL)),
    CHECK (previous_invitation_id IS DISTINCT FROM invitation_id),
    CHECK (outcome <> 'COMMITTED' OR issue_generation IS NOT NULL),
    CHECK ((outcome='PENDING') = (resolved_at IS NULL)),
    CHECK (resolved_at IS NULL OR resolved_at >= created_at)
);
CREATE UNIQUE INDEX uq_invite_request_pending_card ON app.invitation_request_operation(counterparty_id) WHERE outcome='PENDING';
CREATE INDEX ix_invite_request_card_history ON app.invitation_request_operation(counterparty_id,created_at DESC,operation_id DESC);
-- Insert intent with shared idempotency record under parent card lock/CAS.
-- Stable close/issue IDs, candidate, target and previous context immutable; set the issue generation/fence once only after authoritative closure.
-- NO_EFFECT proves no new invitation; already closed old generation remains closed. Never delete pending intent or infer cancellation from TTL.
-- No secrets or contact snapshots; candidate relation is an immutable technical reference, not an ownership FK to a deletable contact.
