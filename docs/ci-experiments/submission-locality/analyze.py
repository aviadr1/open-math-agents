"""Reproduce the inventory, incoming PR shape and structural import-reuse measurements."""
from collections import Counter, defaultdict
from pathlib import Path
import csv, json
from statistics import median

CORPUS = {'proofs','reductions','statements'}
def get(name):
    return json.loads(Path(name).read_text())
def group(path):
    name=path.partition('/')[0]
    return name if name in CORPUS else 'other'
def emit(name,rows):
    with open(name,'w',newline='') as f:
        out=csv.DictWriter(f,fieldnames=rows[0]);out.writeheader();out.writerows(rows)

def inventory():
    def compare(first,last,period):
        a,b=get(first),get(last)
        areas=defaultdict(Counter)
        for k in a.keys()|b.keys():
            step='added' if k not in a else 'removed' if k not in b else 'identical' if a[k]==b[k] else 'modified'
            areas[group(k)][step]+=1
        rows=[]
        for area,c in sorted(areas.items()):
            rows.append(dict(period=period,area=area,initial=c['identical']+c['removed']+c['modified'],
                             final=c['identical']+c['added']+c['modified'],**{s:c[s] for s in ['identical','added','modified','removed']}))
        return rows
    days=sorted(Path('main-trees').glob('*.json'))
    assert len(days)==7
    rows=compare(days[0],days[-1],'endpoints')
    for day0,day1 in zip(days,days[1:]):
        rows.extend(compare(day0,day1,day0.stem+'..'+day1.stem))
    emit('inventory.csv',rows)
    print(rows[:4])

def shapes():
    rows=[]
    for name in ['pr-seven-days','pr-sample']:
        prs=get(name+'.json')
        for pr in prs:
            files=pr['files']; a=set(f['changeType'] for f in files)
            rows.append(dict(cohort=name,number=pr['number'],created=pr['createdAt'],paths=len(files),
                             submission_only=int(all(group(f['path']) in CORPUS for f in files)),
                             edits='/'.join(sorted(a))))
        part=[r for r in rows if r['cohort']==name]
        print(name,len(prs),sum(r['submission_only'] for r in part),sum(r['paths']==1 for r in part),
              Counter(r['edits'] for r in part),Counter((r['submission_only'],r['edits']) for r in part))
    emit('pr-shapes.csv',rows)

def imports():
    graph=get('merged-imports.json')
    warm=Path('source/tools/lean_warm_modules.txt').read_text().splitlines() if Path('source').exists() else Path('lean_warm_modules.txt').read_text().splitlines()
    def merged(imports):return {i for i in imports if i.startswith(('OMAReductions.','OMAStatements.'))}
    rows=[];uses=defaultdict(set);visits=Counter()
    for r in get('imports.json'):
        direct=merged(r['imports'])
        pending=list(direct); visited=set(); missing=set(); warm_hits=set(warm)&set(r['imports'])
        while pending:
            m=pending.pop()
            if m in missing or m in visited:continue
            if graph[m] is None: missing.add(m);continue
            visited.add(m)
            warm_hits.update(set(warm)&set(graph[m]['imports']))
            pending.extend(merged(graph[m]['imports'])-visited-missing)
        if not missing:
            visits.update(visited)
            for m in visited: uses[m].add(r['number'])
        rows.append(dict(number=r['number'],path=r['path'],direct_count=len(direct),resolved_prereqs=len(visited),missing=' '.join(sorted(missing)),warm=' '.join(sorted(warm_hits))))
    emit('reachable.csv',rows)
    print('closure',len(rows),'unresolved',sum(bool(r['missing']) for r in rows),
          'warm-any-depth',sum(bool(r['warm']) for r in rows),'visits',sum(visits.values()),'unique',len(visits),'crossPR',sum(len(p)>1 for p in uses.values()),'file counts',Counter(r['resolved_prereqs'] for r in rows))
    print('distinct PR-module pairs',sum(map(len,uses.values())), 'direct refs',sum(r['direct_count'] for r in rows))
    print('warm',Counter(r['warm'] for r in rows),'examples',[(m,len(uses[m]),visits[m]) for m in sorted(uses,key=lambda m:-len(uses[m]))[:4]])
if __name__=='__main__':inventory();shapes();imports()
