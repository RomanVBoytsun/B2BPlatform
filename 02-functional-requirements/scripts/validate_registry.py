"""Cross-stage FR registry and card validation (standard library only)."""
from pathlib import Path
import re
import sys
from urllib.parse import unquote

SOURCE = "https://github.com/RomanVBoytsun/B2BPlatform/blob/main/"
RETIRED_WORK_IDS = {"W035", "W036", "W040", "W048", "W054", "W055", "W059", "W060", "W064", "W065", "W067", "W069", "W071", "W072", "W073", "W076", "W077", "W078", "W082", "W083", "W085", "W086", "W087", "W088", "W089", "W093", "W097", "W098", "W099", "W106", "W111", "W112", "W114", "W118", "W129", "W131", "W136", "W143", "W145", "W151", "W152", "W154", "W155", "W158", "W159", "W163", "W164", "W165", "W166", "W170", "W171", "W173", "W174", "W176", "W177", "W180", "W182", "W199", "W203", "W205", "W282", "W286", "W298", "W308", "W311", "W326", "W342", "W455", "W456", "W458", "W459", "W460", "W461", "W462", "W463", "W465", "W466", "W467", "W554", "W566"}
WORK_LABEL = r"W\d{3,}(?:[–-]W?\d{3,})?"
LEGACY = {f"FR-{i:03d}" for i in range(1, 63)}
FR = r"FR-\d{3,}"
W = r"\bW(\d{3,})\b"


def sections(text):
    return re.findall(r"^## (\d{2})\.", text, re.M)


def structure_ok(fr, level, text):
    counts = {5} if level == "S" else {15} if level in ("M", "L") else set()
    if fr in LEGACY and level == "S":
        counts.add(15)
    return any(sections(text) == [f"{i:02d}" for i in range(1, n + 1)]
               for n in counts)


def section(text, number):
    m = re.search(rf"^## {number:02d}\.[^\n]*\n(.*?)(?=^## |\Z)", text, re.M | re.S)
    return m.group(1) if m else ""


def work_ids(text):
    result = set()
    for first, last in re.findall(r"W(\d{3,})(?:[–-]W?(\d{3,}))?", text):
        result.update(range(int(first), int(last or first) + 1))
    return result


def source_index(repo_root):
    """Index unique, permanently anchored work items in the task statement."""
    sources, errors = {}, []
    for path in sorted((repo_root / "01-task-statement").rglob("*.md")):
        text = path.read_text(encoding="utf-8")
        relative = path.relative_to(repo_root).as_posix()
        ids = re.findall(r"^- \*\*(W\d{3,})\.\*\* ", text, re.M)
        anchors = re.findall(r'<a name="(w\d{3,})"></a>', text)
        if sorted(anchors) != sorted(w.lower() for w in ids):
            errors.append(f"{relative}: missing, duplicate or orphan W anchor")
        for w in ids:
            if w in RETIRED_WORK_IDS:
                errors.append(f"{relative}: retired work identifier {w} must not be reused")
            if not re.search(rf'^- \*\*{w}\.\*\* <a name="{w.lower()}"></a>', text, re.M):
                errors.append(f"{relative}: {w} anchor must be on its work item")
            if w in sources:
                errors.append(f"{w}: duplicate work identifier ({sources[w]}, {relative})")
            sources[w] = relative
    return sources, errors


def source_link_ok(label, url, sources):
    """A range links to its first W; every member must exist in the same file."""
    if not re.fullmatch(WORK_LABEL, label):
        return False
    first = re.match(r"W\d{3,}", label).group()
    path = sources.get(first)
    ids = work_ids(label)
    if not path or not ids or min(ids) != int(first[1:]):
        return False
    if url != SOURCE + path + "#" + first.lower():
        return False
    return all(sources.get(f"W{n:03d}") == path for n in ids)


