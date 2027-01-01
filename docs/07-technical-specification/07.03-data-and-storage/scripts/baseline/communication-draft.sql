-- 06.04.11. Communication Б3, PostgreSQL. Shared infra v1.0.4 отдельно.
CREATE SCHEMA IF NOT EXISTS app;
CREATE TABLE app.chat (
 chat_id uuid PRIMARY KEY,
 chat_type text NOT NULL CHECK (chat_type IN ('INTERNAL_PERSONAL','INTERNAL_GROUP','INTERORGANIZATIONAL_CLIENT','INTERORGANIZATIONAL_PARTICIPATION')),
 owner_organization_id uuid NOT NULL,
 other_organization_id uuid,
 basis_id uuid,
 basis_generation bigint CHECK (basis_generation > 0),
 state text NOT NULL CHECK (state IN ('ACTIVE','CLOSED')),
 next_message_sequence bigint NOT NULL DEFAULT 1 CHECK (next_message_sequence > 0),
 created_at timestamptz NOT NULL DEFAULT now(),
 CHECK ((chat_type IN ('INTERNAL_PERSONAL','INTERNAL_GROUP') AND other_organization_id IS NULL AND basis_id IS NULL AND basis_generation IS NULL)
 OR (chat_type IN ('INTERORGANIZATIONAL_CLIENT','INTERORGANIZATIONAL_PARTICIPATION') AND other_organization_id IS NOT NULL AND other_organization_id <> owner_organization_id AND basis_id IS NOT NULL AND basis_generation IS NOT NULL))
);
CREATE INDEX ix_chat_owner_state ON app.chat(owner_organization_id,state);
CREATE INDEX ix_chat_basis ON app.chat(chat_type,basis_id,basis_generation,state);
CREATE TABLE app.chat_participant (
 membership_id uuid PRIMARY KEY,
 chat_id uuid NOT NULL REFERENCES app.chat(chat_id) ON DELETE RESTRICT,
 organization_id uuid NOT NULL,
 user_id uuid NOT NULL,
 display_name text NOT NULL CHECK (display_name ~ '[^[:space:]]'),
 membership_state text NOT NULL CHECK (membership_state IN ('ACTIVE','TERMINATED')),
 membership_version bigint NOT NULL DEFAULT 1 CHECK (membership_version > 0),
 joined_at timestamptz NOT NULL DEFAULT now(),
 left_at timestamptz,
 first_accessible_sequence bigint NOT NULL CHECK (first_accessible_sequence > 0),
 last_accessible_sequence bigint CHECK (last_accessible_sequence >= 0),
 UNIQUE(membership_id,chat_id,user_id,organization_id),
 UNIQUE(membership_id,user_id,organization_id),
 CHECK ((membership_state='ACTIVE' AND left_at IS NULL AND last_accessible_sequence IS NULL) OR
 (membership_state='TERMINATED' AND left_at >= joined_at AND last_accessible_sequence >= first_accessible_sequence-1 AND left_at IS NOT NULL AND last_accessible_sequence IS NOT NULL))
);
CREATE UNIQUE INDEX uq_chat_active_member ON app.chat_participant(chat_id,user_id) WHERE membership_state='ACTIVE';
CREATE INDEX ix_chat_membership_history ON app.chat_participant(chat_id,user_id,first_accessible_sequence,last_accessible_sequence);
CREATE TABLE app.chat_message (
 message_id uuid PRIMARY KEY,
 chat_id uuid NOT NULL REFERENCES app.chat(chat_id) ON DELETE RESTRICT,
 sender_membership_id uuid NOT NULL,
 sender_user_id uuid NOT NULL,
 sender_organization_id uuid NOT NULL,
 sender_display_name text NOT NULL CHECK (sender_display_name ~ '[^[:space:]]'),
 message_sequence bigint NOT NULL CHECK (message_sequence > 0),
 text_body text NOT NULL CHECK (text_body ~ '[^[:space:]]'),
 created_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(chat_id,message_sequence),
 FOREIGN KEY(sender_membership_id,chat_id,sender_user_id,sender_organization_id) REFERENCES app.chat_participant(membership_id,chat_id,user_id,organization_id) ON DELETE RESTRICT
);
CREATE INDEX ix_chat_message_history ON app.chat_message(chat_id,created_at,message_id);
CREATE OR REPLACE FUNCTION app.enforce_chat_participant_scope() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE c app.chat%ROWTYPE;
BEGIN
 SELECT * INTO STRICT c FROM app.chat WHERE chat_id=NEW.chat_id FOR UPDATE;
 IF NEW.organization_id <> c.owner_organization_id AND (c.other_organization_id IS NULL OR NEW.organization_id <> c.other_organization_id) THEN
  RAISE EXCEPTION 'membership outside chat scope';
 END IF;
 IF TG_OP='INSERT' AND (c.state <> 'ACTIVE' OR NEW.membership_state <> 'ACTIVE' OR NEW.membership_version<>1 OR NEW.first_accessible_sequence <> c.next_message_sequence OR (c.chat_type='INTERNAL_PERSONAL' AND (SELECT count(*) FROM app.chat_participant WHERE chat_id=NEW.chat_id)>=2)) THEN
  RAISE EXCEPTION 'invalid new membership interval';
 END IF;
 IF TG_OP='UPDATE' THEN
  IF OLD.membership_state='TERMINATED' OR (NEW.membership_id,NEW.chat_id,NEW.user_id,NEW.organization_id,NEW.display_name,NEW.joined_at,NEW.first_accessible_sequence) IS DISTINCT FROM (OLD.membership_id,OLD.chat_id,OLD.user_id,OLD.organization_id,OLD.display_name,OLD.joined_at,OLD.first_accessible_sequence)
   OR NEW.membership_state <> 'TERMINATED' OR NEW.membership_version <> OLD.membership_version+1 OR NEW.last_accessible_sequence <> c.next_message_sequence-1 THEN
   RAISE EXCEPTION 'invalid membership transition';
  END IF;
  IF c.chat_type='INTERNAL_PERSONAL' THEN RAISE EXCEPTION 'personal membership immutable'; END IF;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_chat_participant_scope BEFORE INSERT OR UPDATE ON app.chat_participant FOR EACH ROW EXECUTE FUNCTION app.enforce_chat_participant_scope();
