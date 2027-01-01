"""Structural and collision checks against current service DDL; no production data."""
import uuid
import psycopg

def u(): return uuid.uuid4()
def reject(conn, statement, args, codes):
    try:
        with conn.transaction():
            conn.execute(statement,args)
    except psycopg.Error as exc:
        if exc.sqlstate not in codes: raise
    else: raise AssertionError("Unexpected acceptance: "+statement)

with psycopg.connect(dbname="b2b_counterparty") as db:
    with db.transaction(force_rollback=True):
        a,b,owner,c1,c2=u(),u(),u(),u(),u()
        for card,contact in [(a,c1),(b,c2)]:
            db.execute("INSERT INTO app.local_counterparty(counterparty_id,owner_organization_id,local_name,country_code) VALUES(%s,%s,'Fixture','RU')",(card,owner))
            db.execute("INSERT INTO app.contact_person(contact_person_id,counterparty_id,full_name) VALUES(%s,%s,'Fixture')",(contact,card))
        q="INSERT INTO app.admin_candidate(counterparty_id,contact_person_id,updated_by) VALUES(%s,%s,%s)"
        reject(db,q,(a,c2,owner),{"23503"})
        db.execute(q,(a,c1,owner))
        reject(db,"UPDATE app.contact_person SET counterparty_id=%s WHERE contact_person_id=%s",(a,c2),{"23514"})
        reject(db,"DELETE FROM app.contact_person WHERE contact_person_id=%s",(c1,),{"23503","23001"})
print("PASS: current Counterparty candidate card ownership and retention")

with psycopg.connect(dbname="b2b_tenant_lifecycle") as db:
    with db.transaction(force_rollback=True):
        t,org,owner,card,cand,i1,i2=u(),u(),u(),u(),u(),u(),u()
        db.execute("INSERT INTO tenant_catalog.tenant(tenant_id,organization_id,tenant_type,tenant_state) VALUES(%s,%s,'CLIENT','CREATING')",(t,org))
        db.execute("INSERT INTO tenant_catalog.target_state(tenant_id) VALUES(%s)",(t,))
        db.execute("INSERT INTO tenant_catalog.pair_gate VALUES(%s,%s,1,1,'OPEN',1)",(t,owner))
        q="INSERT INTO tenant_catalog.change_intent(operation_id,tenant_id,owner_organization_id,expected_card_version,generation,fence,request_hash,state) VALUES(%s,%s,%s,1,1,1,%s,'REQUESTED')"
        db.execute(q,(u(),t,owner,b'a'))
        reject(db,q,(u(),t,owner,b'b'),{"23505"})
        # Independent issuers may compete for one target; one issue per pair generation.
        owner2,card2=u(),u()
        db.execute("INSERT INTO tenant_catalog.pair_gate VALUES(%s,%s,1,1,'OPEN',1)",(t,owner2))
        qi="""INSERT INTO tenant_catalog.invitation(invitation_id,purpose,counterparty_id,message_correlation_id,tenant_id,owner_organization_id,generation,state,duration_days,business_zone,zone_rules_version,sent_at,expires_at,accepted_at,acceptance_operation_id,acceptance_no,target_organization_id,candidate_id,candidate_version,fence,issue_operation_id)
         VALUES(%s,'INITIAL_ADMIN',%s,%s,%s,%s,1,'ACCEPTED',1,'UTC','fixture','2026-01-01T00:00Z','2026-01-02T00:00Z',%s,%s,%s,%s,%s,1,1,%s)"""
        a1,a2,issue1,issue2=u(),u(),u(),u()
        reject(db,qi,(i1,card,u(),t,owner,'2026-01-02T00:00Z',a1,1,org,cand,issue1),{"23514"})
        db.execute(qi,(i1,card,u(),t,owner,'2026-01-01T23:59Z',a1,1,org,cand,issue1))
        # Same acceptance operation across distinct pair; unique issue operation and pair generation checked independently.
        reject(db,qi,(i2,card2,u(),t,owner2,'2026-01-01T01:00Z',a1,2,org,cand,issue2),{"23505"})
        reject(db,qi,(i2,card2,u(),t,owner2,'2026-01-01T01:00Z',a2,2,org,cand,issue1),{"23505"})
        reject(db,qi,(i2,card,u(),t,owner,'2026-01-01T01:00Z',a2,2,org,cand,issue2),{"23505"})
        db.execute(qi,(i2,card2,u(),t,owner2,'2026-01-01T01:00Z',a2,2,org,cand,issue2))
        qr="INSERT INTO tenant_catalog.initial_reservation(operation_id,tenant_id,owner_organization_id,invitation_id,acceptance_no,generation,fence,state) VALUES(%s,%s,%s,%s,%s,1,1,%s)"
        db.execute(qr,(a1,t,owner,i1,1,'RESERVED'))
        reject(db,qr,(a2,t,owner2,i2,2,'RESERVED'),{"23505"})
        reject(db,qr,(a2,t,owner2,i2,1,'CANCELLED_NO_EFFECT'),{"23505"})
        db.execute("UPDATE tenant_catalog.initial_reservation SET state='CANCELLED_NO_EFFECT' WHERE operation_id=%s",(a1,))
        db.execute(qr,(a2,t,owner2,i2,2,'RESERVED'))
        qp="INSERT INTO tenant_catalog.invitation_proof_consumption(proof_id,invitation_id,purpose,operation_id,reservation_operation_id,subject_id,generation,fence,request_digest,consumed_at) VALUES(%s,%s,'INITIAL_ADMIN',%s,%s,%s,1,1,%s,now())"
        db.execute(qp,(u(),i2,a2,a2,u(),'a'*64))
        reject(db,qp,(u(),i2,a2,a2,u(),'a'*64),{"23505"})
