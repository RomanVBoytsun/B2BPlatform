#!/usr/bin/env python3
"""Negative controls for independent coverage and portable diagram checks."""
import contextlib
import io
import json
from pathlib import Path
import shutil
import tempfile
import unittest
from unittest.mock import patch
from types import SimpleNamespace
from run_checks import ROOT, PLAN, validate_plan, validate_graphics, validate_workflow, run_phase

class IndependentCoverageTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory(dir=ROOT.parent)
        cls.addClassCleanup(cls.temp.cleanup)
        cls.root = Path(cls.temp.name) / "repo"
        shutil.copytree(ROOT, cls.root, ignore=shutil.ignore_patterns(".git", "__pycache__", "*.pyc"))

    def write(self, name, data):
        p = self.root / name
        p.parent.mkdir(parents=True, exist_ok=True)
        if p.exists():
            old = p.read_bytes()
            self.addCleanup(p.write_bytes, old)
        else:
            self.addCleanup(p.unlink)
        p.write_bytes(data)
        return p

    def errors(self):
        return "\n".join(validate_plan(self.root))

    def test_baseline_tree(self):
        self.assertEqual(validate_plan(self.root), [])

    def test_m1_unregistered_sql_yaml(self):
        self.write("docs/07-technical-specification/07.02-microservice-specifications/scripts/unregistered-draft.sql", b"SELECT 1;\n")
        self.write("docs/07-technical-specification/07.02-microservice-specifications/unregistered.yaml", b"openapi: 3.1.0\n")
        errors = self.errors()
        self.assertIn("Unregistered technical artifact:", errors)
        self.assertIn("unregistered-draft.sql", errors)
        self.assertIn("unregistered.yaml", errors)

    def test_m3_swapped_svg(self):
        base = "docs/07-technical-specification/07.03-data-and-storage/images/"
        self.write(base + "data-and-storage-sequence-02.svg", (self.root / (base + "data-and-storage-entity-relationship-01.svg")).read_bytes())
        self.assertIn("Graphic pair hash mismatch:", "\n".join(validate_graphics(self.root)))

    def test_m4_missing_test_registration(self):
        self.write("docs/10-testing-and-acceptance/scripts/audit/test-audit-unregistered.py", b'raise AssertionError("synthetic negative fixture")\n')
        self.assertIn("Unregistered executable test:", self.errors())

    def test_m5_missing_baseline_check(self):
        plan = json.loads((self.root / PLAN).read_text())
        plan["sql"] = [s for s in plan["sql"] if s.get("database") != "b2b_organization"]
        self.write(PLAN, json.dumps(plan).encode())
        self.assertIn("Baseline DDL not executed by plan:", self.errors())

    def test_m5_failed_execution_cannot_count_as_success(self):
        def fake_run(args, **kw):
            bad = args[0] == "psql" and args[-1].endswith("organization-service-draft.sql")
            return SimpleNamespace(returncode=1 if bad else 0)
        with patch("run_checks.subprocess.run", side_effect=fake_run), contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()) as err:
            self.assertEqual(run_phase("sql", self.root), 1)
            self.assertIn("organization-service-draft.sql", err.getvalue())

    def test_m6_pr_filter(self):
        name = ".github/workflows/documentation-validation.yml"
        text = (self.root / name).read_text()
        self.write(name, text.replace("pull_request:\n    branches: [main]", "pull_request:\n    branches: [not-main]").encode())
        self.assertIn("CI pull_request must independently cover all changes to main", validate_workflow(self.root))

if __name__ == "__main__":
    unittest.main()
