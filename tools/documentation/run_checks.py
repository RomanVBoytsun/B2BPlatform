#!/usr/bin/env python3
"""Independent repository inventory, execution coverage and fail-closed CI runner."""
from __future__ import annotations

import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[2]
PLAN = Path("tools/documentation/ci-plan.json")
WORKFLOW = Path(".github/workflows/documentation-validation.yml")
INVENTORY = Path("docs/07-technical-specification/07.04-api-and-integration-contracts/contract-inventory.json")
DATA = Path("docs/07-technical-specification/07.03-data-and-storage/scripts")
TECH_EXT = {".sql", ".psql", ".py", ".sh", ".ps1", ".js", ".ts", ".cs", ".go", ".java", ".rs", ".rb", ".php", ".json", ".yaml", ".yml", ".proto", ".toml", ".ini", ".xml", ".html", ".graphql", ".avsc", ".xsd"}
CONTROL_DIRS = {".git", "__pycache__", "node_modules", ".venv"}
LINK = re.compile(r'!?\[(?:[^\[\]\n]|\[[^\]\n]*\])*\]\(\s*(?:<([^>]+)>|([^\s)]+))')
INCLUDE = re.compile(r"^\s*\\ir\s+([^\s]+)\s*$", re.M)


def load_json(path):
    def unique(pairs):
        result = {}
        for k, v in pairs:
            if k in result:
                raise ValueError(f"duplicate JSON key {k}")
            result[k] = v
        return result
    return json.loads(path.read_text(encoding="utf-8"), object_pairs_hook=unique)


def norm(root, name):
    if not isinstance(name, str) or not name or Path(name).is_absolute() or "\\" in name:
        raise ValueError(f"invalid path {name!r}")
    p = (root / name).resolve()
    if not p.is_relative_to(root.resolve()) or p.relative_to(root.resolve()).as_posix() != name:
        raise ValueError(f"unsafe or noncanonical path {name}")
    if not p.is_file():
        raise ValueError(f"missing registered file {name}")
    return name


def sql_includes(root, name, stack=()):
    if name in stack:
        raise ValueError(f"recursive SQL include: {name}")
    path = root / norm(root, name)
    result = {name}
    for ref in INCLUDE.findall(path.read_text(encoding="utf-8")):
        dest = (path.parent / ref.strip("'\"")).resolve()
        if not dest.is_relative_to(root.resolve()):
            raise ValueError(f"SQL include escapes repository: {name} -> {ref}")
        result.update(sql_includes(root, dest.relative_to(root.resolve()).as_posix(), (*stack, name)))
    return result


def technical_manifest(root, plan):
    inv = load_json(root / INVENTORY)
    registered = {INVENTORY.as_posix()}
    for group in ("openapi", "schemas", "sql"):
        base = DATA if group == "sql" else INVENTORY.parent
        for paths in inv[group].values():
            registered.update((base / p).as_posix() for p in paths)
    registered.update(plan["other_technical_files"])
    for phase in ("offline", "sql"):
        for step in plan[phase]:
            registered.update(step.get("paths", []))
            if "path" in step:
                registered.add(step["path"])
    for name in registered:
        norm(root, name)
    return registered


def linked_files(root):
    links = set()
    for doc in root.rglob("*.md"):
        if CONTROL_DIRS.intersection(doc.relative_to(root).parts):
            continue
        if doc.name == "repository-storage-audit.md":
            continue
        for match in LINK.finditer(doc.read_text(encoding="utf-8")):
            u = urlsplit(match[1] or match[2])
            if not u.scheme and not u.netloc and u.path:
                p = (doc.parent / unquote(u.path)).resolve()
                if p.is_relative_to(root.resolve()):
                    links.add(p.relative_to(root.resolve()).as_posix())
    return links


