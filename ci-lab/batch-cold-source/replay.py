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
ws.mkdir(parents=True)
git('init','-q')
git('remote','add','origin','https://github.com/aviadr1/open-math-agents')
git('config','remote.origin.promisor','true')
git('config','remote.origin.partialclonefilter','blob:none')
git('fetch','-q','--no-tags','--depth=3','--filter=blob:none','origin','68e4330576fe5a2a1c4bdd70d8c1754c9d371d13')
base='2707aeaf27ec31d2daf128ebf17af6b1b68c79e0'
cases=['10bb5e609717c0eb73dfd97d95869f2cf7aa8cd5', 'c07895b65d867797bc4741f797484348ad807307', '771cd13a67be7e7abc60df96e8a9339f937e7cc6', '860ac860edda52a383601ba628d8072f673fc6d3']
# Enumerate the actual local object database. This inventory never opens a missing source blob.
def inventory():
    tree=git('ls-tree','-r',base,'--','reductions','statements').splitlines()
    source_blobs={line.split(b'\t',1)[0].split()[2] for line in tree}
    resident=set(git('cat-file','--batch-all-objects','--batch-check=%(objectname)').splitlines())
    return len(source_blobs & resident),len(source_blobs)
before,unique_blobs=inventory()
assert before==0,(before,unique_blobs)
t0=time.monotonic()
git('sparse-checkout','set','tools','data',*(['reductions','statements'] if arm=='eager' else []))
git('checkout','-q','--detach',base)
checkout=time.monotonic()-t0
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
after,_=inventory()
if arm=='lazy':
    assert 0<after<100,after
    assert materialized<100, materialized
    check(1,'accepted',{'PROBE_FORCE_FALLBACK':'1'})
    assert sum(1 for f in (ws/'statements').iterdir())>30000
print('LOCALITY_RESULT '+json.dumps(dict(arm=arm,pair=env['PAIR'],checkout_s=round(checkout,3),total_s=elapsed,resident_before=before,resident_after=after,unique_prereq_blobs=unique_blobs,materialized=materialized,cases=records)),flush=True)
