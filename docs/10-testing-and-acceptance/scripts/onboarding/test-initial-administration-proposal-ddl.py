import pathlib
import psycopg
from psycopg import sql

root = pathlib.Path(__file__).resolve().parents[3] / "07-technical-specification/07.03-data-and-storage/scripts"
cases = [
    ("candidate", "baseline/counterparty-service-draft.sql", None, "app.admin_candidate"),
    ("coordination", "proposal/initial-administration-coordination-proposal.sql", None, "initial_administration_proposal.target_state"),
    ("assignment", "proposal/initial-administrator-assignment-proposal.sql", "baseline/access-management-draft.sql", "initial_administrator_assignment_proposal.bootstrap_fact"),
    ("invitation", "proposal/administration-invitation-proposal.sql", None, "administration_invitation_proposal.invitation"),
]
def verify(conn, name):
    def u(n):
        return f"00000000-0000-0000-0000-{n:012d}"
    def run(query, *args):
        return conn.execute(query, args)
    def reject(test, state, query, *args, constraint=None):
        conn.execute("SAVEPOINT negative_case")
        try:
            run(query, *args)
        except psycopg.Error as exc:
            if exc.sqlstate not in ((state,) if isinstance(state, str) else state) or (constraint and exc.diag.constraint_name != constraint):
                raise
        else:
            raise AssertionError(test + ": unexpectedly accepted")
        finally:
            conn.execute("ROLLBACK TO SAVEPOINT negative_case")
            conn.execute("RELEASE SAVEPOINT negative_case")
        print("PASS " + test + " expected SQLSTATE " + (state if isinstance(state, str) else "/".join(state)))
    if name == "candidate":
        for n in (1, 2):
            run("INSERT INTO app.local_counterparty(counterparty_id,owner_organization_id,local_name,country_code) VALUES (%s,%s,'Fixture','RU')", u(n), u(9))
            run("INSERT INTO app.contact_person(contact_person_id,counterparty_id,full_name) VALUES (%s,%s,'Fixture')", u(n+10), u(n))
        q = "INSERT INTO app.admin_candidate(counterparty_id,contact_person_id,updated_by) VALUES (%s,%s,%s)"
        reject("SQL-01", "23503", q, u(1), u(12), u(9), constraint="fk_admin_candidate_contact")
        run(q,u(1),u(11),u(9))
        reject("SQL-02","23514","UPDATE app.contact_person SET counterparty_id=%s WHERE contact_person_id=%s",u(1),u(12))
        reject("SQL-03",("23001", "23503"),"DELETE FROM app.contact_person WHERE contact_person_id=%s",u(11),constraint="fk_admin_candidate_contact")
    elif name == "coordination":
        run("INSERT INTO initial_administration_proposal.target_state(tenant_id) VALUES (%s)",u(1))
        run("INSERT INTO initial_administration_proposal.pair_gate VALUES (%s,%s,1,1,'OPEN',1)",u(1),u(2))
        q = "INSERT INTO initial_administration_proposal.change_intent(operation_id,tenant_id,owner_organization_id,expected_card_version,generation,fence,request_hash,state) VALUES (%s,%s,%s,1,1,1,%s,'REQUESTED')"
        run(q,u(3),u(1),u(2),b'x')
        reject("SQL-04","23505",q,u(4),u(1),u(2),b'y',constraint="one_open_intent")
        q = "INSERT INTO initial_administration_proposal.initial_reservation VALUES (%s,%s,%s,%s,%s,1,1,%s)"
        run(q,u(5),u(1),u(2),u(6),1,"RESERVED")
        reject("SQL-05","23505",q,u(7),u(1),u(2),u(8),2,"RESERVED",constraint="one_live_reservation")
        reject("SQL-06","23505",q,u(7),u(1),u(2),u(8),1,"CANCELLED_NO_EFFECT",constraint="initial_reservation_tenant_id_acceptance_no_key")
    elif name == "assignment":
        run("INSERT INTO initial_administrator_assignment_proposal.target_guard VALUES (%s)",u(1))
        q = "INSERT INTO initial_administrator_assignment_proposal.assignment_operation(operation_id,organization_id,reservation_id,state,request_hash,audit_event_id) VALUES (%s,%s,%s,%s,%s,%s)"
        run(q,u(2),u(1),u(3),"PENDING_AUDIT",b'x',u(4))
        reject("SQL-07","23505",q,u(5),u(1),u(6),"PENDING_AUDIT",b'y',u(7),constraint="one_live_initial_operation")
        reject("SQL-08","23514","UPDATE initial_administrator_assignment_proposal.assignment_operation SET state='COMMITTED' WHERE operation_id=%s",u(2))
        run("UPDATE initial_administrator_assignment_proposal.assignment_operation SET state='COMMITTED',audit_acknowledged_at=now() WHERE operation_id=%s",u(2))
        run("INSERT INTO app.role(role_code,role_name) VALUES ('FIXTURE','Fixture')")
        for n in (10,11):
            run("INSERT INTO app.role_assignment(role_assignment_id,organization_id,user_id,role_code,affiliation_id,assigned_by_user_id,state,audit_acknowledged_at) VALUES (%s,%s,%s,'FIXTURE',%s,%s,'ACTIVE',now())",u(n),u(1),u(n+10),u(n+20),u(9))
        run(q,u(5),u(1),u(6),"CANCELLED_NO_EFFECT",None,None)
        q = "INSERT INTO initial_administrator_assignment_proposal.bootstrap_fact VALUES (%s,%s,%s,now())"
        run(q,u(1),u(2),u(10))
        reject("SQL-09","23505",q,u(1),u(5),u(11),constraint="bootstrap_fact_pkey")
    elif name == "invitation":
        q = """INSERT INTO administration_invitation_proposal.invitation
        (invitation_id,tenant_id,owner_organization_id,generation,state,duration_days,business_zone,zone_rules_version,sent_at,expires_at,accepted_at,acceptance_operation_id,acceptance_no)
        VALUES (%s,%s,%s,1,%s,1,'UTC','fixture','2026-01-01T00:00:00Z','2026-01-02T00:00:00Z',%s,%s,%s)"""
        reject("SQL-10","23514",q,u(1),u(2),u(3),"ACCEPTED","2026-01-02T00:00:00Z",u(4),1)
        run(q,u(1),u(2),u(3),"ACCEPTED","2026-01-01T23:59:59Z",u(4),1)
        reject("SQL-11","23505",q,u(5),u(2),u(3),"ACCEPTED","2026-01-01T00:00:00Z",u(4),2,constraint="invitation_acceptance_operation_id_key")
        reject("SQL-12","23514",q,u(5),u(2),u(3),"ISSUED","2026-01-01T00:00:00Z",u(6),2)
    print("PASS positive fixtures: " + name)

