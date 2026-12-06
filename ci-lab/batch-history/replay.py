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
paths=['proofs/mo-100099.lean','proofs/oeis-a069755.lean','proofs/Erdos1052.erdos_1052.R1.H2.R1.H1.R2.H2.R2.H3.R2.H1.lean']
history_start=time.monotonic()
run(['git','clone','-q','--filter=blob:none','--no-checkout','https://github.com/lefttosolve2/open-math-agents',str(ws)])
history_s=time.monotonic()-history_start
assert git('rev-parse','--is-shallow-repository')==b'false'
fetched_head=git('rev-parse','refs/remotes/origin/main').decode()
print('FULL_HISTORY '+json.dumps(dict(history_s=history_s,fetched_main=fetched_head)),flush=True)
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
    blob=bad_blob if i==3 else git('rev-parse',pin+':'+path).decode()
    ig('update-index','--add','--cacheinfo','100644',blob,path)
    cases.append(git('commit-tree',ig('write-tree'),'-p',base,'-m',f'Submission {i}').decode())
# Metadata and test commit manufacture are common prerequisites outside the measured interval.
# Verify the benchmark fixture preparation has not fetched a prerequisite blob before timing.
sentinel=git('rev-parse',pin+':statements/mo-100099.lean').decode()
def resident():
    result=subprocess.run(['git','--no-lazy-fetch','-C',str(ws),'cat-file','-e',sentinel],
                          stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    return result.returncode==0
sentinel_before=resident()
t0=time.monotonic()
git('sparse-checkout','set','tools','data',*(['reductions','statements'] if arm=='eager' else []))
git('checkout','-q','--detach',base)
checkout=time.monotonic()-t0
sentinel_after=resident()
worker=ws/'tools/batch_check.sh'
if arm=='lazy':
    target=scratch/'narrow-worker.sh'
    run([sys.executable,str(src/'variant.py'),str(worker),str(target)])
    worker=target
records=[]
def check(i,expected,extra=None):
    w=scratch/'case'
    result=subprocess.check_output(['bash',str(worker),'commit',str(w),'1',cases[i]],env=dict(env,**(extra or {})))
    outcome=json.loads(result)
    if outcome.get('verdict')!=expected or (expected=='rejected' and outcome['reason'].startswith('lint:')):
        print(result.decode(),flush=True)
        for log in ('sandbox.log','lint.log'):
            if (w/log).exists():print((w/log).read_text(errors='replace')[-2500:])
        raise RuntimeError(f'wrong verdict in case {i}')
    return dict(case=i,file=paths[i%3],verdict=expected,reason=outcome['reason'],elapsed_s=round(time.monotonic()-t0,3))
for i in range(len(cases)):
    records.append(check(i,'rejected' if i==3 else 'accepted'))
    print(json.dumps(records[-1]),flush=True)
elapsed=records[-1]['elapsed_s']
materialized=sum(1 for area in ('reductions','statements') for f in (ws/area).iterdir() if f.is_file())
if arm=='lazy':
    assert materialized<100, materialized
    check(1,'accepted',{'PROBE_FORCE_FALLBACK':'1'})
    assert sum(1 for f in (ws/'statements').iterdir())>30000
print('LOCALITY_RESULT '+json.dumps(dict(arm=arm,pair=env['PAIR'],checkout_s=round(checkout,3),total_s=elapsed,history_s=round(history_s,3),clone_plus_verdict_s=round(elapsed+history_s,3),fetched_main=fetched_head,sentinel_before=sentinel_before,sentinel_after=sentinel_after,materialized=materialized,cases=records)),flush=True)
