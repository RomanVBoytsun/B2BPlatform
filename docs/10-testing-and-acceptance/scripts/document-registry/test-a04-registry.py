"""PostgreSQL integration of local reservations, with real concurrent connections.
Does not exercise the eventual HTTP services or Contract-to-Registry networking."""
import concurrent.futures
import os
import uuid
import threading
from psycopg import connect, errors
from psycopg.types.json import Jsonb

def uid(): return str(uuid.uuid4())

def main(dbname):
    owner=uid(); key="legal-"+uid()
    def payload(contract, numbers, date="2026-12-01"):
        return dict(contractId=contract,ownerOrganizationId=owner,contractVersion=1,
                    customerRegistrationKey=key,customerOrganizationId=None,conclusionDate=date,
                    reservationFingerprint="fixture-"+contract,
                    numbers=[dict(externalNumber=n,source="paper",externalNumberDate="2026-12-01") for n in numbers])
    def reserve(conn,op,p):
        conn.execute("SELECT app.reserve_contract_legal_numbers(%s,%s)",(op,Jsonb(p)))
    def settle(conn,op,p,outcome):
        ctx={k:p[k] for k in ("contractId","ownerOrganizationId","contractVersion","conclusionDate","reservationFingerprint")}
        conn.execute("SELECT app.settle_contract_legal_numbers(%s,%s,%s,%s,%s)",(op,p["contractId"],owner,outcome,Jsonb(ctx)))
    a,b=uid(),uid(); pa,pb=payload(uid(),["125","126"]),payload(uid(),["125","127"])
    barrier=threading.Barrier(2)
    def race(op,p):
        with connect(dbname=dbname,autocommit=True) as c:
            barrier.wait(timeout=10)
            try: reserve(c,op,p); return op,p
            except errors.UniqueViolation: return None
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
        results=[pool.submit(race,a,pa),pool.submit(race,b,pb)]
        winners=[f.result(timeout=20) for f in results]; winners=[x for x in winners if x]
    assert len(winners)==1, winners
    winner,p=winners[0]; loser,lp=(b,pb) if winner==a else (a,pa)
    with connect(dbname=dbname,autocommit=True) as c:
        assert c.execute("SELECT count(*) FROM app.external_legal_number WHERE reservation_id=%s",(winner,)).fetchone()[0]==2
        assert c.execute("SELECT count(*) FROM app.legal_number_reservation WHERE operation_id=%s",(loser,)).fetchone()[0]==0
        assert c.execute("SELECT count(*) FROM app.registered_external_legal_number WHERE customer_registration_key=%s",(key,)).fetchone()[0]==0
        reserve(c,winner,p) # idempotent
        wrong=dict(p,reservationFingerprint="wrong")
        try: settle(c,winner,wrong,"COMMITTED")
        except errors.CheckViolation: pass
        else: raise AssertionError("Mismatched settlement fingerprint accepted")
        settle(c,winner,p,"COMMITTED");settle(c,winner,p,"COMMITTED")
        assert c.execute("SELECT count(*) FROM app.registered_external_legal_number WHERE customer_registration_key=%s",(key,)).fetchone()[0]==2
        # distinct date and explicit no-number
        op=uid(); pp=payload(uid(),["125","б/н"],"2026-12-02");reserve(c,op,pp)
        try: reserve(c,uid(),payload(uid(),["б/н"],"2026-12-02"))
        except errors.UniqueViolation: pass
        else: raise AssertionError("б/н collision accepted")
        settle(c,op,pp,"ABORTED")
        assert c.execute("SELECT count(*) FROM app.external_legal_number WHERE reservation_id=%s",(op,)).fetchone()[0]==0
        late=uid();latep=payload(uid(),["999"]);settle(c,late,latep,"ABORTED")
        assert c.execute("SELECT request_payload->>\'reservationFingerprint\' FROM app.legal_number_reservation WHERE operation_id=%s",(late,)).fetchone()[0]==latep["reservationFingerprint"]
        try: settle(c,late,dict(latep,contractVersion=2),"ABORTED")
        except errors.CheckViolation: pass
        else: raise AssertionError("Mismatched tombstone replay accepted")
        try: reserve(c,late,latep)
        except errors.CheckViolation: pass
        else: raise AssertionError("Late reserve accepted after abort")
        try: settle(c,winner,p,"ABORTED")
        except errors.CheckViolation: pass
        else: raise AssertionError("Committed key released")
        print("PASS: A-04 concurrent full-set reservation, finalization, abort, tombstone and б/н")
if __name__=="__main__":
    import sys
    main(sys.argv[1])
