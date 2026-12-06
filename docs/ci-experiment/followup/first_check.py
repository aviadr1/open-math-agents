"""Look for earlier public, successful individual checks of the same submitted head and PR."""
import csv
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from queues import get

here=Path(__file__).parent
def check(row):
    head=row["check_head"]
    resp=get("actions/workflows/check-proof.yml/runs?head_sha="+head+"&per_page=100")
    assert len(resp["workflow_runs"])==resp["total_count"]
    matches=[r for r in resp["workflow_runs"] if r["event"]=="pull_request" and r["name"]=="check-proof #"+row["pr"]]
    assert any(str(r["id"])==row["run"] for r in matches)
    earlier=[r for r in matches if r["created_at"]<=row["run_created"] and str(r["id"])!=row["run"]]
    return [row["pr"],head,row["run"],len(matches),len(earlier),sum(r["conclusion"]=="success" for r in earlier),max(r["run_attempt"] for r in matches)]
with (here/"pr-delivery.csv").open() as f,ThreadPoolExecutor(4) as pool:
    rows=list(pool.map(check,csv.DictReader(f)))
with (here/"first-check.csv").open("w") as f:
    writer=csv.writer(f);writer.writerow(["pr","head","sampled_run","matching_runs","earlier_runs","earlier_successes","max_attempt"]);writer.writerows(rows)
print("rows",len(rows),"no earlier runs",sum(r[4]==0 for r in rows),"no earlier green",sum(r[5]==0 for r in rows),"max attempt",max(r[6] for r in rows))
