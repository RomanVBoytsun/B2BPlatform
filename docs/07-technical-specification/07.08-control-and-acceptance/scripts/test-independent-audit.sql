-- Disposable DB, after shared and audit DDL plus independent-audit-roles.sql.
BEGIN;
DO $$
BEGIN
 IF has_table_privilege('b2b_audit_runtime','app.audit_event','UPDATE,DELETE,TRUNCATE')
  OR has_column_privilege('b2b_audit_runtime','app.audit_event','provenance','INSERT')
  OR has_table_privilege('b2b_audit_legacy_import','infra.inbox_event','INSERT')
  OR has_schema_privilege('b2b_audit_runtime','app','CREATE') THEN
  RAISE EXCEPTION 'Audit role grants too broad';
 END IF;
END $$;
SET LOCAL ROLE b2b_audit_runtime;
DO $$
DECLARE eid uuid:=gen_random_uuid(); rid uuid:=gen_random_uuid(); org uuid:=gen_random_uuid();
 op uuid:=gen_random_uuid(); corr uuid:=gen_random_uuid(); digest text:=repeat('a',64);
BEGIN
 BEGIN
  INSERT INTO app.audit_event(audit_event_id,event_id,producer_service_id,category,action_code,actor_reference,organization_id,object_type,object_id,occurred_at,operation_id,correlation_id,result,source_scope,recovery_generation,details,payload_digest)
  VALUES(rid,eid,'organization-service','ORGANIZATION_LIFECYCLE','ORGANIZATION_REGISTERED','actor',org,'Organization',org,now(),op,corr,'OK','owner:organization',1,'{}',digest);
  SET CONSTRAINTS ALL IMMEDIATE;
  RAISE EXCEPTION 'Orphan CURRENT accepted';
 EXCEPTION WHEN check_violation THEN NULL;
 END;
 SET CONSTRAINTS ALL DEFERRED;
 BEGIN
  INSERT INTO infra.inbox_event(event_id,event_type,schema_version,producer_service_id,source_storage_scope,recipient_storage_scope,source_recovery_generation,recipient_recovery_generation,payload_digest,disposition,receipt_id,processed_at,operation_id,correlation_id)
  VALUES(eid,'audit.event-submission.v1',1,'organization-service','owner:organization','audit',1,1,digest,'APPLIED',rid,now(),op,corr);
  SET CONSTRAINTS ALL IMMEDIATE;
  RAISE EXCEPTION 'Orphan Inbox accepted';
 EXCEPTION WHEN check_violation THEN NULL;
 END;
 SET CONSTRAINTS ALL DEFERRED;
 INSERT INTO app.audit_event(audit_event_id,event_id,producer_service_id,category,action_code,actor_reference,organization_id,object_type,object_id,occurred_at,operation_id,correlation_id,result,source_scope,recovery_generation,details,payload_digest)
 VALUES(rid,eid,'organization-service','ORGANIZATION_LIFECYCLE','ORGANIZATION_REGISTERED','actor',org,'Organization',org,now(),op,corr,'OK','owner:organization',1,'{}',digest);
 BEGIN
  INSERT INTO infra.inbox_event(event_id,event_type,schema_version,producer_service_id,source_storage_scope,recipient_storage_scope,source_recovery_generation,recipient_recovery_generation,payload_digest,disposition,receipt_id,processed_at,operation_id,correlation_id)
  VALUES(eid,'audit.event-submission.v1',1,'organization-service','owner:organization','audit',1,1,repeat('b',64),'APPLIED',rid,now(),op,corr);
  SET CONSTRAINTS ALL IMMEDIATE;
  RAISE EXCEPTION 'Wrong digest accepted';
 EXCEPTION WHEN check_violation THEN NULL;
 END;
 SET CONSTRAINTS ALL DEFERRED;
 INSERT INTO infra.inbox_event(event_id,event_type,schema_version,producer_service_id,source_storage_scope,recipient_storage_scope,source_recovery_generation,recipient_recovery_generation,payload_digest,disposition,receipt_id,processed_at,operation_id,correlation_id)
 VALUES(eid,'audit.event-submission.v1',1,'organization-service','owner:organization','audit',1,1,digest,'APPLIED',rid,now(),op,corr);
 SET CONSTRAINTS ALL IMMEDIATE;
 BEGIN
  UPDATE app.audit_event SET result='CHANGED' WHERE event_id=eid;
  RAISE EXCEPTION 'Runtime mutation accepted';
 EXCEPTION WHEN insufficient_privilege THEN NULL;
 END;
END $$;
RESET ROLE;
-- Trigger protects accidental owner writes too, not malicious DBA.
DO $$
BEGIN
 BEGIN
  DELETE FROM app.audit_event;
  RAISE EXCEPTION 'Mutation accepted';
 EXCEPTION WHEN check_violation THEN NULL;
 END;
END $$;
SET LOCAL ROLE b2b_audit_legacy_import;
INSERT INTO app.audit_event(audit_event_id,event_id,producer_service_id,category,actor_reference,organization_id,object_type,object_id,occurred_at,operation_id,correlation_id,result,provenance)
VALUES(gen_random_uuid(),gen_random_uuid(),'historical','ORGANIZATION_LIFECYCLE','actor',gen_random_uuid(),'Organization',gen_random_uuid(),now(),gen_random_uuid(),gen_random_uuid(),'OK','LEGACY');
RESET ROLE;
ROLLBACK;
