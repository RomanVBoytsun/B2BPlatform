-- Counterparty Service database. Confirmed-field draft only; not a migration bundle.
-- Q-010 remains open: do not add unapproved contact/business fields or local-card uniqueness.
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
    client_flag boolean NOT NULL DEFAULT false,
    client_grant_id uuid,
    client_grant_access_version bigint,
    responsible_employee_id uuid,
    internal_comment text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    CONSTRAINT ck_counterparty_local_name
        CHECK (length(trim(local_name)) > 0),
    CONSTRAINT ck_counterparty_registration_numbers_array
        CHECK (jsonb_typeof(registration_numbers) = 'array'),
    CONSTRAINT ck_counterparty_client_projection
        CHECK (
            (client_flag = false)
            OR
            (client_flag = true AND client_grant_id IS NOT NULL AND client_grant_access_version IS NOT NULL)
        )
);
CREATE INDEX ix_counterparty_owner_name
    ON app.local_counterparty (owner_organization_id, lower(local_name));
CREATE INDEX ix_counterparty_owner_org
    ON app.local_counterparty (owner_organization_id, organization_id)
    WHERE organization_id IS NOT NULL;

-- Deliberately no UNIQUE(owner_organization_id, organization_id):
-- Q-010 has not approved local-card uniqueness or multiplicity.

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
    source_event_id uuid NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (owner_organization_id, client_organization_id),
    CONSTRAINT uq_client_grant_projection_grant UNIQUE (grant_id)
);
CREATE INDEX ix_client_grant_projection_client
    ON app.client_grant_projection (client_organization_id, grant_state);

-- ContactPerson fields/cardinality are intentionally not materialized until Q-010 is resolved.
-- owner_organization_id, organization_id, responsible_employee_id, contract_id, document_card_id and grant_id are cross-service references; no cross-database FKs.
-- client_flag is a read-only projection of Access Management ClientGrant; never use it as authorization.
-- Only ACTIVE Grant projection sets client_flag=true. REVOKING/REVOKED/PENDING_AUDIT set it false.
-- Apply access_version/source_event_id ordering and Inbox deduplication to ignore duplicate or stale events.
-- Organization identity is checked through Organization Service before organization_id is linked.
-- Global legal/registration details are read-only from Organization Service; no editable duplicate is stored.
-- No bank details are stored. registration_numbers JSON array remains provisional pending exact multiplicity/search rules.
