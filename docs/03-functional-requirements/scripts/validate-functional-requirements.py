from pathlib import Path
import re, sys
import xml.etree.ElementTree as ET
from validate_registry import source_index, source_link_ok
root = Path(__file__).resolve().parents[3]
d = root / 'docs/03-functional-requirements/03.02-requirements-register'
files = sorted(d.glob('*-fr-[0-9][0-9][0-9].md'))

def card(directory, fr):
    matches = list(directory.glob('*-' + fr.lower() + '.md'))
    if len(matches) != 1:
        raise FileNotFoundError(f'{fr}: expected one card in {directory}, found {len(matches)}')
    return matches[0]

def technical_file(name):
    matches = [p for p in (root / 'docs/07-technical-specification').rglob(name) if 'originals' not in p.parts]
    if len(matches) != 1:
        raise FileNotFoundError(f'{name}: expected one canonical technical file, found {len(matches)}')
    return matches[0]
sources, fail = source_index(root)
if len(files) != 60: fail.append(f'Expected 60 FR cards, found {len(files)}')
wmap = {}
for p in files:
    n = int(re.search(r'fr-(\d{3})', p.name, re.I).group(1))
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
    source_refs = re.findall(r'\[W(\d{3})\]\(([^)]+)\)', s)
    src_ws = [w for w, _ in source_refs]
    if len(src_ws) != len(set(src_ws)) or set(src_ws) != set(re.findall(r'\bW(\d{3})\b', m.group(0))):
        fail.append(f'{p}: W source references do not match the card')
    for w, url in source_refs:
        if not source_link_ok('W' + w, url, sources, p.relative_to(root)):
            fail.append(f'{p}: W{w} source does not resolve to its main anchor')
# W044, W092 and W188 moved to stage 2; W119 and W120 moved to stage 1 (2026-12-21).
expected = ({f'{i:03d}' for i in range(1,207)} - {'007', '021', '024', '026', '027', '028', '029', '031', '032', '035', '036', '040', '044', '048', '054', '055', '059', '060', '064', '065', '067', '069', '071', '072', '073', '076', '077', '078', '082', '083', '085', '086', '087', '088', '089', '092', '093', '097', '098', '099', '106', '111', '112', '114', '118', '119', '120', '129', '131', '136', '143', '145', '151', '152', '154', '155', '158', '159', '163', '164', '165', '166', '170', '171', '173', '174', '176', '177', '180', '182', '188', '199', '203', '205'})
if set(wmap) != expected: fail.append(f'W mismatch: missing={sorted(expected-set(wmap))}, extra={sorted(set(wmap)-expected)}')
def validate_schemes(directory, cards, expected_count):
    """Check one-to-one references and standalone source/rendering pairs."""
    images = directory / 'images'
    svg_files = {p.resolve() for p in images.glob('*.svg')}
    source_files = {p.resolve() for p in images.glob('*.mmd')}
    if len(svg_files) != expected_count:
        fail.append(f'{directory}: expected {expected_count} SVG files, found {len(svg_files)}')
    svg_refs, source_refs = [], []
    for p in cards:
        content = p.read_text(encoding='utf-8')
        if re.search(r'^\s*(?:```+|~~~+)mermaid\b', content, re.M | re.I):
            fail.append(f'{p}: Mermaid source must be stored separately in images/')
        svgs = [(p.parent / ref).resolve() for ref in re.findall(r'!\[[^\]]*\]\((images/[^)]+\.svg)\)', content)]
        sources = [(p.parent / ref).resolve() for ref in re.findall(r'(?<!!)\[[^\]]*\]\((images/[^)]+\.mmd)\)', content)]
        if not svgs or [svg.with_suffix('.mmd') for svg in svgs] != sources:
            fail.append(f'{p}: each SVG must have a matching Mermaid source link')
        svg_refs.extend(svgs)
        source_refs.extend(sources)
    for label, refs, actual in [('SVG', svg_refs, svg_files), ('Mermaid', source_refs, source_files)]:
        ref_set = set(refs)
        if len(ref_set) != len(refs):
            fail.append(f'{directory}: duplicate {label} references')
        if ref_set != actual:
            fail.append(f'{directory}: {label} reference mismatch: missing={sorted(str(x) for x in ref_set-actual)}, unreferenced={sorted(str(x) for x in actual-ref_set)}')
    for svg in sorted(svg_files):
        try:
            ET.parse(svg)
        except ET.ParseError as exc:
            fail.append(f'{svg}: invalid SVG/XML: {exc}')
        source = svg.with_suffix('.mmd')
        if not source.is_file() or not source.read_text(encoding='utf-8').strip():
            fail.append(f'{svg}: missing or empty Mermaid source')
    if source_files != {svg.with_suffix('.mmd') for svg in svg_files}:
        fail.append(f'{directory}: standalone Mermaid and SVG files must have matching names')
    return len(svg_files), len(source_files)

