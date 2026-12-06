"""Count distinct, kernel-accepted proof paths that share reduction prefixes on one worker."""
import csv, subprocess, re, concurrent.futures, time
from pathlib import Path
from collections import Counter, defaultdict
p=Path(__file__).parent.resolve()
cohort=list(csv.DictReader((p/'production-checkout.csv').open()))
tested='Erdos1052.erdos_1052.R1.H2.R1.H1.R2'
def one(job):
    key=job['job_id']
    for attempt in range(3):
        q=subprocess.run(['gh','api','repos/lefttosolve2/open-math-agents/actions/jobs/'+key+'/logs'],capture_output=True)
        if q.returncode==0:break
        time.sleep(2**attempt)
    if q.returncode:raise RuntimeError('job '+key)
    log=q.stdout.decode(errors='replace')
    # Verdict log lines only. The same verdict can be subsequently printed in a markdown summary.
    found=set(re.findall(r"(?m)\b(proofs/[A-Za-z0-9_.'-]+\.lean): accepted kernel accepted\b",log))
    return [(job['job_id'],job['job_name'],f) for f in sorted(found)]
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
    rows=[row for batch in pool.map(one,cohort) for row in batch]
with (p/'production-accepted.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['job_id','job_name','path']);w.writerows(rows)
groups=defaultdict(set)
for job,name,path in rows:
    stem=path[len('proofs/'):-len('.lean')]
    for m in re.finditer(r'\.R\d+(?=\.H[1-4](?:\.|$))',stem):
        groups[job,stem[:m.end()]].add(path)
with (p/'production-shared-prefixes.csv').open('w',newline='') as f:
    w=csv.writer(f);w.writerow(['job_id','reduction_prefix','distinct_accepted_proof_paths'])
    w.writerows((job,prefix,len(paths)) for (job,prefix),paths in sorted(groups.items()))
print('known checkout jobs',len(cohort),'with matching proof verdict lines',len({j for j,n,path in rows}),'unique job/path',len(rows),
      'jobs with any shared prefix',len({j for (j,p),paths in groups.items() if len(paths)>=2}),
      'jobs with tested prefix twice',sum(p==tested and len(paths)>=2 for (j,p),paths in groups.items()),
      'observed tested counts',sorted([len(paths) for (j,p),paths in groups.items() if p==tested]))