CREATE OR REPLACE FUNCTION app.enforce_chat_message_sender() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE c app.chat%ROWTYPE;
BEGIN
 SELECT * INTO STRICT c FROM app.chat WHERE chat_id=NEW.chat_id FOR UPDATE;
 IF c.state <> 'ACTIVE' OR NEW.message_sequence <> c.next_message_sequence OR NOT EXISTS (SELECT 1 FROM app.chat_participant p WHERE p.membership_id=NEW.sender_membership_id AND p.chat_id=NEW.chat_id AND p.user_id=NEW.sender_user_id AND p.organization_id=NEW.sender_organization_id AND p.membership_state='ACTIVE' AND p.first_accessible_sequence <= NEW.message_sequence) THEN
  RAISE EXCEPTION 'invalid message sender or sequence';
 END IF;
 UPDATE app.chat SET next_message_sequence=next_message_sequence+1 WHERE chat_id=NEW.chat_id;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_chat_message_sender BEFORE INSERT ON app.chat_message FOR EACH ROW EXECUTE FUNCTION app.enforce_chat_message_sender();
CREATE TABLE app.notification (
 notification_id uuid PRIMARY KEY,
 owner_organization_id uuid NOT NULL,
 recipient_organization_id uuid NOT NULL,
 recipient_user_id uuid NOT NULL,
 source_service_id text NOT NULL,
 subject_change_id uuid NOT NULL,
 source_event_id uuid NOT NULL,
 category text NOT NULL CHECK (category IN ('W190','W191','W192','W193','W194','W195','W196','W197')),
 source_reference text CHECK (source_reference IS NULL OR source_reference ~ '^(USER|ACCOUNT|ROLE_ASSIGNMENT|CLIENT_GRANT|CONTRACT|ACCESSION_AGREEMENT|TENANT|CHAT):[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'),
 basis_kind text NOT NULL CHECK (basis_kind IN ('OWN','CLIENT_GRANT','PARTICIPATION')),
 basis_id uuid,
 basis_generation bigint CHECK(basis_generation>0),
 membership_id uuid,
 FOREIGN KEY(membership_id,recipient_user_id,recipient_organization_id) REFERENCES app.chat_participant(membership_id,user_id,organization_id) ON DELETE RESTRICT,
 importance text NOT NULL,
 relevance text NOT NULL,
 occurred_at timestamptz NOT NULL,
 delivery_state text NOT NULL CHECK(delivery_state IN ('PENDING','DELIVERED','FAILED')),
 retry_allowed boolean NOT NULL DEFAULT true,
 delivered_at timestamptz,
 read_at timestamptz,
 UNIQUE(source_service_id,subject_change_id,category,recipient_organization_id,recipient_user_id),
 CHECK ((basis_kind='OWN' AND basis_id IS NULL AND basis_generation IS NULL AND owner_organization_id=recipient_organization_id) OR (basis_kind<>'OWN' AND basis_id IS NOT NULL AND basis_generation IS NOT NULL)),
 CHECK ((category='W196')=(membership_id IS NOT NULL)),
 CHECK ((delivery_state='DELIVERED')=(delivered_at IS NOT NULL)),
 CHECK (delivery_state<>'DELIVERED' OR NOT retry_allowed),
 CHECK (read_at IS NULL OR (delivered_at IS NOT NULL AND read_at>=delivered_at))
);
CREATE INDEX ix_notification_recipient ON app.notification(recipient_organization_id,recipient_user_id,occurred_at DESC,notification_id);
CREATE TABLE app.notification_delivery_attempt (
 attempt_id uuid PRIMARY KEY,
 notification_id uuid NOT NULL REFERENCES app.notification(notification_id) ON DELETE RESTRICT,
 attempt_number bigint NOT NULL CHECK(attempt_number>0),
 started_at timestamptz NOT NULL DEFAULT now(),
 finished_at timestamptz,
 outcome text NOT NULL CHECK(outcome IN ('IN_PROGRESS','DELIVERED','TEMPORARY_FAILURE','ACCESS_CLOSED')),
 error_code text,
 audit_started_event_id uuid UNIQUE,
 audit_result_event_id uuid UNIQUE,
 UNIQUE(notification_id,attempt_number),
 CHECK ((outcome='IN_PROGRESS')=(finished_at IS NULL)),
 CHECK (finished_at IS NULL OR finished_at>=started_at),
 CHECK (attempt_number=1 OR audit_started_event_id IS NOT NULL),
 CHECK (outcome='IN_PROGRESS' OR (attempt_number=1 AND outcome='DELIVERED') OR audit_result_event_id IS NOT NULL)
);
CREATE UNIQUE INDEX uq_notification_delivery_in_progress ON app.notification_delivery_attempt(notification_id) WHERE outcome='IN_PROGRESS';