img_dir = d / 'images'
svg_count, mermaid_count = validate_schemes(d, files, 72)

# Semantic cross-checks for the prototype's agreed scope and critical contracts.
registry = d / 'README.md'
registry_text = registry.read_text(encoding='utf-8').replace('&#8288;', '')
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
    n = re.search(r'fr-(\d{3})', p.name, re.I).group(1)
    s = p.read_text(encoding='utf-8')
    section = re.search(r'^## 06\..*?^(?=## 07\.)', s, re.M|re.S)
    card_map[n] = set(re.findall(r'\bW(\d{3})\b', section.group(0))) if section else set()
if registry_map != card_map:
    mismatches = sorted(k for k in set(registry_map) | set(card_map) if registry_map.get(k) != card_map.get(k))
    fail.append(f'FR registry/card W mapping mismatch: {mismatches}')

matrix = (root / 'docs/10-testing-and-acceptance/10.03-prototype-ac-and-end-to-end-test-execution-matrix.md').read_text(encoding='utf-8')
for fr, marker in {
    'FR-029 / AC-29': 'изоляция настроек обязательна',
    'FR-036 / AC-36': 'Отложено',
    'FR-057 / AC-57': 'W188 — этап 2',
}.items():
    row = next((x for x in matrix.splitlines() if fr in x), '')
    if not row or marker not in row:
        fail.append(f'{fr}: applicability marker missing ({marker})')

# FR-036 retains its acceptance criteria and scheme in stage 1.
stage1 = root / 'docs/03-functional-requirements/03.06-requirements-register'
moved = card(stage1, 'FR-036')
moved_svg = stage1 / 'images/fr-036-01.svg'
if not moved.is_file() or not moved_svg.is_file():
    fail.append('FR-036: stage 1 card or SVG missing')
else:
    moved_text = moved.read_text(encoding='utf-8')
    if '### AC-36' not in moved_text or 'images/fr-036-01.svg' not in moved_text:
        fail.append('FR-036: AC-36 or scheme reference missing')
validate_schemes(stage1, [moved], 1)

doc_sql = technical_file('document-registry-service-draft.sql').read_text(encoding='utf-8')
if 'CREATE TABLE app.external_legal_number_registration' not in doc_sql:
    fail.append('Document Registry: party registration table missing')
if 'UNIQUE (customer_registration_key, executor_organization_id, document_type, conclusion_date, external_number)' not in doc_sql:
    fail.append('Document Registry: legal identity UNIQUE must use conclusion_date')
if re.search(r'UNIQUE\s*\([^)]*external_number_date', doc_sql, re.I):
    fail.append('Document Registry: external_number_date must not be part of legal identity UNIQUE')

accession_sql = technical_file('participation-accession-draft.sql').read_text(encoding='utf-8')
if 'conclusion_date date' not in accession_sql or 'signed_at IS NULL OR (internal_number IS NOT NULL AND conclusion_date IS NOT NULL)' not in accession_sql:
    fail.append('Participation & Accession: signed agreement must require internal_number and conclusion_date')

accession_api = technical_file('participation-accession-service.v1.yaml').read_text(encoding='utf-8')
if 'state: { type: string, enum: [REGISTERED, TERMINATED] }' not in accession_api:
    fail.append('Participation & Accession: AccessionAgreement states must remain REGISTERED/TERMINATED')
if 'Договор остаётся в состоянии REGISTERED' not in accession_api:
    fail.append('Participation & Accession: signing operation must explicitly retain REGISTERED state')

contract_api = technical_file('contract-service.v1.yaml').read_text(encoding='utf-8')
if 'operationId: registerConcludedContract' not in contract_api:
    fail.append('Contract: first concluded contract registration operation missing')

# A-01: contract/participation registration must not depend on Organization of the counterparty.
for api, schema_name, local_id, global_id in (
    (contract_api, 'ContractCreate', 'customerCounterpartyId', 'customerOrganizationId'),
    (contract_api, 'ConcludedContractRegistration', 'customerCounterpartyId', 'customerOrganizationId'),
    (accession_api, 'AccessionAgreementCreate', 'joiningCounterpartyId', 'joiningOrganizationId'),
):
    schema = re.search(r'^    ' + schema_name + r':\n(.*?)(?=^    [A-Za-z]+:)', api, re.M | re.S)
    required = re.search(r'^      required: \[(.*)\]', schema.group(1), re.M) if schema else None
    if not required or local_id not in required.group(1) or global_id in required.group(1):
        fail.append(f'A-01: {schema_name} must require local ID, not global ID')
    if schema and re.search(r'^        ' + global_id + ':', schema.group(1), re.M):
        fail.append(f'A-01: {schema_name} must not accept a client-supplied global ID')
