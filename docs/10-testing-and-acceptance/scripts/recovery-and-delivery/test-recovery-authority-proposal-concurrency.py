"""Independent connections, isolated database, no live fencing."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import time
import uuid
import psycopg
from psycopg import sql
S="recovery_authority_proposal"
u=uuid.uuid4
db="ra_cc_"+u().hex
ddl=(Path(__file__).resolve().parents[3]/"07-technical-specification/07.03-data-and-storage/scripts/proposal/recovery-authority-proposal.sql").read_text()
with psycopg.connect(dbname="postgres",autocommit=True) as admin:
    admin.execute(sql.SQL("CREATE DATABASE {}").format(sql.Identifier(db)))
    try:
        with psycopg.connect(dbname=db) as c: c.execute(ddl)
        for i in range(3):
            with psycopg.connect(dbname=db) as x, psycopg.connect(dbname=db) as y, psycopg.connect(dbname=db,autocommit=True) as obs:
                g=obs.execute(f"SELECT generation FROM {S}.authority").fetchone()[0]
                a,b,t=u(),u(),u()
                if i==1: b=a
                def allocate(c,s):
                    return c.execute(f"SELECT {S}.allocate_fixture(%s,%s,%s)",(s,g,t)).fetchone()[0]
                for c in (x,y): c.execute("SET statement_timeout='15s'")
                assert allocate(x,a)==g+1
                def worker():
                    try:
                        result=allocate(y,b); y.commit(); return result
                    except psycopg.Error as e:
                        y.rollback(); return e.sqlstate
                with ThreadPoolExecutor(max_workers=1) as pool:
                    f=pool.submit(worker)
                    try:
                        deadline=time.monotonic()+5
                        while time.monotonic()<deadline:
                            if x.info.backend_pid in obs.execute("SELECT pg_blocking_pids(%s)",(y.info.backend_pid,)).fetchone()[0]: break
                            assert not f.done()
                            time.sleep(.02)
                        else: raise AssertionError("no blocking observed")
                        if i==2: x.rollback()
                        else: x.commit()
                        assert f.result(timeout=17)==("23514" if i==0 else g+1)
                        assert obs.execute(f"SELECT generation FROM {S}.authority").fetchone()[0]==g+1
                        assert obs.execute(f"SELECT session_id FROM {S}.recovery_session WHERE state='QUARANTINED'").fetchall()==[(b if i==2 else a,)]
                        obs.execute(f"SELECT {S}.abort_fixture(%s,%s,%s)",(b if i==2 else a,g+1,t))
                        print(f"RA-CC-{i+1:02d} PASS",flush=True)
                    finally: x.rollback()
    finally: admin.execute(sql.SQL("DROP DATABASE {}").format(sql.Identifier(db)))
