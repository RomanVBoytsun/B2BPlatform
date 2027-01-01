import json, sys, re, shutil, subprocess
from pathlib import Path
paths=json.loads(Path('.github/audit-diagram-inputs.json').read_text())
shard=int(sys.argv[1])
paths=paths[shard::8]
Path('rendered').mkdir()
Path('puppeteer-config.json').write_text(json.dumps({'args':['--no-sandbox','--disable-dev-shm-usage']}))
for offset in range(0,len(paths),8):
    batch=paths[offset:offset+8]
    Path('render-input.md').write_text('\n\n'.join('### Diagram '+str(i+1)+'\n\n```mermaid\n'+Path(path).read_text().rstrip('\n')+'\n```' for i,path in enumerate(batch))+'\n')
    subprocess.run(['./node_modules/.bin/mmdc','-i','render-input.md','-o','render-output.md','-p','puppeteer-config.json','-b','white','-q'],check=True)
    links=re.findall(r'!\[[^\]]*\]\(([^)]+\.svg)\)',Path('render-output.md').read_text())
    if len(links)!=len(batch): raise ValueError(f'Expected {len(batch)}, found {len(links)}')
    for path,src in zip(batch,links):
        dest=Path('rendered')/Path(path).with_suffix('.svg')
        dest.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(src,dest)
        Path(src).unlink()
    print(f'Rendered {offset+len(batch)}/{len(paths)}',flush=True)
