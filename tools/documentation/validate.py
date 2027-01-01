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
service_dirs = {"images", "scripts"}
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
    # Check inline Markdown links outside fenced code; externally hosted links
    # are not a substitute for links to files in the current repository.
    fenced = False
    for line in lines:
        if line.lstrip().startswith(("```", "~~~")):
            fenced = not fenced
            continue
        if fenced:
            continue
        for match in re.finditer(r"\[[^\]]*\]\(\s*(?:<([^>]+)>|([^\s)]+))", line):
            target = match[1] or match[2]
            if target.startswith("#"):
                continue
            if re.match(r"^https?://github\.com/RomanVBoytsun/B2BPlatform_new/(?:blob|tree)/", target, re.I):
                require(False, "Internal link must be relative: " + str(p) + " -> " + target)
                continue
            if re.match(r"^[A-Za-z][A-Za-z0-9+.-]*:", target):
                continue
            if target.startswith("/"):
                require(False, "Internal link must be relative: " + str(p) + " -> " + target)
                continue
            relative = unquote(target.split("#", 1)[0])
            require((p.parent / relative).exists(), "Missing link target: " + str(p) + " -> " + target)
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
if project_management.exists():
    require((project_management / "README.md").is_file(), "Missing project-management/README.md")
    for p in project_management.rglob("*"):
        if p.is_dir():
            require((p / "README.md").is_file(), "Missing README: " + str(p))
        elif p.suffix == ".md":
            check_document(p, numbered=False)
print("\n".join(errors) if errors else "PASS: documentation structural checks")
sys.exit(bool(errors))
