"""Local concurrency tests; disposable CI databases only."""
import pathlib
import time
from concurrent.futures import ThreadPoolExecutor
import psycopg
from psycopg import sql

ROOT = pathlib.Path(__file__).resolve().parents[3] / "07-technical-specification/07.03-data-and-storage/scripts"
def u(n):
    return f"00000000-0000-0000-0000-{n:012d}"

def race(db, case, qa, pa, qb, pb, constraint, rollback, final, expected):
    with psycopg.connect(dbname=db) as a, psycopg.connect(dbname=db) as b, psycopg.connect(dbname=db, autocommit=True) as obs:
        for c in (a,b):
            c.execute("SET statement_timeout = '15s'")
        a.execute(qa, pa)
        def second():
            try:
                b.execute(qb, pb)
                b.commit()
                return None
            except psycopg.Error as exc:
                b.rollback()
                return (exc.sqlstate, exc.diag.constraint_name)
        with ThreadPoolExecutor(max_workers=1) as pool:
            future = pool.submit(second)
            try:
                deadline = time.monotonic()+5
                while time.monotonic()<deadline:
                    if a.info.backend_pid in obs.execute("SELECT pg_blocking_pids(%s)", (b.info.backend_pid,)).fetchone()[0]:
                        break
                    if future.done():
                        raise AssertionError(case+": no blocking observed")
                    time.sleep(.02)
                else:
                    raise AssertionError(case+": blocking deadline")
                if rollback:
                    a.rollback()
                else:
                    a.commit()
                actual = future.result(timeout=17)
                assert actual == (("23505",constraint) if constraint else None), (case,actual)
                assert obs.execute(final).fetchall() == expected, case+": final state mismatch"
                print("PASS",case,"blocking observed; final state verified",flush=True)
            finally:
                a.rollback()

def execute(db, query, args=()):
    with psycopg.connect(dbname=db) as c:
        c.execute(query,args)

def cases(db, name):
    if name=="coordination":
        execute(db,"INSERT INTO initial_administration_proposal.target_state(tenant_id) VALUES (%s)",(u(1),))
        execute(db,"INSERT INTO initial_administration_proposal.pair_gate VALUES (%s,%s,1,1,'OPEN',1)",(u(1),u(2)))
        q="INSERT INTO initial_administration_proposal.initial_reservation VALUES (%s,%s,%s,%s,%s,1,1,'RESERVED')"
        a=(u(3),u(1),u(2),u(4),1)
        b=(u(5),u(1),u(2),u(6),2)
        final="SELECT operation_id::text FROM initial_administration_proposal.initial_reservation"
        race(db,"CC-01",q,a,q,b,"one_live_reservation",False,final,[(u(3),)])
        execute(db,"DELETE FROM initial_administration_proposal.initial_reservation")
        race(db,"CC-02",q,a,q,b,None,True,final,[(u(5),)])
        q="INSERT INTO initial_administration_proposal.change_intent(operation_id,tenant_id,owner_organization_id,expected_card_version,generation,fence,request_hash,state) VALUES (%s,%s,%s,1,1,1,%s,'REQUESTED')"
        race(db,"CC-03",q,(u(7),u(1),u(2),b'a'),q,(u(8),u(1),u(2),b'b'),"one_open_intent",False,"SELECT operation_id::text FROM initial_administration_proposal.change_intent",[(u(7),)])
        q="SELECT tenant_id FROM initial_administration_proposal.target_state WHERE tenant_id=%s FOR UPDATE"
        race(db,"CC-06",q,(u(1),),q,(u(1),),None,False,"SELECT tenant_id::text FROM initial_administration_proposal.target_state",[(u(1),)])
    elif name=="assignment":
        execute(db,"INSERT INTO initial_administrator_assignment_proposal.target_guard VALUES (%s)",(u(1),))
        q="INSERT INTO initial_administrator_assignment_proposal.assignment_operation(operation_id,organization_id,reservation_id,state,request_hash,audit_event_id) VALUES (%s,%s,%s,'PENDING_AUDIT',%s,%s)"
        race(db,"CC-04",q,(u(2),u(1),u(3),b'a',u(4)),q,(u(5),u(1),u(6),b'b',u(7)),"one_live_initial_operation",False,"SELECT operation_id::text FROM initial_administrator_assignment_proposal.assignment_operation",[(u(2),)])
    else:
        q="""INSERT INTO administration_invitation_proposal.invitation(invitation_id,tenant_id,owner_organization_id,generation,state,duration_days,business_zone,zone_rules_version,sent_at,expires_at,accepted_at,acceptance_operation_id,acceptance_no)
        VALUES (%s,%s,%s,1,'ACCEPTED',1,'UTC','fixture','2026-01-01T00:00:00Z','2026-01-02T00:00:00Z','2026-01-01T12:00:00Z',%s,%s)"""
        race(db,"CC-05",q,(u(1),u(2),u(3),u(4),1),q,(u(5),u(2),u(3),u(4),2),"invitation_acceptance_operation_id_key",False,"SELECT invitation_id::text FROM administration_invitation_proposal.invitation",[(u(1),)])

with psycopg.connect(dbname="postgres",autocommit=True) as admin:
    for name, filename in (("coordination","proposal/initial-administration-coordination-proposal.sql"),("assignment","proposal/initial-administrator-assignment-proposal.sql"),("invitation","proposal/administration-invitation-proposal.sql")):
        db="b2b_onboarding_cc_"+name
        admin.execute(sql.SQL("CREATE DATABASE {}").format(sql.Identifier(db)))
        try:
            with psycopg.connect(dbname=db,autocommit=True) as c:
                if name=="assignment":
                    for dep in ("historical/shared-infrastructure-v1.0.2.sql","baseline/access-management-draft.sql"):
                        c.execute((ROOT/dep).read_text(),prepare=False)
                raw=(ROOT/filename).read_text().rstrip()
                assert raw.endswith("ROLLBACK;")
                c.execute(raw.removesuffix("ROLLBACK;")+"COMMIT;",prepare=False)
            cases(db,name)
        finally:
            admin.execute(sql.SQL("DROP DATABASE {}").format(sql.Identifier(db)))