def validate_graphics(root=ROOT):
    from xml.etree import ElementTree as ET
    from normalize_svg import SVG, convert
    errors = []
    try:
        pairs = load_json(root / "tools/documentation/diagram-pairs.json")
        actual = {p.relative_to(root).as_posix() for p in (root / "docs").rglob("*.mmd")
                  if "originals" not in p.parts}
        seen = set()
        for pair in pairs:
            source = norm(root, pair["source"])
            render = norm(root, pair["render"])
            if source in seen:
                errors.append(f"Duplicate graphic pair: {source}")
            seen.add(source)
            if str(Path(source).with_suffix(".svg")) != render:
                errors.append(f"Wrong source/render pair: {source} -> {render}")
            for name, key in ((source, "source_sha256"), (render, "render_sha256")):
                if hashlib.sha256((root / name).read_bytes()).hexdigest() != pair[key]:
                    errors.append(f"Graphic pair hash mismatch: {name}")
            svg_tree = ET.parse(root / render)
            if svg_tree.find(f".//{{{SVG}}}foreignObject") is not None:
                errors.append(f"Nonportable HTML label in active SVG: {render}")
            legacy_fields = {"legacy_blob", "legacy_sha256", "portable_labels"}
            converted = any("portable-svg-label" in n.get("class", "").split()
                            for n in svg_tree.getroot().iter())
            if converted and not legacy_fields <= pair.keys():
                errors.append(f"Converted SVG requires historical Git provenance: {render}")
            if "legacy_render" in pair:
                errors.append(f"Working-tree SVG backup registration is forbidden: {render}")
            if legacy_fields.intersection(pair):
                if not legacy_fields <= pair.keys():
                    errors.append(f"Incomplete historical Git SVG provenance: {render}")
                    continue
                blob = pair["legacy_blob"]
                if not isinstance(blob, str) or not re.fullmatch(r"[0-9a-f]{40}", blob):
                    errors.append(f"Invalid historical Git SVG blob: {render}")
                    continue
                try:
                    raw = subprocess.check_output(
                        ["git", "-C", str(root), "cat-file", "blob", blob],
                        stderr=subprocess.PIPE)
                except (OSError, subprocess.CalledProcessError):
                    errors.append(f"Historical Git SVG blob unavailable (full Git history required): {blob} -> {render}")
                    continue
                if hashlib.sha256(raw).hexdigest() != pair["legacy_sha256"]:
                    errors.append(f"Historical Git SVG checksum mismatch: {blob} -> {render}")
                    continue
                regenerated, count = convert(raw)
                if regenerated != (root / render).read_bytes() or count != pair["portable_labels"]:
                    errors.append(f"Portable rendering is not reproducible from historical Git SVG: {render}")
        if seen != actual:
            for name in sorted(seen ^ actual):
                errors.append(f"Missing/unregistered diagram pair: {name}")
        historical = set()
        for item in load_json(root / "tools/documentation/historical-diagrams.json"):
            name = norm(root, item["path"])
            if name in historical:
                errors.append(f"Duplicate historical material registration: {name}")
            historical.add(name)
            if ("originals" not in Path(name).parts
                    or Path(name).name.endswith("-html-labels-original.svg")
                    or hashlib.sha256((root / name).read_bytes()).hexdigest() != item["sha256"]):
                errors.append(f"Historical material invalid or changed: {name}")
        actual_historical = {p.relative_to(root).as_posix() for p in (root / "docs").rglob("*")
                             if p.is_file() and "originals" in p.parts}
        for name in sorted(actual_historical - historical):
            errors.append(f"Unregistered historical material or redundant SVG backup: {name}")
        usages = {}
        ext = {".mmd", ".puml", ".drawio", ".svg", ".png", ".jpg", ".jpeg", ".webp"}
        for doc in (root / "docs").rglob("*.md"):
            for match in LINK.finditer(doc.read_text(encoding="utf-8")):
                u = urlsplit(match[1] or match[2])
                if u.scheme or u.netloc or not u.path:
                    continue
                p = (doc.parent / unquote(u.path)).resolve()
                if p.suffix.lower() in ext and "originals" not in p.parts and p.is_relative_to(root / "docs"):
                    usages.setdefault(p, set()).add(doc.parent)
        for p, parents in usages.items():
            common = Path(os.path.commonpath(parents))
            if p.parent != common / "images":
                errors.append(f"Graphic outside nearest common parent: {p.relative_to(root)} expected {common.relative_to(root)}/images/")
    except (OSError, ValueError, KeyError, TypeError, ET.ParseError) as e:
        errors.append(f"Graphic integrity: {e}")
    return errors


