#!/usr/bin/env python3
"""Negative controls for independent coverage and portable diagram checks."""
import contextlib
import io
import json
from pathlib import Path
import shutil
import subprocess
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
        # The independent fixture mutates working-tree files; historical Git
        # objects are immutable and can be read from the same object database.
        git_dir = subprocess.check_output(
            ["git", "-C", str(ROOT), "rev-parse", "--absolute-git-dir"], text=True).strip()
        (cls.root / ".git").write_text(f"gitdir: {git_dir}\n")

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
        real_run = subprocess.run
        def fake_run(args, **kw):
            if args[0] == "git":
                return real_run(args, **kw)
            bad = args[0] == "psql" and args[-1].endswith("organization-service-draft.sql")
            return SimpleNamespace(returncode=1 if bad else 0)
        with patch("run_checks.subprocess.run", side_effect=fake_run), contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()) as err:
            self.assertEqual(run_phase("sql", self.root), 1)
            self.assertIn("organization-service-draft.sql", err.getvalue())

    def test_svg_backup_cannot_reappear(self):
        manifest = json.loads((self.root / "tools/documentation/diagram-pairs.json").read_text())
        pair = next(x for x in manifest if "legacy_blob" in x)
        render = Path(pair["render"])
        backup = render.parent / "originals" / (render.stem + "-html-labels-original.svg")
        raw = subprocess.check_output(["git", "-C", str(self.root), "cat-file", "blob", pair["legacy_blob"]])
        self.addCleanup((self.root / backup.parent).rmdir)
        self.write(backup.as_posix(), raw)
        self.assertIn("Forbidden originals directory:", "\n".join(validate_graphics(self.root)))

    def test_originals_directory_outside_docs_forbidden(self):
        directory = self.root / "tools/documentation/originals"
        directory.mkdir()
        self.addCleanup(directory.rmdir)
        self.assertIn("Forbidden originals directory: tools/documentation/originals",
                      "\n".join(validate_graphics(self.root)))

    def test_converted_svg_cannot_omit_history(self):
        name = "tools/documentation/diagram-pairs.json"
        manifest = json.loads((self.root / name).read_text())
        pair = next(x for x in manifest if "legacy_blob" in x)
        for key in ("legacy_blob", "legacy_sha256", "portable_labels"):
            del pair[key]
        self.write(name, json.dumps(manifest).encode())
        self.assertIn("Converted SVG requires historical Git provenance:", "\n".join(validate_graphics(self.root)))

    def test_missing_historical_blob_fails_closed(self):
        name = "tools/documentation/diagram-pairs.json"
        manifest = json.loads((self.root / name).read_text())
        pair = next(x for x in manifest if "legacy_blob" in x)
        pair["legacy_blob"] = "0" * 40
        self.write(name, json.dumps(manifest).encode())
        self.assertIn("Historical Git SVG blob unavailable", "\n".join(validate_graphics(self.root)))

    def test_historical_blob_checksum_mismatch(self):
        name = "tools/documentation/diagram-pairs.json"
        manifest = json.loads((self.root / name).read_text())
        pair = next(x for x in manifest if "legacy_blob" in x)
        pair["legacy_sha256"] = "0" * 64
        self.write(name, json.dumps(manifest).encode())
        self.assertIn("Historical Git SVG checksum mismatch", "\n".join(validate_graphics(self.root)))

    def test_shallow_checkout_is_rejected(self):
        name = ".github/workflows/documentation-validation.yml"
        text = (self.root / name).read_text()
        self.write(name, text.replace("fetch-depth: 0", "fetch-depth: 1", 1).encode())
        self.assertIn("Full Git history checkout required: validate", validate_workflow(self.root))

    def test_m6_pr_filter(self):
        name = ".github/workflows/documentation-validation.yml"
        text = (self.root / name).read_text()
        self.write(name, text.replace("pull_request:\n    branches: [main]", "pull_request:\n    branches: [not-main]").encode())
        self.assertIn("CI pull_request must independently cover all changes to main", validate_workflow(self.root))

if __name__ == "__main__":
    unittest.main()
