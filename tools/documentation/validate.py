#!/usr/bin/env python3
"""Read-only structural checks. Run from repository root."""
import re
from pathlib import Path
from urllib.parse import unquote
import sys

root = Path(__file__).resolve().parents[2]
errors = []
def require(ok, message):
    if not ok:
        errors.append(message)
for agent in (root / ".agents/agents").glob("*.md"):
    refs = re.findall(r"\.\./skills/([^/]+)/SKILL\.md", agent.read_text(encoding="utf-8"))
    require(bool(refs), "Agent has no skills: " + agent.name)
    for ref in refs:
        require((root / ".agents/skills" / ref / "SKILL.md").is_file(), "Missing skill: " + ref)
docs = root / "docs"
service_dirs = {"images", "scripts", "contracts"}
numbered_name = re.compile(r"^(\d{2}(?:\.\d{2})*)-[a-z0-9]+(?:-[a-z0-9]+)*$")
def check_document(p, numbered=True):
    try:
        content = p.read_text(encoding="utf-8")
    except UnicodeError:
        require(False, "Document must be UTF-8: " + str(p))
        return
    lines = content.splitlines()
    heading_idx = next((i for i, line in enumerate(lines) if line.startswith("# ")), None)
    require(heading_idx is not None, "Missing document heading: " + str(p))
    if heading_idx is None:
        return
    if numbered and p.is_relative_to(docs):
        require(bool(re.search(r"[А-Яа-яЁё]", lines[heading_idx])), "Document heading must be in Russian: " + str(p))
        if p.name == "README.md":
            # A substantive sentence (including a bullet of domain rules) must
            # remain after excluding headings, navigation, and Markdown links.
            prose = [inline_link.sub("", re.sub(r"^\s*[-*+]\s+", "", line.strip())).strip()
                     for _, line in markdown_lines(content)]
            require(any(len(line) >= 30 and re.search(r"[А-Яа-яЁё]", line)
                        and not re.match(r"^(?:#|\[|\||>|\*\*|<|[-]{3}|\d+[.)]\s)", line) for line in prose),
                    "README has no substantive domain content: " + str(p))
            targets = {unquote(m.group(2) or m.group(3)).split("#", 1)[0].removeprefix("./")
                       for _, line in markdown_lines(content) for m in inline_link.finditer(line)}
            for child in p.parent.iterdir():
                if child == p or child.name in service_dirs:
                    continue
                target = child.name + "/README.md" if child.is_dir() else child.name
                if child.is_dir() or child.suffix == ".md":
                    require(target in targets, "README lacks direct child link: " + str(p) + " -> " + target)
    if p != root / "README.md":
        name = p.parent.name if p.name == "README.md" else p.stem
        match = numbered_name.fullmatch(name)
        if numbered and match:
            require(bool(re.match(r"^# " + re.escape(match[1]) + r"(?:[.\s]|$)", lines[heading_idx])), "Heading numbering mismatch: " + str(p))
        parent_link = "../README.md" if p.name == "README.md" else "README.md"
        next_line = next((line.strip() for line in lines[heading_idx + 1:] if line.strip()), "")
        require(bool(re.fullmatch(r"\[[^\]]+\]\(" + re.escape(parent_link) + r"\)", next_line)), "Missing immediate parent link: " + str(p))
        parent = (p.parent / parent_link).resolve()
        require(parent.is_file(), "Missing parent README: " + str(p))
        if parent.is_file():
            if parent == root / "README.md":
                parent_title = "На главную"
            elif parent == docs / "README.md":
                parent_title = "Проектная документация"
            else:
                parent_title = next((line[2:].strip() for line in parent.read_text(encoding="utf-8").splitlines() if line.startswith("# ")), "")
            require(bool(parent_title) and next_line == f"[← {parent_title}]({parent_link})", "Incorrect parent link title: " + str(p))