-- Immutable scope and local interaction history. Current cross-service access
-- and Operation Permit remain application responsibilities.
CREATE OR REPLACE FUNCTION app.guard_communication_history() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 RAISE EXCEPTION 'Communication history is retained and immutable' USING ERRCODE='23514';
END $$;
CREATE OR REPLACE FUNCTION app.guard_chat_lifecycle() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF (to_jsonb(NEW)-ARRAY['state','next_message_sequence']) IS DISTINCT FROM (to_jsonb(OLD)-ARRAY['state','next_message_sequence'])
    OR (OLD.state='CLOSED' AND to_jsonb(NEW) IS DISTINCT FROM to_jsonb(OLD))
    OR NEW.next_message_sequence NOT IN (OLD.next_message_sequence,OLD.next_message_sequence+1)
    OR (NEW.state='CLOSED' AND NEW.next_message_sequence<>OLD.next_message_sequence) THEN
  RAISE EXCEPTION 'Invalid chat scope or lifecycle mutation' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_chat_lifecycle BEFORE UPDATE ON app.chat FOR EACH ROW EXECUTE FUNCTION app.guard_chat_lifecycle();
CREATE TRIGGER trg_chat_no_delete BEFORE DELETE ON app.chat FOR EACH ROW EXECUTE FUNCTION app.guard_communication_history();
CREATE TRIGGER trg_membership_no_delete BEFORE DELETE ON app.chat_participant FOR EACH ROW EXECUTE FUNCTION app.guard_communication_history();
CREATE TRIGGER trg_message_immutable BEFORE UPDATE OR DELETE ON app.chat_message FOR EACH ROW EXECUTE FUNCTION app.guard_communication_history();
CREATE TRIGGER trg_chat_no_truncate BEFORE TRUNCATE ON app.chat FOR EACH STATEMENT EXECUTE FUNCTION app.guard_communication_history();
CREATE TRIGGER trg_membership_no_truncate BEFORE TRUNCATE ON app.chat_participant FOR EACH STATEMENT EXECUTE FUNCTION app.guard_communication_history();
CREATE TRIGGER trg_message_no_truncate BEFORE TRUNCATE ON app.chat_message FOR EACH STATEMENT EXECUTE FUNCTION app.guard_communication_history();

