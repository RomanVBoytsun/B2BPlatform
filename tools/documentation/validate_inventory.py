#!/usr/bin/env python3
"""Check exact technical-artifact inventory, classification and local contracts."""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path, PurePosixPath
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[2]
SPEC = Path("docs/07-technical-specification")
CONTRACTS = SPEC / "07.04-api-and-integration-contracts"
DATA = SPEC / "07.03-data-and-storage"
INVENTORY = CONTRACTS / "contract-inventory.json"
CATEGORIES = {
    "openapi": {"baseline", "proposal"},
    "schemas": {"baseline", "proposal"},
    "sql": {"baseline", "historical", "proposal", "upgrade", "bundle", "seed"},
}
HTTP_METHODS = {"get", "put", "post", "delete", "options", "head", "patch", "trace"}


def unique_mapping(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"duplicate key: {key}")
        result[key] = value
    return result


def read_json(path: Path):
    return json.loads(path.read_text(encoding="utf-8"), object_pairs_hook=unique_mapping,
                      parse_constant=lambda value: (_ for _ in ()).throw(ValueError(f"invalid JSON constant: {value}")))


def valid_relative(value):
    if not isinstance(value, str) or not value or "\\" in value:
        return False
    path = PurePosixPath(value)
    return not path.is_absolute() and ".." not in path.parts and path.as_posix() == value and value != "."


def files_below(base, predicate):
    return {p.relative_to(base).as_posix() for p in base.rglob("*") if p.is_file() and predicate(p)}


def category_links(readme, category):
    match = re.search(r"(?m)^### [^\n]*\(" + re.escape(category) + r"\)\s*\n(.*?)(?=^#{1,3} |\Z)", readme, re.S | re.M)
    if not match:
        raise ValueError(f"missing documented SQL category: {category}")
    return set(re.findall(r"\]\(scripts/([^\s)]+)\)", match.group(1)))


def validate_inventory(root: Path):
    errors = []
    contracts = root / CONTRACTS
    data = root / DATA
    sql_dir = data / "scripts"
    try:
        inventory = read_json(root / INVENTORY)
    except (OSError, ValueError) as e:
        return [f"Invalid contract inventory: {e}"], {}
    if not isinstance(inventory, dict) or set(inventory) != set(CATEGORIES):
        return ["Invalid inventory sections"], {}
    discovered = {
        "openapi": files_below(contracts, lambda p: p.suffix.lower() in {".yaml", ".yml"}),
        "schemas": files_below(contracts, lambda p: p.suffix.lower() == ".json" and p.name != "contract-inventory.json"),
        "sql": files_below(sql_dir, lambda p: p.suffix.lower() in {".sql", ".psql"}),
    }
    flattened = {}
    for group, categories in CATEGORIES.items():
        value = inventory[group]
        if not isinstance(value, dict) or set(value) != categories:
            errors.append(f"{group}: invalid classification categories")
            continue
        seen = {}
        for category, paths in value.items():
            if not isinstance(paths, list):
                errors.append(f"{group}/{category}: expected list")
                continue
            for path in paths:
                if not valid_relative(path):
                    errors.append(f"{group}/{category}: unsafe or invalid relative path {path!r}")
                    continue
                if path in seen:
                    errors.append(f"{group}: duplicate classification {path} ({seen[path]}, {category})")
                seen[path] = category
        flattened[group] = seen
        for path in sorted(discovered[group] - set(seen)):
            errors.append(f"{group}: unregistered file {path}")
        for path in sorted(set(seen) - discovered[group]):
            errors.append(f"{group}: manifest entry has no file {path}")
    if len(flattened) != len(CATEGORIES):
        return errors, flattened
    for group in ("openapi", "schemas"):
        for path, category in flattened[group].items():
            if not path.startswith(f"contracts/{group}/") or len(PurePosixPath(path).parts) != 3:
                errors.append(f"{group}: incorrect artifact location {path}")
            if ("-proposal." in path) != (category == "proposal"):
                errors.append(f"{group}: proposal classification mismatch {path}")
    # README documents historical/proposal/upgrade/bundle/seed designations;
    # the current official infrastructure version is also independently
    # documented in the shared-infrastructure model.
    try:
        readme = (data / "README.md").read_text(encoding="utf-8")
        for category in ("historical", "proposal", "upgrade", "bundle", "seed"):
            documented = category_links(readme, category)
            actual = {p for p, c in flattened["sql"].items() if c == category}
            for p in sorted(documented ^ actual):
                errors.append(f"SQL {category}: README classification mismatch {p}")
        shared = (data / "07.03.02-shared-infrastructure-model.md").read_text(encoding="utf-8")
        match = re.search(r"\[DDL (v\d+\.\d+\.\d+)\]\(scripts/baseline/shared-infrastructure-\1\.sql\)", shared)
        if not match:
            raise ValueError("current versioned infrastructure DDL is not documented")
        current = match.group(1)
        for path, category in flattened["sql"].items():
            version = re.fullmatch(r"shared-infrastructure-(v\d+(?:\.\d+\.\d+)?)(-upgrade)?\.sql", PurePosixPath(path).name)
            if path.startswith("seeds/"):
                expected = "seed"
            elif path.endswith(".psql"):
                expected = "bundle"
            elif path.endswith("-proposal.sql"):
                expected = "proposal"
            elif version:
                expected = ("upgrade" if version.group(2) else "baseline") if version.group(1) == current else "historical"
            elif path in category_links(readme, "historical"):
                expected = "historical"
            else:
                expected = "baseline"
            expected_folder = "seeds" if category == "seed" else category
            if len(PurePosixPath(path).parts) != 2 or PurePosixPath(path).parts[0] != expected_folder:
                errors.append(f"SQL {category}: incorrect artifact location {path}")
            if category != expected:
                errors.append(f"SQL classification mismatch: {path} is {category}, expected {expected}")
    except (OSError, ValueError) as e:
        errors.append(str(e))
    return errors, flattened


