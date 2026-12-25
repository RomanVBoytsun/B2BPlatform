-- Upgrade an existing service database from shared infrastructure DDL v1.0.1 to v1.0.2.
-- Run once per organization_id + service_id database by the Service Migrator.
-- This migration intentionally stops if legacy Outbox rows have aggregate_version < 1.
-- Such rows must be reconciled before the stricter invariant can be applied.
BEGIN;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM infra.outbox_event
        WHERE aggregate_version < 1
    ) THEN
        RAISE EXCEPTION
            'Cannot upgrade shared infrastructure DDL to v1.0.2: infra.outbox_event contains aggregate_version < 1';
    END IF;
END
$$;

ALTER TABLE infra.outbox_event
    DROP CONSTRAINT IF EXISTS ck_outbox_event_aggregate_version;

ALTER TABLE infra.outbox_event
    ALTER COLUMN aggregate_version TYPE bigint;

ALTER TABLE infra.outbox_event
    ADD CONSTRAINT ck_outbox_event_aggregate_version
    CHECK (aggregate_version >= 1) NOT VALID;

ALTER TABLE infra.outbox_event
    VALIDATE CONSTRAINT ck_outbox_event_aggregate_version;

COMMIT;
