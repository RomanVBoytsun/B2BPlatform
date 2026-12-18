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
print(f'FR cards={len(files)}; unique W={len(wmap)}; AC groups={len(files)}; SVG={len(svg_files)}; Mermaid={mermaid_count}')
if fail:
    print('\n'.join(fail)); sys.exit(1)
print('Functional requirements structural validation passed.')
