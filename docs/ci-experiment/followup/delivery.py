"""Recompute the elapsed-time comparison from the published proof and PR snapshots."""
import csv
from datetime import datetime
from pathlib import Path
from statistics import median

HERE = Path(__file__).parent
with (HERE.parent / "proof-runs.csv").open() as source:
    costs = {row["run_id"]: int(row["restore_seconds"]) for row in csv.DictReader(source)}
with (HERE / "pr-delivery.csv").open() as source:
    rows = list(csv.DictReader(source))

for origin in ("run_created", "pr_opened"):
    durations, projected, instant = [], [], []
    for row in rows:
        assert row["check_head"] == row["pr_head_observed"]
        seconds = (datetime.fromisoformat(row["check_completed"]) - datetime.fromisoformat(row[origin])).total_seconds()
        restore = costs[row["run"]]
        durations.append(seconds)
        projected.append(seconds / (seconds - 0.75 * restore))
        instant.append(seconds / (seconds - restore))
    print(origin, "heads",len(durations), "median_s",median(durations), "4x_restore_median_speedup",round(median(projected), 3),
          "4x_restore_halves_interval",sum(s >= 2 for s in projected), "instant_restore_halves_interval",sum(s >= 2 for s in instant))
