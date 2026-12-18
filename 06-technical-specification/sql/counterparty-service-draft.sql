-- Counterparty Service database. Minimal confirmed-field draft only; not a migration.
-- Q-010 remains open: no unapproved business/contact attributes are introduced.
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
    responsible_employee_id uuid,
    internal_comment text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_counterparty_local_name
        CHECK (length(trim(local_name)) > 0),
    CONSTRAINT ck_counterparty_registration_numbers_array
        CHECK (jsonb_typeof(registration_numbers) = 'array')
);
CREATE INDEX ix_counterparty_owner_name
    ON app.local_counterparty (owner_organization_id, lower(local_name));
CREATE INDEX ix_counterparty_owner_org
    ON app.local_counterparty (owner_organization_id, organization_id)
    WHERE organization_id IS NOT NULL;

-- A confirmed global identity may be linked once within the same Executor's local register.
CREATE UNIQUE INDEX uq_counterparty_owner_global_identity
    ON app.local_counterparty (owner_organization_id, organization_id)
    WHERE organization_id IS NOT NULL;

-- organization_id, owner_organization_id and responsible_employee_id are cross-service references.
-- No bank details are stored. Contact-person structure, exact local business fields,
-- client_flag source synchronization and editability require Q-010/Access Management contract approval.
-- registration_numbers JSON array is provisional; normalize into child rows if exact multiplicity/search rules are approved.
