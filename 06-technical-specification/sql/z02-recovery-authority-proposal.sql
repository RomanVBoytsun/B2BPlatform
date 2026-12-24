-- Isolated model, not deployed authority or writer authorization.
CREATE SCHEMA z02_recovery_proposal;
CREATE TABLE z02_recovery_proposal.authority (
 singleton boolean PRIMARY KEY CHECK(singleton),
 generation bigint NOT NULL CHECK(generation>0)
);
INSERT INTO z02_recovery_proposal.authority VALUES(true,1);
CREATE TABLE z02_recovery_proposal.recovery_session (
 session_id uuid PRIMARY KEY,
 expected_generation bigint NOT NULL CHECK(expected_generation>0),
 allocated_generation bigint NOT NULL UNIQUE CHECK(allocated_generation>expected_generation),
 target_id uuid NOT NULL,
 state text NOT NULL DEFAULT 'QUARANTINED' CHECK(state IN ('QUARANTINED','ABORTED'))
);
CREATE UNIQUE INDEX one_quarantined_session ON z02_recovery_proposal.recovery_session ((true)) WHERE state='QUARANTINED';
CREATE FUNCTION z02_recovery_proposal.allocate_fixture(p_session uuid,p_expected bigint,p_target uuid)
RETURNS bigint LANGUAGE plpgsql AS $$
DECLARE g bigint;
DECLARE s z02_recovery_proposal.recovery_session%ROWTYPE;
BEGIN
 SELECT generation INTO STRICT g FROM z02_recovery_proposal.authority WHERE singleton FOR UPDATE;
 SELECT * INTO s FROM z02_recovery_proposal.recovery_session WHERE session_id=p_session;
 IF FOUND THEN
  IF s.expected_generation IS DISTINCT FROM p_expected OR s.target_id IS DISTINCT FROM p_target THEN
   RAISE EXCEPTION 'session binding mismatch' USING ERRCODE='23514';
  END IF;
  RETURN s.allocated_generation;
 END IF;
 IF g IS DISTINCT FROM p_expected THEN
  RAISE EXCEPTION 'generation mismatch' USING ERRCODE='23514';
 END IF;
 INSERT INTO z02_recovery_proposal.recovery_session(session_id,expected_generation,allocated_generation,target_id)
 VALUES(p_session,p_expected,g+1,p_target);
 UPDATE z02_recovery_proposal.authority SET generation=g+1 WHERE singleton;
 RETURN g+1;
END;
$$;
-- No OPEN state, external fencing, authenticated evidence or owner-write protection.
