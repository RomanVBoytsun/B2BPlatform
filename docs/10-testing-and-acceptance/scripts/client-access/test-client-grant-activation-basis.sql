-- Structural regression fixture; not an integration or concurrency test.
BEGIN;
DO $$
DECLARE
    op uuid := gen_random_uuid();
    grantor uuid := gen_random_uuid();
    client uuid := gen_random_uuid();
    reserved uuid := gen_random_uuid();
    actor uuid := gen_random_uuid();
    contract uuid := gen_random_uuid();
    cp uuid := gen_random_uuid();
    bid uuid;
    first_bid uuid;
    rec record;
BEGIN
    INSERT INTO app.client_grant_pair_admission VALUES (grantor,client);
    INSERT INTO app.client_grant_activation_operation
        (operation_id,reserved_grant_id,executor_organization_id,client_organization_id,client_counterparty_id,contract_basis_id,request_digest,expected_audit_event_id,actor_user_id,recovery_generation,outcome)
    VALUES (op,reserved,grantor,client,cp,contract,repeat('a',64),gen_random_uuid(),actor,1,'PENDING');
    BEGIN
        UPDATE app.client_grant_activation_operation SET basis_bindings_sealed_at=now() WHERE operation_id=op;
        RAISE EXCEPTION 'incomplete seal accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    FOR rec IN SELECT * FROM (VALUES
        ('GRANTOR_PARTICIPATION','PARTICIPATION'),
        ('INITIATOR_ACCOUNT','ACCOUNT'),
        ('INITIATOR_AFFILIATION','AFFILIATION'),
        ('CONTRACT_CONCLUSION','CONTRACT_CONCLUSION'),
        ('GRANTOR_IDENTITY','ORGANIZATION_IDENTITY'),
        ('CLIENT_IDENTITY','ORGANIZATION_IDENTITY'),
        ('COUNTERPARTY_LINK','COUNTERPARTY_LINK'),
        ('CLIENT_TENANT','TENANT_LIFECYCLE'),
        ('CLIENT_SETUP','SETUP_READINESS')
    ) AS v(role,kind) LOOP
        bid := gen_random_uuid();
        IF rec.role='GRANTOR_PARTICIPATION' THEN first_bid:=bid; END IF;
        INSERT INTO app.eligibility_basis_guard VALUES (rec.kind,bid,1);
        INSERT INTO app.eligibility_basis
            (basis_type,basis_id,generation,organization_id,owner_service_id,subject_scope,version,state,recovery_generation,evidence_reference,last_operation_id)
        VALUES (rec.kind,bid,1,grantor,'fixture','{}',1,'OPEN',1,'fixture',gen_random_uuid());
        INSERT INTO app.client_grant_activation_basis
            (operation_id,basis_role,basis_type,basis_id,generation,bound_version,bound_recovery_generation)
        VALUES (op,rec.role,rec.kind,bid,1,1,1);
    END LOOP;
    BEGIN
        UPDATE app.client_grant_activation_basis SET bound_version=2 WHERE operation_id=op AND basis_role='GRANTOR_PARTICIPATION';
        RAISE EXCEPTION 'mutable binding accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        DELETE FROM app.client_grant_activation_basis WHERE operation_id=op AND basis_role='GRANTOR_PARTICIPATION';
        RAISE EXCEPTION 'binding deletion accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    UPDATE app.client_grant_activation_operation SET basis_bindings_sealed_at=now(),participation_id=first_bid,participation_generation=1 WHERE operation_id=op;
    BEGIN
        UPDATE app.client_grant_activation_operation SET basis_bindings_sealed_at=NULL WHERE operation_id=op;
        RAISE EXCEPTION 'seal removal accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    UPDATE app.eligibility_basis SET state='CLOSED',closed_at=now(),version=2 WHERE basis_type='PARTICIPATION' AND basis_id=first_bid AND generation=1;
    UPDATE app.eligibility_basis_guard SET highest_generation=2 WHERE basis_type='PARTICIPATION' AND basis_id=first_bid;
    INSERT INTO app.eligibility_basis
        (basis_type,basis_id,generation,organization_id,owner_service_id,subject_scope,version,state,recovery_generation,evidence_reference,last_operation_id)
    VALUES ('PARTICIPATION',first_bid,2,grantor,'fixture','{}',1,'OPEN',1,'fixture',gen_random_uuid());
    -- Create a fixture Grant solely to satisfy the local FK if the activation guard were bypassed.
    INSERT INTO app.client_grant
        (client_grant_id,executor_organization_id,client_organization_id,contract_basis_id,participation_id,participation_generation,state,granted_by_user_id,audit_acknowledged_at)
    VALUES (reserved,grantor,client,contract,first_bid,1,'ACTIVE',actor,now());
    BEGIN
        UPDATE app.client_grant_activation_operation SET outcome='COMMITTED',committed_grant_id=reserved,audit_receipt_id=gen_random_uuid(),resolved_at=now() WHERE operation_id=op;
        RAISE EXCEPTION 'commit accepted after bound generation closed';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    IF NOT EXISTS (SELECT 1 FROM app.client_grant_activation_operation WHERE operation_id=op AND outcome='PENDING') THEN
        RAISE EXCEPTION 'operation outcome changed unexpectedly';
    END IF;
END $$;
ROLLBACK;