CREATE OR REPLACE FUNCTION app.check_chat_cardinality() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE c app.chat%ROWTYPE; n integer;
BEGIN
 SELECT * INTO STRICT c FROM app.chat WHERE chat_id=NEW.chat_id FOR UPDATE;
 IF c.chat_type IN ('INTERNAL_PERSONAL','INTERNAL_GROUP') THEN
  SELECT count(*) INTO n FROM app.chat_participant WHERE chat_id=c.chat_id AND membership_state='ACTIVE';
  IF (c.chat_type='INTERNAL_PERSONAL' AND n<>2)
     OR (TG_TABLE_NAME='chat' AND TG_OP='INSERT' AND c.chat_type='INTERNAL_GROUP' AND n<2) THEN
   RAISE EXCEPTION 'Invalid initial chat cardinality' USING ERRCODE='23514';
  END IF;
 END IF;
 RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER trg_chat_initial_cardinality AFTER INSERT ON app.chat
 DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION app.check_chat_cardinality();
CREATE CONSTRAINT TRIGGER trg_personal_cardinality AFTER INSERT OR UPDATE ON app.chat_participant
 DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION app.check_chat_cardinality();

CREATE OR REPLACE FUNCTION app.check_chat_sequence() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE expected bigint; stored bigint;
BEGIN
 SELECT next_message_sequence INTO STRICT stored FROM app.chat WHERE chat_id=NEW.chat_id;
 SELECT coalesce(max(message_sequence),0)+1 INTO expected FROM app.chat_message WHERE chat_id=NEW.chat_id;
 IF stored<>expected THEN RAISE EXCEPTION 'Chat sequence disagrees with durable history' USING ERRCODE='23514'; END IF;
 RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER trg_chat_sequence AFTER INSERT OR UPDATE ON app.chat
 DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION app.check_chat_sequence();

-- W196 is tied to the exact message AND recipient membership, not merely userId.
-- For W196 the application locks chat before notification and verifies authoritative
-- scope, employment, current rights and permits before formation and delivery.
CREATE OR REPLACE FUNCTION app.check_w196_context(n app.notification, require_active boolean) RETURNS void LANGUAGE plpgsql AS $$
DECLARE c app.chat%ROWTYPE; m app.chat_message%ROWTYPE; r app.chat_participant%ROWTYPE; k text;
BEGIN
 IF n.category='W197' AND n.source_reference IS NOT NULL THEN RAISE EXCEPTION 'W197 source not permitted' USING ERRCODE='23514'; END IF;
 IF n.category<>'W196' THEN RETURN; END IF;
 SELECT * INTO m FROM app.chat_message WHERE message_id=n.subject_change_id;
 IF NOT FOUND THEN RAISE EXCEPTION 'W196 source message missing' USING ERRCODE='23514'; END IF;
 SELECT * INTO STRICT c FROM app.chat WHERE chat_id=m.chat_id;
 SELECT * INTO r FROM app.chat_participant WHERE membership_id=n.membership_id;
 k:=CASE c.chat_type WHEN 'INTERORGANIZATIONAL_CLIENT' THEN 'CLIENT_GRANT'
    WHEN 'INTERORGANIZATIONAL_PARTICIPATION' THEN 'PARTICIPATION' ELSE 'OWN' END;
 IF NOT FOUND OR n.source_service_id<>'communication-service'
    OR n.source_reference IS DISTINCT FROM ('CHAT:' || m.chat_id::text)
    OR r.chat_id<>m.chat_id OR r.user_id<>n.recipient_user_id OR r.organization_id<>n.recipient_organization_id
    OR r.user_id=m.sender_user_id OR r.first_accessible_sequence>m.message_sequence
    OR (r.last_accessible_sequence IS NOT NULL AND r.last_accessible_sequence<m.message_sequence)
    OR (n.owner_organization_id,n.basis_kind,n.basis_id,n.basis_generation)
       IS DISTINCT FROM (c.owner_organization_id,k,c.basis_id,c.basis_generation)
    OR (require_active AND (c.state<>'ACTIVE' OR r.membership_state<>'ACTIVE')) THEN
  RAISE EXCEPTION 'W196 recipient or source context mismatch' USING ERRCODE='23514';
 END IF;