with psycopg.connect(dbname="postgres", autocommit=True) as admin:
    for name, filename, baseline, probe in cases:
        db = "b2b_onboarding_test_" + name
        admin.execute(sql.SQL("CREATE DATABASE {}").format(sql.Identifier(db)))
        try:
            with psycopg.connect(dbname=db, autocommit=True) as conn:
                if baseline or name == "candidate":
                    dependencies = ("historical/shared-infrastructure-v1.0.2.sql", baseline) if baseline else ("historical/shared-infrastructure-v1.0.2.sql",)
                    for dependency in dependencies:
                        conn.execute((root / dependency).read_text(encoding="utf-8"), prepare=False)
                raw = (root / filename).read_text(encoding="utf-8")
                if name == "candidate":
                    # The former candidate proposal is part of the current service DDL.
                    # Install it in a transaction so the same rollback assertion applies.
                    body = "BEGIN;\n" + raw
                else:
                    if not raw.rstrip().endswith("ROLLBACK;"):
                        raise RuntimeError("Proposal must end with ROLLBACK")
                    body = raw.rstrip().removesuffix("ROLLBACK;")
                conn.execute(body, prepare=False)
                if conn.execute("SELECT to_regclass(%s)", (probe,)).fetchone()[0] is None:
                    raise RuntimeError("Expected proposal table missing: " + probe)
                verify(conn, name)
                conn.execute("ROLLBACK")
                if conn.execute("SELECT to_regclass(%s)", (probe,)).fetchone()[0] is not None:
                    raise RuntimeError("Proposal rollback failed: " + probe)
                print("PASS DDL and rollback: " + filename)
        finally:
            admin.execute(sql.SQL("DROP DATABASE {}").format(sql.Identifier(db)))
