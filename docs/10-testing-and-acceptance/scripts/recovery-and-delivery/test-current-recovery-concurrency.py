"""Independent connections; local database races only, not physical fencing."""
import uuid
import psycopg
from psycopg import sql
from pathlib import Path

def u(): return uuid.uuid4()
root=Path(__file__).resolve().parents[3] / "07-technical-specification/07.03-data-and-storage/scripts"
db_name="b2b_recovery_current_race"
with psycopg.connect(dbname="postgres",autocommit=True) as admin:
    admin.execute(sql.SQL("CREATE DATABASE {}").format(sql.Identifier(db_name)))
    try:
        i, j, p, q, actor, org=u(),u(),u(),u(),u(),u()
        with psycopg.connect(dbname=db_name,autocommit=True) as c:
            c.execute((root/"baseline/recovery-control-db-draft.sql").read_text(),prepare=False)
            c.execute("INSERT INTO app.recovery_authority VALUES(true,10,now())")
            for inc,pl in [(i,p),(j,q)]:
                c.execute("INSERT INTO app.recovery_incident(incident_id,scope_type,target_id,state,version,operator_id,operator_organization_id,correlation_id) VALUES(%s,'PLACEMENT',%s,'CLOSING',1,%s,%s,%s)",(inc,pl,actor,org,u()))
                c.execute("INSERT INTO app.recovery_scope_member VALUES(%s,%s,'contract-service')",(inc,pl))
                c.execute("INSERT INTO app.recovery_scope_fence(placement_id,generation,incident_id,admission_closed) VALUES(%s,10,%s,true)",(pl,inc))
                for gate in ("ADMISSION_CLOSED","OLD_WRITERS_FENCED","UNKNOWN_COMMITS_RECONCILED"):
                    c.execute("INSERT INTO app.recovery_evidence(evidence_id,incident_id,gate,owner_service_id,placement_id,digest,verified_at) VALUES(%s,%s,%s,'contract-service',%s,%s,now())",(u(),inc,gate,pl,'a'*64))
                c.execute("UPDATE app.recovery_incident SET state='QUARANTINED',version=2 WHERE incident_id=%s",(inc,))
        with psycopg.connect(dbname=db_name) as a, psycopg.connect(dbname=db_name) as b:
            assert a.execute("SELECT app.allocate_recovery_generation(%s,10,2)",(i,)).fetchone()[0]==11
            b.execute("SET LOCAL lock_timeout='300ms'")
            try:
                b.execute("SELECT app.allocate_recovery_generation(%s,10,2)",(j,))
            except psycopg.errors.LockNotAvailable: b.rollback()
            else: raise AssertionError("Parallel allocation did not serialize")
            a.commit()
            try:
                b.execute("SELECT app.allocate_recovery_generation(%s,10,2)",(j,))
            except psycopg.errors.CheckViolation: b.rollback()
            else: raise AssertionError("Stale expected generation accepted")
            assert b.execute("SELECT app.allocate_recovery_generation(%s,11,2)",(j,)).fetchone()[0]==12
            b.commit()
        print("PASS: current authority allocation serialized; stale generation rejected; independent placement advances")
    finally:
        admin.execute(sql.SQL("DROP DATABASE {} WITH (FORCE)").format(sql.Identifier(db_name)))
