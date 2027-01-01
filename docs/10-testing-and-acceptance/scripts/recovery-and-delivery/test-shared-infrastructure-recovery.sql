BEGIN;
DO $$
DECLARE eid uuid:=gen_random_uuid(); oid uuid:=gen_random_uuid(); op uuid:=gen_random_uuid(); corr uuid:=gen_random_uuid();
 token uuid:=gen_random_uuid(); token2 uuid:=gen_random_uuid(); rid uuid:=gen_random_uuid(); proof uuid:=gen_random_uuid(); preserve uuid:=gen_random_uuid();
 d text:=repeat('a',64); ack jsonb; ack2 jsonb; idem uuid:=gen_random_uuid();
BEGIN
 PERFORM infra.set_local_write_fence('scope1',7,'OPEN',NULL,NULL);
 INSERT INTO infra.outbox_event(event_id,event_type,schema_version,occurred_at,producer_service_id,service_scope,source_recovery_generation,payload_digest,aggregate_type,aggregate_id,aggregate_version,operation_id,correlation_id,payload)
 VALUES(eid,'fixture.v1',1,now(),'source','scope1',7,d,'Fixture',oid,1,op,corr,'{}');
 INSERT INTO infra.outbox_delivery(event_id,recipient_service_id,recipient_storage_scope,recipient_recovery_generation)
 VALUES(eid,'recipient','scope2',5),(eid,'recipient','scope3',5);
 UPDATE infra.outbox_event SET routing_state='RESOLVED' WHERE event_id=eid;
 BEGIN UPDATE infra.outbox_event SET payload='{"changed":true}' WHERE event_id=eid;
  RAISE EXCEPTION 'Mutable event'; EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN INSERT INTO infra.outbox_delivery(event_id,recipient_service_id,recipient_storage_scope,recipient_recovery_generation) VALUES(eid,'extra','scope4',5);
  RAISE EXCEPTION 'Mutable resolved route'; EXCEPTION WHEN check_violation THEN NULL; END;
 UPDATE infra.outbox_delivery SET delivery_status='CLAIMED',claim_token=token,claim_source_generation=7,claimed_by='test',claim_until=now()+interval '5 minutes',attempt_count=1
 WHERE event_id=eid AND recipient_storage_scope='scope2';
 ack:=jsonb_build_object('receiptId',rid,'eventId',eid,'producerService','source','serviceScope','scope1','sourceRecoveryGeneration',7,
  'recipientServiceId','recipient','recipientStorageScope','scope2','recipientRecoveryGeneration',5,'payloadDigest',d,'disposition','APPLIED','processedAt','2026-12-27T10:00:00.000000Z');
 IF infra.complete_delivery(eid,'recipient','scope2',token2,7,5,ack) THEN RAISE EXCEPTION 'Stale token completed'; END IF;
 IF infra.complete_delivery(eid,'recipient','scope2',token,8,5,ack) THEN RAISE EXCEPTION 'Stale generation completed'; END IF;
 BEGIN PERFORM infra.complete_delivery(eid,'recipient','scope2',token,7,5,ack||jsonb_build_object('recipientStorageScope','scope3'));
  RAISE EXCEPTION 'Wrong address accepted'; EXCEPTION WHEN check_violation THEN NULL; END;
 IF NOT infra.complete_delivery(eid,'recipient','scope2',token,7,5,ack) THEN RAISE EXCEPTION 'Exact receipt refused'; END IF;
 IF infra.complete_delivery(eid,'recipient','scope2',token,7,5,ack) THEN RAISE EXCEPTION 'Late claim repeated'; END IF;
 IF NOT EXISTS(SELECT 1 FROM infra.outbox_delivery WHERE event_id=eid AND recipient_storage_scope='scope3' AND delivery_status='PENDING') THEN RAISE EXCEPTION 'Other recipient affected'; END IF;
 BEGIN UPDATE infra.outbox_delivery SET delivery_status='PENDING',receipt=NULL,delivered_at=NULL WHERE event_id=eid AND recipient_storage_scope='scope2';
  RAISE EXCEPTION 'Unproven replay'; EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO infra.delivery_recovery_binding(evidence_id,incident_id,manifest_digest,event_id,recipient_service_id,recipient_storage_scope,payload_digest,producer_service_id,source_storage_scope,source_recovery_generation,dispatch_source_generation,original_recipient_generation,recipient_recovery_generation,decision)
 VALUES(proof,gen_random_uuid(),d,eid,'recipient','scope2',d,'source','scope1',7,8,5,8,'REPLAY_ALLOWED');
 UPDATE infra.outbox_delivery SET delivery_status='PENDING',receipt=NULL,delivered_at=NULL,recipient_recovery_generation=8,recovery_evidence_id=proof
 WHERE event_id=eid AND recipient_storage_scope='scope2';
 IF NOT EXISTS(SELECT 1 FROM infra.outbox_delivery_history WHERE evidence_id=proof AND receipt=ack AND recipient_recovery_generation=5) THEN RAISE EXCEPTION 'Historical receipt lost'; END IF;
 PERFORM infra.set_local_write_fence('scope1',7,'CLOSED',proof,NULL);
 PERFORM infra.set_local_write_fence('scope1',8,'CLOSED',proof,d);
 PERFORM infra.set_local_write_fence('scope1',8,'OPEN',proof,d);
 UPDATE infra.outbox_delivery SET delivery_status='CLAIMED',claim_token=token2,claim_source_generation=8,claimed_by='test',claim_until=now()+interval '5 minutes',attempt_count=2
 WHERE event_id=eid AND recipient_storage_scope='scope2';
 IF infra.complete_delivery(eid,'recipient','scope2',token,7,5,ack) THEN RAISE EXCEPTION 'Old generation completed'; END IF;
 ack2:=ack||jsonb_build_object('receiptId',gen_random_uuid(),'recipientRecoveryGeneration',8);
 IF NOT infra.complete_delivery(eid,'recipient','scope2',token2,8,8,ack2) THEN RAISE EXCEPTION 'Reconciled delivery refused'; END IF;
 -- Source returns to its earlier PENDING state for scope3; surviving recipient proves old effect.
 INSERT INTO infra.delivery_recovery_binding(evidence_id,incident_id,manifest_digest,event_id,recipient_service_id,recipient_storage_scope,payload_digest,producer_service_id,source_storage_scope,source_recovery_generation,dispatch_source_generation,original_recipient_generation,recipient_recovery_generation,decision)
 VALUES(preserve,gen_random_uuid(),d,eid,'recipient','scope3',d,'source','scope1',7,8,5,8,'EFFECT_PRESERVED');
 BEGIN UPDATE infra.outbox_delivery SET delivery_status='DELIVERED',delivered_at=now(),receipt=ack,recipient_recovery_generation=8,recovery_evidence_id=preserve WHERE event_id=eid AND recipient_storage_scope='scope3';
  RAISE EXCEPTION 'Foreign preserved receipt accepted'; EXCEPTION WHEN check_violation THEN NULL; END;
 UPDATE infra.outbox_delivery SET delivery_status='DELIVERED',delivered_at=now(),receipt=ack||jsonb_build_object('recipientStorageScope','scope3','receiptId',gen_random_uuid()),recipient_recovery_generation=8,recovery_evidence_id=preserve WHERE event_id=eid AND recipient_storage_scope='scope3';
 IF NOT EXISTS(SELECT 1 FROM infra.outbox_delivery WHERE event_id=eid AND recipient_storage_scope='scope3' AND delivery_status='DELIVERED' AND receipt->>'recipientRecoveryGeneration'='5' AND attempt_count=0) THEN RAISE EXCEPTION 'Preserved historical receipt not recovered without send'; END IF;
 BEGIN UPDATE infra.outbox_delivery SET recovery_evidence_id=NULL WHERE event_id=eid AND recipient_storage_scope='scope3';
  RAISE EXCEPTION 'Recovery proof removed'; EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO infra.inbox_event(event_id,event_type,schema_version,producer_service_id,source_storage_scope,recipient_storage_scope,source_recovery_generation,recipient_recovery_generation,payload_digest,disposition,receipt_id,processed_at,operation_id,correlation_id)
 VALUES(eid,'fixture.v1',1,'source','scope1','scope2',7,8,d,'APPLIED',rid,now(),op,corr);
 BEGIN UPDATE infra.inbox_event SET disposition='NO_EFFECT' WHERE event_id=eid;
  RAISE EXCEPTION 'Mutable Inbox'; EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO infra.idempotency_record(idempotency_record_id,initiator_type,initiator_id,operation_id,idempotency_key,request_fingerprint,record_status)
 VALUES(idem,'USER','actor','command','key',d,'IN_PROGRESS');
 UPDATE infra.idempotency_record SET record_status='COMPLETED',response_status=200,completed_at=now(),resource_id=oid WHERE idempotency_record_id=idem;
 BEGIN UPDATE infra.idempotency_record SET response_status=201 WHERE idempotency_record_id=idem;
  RAISE EXCEPTION 'Mutable result'; EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN DELETE FROM infra.idempotency_record WHERE idempotency_record_id=idem;
  RAISE EXCEPTION 'Deleted result'; EXCEPTION WHEN check_violation THEN NULL; END;
END $$;
ROLLBACK;
