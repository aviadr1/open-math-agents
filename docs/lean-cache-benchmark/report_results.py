"""Reproduce the benchmark tables and the decision from the published CSV files."""
import csv
from pathlib import Path
from statistics import median, mean

root = Path(__file__).parent
trials = [
    ("Small proof, compressed image", "single", "47666743049"),
    ("Larger proof, compressed image", "heavy", "47668092533"),
    ("Preflight + three checks, compressed image", "mixed", "47666153413"),
    ("Small proof, uncompressed image", "raw", "47667071869"),
]
base = "https://github.com/aviadr1/open-math-agents/actions/runs/"


def samples(name):
    with (root / f"{name}.csv").open() as stream:
        arms = {}
        for row in csv.DictReader(stream):
            arms.setdefault(int(row["pair"]), {})[row["arm"]] = row
    return [arms[i] for i in sorted(arms)]


def values(pairs, arm, metric):
    return [int(p[arm][metric]) for p in pairs]


def savings(pairs, metric):
    return [a-b for a,b in zip(values(pairs,"tree",metric),values(pairs,"image",metric))]


def summary():
    lines = ["| Workload and hosted run | Pairs | Directory → image, seconds through checks¹ | Mean paired seconds saved¹ | Whole job, mean seconds saved |",
             "|---|---:|---:|---:|---:|"]
    for title, name, run in trials:
        pairs = samples(name)
        metric = "setup_through_checks_seconds"
        before, after = [median(values(pairs, arm, metric)) for arm in ("tree", "image")]
        diff = savings(pairs, metric)
        whole = mean(savings(pairs, "job_seconds"))
        lines.append(f"| [{title}]({base}{run}) | {len(pairs)} | {before:g} → {after:g} | {mean(diff):+.2f} | {whole:+.2f} |")
    return "\n".join(lines)


def details():
    lines = ["| Workload | Paired seconds saved through checks | Paired whole-job seconds saved |",
             "|---|---|---|"]
    for title, name, _ in trials:
        pairs = samples(name)
        diffs = [", ".join(f"{d:+d}" for d in savings(pairs, m))
                 for m in ("setup_through_checks_seconds", "job_seconds")]
        lines.append(f"| {title} | {diffs[0]} | {diffs[1]} |")
    return "\n".join(lines)


if __name__ == "__main__":
    print(summary(), details(), sep="\n\n")
