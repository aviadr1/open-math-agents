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
paths=['proofs/mo-100099.lean','proofs/Erdos1052.erdos_1052.R1.H2.R1.H1.R2.H2.R1.H2.R2.H1.lean','proofs/Erdos1052.erdos_1052.R1.H2.R1.H1.R2.H2.R2.H3.R2.H1.lean']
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
    blob=bad_blob if i==3 else git('rev-parse',pin+':'+path).decode()
    ig('update-index','--add','--cacheinfo','100644',blob,path)
    cases.append(git('commit-tree',ig('write-tree'),'-p',base,'-m',f'Submission {i}').decode())
# Metadata and test commit manufacture are common prerequisites outside the measured interval.
# Production batch workers restore these four main-built modules as a second cache.
# Prepare equivalent trusted outputs on both fresh runners before measuring the candidate.
warm_list=git('show',pin+':tools/lean_warm_modules.txt').decode().splitlines()
assert len(warm_list)==4
lake=str(Path(env['ELAN_HOME'])/'bin/lake')
for module in warm_list:
    run([lake,'build',module],cwd=env['OMA_FC'])
run([lake,'build','--no-build',*warm_list],cwd=env['OMA_FC'])
t0=time.monotonic()
git('sparse-checkout','set','tools','data',*(['reductions','statements'] if arm=='eager' else []))
git('checkout','-q','--detach',base)
checkout=time.monotonic()-t0
worker=ws/'tools/batch_check.sh'
if arm in ('warm','cold'):
    target=scratch/'narrow-worker.sh'
    run([sys.executable,str(src/'variant.py'),str(worker),str(target)])
    worker=target
seed_start=time.monotonic()
if arm=='warm':
    run(['bash',str(src/'seed.sh')])
seed_s=time.monotonic()-seed_start
print(f'TRUSTED_SEED {seed_s:.3f}',flush=True)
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
    return dict(case=i,file=paths[i%3],verdict=expected,reason=outcome['reason'],phases=(w/'times').read_text().strip() if (w/'times').exists() else '',elapsed_s=round(time.monotonic()-t0,3))
for i in (0,1,2,3):
    records.append(check(i,'rejected' if i==3 else 'accepted'))
    print(json.dumps(records[-1]),flush=True)
elapsed=records[-1]['elapsed_s']
materialized=sum(1 for area in ('reductions','statements') for f in (ws/area).iterdir() if f.is_file())
assert materialized < 100
# Both arms must surface an edited, ill-typed trusted ancestor, even after a seeded check.
run([sys.executable,str(src/'edited-source.py')])
parent=git('rev-parse','HEAD')
ig('read-tree',parent)
ig('update-index','--add','--cacheinfo','100644',git('rev-parse',pin+':'+paths[1]),paths[1])
control=git('commit-tree',ig('write-tree'),'-p',parent,'-m','Control under edited prerequisite').decode()
w=scratch/'changed-source'
bad_result=json.loads(subprocess.check_output(['bash',str(worker),'commit',str(w),'1',control],env=env))
print('EDITED_ANCESTOR_CONTROL '+json.dumps(bad_result),flush=True)
assert bad_result['verdict']=='fault' and 'build imported module' in bad_result['reason'],bad_result

print('LOCALITY_RESULT '+json.dumps(dict(arm=arm,pair=env['PAIR'],checkout_s=round(checkout,3),total_s=elapsed,seed_s=round(seed_s,3),materialized=materialized,cases=records)),flush=True)