require(docs.is_dir(), "Missing docs/")
require((root / "README.md").is_file(), "Missing root README.md")
def check_structure():
    if docs.exists():
        require((docs / "README.md").is_file(), "Missing docs/README.md")
        if (docs / "README.md").is_file():
            check_document(docs / "README.md")
        for p in docs.rglob("*"):
            if p == docs / "README.md":
                continue
            if service_dirs.intersection(p.relative_to(docs).parts):
                continue
            if p.is_dir():
                require((p / "README.md").is_file(), "Missing README: " + str(p))
            elif p.suffix != ".md":
                continue
            if p.name != "README.md":
                name = p.name if p.is_dir() else p.stem
                match = numbered_name.fullmatch(name)
                require(bool(match), "Invalid numbered name: " + str(p))
                if match:
                    if p.parent == docs:
                        require("." not in match[1], "Invalid first-level numbering: " + str(p))
                    else:
                        parent = numbered_name.fullmatch(p.parent.name)
                        require(bool(parent and match[1].rsplit(".", 1)[0] == parent[1]), "Invalid hierarchy: " + str(p))
            if p.is_file():
                check_document(p)
        # Document numbering is contiguous among actual siblings; identifiers
        # W, FR, ADR, B and M are not document numbers.
        for parent in [docs] + [p for p in docs.rglob("*") if p.is_dir()]:
            if service_dirs.intersection(parent.relative_to(docs).parts):
                continue
            indices = []
            for child in parent.iterdir():
                if child.name in service_dirs or child.name == "README.md":
                    continue
                if not child.is_dir() and child.suffix != ".md":
                    continue
                match = numbered_name.fullmatch(child.name if child.is_dir() else child.stem)
                if match:
                    indices.append(int(match[1].rsplit(".", 1)[-1]))
            require(sorted(indices) == list(range(1, len(indices) + 1)), "Non-contiguous or duplicate sibling numbering: " + str(parent))
project_management = root / "project-management"
require(project_management.is_dir(), "Missing project-management/")
if project_management.exists():
    require((project_management / "README.md").is_file(), "Missing project-management/README.md")
    for p in project_management.rglob("*"):
        if p.is_dir():
            require((p / "README.md").is_file(), "Missing README: " + str(p))
        elif p.suffix == ".md":
            check_document(p, numbered=False)

# Check every Markdown file, including root and agent instructions.
import ast
import html
import os
import shlex
import unicodedata
from functools import lru_cache
from urllib.parse import urlsplit

link_number = re.compile(r"^\s*(?:←\s*)?(?:\*\*|__)?(?:раздел[а-я]*\s+)?(\d{2}(?:\.\d{2})*)(?=[.\s:—–-]|$)", re.I)
heading_pattern = re.compile(r"^ {0,3}(#{1,6})[ \t]+(.+?)\s*#*\s*$")
inline_link = re.compile(r"!?\[((?:[^\[\]\n]|\[[^\]\n]*\])*)\]\(\s*(?:<([^>]+)>|([^\s)]+))(?:\s+[\"'][^\"']*[\"'])?\s*\)")
reference_def = re.compile(r"^ {0,3}\[([^\]]+)\]:\s*(?:<([^>]+)>|([^\s]+))")
reference_link = re.compile(r"!?\[([^\]\n]+)\]\[([^\]\n]*)\]")
explicit_id = re.compile(r"<[A-Za-z][^>]*?\s(?:id|name)\s*=\s*[\"']([^\"']+)[\"']", re.I)
# Keep the legacy repository alias recognizable so stale URLs cannot bypass the rule.
repo_aliases = {"b2bplatform", "b2bplatform_new"}
repo_name = os.environ.get("GITHUB_REPOSITORY", "RomanVBoytsun/B2BPlatform").casefold().split("/")
if len(repo_name) == 2:
    repo_aliases.add(repo_name[1])
repo_owner = repo_name[0]

def markdown_lines(content):
    fence = None
    for lineno, line in enumerate(content.splitlines(), 1):
        match = re.match(r"^ {0,3}(`{3,}|~{3,})(.*)$", line)
        if fence:
            if match and match[1][0] == fence[0] and len(match[1]) >= len(fence) and not match[2].strip():
                fence = None
            continue
        if match:
            fence = match[1]
            continue
        yield lineno, line

def heading_slug(title):
    title = re.sub(r"!?\[([^\]]+)\]\([^)]*\)", r"\1", title)
    title = re.sub(r"<[^>]+>", "", title)
    title = html.unescape(title).replace("`", "").replace("*", "")
    return "".join(c for c in title.lower() if c in "-_ " or unicodedata.category(c)[0] in "LMN").replace(" ", "-")

