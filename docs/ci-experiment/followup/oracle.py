"""Upper bound from giving the historical early selector perfect, fresh single-file path hints."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import csv
import json
import subprocess
import tempfile

root = Path(__file__).parent
cache = root / "batch-cache"
live = cache / "frozen-verdict-heads.txt"
def paths(line):
    pr,head,merge=line.split()
    saved=cache/("commit-"+merge+".json")
    if not saved.exists():
        saved.write_bytes(subprocess.check_output(["gh","api",f"repos/lefttosolve2/open-math-agents/commits/{merge}?per_page=100"]))
    c=json.loads(saved.read_bytes())
    # Meta describes the merge's diff against its first parent, not a later state of the PR.
    assert c["sha"]==merge and len(c["parents"])==2 and c["parents"][1]["sha"]==head,(pr, merge)
    assert len(c["files"])==1,(pr,len(c["files"]))
    return pr,head,merge,c["files"][0]["filename"]

with ThreadPoolExecutor(4) as pool:
    rows=list(pool.map(paths,live.read_text().splitlines()))
with (root/"oracle-paths.csv").open("w") as f:
    data=csv.writer(f);data.writerow(["pr","head","merge","single_changed_path"]);data.writerows(rows)
with tempfile.TemporaryDirectory() as temp:
    seed=Path(temp)
    (seed/"census").mkdir()
    (seed/"census/routes.tsv").write_text("".join(f"{merge}\t{head}\t{path}\n" for _,head,merge,path in rows))
    for modulus in [64,1]:
        out=subprocess.check_output(["python3","-I",str(cache/"batch_routes.py"),"early",str(seed),str(live),str(cache/"catalog.json"),str(modulus)])
        print("perfect_hints_and_no_exclusions",modulus,"capped_eligible",len(out.splitlines()))
    # Positive control through the same public CLI. Keep 54 observed hints separately.
    catalog=json.loads((cache/"catalog.json").read_bytes())["problems"]
    valid=next(p["id"] for p in catalog if p["module"]=="Mathlib" or p["module"].startswith("FormalConjectures."))
    pr,head,merge,_=rows[0]
    (seed/"census/routes.tsv").write_text(f"{merge}\t{head}\tproofs/{valid}.lean\n")
    out=subprocess.check_output(["python3","-I",str(cache/"batch_routes.py"),"early",str(seed),str(live),str(cache/"catalog.json"),"1"])
    assert out.decode().split()==[pr,head,merge,f"proofs/{valid}.lean"]
    print("planted_eligible_route_selected",1)
