"""Freeze a later upstream cohort and replay the previously selected seed on pinned sources."""
import base64
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import subprocess
from urllib.parse import quote

out=Path(__file__).parent.resolve()
repo='repos/lefttosolve2/open-math-agents/'
pin='1a788948d4d4d28c200f6e8a6218740e9998ffd1'
seed='OMAReductions.R_Erdos1052_erdos_1052_R1_H2_R1_H1_R2'
def save(f,data): (out/f).write_text(json.dumps(data,indent=2,sort_keys=True)+'\n')
def api(path):
 return json.loads(subprocess.check_output(['gh','api',repo+path]))
q='''query { search(query:"repo:lefttosolve2/open-math-agents is:pr created:2026-12-06T19:30:00Z..2026-12-06T19:59:59Z sort:created-desc",type:ISSUE,first:100) { nodes { ... on PullRequest { number createdAt headRefOid changedFiles files(first:100) { nodes { path changeType } } } } } }'''
src=json.loads(subprocess.check_output(['gh','api','graphql','-f','query='+q]))['data']['search']['nodes']
assert len(src)==100 and all(r['number']>215128 for r in src)
prs=[]
for r in src:
 files=[dict(path=f['path'],changeType=f['changeType'].lower()) for f in r['files']['nodes']]
 if len(files)!=r['changedFiles']:
  diffs=json.loads(subprocess.check_output(['gh','api','--paginate','--slurp',repo+f"pulls/{r['number']}/files?per_page=100"]))
  files=[dict(path=f['filename'],changeType=f['status']) for page in diffs for f in page]
 assert len(files)==r['changedFiles']
 prs.append(dict(number=r['number'],createdAt=r['createdAt'],head=r['headRefOid'],files=files))
save('pr-sample.json',prs)
def parse(text):
 # These repository submissions use one top-level module per import line.
 # Mark unfamiliar headers unresolved rather than counting them as disjoint.
 imports=[s.partition('--')[0].strip().split() for s in re.findall(r'^(?:public[ \t]+)?import[ \t]+([^\n]+)',text,re.M)]
 return [w[0] for w in imports] if imports and all(len(w)==1 for w in imports) else ['OMAStatements.__unresolved_header__']
def source(arg):
 r,f=arg
 ans=api('contents/'+quote(f['path'])+'?ref='+r['head'])
 text=base64.b64decode(ans['content']).decode()
 return dict(number=r['number'],head=r['head'],path=f['path'],imports=parse(text))
todo=[(r,f) for r in prs for f in r['files'] if f['changeType']!='deleted' and f['path'].split('/')[0] in ('proofs','reductions','statements') and f['path'].endswith('.lean')]
with ThreadPoolExecutor(5) as pool: rows=list(pool.map(source,todo))
save('imports.json',rows)
prefixes={'reductions':'OMAReductions.R_','statements':'OMAStatements.S_'}
index={}
for directory,prefix in prefixes.items():
 t=api(f'git/trees/{pin}:{directory}')
 assert not t['truncated']
 for f in t['tree']:
  name=f['path']
  if name.startswith('.') or not name.endswith('.lean'): continue
  module=prefix+''.join(c if c.isalnum() else '_' for c in name[:-5])
  index[module]=None if module in index else (directory+'/'+name,f['sha'])
def merged(m):return m.startswith(('OMAStatements.','OMAReductions.'))
def one(m):
 if not index.get(m):return m,None
 path,blob=index[m]
 text=base64.b64decode(api('git/blobs/'+blob)['content']).decode()
 return m,dict(path=path,blob=blob,imports=parse(text))
pending={m for r in rows for m in r['imports'] if merged(m)}|{seed}
graph={}
with ThreadPoolExecutor(5) as pool:
 while pending:
  graph.update(pool.map(one,sorted(pending)))
  pending={m for r in graph.values() if r for m in r['imports'] if merged(m)}-graph.keys()
save('merged-imports.json',graph)
print(f'{len(prs)} PRs, {len(rows)} files, {len(graph)} merged modules; {min(r["createdAt"] for r in prs)} to {max(r["createdAt"] for r in prs)}')
