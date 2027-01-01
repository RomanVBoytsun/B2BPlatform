"""Concurrent local atomic fixture; not distributed authorization."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import time
import uuid
import psycopg
from psycopg import sql
S="client_access_proposal"
root=Path(__file__).resolve().parents[3]/"07-technical-specification/07.03-data-and-storage/scripts"
u=uuid.uuid4
db="b02_atomic_"+u().hex
with psycopg.connect(dbname="postgres",autocommit=True) as admin:
    admin.execute(sql.SQL("CREATE DATABASE {}").format(sql.Identifier(db)))
    try:
        with psycopg.connect(dbname=db) as c:
            for name in ("activation","atomic"):
                c.execute((root/"proposal"/f"client-access-{name}-proposal.sql").read_text())
        for case,first,second,rollback in ((1,True,False,False),(2,False,True,False),(3,True,True,True),(4,True,True,False)):
            op,a,b,event1,event2=u(),u(),u(),u(),u()
            with psycopg.connect(dbname=db) as c:
                c.execute(f"INSERT INTO {S}.pair_admission VALUES (%s,%s)",(a,b))
                c.execute(f"INSERT INTO {S}.activation_operation VALUES (%s,%s,%s,%s,%s,%s,%s,1,'PENDING',NULL)",(op,a,b,u(),u(),"a"*64,u()))
            def resolve(c,commit,event):
                return c.execute(f"SELECT {S}.resolve_bound_fixture(%s,%s,1,%s,%s)",(op,"a"*64,commit,event)).fetchone()[0]
            with psycopg.connect(dbname=db) as x, psycopg.connect(dbname=db) as y, psycopg.connect(dbname=db,autocommit=True) as obs:
                for c in (x,y): c.execute("SET statement_timeout='15s'")
                resolve(x,first,event1)
                def worker():
                    result=resolve(y,second,event2)
                    y.commit()
                    return result
                with ThreadPoolExecutor(max_workers=1) as pool:
                    f=pool.submit(worker)
                    try:
                        deadline=time.monotonic()+5
                        while time.monotonic()<deadline:
                            if x.info.backend_pid in obs.execute("SELECT pg_blocking_pids(%s)",(y.info.backend_pid,)).fetchone()[0]: break
                            assert not f.done(),"no blocking"
                            time.sleep(.02)
                        else: raise AssertionError("blocking deadline")
                        if rollback: x.rollback()
                        else: x.commit()
                        expected="COMMITTED" if (second if rollback else first) else "NO_EFFECT"
                        assert f.result(timeout=17)==expected
                        assert obs.execute(f"SELECT state FROM {S}.activation_operation WHERE operation_id=%s",(op,)).fetchone()[0]==expected
                        n=int(expected=="COMMITTED")
                        assert obs.execute(f"SELECT count(*) FROM {S}.grant_fact WHERE operation_id=%s",(op,)).fetchone()[0]==n
                        assert obs.execute(f"SELECT event_id FROM {S}.grant_outbox WHERE operation_id=%s",(op,)).fetchall()==([(event2 if rollback else event1,)] if n else [])
                        print(f"B02-AC-{case:02d} PASS blocking and atomic final state",flush=True)
                    finally: x.rollback()
    finally:
        admin.execute(sql.SQL("DROP DATABASE {}").format(sql.Identifier(db)))
