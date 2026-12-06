"""Measure reachable merged-module imports against the pinned main tree."""
from pathlib import Path
import json,re,concurrent.futures,subprocess,time
from collections import Counter
p=Path('main-trees/2026-12-06.json')
files=json.loads(p.read_text())
prefixes={'statements':'OMAStatements.S_','reductions':'OMAReductions.R_'}
idx={}
for path,(_,sha) in files.items():
    area,_,name=path.partition('/')
    if area in prefixes and '/' not in name and name.endswith('.lean') and not name.startswith('.'):
        key=prefixes[area]+''.join(c if c.isalnum() else '_' for c in name[:-5])
        idx[key]=None if key in idx else (path,sha)
def merged(i):return i.startswith(tuple(prefixes.values()))
rows=json.load(open('imports.json'))
graph={}; pending={i for r in rows for i in r['imports'] if merged(i)}
def deps(key):
    if not idx.get(key):return key,None
    path,sha=idx[key]
    ep='repos/lefttosolve2/open-math-agents/git/blobs/'+sha
    for attempt in range(3):
        q=subprocess.run(['gh','api','-H','Accept: application/vnd.github.raw+json',ep],capture_output=True)
        if not q.returncode:break
        time.sleep(2**attempt)
    if q.returncode:raise ValueError((key,q.stderr[:200]))
    src=q.stdout.decode()
    # Restrict to simple upstream headers. A complex header needs manual review.
    imports=[s.partition('--')[0].strip().split() for s in re.findall(r'^(?:public[ \t]+)?import[ \t]+([^\n]+)',src,re.M)]
    assert imports and all(len(x)==1 for x in imports),(key,imports)
    return key,dict(path=path,blob=sha,imports=[x[0] for x in imports])
with concurrent.futures.ThreadPoolExecutor(max_workers=5) as pool:
    while pending:
        graph.update(pool.map(deps,sorted(pending)))
        pending={i for r in graph.values() if r for i in r['imports'] if merged(i)}-graph.keys()
Path('merged-imports.json').write_text(json.dumps(graph,indent=2,sort_keys=True))
