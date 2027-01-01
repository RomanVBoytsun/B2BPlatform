-- Initial, versioned definition for a newly prepared Workflow B3.
-- Run in one transaction as provisioning/migration, never as a user API.
DO $$
DECLARE
    c constant text := 'CONTRACT_PARTY_APPROVAL_V1';
    v constant integer := 1;
    expected_steps constant jsonb := '[
      {"step_definition_code":"PARTY_APPROVAL","step_type_code":"PARTY_APPROVAL","step_type_version":1,"execution_mode":"SEQUENTIAL","decision_policy_code":"APPROVE_OR_REJECT","assignment_policy_code":"ONE_PARTY_EMPLOYEE"},
      {"step_definition_code":"PARTY_REVIEW","step_type_code":"PARTY_REVIEW","step_type_version":1,"execution_mode":"PARALLEL","decision_policy_code":"CONFIRM_OR_REJECT","assignment_policy_code":"ONE_OR_MORE_PARTY_EMPLOYEES"}
    ]';
    expected_transitions constant jsonb := '[
      {"transition_definition_id":"67d334dc-e9d1-48e5-9859-443122a7b821","from_step_definition_code":"PARTY_REVIEW","to_step_definition_code":"PARTY_APPROVAL","transition_type":"SEQUENTIAL","condition_code":null,"condition_version":null,"priority":1}
    ]';
    actual_steps jsonb;
    actual_transitions jsonb;
    canonical jsonb;
    calculated_hash text;
    d app.process_definition%ROWTYPE;
BEGIN
    PERFORM pg_advisory_xact_lock(hashtextextended(c||':'||v::text,0));
    SELECT * INTO d FROM app.process_definition WHERE process_definition_code=c AND process_definition_version=v FOR UPDATE;
    IF NOT FOUND THEN
        INSERT INTO app.process_definition(process_definition_code,process_definition_version,definition_state) VALUES(c,v,'DRAFT');
        INSERT INTO app.process_step_definition(process_definition_code,process_definition_version,step_definition_code,step_type_code,step_type_version,execution_mode,decision_policy_code,assignment_policy_code)
        SELECT c,v,x.step_definition_code,x.step_type_code,x.step_type_version,x.execution_mode,x.decision_policy_code,x.assignment_policy_code
          FROM jsonb_to_recordset(expected_steps) AS x(step_definition_code text,step_type_code text,step_type_version integer,execution_mode text,decision_policy_code text,assignment_policy_code text);
        INSERT INTO app.process_transition_definition(transition_definition_id,process_definition_code,process_definition_version,from_step_definition_code,to_step_definition_code,transition_type,condition_code,condition_version,priority)
        SELECT x.transition_definition_id,c,v,x.from_step_definition_code,x.to_step_definition_code,x.transition_type,x.condition_code,x.condition_version,x.priority
          FROM jsonb_to_recordset(expected_transitions) AS x(transition_definition_id uuid,from_step_definition_code text,to_step_definition_code text,transition_type text,condition_code text,condition_version integer,priority integer);
        SELECT * INTO d FROM app.process_definition WHERE process_definition_code=c AND process_definition_version=v FOR UPDATE;
    END IF;
    SELECT jsonb_agg(to_jsonb(s)-ARRAY['process_definition_code','process_definition_version'] ORDER BY s.step_definition_code COLLATE "C")
       INTO actual_steps FROM app.process_step_definition s WHERE process_definition_code=c AND process_definition_version=v;
    SELECT jsonb_agg(to_jsonb(t)-ARRAY['process_definition_code','process_definition_version'] ORDER BY t.from_step_definition_code COLLATE "C",t.priority)
       INTO actual_transitions FROM app.process_transition_definition t WHERE process_definition_code=c AND process_definition_version=v;
    IF actual_steps IS DISTINCT FROM expected_steps OR actual_transitions IS DISTINCT FROM expected_transitions OR d.definition_state='RETIRED' THEN
        RAISE EXCEPTION 'Fixed definition differs from approved seed or is retired' USING ERRCODE='23514';
    END IF;
    canonical:=jsonb_build_object('code',c,'version',v,'steps',actual_steps,'transitions',actual_transitions);
    calculated_hash:=encode(sha256(convert_to(canonical::text,'UTF8')),'hex');
    IF d.definition_state='PUBLISHED' THEN
        IF d.definition_hash IS DISTINCT FROM calculated_hash THEN
            RAISE EXCEPTION 'Published definition hash mismatch' USING ERRCODE='23514';
        END IF;
        RETURN;
    END IF;
    UPDATE app.process_definition SET definition_hash=calculated_hash,published_at=now(),definition_state='PUBLISHED'
      WHERE process_definition_code=c AND process_definition_version=v AND definition_state='DRAFT';
END $$;
