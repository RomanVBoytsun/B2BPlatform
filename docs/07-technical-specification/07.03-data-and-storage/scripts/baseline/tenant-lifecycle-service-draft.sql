-- Tenant Lifecycle Service Central Owner DB draft; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS tenant_catalog;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE tenant_catalog.tenant (
    tenant_id uuid PRIMARY KEY,
    organization_id uuid NOT NULL UNIQUE,
    tenant_type text NOT NULL CHECK (tenant_type IN ('OWNER', 'CLIENT', 'USER')),
    tenant_state text NOT NULL CHECK (tenant_state IN ('CREATING', 'ACTIVE', 'TERMINATED', 'DECOMMISSIONED')),
    setup_state text NOT NULL DEFAULT 'NOT_STARTED'
        CHECK (setup_state IN ('NOT_STARTED', 'IN_PROGRESS', 'READY')),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    activated_at timestamptz,
    terminated_at timestamptz,
    decommissioned_at timestamptz,
    version bigint NOT NULL DEFAULT 1 CHECK (version > 0),
    CONSTRAINT uq_tenant_id_organization UNIQUE (tenant_id, organization_id),
    CONSTRAINT ck_tenant_active_ready
        CHECK (tenant_state <> 'ACTIVE' OR setup_state = 'READY'),
    CONSTRAINT ck_tenant_lifecycle_timestamps CHECK (
        (tenant_state = 'CREATING' AND activated_at IS NULL AND terminated_at IS NULL AND decommissioned_at IS NULL)
        OR
        (tenant_state = 'ACTIVE' AND activated_at IS NOT NULL AND terminated_at IS NULL AND decommissioned_at IS NULL)
        OR
        (tenant_state = 'TERMINATED' AND terminated_at IS NOT NULL AND decommissioned_at IS NULL
            AND (activated_at IS NULL OR activated_at <= terminated_at))
        OR
        (tenant_state = 'DECOMMISSIONED' AND terminated_at IS NOT NULL AND decommissioned_at IS NOT NULL
            AND (activated_at IS NULL OR activated_at <= terminated_at) AND terminated_at <= decommissioned_at)
    )
);

CREATE TABLE tenant_catalog.tenant_database_placement (
    placement_id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL,
    organization_id uuid NOT NULL,
    service_id varchar(32) NOT NULL,
    database_name varchar(63) NOT NULL UNIQUE,
    placement_state text NOT NULL
        CHECK (placement_state IN ('PROVISIONING', 'READY', 'MAINTENANCE', 'FAILED')),
    last_operation_id uuid NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT fk_placement_tenant_org FOREIGN KEY (tenant_id, organization_id)
        REFERENCES tenant_catalog.tenant(tenant_id, organization_id) ON DELETE RESTRICT,
    CONSTRAINT uq_tenant_database_placement_org_service UNIQUE (organization_id, service_id)
);
CREATE INDEX ix_tenant_database_placement_tenant
    ON tenant_catalog.tenant_database_placement (tenant_id);

CREATE TABLE tenant_catalog.provisioning_operation (
    operation_id uuid PRIMARY KEY,
    tenant_id uuid NOT NULL REFERENCES tenant_catalog.tenant(tenant_id) ON DELETE RESTRICT,
    state text NOT NULL CHECK (state IN ('ACCEPTED', 'RUNNING', 'SUCCEEDED', 'FAILED')),
    started_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    failure_code text,
    CONSTRAINT ck_provisioning_operation_completion
        CHECK (
            (state IN ('ACCEPTED', 'RUNNING') AND completed_at IS NULL)
            OR
            (state IN ('SUCCEEDED', 'FAILED') AND completed_at IS NOT NULL)
        )
);
CREATE INDEX ix_provisioning_operation_tenant
    ON tenant_catalog.provisioning_operation (tenant_id, started_at DESC);

