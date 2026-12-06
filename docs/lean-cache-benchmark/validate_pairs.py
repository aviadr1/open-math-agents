"""Validate the full paired experiment against CI-esta's job timings."""
import argparse
import csv
import json
from pathlib import Path


def validate(rows, report, pairs, verdicts):
    jobs = {str(job["job_id"]): job for job in report["latest_attempt_jobs"]}
    checked = set()
    for row in rows:
        job = jobs[row["job_id"]]
        slot = (int(row["pair"]), row["arm"])
        if slot in checked:
            raise ValueError(f"duplicate measurement for {slot}")
        if (row["run_id"] != str(report["provenance"]["run_id"])
                or job["name"] != f"pair {slot[0]} / {slot[1]}"
                or job["conclusion"] != "success"
                or job["timing_status"] != "complete"
                or job["wall_seconds"] != int(row["job_seconds"])
                or row["verdicts"] != verdicts):
            raise ValueError(f"unexpected job timing, origin or verdict for {slot}")
        checked.add(slot)
    planned = {(i, arm) for i in range(pairs) for arm in ("tree", "image")}
    scheduled = {job["name"] for job in jobs.values() if job["name"].startswith("pair ")}
    if checked != planned or scheduled != {f"pair {i} / {arm}" for i, arm in planned}:
        raise ValueError(f"incomplete matrix, missing {planned - checked}, unexpected {checked - planned}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv", type=Path)
    parser.add_argument("report", type=Path)
    parser.add_argument("pairs", type=int)
    parser.add_argument("verdicts")
    args = parser.parse_args()
    with args.csv.open(newline="") as stream:
        validate(csv.DictReader(stream), json.loads(args.report.read_text()), args.pairs, args.verdicts)
    print(f"{2 * args.pairs} job durations and verdict sequences verified.")
