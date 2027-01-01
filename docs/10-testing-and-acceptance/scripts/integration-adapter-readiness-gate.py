"""Offline readiness gate. Never authorizes real execution."""
import json
import pathlib
import unittest

REQUIRED = ("tenant_lifecycle", "access_management", "independent_audit",
            "event_transport", "authoritative_db", "durable_barrier", "isolated_fixture")

def assess(manifest):
    if not isinstance(manifest, dict) or set(manifest) != {"version", "adapters"} or type(manifest["version"]) is not int or manifest["version"] != 1:
        raise ValueError("Invalid manifest")
    adapters = manifest["adapters"]
    if not isinstance(adapters, dict) or set(adapters) != set(REQUIRED):
        raise ValueError("Exact adapter inventory required")
    missing = []
    for name in REQUIRED:
        entry = adapters[name]
        if not isinstance(entry, dict) or set(entry) != {"build_ref", "binding_ref", "verification_ref"}:
            raise ValueError("Invalid adapter entry: " + name)
        for key, value in entry.items():
            if value is not None and (not isinstance(value, str) or not value.strip()):
                raise ValueError("Invalid reference: " + name + "." + key)
            if value is None:
                missing.append(name + "." + key)
    return {"status": "BLOCKED", "execution_allowed": False,
            "missing": missing, "reason": "Missing references" if missing else "Live verification not implemented"}

def fixture(value=None):
    return {"version": 1, "adapters": {name: dict.fromkeys(("build_ref","binding_ref","verification_ref"), value) for name in REQUIRED}}

class GateTests(unittest.TestCase):
    def test_empty(self):
        self.assertEqual(len(assess(fixture())["missing"]), 21)
    def test_complete_not_authorized(self):
        result = assess(fixture("synthetic-reference"))
        self.assertEqual(result["missing"], [])
        self.assertEqual(result["status"], "BLOCKED")
        self.assertIs(result["execution_allowed"], False)
    def test_missing_adapter(self):
        m = fixture()
        del m["adapters"]["durable_barrier"]
        with self.assertRaises(ValueError):
            assess(m)
    def test_invalid_reference(self):
        m = fixture()
        m["adapters"]["tenant_lifecycle"]["build_ref"] = True
        with self.assertRaises(ValueError):
            assess(m)
    def test_repository_manifest(self):
        path = pathlib.Path(__file__).resolve().parents[1] / "integration-adapter-readiness.json"
        self.assertIs(assess(json.loads(path.read_text()))["execution_allowed"], False)

if __name__ == "__main__":
    unittest.main()
