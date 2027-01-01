-- Local PostgreSQL regression; no runtime authorization or transport claim.
BEGIN;
DO $$
DECLARE org uuid:=gen_random_uuid(); client uuid:=gen_random_uuid(); u1 uuid:=gen_random_uuid(); u2 uuid:=gen_random_uuid();
 c1 uuid:=gen_random_uuid(); c2 uuid:=gen_random_uuid(); c3 uuid:=gen_random_uuid(); g uuid:=gen_random_uuid();
 m1 uuid:=gen_random_uuid(); m2 uuid:=gen_random_uuid(); m3 uuid:=gen_random_uuid(); m4 uuid:=gen_random_uuid();
 msg uuid:=gen_random_uuid(); n uuid:=gen_random_uuid(); a1 uuid:=gen_random_uuid(); a2 uuid:=gen_random_uuid();
BEGIN
 INSERT INTO app.chat(chat_id,chat_type,owner_organization_id,state) VALUES(c1,'INTERNAL_PERSONAL',org,'ACTIVE'),(c2,'INTERNAL_GROUP',org,'ACTIVE');
 INSERT INTO app.chat(chat_id,chat_type,owner_organization_id,other_organization_id,basis_id,basis_generation,state)
 VALUES(c3,'INTERORGANIZATIONAL_CLIENT',org,client,g,1,'ACTIVE');
 INSERT INTO app.chat_participant(membership_id,chat_id,organization_id,user_id,display_name,membership_state,first_accessible_sequence)
 VALUES(m1,c1,org,u1,'Сотрудник 1','ACTIVE',1),(m2,c1,org,u2,'Сотрудник 2','ACTIVE',1),(m3,c2,org,u1,'Сотрудник 1','ACTIVE',1),(m4,c2,org,u2,'Сотрудник 2','ACTIVE',1);
 SET CONSTRAINTS ALL IMMEDIATE; SET CONSTRAINTS ALL DEFERRED;
 BEGIN
  INSERT INTO app.chat_participant(membership_id,chat_id,organization_id,user_id,display_name,membership_state,first_accessible_sequence)
  VALUES(gen_random_uuid(),c1,org,gen_random_uuid(),'Сотрудник 3','ACTIVE',1);
  RAISE EXCEPTION 'third personal member accepted';
 EXCEPTION WHEN OTHERS THEN
  IF SQLERRM='third personal member accepted' THEN RAISE; END IF;
 END;
 BEGIN
  UPDATE app.chat SET basis_generation=2 WHERE chat_id=c3;
  RAISE EXCEPTION 'chat scope changed';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  DELETE FROM app.chat_participant WHERE membership_id=m4;
  RAISE EXCEPTION 'membership deleted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO app.chat_message(message_id,chat_id,sender_membership_id,sender_user_id,sender_organization_id,sender_display_name,message_sequence,text_body)
 VALUES(msg,c1,m1,u1,org,'Сотрудник 1',1,'test');
 BEGIN
  UPDATE app.chat_message SET sender_display_name='Подмена' WHERE message_id=msg;
  RAISE EXCEPTION 'sender name mutated';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  UPDATE app.chat_message SET text_body='changed' WHERE message_id=msg;
  RAISE EXCEPTION 'message mutated';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  INSERT INTO app.notification(notification_id,owner_organization_id,recipient_organization_id,recipient_user_id,source_service_id,subject_change_id,source_event_id,category,source_reference,basis_kind,membership_id,importance,relevance,occurred_at,delivery_state)
  VALUES(n,org,org,u2,'communication-service',msg,gen_random_uuid(),'W196','CHAT:'||c1::text,'OWN',m4,'NORMAL','CURRENT',now(),'PENDING');
  RAISE EXCEPTION 'W196 foreign membership accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
 INSERT INTO app.notification(notification_id,owner_organization_id,recipient_organization_id,recipient_user_id,source_service_id,subject_change_id,source_event_id,category,source_reference,basis_kind,membership_id,importance,relevance,occurred_at,delivery_state)
 VALUES(n,org,org,u2,'communication-service',msg,gen_random_uuid(),'W196','CHAT:'||c2::text,'OWN',m2,'NORMAL','CURRENT',now(),'PENDING');
  RAISE EXCEPTION 'W196 foreign source link accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO app.notification(notification_id,owner_organization_id,recipient_organization_id,recipient_user_id,source_service_id,subject_change_id,source_event_id,category,source_reference,basis_kind,membership_id,importance,relevance,occurred_at,delivery_state)
 VALUES(n,org,org,u2,'communication-service',msg,gen_random_uuid(),'W196','CHAT:'||c1::text,'OWN',m2,'NORMAL','CURRENT',now(),'PENDING');
 BEGIN
  UPDATE app.notification SET delivery_state='DELIVERED',retry_allowed=false,delivered_at=now() WHERE notification_id=n;
  SET CONSTRAINTS ALL IMMEDIATE;
  RAISE EXCEPTION 'delivery without attempt accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 SET CONSTRAINTS ALL DEFERRED;
 INSERT INTO app.notification_delivery_attempt(attempt_id,notification_id,attempt_number,outcome) VALUES(a1,n,1,'IN_PROGRESS');
 UPDATE app.notification_delivery_attempt SET outcome='TEMPORARY_FAILURE',finished_at=now(),error_code='TEMPORARY',audit_result_event_id=gen_random_uuid() WHERE attempt_id=a1;
 UPDATE app.notification SET delivery_state='FAILED' WHERE notification_id=n;
 SET CONSTRAINTS ALL IMMEDIATE; SET CONSTRAINTS ALL DEFERRED;
 INSERT INTO app.notification_delivery_attempt(attempt_id,notification_id,attempt_number,outcome,audit_started_event_id) VALUES(a2,n,2,'IN_PROGRESS',gen_random_uuid());
 UPDATE app.notification_delivery_attempt SET outcome='DELIVERED',finished_at=now(),audit_result_event_id=gen_random_uuid() WHERE attempt_id=a2;
 UPDATE app.notification SET delivery_state='DELIVERED',retry_allowed=false,delivered_at=now() WHERE notification_id=n;
 UPDATE app.notification SET read_at=now() WHERE notification_id=n;
 SET CONSTRAINTS ALL IMMEDIATE; SET CONSTRAINTS ALL DEFERRED;
 BEGIN
  UPDATE app.notification SET read_at=NULL WHERE notification_id=n;
  RAISE EXCEPTION 'read reverted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  UPDATE app.notification SET delivery_state='FAILED',delivered_at=NULL,read_at=NULL,retry_allowed=true WHERE notification_id=n;
  RAISE EXCEPTION 'delivery reopened';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  UPDATE app.notification_delivery_attempt SET outcome='IN_PROGRESS',finished_at=NULL WHERE attempt_id=a2;
  RAISE EXCEPTION 'attempt reopened';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  INSERT INTO app.notification_delivery_attempt(attempt_id,notification_id,attempt_number,outcome,audit_started_event_id) VALUES(gen_random_uuid(),n,3,'IN_PROGRESS',gen_random_uuid());
  RAISE EXCEPTION 'already delivered retried';
 EXCEPTION WHEN check_violation THEN NULL; END;
 RAISE NOTICE 'PASS: Communication local lifecycle and W196 scope';
END $$;
ROLLBACK;
