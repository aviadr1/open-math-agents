"""Look up completed individual proof checks in the 500-PR cohort as of the cutoff."""
import csv
import re
from impact import BASE,CUTOFF,api,parallel,jobs,store,sec,duration
prs=list(csv.DictReader((BASE/'prs.csv').open()))
cohort={int(r['pr']) for r in prs}
start=min(r['created'] for r in prs)
prefix=f'actions/workflows/check-proof.yml/runs?event=pull_request&created={start}..{CUTOFF}&per_page=100'
first=api(prefix); runs=first['workflow_runs']
assert first['total_count']<=1000
for page in range(2,(first['total_count']+99)//100+1):
    runs.extend(api(prefix+f'&page={page}')['workflow_runs'])
assert len({r['id'] for r in runs})==first['total_count']
selected=[]
for r in runs:
    match=re.fullmatch(r'check-proof #(\d+)',r['display_title'])
    if match:
        number=int(match.group(1))
    elif len(r['pull_requests'])==1:
        number=r['pull_requests'][0]['number']
    else:
        print("Unattributed run",r["id"],r["display_title"][:60])
        continue
    if number in cohort:
        selected.append((number,r))

def extract(arg):
    number,r=arg
    data=[]
    for attempt in range(1,r['run_attempt']+1):
        for j in jobs(r['id'],attempt):
            if not j['completed_at'] or j['completed_at']>CUTOFF or duration(j)==0:continue
            def step(name):
                return sum(sec(s['started_at'],s['completed_at']) for s in j['steps'] if s['name']==name and s['conclusion']=='success')
            data.append(dict(pr=number,run=r['id'],attempt=attempt,job=j['id'],completed=j['completed_at'],
                             conclusion=j['conclusion'],runner_s=duration(j),restore_s=step('Run actions/cache/restore@v4'),
                             compile_s=step('Compile and audit axioms')))
    return data
results=[d for group in parallel(extract,selected) for d in group]
store('individual-jobs',results)
for r in sorted(results,key=lambda r:-r['runner_s'])[:5]:print(r)
print('totals',len(results),len({r['pr'] for r in results}),sum(r['runner_s'] for r in results))
