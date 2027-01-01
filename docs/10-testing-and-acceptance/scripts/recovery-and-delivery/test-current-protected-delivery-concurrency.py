from pathlib import Path
import uuid
import psycopg
from psycopg import errors

sql = Path(__file__).resolve().parents[3] / "07-technical-specification/07.03-data-and-storage/scripts"
test = Path(__file__).resolve().with_name("test-protected-delivery.sql")
db_name = "b2b_infra_upgrade_v104"
with psycopg.connect(dbname="postgres", autocommit=True) as admin:
    admin.execute("CREATE DATABASE b2b_infra_upgrade_v104")
with psycopg.connect(dbname=db_name, autocommit=True) as db:
    db.execute((sql / "historical/shared-infrastructure-v1.0.3.sql").read_text(), prepare=False)
    e = uuid.uuid4()
    db.execute("""INSERT INTO infra.outbox_event(event_id,event_type,schema_version,occurred_at,producer_service_id,service_scope,source_recovery_generation,payload_digest,aggregate_type,aggregate_id,aggregate_version,operation_id,correlation_id,payload)
        VALUES(%s,'fixture.v1',1,now(),'source','concurrent',7,repeat('a',64),'Fixture',gen_random_uuid(),1,gen_random_uuid(),gen_random_uuid(),'{}')""",(e,))
    db.execute("INSERT INTO infra.outbox_delivery(event_id,recipient_service_id,recipient_storage_scope,recipient_recovery_generation) VALUES(%s,'recipient','target',5)",(e,))
    db.execute("UPDATE infra.outbox_event SET routing_state='RESOLVED' WHERE event_id=%s",(e,))
    before = db.execute("SELECT to_jsonb(d) FROM infra.outbox_delivery d WHERE event_id=%s",(e,)).fetchone()[0]
    db.execute((sql / "upgrade/shared-infrastructure-v1.0.4-upgrade.sql").read_text(), prepare=False)
    assert db.execute("SELECT to_jsonb(d) FROM infra.outbox_delivery d WHERE event_id=%s",(e,)).fetchone()[0] == before
    assert not db.execute("SELECT infra.lock_local_write_fence('concurrent',7)").fetchone()[0]
    db.execute(test.read_text(), prepare=False)
    db.execute("SELECT infra.set_local_write_fence('concurrent',7,'OPEN',NULL,NULL)")
with psycopg.connect(dbname=db_name) as a, psycopg.connect(dbname=db_name, autocommit=True) as b:
    assert a.execute("SELECT infra.lock_local_write_fence('concurrent',7)").fetchone()[0]
    t = a.execute("SELECT infra.claim_delivery(%s,'recipient','target',7,5,'w1',interval '1 minute')",(e,)).fetchone()[0]
    assert t is not None
    assert b.execute("SELECT infra.claim_delivery(%s,'recipient','target',7,5,'w2',interval '1 minute')",(e,)).fetchone()[0] is None
    b.execute("SET lock_timeout='250ms'")
    try:
        b.execute("SELECT infra.set_local_write_fence('concurrent',7,'CLOSED',NULL,NULL)")
    except errors.LockNotAvailable:
        pass
    else:
        raise AssertionError("Fence closed without waiting for the protected transaction")
    a.commit()
    b.execute("SELECT infra.set_local_write_fence('concurrent',7,'CLOSED',NULL,NULL)")
    assert not b.execute("SELECT infra.lock_local_write_fence('concurrent',7)").fetchone()[0]
    assert not b.execute("SELECT infra.retry_delivery(%s,'recipient','target',%s,7,5,now(),'timeout')",(e,t)).fetchone()[0]
print("PASS: v1.0.3 to v1.0.4 upgrade, unchanged obligations, closed-by-default, claims and fence lock contention")
