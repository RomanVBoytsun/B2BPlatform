-- Participation & Accession Service database. Draft only; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.accession_agreement (
    accession_agreement_id uuid PRIMARY KEY,
    owner_organization_id uuid NOT NULL,
    joining_organization_id uuid NOT NULL,
    internal_number text NOT NULL,
    external_number text,
    effective_date date NOT NULL,
    termination_date date,
    registered_at timestamptz NOT NULL DEFAULT now(),
    terminated_at timestamptz,
    CONSTRAINT ck_accession_different_parties
        CHECK (owner_organization_id <> joining_organization_id),
    CONSTRAINT ck_accession_termination_date
        CHECK (termination_date IS NULL OR termination_date >= effective_date),
    CONSTRAINT uq_accession_internal_number
        UNIQUE (internal_number)
);
CREATE INDEX ix_accession_joining_org
    ON app.accession_agreement (joining_organization_id, effective_date DESC);

CREATE TABLE app.participation (
    participation_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    accession_agreement_id uuid NOT NULL
        REFERENCES app.accession_agreement(accession_agreement_id) ON DELETE RESTRICT,
    participation_type text NOT NULL CHECK (participation_type = 'USER'),
    state text NOT NULL,
    effective_from date NOT NULL,
    effective_to date,
    activated_at timestamptz,
    terminated_at timestamptz,
    CONSTRAINT ck_participation_state
        CHECK (state IN ('PENDING', 'ACTIVE', 'TERMINATED')),
    CONSTRAINT ck_participation_period
        CHECK (effective_to IS NULL OR effective_to >= effective_from)
);
CREATE UNIQUE INDEX uq_participation_active_org_type
    ON app.participation (organization_id, participation_type)
    WHERE state = 'ACTIVE';
CREATE INDEX ix_participation_org_state
    ON app.participation (organization_id, state);

-- Tenant readiness is verified through Tenant Lifecycle API/event, not a cross-DB FK.
-- Agreement party snapshots, exact additional agreement fields and full state model must be checked against FR-018/019 before migration.