def validate_plan(root=ROOT, workflow=True):
    errors = []
    try:
        plan = load_json(root / PLAN)
        if set(plan) != {"offline", "sql", "other_technical_files"}:
            raise ValueError("unexpected CI plan keys")
        if not isinstance(plan["other_technical_files"], dict) or not all(isinstance(v, str) and v.strip() for v in plan["other_technical_files"].values()):
            raise ValueError("other technical files need explicit purpose")
        found = {"offline": set(), "sql": set()}
        loaded = set()
        dbs = {"postgres"}
        for phase in ("offline", "sql"):
            for step in plan[phase]:
                kind = step.get("kind")
                if kind == "python" and set(step) == {"kind", "path", "args"}:
                    path = norm(root, step["path"])
                    if not path.endswith(".py") or not isinstance(step["args"], list) or not all(isinstance(s, str) for s in step["args"]):
                        raise ValueError(f"invalid Python step {step}")
                    if path in found[phase]:
                        raise ValueError(f"duplicate test step {path}")
                    found[phase].add(path)
                elif phase == "sql" and kind == "setup" and set(step) == {"kind", "database", "paths"}:
                    db = step["database"]
                    if not re.fullmatch(r"b2b_[a-z0-9_]+", db) or db in dbs or not step["paths"]:
                        raise ValueError(f"invalid database setup {step}")
                    dbs.add(db)
                    for path in step["paths"]:
                        if not path.startswith(DATA.as_posix() + "/") or not path.endswith((".sql", ".psql")):
                            raise ValueError(f"invalid DDL setup path {path}")
                        loaded.update(sql_includes(root, path))
                elif phase == "sql" and kind == "sql" and set(step) == {"kind", "database", "path"}:
                    path = norm(root, step["path"])
                    if step["database"] not in dbs or not path.endswith((".sql", ".psql")):
                        raise ValueError(f"invalid SQL step {step}")
                    if path in found[phase]:
                        raise ValueError(f"duplicate SQL step {path}")
                    found[phase].add(path)
                    loaded.update(sql_includes(root, path))
                else:
                    raise ValueError(f"invalid CI step: {step}")
        if found["offline"] & found["sql"]:
            raise ValueError("test registered in multiple phases")
        test_roots = [root / "docs/03-functional-requirements/scripts",
                      root / "docs/10-testing-and-acceptance/scripts"]
        tests = {p.relative_to(root).as_posix() for d in test_roots for p in d.rglob("*")
                 if p.is_file() and p.suffix.lower() in {".sql", ".psql", ".py", ".sh", ".ps1", ".js"}}
        tests.update(p.relative_to(root).as_posix() for p in (root / "tools/documentation").glob("test_*.py"))
        registered_tests = found["offline"] | found["sql"]
        for p in sorted(tests - registered_tests):
            errors.append(f"Unregistered executable test: {p}")
        must_run = {"tools/documentation/validate.py", "tools/documentation/validate_inventory.py",
                    "tools/documentation/test_validate.py", "tools/documentation/test_validate_inventory.py"}
        if not must_run <= found["offline"]:
            errors.append("Required validators and regression tests must be executed in offline job")
        inv = load_json(root / INVENTORY)
        baseline = {(DATA / p).as_posix() for p in inv["sql"]["baseline"]}
        for p in sorted(baseline - loaded):
            errors.append(f"Baseline DDL not executed by plan: {p}")

        # Independent discovery includes technical formats anywhere in the repository,
        # not just contract folders. Explicitly registered tooling/configuration has a purpose.
        known = technical_manifest(root, plan)
        actual = {p.relative_to(root).as_posix() for p in root.rglob("*") if p.is_file()
                  and p.suffix.lower() in TECH_EXT and not CONTROL_DIRS.intersection(p.relative_to(root).parts)}
        for p in sorted(actual - known):
            errors.append(f"Unregistered technical artifact: {p}")
        for p in sorted(known - actual):
            errors.append(f"Registration outside discovered technical formats: {p}")
        links = linked_files(root)
        for p in sorted(actual - links):
            errors.append(f"Technical artifact lacks documented purpose/link: {p}")
        if workflow:
            errors.extend(validate_workflow(root))
        errors.extend(validate_graphics(root))
    except (OSError, ValueError, KeyError, TypeError) as e:
        errors.append(str(e))
    return errors


