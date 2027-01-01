BEGIN;
DO $$
DECLARE i uuid:=gen_random_uuid(); other uuid:=gen_random_uuid(); p1 uuid:=gen_random_uuid(); p2 uuid:=gen_random_uuid();
 actor uuid:=gen_random_uuid(); org uuid:=gen_random_uuid(); d text:=repeat('a',64); gate_name text; pl uuid; owner_name text; g bigint;
 ev uuid:=gen_random_uuid();
BEGIN
 INSERT INTO app.recovery_authority(singleton,generation) VALUES(true,10);
 INSERT INTO app.recovery_incident(incident_id,scope_type,target_id,state,version,operator_id,operator_organization_id,correlation_id)
 VALUES(i,'TENANT',org,'CLOSING',1,actor,org,gen_random_uuid()),(other,'PLACEMENT',p1,'CLOSING',1,actor,org,gen_random_uuid());
 INSERT INTO app.recovery_scope_member VALUES(i,p1,'contract-service'),(i,p2,'document-registry-service'),(other,p1,'contract-service');
 INSERT INTO app.recovery_scope_fence(placement_id,generation,incident_id,admission_closed) VALUES(p1,10,i,true),(p2,10,i,true);
 BEGIN UPDATE app.recovery_scope_fence SET incident_id=other WHERE placement_id=p1; RAISE EXCEPTION 'Overlap accepted'; EXCEPTION WHEN check_violation THEN NULL; END;
 FOREACH pl IN ARRAY ARRAY[p1,p2] LOOP
  SELECT owner_service_id INTO owner_name FROM app.recovery_scope_member WHERE incident_id=i AND placement_id=pl;
  INSERT INTO app.recovery_evidence(evidence_id,incident_id,generation,gate,owner_service_id,placement_id,digest,verified_at)
  VALUES(gen_random_uuid(),i,NULL,'ADMISSION_CLOSED',owner_name,pl,d,now()),(gen_random_uuid(),i,NULL,'OLD_WRITERS_FENCED',owner_name,pl,d,now());
 END LOOP;
 UPDATE app.recovery_incident SET state='QUARANTINED',version=2 WHERE incident_id=i;
 BEGIN PERFORM app.allocate_recovery_generation(i,10,2); RAISE EXCEPTION 'Allocated without commit proof'; EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO app.recovery_evidence(evidence_id,incident_id,generation,gate,owner_service_id,placement_id,digest,verified_at)
 VALUES(gen_random_uuid(),i,NULL,'UNKNOWN_COMMITS_RECONCILED','contract-service',p1,d,now()),
 (gen_random_uuid(),i,NULL,'UNKNOWN_COMMITS_RECONCILED','document-registry-service',p2,d,now());
 g:=app.allocate_recovery_generation(i,10,2);
 IF g<>11 OR app.allocate_recovery_generation(i,10,2)<>g OR (SELECT count(*) FROM app.recovery_evidence_generation_binding WHERE incident_id=i)<>6 THEN
  RAISE EXCEPTION 'Wrong allocation or pre-generation binding';
 END IF;
 BEGIN INSERT INTO app.recovery_evidence(evidence_id,incident_id,generation,gate,owner_service_id,placement_id,digest,verified_at)
 VALUES(gen_random_uuid(),i,10,'OWNERS_READY','contract-service',p1,d,now()); RAISE EXCEPTION 'Stale proof'; EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN UPDATE app.recovery_scope_fence SET admission_closed=false WHERE placement_id=p1; RAISE EXCEPTION 'Premature admission'; EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO app.recovery_evidence(evidence_id,incident_id,generation,gate,owner_service_id,placement_id,digest,verified_at)
 VALUES(gen_random_uuid(),i,g,'GENERATION_ALLOCATED','tenant-lifecycle-service',NULL,d,now());
 FOREACH gate_name IN ARRAY ARRAY['RESTORE_ISOLATED','AUDIT_RECONCILED','HISTORY_RECONCILED','OUTBOX_INBOX_RECONCILED','OWNERS_READY','LOCAL_GENERATION_INSTALLED'] LOOP
  FOREACH pl IN ARRAY ARRAY[p1,p2] LOOP
   IF gate_name='OWNERS_READY' AND pl=p2 THEN CONTINUE; END IF;
   SELECT owner_service_id INTO owner_name FROM app.recovery_scope_member WHERE incident_id=i AND placement_id=pl;
   INSERT INTO app.recovery_evidence(evidence_id,incident_id,generation,gate,owner_service_id,placement_id,digest,verified_at)
   VALUES(gen_random_uuid(),i,g,gate_name,owner_name,pl,d,now());
  END LOOP;
 END LOOP;
 IF app.recovery_barrier_complete(i,g) THEN RAISE EXCEPTION 'Incomplete placement coverage accepted'; END IF;
 BEGIN UPDATE app.recovery_incident SET manifest_digest=d,version=4 WHERE incident_id=i; RAISE EXCEPTION 'Incomplete manifest sealed'; EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO app.recovery_evidence VALUES(ev,i,g,'OWNERS_READY','document-registry-service',p2,d,now());
 IF NOT app.recovery_barrier_complete(i,g) THEN RAISE EXCEPTION 'Complete barrier refused'; END IF;
 UPDATE app.recovery_incident SET manifest_digest=d,version=4 WHERE incident_id=i;
 BEGIN INSERT INTO app.recovery_resume_authorization(incident_id,generation,manifest_digest,operator_id,operator_organization_id,authorized_at)
 VALUES(i,g,repeat('b',64),actor,org,now()); RAISE EXCEPTION 'Wrong manifest accepted'; EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO app.recovery_resume_authorization(incident_id,generation,manifest_digest,operator_id,operator_organization_id,authorized_at) VALUES(i,g,d,actor,org,now());
 UPDATE app.recovery_incident SET state='AUTHORIZED',version=5 WHERE incident_id=i;
 UPDATE app.recovery_scope_fence SET admission_closed=false WHERE incident_id=i;
 UPDATE app.recovery_resume_authorization SET resumed_at=now() WHERE incident_id=i;
 UPDATE app.recovery_incident SET state='RESUMED',version=6 WHERE incident_id=i;
 BEGIN UPDATE app.recovery_evidence SET digest=repeat('b',64) WHERE evidence_id=ev; RAISE EXCEPTION 'Mutable proof'; EXCEPTION WHEN check_violation THEN NULL; END;
END $$;
ROLLBACK;
