import pathlib
import psycopg
from psycopg import sql

root = pathlib.Path("06-technical-specification/sql")
cases = [
    ("candidate", "counterparty-z02-candidate-proposal.sql", "counterparty-service-draft.sql", "app.admin_candidate"),
    ("coordination", "z02-coordination-proposal.sql", None, "z02_proposal.target_state"),
    ("assignment", "z02-initial-assignment-proposal.sql", "access-management-draft.sql", "z02_assignment_proposal.bootstrap_fact"),
    ("invitation", "z02-invitation-proposal.sql", None, "z02_invitation_proposal.invitation"),
]
with psycopg.connect(dbname="postgres", autocommit=True) as admin:
    for name, filename, baseline, probe in cases:
        db = "b2b_z02_test_" + name
        admin.execute(sql.SQL("CREATE DATABASE {}").format(sql.Identifier(db)))
        try:
            with psycopg.connect(dbname=db, autocommit=True) as conn:
                if baseline:
                    for dependency in ("shared-infrastructure-v1.0.2.sql", baseline):
                        conn.execute((root / dependency).read_text(encoding="utf-8"), prepare=False)
                raw = (root / filename).read_text(encoding="utf-8")
                if not raw.rstrip().endswith("ROLLBACK;"):
                    raise RuntimeError("Proposal must end with ROLLBACK")
                body = raw.rstrip().removesuffix("ROLLBACK;")
                conn.execute(body, prepare=False)
                if conn.execute("SELECT to_regclass(%s)", (probe,)).fetchone()[0] is None:
                    raise RuntimeError("Expected proposal table missing: " + probe)
                conn.execute("ROLLBACK")
                if conn.execute("SELECT to_regclass(%s)", (probe,)).fetchone()[0] is not None:
                    raise RuntimeError("Proposal rollback failed: " + probe)
                print("PASS proposal DDL and rollback: " + filename)
        finally:
            admin.execute(sql.SQL("DROP DATABASE {}").format(sql.Identifier(db)))
