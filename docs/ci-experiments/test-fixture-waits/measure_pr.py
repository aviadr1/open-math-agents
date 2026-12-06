"""Align same-PR CI-esta step timings before and after the fixture changes."""
import csv
import json
from pathlib import Path

p=Path(__file__).parent
def load_report(phase):
    archived = p / f"{phase}-suite-report.json"
    if archived.exists():
        return json.loads(archived.read_text())
    return json.loads((p / f"{phase}-suite-report" / "ci-observability.json").read_text())

before, after = [load_report(phase) for phase in ("before", "after")]
if any(r['collection_status']!='complete' for r in (before,after)):
    raise SystemExit('Both reports must be complete.')
jobs=[next(j for j in r['latest_attempt_jobs'] if j['name']=='test') for r in (before,after)]
if any(j['conclusion']!='success' for j in jobs):
    raise SystemExit('One of the full test jobs failed.')
steps=[{s['name']:s['wall_seconds'] for s in j['steps'] if s['conclusion']=='success'} for j in jobs]
rows=[]
def add(name,b,a):
    rows.append({'scope':name,'before_s':b,'after_s':a,'seconds_saved':(b-a) if a is not None and b is not None else ''})
add('Entire test job',*(j['wall_seconds'] for j in jobs))
start='Shared batch proof discovery'
site=next(s for s in steps[0] if s.startswith("The site's queue landed"))
add('Two affected workflow steps combined',*(d[start]+d[site] for d in steps))
add('Workflow creation to green required test',*(next(g['elapsed_from_creation_seconds']
    for g in r['required_gates'] if g['identity']=='test' and g['conclusion']=='success') for r in (before,after)))
for name in dict.fromkeys(k for d in steps for k in d):
    add(name,*(d.get(name) for d in steps))
with (p/'upstream-steps.csv').open('w',newline='') as out:
    writer=csv.DictWriter(out,fieldnames=rows[0]);writer.writeheader();writer.writerows(rows)
for r in [rows[0],rows[1],next(r for r in rows if r['scope']==start),next(r for r in rows if r['scope']==site)]:print(r)
