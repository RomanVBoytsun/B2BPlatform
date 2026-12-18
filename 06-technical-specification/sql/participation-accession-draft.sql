-- Participation & Accession Service database. Draft only; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.accession_agreement (
    accession_agreement_id uuid PRIMARY KEY,
    owner_organization_id uuid NOT NULL,
    joining_organization_id uuid NOT NULL,
    effective_date date NOT NULL,
    termination_date date,
    state text NOT NULL DEFAULT 'REGISTERED',
    registered_at timestamptz NOT NULL DEFAULT now(),
    terminated_at timestamptz,
    CONSTRAINT ck_accession_different_parties
        CHECK (owner_organization_id <> joining_organization_id),
    CONSTRAINT ck_accession_termination_date
        CHECK (termination_date IS NULL OR termination_date >= effective_date),
    CONSTRAINT ck_accession_state
        CHECK (state IN ('REGISTERED', 'TERMINATED')),
    CONSTRAINT ck_accession_termination_consistency
        CHECK (
            (state = 'REGISTERED' AND termination_date IS NULL AND terminated_at IS NULL)
            OR
            (state = 'TERMINATED' AND termination_date IS NOT NULL AND terminated_at IS NOT NULL)
        ),
);
-- One internal number per accession agreement and numbering organization.
-- Each organization has a separate Participation & Accession DB under ADR-127.
CREATE TABLE app.accession_internal_number (
    accession_internal_number_id uuid NOT NULL,
    accession_agreement_id uuid NOT NULL
        REFERENCES app.accession_agreement(accession_agreement_id) ON DELETE RESTRICT,
    numbering_organization_id uuid NOT NULL,
    assigned_number text NOT NULL,
    assigned_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT pk_accession_internal_number PRIMARY KEY (accession_internal_number_id),
    CONSTRAINT uq_accession_internal_number_party UNIQUE (accession_agreement_id, numbering_organization_id),
    CONSTRAINT uq_accession_internal_number_value UNIQUE (numbering_organization_id, assigned_number)
);
CREATE INDEX ix_accession_internal_number_agreement
    ON app.accession_internal_number (accession_agreement_id);

CREATE INDEX ix_accession_joining_org
    ON app.accession_agreement (joining_organization_id, effective_date DESC);

CREATE TABLE app.participation (
    participation_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL,
    accession_agreement_id uuid NOT NULL
        REFERENCES app.accession_agreement(accession_agreement_id) ON DELETE RESTRICT,
    participation_type text NOT NULL CHECK (participation_type = 'USER'),
    state text NOT NULL DEFAULT 'PENDING',
    effective_from date NOT NULL,
    effective_to date,
    activated_at timestamptz,
    terminated_at timestamptz,
    CONSTRAINT ck_participation_state
        CHECK (state IN ('PENDING', 'ACTIVE', 'TERMINATED')),
    CONSTRAINT ck_participation_period
        CHECK (effective_to IS NULL OR effective_to >= effective_from),
    CONSTRAINT ck_participation_activation
        CHECK (
            (state = 'PENDING' AND activated_at IS NULL AND terminated_at IS NULL)
            OR
            (state = 'ACTIVE' AND activated_at IS NOT NULL AND effective_to IS NULL AND terminated_at IS NULL)
            OR
            (state = 'TERMINATED' AND terminated_at IS NOT NULL AND effective_to IS NOT NULL)
        )
);
CREATE UNIQUE INDEX uq_participation_active_org_type
    ON app.participation (organization_id, participation_type)
    WHERE state = 'ACTIVE';
CREATE INDEX ix_participation_org_state
    ON app.participation (organization_id, state);
CREATE INDEX ix_participation_agreement
    ON app.participation (accession_agreement_id, effective_from DESC);

-- Tenant readiness is verified through Tenant Lifecycle API/event, not a cross-DB FK.
-- Access Management owns ClientGrant revocation; Tenant Lifecycle owns tenant type/state.
-- Party-scoped internal numbers are issued by Document Registry and stored in accession_internal_number.
-- Each organization-specific Participation DB stores only the number assigned to its organization under ADR-127; no client-supplied number is accepted.
-- Historical participation periods are retained; repeat participation uses a new period record.
-- responsible organization/user references are cross-service references; no cross-database FKs.
