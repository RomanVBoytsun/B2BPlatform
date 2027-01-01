-- Local SQL regression, no claim of cross-service runtime testing.
DO $$
DECLARE
    pid uuid:=gen_random_uuid(); cid uuid:=gen_random_uuid(); u uuid:=gen_random_uuid();
    r1 uuid:=gen_random_uuid(); r2 uuid:=gen_random_uuid();
    s1 uuid:=gen_random_uuid(); s2 uuid:=gen_random_uuid(); s3 uuid:=gen_random_uuid(); s4 uuid:=gen_random_uuid();
    op uuid:=gen_random_uuid(); ev uuid:=gen_random_uuid();
    c constant text:='CONTRACT_PARTY_APPROVAL_V1';
BEGIN
    IF NOT EXISTS (SELECT 1 FROM app.process_definition WHERE process_definition_code=c AND process_definition_version=1 AND definition_state='PUBLISHED' AND length(definition_hash)=64)
       OR (SELECT count(*) FROM app.process_step_definition WHERE process_definition_code=c AND process_definition_version=1)<>2 THEN
        RAISE EXCEPTION 'Seed is incomplete';
    END IF;
    INSERT INTO app.process_instance(process_instance_id,contract_id,approval_revision,process_definition_code,process_definition_version,state,started_by_user_id)
      VALUES(pid,cid,1,c,1,'STARTED',u);
    INSERT INTO app.process_route(route_id,process_instance_id,organization_id,route_state)
      VALUES(r1,pid,gen_random_uuid(),'PENDING'),(r2,pid,gen_random_uuid(),'PENDING');
    INSERT INTO app.process_step(step_id,route_id,process_instance_id,process_definition_code,process_definition_version,step_definition_code,sequence_number,assigned_user_id,assigned_display_name,state)
      VALUES(s1,r1,pid,c,1,'PARTY_REVIEW',1,u,'Тестовый участник','PENDING'),(s2,r1,pid,c,1,'PARTY_APPROVAL',2,u,'Тестовый участник','PENDING'),
            (s3,r2,pid,c,1,'PARTY_REVIEW',1,u,'Тестовый участник','PENDING'),(s4,r2,pid,c,1,'PARTY_APPROVAL',2,u,'Тестовый участник','PENDING');
    UPDATE app.process_instance SET state='RUNNING',version=2 WHERE process_instance_id=pid;
    UPDATE app.process_route SET route_state='ACTIVE',version=2 WHERE process_instance_id=pid;
    UPDATE app.process_step SET state='ACTIVE',opened_at=now(),version=2 WHERE step_id IN(s1,s3);
    SET CONSTRAINTS ALL IMMEDIATE; SET CONSTRAINTS ALL DEFERRED;
    BEGIN
        UPDATE app.process_step SET assigned_display_name='Изменено' WHERE step_id=s1;
        RAISE EXCEPTION 'Activated assignment name was changed';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        UPDATE app.process_step SET state='ACTIVE',opened_at=now(),version=2 WHERE step_id=s2;
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Premature final approval was accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
    SET CONSTRAINTS ALL DEFERRED;
    INSERT INTO app.approval_decision(decision_id,step_id,process_instance_id,contract_id,decision_type,participant_user_id)
      VALUES(gen_random_uuid(),s1,pid,cid,'CONFIRM',u),(gen_random_uuid(),s3,pid,cid,'CONFIRM',u);
    UPDATE app.process_step SET state='CONFIRMED',closed_at=now(),version=3 WHERE step_id IN(s1,s3);
    UPDATE app.process_step SET state='ACTIVE',opened_at=now(),version=2 WHERE step_id IN(s2,s4);
    INSERT INTO app.approval_decision(decision_id,step_id,process_instance_id,contract_id,decision_type,participant_user_id)
      VALUES(gen_random_uuid(),s2,pid,cid,'APPROVE',u),(gen_random_uuid(),s4,pid,cid,'APPROVE',u);
    UPDATE app.process_step SET state='APPROVED',closed_at=now(),version=3 WHERE step_id IN(s2,s4);
    UPDATE app.process_route SET route_state='COMPLETED',completed_at=now(),version=3 WHERE process_instance_id=pid;
    UPDATE app.process_instance SET outcome='APPROVED',version=3 WHERE process_instance_id=pid;
    INSERT INTO app.approval_result_operation(workflow_operation_id,process_instance_id,contract_id,approval_revision,outcome,customer_route_completed,executor_route_completed,audit_event_id,audit_submission,delivery_state)
      VALUES(op,pid,cid,1,'APPROVED',true,true,ev,jsonb_build_object('eventId',ev,'operationId',op),'AWAITING_AUDIT');
    SET CONSTRAINTS ALL IMMEDIATE; SET CONSTRAINTS ALL DEFERRED;
    BEGIN
        UPDATE app.process_instance SET state='COMPLETED',completed_at=now(),version=4 WHERE process_instance_id=pid;
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'Premature process completion was accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
    SET CONSTRAINTS ALL DEFERRED;
    -- Fixture represents an authenticated ACK and confirmed Contract response.
    UPDATE app.approval_result_operation SET delivery_state='AWAITING_CONTRACT',audit_accepted_at=now(),audit_receipt=jsonb_build_object('eventId',ev,'accepted',true) WHERE workflow_operation_id=op;
    UPDATE app.approval_result_operation SET delivery_state='APPLIED',contract_result=jsonb_build_object('status','APPROVED') WHERE workflow_operation_id=op;
    UPDATE app.process_instance SET state='COMPLETED',completed_at=now(),version=4 WHERE process_instance_id=pid;
    SET CONSTRAINTS ALL IMMEDIATE; SET CONSTRAINTS ALL DEFERRED;
    BEGIN
        UPDATE app.process_instance SET state='RUNNING',version=5,completed_at=NULL WHERE process_instance_id=pid;
        RAISE EXCEPTION 'Closed instance reopened';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        UPDATE app.process_route SET route_state='ACTIVE',version=4,completed_at=NULL WHERE route_id=r1;
        RAISE EXCEPTION 'Closed route reopened';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        UPDATE app.process_step SET state='ACTIVE',version=4,closed_at=NULL WHERE step_id=s1;
        RAISE EXCEPTION 'Closed step reopened';
    EXCEPTION WHEN check_violation THEN NULL; END;
    RAISE NOTICE 'PASS: fixed route seed, all-review barrier, completion after applied result, terminal states';
END $$;
