-- Local-only regression: immutable signing, document operation contexts and typed completion history.
BEGIN;
DO $$
DECLARE
    cid uuid:=gen_random_uuid();
    cid2 uuid:=gen_random_uuid();
    cid3 uuid:=gen_random_uuid();
    customer_org uuid:=gen_random_uuid();
    launch_id uuid:=gen_random_uuid();
    owner_id uuid:=gen_random_uuid();
    actor uuid:=gen_random_uuid();
    cp uuid:=gen_random_uuid();
    op uuid:=gen_random_uuid();
    op2 uuid:=gen_random_uuid();
    docop uuid:=gen_random_uuid();
    docid uuid:=gen_random_uuid();
    cv int;
    hist_user uuid:=gen_random_uuid();
    hist_system uuid:=gen_random_uuid();
    completion_op uuid:=gen_random_uuid();
BEGIN
    INSERT INTO app.contract(contract_id,contract_type,owner_organization_id,executor_organization_id,customer_counterparty_id,name,subject,valid_from,valid_to,status,creation_mode,internal_number,conclusion_date)
    VALUES (cid,'TRANSPORT_ORGANIZATION',owner_id,owner_id,cp,'test','test',current_date-2,current_date-1,'DRAFT','CONCLUDED','1',current_date),
    (cid2,'TRANSPORT_ORGANIZATION',owner_id,owner_id,cp,'test','test',current_date,NULL,'DRAFT','CONCLUDED','1',current_date);
    INSERT INTO app.contract_party_snapshot(snapshot_id,contract_id,party_role,snapshot_data,captured_at)
    VALUES(gen_random_uuid(),cid,'CUSTOMER',jsonb_build_object('organizationId',NULL,'subjectType','LEGAL_ENTITY','countryCode','RU','registrationKey','fixture-customer','inn','1234567890','legalName','Fixture customer','legalAddress','Fixture address'),now()),
          (gen_random_uuid(),cid,'EXECUTOR',jsonb_build_object('organizationId',owner_id,'subjectType','LEGAL_ENTITY','countryCode','RU','registrationKey','fixture-executor','inn','2345678901','legalName','Fixture executor','legalAddress','Fixture address'),now());
    SELECT contract_version INTO cv FROM app.contract WHERE contract_id=cid;
    INSERT INTO app.contract_signing_operation(operation_id,contract_id,contract_version,conclusion_date,customer_registration_key,proposed_numbers,reservation_fingerprint,state)
    VALUES (op,cid,cv,current_date,'fixture-customer','[]','fixture-empty','PREPARING');
    BEGIN
        UPDATE app.contract_signing_operation SET reservation_fingerprint='different' WHERE operation_id=op;
        RAISE EXCEPTION 'Mutable signing fingerprint accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        UPDATE app.contract_signing_operation SET state='COMMITTED' WHERE operation_id=op;
        RAISE EXCEPTION 'COMMITTED without signed fact accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        UPDATE app.contract_signing_operation SET state='RESERVED' WHERE operation_id=op;
        RAISE EXCEPTION 'Spurious empty reservation accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        UPDATE app.contract SET name='changed' WHERE contract_id=cid;
        RAISE EXCEPTION 'Contract change during signing accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        UPDATE app.contract SET status='SIGNED',signed_at=now() WHERE contract_id=cid;
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'SIGNED without committed intent accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    SET CONSTRAINTS ALL DEFERRED;
    BEGIN
        DELETE FROM app.contract_party_snapshot WHERE contract_id=cid AND party_role='EXECUTOR';
        UPDATE app.contract SET status='SIGNED',signed_at=now() WHERE contract_id=cid;
        UPDATE app.contract_signing_operation SET state='COMMITTED' WHERE operation_id=op;
        SET CONSTRAINTS ALL IMMEDIATE;
        RAISE EXCEPTION 'SIGNED without EXECUTOR snapshot accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
    SET CONSTRAINTS ALL DEFERRED;
    UPDATE app.contract SET status='SIGNED',signed_at=now() WHERE contract_id=cid;
    UPDATE app.contract_signing_operation SET state='COMMITTED' WHERE operation_id=op;
    SET CONSTRAINTS ALL IMMEDIATE;
    BEGIN
        UPDATE app.contract_signing_operation SET state='ABORTED' WHERE operation_id=op;
        RAISE EXCEPTION 'Committed intent aborted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    SET CONSTRAINTS ALL DEFERRED;
    SELECT contract_version INTO cv FROM app.contract WHERE contract_id=cid2;
    INSERT INTO app.contract_signing_operation(operation_id,contract_id,contract_version,conclusion_date,customer_registration_key,proposed_numbers,reservation_fingerprint,state)
    VALUES (op2,cid2,cv,current_date,'fixture-customer','[]','fixture-abort','PREPARING');
    UPDATE app.contract_signing_operation SET state='ABORTED' WHERE operation_id=op2;
    BEGIN
        UPDATE app.contract_signing_operation SET state='PREPARING' WHERE operation_id=op2;
        RAISE EXCEPTION 'Aborted intent reopened';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    INSERT INTO app.contract_document_registration_operation
      (operation_id,contract_id,owner_organization_id,initiated_by_user_id,idempotency_key,request_fingerprint,state)
    VALUES (docop,cid,owner_id,actor,'fixture-key','fixture-body','ACCEPTED');
    BEGIN
        UPDATE app.contract_document_registration_operation SET state='LINK_PENDING',version=2 WHERE operation_id=docop;
        RAISE EXCEPTION 'LINK_PENDING without card accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    UPDATE app.contract_document_registration_operation SET state='LINK_PENDING',document_card_id=docid,version=2 WHERE operation_id=docop;
    BEGIN
        UPDATE app.contract_document_registration_operation SET state='FAILED',document_card_id=NULL,version=3 WHERE operation_id=docop;
        RAISE EXCEPTION 'Created card lost by marking FAILED';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        UPDATE app.contract_document_registration_operation SET state='LINKED',version=3 WHERE operation_id=docop;
        RAISE EXCEPTION 'LINKED without local reference accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    INSERT INTO app.contract_document_reference(contract_document_reference_id,contract_id,document_card_id,linked_by_user_id)
    VALUES (gen_random_uuid(),cid,docid,actor);
    UPDATE app.contract_document_registration_operation SET state='LINKED',version=3 WHERE operation_id=docop;
    BEGIN
        UPDATE app.contract_document_registration_operation SET state='ACCEPTED',document_card_id=NULL,version=4 WHERE operation_id=docop;
        RAISE EXCEPTION 'Linked registration reopened';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    -- Launch binds the exact user-confirmed DRAFT version.
    INSERT INTO app.contract(contract_id,contract_type,owner_organization_id,executor_organization_id,customer_counterparty_id,customer_organization_id,name,subject,valid_from,status,creation_mode)
    VALUES(cid3,'TRANSPORT_ORGANIZATION',owner_id,owner_id,cp,customer_org,'launch','terms',current_date,'DRAFT','NEW');
    SELECT contract_version INTO cv FROM app.contract WHERE contract_id=cid3;
    BEGIN
        INSERT INTO app.contract_approval_cycle(contract_id,approval_revision,launch_operation_id,launch_contract_version,initiated_by_user_id,customer_organization_id,executor_organization_id,phase)
        VALUES(cid3,1,launch_id,cv+1,actor,customer_org,owner_id,'LAUNCH_PENDING');
        RAISE EXCEPTION 'Stale launch version accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
    INSERT INTO app.contract_approval_cycle(contract_id,approval_revision,launch_operation_id,launch_contract_version,initiated_by_user_id,customer_organization_id,executor_organization_id,phase)
    VALUES(cid3,1,launch_id,cv,actor,customer_org,owner_id,'LAUNCH_PENDING');
    BEGIN
        UPDATE app.contract SET subject='after launch' WHERE contract_id=cid3;
        RAISE EXCEPTION 'Pending launch card was changed';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        UPDATE app.contract_approval_cycle SET launch_contract_version=cv+1 WHERE contract_id=cid3 AND approval_revision=1;
        RAISE EXCEPTION 'Launch version was changed';
    EXCEPTION WHEN check_violation THEN NULL; END;
    UPDATE app.contract SET status='ON_APPROVAL' WHERE contract_id=cid3;
    UPDATE app.contract_approval_cycle SET phase='ACTIVE',process_instance_id=gen_random_uuid() WHERE contract_id=cid3 AND approval_revision=1;

    -- Valid user history; user-required commands retain actual actor identity.
    INSERT INTO app.contract_history(history_id,contract_id,change_type,previous_status,new_status,initiated_by_type,initiated_by_user_id,operation_id)
    VALUES (hist_user,cid,'STATUS_CHANGED','DRAFT','SIGNED','USER',actor,op);
    BEGIN
        INSERT INTO app.contract_history(history_id,contract_id,change_type,initiated_by_type,initiated_by_user_id,operation_id)
        VALUES (gen_random_uuid(),cid,'UPDATED','USER',NULL,gen_random_uuid());
        RAISE EXCEPTION 'USER without User ID accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        INSERT INTO app.contract_history(history_id,contract_id,change_type,previous_status,new_status,initiated_by_type,initiated_by_user_id,operation_id)
        VALUES (gen_random_uuid(),cid,'STATUS_CHANGED','SIGNED','COMPLETED','SYSTEM',actor,completion_op);
        RAISE EXCEPTION 'SYSTEM with User ID accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        INSERT INTO app.contract_history(history_id,contract_id,change_type,initiated_by_type,initiated_by_user_id,operation_id)
        VALUES (gen_random_uuid(),cid,'UPDATED','SYSTEM',NULL,gen_random_uuid());
        RAISE EXCEPTION 'SYSTEM without completion transition accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        INSERT INTO app.contract_history(history_id,contract_id,change_type,initiated_by_type,initiated_by_user_id,operation_id)
        VALUES (gen_random_uuid(),cid,'UPDATED','UNKNOWN',actor,gen_random_uuid());
        RAISE EXCEPTION 'Unknown initiator type accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
    UPDATE app.contract SET status='COMPLETED' WHERE contract_id=cid;
    INSERT INTO app.contract_history(history_id,contract_id,change_type,previous_status,new_status,initiated_by_type,initiated_by_user_id,operation_id)
    VALUES (hist_system,cid,'STATUS_CHANGED','SIGNED','COMPLETED','SYSTEM',NULL,completion_op);
    BEGIN
        INSERT INTO app.contract_history(history_id,contract_id,change_type,previous_status,new_status,initiated_by_type,initiated_by_user_id,operation_id)
        VALUES (gen_random_uuid(),cid,'STATUS_CHANGED','SIGNED','COMPLETED','USER',actor,gen_random_uuid());
        RAISE EXCEPTION 'Duplicate completion history accepted';
    EXCEPTION WHEN unique_violation THEN NULL; END;
    BEGIN
        UPDATE app.contract_history SET initiated_by_type='USER',initiated_by_user_id=actor WHERE history_id=hist_system;
        RAISE EXCEPTION 'System history re-attributed to USER';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        UPDATE app.contract SET actual_termination_date=current_date WHERE contract_id=cid;
        RAISE EXCEPTION 'Completed termination date changed';
    EXCEPTION WHEN check_violation THEN NULL; END;
    UPDATE app.contract SET status='CANCELLED' WHERE contract_id=cid2;
    BEGIN
        UPDATE app.contract SET subject='changed after cancellation' WHERE contract_id=cid2;
        RAISE EXCEPTION 'Cancelled contract content changed';
    EXCEPTION WHEN check_violation THEN NULL; END;
    BEGIN
        INSERT INTO app.contract_party_snapshot(snapshot_id,contract_id,party_role,snapshot_data,captured_at)
        VALUES (gen_random_uuid(),cid2,'EXECUTOR',jsonb_build_object('organizationId',owner_id,'subjectType','LEGAL_ENTITY','countryCode','RU','registrationKey','fixture-executor','inn','2345678901','legalName','Fixture executor','legalAddress','Fixture address'),now());
        RAISE EXCEPTION 'Cancelled contract snapshot accepted';
    EXCEPTION WHEN check_violation THEN NULL; END;
END $$;
ROLLBACK;