@lru_cache(maxsize=None)
def anchors(path):
    result, stack, used = {}, [], set()
    lines = list(markdown_lines(path.read_text(encoding="utf-8")))
    for i, (_, line) in enumerate(lines):
        for anchor in explicit_id.findall(line):
            enclosing = stack[-1][1] if stack else None
            if re.fullmatch(r"\s*<a\b[^>]*></a>\s*", line, re.I):
                next_line = next((text for _, text in lines[i+1:] if text.strip()), "")
                next_heading = heading_pattern.match(next_line)
                next_number = link_number.match(next_heading[2]) if next_heading else None
                if next_number:
                    enclosing = next_number[1]
            result[html.unescape(anchor)] = enclosing
        match = heading_pattern.match(line)
        if not match:
            continue
        level, title = len(match[1]), match[2]
        while stack and stack[-1][0] >= level:
            stack.pop()
        number = link_number.match(title)
        enclosing = number[1] if number else (stack[-1][1] if stack else None)
        stack.append((level, enclosing))
        base = heading_slug(title)
        slug, suffix = base, 0
        while slug in used:
            suffix += 1
            slug = f"{base}-{suffix}"
        used.add(slug)
        result[slug] = enclosing
    return result

def location(path, lineno):
    return f"{path.relative_to(root)}:{lineno}"

def check_link(path, lineno, label, target):
    where = location(path, lineno)
    target = html.unescape(target)
    try:
        parsed = urlsplit(target)
    except ValueError:
        require(False, f"Invalid link: {where} -> {target}")
        return
    if parsed.scheme or parsed.netloc:
        parts = parsed.path.strip("/").split("/")
        if parsed.hostname in {"github.com", "www.github.com", "raw.githubusercontent.com", "api.github.com"}:
            if parsed.hostname == "api.github.com" and parts[:1] == ["repos"]:
                parts = parts[1:]
            if len(parts) >= 2 and parts[0].casefold() == repo_owner and parts[1].casefold() in repo_aliases:
                require(False, f"Internal link must be relative: {where} -> {target}")
        return
    if target.startswith("/"):
        require(False, f"Internal link must be relative: {where} -> {target}")
        return
    destination = (path.parent / unquote(parsed.path)).resolve() if parsed.path else path
    if not destination.is_relative_to(root):
        require(False, f"Link escapes repository: {where} -> {target}")
        return
    if not destination.exists():
        require(False, f"Missing link target: {where} -> {target}")
        return
    if destination.is_dir():
        destination /= "README.md"
        if not destination.is_file():
            # A link to a non-document technical directory is valid without an anchor.
            require(not parsed.fragment, f"Missing anchor target: {where} -> {target}")
            return
    if destination.suffix.lower() != ".md":
        return
    anchor = unquote(parsed.fragment)
    section = None
    if anchor:
        available = anchors(destination)
        require(anchor in available, f"Missing anchor: {where} -> {target}")
        section = available.get(anchor)
    number = link_number.match(label)
    if number and destination.is_relative_to(docs):
        name = destination.parent.name if destination.name == "README.md" else destination.stem
        expected = numbered_name.fullmatch(name)
        if expected:
            require(number[1] == expected[1] or (section == number[1] and (destination == path or number[1].startswith(expected[1] + "."))),
                    f"Cross-reference number mismatch: {where} -> {target}: {number[1]} (expected {expected[1]})")

def check_markdown(path):
    content = path.read_text(encoding="utf-8")
    if path.is_relative_to(docs):
        fence = None
        for lineno, line in enumerate(content.splitlines(), 1):
            match = re.match(r"^ {0,3}(`{3,}|~{3,})(.*)$", line)
            if not match:
                continue
            if fence:
                if match[1][0] == fence[0] and len(match[1]) >= len(fence) and not match[2].strip():
                    fence = None
            else:
                fence = match[1]
                require(not re.match(r"^\s*(mermaid|plantuml)(?:\s|$)", match[2], re.I),
                        "Embedded diagram must be stored as source and rendering: " + location(path, lineno))
    lines = list(markdown_lines(content))
    definitions = {}
    for lineno, line in lines:
        match = reference_def.match(line)
        if match:
            definitions[match[1].casefold()] = match[2] or match[3]
            check_link(path, lineno, match[1], match[2] or match[3])
    for lineno, line in lines:
        if reference_def.match(line):
            continue
        # Markdown links inside inline code are examples, not navigation.
        stripped = re.sub(r"(?<!`)(`+).*?\1(?!`)", "", line)
        for match in inline_link.finditer(stripped):
            check_link(path, lineno, match[1], match[2] or match[3])
        for match in reference_link.finditer(stripped):
            key = (match[2] or match[1]).casefold()
            if key in definitions:
                check_link(path, lineno, match[1], definitions[key])
        for match in re.finditer(r"<(?:a|img)\b[^>]*?\s(?:href|src)\s*=\s*([\"'])(.*?)\1", stripped, re.I):
            check_link(path, lineno, "", match[2])
        for match in re.finditer(r"https?://(?:github\.com|raw\.githubusercontent\.com|api\.github\.com)/[^\s<>\"')]+", stripped, re.I):
            # Bare GitHub URLs are autolinks too. Inline links were checked above.
            if not any(m.start() <= match.start() < m.end() for m in inline_link.finditer(stripped)):
                check_link(path, lineno, "", match[0].rstrip(".,;"))
        # Also detect prose/code-span references to the removed controls directory.
        for target in re.findall(r"(?<![\w.-])\.migration/[\w./-]+", line):
            target = target.rstrip(".")
            require((root / target).exists(), f"Missing control material: {location(path, lineno)} -> {target}")

