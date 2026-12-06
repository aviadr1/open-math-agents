"""Read the check-proof job for the frozen input head; extract measured phases."""
import argparse
import concurrent.futures
import csv
import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).parent.resolve()


def api(endpoint):
    return subprocess.check_output(["gh", "api", endpoint])

def one(pr):
    repo = "repos/lefttosolve2/open-math-agents/"
    runs = json.loads(api(repo + "commits/" + pr["head"] + "/check-runs?per_page=100"))
    candidates = [r for r in runs["check_runs"] if r["name"] == "check"
                  and r["app"]["slug"] == "github-actions" and r["status"] == "completed"]
    out = dict(pr=pr["number"], head=pr["head"], job="", receipt="no-completed-check",
               build_s="", lean_s="", checker_s="")
    if not candidates:
        return out
    # Prefer the original run if a head was retried. Disambiguate via check.sh's own timing output.
    for r in sorted(candidates, key=lambda x:x["id"]):
        out["job"] = r["details_url"]
        try:
            job_id = r["details_url"].rsplit("/", 1)[-1]
            log = api(repo + f"actions/jobs/{job_id}/logs").decode(errors="replace")
        except subprocess.CalledProcessError:
            out["receipt"] = "log-unavailable"
            continue
        phases = re.findall(r"(?m)^\S+Z check times: (.*)$", log)
        if phases:
            times = dict(re.findall(r"(\w+)=([.\d]+)", phases[-1]))
            if {"build","lean","total"} <= times.keys():
                out.update(receipt="timed", build_s=times["build"], lean_s=times["lean"], checker_s=times["total"])
                return out
        out["receipt"] = "completed-no-checker-timing"
    return out

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("cohort", type=Path, help="frozen pr-sample.json from submission-locality")
    args = parser.parse_args()
    cohort = json.loads(args.cohort.read_text())
    with concurrent.futures.ThreadPoolExecutor(5) as pool:
        rows=list(pool.map(one,cohort))
    with (ROOT/"receipts.csv").open("w") as f:
        writer=csv.DictWriter(f,fieldnames=rows[0]);writer.writeheader();writer.writerows(rows)
