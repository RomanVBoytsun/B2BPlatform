"""Isolated allocation fixture; no live recovery authorization."""
from pathlib import Path
import uuid
import psycopg
S="z02_recovery_proposal"
u=uuid.uuid4
with psycopg.connect() as c:
    c.execute((Path(__file__).resolve().parents[2]/"06-technical-specification/sql/z02-recovery-authority-proposal.sql").read_text())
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
    c.rollback()
    assert c.execute("SELECT to_regnamespace(%s)",(S,)).fetchone()[0] is None
    print("RA rollback PASS")
