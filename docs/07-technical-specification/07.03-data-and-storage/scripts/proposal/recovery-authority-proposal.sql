-- Isolated model, not deployed authority or writer authorization.
CREATE SCHEMA recovery_authority_proposal;
CREATE TABLE recovery_authority_proposal.authority (
 singleton boolean PRIMARY KEY CHECK(singleton),
 generation bigint NOT NULL CHECK(generation>0)
);
INSERT INTO recovery_authority_proposal.authority VALUES(true,1);
CREATE TABLE recovery_authority_proposal.recovery_session (
 session_id uuid PRIMARY KEY,
 expected_generation bigint NOT NULL CHECK(expected_generation>0),
 allocated_generation bigint NOT NULL UNIQUE CHECK(allocated_generation>expected_generation),
 target_id uuid NOT NULL,
 state text NOT NULL DEFAULT 'QUARANTINED' CHECK(state IN ('QUARANTINED','ABORTED'))
);
CREATE UNIQUE INDEX one_quarantined_session ON recovery_authority_proposal.recovery_session ((true)) WHERE state='QUARANTINED';
CREATE FUNCTION recovery_authority_proposal.allocate_fixture(p_session uuid,p_expected bigint,p_target uuid)
RETURNS bigint LANGUAGE plpgsql AS $$
DECLARE g bigint;
DECLARE s recovery_authority_proposal.recovery_session%ROWTYPE;
BEGIN
 SELECT generation INTO STRICT g FROM recovery_authority_proposal.authority WHERE singleton FOR UPDATE;
 SELECT * INTO s FROM recovery_authority_proposal.recovery_session WHERE session_id=p_session;
 IF FOUND THEN
  IF s.expected_generation IS DISTINCT FROM p_expected OR s.target_id IS DISTINCT FROM p_target THEN
   RAISE EXCEPTION 'session binding mismatch' USING ERRCODE='23514';
  END IF;
  RETURN s.allocated_generation;
 END IF;
 IF g IS DISTINCT FROM p_expected THEN
  RAISE EXCEPTION 'generation mismatch' USING ERRCODE='23514';
 END IF;
 INSERT INTO recovery_authority_proposal.recovery_session(session_id,expected_generation,allocated_generation,target_id)
 VALUES(p_session,p_expected,g+1,p_target);
 UPDATE recovery_authority_proposal.authority SET generation=g+1 WHERE singleton;
 RETURN g+1;
END;
$$;
-- No OPEN state, external fencing, authenticated evidence or owner-write protection.

CREATE FUNCTION recovery_authority_proposal.guard_session() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION 'retain session history' USING ERRCODE='23514'; END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.state<>'QUARANTINED' THEN RAISE EXCEPTION 'invalid initial state' USING ERRCODE='23514'; END IF;
  RETURN NEW;
 END IF;
 IF OLD.state<>'QUARANTINED' OR NEW.state<>'ABORTED' OR
    (to_jsonb(OLD)-'state') IS DISTINCT FROM (to_jsonb(NEW)-'state') THEN
  RAISE EXCEPTION 'immutable session or invalid transition' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END;
$$;
CREATE TRIGGER guard_session BEFORE INSERT OR UPDATE OR DELETE ON recovery_authority_proposal.recovery_session FOR EACH ROW EXECUTE FUNCTION recovery_authority_proposal.guard_session();
CREATE FUNCTION recovery_authority_proposal.abort_fixture(p_session uuid,p_generation bigint,p_target uuid)
RETURNS text LANGUAGE plpgsql AS $$
DECLARE s recovery_authority_proposal.recovery_session%ROWTYPE;
BEGIN
 PERFORM 1 FROM recovery_authority_proposal.authority WHERE singleton FOR UPDATE;
 SELECT * INTO STRICT s FROM recovery_authority_proposal.recovery_session WHERE session_id=p_session FOR UPDATE;
 IF s.allocated_generation IS DISTINCT FROM p_generation OR s.target_id IS DISTINCT FROM p_target THEN
  RAISE EXCEPTION 'abort binding mismatch' USING ERRCODE='23514';
 END IF;
 IF s.state='ABORTED' THEN RETURN s.state; END IF;
 UPDATE recovery_authority_proposal.recovery_session SET state='ABORTED' WHERE session_id=p_session;
 RETURN 'ABORTED';
