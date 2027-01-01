-- Isolated extension applied after client-access-activation-proposal.sql.
-- Synthetic local persistence only; NOT an authorization API.
CREATE TABLE client_access_proposal.grant_fact (
 operation_id uuid PRIMARY KEY REFERENCES client_access_proposal.activation_operation,
 grant_id uuid NOT NULL UNIQUE,
 executor_id uuid NOT NULL, client_id uuid NOT NULL,
 UNIQUE(executor_id,client_id),
 FOREIGN KEY(executor_id,client_id) REFERENCES client_access_proposal.pair_admission
);
CREATE TABLE client_access_proposal.grant_outbox (
 operation_id uuid PRIMARY KEY REFERENCES client_access_proposal.grant_fact,
 event_id uuid NOT NULL UNIQUE
);
CREATE FUNCTION client_access_proposal.admit_guard() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 PERFORM 1 FROM client_access_proposal.pair_admission WHERE executor_id=NEW.executor_id AND client_id=NEW.client_id FOR UPDATE;
 IF EXISTS(SELECT 1 FROM client_access_proposal.grant_fact WHERE executor_id=NEW.executor_id AND client_id=NEW.client_id) THEN
  RAISE EXCEPTION 'live grant slot occupied' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END;
$$;
CREATE TRIGGER admit_guard BEFORE INSERT ON client_access_proposal.activation_operation FOR EACH ROW EXECUTE FUNCTION client_access_proposal.admit_guard();
CREATE FUNCTION client_access_proposal.resolve_local_fixture(p_op uuid,p_commit boolean,p_event uuid) RETURNS text LANGUAGE plpgsql AS $$
DECLARE o client_access_proposal.activation_operation%ROWTYPE;
BEGIN
 SELECT * INTO STRICT o FROM client_access_proposal.activation_operation WHERE operation_id=p_op;
 PERFORM 1 FROM client_access_proposal.pair_admission WHERE executor_id=o.executor_id AND client_id=o.client_id FOR UPDATE;
 SELECT * INTO STRICT o FROM client_access_proposal.activation_operation WHERE operation_id=p_op FOR UPDATE;
 IF o.state <> 'PENDING' THEN RETURN o.state; END IF;
 IF p_commit IS NULL THEN RAISE EXCEPTION 'missing outcome'; END IF;
 IF p_commit THEN
  INSERT INTO client_access_proposal.grant_fact VALUES(o.operation_id,o.reserved_grant_id,o.executor_id,o.client_id);
  INSERT INTO client_access_proposal.grant_outbox VALUES(o.operation_id,p_event);
 END IF;
 UPDATE client_access_proposal.activation_operation SET state=CASE WHEN p_commit THEN 'COMMITTED' ELSE 'NO_EFFECT' END,resolved_at=clock_timestamp() WHERE operation_id=p_op;
 RETURN CASE WHEN p_commit THEN 'COMMITTED' ELSE 'NO_EFFECT' END;
END;
$$;
-- No revocation, real ACK, generation authority, payload, permission hardening or direct-write protection.

-- Local generation fixture; not an external recovery authority.
CREATE TABLE client_access_proposal.local_generation (
 singleton boolean PRIMARY KEY CHECK(singleton),
 generation bigint NOT NULL CHECK(generation > 0)
);
INSERT INTO client_access_proposal.local_generation VALUES(true,1);
CREATE FUNCTION client_access_proposal.resolve_bound_fixture(p_op uuid,p_digest text,p_generation bigint,p_commit boolean,p_event uuid)
RETURNS text LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE o client_access_proposal.activation_operation%ROWTYPE;
DECLARE g bigint;
BEGIN
 SELECT generation INTO STRICT g FROM client_access_proposal.local_generation WHERE singleton FOR SHARE;
 SELECT * INTO STRICT o FROM client_access_proposal.activation_operation WHERE operation_id=p_op;
 PERFORM 1 FROM client_access_proposal.pair_admission WHERE executor_id=o.executor_id AND client_id=o.client_id FOR UPDATE;
 SELECT * INTO STRICT o FROM client_access_proposal.activation_operation WHERE operation_id=p_op FOR UPDATE;
 IF p_digest IS DISTINCT FROM o.request_digest OR p_generation IS DISTINCT FROM o.recovery_generation OR p_generation IS DISTINCT FROM g THEN
  RAISE EXCEPTION 'binding or generation mismatch' USING ERRCODE='23514';
 END IF;
 RETURN client_access_proposal.resolve_local_fixture(p_op,p_commit,p_event);
END;
$$;
REVOKE ALL ON FUNCTION client_access_proposal.resolve_local_fixture(uuid,boolean,uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION client_access_proposal.resolve_bound_fixture(uuid,text,bigint,boolean,uuid) FROM PUBLIC;
-- Explicit grants to a non-owner test role are made only by the test harness.
