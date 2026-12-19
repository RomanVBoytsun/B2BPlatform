from pathlib import Path
import re, sys
import xml.etree.ElementTree as ET
root = Path('.')
d = root / '02-functional-requirements/stage-0/03-requirements'
files = sorted(d.glob('FR-[0-9][0-9][0-9].md'))
fail = []
if len(files) != 62: fail.append(f'Expected 62 FR cards, found {len(files)}')
wmap = {}
svg_refs = set()
mermaid_count = 0
for p in files:
    n = int(re.search(r'FR-(\d{3})', p.name).group(1))
    s = p.read_text(encoding='utf-8')
    hs = re.findall(r'^## (\d{2})\.', s, re.M)
    if hs != [f'{i:02d}' for i in range(1,16)]: fail.append(f'{p}: sections 01..15 missing or out of order')
    ac = re.findall(r'^### (AC-\d+)', s, re.M)
    if ac != [f'AC-{n:02d}']: fail.append(f'{p}: expected AC-{n:02d}, found {ac}')
    m = re.search(r'^## 06\..*?^(?=## 07\.)', s, re.M|re.S)
    if not m: fail.append(f'{p}: section 06 missing'); continue
    for w in re.findall(r'\bW(\d{3})\b', m.group(0)):
        if w in wmap: fail.append(f'W{w} duplicated: {wmap[w]} and {p}')
        wmap[w] = str(p)
    for ref in re.findall(r'!\[[^\]]*\]\((\.\./images/[^)]+\.svg)\)', s):
        svg_refs.add((p.parent / ref).resolve())
    mermaid_count += len(re.findall(r'```mermaid\s', s))
expected = {f'{i:03d}' for i in range(1,207)}
if set(wmap) != expected: fail.append(f'W mismatch: missing={sorted(expected-set(wmap))}, extra={sorted(set(wmap)-expected)}')
img_dir = root / '02-functional-requirements/stage-0/images'
svg_files = {p.resolve() for p in img_dir.glob('*.svg')}
if svg_refs != svg_files: fail.append(f'SVG reference mismatch: missing={sorted(str(x) for x in svg_refs-svg_files)}, unreferenced={sorted(str(x) for x in svg_files-svg_refs)}')
for svg in sorted(svg_files):
    try: ET.parse(svg)
    except ET.ParseError as exc: fail.append(f'{svg}: invalid SVG/XML: {exc}')
if len(svg_files) != 75: fail.append(f'Expected 75 SVG files, found {len(svg_files)}')
if mermaid_count != len(svg_refs): fail.append(f'Mermaid/SVG mismatch: Mermaid={mermaid_count}, SVG references={len(svg_refs)}')

# Semantic cross-checks for the prototype's agreed scope and critical contracts.
registry = root / '02-functional-requirements/stage-0/02-register.md'
registry_text = registry.read_text(encoding='utf-8')
registry_map = {}
for line in registry_text.splitlines():
    fr = re.search(r'\[FR-(\d{3})\]', line)
    if not fr:
        continue
    nums = set()
    for first, last in re.findall(r'W(\d{3})(?:[–-]W?(\d{3}))?', line):
        a = int(first)
        b = int(last) if last else a
        nums.update(f'{x:03d}' for x in range(a, b + 1))
    registry_map[fr.group(1)] = nums
card_map = {}
for p in files:
    n = re.search(r'FR-(\d{3})', p.name).group(1)
    s = p.read_text(encoding='utf-8')
    section = re.search(r'^## 06\..*?^(?=## 07\.)', s, re.M|re.S)
    card_map[n] = set(re.findall(r'\bW(\d{3})\b', section.group(0))) if section else set()
if registry_map != card_map:
    mismatches = sorted(k for k in set(registry_map) | set(card_map) if registry_map.get(k) != card_map.get(k))
    fail.append(f'FR registry/card W mapping mismatch: {mismatches}')

matrix = (root / '09-testing-and-acceptance/functional-acceptance-matrix.md').read_text(encoding='utf-8')
for fr, marker in {
    'FR-029 / AC-29': 'W093 в объёме',
    'FR-036 / AC-36': 'Отложено',
    'FR-057 / AC-57': 'W188',
}.items():
    row = next((x for x in matrix.splitlines() if fr in x), '')
    if not row or marker not in row:
        fail.append(f'{fr}: applicability marker missing ({marker})')

doc_sql = (root / '06-technical-specification/sql/document-registry-service-draft.sql').read_text(encoding='utf-8')
if 'CREATE TABLE app.external_legal_number_registration' not in doc_sql:
    fail.append('Document Registry: party registration table missing')
if 'UNIQUE (customer_organization_id, executor_organization_id, document_type, conclusion_date, external_number)' not in doc_sql:
    fail.append('Document Registry: legal identity UNIQUE must use conclusion_date')
if re.search(r'UNIQUE\s*\([^)]*external_number_date', doc_sql, re.I):
    fail.append('Document Registry: external_number_date must not be part of legal identity UNIQUE')

accession_sql = (root / '06-technical-specification/sql/participation-accession-draft.sql').read_text(encoding='utf-8')
if 'conclusion_date date' not in accession_sql or 'signed_at IS NULL OR (internal_number IS NOT NULL AND conclusion_date IS NOT NULL)' not in accession_sql:
    fail.append('Participation & Accession: signed agreement must require internal_number and conclusion_date')

accession_api = (root / '06-technical-specification/openapi/participation-accession-service.v1.yaml').read_text(encoding='utf-8')
if 'state: { type: string, enum: [REGISTERED, TERMINATED] }' not in accession_api:
    fail.append('Participation & Accession: AccessionAgreement states must remain REGISTERED/TERMINATED')
if 'Договор остаётся в состоянии REGISTERED' not in accession_api:
    fail.append('Participation & Accession: signing operation must explicitly retain REGISTERED state')

contract_api = (root / '06-technical-specification/openapi/contract-service.v1.yaml').read_text(encoding='utf-8')
if 'operationId: registerConcludedContract' not in contract_api:
    fail.append('Contract: first concluded contract registration operation missing')

fr048 = (d / 'FR-048.md').read_text(encoding='utf-8')
if '## Уточнение F-03 / ADR-146' in fr048:
    fail.append('FR-048: duplicated ADR-146 legal identity text must remain in FR-049/ADR-146 only')

fr029 = (d / 'FR-029.md').read_text(encoding='utf-8')
if 'пользовательский сценарий изменения параметров отсутствует' not in fr029:
    fail.append('FR-029: prototype must not expose user-managed settings')
fr057_svg = (img_dir / 'FR-057-01.svg').read_text(encoding='utf-8')
if 'W188' not in fr057_svg or 'отложено' not in fr057_svg:
    fail.append('FR-057 SVG: W188 must be visibly marked deferred')

print(f'FR cards={len(files)}; unique W={len(wmap)}; AC groups={len(files)}; SVG={len(svg_files)}; Mermaid={mermaid_count}')
if fail:
    print('\n'.join(fail)); sys.exit(1)
print('Functional requirements structural validation passed.')