-- Tenant Lifecycle owns tenant and placement catalog.
-- database_name is computed by trusted server-side provisioning; it is not client input.
-- No credentials, connection strings, host/port or migration schema version are stored here.
-- Service Migrator applies migrations; schema version is read from each service DB migration history.
-- Provisioner performs technical provisioning and cannot change Tenant business state.
-- Organization, Workforce, Participation and Access Management references are cross-service IDs; no cross-database FKs.
-- DECOMMISSIONED does not imply physical data deletion.

-- Stable tenant-scoped preparation; a transient failure remains RUNNING.
ALTER TABLE tenant_catalog.provisioning_operation ADD COLUMN idempotency_record_id uuid UNIQUE;
ALTER TABLE tenant_catalog.provisioning_operation ADD CONSTRAINT uq_provisioning_operation_tenant UNIQUE (operation_id,tenant_id);
ALTER TABLE tenant_catalog.provisioning_operation ADD CONSTRAINT ck_provisioning_time CHECK (completed_at IS NULL OR completed_at >= started_at);
ALTER TABLE tenant_catalog.provisioning_operation ADD CONSTRAINT ck_provisioning_failure CHECK ((state='FAILED')=(failure_code IS NOT NULL));
ALTER TABLE tenant_catalog.tenant_database_placement ADD CONSTRAINT fk_placement_operation_tenant FOREIGN KEY(last_operation_id,tenant_id) REFERENCES tenant_catalog.provisioning_operation(operation_id,tenant_id) ON DELETE RESTRICT;
CREATE UNIQUE INDEX uq_provisioning_open_tenant ON tenant_catalog.provisioning_operation(tenant_id) WHERE state IN ('ACCEPTED','RUNNING');

CREATE TABLE tenant_catalog.tenant_type_preparation (
    preparation_ref uuid PRIMARY KEY,
    tenant_id uuid NOT NULL REFERENCES tenant_catalog.tenant(tenant_id) ON DELETE RESTRICT,
    participation_id uuid NOT NULL,
    tenant_version bigint NOT NULL CHECK(tenant_version>0),
    target_tenant_type text NOT NULL CHECK(target_tenant_type='USER'),
    state text NOT NULL CHECK(state IN ('PENDING','READY','CANCELLED','FAILED')),
    idempotency_record_id uuid NOT NULL UNIQUE,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    CHECK ((state='PENDING')=(completed_at IS NULL))
);
CREATE UNIQUE INDEX uq_type_preparation_open ON tenant_catalog.tenant_type_preparation(tenant_id,participation_id,tenant_version) WHERE state IN ('PENDING','READY');
CREATE TABLE tenant_catalog.tenant_command_operation (
    operation_ref uuid PRIMARY KEY,
    tenant_id uuid NOT NULL REFERENCES tenant_catalog.tenant(tenant_id) ON DELETE RESTRICT,
    operation_type text NOT NULL CHECK(operation_type IN ('CHANGE_TYPE','TERMINATE')),
    status text NOT NULL CHECK(status IN ('PENDING','COMPLETED','REJECTED')),
    idempotency_record_id uuid NOT NULL UNIQUE,
    expected_version bigint NOT NULL CHECK(expected_version>0),
    correlation_id uuid NOT NULL,
    preparation_ref uuid REFERENCES tenant_catalog.tenant_type_preparation(preparation_ref) ON DELETE RESTRICT,
    audit_event_id uuid,
    audit_ack_at timestamptz,
    authoritative_decision_ref uuid,
    created_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    result jsonb,
    CHECK (audit_ack_at IS NULL OR audit_event_id IS NOT NULL),
    CHECK ((status='PENDING' AND completed_at IS NULL) OR (status<>'PENDING' AND completed_at IS NOT NULL AND result IS NOT NULL))
);
CREATE UNIQUE INDEX uq_tenant_command_open ON tenant_catalog.tenant_command_operation(tenant_id,operation_type) WHERE status='PENDING';