END $$;
ALTER TABLE app.notification ADD CONSTRAINT ck_notification_no_pending_closed CHECK (delivery_state<>'PENDING' OR retry_allowed);
CREATE OR REPLACE FUNCTION app.guard_notification() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF TG_OP='INSERT' THEN
  IF NEW.delivery_state<>'PENDING' OR NOT NEW.retry_allowed OR NEW.read_at IS NOT NULL THEN
   RAISE EXCEPTION 'Notification must start pending' USING ERRCODE='23514';
  END IF;
  PERFORM app.check_w196_context(NEW,true);
  RETURN NEW;
 END IF;
 IF (to_jsonb(NEW)-ARRAY['delivery_state','retry_allowed','delivered_at','read_at']) IS DISTINCT FROM
    (to_jsonb(OLD)-ARRAY['delivery_state','retry_allowed','delivered_at','read_at'])
    OR (OLD.read_at IS NOT NULL AND NEW.read_at IS DISTINCT FROM OLD.read_at)
    OR (NOT OLD.retry_allowed AND NEW.retry_allowed)
    OR (OLD.delivery_state='DELIVERED' AND (NEW.delivery_state,NEW.delivered_at,NEW.retry_allowed)
         IS DISTINCT FROM (OLD.delivery_state,OLD.delivered_at,OLD.retry_allowed))
    OR (OLD.delivery_state='FAILED' AND NEW.delivery_state='PENDING')
    OR (NOT OLD.retry_allowed AND OLD.delivery_state<>'DELIVERED' AND NEW.delivery_state='DELIVERED') THEN
  RAISE EXCEPTION 'Immutable notification context or invalid delivery transition' USING ERRCODE='23514';
 END IF;
 IF (NEW.delivery_state='DELIVERED' AND OLD.delivery_state<>'DELIVERED') OR (OLD.read_at IS NULL AND NEW.read_at IS NOT NULL) THEN
  PERFORM app.check_w196_context(NEW,true);
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_notification_guard BEFORE INSERT OR UPDATE ON app.notification FOR EACH ROW EXECUTE FUNCTION app.guard_notification();
CREATE TRIGGER trg_notification_no_delete BEFORE DELETE ON app.notification FOR EACH ROW EXECUTE FUNCTION app.guard_communication_history();
CREATE TRIGGER trg_notification_no_truncate BEFORE TRUNCATE ON app.notification FOR EACH STATEMENT EXECUTE FUNCTION app.guard_communication_history();

CREATE OR REPLACE FUNCTION app.guard_notification_attempt() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE n app.notification%ROWTYPE; previous app.notification_delivery_attempt%ROWTYPE;
BEGIN
 SELECT * INTO STRICT n FROM app.notification WHERE notification_id=NEW.notification_id FOR UPDATE;
 IF TG_OP='INSERT' THEN
  SELECT * INTO previous FROM app.notification_delivery_attempt WHERE notification_id=NEW.notification_id ORDER BY attempt_number DESC LIMIT 1;
  IF NEW.outcome<>'IN_PROGRESS' OR NOT n.retry_allowed OR n.delivery_state='DELIVERED'
     OR (previous.attempt_id IS NULL AND (NEW.attempt_number<>1 OR n.delivery_state<>'PENDING'))
     OR (previous.attempt_id IS NOT NULL AND (NEW.attempt_number<>previous.attempt_number+1
         OR previous.outcome<>'TEMPORARY_FAILURE' OR n.delivery_state<>'FAILED')) THEN
   RAISE EXCEPTION 'Invalid notification delivery claim' USING ERRCODE='23514';
  END IF;
 ELSE
  IF OLD.outcome<>'IN_PROGRESS' OR NEW.outcome='IN_PROGRESS'
     OR (to_jsonb(NEW)-ARRAY['outcome','finished_at','error_code','audit_result_event_id'])
        IS DISTINCT FROM (to_jsonb(OLD)-ARRAY['outcome','finished_at','error_code','audit_result_event_id'])
     OR (OLD.audit_result_event_id IS NOT NULL AND NEW.audit_result_event_id IS DISTINCT FROM OLD.audit_result_event_id)
     OR (NEW.outcome='DELIVERED' AND (NOT n.retry_allowed OR n.delivery_state='DELIVERED')) THEN
   RAISE EXCEPTION 'Immutable or invalid delivery attempt' USING ERRCODE='23514';
  END IF;
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_notification_attempt_guard BEFORE INSERT OR UPDATE ON app.notification_delivery_attempt FOR EACH ROW EXECUTE FUNCTION app.guard_notification_attempt();
CREATE TRIGGER trg_notification_attempt_no_delete BEFORE DELETE ON app.notification_delivery_attempt FOR EACH ROW EXECUTE FUNCTION app.guard_communication_history();
CREATE TRIGGER trg_notification_attempt_no_truncate BEFORE TRUNCATE ON app.notification_delivery_attempt FOR EACH STATEMENT EXECUTE FUNCTION app.guard_communication_history();

