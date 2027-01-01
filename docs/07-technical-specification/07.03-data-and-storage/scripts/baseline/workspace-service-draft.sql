-- Workspace Service database. Draft only; projection data, not authoritative workflow state.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.task_projection (
    task_id uuid PRIMARY KEY,
    source_step_id uuid NOT NULL,
    process_instance_id uuid NOT NULL,
    contract_id uuid NOT NULL,
    owner_organization_id uuid NOT NULL,
    approval_revision integer NOT NULL CHECK (approval_revision > 0),
    organization_id uuid NOT NULL,
    assigned_user_id uuid NOT NULL,
    assigned_role_code text,
    task_state text NOT NULL,
    title text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    source_version bigint NOT NULL,
    CONSTRAINT ck_task_projection_state
        CHECK (task_state IN ('PENDING', 'ACTIVE', 'COMPLETED', 'REJECTED', 'CANCELLED')),
    CONSTRAINT ck_task_projection_version
        CHECK (source_version > 0)
);
CREATE UNIQUE INDEX uq_task_projection_source_step_assignee
    ON app.task_projection (source_step_id, assigned_user_id);
CREATE INDEX ix_task_projection_user_state
    ON app.task_projection (organization_id, assigned_user_id, task_state, updated_at DESC);
CREATE INDEX ix_task_projection_contract
    ON app.task_projection (contract_id);

-- IDs refer to authoritative records in Workflow and Contract databases; no cross-database FK.
-- task_id is the stable Workflow taskReferenceId; source_version is ProcessStep.version.
-- Consumer obtains the authoritative snapshot, locks by task_id and applies Inbox + projection atomically.
-- Lower versions are stale, equal versions must have identical canonical data or be quarantined.
-- No TTL deletes terminal projections before a separate retention policy is approved.

CREATE OR REPLACE FUNCTION app.guard_task_projection_update() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP='DELETE' THEN
        RAISE EXCEPTION 'Projection retained until approved retention policy' USING ERRCODE='23514';
    END IF;
    IF (NEW.task_id,NEW.source_step_id,NEW.process_instance_id,NEW.contract_id,NEW.owner_organization_id,NEW.approval_revision,NEW.organization_id,NEW.assigned_user_id,NEW.created_at)
       IS DISTINCT FROM
       (OLD.task_id,OLD.source_step_id,OLD.process_instance_id,OLD.contract_id,OLD.owner_organization_id,OLD.approval_revision,OLD.organization_id,OLD.assigned_user_id,OLD.created_at) THEN
        RAISE EXCEPTION 'Task assignment identity is immutable' USING ERRCODE='23514';
    END IF;
    IF NEW.source_version < OLD.source_version THEN RETURN NULL; END IF;
    IF NEW.source_version = OLD.source_version THEN
        IF (to_jsonb(NEW)-'updated_at') IS DISTINCT FROM (to_jsonb(OLD)-'updated_at') THEN
            RAISE EXCEPTION 'Conflicting equal source version' USING ERRCODE='23514';
        END IF;
        RETURN NULL;
    END IF;
    IF OLD.task_state IN ('COMPLETED','REJECTED','CANCELLED') AND NEW.task_state IS DISTINCT FROM OLD.task_state THEN
        RAISE EXCEPTION 'Terminal task cannot reopen or change outcome' USING ERRCODE='23514';
    END IF;
    IF OLD.task_state='ACTIVE' AND NEW.task_state='PENDING' THEN
        RAISE EXCEPTION 'Active task cannot become pending' USING ERRCODE='23514';
    END IF;
    NEW.updated_at:=now();
    RETURN NEW;
END; $$;
CREATE TRIGGER trg_task_projection_guard BEFORE UPDATE OR DELETE ON app.task_projection
FOR EACH ROW EXECUTE FUNCTION app.guard_task_projection_update();
CREATE OR REPLACE FUNCTION app.guard_task_projection_truncate() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'Projection retention requires approved policy' USING ERRCODE='23514';
END; $$;
CREATE TRIGGER trg_task_projection_no_truncate BEFORE TRUNCATE ON app.task_projection
FOR EACH STATEMENT EXECUTE FUNCTION app.guard_task_projection_truncate();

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
  CONSTRAINT ck_protected_outcome_evidence CHECK
    ((outcome = 'UNKNOWN' AND evidence_id IS NULL) OR (outcome <> 'UNKNOWN' AND evidence_id IS NOT NULL))
);
-- One local durable outcome before release; UNKNOWN retains permit; verify immutable context, fencing and actual response completion.
