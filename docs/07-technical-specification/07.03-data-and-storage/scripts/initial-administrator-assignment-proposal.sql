-- DESIGN ONLY. Run only in disposable Access Management target DB after baseline.
BEGIN;
CREATE SCHEMA initial_administrator_assignment_proposal;
CREATE TABLE initial_administrator_assignment_proposal.target_guard (
 organization_id uuid PRIMARY KEY
);
CREATE TABLE initial_administrator_assignment_proposal.assignment_operation (
 operation_id uuid PRIMARY KEY,
 organization_id uuid NOT NULL REFERENCES initial_administrator_assignment_proposal.target_guard,
 reservation_id uuid NOT NULL UNIQUE,
 state text NOT NULL CHECK (state IN ('PENDING_AUDIT','ACK_RECORDED','COMMITTED','CANCELLED_NO_EFFECT','REJECTED_NO_EFFECT')),
 request_hash bytea,
 audit_event_id uuid UNIQUE,
 audit_acknowledged_at timestamptz,
 UNIQUE (organization_id, operation_id),
 CHECK (state IN ('CANCELLED_NO_EFFECT','REJECTED_NO_EFFECT') OR (request_hash IS NOT NULL AND audit_event_id IS NOT NULL)),
 CHECK (state NOT IN ('ACK_RECORDED','COMMITTED') OR audit_acknowledged_at IS NOT NULL),
 CHECK (state <> 'PENDING_AUDIT' OR audit_acknowledged_at IS NULL)
);
CREATE UNIQUE INDEX one_live_initial_operation
 ON initial_administrator_assignment_proposal.assignment_operation(organization_id)
 WHERE state IN ('PENDING_AUDIT','ACK_RECORDED','COMMITTED');
CREATE TABLE initial_administrator_assignment_proposal.bootstrap_fact (
 organization_id uuid PRIMARY KEY,
 operation_id uuid NOT NULL UNIQUE,
 role_assignment_id uuid NOT NULL UNIQUE REFERENCES app.role_assignment(role_assignment_id) ON DELETE RESTRICT,
 committed_at timestamptz NOT NULL,
 FOREIGN KEY (organization_id,operation_id) REFERENCES initial_administrator_assignment_proposal.assignment_operation(organization_id,operation_id) ON DELETE RESTRICT
);
-- All paths lock target_guard first, including cancellation before prepare.
-- T3 must verify role organization, role type, ACK identity and remote grounds,
-- then commit role, fact, outcome and outbox atomically. SQL alone does not prove these.
-- Restrict updates/deletes of facts and terminal outcomes; migration/backfill and DR unresolved.
-- No cross-service FK. Existing role assignment lifecycle and pending rows need reconciliation.
ROLLBACK;
