-- Workspace Service database. Draft only; projection data, not authoritative workflow state.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.task_projection (
    task_id uuid PRIMARY KEY,
    source_step_id uuid NOT NULL,
    process_instance_id uuid NOT NULL,
    contract_id uuid NOT NULL,
    organization_id uuid NOT NULL,
    assigned_user_id uuid,
    assigned_role_code text,
    task_state text NOT NULL,
    title text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    source_version bigint NOT NULL,
    CONSTRAINT ck_task_projection_state
        CHECK (task_state IN ('PENDING', 'ACTIVE', 'COMPLETED', 'REJECTED', 'CANCELLED')),
    CONSTRAINT ck_task_projection_assignee
        CHECK (assigned_user_id IS NOT NULL OR assigned_role_code IS NOT NULL),
    CONSTRAINT ck_task_projection_version
        CHECK (source_version > 0)
);
CREATE UNIQUE INDEX uq_task_projection_source_step_assignee
    ON app.task_projection (source_step_id, COALESCE(assigned_user_id, '00000000-0000-0000-0000-000000000000'::uuid), COALESCE(assigned_role_code, ''));
CREATE INDEX ix_task_projection_user_state
    ON app.task_projection (organization_id, assigned_user_id, task_state, updated_at DESC);
CREATE INDEX ix_task_projection_contract
    ON app.task_projection (contract_id);

-- IDs refer to authoritative records in Workflow and Contract databases; no cross-database FK.
-- Consumer applies projection updates in one Inbox + projection transaction, only when incoming
-- source_version is greater than the stored source_version. Equal versions are duplicate deliveries;
-- lower versions are stale and must not overwrite current projection state.
-- The exact assignment model and task states must be aligned to FR-040/053/054 before migration.