CREATE FUNCTION tenant_catalog.guard_tenant_transition() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NEW.tenant_id IS DISTINCT FROM OLD.tenant_id OR NEW.organization_id IS DISTINCT FROM OLD.organization_id OR
    NEW.created_at IS DISTINCT FROM OLD.created_at OR (OLD.tenant_type='OWNER')<>(NEW.tenant_type='OWNER') THEN
   RAISE EXCEPTION 'Tenant identity and OWNER type immutable' USING ERRCODE='23514';
 END IF;
 IF OLD.tenant_state IN ('TERMINATED','DECOMMISSIONED') AND NEW IS DISTINCT FROM OLD THEN
   RAISE EXCEPTION 'Terminated tenant cannot be reopened in stage 0' USING ERRCODE='23514';
 END IF;
 IF NEW.tenant_state='DECOMMISSIONED' OR (OLD.tenant_state='ACTIVE' AND NEW.tenant_state='CREATING') OR
    (OLD.setup_state='READY' AND NEW.setup_state<>'READY') OR
    (OLD.activated_at IS NOT NULL AND NEW.activated_at IS DISTINCT FROM OLD.activated_at) THEN
   RAISE EXCEPTION 'Invalid stage-0 tenant transition' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END; $$;
CREATE TRIGGER trg_tenant_transition BEFORE UPDATE ON tenant_catalog.tenant FOR EACH ROW EXECUTE FUNCTION tenant_catalog.guard_tenant_transition();

CREATE TABLE tenant_catalog.target_state (
 tenant_id uuid PRIMARY KEY,
 next_acceptance_no bigint NOT NULL DEFAULT 1 CHECK(next_acceptance_no > 0),
 bootstrap_completed boolean NOT NULL DEFAULT false
);
CREATE TABLE tenant_catalog.pair_gate (
 tenant_id uuid NOT NULL REFERENCES tenant_catalog.target_state,
 owner_organization_id uuid NOT NULL,
 generation bigint NOT NULL CHECK(generation > 0),
 fence bigint NOT NULL CHECK(fence > 0),
 state text NOT NULL CHECK(state IN ('OPEN','FROZEN','DRAINING','LOCAL_CHANGE')),
 version bigint NOT NULL CHECK(version > 0),
 PRIMARY KEY(tenant_id,owner_organization_id)
);
CREATE TABLE tenant_catalog.change_intent (
 operation_id uuid PRIMARY KEY,
 tenant_id uuid NOT NULL,
 owner_organization_id uuid NOT NULL,
 expected_card_version bigint NOT NULL,
 generation bigint NOT NULL,
 fence bigint NOT NULL,
 request_hash bytea NOT NULL,
 state text NOT NULL CHECK(state IN ('REQUESTED','FROZEN','DRAINING','LOCAL_APPLIED','COMPLETED','REVIEW_REQUIRED')),
 updated_at timestamptz NOT NULL DEFAULT now(),
 FOREIGN KEY(tenant_id,owner_organization_id) REFERENCES tenant_catalog.pair_gate
);
CREATE UNIQUE INDEX one_open_intent ON tenant_catalog.change_intent(tenant_id,owner_organization_id) WHERE state <> 'COMPLETED';
CREATE TABLE tenant_catalog.initial_reservation (
 operation_id uuid PRIMARY KEY,
 tenant_id uuid NOT NULL,
 owner_organization_id uuid NOT NULL,
 invitation_id uuid NOT NULL UNIQUE,
 acceptance_no bigint NOT NULL CHECK(acceptance_no > 0),
 generation bigint NOT NULL,
 fence bigint NOT NULL,
 state text NOT NULL CHECK(state IN ('RESERVED','DISPATCHED','UNKNOWN','COMMITTED','CANCELLED_NO_EFFECT','REJECTED_NO_EFFECT')),
 UNIQUE(tenant_id,acceptance_no),
 FOREIGN KEY(tenant_id,owner_organization_id) REFERENCES tenant_catalog.pair_gate
);
CREATE UNIQUE INDEX one_live_reservation ON tenant_catalog.initial_reservation(tenant_id)
 WHERE state IN ('RESERVED','DISPATCHED','UNKNOWN','COMMITTED');
