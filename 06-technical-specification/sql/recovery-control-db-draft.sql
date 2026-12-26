-- Recovery Control DB only: outside replaced B3 set. Draft, not live fencing or deployment.
CREATE SCHEMA IF NOT EXISTS app;
CREATE TABLE app.recovery_authority (
 singleton boolean PRIMARY KEY CHECK(singleton),
 generation bigint NOT NULL CHECK(generation>0),
 updated_at timestamptz NOT NULL DEFAULT now()
);
-- No automatic initial value: provision only through trusted installation/authority reconciliation.
CREATE TABLE app.recovery_incident (
 incident_id uuid PRIMARY KEY,
 scope_type text NOT NULL CHECK(scope_type IN ('PLACEMENT','TENANT','PLATFORM')),
 target_id uuid,
 generation bigint UNIQUE CHECK(generation>0),
 state text NOT NULL CHECK(state IN ('CLOSING','QUARANTINED','AUTHORIZED','RESUMED')),
 manifest_digest text CHECK(manifest_digest ~ '^[0-9a-f]{64}$'),
 version bigint NOT NULL CHECK(version>0),
 operator_id uuid NOT NULL,
 operator_organization_id uuid NOT NULL,
 correlation_id uuid NOT NULL,
 created_at timestamptz NOT NULL DEFAULT now(),
 CHECK ((scope_type='PLATFORM')=(target_id IS NULL)),
 CHECK (state NOT IN ('AUTHORIZED','RESUMED') OR (generation IS NOT NULL AND manifest_digest IS NOT NULL))
);
CREATE TABLE app.recovery_scope_member (
 incident_id uuid NOT NULL REFERENCES app.recovery_incident ON DELETE RESTRICT,
 placement_id uuid NOT NULL,
 owner_service_id text NOT NULL,
 PRIMARY KEY(incident_id,placement_id)
);
-- Persist the current per-placement fence separately from the replaceable data.
CREATE TABLE app.recovery_scope_fence (
 placement_id uuid PRIMARY KEY,
 generation bigint NOT NULL CHECK(generation>0),
 incident_id uuid REFERENCES app.recovery_incident ON DELETE RESTRICT,
 admission_closed boolean NOT NULL,
 updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE app.recovery_evidence (
 evidence_id uuid PRIMARY KEY,
 incident_id uuid NOT NULL REFERENCES app.recovery_incident ON DELETE RESTRICT,
 generation bigint CHECK(generation>0),
 gate text NOT NULL CHECK(gate IN ('ADMISSION_CLOSED','OLD_WRITERS_FENCED','UNKNOWN_COMMITS_RECONCILED','GENERATION_ALLOCATED','RESTORE_ISOLATED','AUDIT_RECONCILED','HISTORY_RECONCILED','OUTBOX_INBOX_RECONCILED','OWNERS_READY','LOCAL_GENERATION_INSTALLED')),
 owner_service_id text NOT NULL,
 digest text NOT NULL CHECK(digest ~ '^[0-9a-f]{64}$'),
 verified_at timestamptz NOT NULL,
 CHECK (generation IS NOT NULL OR gate IN ('ADMISSION_CLOSED','OLD_WRITERS_FENCED','RESTORE_ISOLATED'))
);
CREATE TABLE app.recovery_resume_authorization (
 incident_id uuid PRIMARY KEY REFERENCES app.recovery_incident ON DELETE RESTRICT,
 generation bigint NOT NULL CHECK(generation>0),
 manifest_digest text NOT NULL CHECK(manifest_digest ~ '^[0-9a-f]{64}$'),
 operator_id uuid NOT NULL,
 operator_organization_id uuid NOT NULL,
 authorized_at timestamptz NOT NULL,
 resumed_at timestamptz,
 CHECK(resumed_at IS NULL OR resumed_at>=authorized_at)
);
-- Authority transactions serialize incident/overlapping scope, generation allocation, evidence and authorization.
-- A digest is only a binding to independently verified immutable evidence. No SQL row alone opens writers.
-- Current admission uses scope fence + exclusive live writer generation; enforcement is required at each owner.
-- Never bootstrap generation from an old backup; no automatic opening after complete authority loss.