def validate_workflow(root):
    import yaml
    class UniqueLoader(yaml.BaseLoader):
        pass
    def mapping(loader, node):
        result = {}
        for k, v in loader.construct_pairs(node, deep=True):
            if k in result:
                raise ValueError(f"duplicate workflow key {k}")
            result[k] = v
        return result
    UniqueLoader.add_constructor(yaml.resolver.BaseResolver.DEFAULT_MAPPING_TAG, mapping)
    errors = []
    try:
        w = yaml.load((root / WORKFLOW).read_text(encoding="utf-8"), Loader=UniqueLoader)
        for event in ("push", "pull_request"):
            rule = w["on"].get(event)
            if rule != {"branches": ["main"]}:
                errors.append(f"CI {event} must independently cover all changes to main")
        jobs = w["jobs"]
        for job, phase in (("validate", "offline"), ("technical-sql-regressions", "sql")):
            j = jobs[job]
            if j.get("if") or j.get("continue-on-error", "false") != "false":
                errors.append(f"Mandatory job can be bypassed: {job}")
            checkouts = [x for x in j["steps"] if x.get("uses", "").startswith("actions/checkout@")]
            if len(checkouts) != 1 or checkouts[0].get("with", {}).get("fetch-depth") != "0":
                errors.append(f"Full Git history checkout required: {job}")
            runs = [x for x in j["steps"] if x.get("run") == f"python tools/documentation/run_checks.py {phase}"]
            if len(runs) != 1 or any(x.get("if") or x.get("continue-on-error", "false") != "false" for x in runs):
                errors.append(f"Mandatory CI runner missing or bypassable: {job}")
    except (OSError, ValueError, KeyError, TypeError, yaml.YAMLError) as e:
        errors.append(f"Invalid workflow: {e}")
    return errors


def run_phase(phase, root=ROOT):
    errors = validate_plan(root)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    plan = load_json(root / PLAN)
    failed = []
    completed = set()
    def execute(args):
        print(f"::group::{args}", flush=True)
        result = subprocess.run(args, cwd=root).returncode
        print(f"CHECK {'PASS' if result == 0 else 'FAIL'}: {args}\n::endgroup::", flush=True)
        if result:
            failed.append(str(args))
        return result == 0
    def psql(db, path):
        if execute(["psql", "-X", "-v", "ON_ERROR_STOP=1", "--dbname", db, "--file", path]):
            completed.update(sql_includes(root, path))
    for step in plan[phase]:
        if step["kind"] == "python":
            if execute([sys.executable, step["path"], *step["args"]]):
                completed.add(step["path"])
        elif step["kind"] == "setup":
            if execute(["createdb", step["database"]]):
                for path in step["paths"]:
                    psql(step["database"], path)
        else:
            psql(step["database"], step["path"])
    expected = {step["path"] for step in plan[phase] if step["kind"] in {"python", "sql"}}
    if phase == "sql":
        expected.update((DATA / p).as_posix() for p in load_json(root / INVENTORY)["sql"]["baseline"])
    missing = expected - completed
    if missing:
        print("Missing successful execution: " + "\n".join(sorted(missing)), file=sys.stderr)
    print(f"Execution coverage {len(expected & completed)}/{len(expected)}; phase={phase}", flush=True)
    return int(bool(failed or missing))


if __name__ == "__main__":
    if len(sys.argv) != 2 or sys.argv[1] not in {"offline", "sql", "check"}:
        raise SystemExit("usage: run_checks.py {offline|sql|check}")
    if sys.argv[1] == "check":
        errors = validate_plan()
        print("\n".join(errors) if errors else "PASS: independent inventory and CI execution coverage")
        raise SystemExit(bool(errors))
    raise SystemExit(run_phase(sys.argv[1]))