source_ext = {".mmd", ".puml", ".drawio"}
render_ext = {".svg", ".png", ".jpg", ".jpeg", ".webp"}
graphic_ext = source_ext | render_ext
def check_graphics():
    from xml.etree import ElementTree
    active_mermaid = {}
    for path in docs.rglob("*"):
        if not path.is_file():
            continue
        if path.suffix.lower() not in graphic_ext:
            continue
        parts = path.relative_to(docs).parts
        require("images" in parts, f"Graphic outside images/: {path.relative_to(root)}")
        if "originals" in parts:
            require("images" in parts and parts.index("originals") == parts.index("images") + 1,
                    f"Original outside images/originals/: {path.relative_to(root)}")
            continue
        valid_name = re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", path.stem)
        require(bool(valid_name), f"Invalid graphic filename: {path.relative_to(root)}")
        if path.suffix.lower() == ".mmd":
            normalized = "\n".join(line.strip() for line in path.read_text(encoding="utf-8").splitlines() if line.strip())
            other = active_mermaid.setdefault(normalized, path)
            require(other == path, f"Duplicate active Mermaid source: {other.relative_to(root)} and {path.relative_to(root)}")
        if path.suffix.lower() == ".svg":
            try:
                require(ElementTree.parse(path).getroot().tag.rsplit("}", 1)[-1] == "svg",
                        f"Invalid SVG root: {path.relative_to(root)}")
            except ElementTree.ParseError:
                require(False, f"Malformed SVG: {path.relative_to(root)}")
        if path.suffix.lower() in source_ext:
            require(any(path.with_suffix(ext).is_file() for ext in render_ext),
                    f"Diagram source has no same-name rendering: {path.relative_to(root)}")
    for path in docs.rglob("assets"):
        if path.is_dir():
            require(not any(p.is_file() and p.suffix.lower() in graphic_ext for p in path.rglob("*")),
                    f"Graphics in assets/ instead of images/: {path.relative_to(root)}")

