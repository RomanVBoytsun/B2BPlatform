-- CI regression for the local Contract DDL; service permissions, workflow and snapshots
-- are covered by service-level acceptance cases, not by this isolated data fixture.
BEGIN;
DO $test$
DECLARE
    v_contract_id uuid := '00000000-0000-4000-8000-000000000011';
    owner_org uuid := '00000000-0000-4000-8000-000000000012';
    local_card uuid := '00000000-0000-4000-8000-000000000013';
    previous_version integer;
    signing_op uuid := gen_random_uuid();
    revision integer;
BEGIN
    INSERT INTO app.contract (contract_id, contract_type, owner_organization_id,
        executor_organization_id, customer_counterparty_id, name, subject, internal_number,
        valid_from, status)
    VALUES (v_contract_id, 'TRANSPORT_ORGANIZATION', owner_org, owner_org, local_card,
            'TEST A03', 'terms', 'TEST-03', CURRENT_DATE, 'DRAFT');
    UPDATE app.contract SET conclusion_date=CURRENT_DATE-4 WHERE contract_id=v_contract_id;
    UPDATE app.contract SET status='ON_APPROVAL' WHERE contract_id=v_contract_id;
    SELECT contract_version, approval_revision INTO previous_version, revision
    FROM app.contract WHERE contract_id=v_contract_id;
    UPDATE app.contract SET conclusion_date=CURRENT_DATE-3 WHERE contract_id=v_contract_id;
    IF NOT EXISTS (SELECT 1 FROM app.contract WHERE contract_id=v_contract_id
          AND conclusion_date=CURRENT_DATE-3 AND contract_version=previous_version+1
          AND approval_revision=revision) THEN
        RAISE EXCEPTION 'A-03: editing conclusion date did not preserve approval revision';
    END IF;
    BEGIN
        UPDATE app.contract SET conclusion_date=CURRENT_DATE-2, subject='changed'
        WHERE contract_id=v_contract_id;
        RAISE EXCEPTION 'A-03: frozen subject changed together with legal date';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    UPDATE app.contract SET status='APPROVED' WHERE contract_id=v_contract_id;
    UPDATE app.contract SET conclusion_date=NULL WHERE contract_id=v_contract_id;
    INSERT INTO app.contract_party_snapshot(snapshot_id,contract_id,party_role,snapshot_data,captured_at)
    VALUES(gen_random_uuid(),v_contract_id,'CUSTOMER',jsonb_build_object('organizationId',NULL,'subjectType','LEGAL_ENTITY','countryCode','RU','registrationKey','fixture-customer','inn','1234567890','legalName','Fixture customer','legalAddress','Fixture address'),now()),
          (gen_random_uuid(),v_contract_id,'EXECUTOR',jsonb_build_object('organizationId',owner_org,'subjectType','LEGAL_ENTITY','countryCode','RU','registrationKey','fixture-executor','inn','2345678901','legalName','Fixture executor','legalAddress','Fixture address'),now());
    INSERT INTO app.contract_signing_operation(operation_id,contract_id,contract_version,conclusion_date,customer_registration_key,proposed_numbers,reservation_fingerprint,state)
      SELECT signing_op,contract_id,contract_version,CURRENT_DATE-2,'fixture-customer','[]'::jsonb,'fixture-a03','PREPARING' FROM app.contract WHERE contract_id=v_contract_id;
    BEGIN
        UPDATE app.contract SET status='SIGNED', signed_at=now()
        WHERE contract_id=v_contract_id;
        RAISE EXCEPTION 'A-03: signing without legal conclusion date accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    UPDATE app.contract SET status='SIGNED', conclusion_date=CURRENT_DATE-2,
        signed_at=now() WHERE contract_id=v_contract_id;
    UPDATE app.contract_signing_operation SET state='COMMITTED' WHERE operation_id=signing_op;
    SET CONSTRAINTS ALL IMMEDIATE;
    IF NOT EXISTS (SELECT 1 FROM app.contract WHERE contract_id=v_contract_id
          AND status='SIGNED' AND conclusion_date=CURRENT_DATE-2
          AND signed_at IS NOT NULL AND approval_revision=revision) THEN
        RAISE EXCEPTION 'A-03: sign with supplied conclusion date failed';
    END IF;
    BEGIN
        UPDATE app.contract SET conclusion_date=CURRENT_DATE-1 WHERE contract_id=v_contract_id;
        RAISE EXCEPTION 'A-03: signed legal date changed';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        UPDATE app.contract SET signed_at=signed_at+interval '1 second' WHERE contract_id=v_contract_id;
        RAISE EXCEPTION 'A-03: signed timestamp changed';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    UPDATE app.contract SET status='COMPLETED' WHERE contract_id=v_contract_id;
    BEGIN
        UPDATE app.contract SET conclusion_date=CURRENT_DATE WHERE contract_id=v_contract_id;
        RAISE EXCEPTION 'A-03: completed legal date changed';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
END;
$test$;
ROLLBACK;
