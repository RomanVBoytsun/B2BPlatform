"""Isolated allocation fixture; no live recovery authorization."""
from pathlib import Path
import uuid
import psycopg
S="recovery_authority_proposal"
u=uuid.uuid4
with psycopg.connect() as c:
    c.execute((Path(__file__).resolve().parents[3]/"07-technical-specification/07.03-data-and-storage/scripts/proposal/recovery-authority-proposal.sql").read_text())
    def allocate(session,g,target):
        return c.execute(f"SELECT {S}.allocate_fixture(%s,%s,%s)",(session,g,target)).fetchone()[0]
    def reject(code,fn):
        try:
            with c.transaction(): fn()
        except psycopg.Error as e: assert e.sqlstate==code,e.sqlstate
        else: raise AssertionError("unexpected success")
    a,t=u(),u()
    assert allocate(a,1,t)==2
    print("RA-01 PASS")
    assert allocate(a,1,t)==2
    print("RA-02 PASS")
    reject("23514",lambda:allocate(a,1,u()))
    reject("23514",lambda:allocate(a,2,t))
    print("RA-03 PASS")
    reject("23514",lambda:allocate(u(),1,t))
    print("RA-04 PASS")
    reject("23505",lambda:allocate(u(),2,t))
    assert c.execute(f"SELECT generation FROM {S}.authority").fetchone()[0]==2
    print("RA-05 PASS")
    def abort(session,g,target):
        return c.execute(f"SELECT {S}.abort_fixture(%s,%s,%s)",(session,g,target)).fetchone()[0]
    reject("23514",lambda:abort(a,2,u()))
    reject("23514",lambda:abort(a,1,t))
    assert abort(a,2,t)=="ABORTED"
    assert abort(a,2,t)=="ABORTED"
    print("RA-07 PASS")
    reject("23514",lambda:c.execute(f"DELETE FROM {S}.recovery_session WHERE session_id=%s",(a,)))
    reject("23514",lambda:c.execute(f"UPDATE {S}.recovery_session SET state='QUARANTINED' WHERE session_id=%s",(a,)))
    print("RA-08 PASS")
    b=u()
    assert allocate(b,2,t)==3
    assert allocate(a,1,t)==2
    assert c.execute(f"SELECT generation FROM {S}.authority").fetchone()[0]==3
    print("RA-06 PASS")
    reject("23514",lambda:c.execute(f"UPDATE {S}.authority SET generation=1"))
    reject("23514",lambda:c.execute(f"UPDATE {S}.authority SET generation=4"))
    reject("23514",lambda:c.execute(f"DELETE FROM {S}.authority"))
    print("RA-WB-01 PASS")
    role="ra_fixture_"+u().hex
    c.execute(f"CREATE ROLE {role} NOLOGIN")
    c.execute(f"GRANT USAGE ON SCHEMA {S} TO {role}")
    for sig in ("allocate_fixture(uuid,bigint,uuid)","abort_fixture(uuid,bigint,uuid)","bind_evidence_fixture(uuid,bigint,uuid,text)"):
        c.execute(f"GRANT EXECUTE ON FUNCTION {S}.{sig} TO {role}")
    def bind(session,g,target,digest):
        return c.execute(f"SELECT {S}.bind_evidence_fixture(%s,%s,%s,%s)",(session,g,target,digest)).fetchone()[0]
    c.execute(f"SET LOCAL ROLE {role}")
    reject("42501",lambda:c.execute(f"UPDATE {S}.authority SET generation=4"))
    reject("42501",lambda:c.execute(f"DELETE FROM {S}.recovery_session"))
    reject("42501",lambda:c.execute(f"INSERT INTO {S}.synthetic_evidence VALUES (%s,3,%s,%s)",(b,t,"a"*64)))
    print("RA-WB-02 PASS")
    assert bind(b,3,t,"a"*64)=="MODEL_BOUND"
    assert bind(b,3,t,"a"*64)=="MODEL_BOUND"
    reject("23514",lambda:bind(b,3,t,"b"*64))
    print("RA-WB-03 PASS")
    reject("23514",lambda:bind(b,2,t,"a"*64))
    reject("23514",lambda:bind(b,3,u(),"a"*64))
    reject("23514",lambda:bind(a,2,t,"a"*64))
    print("RA-WB-04 PASS")
    assert abort(b,3,t)=="ABORTED"
    reject("23514",lambda:bind(b,3,t,"a"*64))
    assert allocate(u(),3,t)==4
    c.execute("RESET ROLE")
    assert c.execute(f"SELECT count(*) FROM {S}.synthetic_evidence").fetchone()[0]==1
    print("RA-WB-05 PASS")
    roles={k:"ra_"+k+"_"+u().hex for k in ("allocate","abort","evidence")}
    signatures={"allocate":"allocate_fixture(uuid,bigint,uuid)","abort":"abort_fixture(uuid,bigint,uuid)","evidence":"bind_evidence_fixture(uuid,bigint,uuid,text)"}
    for k,rr in roles.items():
        c.execute(f"CREATE ROLE {rr} NOLOGIN")
        c.execute(f"GRANT USAGE ON SCHEMA {S} TO {rr}")
        c.execute(f"GRANT EXECUTE ON FUNCTION {S}.{signatures[k]} TO {rr}")
    current=c.execute(f"SELECT session_id FROM {S}.recovery_session WHERE state='QUARANTINED'").fetchone()[0]
    calls={"allocate":lambda:allocate(u(),4,t),"abort":lambda:abort(current,4,t),"evidence":lambda:bind(current,4,t,"c"*64)}
    for k,rr in roles.items():
        c.execute(f"SET LOCAL ROLE {rr}")
        for other,fn in calls.items():
            if other!=k: reject("42501",fn)
        c.execute("RESET ROLE")
    print("RA-SOD-01 PASS")
    c.execute(f"SET LOCAL ROLE {roles['evidence']}")
    assert bind(current,4,t,"c"*64)=="MODEL_BOUND"
    c.execute("RESET ROLE")
    c.execute(f"SET LOCAL ROLE {roles['abort']}")
    assert abort(current,4,t)=="ABORTED"
    c.execute("RESET ROLE")
    c.execute(f"SET LOCAL ROLE {roles['allocate']}")
    assert allocate(u(),4,t)==5
    c.execute("RESET ROLE")
    print("RA-SOD-02 PASS")
    c.rollback()
    assert c.execute("SELECT to_regnamespace(%s)",(S,)).fetchone()[0] is None
    print("RA rollback PASS")
