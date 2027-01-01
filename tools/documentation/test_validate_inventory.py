#!/usr/bin/env python3
"""Regression tests for the machine inventory and contract checks."""
import json
import tempfile
import unittest
from pathlib import Path
from validate_inventory import CONTRACTS, DATA, INVENTORY, validate_inventory, validate_contracts

class InventoryTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.inventory = {
            "openapi": {"baseline": ["contracts/openapi/service.v1.yaml"], "proposal": []},
            "schemas": {"baseline": ["contracts/schemas/event-v1.schema.json"], "proposal": []},
            "sql": {
                "baseline": ["baseline/service-draft.sql", "baseline/shared-infrastructure-v1.0.4.sql"],
                "historical": ["historical/shared-infrastructure-v1.0.3.sql", "historical/old-service-draft.sql"],
                "proposal": ["proposal/service-proposal.sql"],
                "upgrade": ["upgrade/shared-infrastructure-v1.0.4-upgrade.sql"],
                "bundle": ["bundle/service-bundle.psql"],
                "seed": ["seeds/service.sql"],
            },
        }
        for group, categories in self.inventory.items():
            for names in categories.values():
                for name in names:
                    if group == "sql":
                        self.write(DATA / "scripts" / name, "SELECT 1;\n")
        sections = []
        for category in ("historical", "proposal", "upgrade", "bundle", "seed"):
            sections.append("### SQL (" + category + ")\n" + "\n".join(
                f"- [{p}](scripts/{p})" for p in self.inventory["sql"][category]))
        self.write(DATA / "README.md", "\n\n".join(sections) + "\n")
        self.write(DATA / "07.03.02-shared-infrastructure-model.md",
                   "[DDL v1.0.4](scripts/baseline/shared-infrastructure-v1.0.4.sql)\n")
        self.write(CONTRACTS / "contracts/openapi/service.v1.yaml", "openapi: 3.1.0\ninfo:\n  title: Example\n  version: 1.0.0\npaths:\n  /example:\n    get:\n      operationId: sampleOperation\n      responses:\n        '200':\n          description: OK\n")
        self.write(CONTRACTS / "contracts/schemas/event-v1.schema.json", json.dumps({
            "$schema": "https://json-schema.org/draft/2020-12/schema", "type": "object"}))
        self.save()

    def write(self, name, content):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")

    def save(self):
        self.write(INVENTORY, json.dumps(self.inventory))

    def errors(self):
        return "\n".join(validate_inventory(self.root)[0])

    def test_valid(self):
        errors, flat = validate_inventory(self.root)
        self.assertEqual(errors, [])
        self.assertEqual(validate_contracts(self.root, flat, full=False), ([], 1))
        try:
            import openapi_spec_validator
        except ImportError:
            return  # full validation is mandatory in CI main()
        self.assertEqual(validate_contracts(self.root, flat), ([], 1))

    def test_unregistered_seed_bundle_and_schema(self):
        self.write(DATA / "scripts/seeds/new.sql", "SELECT 1;")
        self.write(DATA / "scripts/new.psql", "SELECT 1;")
        self.write(CONTRACTS / "new.schema.json", "{}")
        for file in ("seeds/new.sql", "new.psql", "new.schema.json"):
            self.assertIn(f"unregistered file {file}", self.errors())

    def test_missing_and_duplicate(self):
        self.inventory["sql"]["baseline"].append("missing.sql")
        self.inventory["sql"]["baseline"].append("proposal/service-proposal.sql")
        self.save()
        self.assertIn("manifest entry has no file missing.sql", self.errors())
        self.assertIn("duplicate classification proposal/service-proposal.sql", self.errors())

    def test_historical_cannot_be_baseline(self):
        for name in ("historical/shared-infrastructure-v1.0.3.sql", "historical/old-service-draft.sql"):
            self.inventory["sql"]["historical"].remove(name)
            self.inventory["sql"]["baseline"].append(name)
        self.save()
        self.assertIn("SQL historical: README classification mismatch historical/old-service-draft.sql", self.errors())
        self.assertIn("expected historical", self.errors())

    def test_wrong_category_and_path(self):
        self.inventory["sql"]["seed"].remove("seeds/service.sql")
        self.inventory["sql"]["baseline"].extend(["seeds/service.sql", "../escape.sql"])
        self.save()
        self.assertIn("expected seed", self.errors())
        self.assertIn("unsafe or invalid relative path", self.errors())

    def test_invalid_openapi_structure(self):
        file = CONTRACTS / "contracts/openapi/service.v1.yaml"
        self.write(file, "openapi: 3.1.0\npaths: {}\n")
        _, flat = validate_inventory(self.root)
        self.assertIn("OpenAPI info.title", "\n".join(validate_contracts(self.root, flat, full=False)[0]))
        self.write(file, "openapi: 3.1.0\ninfo: {title: test, version: '1'}\npaths:\n  /x:\n    get:\n      operationId: bad\n      responses: invalid\n")
        self.assertIn("responses must be", "\n".join(validate_contracts(self.root, flat, full=False)[0]))

    def test_invalid_ref_and_duplicate_yaml_key(self):
        self.write(CONTRACTS / "contracts/openapi/service.v1.yaml", "openapi: 3.1.0\npaths: {}\npaths: {}\n")
        self.write(CONTRACTS / "contracts/schemas/event-v1.schema.json", json.dumps({
            "$schema": "https://json-schema.org/draft/2020-12/schema",
            "$ref": "missing.schema.json"}))
        _, flat = validate_inventory(self.root)
        errors, _ = validate_contracts(self.root, flat)
        self.assertIn("duplicate key", "\n".join(errors))
        self.assertIn("target missing or not registered", "\n".join(errors))

if __name__ == "__main__":
    unittest.main()
