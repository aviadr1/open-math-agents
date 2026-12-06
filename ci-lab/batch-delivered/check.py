import json,os,subprocess,sys,time,shutil
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
env=os.environ
arm=sys.argv[1]
ws=Path(env['WS']); scratch=Path(env['RUNNER_TEMP'])
worker=ws/'tools/batch_check.sh'; data=json.loads((scratch/'cases.json').read_text());paths=data['paths'];cases=data['cases']
t0=float((scratch/'gate.start').read_text())
hit=env.get('SEED_HIT')=='true'
if hit:
    subprocess.run(['cp','-a','/mnt/oma/oma-sibling-seed/.',env['OMA_FC']+'/.lake/build/'],check=True)
delivery_s=time.monotonic()-t0
from concurrent.futures import ThreadPoolExecutor
def check(i):
    w=scratch/('case-'+str(i))
    result=json.loads(subprocess.check_output(['bash',str(worker),'commit',str(w),'1',cases[i]],env=env))
    expected='rejected' if i==4 else 'accepted'
    if result['verdict']!=expected or (i==4 and result['reason'].startswith('lint:')):
        print(result,flush=True)
        raise ValueError(f'wrong verdict {i}')
    return dict(case=i,file=paths[i%4],verdict=expected,reason=result['reason'],phases=(w/'times').read_text().strip(),elapsed_s=round(time.monotonic()-t0,3))
# Dispatch the three historical siblings on two lanes, the worker's default.
with ThreadPoolExecutor(max_workers=3) as pool:
    records=list(pool.map(check,(1,2,3)))
elapsed=max(r['elapsed_s'] for r in records)
assert hit==(arm=='warm'),(arm,hit)
records.append(check(4))  # compiler-rejection control after the measured group
print('LOCALITY_RESULT '+json.dumps(dict(arm=arm,pair=env['PAIR'],total_s=elapsed,checkout_s=0,
    cache_hit=hit,delivery_s=round(delivery_s,3),cases=records)),flush=True)
