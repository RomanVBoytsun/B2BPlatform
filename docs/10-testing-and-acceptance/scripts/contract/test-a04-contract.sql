-- Local Contract DDL regression; service-level authorization/recovery are separate tests.
BEGIN;
DO $test$
DECLARE
    v_owner uuid := gen_random_uuid();
    v_local uuid := gen_random_uuid();
    v_new uuid := gen_random_uuid();
    v_concluded uuid := gen_random_uuid();
    v_op uuid := gen_random_uuid();
    v_empty_op uuid := gen_random_uuid();
    v_version int;
    v_numbers jsonb := '[{"externalNumber":"125","source":"paper","externalNumberDate":"2026-12-01"}]';
BEGIN
    BEGIN
        INSERT INTO app.contract(contract_id,contract_type,owner_organization_id,executor_organization_id,customer_counterparty_id,name,subject,valid_from,status,internal_number,conclusion_date,signed_at)
        VALUES(gen_random_uuid(),'TRANSPORT_ORGANIZATION',v_owner,v_owner,v_local,'test','test',current_date,'SIGNED','1',current_date,now());
        RAISE EXCEPTION 'Direct SIGNED insert accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
    INSERT INTO app.contract(contract_id,contract_type,owner_organization_id,executor_organization_id,customer_counterparty_id,name,subject,valid_from,status,creation_mode,internal_number,conclusion_date)
    VALUES(v_new,'TRANSPORT_ORGANIZATION',v_owner,v_owner,v_local,'test','test',current_date,'DRAFT','NEW','1',current_date),
          (v_concluded,'TRANSPORT_ORGANIZATION',v_owner,v_owner,v_local,'test','test',current_date,'DRAFT','CONCLUDED','1',current_date);
    BEGIN
        UPDATE app.contract SET status='SIGNED',signed_at=now() WHERE contract_id=v_new;
        RAISE EXCEPTION 'NEW bypassed approval';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        UPDATE app.contract SET creation_mode='CONCLUDED' WHERE contract_id=v_new;
        RAISE EXCEPTION 'Mode change accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        UPDATE app.contract SET status='ON_APPROVAL' WHERE contract_id=v_concluded;
        RAISE EXCEPTION 'CONCLUDED started workflow';
    EXCEPTION WHEN check_violation THEN NULL; END;
    UPDATE app.contract SET status='ON_APPROVAL' WHERE contract_id=v_new;
    UPDATE app.contract SET status='DRAFT',approval_revision=approval_revision+1 WHERE contract_id=v_new;
    UPDATE app.contract SET status='ON_APPROVAL' WHERE contract_id=v_new;
    UPDATE app.contract SET status='APPROVED' WHERE contract_id=v_new;
    INSERT INTO app.contract_party_snapshot(snapshot_id,contract_id,party_role,snapshot_data,captured_at)
    VALUES(gen_random_uuid(),v_new,'CUSTOMER',jsonb_build_object('organizationId',NULL,'subjectType','LEGAL_ENTITY','countryCode','RU','registrationKey','fixture-customer','inn','1234567890','legalName','Fixture customer','legalAddress','Fixture address'),now()),
          (gen_random_uuid(),v_new,'EXECUTOR',jsonb_build_object('organizationId',v_owner,'subjectType','LEGAL_ENTITY','countryCode','RU','registrationKey','fixture-executor','inn','2345678901','legalName','Fixture executor','legalAddress','Fixture address'),now());
    INSERT INTO app.contract_signing_operation(operation_id,contract_id,contract_version,conclusion_date,customer_registration_key,proposed_numbers,reservation_fingerprint,state)
    SELECT v_empty_op,contract_id,contract_version,conclusion_date,'fixture-customer','[]'::jsonb,'fixture-empty','PREPARING' FROM app.contract WHERE contract_id=v_new;
    UPDATE app.contract SET status='SIGNED',signed_at=now() WHERE contract_id=v_new;
    UPDATE app.contract_signing_operation SET state='COMMITTED' WHERE operation_id=v_empty_op;
    UPDATE app.contract SET proposed_external_numbers=v_numbers WHERE contract_id=v_concluded;
    BEGIN
        UPDATE app.contract SET status='SIGNED',signed_at=now(),proposed_external_numbers='[]' WHERE contract_id=v_concluded;
        RAISE EXCEPTION 'Signed with unreserved numbers';
    EXCEPTION WHEN check_violation THEN NULL; END;
    SELECT contract_version INTO v_version FROM app.contract WHERE contract_id=v_concluded;
    INSERT INTO app.contract_party_snapshot(snapshot_id,contract_id,party_role,snapshot_data,captured_at)
    VALUES(gen_random_uuid(),v_concluded,'CUSTOMER',jsonb_build_object('organizationId',NULL,'subjectType','LEGAL_ENTITY','countryCode','RU','registrationKey','fixture-customer','inn','1234567890','legalName','Fixture customer','legalAddress','Fixture address'),now()),
          (gen_random_uuid(),v_concluded,'EXECUTOR',jsonb_build_object('organizationId',v_owner,'subjectType','LEGAL_ENTITY','countryCode','RU','registrationKey','fixture-executor','inn','2345678901','legalName','Fixture executor','legalAddress','Fixture address'),now());
    INSERT INTO app.contract_signing_operation(operation_id,contract_id,contract_version,conclusion_date,customer_registration_key,proposed_numbers,reservation_fingerprint,state)
    VALUES(v_op,v_concluded,v_version,current_date,'fixture-customer',v_numbers,'fixture-numbers','PREPARING');
    UPDATE app.contract_signing_operation SET state='RESERVED' WHERE operation_id=v_op;
    UPDATE app.contract SET status='SIGNED',signed_at=now(),proposed_external_numbers='[]' WHERE contract_id=v_concluded;
    UPDATE app.contract_signing_operation SET state='COMMITTED' WHERE operation_id=v_op;
    SET CONSTRAINTS ALL IMMEDIATE;
    IF (SELECT count(*) FROM app.contract WHERE contract_id IN (v_new,v_concluded) AND status='SIGNED')<>2 THEN
        RAISE EXCEPTION 'Approved transitions did not succeed';
    END IF;
END;
$test$;
ROLLBACK;
