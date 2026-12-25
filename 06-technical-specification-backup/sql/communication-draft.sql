-- Communication Service database. Draft only; not a migration bundle.
CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS infra;

CREATE TABLE app.chat (
    chat_id uuid PRIMARY KEY,
    chat_type text NOT NULL,
    owner_organization_id uuid,
    executor_organization_id uuid,
    client_organization_id uuid,
    client_grant_id uuid,
    state text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_chat_type CHECK (chat_type IN ('INTERNAL', 'INTERORGANIZATIONAL')),
    CONSTRAINT ck_chat_state CHECK (state IN ('ACTIVE', 'CLOSED')),
    CONSTRAINT ck_chat_scope CHECK (
        (chat_type = 'INTERNAL' AND owner_organization_id IS NOT NULL
          AND executor_organization_id IS NULL AND client_organization_id IS NULL AND client_grant_id IS NULL) OR
        (chat_type = 'INTERORGANIZATIONAL' AND owner_organization_id IS NULL
          AND executor_organization_id IS NOT NULL AND client_organization_id IS NOT NULL
          AND executor_organization_id <> client_organization_id AND client_grant_id IS NOT NULL)
    ),
    CONSTRAINT uq_chat_party_scope UNIQUE (chat_id, owner_organization_id, executor_organization_id, client_organization_id)
);
CREATE INDEX ix_chat_owner_state ON app.chat (owner_organization_id, state);
CREATE INDEX ix_chat_pair_state ON app.chat (executor_organization_id, client_organization_id, state);

CREATE TABLE app.chat_participant (
    chat_id uuid NOT NULL REFERENCES app.chat (chat_id) ON DELETE RESTRICT,
    organization_id uuid NOT NULL,
    user_id uuid NOT NULL,
    membership_state text NOT NULL,
    joined_at timestamptz NOT NULL DEFAULT now(),
    left_at timestamptz,
    PRIMARY KEY (chat_id, user_id),
    CONSTRAINT ck_chat_participant_state CHECK (
        (membership_state = 'ACTIVE' AND left_at IS NULL)
        OR (membership_state IN ('LEFT', 'REMOVED') AND left_at IS NOT NULL AND left_at >= joined_at)
    )
);

CREATE TABLE app.chat_message (
    message_id uuid PRIMARY KEY,
    chat_id uuid NOT NULL REFERENCES app.chat (chat_id) ON DELETE RESTRICT,
    sender_user_id uuid NOT NULL,
    sender_organization_id uuid NOT NULL,
    message_sequence bigint NOT NULL,
    text_body text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_chat_message_text
        CHECK (length(trim(text_body)) > 0),
    CONSTRAINT uq_chat_message_sequence UNIQUE (chat_id, message_sequence)
);
CREATE INDEX ix_chat_message_history
    ON app.chat_message (chat_id, message_sequence DESC);

-- Participant organization must be one of the chat's permitted parties. This cross-row rule
-- is enforced by a local trigger because a CHECK constraint cannot inspect app.chat.
CREATE OR REPLACE FUNCTION app.enforce_chat_participant_scope()
RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    c app.chat%ROWTYPE;
BEGIN
    SELECT * INTO STRICT c FROM app.chat WHERE chat_id = NEW.chat_id FOR KEY SHARE;
    IF c.chat_type = 'INTERNAL' THEN
        IF NEW.organization_id <> c.owner_organization_id THEN
            RAISE EXCEPTION 'Participant organization is outside internal chat scope';
        END IF;
    ELSIF NEW.organization_id NOT IN (c.executor_organization_id, c.client_organization_id) THEN
        RAISE EXCEPTION 'Participant organization is outside interorganizational chat scope';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_chat_participant_scope
BEFORE INSERT OR UPDATE OF chat_id, organization_id ON app.chat_participant
FOR EACH ROW EXECUTE FUNCTION app.enforce_chat_participant_scope();

-- A message sender must be an active participant in the same chat and organization.
CREATE OR REPLACE FUNCTION app.enforce_chat_message_sender()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM app.chat_participant p
        WHERE p.chat_id = NEW.chat_id
          AND p.user_id = NEW.sender_user_id
          AND p.organization_id = NEW.sender_organization_id
          AND p.membership_state = 'ACTIVE'
    ) THEN
        RAISE EXCEPTION 'Message sender must be an active participant of the chat';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_chat_message_sender
BEFORE INSERT ON app.chat_message
FOR EACH ROW EXECUTE FUNCTION app.enforce_chat_message_sender();

CREATE TABLE app.notification (
    notification_id uuid PRIMARY KEY,
    recipient_user_id uuid NOT NULL,
    category text NOT NULL,
    source_reference text NOT NULL,
    importance text NOT NULL,
    relevance text,
    delivery_state text NOT NULL,
    occurred_at timestamptz NOT NULL,
    delivered_at timestamptz,
    read_at timestamptz,
    processed_state text NOT NULL DEFAULT 'PENDING',
    processed_at timestamptz,
    CONSTRAINT ck_notification_processed_state CHECK (
        (processed_state = 'PENDING' AND processed_at IS NULL)
        OR (processed_state = 'PROCESSED' AND processed_at IS NOT NULL)
    ),
    CONSTRAINT ck_notification_category
        CHECK (category IN ('W190','W191','W192','W193','W194','W195','W196','W197')),
    CONSTRAINT ck_notification_delivery
        CHECK (delivery_state IN ('PENDING','DELIVERED','FAILED')),
    CONSTRAINT ck_notification_delivered_at
        CHECK ((delivery_state = 'DELIVERED') = (delivered_at IS NOT NULL)),
    CONSTRAINT ck_notification_read_after_delivery
        CHECK (read_at IS NULL OR (delivered_at IS NOT NULL AND read_at >= delivered_at))
);
CREATE INDEX ix_notification_recipient
    ON app.notification (recipient_user_id, occurred_at DESC);

-- No chat attachment table: attachments are outside the prototype.
-- Notification processing is distinct from delivery and read state; PENDING has no processed_at, PROCESSED requires it.
-- Text limits, retention, participant change permissions and retry policy require approval.