-- All mutations lock target_state then pair_gate; allocate acceptance number in same transaction.
-- bootstrap_completed is a coordination projection, not proof of RoleAssignment.
-- No cross-service FK. No PII or token. Outbox, audit and DR constraints not implemented.

CREATE TABLE tenant_catalog.invitation (
 invitation_id uuid PRIMARY KEY,
 purpose text NOT NULL CHECK (purpose IN ('INITIAL_ADMIN','EXISTING_ADMIN_INFORMATION')),
 counterparty_id uuid NOT NULL,
 message_correlation_id uuid UNIQUE,
 UNIQUE(invitation_id,purpose),
 UNIQUE(invitation_id,acceptance_operation_id,purpose),
 tenant_id uuid NOT NULL,
 owner_organization_id uuid NOT NULL,
 generation bigint NOT NULL CHECK (generation > 0),
 state text NOT NULL CHECK (state IN ('PREPARED','ISSUED','ACCEPTED','EXPIRED','REVOKED')),
 duration_days integer NOT NULL CHECK (duration_days > 0),
 business_zone text NOT NULL CHECK (length(btrim(business_zone))>0),
 zone_rules_version text CHECK (zone_rules_version IS NULL OR length(btrim(zone_rules_version)) > 0),
 sent_at timestamptz,
 expires_at timestamptz,
 accepted_at timestamptz,
 acceptance_operation_id uuid UNIQUE,
 acceptance_no bigint CHECK (acceptance_no > 0),
 UNIQUE (tenant_id,acceptance_no),
 CHECK ((sent_at IS NULL AND expires_at IS NULL) OR
 (sent_at IS NOT NULL AND message_correlation_id IS NOT NULL AND expires_at IS NOT NULL AND expires_at > sent_at AND zone_rules_version IS NOT NULL)),
 CHECK (state NOT IN ('ISSUED','ACCEPTED','EXPIRED') OR sent_at IS NOT NULL),
 CHECK (state <> 'PREPARED' OR sent_at IS NULL),
 CHECK ((state='ACCEPTED' AND accepted_at IS NOT NULL AND acceptance_operation_id IS NOT NULL AND ((purpose='INITIAL_ADMIN' AND acceptance_no IS NOT NULL) OR (purpose='EXISTING_ADMIN_INFORMATION' AND acceptance_no IS NULL)) AND accepted_at >= sent_at AND accepted_at < expires_at) OR
 (state<>'ACCEPTED' AND accepted_at IS NULL AND acceptance_operation_id IS NULL AND acceptance_no IS NULL))
);
-- No raw token, PII, remote FK. Does not enforce transition history, pair fence,
-- proof, clock, outbox or atomic reservation. Integrate with coordination owner.

