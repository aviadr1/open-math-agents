"""Time checkout to the last real batch-check verdict on a fixed main tree."""
import json, os, re, subprocess, sys, time
from pathlib import Path
arm=sys.argv[1]
src=Path(__file__).resolve().parent
env=os.environ
ws=Path(env['WS']); scratch=Path(env['RUNNER_TEMP'])
pin='88c83838eae17c73a44a6a1f8939f909b13c0a5b'
def git(*args, input=None, work_env=None):
    return subprocess.check_output(['git','-C',str(ws),*args],input=input,env=work_env).strip()
def run(cmd,**kwargs): subprocess.run(cmd,check=True,**kwargs)
paths=['proofs/mo-100099.lean']+[f'proofs/mo-306499.R1.H{i}.lean' for i in (1,2,3)]
ws.mkdir(parents=True)
git('init','-q')
git('remote','add','origin','https://github.com/lefttosolve2/open-math-agents')
git('config','remote.origin.promisor','true')
git('config','remote.origin.partialclonefilter','blob:none')
git('fetch','-q','--no-tags','--depth=1','--filter=blob:none','origin',pin)
index=dict(env,GIT_INDEX_FILE=str(scratch/'fixture.index'))
def ig(*args):return git(*args,work_env=index)
ig('read-tree',pin)
for f in paths: ig('update-index','--force-remove','--',f)
base=git('commit-tree',ig('write-tree'),'-p',pin,'-m','Benchmark base with three proofs withheld').decode()
original=git('show',pin+':'+paths[0]).decode()
bad,matches=re.subn(r'(?ms)^(theorem OMA\.solution [^\n]* := by)\n.*$',r'\1\n  exact Bool.true\n',original)
assert matches==1
bad_blob=git('hash-object','-w','--stdin',input=bad.encode()).decode()
cases=[]
for i,path in enumerate(paths+[paths[0]]):
    ig('read-tree',base)
    blob=bad_blob if i==len(paths) else git('rev-parse',pin+':'+path).decode()
    ig('update-index','--add','--cacheinfo','100644',blob,path)
    cases.append(git('commit-tree',ig('write-tree'),'-p',base,'-m',f'Submission {i}').decode())
# Metadata and test commit manufacture are common prerequisites outside the measured interval.
git('sparse-checkout','set','tools','data','reductions','statements')
git('checkout','-q','--detach',base)
worker=ws/'tools/batch_check.sh'
# Production batch workers restore these four main-built modules as a second cache.
# Prepare equivalent trusted outputs on both fresh runners before measuring the candidate.
warm_list=git('show',pin+':tools/lean_warm_modules.txt').decode().splitlines()
assert len(warm_list)==4
lake=str(Path(env['ELAN_HOME'])/'bin/lake')
for module in warm_list:
    run([lake,'build',module],cwd=env['OMA_FC'])
run([lake,'build','--no-build',*warm_list],cwd=env['OMA_FC'])
# The two arms have the identical, fully checked-out workspace and production worker.
t0=time.monotonic()
checkout=0
seed_start=time.monotonic()
if arm=='warm':
    run(['bash',str(src/'seed.sh')])
seed_s=time.monotonic()-seed_start
print(f'TRUSTED_SEED {seed_s:.3f}',flush=True)
from concurrent.futures import ThreadPoolExecutor
def check(i):
    w=scratch/('case-'+str(i))
    result=json.loads(subprocess.check_output(['bash',str(worker),'commit',str(w),'1',cases[i]],env=env))
    expected='rejected' if i==4 else 'accepted'
    if result['verdict']!=expected or (i==4 and result['reason'].startswith('lint:')):
        print(result,flush=True)
        raise ValueError(f'wrong verdict {i}')
    return dict(case=i,file=paths[i%4],verdict=expected,reason=result['reason'],phases=(w/'times').read_text().strip(),elapsed_s=round(time.monotonic()-t0,3))
# Dispatch the three historical siblings on the three lanes recorded in the upstream job.
with ThreadPoolExecutor(max_workers=3) as pool:
    records=list(pool.map(check,(1,2,3)))
elapsed=max(r['elapsed_s'] for r in records)
records.append(check(4))  # compiler-rejection control after the measured group
print('LOCALITY_RESULT '+json.dumps(dict(arm=arm,pair=env['PAIR'],total_s=elapsed,checkout_s=0,
    seed_s=round(seed_s,3),cases=records)),flush=True)