def validate_contracts(root: Path, flattened, *, full=True):
    """Strict syntax, duplicate keys, local references and operation identity."""
    import yaml
    from jsonschema import Draft202012Validator

    class StrictYamlLoader(yaml.SafeLoader):
        pass

    def strict_mapping(loader, node):
        loader.flatten_mapping(node)
        return unique_mapping(loader.construct_pairs(node, deep=True))

    StrictYamlLoader.add_constructor(yaml.resolver.BaseResolver.DEFAULT_MAPPING_TAG, strict_mapping)
    base = root / CONTRACTS
    errors, parsed, operations = [], {}, {}
    for group in ("openapi", "schemas"):
        for path, category in sorted(flattened.get(group, {}).items()):
            try:
                file = base / path
                doc = (yaml.load(file.read_text(encoding="utf-8"), Loader=StrictYamlLoader)
                       if group == "openapi" else read_json(file))
                if not isinstance(doc, dict):
                    raise ValueError("root must be an object")
                parsed[path] = (doc, category)
                if group == "schemas":
                    if doc.get("$schema") != "https://json-schema.org/draft/2020-12/schema":
                        raise ValueError("schema dialect must be Draft 2020-12")
                    Draft202012Validator.check_schema(doc)
                else:
                    if not str(doc.get("openapi", "")).startswith("3.1.") or not isinstance(doc.get("paths"), dict):
                        raise ValueError("expected OpenAPI 3.1 and paths object")
                    info = doc.get("info")
                    if not isinstance(info, dict) or not all(isinstance(info.get(k), str) and info[k] for k in ("title", "version")):
                        raise ValueError("OpenAPI info.title and info.version are required")

                    for route, methods in doc["paths"].items():
                        if not isinstance(route, str) or not route.startswith("/") or not isinstance(methods, dict):
                            raise ValueError(f"invalid path item: {route}")
                        for verb, operation in methods.items():
                            if verb not in HTTP_METHODS:
                                continue
                            if not isinstance(operation, dict):
                                raise ValueError(f"invalid operation: {verb} {route}")
                            responses = operation.get("responses")
                            if not isinstance(responses, dict) or not responses:
                                raise ValueError(f"OpenAPI responses must be a nonempty object: {verb} {route}")
                            oid = operation.get("operationId")
                            if not isinstance(oid, str) or not oid:
                                raise ValueError(f"missing operationId: {verb} {route}")
                            if oid in operations:
                                errors.append(f"Duplicate operationId {oid}: {operations[oid]} and {path} {verb} {route}")
                            operations[oid] = f"{path} {verb} {route}"
            except Exception as e:
                errors.append(f"{path}: {e}")
    def walk(node, path, source_category):
        if isinstance(node, dict):
            for key, value in node.items():
                if key == "$ref":
                    if not isinstance(value, str):
                        errors.append(f"{path}: non-string $ref")
                        continue
                    try:
                        url = urlsplit(value)
                        if url.scheme or url.netloc or url.query or url.path.startswith("/"):
                            raise ValueError("external or absolute reference forbidden")
                        target = ((base / path).parent / unquote(url.path)).resolve() if url.path else (base / path).resolve()
                        if not target.is_relative_to(base.resolve()):
                            raise ValueError("reference escapes contracts")
                        rel = target.relative_to(base.resolve()).as_posix()
                        if rel not in parsed:
                            raise ValueError("target missing or not registered")
                        destination, target_category = parsed[rel]
                        if source_category == "baseline" and target_category == "proposal":
                            raise ValueError("baseline references proposal")
                        fragment = unquote(url.fragment)
                        if fragment:
                            if not fragment.startswith("/"):
                                raise ValueError("expected JSON pointer")
                            for part in fragment.split("/")[1:]:
                                part = part.replace("~1", "/").replace("~0", "~")
                                destination = destination[int(part)] if isinstance(destination, list) else destination[part]
                    except (ValueError, KeyError, TypeError, IndexError) as e:
                        errors.append(f"{path}: invalid $ref {value}: {e}")
                else:
                    walk(value, path, source_category)
        elif isinstance(node, list):
            for value in node:
                walk(value, path, source_category)
    for path, (doc, category) in parsed.items():
        walk(doc, path, category)
    # Do not dereference any untrusted URI until the repository-local reference
    # check above succeeds. Then validate against the normative OpenAPI 3.1
    # specification using the pinned full validator, including local file refs.
    if full and not errors:
        try:
            from openapi_spec_validator import validate
        except ImportError:
            errors.append("Full OpenAPI validation requires openapi-spec-validator==0.7.2")
        else:
            for path, (doc, _) in parsed.items():
                if path in flattened.get("openapi", {}):
                    try:
                        validate(doc, base_uri=(base / path).resolve().as_uri())
                    except Exception as e:
                        errors.append(f"{path}: OpenAPI specification validation: {e}")
    return errors, len(operations)


def main():
    # An explicit local diagnostic option does NOT qualify as full CI.
    if sys.argv[1:] not in ([], ["--structural-only"]):
        raise SystemExit("usage: validate_inventory.py [--structural-only]")
    full = not sys.argv[1:]
    from run_checks import validate_plan
    errors, flattened = validate_inventory(ROOT)
    errors.extend(validate_plan(ROOT))
    count = 0
    if not errors:
        contract_errors, count = validate_contracts(ROOT, flattened, full=full)
        errors.extend(contract_errors)
    if errors:
        print("\n".join(errors))
        return 1
    print("PASS: exact technical inventory, SQL classification, strict contract syntax, local references" + (", full OpenAPI specification" if full else " (structural diagnostic only; not full OpenAPI validation)"))
    print(f"OpenAPI: {len(flattened['openapi'])}; schemas: {len(flattened['schemas'])}; SQL/PSQL: {len(flattened['sql'])}; operationId: {count}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
