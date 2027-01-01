-- Local state-transition regression; fixtures are not functional/integration evidence.
BEGIN;
DO $$
DECLARE
    gid uuid:=gen_random_uuid();
    grantor uuid:=gen_random_uuid();
    client uuid:=gen_random_uuid();
    period_id uuid:=gen_random_uuid();
    permit_id uuid:=gen_random_uuid();
    rev_id uuid:=gen_random_uuid();
    actor uuid:=gen_random_uuid();
    receipt uuid:=gen_random_uuid();
    direct_id uuid:=gen_random_uuid();
    gid_no_ack uuid:=gen_random_uuid();
    client_no_ack uuid:=gen_random_uuid();
    rev_no_ack uuid:=gen_random_uuid();
BEGIN
    INSERT INTO app.eligibility_basis_guard VALUES ('PARTICIPATION',period_id,1);
    INSERT INTO app.eligibility_basis
      (basis_type,basis_id,generation,organization_id,owner_service_id,subject_scope,version,state,recovery_generation,evidence_reference,last_operation_id)
    VALUES ('PARTICIPATION',period_id,1,grantor,'fixture','{}',1,'OPEN',1,'fixture',gen_random_uuid());
    INSERT INTO app.client_grant
      (client_grant_id,executor_organization_id,client_organization_id,contract_basis_id,participation_id,participation_generation,state,granted_by_user_id,audit_acknowledged_at)
    VALUES (gid,grantor,client,gen_random_uuid(),period_id,1,'ACTIVE',actor,now());
    INSERT INTO app.operation_permit
      (operation_id,client_grant_id,access_version,caller_service_id,operation_kind,resource_scope,participation_id,participation_generation,recovery_generation,request_digest,state)
    VALUES (permit_id,gid,1,'fixture','READ','scope',period_id,1,1,repeat('a',64),'ACQUIRED');
    INSERT INTO app.participation_operation_permit
      (operation_id,participation_id,participation_generation,owner_organization_id,joining_organization_id,caller_service_id,resource_scope,operation_kind,recovery_generation,request_digest,state)
    VALUES (direct_id,period_id,1,client,grantor,'communication-service','scope','READ',1,repeat('c',64),'ACQUIRED');
    BEGIN
        UPDATE app.client_grant SET state='REVOKING',access_version=2,version=2,revocation_started_at=now() WHERE client_grant_id=gid;
        RAISE EXCEPTION 'premature version increment accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        UPDATE app.client_grant SET state='REVOKED',access_version=2,version=2,revocation_started_at=now(),revocation_audit_acknowledged_at=now(),revoked_at=now() WHERE client_grant_id=gid;
        RAISE EXCEPTION 'skipped REVOKING accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    UPDATE app.client_grant SET state='REVOKING',version=2,revocation_started_at=now() WHERE client_grant_id=gid;
    INSERT INTO app.client_grant_revocation_context
      (operation_id,client_grant_id,executor_organization_id,client_organization_id,actor_reference,access_version,recovery_generation,request_digest,expected_audit_event_id)
    VALUES (rev_id,gid,grantor,client,'fixture',1,1,repeat('b',64),gen_random_uuid());
    SET CONSTRAINTS ALL IMMEDIATE;
    BEGIN
        INSERT INTO app.operation_permit
          (operation_id,client_grant_id,access_version,caller_service_id,operation_kind,resource_scope,participation_id,participation_generation,recovery_generation,request_digest,state)
        VALUES (gen_random_uuid(),gid,1,'fixture','READ','scope',period_id,1,1,repeat('a',64),'ACQUIRED');
        RAISE EXCEPTION 'new permit during REVOKING accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    UPDATE app.client_grant_revocation_context SET audit_receipt_id=receipt WHERE operation_id=rev_id;
    BEGIN
        UPDATE app.client_grant SET state='REVOKED',version=3,access_version=2,revocation_audit_acknowledged_at=now(),revoked_at=now() WHERE client_grant_id=gid;
        RAISE EXCEPTION 'revoked while permit acquired';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    UPDATE app.operation_permit SET reconciliation_state='PENDING' WHERE operation_id=permit_id;
    BEGIN
        UPDATE app.operation_permit SET state='RELEASED',released_at=now() WHERE operation_id=permit_id;
        RAISE EXCEPTION 'unknown outcome released';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        UPDATE app.operation_permit SET state='RELEASED',released_at=now(),reconciliation_state='CONFIRMED_COMPLETED',reconciled_at=now(),reconciliation_evidence_id='fixture' WHERE operation_id=permit_id;
        RAISE EXCEPTION 'release without verified evidence accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    INSERT INTO app.permit_reconciliation_evidence
      (operation_id,grant_id,access_version,caller_service_id,resource_scope,recovery_generation,outcome,evidence_id)
    VALUES (permit_id,gid,1,'fixture','scope',1,'CONFIRMED_COMPLETED','fixture');
    UPDATE app.operation_permit SET state='RELEASED',released_at=now(),reconciliation_state='CONFIRMED_COMPLETED',reconciled_at=now(),reconciliation_evidence_id='fixture' WHERE operation_id=permit_id;
    BEGIN
        UPDATE app.operation_permit SET state='ACQUIRED',released_at=NULL,reconciliation_state='NOT_REQUIRED',reconciled_at=NULL,reconciliation_evidence_id=NULL WHERE operation_id=permit_id;
        RAISE EXCEPTION 'released permit reopened';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    UPDATE app.client_grant SET state='REVOKED',version=3,access_version=2,revocation_audit_acknowledged_at=now(),revoked_at=now() WHERE client_grant_id=gid;
    BEGIN
        UPDATE app.client_grant SET state='ACTIVE',version=4,revocation_started_at=NULL,revocation_audit_acknowledged_at=NULL,revoked_at=NULL WHERE client_grant_id=gid;
        RAISE EXCEPTION 'revoked Grant reopened';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    SET CONSTRAINTS ALL DEFERRED;
    INSERT INTO app.client_grant
      (client_grant_id,executor_organization_id,client_organization_id,contract_basis_id,participation_id,participation_generation,state,granted_by_user_id,audit_acknowledged_at)
    VALUES (gid_no_ack,grantor,client_no_ack,gen_random_uuid(),period_id,1,'ACTIVE',actor,now());
    UPDATE app.client_grant SET state='REVOKING',version=2,revocation_started_at=now() WHERE client_grant_id=gid_no_ack;
    INSERT INTO app.client_grant_revocation_context
      (operation_id,client_grant_id,executor_organization_id,client_organization_id,actor_reference,access_version,recovery_generation,request_digest,expected_audit_event_id)
    VALUES (rev_no_ack,gid_no_ack,grantor,client_no_ack,'fixture',1,1,repeat('d',64),gen_random_uuid());
    SET CONSTRAINTS ALL IMMEDIATE;
    BEGIN
        UPDATE app.client_grant SET state='REVOKED',version=3,access_version=2,revocation_audit_acknowledged_at=now(),revoked_at=now() WHERE client_grant_id=gid_no_ack;
        RAISE EXCEPTION 'final revocation without receipt accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    UPDATE app.eligibility_basis SET state='CLOSED',closed_at=now(),version=2 WHERE basis_type='PARTICIPATION' AND basis_id=period_id AND generation=1;
    BEGIN
        INSERT INTO app.participation_operation_permit
          (operation_id,participation_id,participation_generation,owner_organization_id,joining_organization_id,caller_service_id,resource_scope,operation_kind,recovery_generation,request_digest,state)
        VALUES (gen_random_uuid(),period_id,1,client,grantor,'communication-service','scope','READ',1,repeat('c',64),'ACQUIRED');
        RAISE EXCEPTION 'direct permit after participation close accepted';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    UPDATE app.participation_operation_permit SET state='RELEASED',released_at=now(),outcome='CONFIRMED_COMPLETED',evidence_id=gen_random_uuid() WHERE operation_id=direct_id;
    IF NOT EXISTS (SELECT 1 FROM app.client_grant WHERE client_grant_id=gid AND state='REVOKED' AND access_version=2) THEN
        RAISE EXCEPTION 'valid terminal transition failed';
    END IF;
END $$;
ROLLBACK;