print("PASS: current Tenant intent, reservation, expiry, unique acceptance and proof consumption")

with psycopg.connect(dbname="b2b_access_management") as db:
    with db.transaction(force_rollback=True):
        org,t,op1,op2,assignment1,assignment2=u(),u(),u(),u(),u(),u()
        db.execute("INSERT INTO app.initial_administrator_guard VALUES(%s)",(org,))
        q="""INSERT INTO app.initial_administrator_operation(operation_id,organization_id,tenant_id,reservation_id,user_id,affiliation_id,setup_evidence_reference,request_digest,recovery_generation,outcome,expected_audit_event_id)
         VALUES(%s,%s,%s,%s,%s,%s,'fixture',%s,1,'PENDING',%s)"""
        db.execute(q,(op1,org,t,u(),u(),u(),'a'*64,u()))
        reject(db,q,(op2,org,t,u(),u(),u(),'b'*64,u()),{"23505"})
        reject(db,"UPDATE app.initial_administrator_operation SET outcome='COMMITTED',resolved_at=now() WHERE operation_id=%s",(op1,),{"23514"})
        db.execute("INSERT INTO app.role(role_code,role_name) VALUES('FIXTURE','Fixture')")
        for aid in (assignment1,assignment2):
            db.execute("INSERT INTO app.role_assignment(role_assignment_id,organization_id,user_id,role_code,affiliation_id,assigned_by_service_id,state,audit_acknowledged_at) VALUES(%s,%s,%s,'FIXTURE',%s,'fixture','ACTIVE',now())",(aid,org,u(),u()))
        db.execute("UPDATE app.initial_administrator_operation SET outcome='COMMITTED',resolved_at=now(),assignment_id=%s,audit_receipt_id=%s WHERE operation_id=%s",(assignment1,u(),op1))
        db.execute(q,(op2,org,t,u(),u(),u(),'b'*64,u()))
        db.execute("UPDATE app.initial_administrator_operation SET outcome='COMMITTED',resolved_at=now(),assignment_id=%s,audit_receipt_id=%s WHERE operation_id=%s",(assignment2,u(),op2))
        db.execute("INSERT INTO app.initial_administrator_fact VALUES(%s,%s,%s,now())",(org,op1,assignment1))
        reject(db,"INSERT INTO app.initial_administrator_fact VALUES(%s,%s,%s,now())",(org,op2,assignment2),{"23505"})
print("PASS: current Access Management unique pending and initial attribution")

# Service release admission: one active run per service, independent other service,
# sealed snapshot before activation, and explicit terminal evidence.
with psycopg.connect(dbname="b2b_tenant_lifecycle") as db:
    with db.transaction(force_rollback=True):
        for service in ("release-fixture-a","release-fixture-b"):
            db.execute("INSERT INTO tenant_catalog.service_release_gate(service_id,last_fence) VALUES(%s,2)",(service,))
        digest="sha256:"+"a"*64
        q="""INSERT INTO tenant_catalog.service_release_run(release_id,service_id,release_fence,caller_id,artifact_manifest_digest,image_digest,source_commit,areas,state)
             VALUES(%s,%s,%s,'fixture',%s,%s,%s,'[{}]'::jsonb,'DRAINING')"""
        first=u()
        db.execute(q,(first,"release-fixture-a",1,digest,digest,"a"*40))
        reject(db,q,(u(),"release-fixture-a",2,digest,digest,"a"*40),{"23505"})
        db.execute(q,(u(),"release-fixture-b",1,digest,digest,"a"*40))
        reject(db,"UPDATE tenant_catalog.service_release_run SET state='ACTIVATION_AUTHORIZED' WHERE release_id=%s",(first,),{"23514"})
        reject(db,"UPDATE tenant_catalog.service_release_run SET state='ABORTED' WHERE release_id=%s",(first,),{"23514"})
        db.execute("UPDATE tenant_catalog.service_release_run SET state='ABORTED',completed_at=now(),outcome_evidence_digest=%s WHERE release_id=%s",(digest,first))
        db.execute(q,(u(),"release-fixture-a",2,digest,digest,"a"*40))
print("PASS: service release active-run uniqueness and explicit terminal record")