contract_sql = technical_file('contract-service-draft.sql').read_text(encoding='utf-8')
counterparty_sql = technical_file('counterparty-service-draft.sql').read_text(encoding='utf-8')
for body, marker in (
    (contract_sql, 'customer_counterparty_id uuid NOT NULL'),
    (contract_sql, 'customer_organization_id uuid,'),
    (accession_sql, 'joining_counterparty_id uuid NOT NULL'),
    (accession_sql, 'joining_organization_id uuid,'),
    (counterparty_sql, 'trg_counterparty_identity_immutable'),
    (doc_sql, 'customer_registration_key text NOT NULL'),
):
    if marker not in body:
        fail.append(f'A-01: missing {marker}')
import json
for name, local_id, global_id in (
    ('contract-created-v1', 'customerCounterpartyId', 'customerOrganizationId'),
    ('accession-agreement-registered-v1', 'joiningCounterpartyId', 'joiningOrganizationId'),
):
    event = json.loads(technical_file(f'{name}.schema.json').read_text(encoding='utf-8'))
    payload = event['allOf'][1]['properties']['payload']
    if local_id not in payload['required'] or 'null' not in payload['properties'][global_id]['type']:
        fail.append(f'A-01: event {name} requires local ID and nullable global ID')

# A-02: unsigned REGISTERED does not authorize ACTIVE Participation.
for marker in ('trg_participation_signed_basis', 'basis.signed_at IS NULL', 'basis.conclusion_date IS NULL', 'FOR UPDATE'):
    if marker not in accession_sql:
        fail.append(f'A-02: missing local participation guard: {marker}')
activation_api = re.search(r'operationId: activateParticipation(.*?)(?=^  /)', accession_api, re.M | re.S)
for marker in ('signedAt != null', 'conclusionDate != null', 'internalNumber', 'effectiveDate', 'TenantReady', 'ACK'):
    if not activation_api or marker not in activation_api.group(1):
        fail.append(f'A-02: activation API must explicitly require {marker}')

# A-03: legal date is editable during approval, mandatory and immutable on signing.
frozen = contract_sql.split("IF OLD.status IN ('ON_APPROVAL', 'APPROVED') THEN", 1)[1].split("IF OLD.status = 'CANCELLED'", 1)[0]
signed = contract_sql.split("IF OLD.signed_at IS NOT NULL THEN", 1)[1]
if "NEW.conclusion_date IS DISTINCT FROM OLD.conclusion_date" in frozen:
    fail.append("A-03: editable conclusion_date incorrectly frozen during approval")
for marker in ("NEW.conclusion_date IS DISTINCT FROM OLD.conclusion_date", "NEW.signed_at IS DISTINCT FROM OLD.signed_at"):
    if marker not in signed:
        fail.append(f"A-03: missing signed immutability {marker}")
if "ck_contract_signed_conclusion_date" not in contract_sql:
    fail.append("A-03: missing mandatory signed conclusion_date check")
mark_api = re.search(r'operationId: markContractSigned(.*?)(?=^  /)', contract_api, re.M | re.S)
for marker in ('conclusionDate:', 'requestBody:', 'IfMatch', 'signedAt не передаётся'):
    if not mark_api or marker not in mark_api.group(1):
        fail.append(f"A-03: signing contract missing {marker}")

# A-04: two draft entry points, service-only reservation and single legal uniqueness.
for marker in ('creation_mode', 'trg_contract_creation_draft', 'contract_signing_operation', 'Signing with proposed numbers requires confirmed reservation'):
    if marker not in contract_sql: fail.append(f'A-04: missing {marker}')
for marker in ('legal_number_reservation', 'reserve_contract_legal_numbers', 'settle_contract_legal_numbers', 'registered_external_legal_number'):
    if marker not in doc_sql: fail.append(f'A-04: missing {marker}')
if 'сервер назначает creationMode=CONCLUDED, статус DRAFT' not in contract_api:
    fail.append('A-04: concluded registration is not explicitly DRAFT')
fr048 = card(d, 'FR-048').read_text(encoding='utf-8')
if '## Уточнение F-03 / ADR-146' in fr048:
    fail.append('FR-048: duplicated ADR-146 legal identity text must remain in FR-049/ADR-146 only')

fr029 = card(d, 'FR-029').read_text(encoding='utf-8')
if 'пользовательский сценарий изменения параметров отсутствует' not in fr029:
    fail.append('FR-029: prototype must not expose user-managed settings')
fr057_svg = (img_dir / 'fr-057-01.svg').read_text(encoding='utf-8')
if 'W188' not in fr057_svg or 'этап 2' not in fr057_svg:
    fail.append('FR-057 SVG: W188 must be visibly marked stage 2')

print(f'FR cards={len(files)}; unique W={len(wmap)}; AC groups={len(files)}; SVG={svg_count}; Mermaid={mermaid_count}')
if fail:
    print('\n'.join(fail)); sys.exit(1)
print('Functional requirements structural validation passed.')
