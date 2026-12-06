from pathlib import Path
import json,subprocess,concurrent.futures,time
p=Path('main-trees')
p.mkdir(exist_ok=True)
def api(sha,recursive):
    endpoint='repos/lefttosolve2/open-math-agents/git/trees/'+sha+('?recursive=1' if recursive else '')
    for attempt in range(4):
        result=subprocess.run(['gh','api',endpoint],capture_output=True)
        if result.returncode==0: return json.loads(result.stdout)
        time.sleep(2**attempt)
    raise RuntimeError(endpoint+' '+result.stderr.decode()[:150])
def collect(sha,prefix=''):
    r=api(sha,True)
    if not r['truncated']:
        return {prefix+x['path']:[x['mode'],x['sha']] for x in r['tree'] if x['type']!='tree'}
    tree=api(sha,False); assert not tree['truncated']
    result={}
    for x in tree['tree']:
        path=prefix+x['path']
        if x['type']=='tree': result.update(collect(x['sha'],path+'/'))
        else: result[path]=[x['mode'],x['sha']]
    return result
def one(item):
    date,sha=item; file=p/(date+'.json')
    if not file.exists():
        rows=collect(sha); file.write_text(json.dumps(rows,sort_keys=True)); print(date,len(rows),flush=True)
with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
    list(pool.map(one,sorted((day,obs['sha']) for day,obs in json.load(open('main-tips.json')).items())))
