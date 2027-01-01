"""B02 local concurrency, disposable CI database only."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import time
import uuid
import psycopg
from psycopg import sql

DDL = Path(__file__).resolve().parents[3] / "07-technical-specification/07.03-data-and-storage/scripts/proposal/client-access-activation-proposal.sql"
T = "client_access_proposal.activation_operation"
db = "b02_cc_" + uuid.uuid4().hex
def uid(): return uuid.uuid4()
with psycopg.connect(dbname="postgres", autocommit=True) as admin:
    admin.execute(sql.SQL("CREATE DATABASE {}").format(sql.Identifier(db)))
    try:
        with psycopg.connect(dbname=db) as c:
            c.execute(DDL.read_text())
        def race(label, first, second, expected, verify, rollback=False):
            with psycopg.connect(dbname=db) as a, psycopg.connect(dbname=db) as b, psycopg.connect(dbname=db, autocommit=True) as obs:
                for c in (a,b):
                    c.execute("SET statement_timeout='15s'")
                first(a)
                def worker():
                    try:
                        second(b)
                        b.commit()
                        return None
                    except psycopg.Error as e:
                        b.rollback()
                        return (e.sqlstate,e.diag.constraint_name)
                with ThreadPoolExecutor(max_workers=1) as pool:
                    f=pool.submit(worker)
                    try:
                        deadline=time.monotonic()+5
                        while time.monotonic()<deadline:
                            if a.info.backend_pid in obs.execute("SELECT pg_blocking_pids(%s)",(b.info.backend_pid,)).fetchone()[0]:
                                break
                            assert not f.done(), label+" no blocking"
                            time.sleep(.02)
                        else:
                            raise AssertionError(label+" blocking deadline")
                        if rollback: a.rollback()
                        else: a.commit()
                        assert f.result(timeout=17)==expected,label
                        verify(obs)
                        print(label,"PASS blocking observed; final state verified",flush=True)
                    finally:
                        a.rollback()
        for case in range(4):
            a,b=uid(),uid()
            o1,o2=uid(),uid()
            with psycopg.connect(dbname=db) as c:
                c.execute("INSERT INTO client_access_proposal.pair_admission VALUES (%s,%s)",(a,b))
            def insert(c,op):
                c.execute(f"INSERT INTO {T} VALUES (%s,%s,%s,%s,%s,%s,%s,1,'PENDING',NULL)",(op,a,b,uid(),uid(),"a"*64,uid()))
            def verify(c,expected):
                actual=dict(c.execute(f"SELECT operation_id,state FROM {T} WHERE executor_id=%s AND client_id=%s",(a,b)).fetchall())
                assert actual==expected,(actual,expected)
            if case<2:
                race("B02-CC-0"+str(case+1),lambda c:insert(c,o1),lambda c:insert(c,o2),("23505","one_pending_per_pair") if case==0 else None,lambda c:verify(c,{o1 if case==0 else o2:"PENDING"}),rollback=case==1)
            else:
                with psycopg.connect(dbname=db) as c: insert(c,o1)
                def resolve(c,state):
                    c.execute(f"UPDATE {T} SET state=%s,resolved_at=clock_timestamp() WHERE operation_id=%s",(state,o1))
                winner="NO_EFFECT" if case==2 else "COMMITTED"
                loser="COMMITTED" if case==2 else "NO_EFFECT"
                race("B02-CC-0"+str(case+1),lambda c:resolve(c,winner),lambda c:resolve(c,loser),("23514",None),lambda c:verify(c,{o1:winner}))
    finally:
        admin.execute(sql.SQL("DROP DATABASE {}").format(sql.Identifier(db)))
