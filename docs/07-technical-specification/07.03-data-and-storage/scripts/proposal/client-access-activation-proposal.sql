-- Isolated candidate only; not a production migration.
CREATE SCHEMA client_access_proposal;
CREATE TABLE client_access_proposal.pair_admission (
 executor_id uuid NOT NULL, client_id uuid NOT NULL,
 PRIMARY KEY (executor_id, client_id),
 CHECK (executor_id <> client_id)
);
CREATE TABLE client_access_proposal.activation_operation (
 operation_id uuid PRIMARY KEY,
 executor_id uuid NOT NULL, client_id uuid NOT NULL,
 reserved_grant_id uuid NOT NULL UNIQUE,
 contract_basis_id uuid NOT NULL,
 request_digest text NOT NULL CHECK (request_digest ~ '^[0-9a-f]{64}$'),
 expected_audit_event_id uuid NOT NULL UNIQUE,
 recovery_generation bigint NOT NULL CHECK (recovery_generation > 0),
 state text NOT NULL DEFAULT 'PENDING' CHECK (state IN ('PENDING','COMMITTED','NO_EFFECT')),
 resolved_at timestamptz,
 FOREIGN KEY (executor_id, client_id) REFERENCES client_access_proposal.pair_admission,
 CHECK ((state = 'PENDING') = (resolved_at IS NULL))
);
CREATE UNIQUE INDEX one_pending_per_pair ON client_access_proposal.activation_operation(executor_id, client_id) WHERE state = 'PENDING';
CREATE FUNCTION client_access_proposal.guard_operation() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF TG_OP = 'DELETE' THEN
   RAISE EXCEPTION 'operation history retained' USING ERRCODE = '23514';
 END IF;
 IF TG_OP = 'INSERT' THEN
   IF NEW.state <> 'PENDING' THEN
     RAISE EXCEPTION 'initial state must be pending' USING ERRCODE = '23514';
   END IF;
   RETURN NEW;
 END IF;
 IF OLD.state <> 'PENDING' OR
    (to_jsonb(NEW) - 'state' - 'resolved_at') IS DISTINCT FROM
    (to_jsonb(OLD) - 'state' - 'resolved_at') THEN
   RAISE EXCEPTION 'immutable operation binding or terminal outcome' USING ERRCODE = '23514';
 END IF;
 RETURN NEW;
END;
$$;
CREATE TRIGGER guard_operation BEFORE INSERT OR UPDATE OR DELETE ON client_access_proposal.activation_operation
 FOR EACH ROW EXECUTE FUNCTION client_access_proposal.guard_operation();
-- Does not implement grant/outbox atomicity, active grant admission, ACK validation,
-- distributed predicate protection, restore fencing or privileged TRUNCATE prevention.
