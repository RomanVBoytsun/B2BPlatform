"""Current models: same CC-01..06 invariants as the former proposals."""
import uuid
import psycopg

def u(): return uuid.uuid4()
def setup(db, sql, args=()):
    with psycopg.connect(dbname=db) as c: c.execute(sql,args)
def race(db,q1,a1,q2,a2,commit_first,conflict=True):
    with psycopg.connect(dbname=db) as a, psycopg.connect(dbname=db) as b:
        a.execute(q1,a1)
        b.execute("SET LOCAL lock_timeout='300ms'")
        try: b.execute(q2,a2)
        except psycopg.errors.LockNotAvailable: b.rollback()
        else: raise AssertionError("Expected concurrent blocking")
        if commit_first: a.commit()
        else: a.rollback()
        try:
            b.execute(q2,a2)
            b.commit()
        except psycopg.errors.UniqueViolation:
            b.rollback()
            if not conflict: raise
        else:
            if conflict: raise AssertionError("Expected unique conflict")
t,org,cand=u(),u(),u()
db="b2b_tenant_lifecycle"
setup(db,"INSERT INTO tenant_catalog.tenant(tenant_id,organization_id,tenant_type,tenant_state) VALUES(%s,%s,'CLIENT','CREATING')",(t,org))
setup(db,"INSERT INTO tenant_catalog.target_state(tenant_id) VALUES(%s)",(t,))
# Each competing initial invitation belongs to an independent issuer pair.
owners, cards, invs, ops = ([u() for _ in range(6)] for _ in range(4))
for owner in owners:
    setup(db,"INSERT INTO tenant_catalog.pair_gate VALUES(%s,%s,1,1,'OPEN',1)",(t,owner))
iq="""INSERT INTO tenant_catalog.invitation(invitation_id,purpose,counterparty_id,message_correlation_id,tenant_id,owner_organization_id,generation,state,duration_days,business_zone,zone_rules_version,sent_at,expires_at,accepted_at,acceptance_operation_id,acceptance_no,target_organization_id,candidate_id,candidate_version,fence,issue_operation_id)
VALUES(%s,'INITIAL_ADMIN',%s,%s,%s,%s,1,'ACCEPTED',1,'UTC','fixture','2026-01-01T00:00Z','2026-01-02T00:00Z','2026-01-01T01:00Z',%s,%s,%s,%s,1,1,%s)"""
for idx in range(4):
    setup(db,iq,(invs[idx],cards[idx],u(),t,owners[idx],ops[idx],idx+1,org,cand,u()))
q="INSERT INTO tenant_catalog.initial_reservation(operation_id,tenant_id,owner_organization_id,invitation_id,acceptance_no,generation,fence,state) VALUES(%s,%s,%s,%s,%s,1,1,'RESERVED')"
race(db,q,(ops[0],t,owners[0],invs[0],1),q,(ops[1],t,owners[1],invs[1],2),True)
setup(db,"UPDATE tenant_catalog.initial_reservation SET state='CANCELLED_NO_EFFECT' WHERE operation_id=%s",(ops[0],))
race(db,q,(ops[1],t,owners[1],invs[1],2),q,(ops[2],t,owners[2],invs[2],3),False,False)
q="INSERT INTO tenant_catalog.change_intent(operation_id,tenant_id,owner_organization_id,expected_card_version,generation,fence,request_hash,state) VALUES(%s,%s,%s,1,1,1,%s,'REQUESTED')"
race(db,q,(u(),t,owners[0],b'a'),q,(u(),t,owners[0],b'b'),True)
q="SELECT tenant_id FROM tenant_catalog.target_state WHERE tenant_id=%s FOR UPDATE"
race(db,q,(t,),q,(t,),True,False)
op=u()
# Distinct issue IDs and pairs isolate the acceptance-operation uniqueness race.
race(db,iq,(u(),cards[4],u(),t,owners[4],op,10,org,cand,u()),iq,(u(),cards[5],u(),t,owners[5],op,11,org,cand,u()),True)
db="b2b_access_management"
setup(db,"INSERT INTO app.initial_administrator_guard VALUES(%s)",(org,))
q="""INSERT INTO app.initial_administrator_operation(operation_id,organization_id,tenant_id,reservation_id,user_id,affiliation_id,setup_evidence_reference,request_digest,recovery_generation,outcome,expected_audit_event_id)
VALUES(%s,%s,%s,%s,%s,%s,'fixture',%s,1,'PENDING',%s)"""
race(db,q,(u(),org,t,u(),u(),u(),'a'*64,u()),q,(u(),org,t,u(),u(),u(),'b'*64,u()),True)
print("PASS: current reservation commit/rollback, pair lock, intent, invitation consumption and initial assignment concurrency (CC-01..06)")
