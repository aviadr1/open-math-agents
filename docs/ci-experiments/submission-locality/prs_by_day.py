from datetime import datetime, timedelta, timezone
from urllib.parse import urlencode
from pathlib import Path
import json,subprocess,concurrent.futures,time
repo='lefttosolve2/open-math-agents'
def api(path):
    for attempt in range(3):
        q=subprocess.run(['gh','api',path],capture_output=True)
        if q.returncode==0:return json.loads(q.stdout)
        time.sleep(2**attempt)
    raise RuntimeError(q.stderr[-200:])
def day(k):
    t=datetime(2026,12,6,18,54,11,tzinfo=timezone.utc)-timedelta(days=k)
    span=(t-timedelta(hours=2)).strftime('%Y-%m-%dT%H:%M:%SZ')+'..'+t.strftime('%Y-%m-%dT%H:%M:%SZ')
    qs=urlencode(dict(q='repo:'+repo+' is:pr created:'+span,sort='created',order='desc',per_page=20))
    hits=api('search/issues?'+qs)
    assert not hits['incomplete_results'] and len(hits['items'])==20
    return [(v['number'],v['created_at']) for v in hits['items']]
def one(pair):
    num,created=pair
    files=api(f'repos/{repo}/pulls/{num}/files?per_page=100')
    if len(files)==100:
        detail=api(f'repos/{repo}/pulls/{num}')
        count=detail['changed_files']
        if count>3000: raise ValueError(f'GitHub caps the file diff for PR {num}: {count}')
        for page in range(2,(count+99)//100+1):
            files.extend(api(f'repos/{repo}/pulls/{num}/files?per_page=100&page={page}'))
        assert len(files)==count,(num,count,len(files))
    return dict(number=num,createdAt=created,files=[dict(path=f['filename'],changeType=f['status']) for f in files])
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
    windows=list(pool.map(day,range(7)))
    ids=[v for group in windows for v in group]
    sample=list(pool.map(one,ids))
Path('pr-seven-days.json').write_text(json.dumps(sample,indent=2))
