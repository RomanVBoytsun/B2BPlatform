-- Independent Audit Service database. Draft only; not a migration bundle.
-- Apply infra.inbox_event from shared-infrastructure-v1.0.2.sql in the same database;
-- Inbox receipt and app.audit_event must commit in one transaction. No Audit Outbox is required.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.audit_event (
    audit_event_id uuid PRIMARY KEY,
    event_id uuid NOT NULL UNIQUE,
    producer_service_id text NOT NULL CHECK (char_length(btrim(producer_service_id)) > 0),
    category text NOT NULL CHECK (category IN (
        'ORGANIZATION_LIFECYCLE',
        'IDENTITY_ACCESS_MANAGEMENT',
        'CONTRACT_CREATE_UPDATE',
        'CONTRACT_APPROVAL',
        'CLIENT_ACCESS_LIFECYCLE'
    )),
    actor_reference text NOT NULL CHECK (char_length(btrim(actor_reference)) > 0),
    organization_id uuid NOT NULL,
    object_type text NOT NULL CHECK (char_length(btrim(object_type)) > 0),
    object_id uuid NOT NULL,
    occurred_at timestamptz NOT NULL,
    operation_id uuid NOT NULL,
    correlation_id uuid NOT NULL,
    result text NOT NULL CHECK (char_length(btrim(result)) > 0),
    phase text CHECK (phase IN ('PREPARATION', 'FINAL_OUTCOME')),
    request_digest text CHECK (request_digest ~ '^[0-9a-f]{64}
);
CREATE INDEX ix_audit_event_org_time
    ON app.audit_event (organization_id, occurred_at DESC);
CREATE INDEX ix_audit_event_object
    ON app.audit_event (object_type, object_id, occurred_at DESC);
CREATE INDEX ix_audit_event_actor_time
    ON app.audit_event (actor_reference, occurred_at DESC);

-- No UPDATE/DELETE API is defined. Database role grants must enforce append-only access.
-- Retention, partitioning and audit read matrix require approval; do not invent a retention period.
),
    CHECK ((phase IS NULL) = (request_digest IS NULL)),
    CONSTRAINT ck_audit_client_access_binding CHECK (
        category <> 'CLIENT_ACCESS_LIFECYCLE' OR (phase IS NOT NULL AND request_digest IS NOT NULL)
    ),
    accepted_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_audit_event_org_time
    ON app.audit_event (organization_id, occurred_at DESC);
CREATE INDEX ix_audit_event_object
    ON app.audit_event (object_type, object_id, occurred_at DESC);
CREATE INDEX ix_audit_event_actor_time
    ON app.audit_event (actor_reference, occurred_at DESC);

-- No UPDATE/DELETE API is defined. Database role grants must enforce append-only access.
-- Retention, partitioning and audit read matrix require approval; do not invent a retention period.