# Validate static repository paths without importing or installing technical scripts.
# Dynamic paths must also be exercised by their existing technical tests in CI.
script_ext = {".py", ".sql", ".psql", ".sh", ".ps1", ".js"}
numbered_path = re.compile(r"^(?:\.{1,2}/)*(?:docs/)?\d{2}(?:\.\d{2})*-[a-z0-9-]+(?:/[^\s]+)?$")
def check_script(path):
    content = path.read_text(encoding="utf-8")
    for lineno, line in enumerate(content.splitlines(), 1):
        for target in re.findall(r"(?<![\w.-])\.migration/[\w./-]+", line):
            require((root / target.rstrip(".")).exists(), f"Missing control material: {location(path, lineno)} -> {target}")
    def check_path(value, lineno, strict=True):
        if not isinstance(value, str) or not numbered_path.fullmatch(value):
            return
        if any(c in value for c in "*?[]{}$"):
            return
        value = value.strip("/")
        # Static paths in scripts may be relative to __file__, a parent of it,
        # or the repository root. No guessing by basename alone.
        bases = [path.parent, *path.parents, root]
        if not strict:
            value = value.rsplit("/", 1)[0] if "/" in value and Path(value).suffix else value
        require(any((base / value).resolve().is_relative_to(root) and (base / value).exists() for base in bases),
                f"Missing script path: {location(path, lineno)} -> {value}")
    if path.suffix == ".py":
        try:
            tree = ast.parse(content, filename=str(path))
        except SyntaxError as error:
            require(False, f"Invalid Python syntax: {path.relative_to(root)}:{error.lineno}: {error.msg}")
            return
        # Resolve statically known pathlib expressions (including split paths)
        # without executing project scripts or treating generated files as inputs.
        known = {"__file__": path}
        def evaluate(node):
            if isinstance(node, ast.Constant) and isinstance(node.value, (str, int)):
                return node.value
            if isinstance(node, ast.Name):
                return known.get(node.id)
            if isinstance(node, ast.BinOp) and isinstance(node.op, ast.Div):
                base, child = evaluate(node.left), evaluate(node.right)
                if isinstance(base, Path) and isinstance(child, str):
                    return base / child
            if isinstance(node, ast.Attribute):
                base = evaluate(node.value)
                if isinstance(base, Path) and node.attr in {"parent", "parents"}:
                    return getattr(base, node.attr)
            if isinstance(node, ast.Subscript):
                base, index = evaluate(node.value), evaluate(node.slice)
                if type(base).__name__ == "_PathParents" and isinstance(index, int):
                    try:
                        return base[index]
                    except IndexError:
                        return None
            if isinstance(node, ast.Call):
                args = [evaluate(arg) for arg in node.args]
                if ((isinstance(node.func, ast.Name) and node.func.id == "Path") or
                        (isinstance(node.func, ast.Attribute) and node.func.attr == "Path")):
                    if len(args) == 1 and isinstance(args[0], (str, Path)):
                        return Path(args[0])
                if isinstance(node.func, ast.Attribute):
                    base = evaluate(node.func.value)
                    if isinstance(base, Path):
                        if node.func.attr == "resolve" and not args:
                            return base.resolve()
                        if node.func.attr in {"with_name", "joinpath", "with_suffix"} and all(isinstance(arg, str) for arg in args):
                            try:
                                return getattr(base, node.func.attr)(*args)
                            except (TypeError, ValueError):
                                return None
            return None

        # Track only known literal and pathlib assignments in source order.
        for node in sorted(ast.walk(tree), key=lambda n: (getattr(n, "lineno", 0), getattr(n, "col_offset", 0))):
            if isinstance(node, ast.Assign):
                value = evaluate(node.value)
                for target in node.targets:
                    if isinstance(target, ast.Name):
                        if value is not None:
                            known[target.id] = value
                        else:
                            known.pop(target.id, None)
            if isinstance(node, ast.Call) and isinstance(node.func, ast.Attribute) and node.func.attr in {"read_text", "read_bytes", "open"}:
                target = evaluate(node.func.value)
                if isinstance(target, Path) and target.is_absolute() and target.is_relative_to(root):
                    if node.func.attr != "open" or not node.args or evaluate(node.args[0]) in {"r", "rb", "rt"}:
                        require(target.is_file(), f"Missing script input: {location(path, node.lineno)} -> {target.relative_to(root)}")
        path_nodes = set()
        for node in ast.walk(tree):
            if isinstance(node, ast.BinOp) and isinstance(node.op, ast.Div):
                path_nodes.add(node.right)
            if isinstance(node, ast.Call) and ((isinstance(node.func, ast.Name) and node.func.id == "Path") or
                    (isinstance(node.func, ast.Attribute) and node.func.attr in {"Path", "joinpath", "with_name"})):
                path_nodes.update(node.args)
        for node in ast.walk(tree):
            if isinstance(node, ast.Constant) and isinstance(node.value, str):
                check_path(node.value, node.lineno, strict=node in path_nodes)
    else:
        for lineno, line in enumerate(content.splitlines(), 1):
            if path.suffix in {".sql", ".psql"}:
                match = re.match(r"\s*\\(ir|include_relative|i|include)\s+(.+)", line)
                if match:
                    try:
                        target = shlex.split(match[2])[0]
                    except (ValueError, IndexError):
                        require(False, f"Invalid SQL include: {location(path, lineno)}")
                        continue
                    if not target.startswith((":", "$")):
                        base = path.parent if match[1] in {"ir", "include_relative"} else root
                        require((base / target).is_file(), f"Missing SQL include: {location(path, lineno)} -> {target}")
            for value in re.findall(r"[\w./-]+", line):
                if "/" in value:
                    check_path(value, lineno)

