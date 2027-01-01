-- Shared infrastructure DDL model v1.0.1.
-- Canonical schema component for service-owned PostgreSQL databases.
-- Apply the complete template independently to each organization_id + service_id service database.
-- This creates local tables in that database; it does NOT create shared runtime
-- tables or a shared database across services/organizations (ADR-127/128/144).
-- v1.0.1 aligns schema_version and the stored event envelope with 06.25.
-- Retention periods, retry intervals, worker concurrency and claim algorithms
-- remain service/operation configuration and are not prescribed here.

CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE infra.outbox_event (
    event_id uuid NOT NULL,
    event_type text NOT NULL,
    schema_version integer NOT NULL,
    occurred_at timestamptz NOT NULL,
    producer_service_id text NOT NULL,
    actor_subject text,
    organization_id uuid,
    tenant_id uuid,
    service_scope text NOT NULL,
    aggregate_type text NOT NULL,
    aggregate_id uuid NOT NULL,
    aggregate_version integer NOT NULL,
    operation_id uuid NOT NULL,
    correlation_id uuid NOT NULL,
    causation_id uuid,
    payload jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT pk_outbox_event PRIMARY KEY (event_id),
    CONSTRAINT ck_outbox_event_schema_version CHECK (schema_version >= 1),
    CONSTRAINT ck_outbox_event_aggregate_version CHECK (aggregate_version >= 0),
    CONSTRAINT ck_outbox_event_payload_object CHECK (jsonb_typeof(payload) = 'object')
);

-- Delivery state is tracked per recipient; one event can target multiple services.
CREATE TABLE infra.outbox_delivery (
    event_id uuid NOT NULL,
    recipient_service_id text NOT NULL,
    delivery_status text NOT NULL DEFAULT 'PENDING',
    attempt_count integer NOT NULL DEFAULT 0,
    next_attempt_at timestamptz NOT NULL DEFAULT now(),
    claimed_by text,
    claim_until timestamptz,
    last_attempt_at timestamptz,
    delivered_at timestamptz,
    quarantined_at timestamptz,
    last_error_code text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT pk_outbox_delivery PRIMARY KEY (event_id, recipient_service_id),
    CONSTRAINT fk_outbox_delivery_event FOREIGN KEY (event_id)
        REFERENCES infra.outbox_event (event_id) ON DELETE RESTRICT,
    CONSTRAINT ck_outbox_delivery_status
        CHECK (delivery_status IN ('PENDING', 'CLAIMED', 'DELIVERED', 'QUARANTINED')),
    CONSTRAINT ck_outbox_delivery_attempt_count CHECK (attempt_count >= 0),
    CONSTRAINT ck_outbox_delivery_claim CHECK (
        (delivery_status = 'CLAIMED' AND claimed_by IS NOT NULL AND claim_until IS NOT NULL)
        OR
        (delivery_status <> 'CLAIMED' AND claimed_by IS NULL AND claim_until IS NULL)
    ),
    CONSTRAINT ck_outbox_delivery_delivered_at
        CHECK ((delivery_status = 'DELIVERED') = (delivered_at IS NOT NULL)),
    CONSTRAINT ck_outbox_delivery_quarantined_at
        CHECK ((delivery_status = 'QUARANTINED') = (quarantined_at IS NOT NULL))
);

CREATE INDEX ix_outbox_delivery_status_next_attempt_at
    ON infra.outbox_delivery (delivery_status, next_attempt_at);
CREATE INDEX ix_outbox_delivery_claim_until
    ON infra.outbox_delivery (claim_until)
    WHERE delivery_status = 'CLAIMED';

-- Inbox receipt is committed atomically with the consumer's local business effect.
CREATE TABLE infra.inbox_event (
    event_id uuid NOT NULL,
    event_type text NOT NULL,
    schema_version integer NOT NULL,
    producer_service_id text NOT NULL,
    received_at timestamptz NOT NULL DEFAULT now(),
    processed_at timestamptz NOT NULL,
    operation_id uuid NOT NULL,
    correlation_id uuid NOT NULL,
    causation_id uuid,
    CONSTRAINT pk_inbox_event PRIMARY KEY (event_id),
    CONSTRAINT ck_inbox_event_schema_version CHECK (schema_version >= 1)
);

CREATE INDEX ix_inbox_event_received_at ON infra.inbox_event (received_at);

-- Idempotency scope is local to this service DB: confirmed initiator + operation + key.
-- Store only the minimum result needed to replay the original response.
CREATE TABLE infra.idempotency_record (
    idempotency_record_id uuid NOT NULL,
    initiator_type text NOT NULL,
    initiator_id text NOT NULL,
    operation_id text NOT NULL,
    idempotency_key text NOT NULL,
    request_fingerprint text NOT NULL,
    record_status text NOT NULL,
    response_status smallint,
    response_body jsonb,
    resource_id uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    expires_at timestamptz,
    CONSTRAINT pk_idempotency_record PRIMARY KEY (idempotency_record_id),
    CONSTRAINT ck_idempotency_record_initiator_type
        CHECK (initiator_type IN ('USER', 'SERVICE')),
    CONSTRAINT ck_idempotency_record_status
        CHECK (record_status IN ('IN_PROGRESS', 'COMPLETED')),
    CONSTRAINT ck_idempotency_record_completion CHECK (
        (record_status = 'IN_PROGRESS' AND completed_at IS NULL)
        OR
        (record_status = 'COMPLETED' AND completed_at IS NOT NULL AND response_status IS NOT NULL)
    ),
    CONSTRAINT uq_idempotency_record_scope
        UNIQUE (initiator_type, initiator_id, operation_id, idempotency_key)
);

CREATE INDEX ix_idempotency_record_expires_at
    ON infra.idempotency_record (expires_at)
    WHERE expires_at IS NOT NULL;