ALTER TABLE tenant_catalog.target_state ADD FOREIGN KEY(tenant_id) REFERENCES tenant_catalog.tenant ON DELETE RESTRICT;
ALTER TABLE tenant_catalog.invitation ADD COLUMN target_organization_id uuid NOT NULL, ADD COLUMN candidate_id uuid NOT NULL, ADD COLUMN candidate_version bigint NOT NULL CHECK(candidate_version>0), ADD COLUMN fence bigint NOT NULL CHECK(fence>0);
ALTER TABLE tenant_catalog.invitation ADD FOREIGN KEY(tenant_id,owner_organization_id) REFERENCES tenant_catalog.pair_gate ON DELETE RESTRICT;
ALTER TABLE tenant_catalog.initial_reservation ADD UNIQUE(operation_id,invitation_id);
ALTER TABLE tenant_catalog.initial_reservation ADD COLUMN purpose text NOT NULL DEFAULT 'INITIAL_ADMIN' CHECK (purpose='INITIAL_ADMIN');
ALTER TABLE tenant_catalog.initial_reservation ADD FOREIGN KEY(invitation_id,purpose) REFERENCES tenant_catalog.invitation(invitation_id,purpose) ON DELETE RESTRICT;
CREATE TABLE tenant_catalog.invitation_proof_consumption (
 proof_id uuid PRIMARY KEY, invitation_id uuid NOT NULL UNIQUE,
 purpose text NOT NULL CHECK(purpose IN ('INITIAL_ADMIN','EXISTING_ADMIN_INFORMATION')),
 operation_id uuid NOT NULL UNIQUE,
 reservation_operation_id uuid UNIQUE,
 FOREIGN KEY(reservation_operation_id,invitation_id) REFERENCES tenant_catalog.initial_reservation(operation_id,invitation_id) ON DELETE RESTRICT,
 FOREIGN KEY(invitation_id,operation_id,purpose) REFERENCES tenant_catalog.invitation(invitation_id,acceptance_operation_id,purpose) ON DELETE RESTRICT,
 CHECK ((purpose='INITIAL_ADMIN' AND reservation_operation_id IS NOT NULL AND reservation_operation_id=operation_id) OR (purpose='EXISTING_ADMIN_INFORMATION' AND reservation_operation_id IS NULL)),
 subject_id uuid NOT NULL, generation bigint NOT NULL CHECK(generation>0), fence bigint NOT NULL CHECK(fence>0),
 request_digest text NOT NULL CHECK(request_digest ~ '^[0-9a-f]{64}$'), consumed_at timestamptz NOT NULL
);
-- Lock target then pair then invitation. Consumption, sequence, reservation and outbox atomic; cancel closes fence, waits confirmed no-effect/drain.
-- Proposal draft only: service enforces transitions, audit and remote authoritative checks.

CREATE TABLE tenant_catalog.storage_preparation_outcome (
 operation_id uuid PRIMARY KEY, tenant_id uuid NOT NULL REFERENCES tenant_catalog.tenant ON DELETE RESTRICT,
 organization_id uuid NOT NULL, service_id text NOT NULL, placement_id uuid NOT NULL,
 recovery_generation bigint NOT NULL CHECK(recovery_generation>0), state text NOT NULL CHECK(state IN ('ACCEPTED','RUNNING','SUCCEEDED','FAILED','UNKNOWN')),
 request_digest text NOT NULL CHECK(request_digest ~ '^[0-9a-f]{64}$'), updated_at timestamptz NOT NULL DEFAULT now()
);
-- Tenant Lifecycle records coordination result; adapter independently confirms actual technical resources, not business state.

-- Platform-owned singleton; not a tenant settings catalog. The control-plane owner initializes once.
CREATE TABLE tenant_catalog.invitation_duration_setting (
 singleton boolean PRIMARY KEY DEFAULT true CHECK (singleton),
 duration_days integer NOT NULL DEFAULT 3 CHECK(duration_days>0),
 version bigint NOT NULL DEFAULT 1 CHECK(version>0),
 updated_at timestamptz NOT NULL DEFAULT now(),
 updated_by uuid
);
INSERT INTO tenant_catalog.invitation_duration_setting(singleton) VALUES(true);
-- Setting changes lock singleton, check expected version, persist command and mandatory audit Outbox atomically.
-- First confirmed send snapshots duration, zone rules and definitive expiry; never recompute earlier sent invitations.
-- Initial acceptance records reservation; informational acceptance records immutable operation and proof consumption without reservation.

