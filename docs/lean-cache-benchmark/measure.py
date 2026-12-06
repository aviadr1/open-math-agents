"""Summarize one GitHub Actions fork experiment from job metadata and its logs."""
import argparse
import csv
from datetime import datetime
import io
import json
from pathlib import Path
import re
import statistics
import subprocess
import zipfile

REPO = "aviadr1/open-math-agents"
def api(path):
    return subprocess.check_output(["gh", "api", f"repos/{REPO}/{path}"])
def stamp(text):
    return datetime.fromisoformat(text.replace("Z", "+00:00"))
def elapsed(start, end):
    return (stamp(end)-stamp(start)).total_seconds()
def span(step):
    return int(elapsed(step["started_at"],step["completed_at"]))

def collect(run):
    page=json.loads(api(f"actions/runs/{run}/jobs?per_page=100"))
    assert page["total_count"]==len(page["jobs"])
    logs=zipfile.ZipFile(io.BytesIO(api(f"actions/runs/{run}/logs")))
    rows=[]
    for job in page["jobs"]:
        match=re.fullmatch(r"pair (\d+) / (tree|image)",job["name"])
        if not match or job["conclusion"]!="success":
            continue
        pair,arm=match.groups()
        steps={s["name"]:s for s in job["steps"] if s["conclusion"]=="success"}
        restore=steps["Restore "+arm]
        single = "Compile and audit one submitted proof" in steps
        verify_name = "Compile and audit one submitted proof" if single else "Audit two accepted proofs and a compiler rejection"
        verify=steps[verify_name]
        mount_sec=span(steps["Mount the writable image view"]) if arm=="image" else 0
        # The archive has a combined top-level log and per-step logs. Use the per-step file.
        names=[n for n in logs.namelist() if verify_name in n and f"pair {pair}" in n and arm in n]
        assert len(names)==1,(job["name"],names)
        lines=logs.read(names[0]).decode(errors="replace").splitlines()
        results=[]
        for line in lines:
            m=re.match(r'^(\S+) (\{"verdict":.*\})$',line)
            if m:
                results.append((m.group(1),json.loads(m.group(2))["verdict"]))
        expected = ["accepted"] if single else ["accepted","accepted","rejected"]
        assert [x[1] for x in results]==expected,(job["id"],results)
        rows.append(dict(run_id=run,pair=int(pair),arm=arm,job_id=job["id"],job_start=job["started_at"],
                         restore_seconds=span(restore),mount_seconds=mount_sec,setup_seconds=span(restore)+mount_sec,
                         verify_seconds=span(verify),setup_to_first_verdict_seconds=round(elapsed(restore["started_at"],results[0][0]),2),
                         setup_through_checks_seconds=int(elapsed(restore["started_at"],verify["completed_at"])),
                         job_seconds=span(job),verdicts="/".join(expected)))
    return sorted(rows,key=lambda r:(r["pair"],r["arm"]))
if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("run",type=int)
    parser.add_argument("--csv",type=Path,default=Path("measurements.csv"))
    args=parser.parse_args()
    rows=collect(args.run)
    if not rows: raise SystemExit("No successful measured jobs.")
    with args.csv.open("w",newline="") as out:
        writer=csv.DictWriter(out,fieldnames=rows[0]);writer.writeheader();writer.writerows(rows)
    pairs={r["pair"] for r in rows}
    for metric in ("setup_seconds","setup_to_first_verdict_seconds","setup_through_checks_seconds","job_seconds"):
        diffs=[]
        for pair in sorted(pairs):
            val={r["arm"]:r[metric] for r in rows if r["pair"]==pair}
            if set(val)=={"tree","image"}:diffs.append(round(val["tree"]-val["image"],2))
        if diffs:
            print(metric, "tree minus image",diffs,"mean",round(statistics.mean(diffs),2),"above 10.61s",sum(t>10.61 for t in diffs))