END;
$$;
REVOKE ALL ON FUNCTION recovery_authority_proposal.allocate_fixture(uuid,bigint,uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION recovery_authority_proposal.abort_fixture(uuid,bigint,uuid) FROM PUBLIC;
-- Owner-only fixture; not a production authorization boundary.

CREATE FUNCTION recovery_authority_proposal.guard_authority() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION 'retain authority' USING ERRCODE='23514'; END IF;
 IF NEW.singleton IS DISTINCT FROM OLD.singleton OR NEW.generation<>OLD.generation+1 OR
 NOT EXISTS(SELECT 1 FROM recovery_authority_proposal.recovery_session WHERE expected_generation=OLD.generation AND allocated_generation=NEW.generation AND state='QUARANTINED') THEN
  RAISE EXCEPTION 'invalid generation advance' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END;
$$;
CREATE TRIGGER guard_authority BEFORE UPDATE OR DELETE ON recovery_authority_proposal.authority FOR EACH ROW EXECUTE FUNCTION recovery_authority_proposal.guard_authority();
ALTER FUNCTION recovery_authority_proposal.allocate_fixture(uuid,bigint,uuid) SECURITY DEFINER;
ALTER FUNCTION recovery_authority_proposal.allocate_fixture(uuid,bigint,uuid) SET search_path TO pg_catalog,pg_temp;
ALTER FUNCTION recovery_authority_proposal.abort_fixture(uuid,bigint,uuid) SECURITY DEFINER;
ALTER FUNCTION recovery_authority_proposal.abort_fixture(uuid,bigint,uuid) SET search_path TO pg_catalog,pg_temp;
CREATE TABLE recovery_authority_proposal.synthetic_evidence (
 session_id uuid PRIMARY KEY REFERENCES recovery_authority_proposal.recovery_session,
 generation bigint NOT NULL CHECK(generation>0),
 target_id uuid NOT NULL,
 digest text NOT NULL CHECK(digest ~ '^[0-9a-f]{64}$')
);
CREATE FUNCTION recovery_authority_proposal.bind_evidence_fixture(p_session uuid,p_generation bigint,p_target uuid,p_digest text)
RETURNS text LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE s recovery_authority_proposal.recovery_session%ROWTYPE;
DECLARE e recovery_authority_proposal.synthetic_evidence%ROWTYPE;
DECLARE g bigint;
BEGIN
 SELECT generation INTO STRICT g FROM recovery_authority_proposal.authority WHERE singleton FOR UPDATE;
 SELECT * INTO STRICT s FROM recovery_authority_proposal.recovery_session WHERE session_id=p_session FOR UPDATE;
 IF s.state<>'QUARANTINED' OR g IS DISTINCT FROM p_generation OR s.allocated_generation IS DISTINCT FROM p_generation OR s.target_id IS DISTINCT FROM p_target THEN
  RAISE EXCEPTION 'evidence binding mismatch' USING ERRCODE='23514';
 END IF;
 SELECT * INTO e FROM recovery_authority_proposal.synthetic_evidence WHERE session_id=p_session;
 IF FOUND THEN
  IF e.digest IS DISTINCT FROM p_digest THEN RAISE EXCEPTION 'evidence conflict' USING ERRCODE='23514'; END IF;
 ELSE
  INSERT INTO recovery_authority_proposal.synthetic_evidence VALUES(p_session,p_generation,p_target,p_digest);
 END IF;
 RETURN 'MODEL_BOUND';
END;
$$;
REVOKE ALL ON FUNCTION recovery_authority_proposal.bind_evidence_fixture(uuid,bigint,uuid,text) FROM PUBLIC;
-- Separate test roles receive explicit function grants only. No live authorization.
