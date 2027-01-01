-- DESIGN ONLY: isolated logical model, not a migration.
BEGIN;
CREATE SCHEMA initial_administration_proposal;
CREATE TABLE initial_administration_proposal.target_state (
 tenant_id uuid PRIMARY KEY,
 next_acceptance_no bigint NOT NULL DEFAULT 1 CHECK(next_acceptance_no > 0),
 bootstrap_completed boolean NOT NULL DEFAULT false
);
CREATE TABLE initial_administration_proposal.pair_gate (
 tenant_id uuid NOT NULL REFERENCES initial_administration_proposal.target_state,
 owner_organization_id uuid NOT NULL,
 generation bigint NOT NULL CHECK(generation > 0),
 fence bigint NOT NULL CHECK(fence > 0),
 state text NOT NULL CHECK(state IN ('OPEN','FROZEN','DRAINING','LOCAL_CHANGE')),
 version bigint NOT NULL CHECK(version > 0),
 PRIMARY KEY(tenant_id,owner_organization_id)
);
CREATE TABLE initial_administration_proposal.change_intent (
 operation_id uuid PRIMARY KEY,
 tenant_id uuid NOT NULL,
 owner_organization_id uuid NOT NULL,
 expected_card_version bigint NOT NULL,
 generation bigint NOT NULL,
 fence bigint NOT NULL,
 request_hash bytea NOT NULL,
 state text NOT NULL CHECK(state IN ('REQUESTED','FROZEN','DRAINING','LOCAL_APPLIED','COMPLETED','REVIEW_REQUIRED')),
 updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(tenant_id,owner_organization_id) REFERENCES initial_administration_proposal.pair_gate
);
CREATE UNIQUE INDEX one_open_intent ON initial_administration_proposal.change_intent(tenant_id,owner_organization_id) WHERE state <> 'COMPLETED';
CREATE TABLE initial_administration_proposal.initial_reservation (
 operation_id uuid PRIMARY KEY,
 tenant_id uuid NOT NULL,
 owner_organization_id uuid NOT NULL,
 invitation_id uuid NOT NULL UNIQUE,
 acceptance_no bigint NOT NULL CHECK(acceptance_no > 0),
 generation bigint NOT NULL,
 fence bigint NOT NULL,
 state text NOT NULL CHECK(state IN ('RESERVED','DISPATCHED','UNKNOWN','COMMITTED','CANCELLED_NO_EFFECT','REJECTED_NO_EFFECT')),
 UNIQUE(tenant_id,acceptance_no),
 FOREIGN KEY(tenant_id,owner_organization_id) REFERENCES initial_administration_proposal.pair_gate
);
CREATE UNIQUE INDEX one_live_reservation ON initial_administration_proposal.initial_reservation(tenant_id)
 WHERE state IN ('RESERVED','DISPATCHED','UNKNOWN','COMMITTED');
-- All mutations lock target_state then pair_gate; allocate acceptance number in same transaction.
-- bootstrap_completed is a coordination projection, not proof of RoleAssignment.
-- No cross-service FK. No PII or token. Outbox, audit and DR constraints not implemented.
ROLLBACK;
