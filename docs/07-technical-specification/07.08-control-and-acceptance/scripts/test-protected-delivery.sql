-- v1.0.4 protected procedures and Runtime permission regression, no persistent fixture.
BEGIN;
CREATE ROLE b2b_fixture_delivery_runtime NOLOGIN;
SELECT infra.configure_delivery_runtime('b2b_fixture_delivery_runtime');
SELECT infra.set_local_write_fence('fixture-scope',7,'CLOSED',NULL,NULL);
INSERT INTO infra.outbox_event(event_id,event_type,schema_version,occurred_at,producer_service_id,service_scope,source_recovery_generation,payload_digest,aggregate_type,aggregate_id,aggregate_version,operation_id,correlation_id,payload)
VALUES('11111111-1111-4111-8111-111111111111','fixture.v1',1,now(),'source','fixture-scope',7,repeat('a',64),'Fixture',gen_random_uuid(),1,gen_random_uuid(),gen_random_uuid(),'{}');
INSERT INTO infra.outbox_delivery(event_id,recipient_service_id,recipient_storage_scope,recipient_recovery_generation)
VALUES('11111111-1111-4111-8111-111111111111','recipient','target',5);
UPDATE infra.outbox_event SET routing_state='RESOLVED' WHERE event_id='11111111-1111-4111-8111-111111111111';
SET LOCAL ROLE b2b_fixture_delivery_runtime;
DO $$
BEGIN
 IF infra.lock_local_write_fence('fixture-scope',7) OR infra.lock_local_write_fence('absent',7) THEN RAISE EXCEPTION 'Closed or absent gate passed'; END IF;
 IF infra.claim_delivery('11111111-1111-4111-8111-111111111111','recipient','target',7,5,'w',interval '10 minutes') IS NOT NULL THEN RAISE EXCEPTION 'Claim through closed fence'; END IF;
 BEGIN UPDATE infra.outbox_delivery SET last_error_code='bypass'; RAISE EXCEPTION 'Direct update allowed'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
 BEGIN PERFORM infra.set_local_write_fence('fixture-scope',7,'OPEN',NULL,NULL); RAISE EXCEPTION 'Runtime opened gate'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;
SELECT infra.set_local_write_fence('fixture-scope',7,'OPEN',NULL,NULL);
SET LOCAL ROLE b2b_fixture_delivery_runtime;
DO $$
DECLARE e uuid:='11111111-1111-4111-8111-111111111111'; t uuid; t2 uuid;
BEGIN
 IF infra.lock_local_write_fence('fixture-scope',6) THEN RAISE EXCEPTION 'Wrong generation passed'; END IF;
 t:=infra.claim_delivery(e,'recipient','target',7,5,'w1',interval '10 minutes');
 IF t IS NULL OR infra.claim_delivery(e,'recipient','target',7,5,'w2',interval '10 minutes') IS NOT NULL THEN RAISE EXCEPTION 'Invalid claim arbitration'; END IF;
 IF infra.retry_delivery(e,'recipient','target',gen_random_uuid(),7,5,now(),'timeout') THEN RAISE EXCEPTION 'Stale token retried'; END IF;
 IF NOT infra.retry_delivery(e,'recipient','target',t,7,5,now(),'timeout') THEN RAISE EXCEPTION 'Retry refused'; END IF;
 t2:=infra.claim_delivery(e,'recipient','target',7,5,'w2',interval '10 minutes');
 IF t2 IS NULL OR t2=t THEN RAISE EXCEPTION 'New claim missing'; END IF;
 IF infra.quarantine_delivery(e,'recipient','target',t,7,5,'bad') THEN RAISE EXCEPTION 'Stale quarantine'; END IF;
 IF NOT infra.quarantine_delivery(e,'recipient','target',t2,7,5,'bad') THEN RAISE EXCEPTION 'Quarantine refused'; END IF;
 BEGIN PERFORM infra.requeue_delivery(e,'recipient','target',7,5,2,'unverified'); RAISE EXCEPTION 'Runtime requeue allowed'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;
DO $$
BEGIN
 IF NOT infra.requeue_delivery('11111111-1111-4111-8111-111111111111','recipient','target',7,5,2,'verified repair') THEN RAISE EXCEPTION 'Verified owner requeue refused'; END IF;
 IF infra.requeue_delivery('11111111-1111-4111-8111-111111111111','recipient','target',7,5,2,'repeat') THEN RAISE EXCEPTION 'Double requeue'; END IF;
END $$;
ROLLBACK;