def validate(root):
    sources, errors = source_index(root.parent)
    cards, rows = {}, {}
    for stage in sorted(root.glob("stage-*")):
        if not stage.is_dir():
            continue
        registry = stage / "02-register.md"
        if not registry.is_file():
            errors.append(f"{stage}: missing registry")
            continue
        for line in registry.read_text(encoding="utf-8").replace("&#8288;", "").splitlines():
            if not line.startswith("|"):
                continue
            cells = line.split("|")
            if len(cells) < 5:
                continue
            match = re.search(FR, cells[1], re.I)
            if not match:
                continue
            fr = match.group().upper()
            if fr in rows:
                errors.append(f"{fr}: duplicate registry row")
            rows[fr] = (stage, work_ids(cells[3]))
            basis = re.findall(rf"\[({WORK_LABEL})\]\(([^)]+)\)", cells[3])
            basis_ids = set()
            for label, url in basis:
                if not source_link_ok(label, url, sources):
                    errors.append(f"{fr}: {label} registry link does not resolve to its main anchor")
                basis_ids.update(work_ids(label))
            if basis_ids != rows[fr][1] or not basis_ids:
                errors.append(f"{fr}: registry must link every W basis")
            targets = re.findall(r"\]\(([^)]+)\)", line)
            expected = (stage / "03-requirements" / (fr + ".md")).resolve()
            if not any((stage / unquote(t.split("#")[0])).resolve() == expected
                       for t in targets if not re.match(r"\w+://", t)):
                errors.append(f"{fr}: registry must link to its card")
        for path in sorted((stage / "03-requirements").glob("FR-*.md")):
            fr = path.stem
            if not re.fullmatch(FR, fr):
                errors.append(f"{path}: invalid FR identifier")
                continue
            if fr in cards:
                errors.append(f"{fr}: duplicate card")
            cards[fr] = (stage, path)
    for fr in sorted(rows.keys() ^ cards.keys()):
        errors.append(f"{fr}: registry/card mismatch")
    for fr, (stage, path) in cards.items():
        text = path.read_text(encoding="utf-8")
        meta = section(text, 1)
        level = re.search(r"(?:Уровень(?: сложности)?|Сложность)\s*[:—–-]?\s*\**([SML])\b", meta, re.I)
        level = level.group(1).upper() if level else ""
        if not structure_ok(fr, level, text):
            errors.append(f"{fr}: invalid complexity or section structure")
        if not re.search(rf"^#\s+{fr}\b", text, re.M):
            errors.append(f"{fr}: title identifier mismatch")
        stage_match = re.search(r"Этап\s*[:—–-]?\s*(\d+)", meta, re.I)
        if not stage_match or stage.name != "stage-" + stage_match.group(1):
            errors.append(f"{fr}: stage mismatch")
        small = sections(text) == [f"{i:02d}" for i in range(1, 6)]
        action = section(text, 4 if small else 6)
        ac = section(text, 5 if small else 15)
        expected_ac = f"AC-{int(fr[3:]):02d}"
        if re.findall(r"^###\s+(AC-\d+)\b", ac, re.M) != [expected_ac]:
            errors.append(f"{fr}: expected {expected_ac}")
        if not action.strip() or not ac.strip():
            errors.append(f"{fr}: empty action or acceptance section")
        refs = re.findall(r"\[W(\d{3,})\]\(([^)]+)\)", section(text, 2))
        source_ids = {int(w) for w, _ in refs}
        if not source_ids or len(source_ids) != len(refs) or source_ids != work_ids(action):
            errors.append(f"{fr}: W basis/action mismatch")
        for w, url in refs:
            if not source_link_ok("W" + w, url, sources):
                errors.append(f"{fr}: W{w} source does not resolve to its main anchor")
        if fr in rows and rows[fr] != (stage, source_ids):
            errors.append(f"{fr}: registry stage/W mismatch")
        for target in re.findall(r"\]\(([^)]+)\)", text):
            if re.match(r"\w+://", target) or target.startswith("#"):
                continue
            local = target.split("#")[0]
            if local and not (path.parent / unquote(local)).exists():
                errors.append(f"{fr}: broken local link {target}")
        # Explicit FR links must resolve to a known card; prose references
        # are not interpreted as dependencies (they may describe future work).
        for dep in re.findall(r"\[(FR-\d{3,})\]\(", text):
            if dep not in cards:
                errors.append(f"{fr}: unknown linked requirement {dep}")
    return errors, len(cards)


if __name__ == "__main__":
    root = Path(__file__).resolve().parents[1]
    errors, count = validate(root)
    print(f"INFO: validated {count} FR cards across stages")
    for error in errors:
        print(f"ERROR: {error}")
    sys.exit(bool(errors))
