"""Read logged request counts and match each passing fixture with its CI job."""
import csv,io,json,re,subprocess,zipfile
from pathlib import Path
here=Path(__file__).parent
repo="repos/aviadr1/open-math-agents/"
run=47671151005
def api(endpoint):
    return subprocess.check_output(['gh','api',repo+endpoint])
jobs=json.loads(api(f'actions/runs/{run}/jobs?per_page=100'))['jobs']
assert len(jobs)==3
logs=zipfile.ZipFile(io.BytesIO(api(f'actions/runs/{run}/logs')))
rows=[]
for j in jobs:
    assert j['conclusion']=='success',(j['name'],j['status'],j['conclusion'])
    date=j['name'].removeprefix('census at ')
    # The runner sanitizes colons in the name of the job-log directory.
    names=[name for name in logs.namelist() if date[:10] in name and "Run the entire fixture" in name]
    assert len(names)==1,names
    log=logs.read(names[0]).decode(errors='replace')
    matches=re.findall(r'^\S+ (\{"date":.*\})$',log,re.M)
    assert len(matches)==1 and 'exact-head recovery after a pagination failure passed' in log
    row=json.loads(matches[0])
    assert row['date']==date,(row,j['name'])
    row['job_id']=j['id']
    from datetime import datetime
    s,=[s for s in j['steps'] if s['name'].startswith('Run the entire fixture')]
    row['fixture_seconds']=int((datetime.fromisoformat(s['completed_at'])-datetime.fromisoformat(s['started_at'])).total_seconds())
    rows.append(row)
rows.sort(key=lambda r:r['date'])
with (here/'hosted-dates.csv').open('w',newline='') as out:
    writer=csv.DictWriter(out,fieldnames=rows[0]);writer.writeheader();writer.writerows(rows)
print(rows)