-- Technical release admission; not a separate service or database.
CREATE TABLE tenant_catalog.service_release_gate (
  service_id varchar(32) PRIMARY KEY,
  last_fence bigint NOT NULL DEFAULT 0 CHECK(last_fence >= 0)
);
CREATE TABLE tenant_catalog.service_release_run (
  release_id uuid PRIMARY KEY,
  service_id varchar(32) NOT NULL REFERENCES tenant_catalog.service_release_gate(service_id) ON DELETE RESTRICT,
  release_fence bigint NOT NULL CHECK(release_fence > 0),
  caller_id text NOT NULL CHECK(length(caller_id)>0),
  artifact_manifest_digest text NOT NULL CHECK(artifact_manifest_digest ~ '^sha256:[a-f0-9]{64}$'),
  image_digest text NOT NULL CHECK(image_digest ~ '^sha256:[a-f0-9]{64}$'),
  source_commit text NOT NULL CHECK(source_commit ~ '^[a-f0-9]{40,64}$'),
  areas jsonb NOT NULL CHECK(jsonb_typeof(areas)='array'),
  state text NOT NULL CHECK(state IN ('DRAINING','MIGRATING','ACTIVATION_AUTHORIZED','COMPLETED','ABORTED')),
  snapshot_digest text CHECK(snapshot_digest ~ '^sha256:[a-f0-9]{64}$'),
  outcome_evidence_digest text CHECK(outcome_evidence_digest ~ '^sha256:[a-f0-9]{64}$'),
  created_at timestamptz NOT NULL DEFAULT now(),
  completed_at timestamptz,
  UNIQUE(service_id,release_fence),
  CHECK(state IN ('DRAINING','ABORTED') OR snapshot_digest IS NOT NULL),
  CHECK((state IN ('COMPLETED','ABORTED')) = (completed_at IS NOT NULL)),
  CHECK((state IN ('COMPLETED','ABORTED')) = (outcome_evidence_digest IS NOT NULL)),
  CHECK(completed_at IS NULL OR completed_at >= created_at)
);
CREATE UNIQUE INDEX uq_service_release_active
  ON tenant_catalog.service_release_run(service_id)
  WHERE state IN ('DRAINING','MIGRATING','ACTIVATION_AUTHORIZED');

CREATE TABLE tenant_catalog.service_release_target (
  release_id uuid NOT NULL REFERENCES tenant_catalog.service_release_run(release_id) ON DELETE RESTRICT,
  target_key varchar(128) NOT NULL,
  area_code varchar(128) NOT NULL,
  scope_type text NOT NULL CHECK(scope_type IN ('B3','PLATFORM')),
  tenant_id uuid,
  organization_id uuid,
  placement_id uuid REFERENCES tenant_catalog.tenant_database_placement(placement_id) ON DELETE RESTRICT,
  database_name varchar(63),
  target_migration_id varchar(128) NOT NULL,
  prepared boolean NOT NULL DEFAULT false,
  observed_migration_id varchar(128),
  result_digest text CHECK(result_digest ~ '^sha256:[a-f0-9]{64}$'),
  runtime_access_verified boolean,
  previous_compatible boolean,
  PRIMARY KEY(release_id,target_key),
  UNIQUE(release_id,placement_id),
  UNIQUE(release_id,database_name),
  FOREIGN KEY(tenant_id,organization_id) REFERENCES tenant_catalog.tenant(tenant_id,organization_id) ON DELETE RESTRICT,
  CHECK((scope_type='B3' AND tenant_id IS NOT NULL AND organization_id IS NOT NULL)
    OR (scope_type='PLATFORM' AND tenant_id IS NULL AND organization_id IS NULL AND placement_id IS NULL)),
  CHECK(NOT prepared OR (database_name IS NOT NULL AND (scope_type='PLATFORM' OR placement_id IS NOT NULL))),
  CHECK((result_digest IS NULL)=(observed_migration_id IS NULL))
);
-- In the coordinator transaction lock the service_release_gate row, advance its fence,
-- serialize provisioning admission, prove old writer exclusion and seal the server-derived target set.
-- Only exact trusted evidence and verified current admission authorize physical effects.

-- Each issuance uses a stable source operation and exactly one invitation per directional pair generation.
ALTER TABLE tenant_catalog.invitation ADD COLUMN issue_operation_id uuid NOT NULL UNIQUE;
ALTER TABLE tenant_catalog.invitation ADD CONSTRAINT uq_invitation_pair_generation UNIQUE(tenant_id,owner_organization_id,generation);
CREATE INDEX ix_invitation_source_card ON tenant_catalog.invitation (owner_organization_id,counterparty_id,target_organization_id,generation DESC);
-- Resolve exact authoritative pair context under target/pair/invitation locking. Never expose contacts or secrets.
