"""Replay optional OMA compiled-cache eligibility over one frozen PR cohort.

Usage: python3 classify.py cohort > routes.csv
The input is the published import graph and PR file list at the same snapshot.
Overlap is retrospective. Only the two named seeds have fork benchmark data.
"""
import argparse
import csv
import json
import io
import sys
from collections import defaultdict
from pathlib import Path

SERIAL_SEED = "OMAReductions.R_Erdos1052_erdos_1052_R1_H2_R1_H1_R2"
PARALLEL_SEED = "OMAReductions.R_mo_306499_R1"
PREFIXES = ("OMAStatements.", "OMAReductions.")


def trace(imports, graph):
    seen = set()
    missing = set()
    todo = list(imports)
    while todo:
        module = todo.pop()
        if not module.startswith(PREFIXES) or module in seen or module in missing:
            continue
        node = graph.get(module)
        if node is None:
            missing.add(module)
        else:
            seen.add(module)
            todo.extend(node["imports"])
    return seen, missing


def replay(folder, out, seed=SERIAL_SEED):
    def load(name):
        return json.loads((folder / name).read_text())

    graph = load("merged-imports.json")
    files = {(r["number"], r["path"]): trace(r["imports"], graph)
             for r in load("imports.json")}
    users = defaultdict(set)
    for (number, _), (seen, missing) in files.items():
        if not missing:
            for module in seen:
                users[module].add(number)

    seed_modules, unknown = trace([seed], graph)
    if unknown:
        raise ValueError(f"incomplete seed manifest: {unknown}")

    writer = csv.writer(out)
    writer.writerow(["pr", "file", "change", "oma_modules", "shared_with_other_pr",
                     "serial_seed", "parallel_seed", "covered_seed_modules", "route"])
    for pr in load("pr-sample.json"):
        for f in pr["files"]:
            key = pr["number"], f["path"]
            seen, missing = files.get(key, (set(), set()))
            shared = sum(bool(users[m] - {pr["number"]}) for m in seen)
            serial, parallel = seed in seen, PARALLEL_SEED in seen
            if key not in files:
                route = ("untraced" if f["path"].split("/")[0] in
                         {"proofs", "reductions", "statements"} else "outside-proof-check")
            elif missing:
                route = "unresolved"
            elif serial:
                route = ("timed-serial-prefix" if seed == SERIAL_SEED else "requested-seed")
            elif parallel:
                route = "timed-parallel-prefix"
            elif shared:
                route = "unpriced-repeat"
            else:
                route = "no-observed-cross-PR-reuse"
            writer.writerow([*key, f["changeType"], len(seen), shared, int(serial),
                             int(parallel), len(seen & seed_modules), route])


def by_pr(folder, out, seed):
    detail = io.StringIO()
    replay(folder, detail, seed)
    detail.seek(0)
    groups = defaultdict(list)
    for row in csv.DictReader(detail):
        groups[row["pr"]].append(row)
    writer = csv.writer(out)
    writer.writerow(["pr", "changed_files", "coverage", "unresolved_files"])
    for pr, rows in groups.items():
        uncertain = sum(r["route"] in {"unresolved", "untraced"} for r in rows)
        if any(r["serial_seed"] == "1" for r in rows):
            coverage = "full-prefix"
        elif any(int(r["covered_seed_modules"]) for r in rows):
            coverage = "ancestor-only"
        elif uncertain:
            coverage = "unknown"
        elif all(r["route"] == "outside-proof-check" for r in rows):
            coverage = "outside-proof-check"
        else:
            coverage = "disjoint"
        writer.writerow([pr, len(rows), coverage, uncertain])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("snapshot", type=Path)
    parser.add_argument("--seed", default=SERIAL_SEED,
                        help="root of the proposed artifact in the pinned import graph")
    parser.add_argument("--by-pr", action="store_true", help="summarize the file decisions by pull request")
    args = parser.parse_args()
    if args.by_pr:
        by_pr(args.snapshot, sys.stdout, args.seed)
    else:
        replay(args.snapshot, sys.stdout, args.seed)
