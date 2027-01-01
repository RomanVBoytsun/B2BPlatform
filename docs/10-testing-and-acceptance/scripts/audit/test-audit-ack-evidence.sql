BEGIN;
DO $$
DECLARE eid uuid:=gen_random_uuid(); rid uuid:=gen_random_uuid(); org uuid:=gen_random_uuid();
 op uuid:=gen_random_uuid(); token uuid:=gen_random_uuid(); obj uuid:=gen_random_uuid(); d text:=repeat('a',64); p jsonb; ack jsonb;
BEGIN
 PERFORM infra.set_local_write_fence('grant:scope',9007199254740993,'OPEN',NULL,NULL);
 p:=jsonb_build_object('eventId',eid,'operationId',op,'objectId',obj,'organizationId',org,'sourceScope','grant:scope','recoveryGeneration',9007199254740993::bigint,'phase','PREPARATION','requestDigest',d);
 ack:=p||jsonb_build_object('producerServiceId','access-management-service','receiptId',rid,'accepted',true,'acceptedAt','2026-12-27T10:00:00.123456Z','payloadDigest',d);
 INSERT INTO infra.outbox_event(event_id,event_type,schema_version,occurred_at,producer_service_id,organization_id,service_scope,source_recovery_generation,payload_digest,aggregate_type,aggregate_id,aggregate_version,operation_id,correlation_id,payload)
 VALUES(eid,'audit.event-submission.v1',1,now(),'access-management-service',org,'grant:scope',9007199254740993,d,'ClientGrant',obj,1,op,gen_random_uuid(),p);
 IF infra.confirmed_audit_ack(eid,op,'access-management-service',rid) THEN RAISE EXCEPTION 'ACK without durable delivery'; END IF;
 INSERT INTO infra.outbox_delivery(event_id,recipient_service_id,recipient_storage_scope,recipient_recovery_generation) VALUES(eid,'independent-audit-service','audit',1);
 UPDATE infra.outbox_event SET routing_state='RESOLVED' WHERE event_id=eid;
 UPDATE infra.outbox_delivery SET delivery_status='CLAIMED',claim_token=token,claim_source_generation=9007199254740993,claimed_by='test',claim_until=now()+interval '10 minutes',attempt_count=1 WHERE event_id=eid;
 BEGIN
  PERFORM infra.complete_delivery(eid,'independent-audit-service','audit',token,9007199254740993,1,ack||jsonb_build_object('operationId',gen_random_uuid()));
  RAISE EXCEPTION 'Mismatched AuditReceipt accepted';
 EXCEPTION WHEN check_violation THEN NULL;
 END;
 IF NOT infra.complete_delivery(eid,'independent-audit-service','audit',token,9007199254740993,1,ack) THEN RAISE EXCEPTION 'Completion failed'; END IF;
 IF NOT infra.confirmed_audit_ack(eid,op,'access-management-service',rid) OR infra.confirmed_audit_ack(eid,op,'access-management-service',gen_random_uuid()) THEN RAISE EXCEPTION 'Incorrect ACK binding'; END IF;
 BEGIN
  UPDATE infra.outbox_delivery SET delivery_status='PENDING',delivered_at=NULL,receipt=NULL WHERE event_id=eid;
  RAISE EXCEPTION 'Durable AuditReceipt overwritten';
 EXCEPTION WHEN check_violation THEN NULL;
 END;
END $$;
ROLLBACK;