CREATE OR REPLACE FUNCTION app.check_notification_delivery() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE n app.notification%ROWTYPE; a app.notification_delivery_attempt%ROWTYPE;
BEGIN
 SELECT * INTO STRICT n FROM app.notification WHERE notification_id=NEW.notification_id FOR UPDATE;
 SELECT * INTO a FROM app.notification_delivery_attempt WHERE notification_id=n.notification_id ORDER BY attempt_number DESC LIMIT 1;
 IF (n.delivery_state='DELIVERED' AND a.outcome IS DISTINCT FROM 'DELIVERED')
    OR (a.outcome='DELIVERED' AND n.delivery_state<>'DELIVERED')
    OR (a.outcome IN ('TEMPORARY_FAILURE','ACCESS_CLOSED') AND n.delivery_state<>'FAILED')
    OR (a.outcome='ACCESS_CLOSED' AND n.retry_allowed)
    OR (a.outcome='IN_PROGRESS' AND NOT n.retry_allowed)
    OR (n.delivery_state='FAILED' AND n.retry_allowed AND a.attempt_id IS NULL) THEN
  RAISE EXCEPTION 'Notification state disagrees with durable delivery attempt' USING ERRCODE='23514';
 END IF;
 RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER trg_notification_delivery_check AFTER INSERT OR UPDATE ON app.notification
 DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION app.check_notification_delivery();
CREATE CONSTRAINT TRIGGER trg_attempt_delivery_check AFTER INSERT OR UPDATE ON app.notification_delivery_attempt
 DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION app.check_notification_delivery();

CREATE TABLE app.protected_operation_outcome (
 operation_id uuid PRIMARY KEY,
 basis_kind text NOT NULL CHECK(basis_kind IN ('CLIENT_GRANT','PARTICIPATION')),
 basis_id uuid NOT NULL,
 basis_generation bigint NOT NULL CHECK(basis_generation>0),
 owner_organization_id uuid NOT NULL,
 other_organization_id uuid NOT NULL CHECK(other_organization_id<>owner_organization_id),
 caller_service_id text NOT NULL CHECK(caller_service_id='communication-service'),
 resource_scope text NOT NULL,
 recovery_generation bigint NOT NULL CHECK(recovery_generation>0),
 outcome text NOT NULL CHECK(outcome IN ('UNKNOWN','CONFIRMED_COMPLETED','CONFIRMED_CANCELLED')),
 evidence_id uuid UNIQUE,
 recorded_at timestamptz NOT NULL DEFAULT now(),
 CHECK ((outcome='UNKNOWN')=(evidence_id IS NULL))
);
-- Service transaction: lock chat before membership changes/send/authorized read snapshot;
-- personal/group initial cardinality enforced on create before commit; no member add/remove for personal.
-- Authoritative membership is not a substitute for current Workforce/Access permission or permit.
-- Hold authorization until response transmission completes. Rejoin preserves prior allowed intervals
-- within same chat/generation, excludes gaps; new basis generation is a separate chat.
-- Notification: lock notification, claim durable numbered attempt; stable audit IDs and outbox;
-- delivery state, finished attempt, audit result and local effect share transaction.
-- No direct foreign keys outside this Б3; recovery barrier and shared infra idempotency apply.
