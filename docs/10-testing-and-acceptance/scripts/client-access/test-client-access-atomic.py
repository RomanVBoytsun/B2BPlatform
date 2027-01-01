"""Synthetic local atomic persistence tests, not FR-026 authorization."""
from pathlib import Path
import uuid
import psycopg
root=Path(__file__).resolve().parents[3]/"07-technical-specification/07.03-data-and-storage/scripts"
S="client_access_proposal"
u=uuid.uuid4
with psycopg.connect() as c:
    for name in ("activation","atomic"):
        c.execute((root/"proposal"/f"client-access-{name}-proposal.sql").read_text())
    def fixture(pair=None):
        a,b=pair or (u(),u())
        if pair is None: c.execute(f"INSERT INTO {S}.pair_admission VALUES (%s,%s)",(a,b))
        op=u()
        c.execute(f"INSERT INTO {S}.activation_operation VALUES (%s,%s,%s,%s,%s,%s,%s,1,'PENDING',NULL)",(op,a,b,u(),u(),"a"*64,u()))
        return op,(a,b)
    def resolve(op,commit,event):
        return c.execute(f"SELECT {S}.resolve_local_fixture(%s,%s,%s)",(op,commit,event)).fetchone()[0]
    def verify(op,state,n):
        assert c.execute(f"SELECT state FROM {S}.activation_operation WHERE operation_id=%s",(op,)).fetchone()[0]==state
        for table in ("grant_fact","grant_outbox"):
            assert c.execute(f"SELECT count(*) FROM {S}.{table} WHERE operation_id=%s",(op,)).fetchone()[0]==n
    def reject(code,action):
        try:
            with c.transaction(): action()
        except psycopg.Error as e: assert e.sqlstate==code,e.sqlstate
        else: raise AssertionError("unexpected success")
    op,pair=fixture()
    event=u()
    assert resolve(op,True,event)=="COMMITTED"
    verify(op,"COMMITTED",1)
    print("B02-AT-01 PASS")
    assert resolve(op,False,u())=="COMMITTED"
    assert resolve(op,True,u())=="COMMITTED"
    verify(op,"COMMITTED",1)
    print("B02-AT-02 PASS")
    reject("23514",lambda:fixture(pair))
    print("B02-AT-03 PASS")
    other,pair2=fixture()
    assert resolve(other,False,None)=="NO_EFFECT"
    assert resolve(other,True,u())=="NO_EFFECT"
    verify(other,"NO_EFFECT",0)
    fixture(pair2)
    print("B02-AT-04 PASS")
    third,_=fixture()
    reject("23505",lambda:resolve(third,True,event))
    verify(third,"PENDING",0)
    print("B02-AT-05 PASS")
    # Transactional non-owner role, no persistent role or grants.
    role="b02_fixture_"+u().hex
    c.execute(f"CREATE ROLE {role} NOLOGIN")
    c.execute(f"GRANT USAGE ON SCHEMA {S} TO {role}")
    c.execute(f"GRANT EXECUTE ON FUNCTION {S}.resolve_bound_fixture(uuid,text,bigint,boolean,uuid) TO {role}")
    fourth,_=fixture()
    def bound(op,digest,generation,commit=True):
        return c.execute(f"SELECT {S}.resolve_bound_fixture(%s,%s,%s,%s,%s)",(op,digest,generation,commit,u())).fetchone()[0]
    c.execute(f"SET LOCAL ROLE {role}")
    reject("42501",lambda:c.execute(f"UPDATE {S}.activation_operation SET state='COMMITTED'"))
    reject("42501",lambda:c.execute(f"SELECT {S}.resolve_local_fixture(%s,true,%s)",(fourth,u())))
    print("B02-WB-01 PASS")
    reject("23514",lambda:bound(fourth,"b"*64,1))
    reject("23514",lambda:bound(fourth,"a"*64,2))
    print("B02-WB-02 PASS")
    assert bound(fourth,"a"*64,1)=="COMMITTED"
    assert bound(fourth,"a"*64,1)=="COMMITTED"
    c.execute("RESET ROLE")
    verify(fourth,"COMMITTED",1)
    print("B02-WB-03 PASS")
    fifth,_=fixture()
    c.execute(f"UPDATE {S}.local_generation SET generation=2")
    c.execute(f"SET LOCAL ROLE {role}")
    reject("23514",lambda:bound(fifth,"a"*64,1))
    c.execute("RESET ROLE")
    verify(fifth,"PENDING",0)
    print("B02-WB-04 PASS")
    c.rollback()
    assert c.execute("SELECT to_regnamespace(%s)",(S,)).fetchone()[0] is None
    print("B02 atomic rollback PASS")
