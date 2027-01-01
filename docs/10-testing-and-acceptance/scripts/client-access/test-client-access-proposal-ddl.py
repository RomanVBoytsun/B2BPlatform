"""Isolated PostgreSQL B02 proposal checks; no production data."""
from pathlib import Path
import uuid
import psycopg

ROOT = Path(__file__).resolve().parents[3]
DDL = ROOT / "07-technical-specification/07.03-data-and-storage/scripts/proposal/client-access-activation-proposal.sql"
T = "client_access_proposal.activation_operation"
def uid():
    return uuid.uuid4()

with psycopg.connect() as c:
    c.execute(DDL.read_text())
    a,b,d = uid(),uid(),uid()
    c.execute("INSERT INTO client_access_proposal.pair_admission VALUES (%s,%s),(%s,%s)", (a,b,a,d))
    def insert(client=b, digest="a"*64, generation=1, state="PENDING", resolved=None):
        op = uid()
        c.execute(f"INSERT INTO {T} VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)",
                  (op,a,client,uid(),uid(),digest,uid(),generation,state,resolved))
        return op
    def reject(label, code, action):
        try:
            with c.transaction():
                action()
        except psycopg.Error as exc:
            assert exc.sqlstate == code, (label, exc.sqlstate, code)
            print(label, "PASS", code)
        else:
            raise AssertionError(label + " unexpectedly accepted")
    op = insert()
    reject("B02-SQL-01","23505",insert)
    other = insert(d)
    assert c.execute(f"SELECT count(*) FROM {T} WHERE state='PENDING'").fetchone()[0] == 2
    print("B02-SQL-02 PASS")
    reject("B02-SQL-03a","23514",lambda: insert(digest="bad"))
    reject("B02-SQL-03b","23514",lambda: insert(generation=0))
    reject("B02-SQL-04","23514",lambda: c.execute(f"UPDATE {T} SET state='NO_EFFECT' WHERE operation_id=%s",(op,)))
    reject("B02-SQL-05","23514",lambda: c.execute(f"UPDATE {T} SET contract_basis_id=%s WHERE operation_id=%s",(uid(),op)))
    reject("B02-SQL-06","23514",lambda: insert(state="NO_EFFECT"))
    c.execute(f"UPDATE {T} SET state='NO_EFFECT', resolved_at=clock_timestamp() WHERE operation_id=%s",(op,))
    reject("B02-SQL-07a","23514",lambda: c.execute(f"UPDATE {T} SET state='PENDING',resolved_at=NULL WHERE operation_id=%s",(op,)))
    reject("B02-SQL-07b","23514",lambda: c.execute(f"DELETE FROM {T} WHERE operation_id=%s",(op,)))
    new = insert()
    assert new != op
    assert c.execute(f"SELECT state FROM {T} WHERE operation_id=%s",(op,)).fetchone()[0] == "NO_EFFECT"
    print("B02-SQL-08 PASS")
    c.rollback()
    assert c.execute("SELECT to_regnamespace('client_access_proposal')").fetchone()[0] is None
    print("B02 rollback PASS")
