"""Recompute the pinned upstream sample with gh and the Python standard library."""
import csv
import json
import subprocess
from collections import Counter
from datetime import datetime
from pathlib import Path

REPO = "repos/lefttosolve2/open-math-agents"
MARKERS = {".github/batch-restart", ".github/batch-check-restart", ".github/merger-restart"}


def fetch(path):
    return json.loads(subprocess.check_output(["gh", "api", f"{REPO}/{path}"]))


def measure(row):
    run, attempt = row["run_id"], row["attempt"]
    jobs = fetch(f"actions/runs/{run}/attempts/{attempt}/jobs?per_page=100")
    assert jobs["total_count"] == len(jobs["jobs"]), f"Paginate jobs for {run}"
    seconds = sum(
        int((datetime.fromisoformat(j["completed_at"]) - datetime.fromisoformat(j["started_at"])).total_seconds())
        for j in jobs["jobs"] if j["started_at"] and j["completed_at"] and j["conclusion"] != "skipped"
    )
    commit = fetch(f"commits/{row['head_sha']}?per_page=100")
    paths = {f["filename"] for f in commit["files"]}
    marker = False
    if paths and paths <= MARKERS and len(commit["parents"]) == 1:
        suite = fetch(f"check-suites/{row['check_suite_id']}")
        marker = suite["before"] == commit["parents"][0]["sha"] and suite["after"] == commit["sha"]
    assert (seconds, int(marker)) == (int(row["job_seconds"]), int(row["verified_marker_only"])), run
    if marker:
        assert paths == set(row["marker_paths"].split(",")), run
    return seconds, marker


if __name__ == "__main__":
    totals = Counter()
    with Path(__file__).with_name("push-runs.csv").open() as manifest:
        for record in csv.DictReader(manifest):
            seconds, marker = measure(record)
            totals.update(runs=1, job_seconds=seconds, marker_runs=int(marker), marker_seconds=seconds * marker)
    print(dict(totals))