def check_canonical_technical_storage():
    """Detect exact duplicate technical prose and SQL indexes, not semantic equivalence."""
    technical = docs / "07-technical-specification"
    data = technical / "07.03-data-and-storage"
    paragraphs = {}
    for folder in technical.glob("07.0[234]-*"):
        for path in folder.glob("*.md"):
            content = path.read_text(encoding="utf-8")
            # Ignore navigation, tables, code, headings and inline cross-references.
            prose = "\n".join(line for _, line in markdown_lines(content))
            for paragraph in re.split(r"\n\s*\n", prose):
                if paragraph.startswith(("#", "|", "![", "[", "<", "- ", "* ", ">")):
                    continue
                key = " ".join(inline_link.sub("", paragraph).split())
                if len(key) <= 150:
                    continue
                other = paragraphs.setdefault(key, path)
                require(other == path, f"Duplicate technical rule: {other.relative_to(root)} and {path.relative_to(root)}")
    if data.is_dir():
        indexes = re.compile(r"(?is)\bCREATE\s+(?:UNIQUE\s+)?INDEX\s+[^;]+;")
        ddl = {}
        for path in (data / "scripts/baseline").glob("*.sql"):
            for statement in indexes.findall(path.read_text(encoding="utf-8")):
                ddl[" ".join(statement.split())] = path
        for path in data.glob("*.md"):
            content = path.read_text(encoding="utf-8")
            for body in re.findall(r"(?ms)^ {0,3}```sql[ \t]*\n(.*?)^ {0,3}```[ \t]*$", content):
                for statement in indexes.findall(body):
                    canonical = ddl.get(" ".join(statement.split()))
                    require(canonical is None, f"Duplicate executable SQL index in documentation: {path.relative_to(root)}")
    for path in docs.rglob("*.md"):
        content = path.read_text(encoding="utf-8")
        require("Technical contract validation" not in content,
                f"Obsolete workflow reference: {path.relative_to(root)}")
        require(not re.search(r"open-questions\.md#q-011(?:\b|$)", content, re.I),
                f"Closed Q-011 must reference ADR-147: {path.relative_to(root)}")

def check_ci():
    workflow = root / ".github/workflows/documentation-validation.yml"
    alternatives = list((root / ".github/workflows").glob("*.yaml")) + list((root / ".github/workflows").glob("*.yml"))
    require(bool(alternatives), "Missing CI: .github/workflows/")
    require(workflow.is_file(), "Missing required documentation validation workflow")
    if workflow.is_file():
        content = workflow.read_text(encoding="utf-8")
        require(bool(re.search(r"(?m)^  pull_request:\s*$", content)), "CI must run automatically on pull requests")
        require(bool(re.search(r"(?m)^  push:\s*$", content)), "CI must run automatically on push")
        require(bool(re.search(r"(?m)^    branches:\s*\[main\]\s*$", content)), "CI must cover main")
        require(bool(re.search(r'(?m)^\s*run_check python ["\']?tools/documentation/validate\.py["\']?\s*$', content)),
                "CI does not invoke structural validator")
        for validator in ("validate_inventory.py", "test_validate_inventory.py", "test_validate.py"):
            require(bool(re.search(r'(?m)^\s*run_check python ["\']?tools/documentation/' + re.escape(validator) + r'["\']?\s*$', content)), "CI must invoke " + validator)

check_structure()
for document in root.rglob("*.md"):
    if ".git" not in document.relative_to(root).parts:
        check_markdown(document)
check_graphics()
check_canonical_technical_storage()
for script in docs.rglob("*"):
    if script.is_dir() and script.name == "contracts":
        require(script.relative_to(docs).as_posix() == "07-technical-specification/07.04-api-and-integration-contracts/contracts", "Unexpected contracts directory: " + str(script))
    if script.is_file() and script.suffix.lower() == ".html":
        require(False, "Source HTML must be outside docs/: " + str(script))
    if script.is_file() and script.suffix in script_ext:
        parts = script.relative_to(docs).parts
        if parts[0] == "10-testing-and-acceptance":
            require(len(parts) == 4 and parts[1] == "scripts" and bool(re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", parts[2])), "Acceptance test outside component suite: " + str(script))
        if parts[0] == "07-technical-specification" and len(parts) > 1 and parts[1] == "07.08-control-and-acceptance":
            require(False, "Executable acceptance tests belong to section 10 component suites: " + str(script))
        require("scripts" in script.relative_to(docs).parts, f"Script outside scripts/: {script.relative_to(root)}")
        check_script(script)
check_ci()

print("\n".join(errors) if errors else "PASS: documentation structural checks")
sys.exit(bool(errors))
