import json
from pathlib import Path
import re, shutil, subprocess
source_paths=json.loads(Path('.github/audit-diagram-inputs.json').read_text())
for path in source_paths:
    p=Path(path)
    if not p.is_file() or p.suffix != '.mmd':
        raise ValueError(f'Invalid Mermaid source: {p}')
Path('rendered').mkdir()
Path('render-input.md').write_text('\n\n'.join('### Diagram '+str(i+1)+'\n\n```mermaid\n'+Path(path).read_text().rstrip('\n')+'\n```' for i,path in enumerate(source_paths))+'\n')
Path('puppeteer-config.json').write_text(json.dumps({'args':['--no-sandbox','--disable-dev-shm-usage']}))
subprocess.run(['./node_modules/.bin/mmdc','-i','render-input.md','-o','render-output.md','-p','puppeteer-config.json','-b','white','-q'],check=True)
output=Path('render-output.md').read_text()
links=re.findall(r'!\[[^\]]*\]\(([^)]+\.svg)\)',output)
if len(links)!=len(source_paths):
    raise ValueError(f'Expected {len(source_paths)} SVGs, found {len(links)}')
for path,src in zip(source_paths,links):
    dest=Path('rendered')/Path(path).with_suffix('.svg')
    dest.parent.mkdir(parents=True,exist_ok=True)
    shutil.copyfile(src,dest)
print(f'Rendered {len(links)} diagrams')
