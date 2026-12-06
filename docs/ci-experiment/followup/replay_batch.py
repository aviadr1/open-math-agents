"""Revisit the early-eligibility and publication-time hypotheses on a frozen upstream batch."""
import collections
import concurrent.futures
import datetime
import hashlib
import io
import json
from pathlib import Path
import subprocess
import sys
import zipfile

REPO = "lefttosolve2/open-math-agents"
RUN = 47646982230
SEED = 47641865293  # Printed by the run's early-worker log for both inputs.
HERE = Path(__file__).resolve().parent
SCRATCH = HERE / "batch-cache"
SCRATCH.mkdir(exist_ok=True)
def api(path, raw=False):
    key = hashlib.sha256(path.encode()).hexdigest()
    f = SCRATCH / key
    if not f.exists():
        cmd = ["gh", "api", "--method", "GET"]
        if raw:
            cmd += ["-H", "Accept: application/vnd.github.raw+json"]
        f.write_bytes(subprocess.check_output(cmd + ["repos/" + REPO + "/" + path], timeout=100))
    return f.read_bytes()
def details(path):
    return json.loads(api(path))
def artifacts(run):
    result = details(f"actions/runs/{run}/artifacts?per_page=100")
    assert result["total_count"] == len(result["artifacts"])
    return result["artifacts"]
def archive(a):
    return zipfile.ZipFile(io.BytesIO(api("actions/artifacts/" + str(a["id"]) + "/zip")))
def read_rows(a):
    with archive(a) as z:
        records = [json.loads(row) for row in z.read("verdicts.jsonl").splitlines()]
    return a, records
run = details(f"actions/runs/{RUN}")
start = datetime.datetime.fromisoformat(run["created_at"]).timestamp()
sha = run["head_sha"]
for path in ("tools/batch_routes.py", "data/catalog.json"):
    (SCRATCH / Path(path).name).write_bytes(api(f"contents/{path}?ref={sha}", raw=True))
for a in artifacts(SEED):
    if a["name"] not in ("bcensus", "bv-0"):
        continue
    dest = SCRATCH / ("census" if a["name"] == "bcensus" else "shard")
    dest.mkdir(exist_ok=True)
    with archive(a) as z:
        for name in ("routes.tsv", "done.tsv", "rej.tsv", "rej-partial.tsv", "reviewed.tsv", "recheck.tsv", "discovery.tsv"):
            if name in z.namelist():
                (dest / name).write_bytes(z.read(name))
all_artifacts = [a for a in artifacts(RUN) if a["name"].startswith("bv-")]
fresh = {}
first_artifact = float("inf")
with concurrent.futures.ThreadPoolExecutor(5) as pool:
    for a, rows in pool.map(read_rows, all_artifacts):
        current = [r for r in rows if r["t"] >= start and r["verdict"] in ("accepted", "rejected")]
        if not current:
            continue
        first_artifact = min(first_artifact, datetime.datetime.fromisoformat(a["created_at"]).timestamp())
        for r in current:
            key = (r["pr"], r["head"], r["merge"])
            if key not in fresh or fresh[key]["t"] > r["t"]:
                fresh[key] = r
live = SCRATCH / "frozen-verdict-heads.txt"
live.write_text("".join(f"{p} {h} {m}\n" for p, h, m in sorted(fresh)))
print("run", RUN, "seed_run", SEED, "head", sha, "surviving_shard_artifacts", len(all_artifacts))
print("fresh_PR_head_merge_count", len(fresh), "distinct_PR_and_head", len({k[:2] for k in fresh}))
print("fresh_kinds", dict(collections.Counter((r["kind"],r["verdict"]) for r in fresh.values())))
first = min(r["t"] for r in fresh.values())
print("first_fresh_recorded_after_s", first - start, "first_fresh_artifact_after_s", first_artifact - start, "publication_gap_s", first_artifact - first)
for shards in [64, 1]:
    printed = subprocess.check_output([sys.executable, "-I", str(SCRATCH / "batch_routes.py"), "early", str(SCRATCH), str(live), str(SCRATCH / "catalog.json"), str(shards)])
    print("routing_modulus", shards, "eligible_frozen_heads_among_eventual_records_limit12", len(printed.splitlines()))
    print(printed.decode().strip())
# Locate which earlier eligibility condition prevents fan-out from helping this cohort.
heads = {head.encode() for _, head, _ in fresh}
routes = {}
for path in ("census/routes.tsv", "shard/routes.tsv"):
    for line in (SCRATCH / path).read_bytes().splitlines():
        _, head, file = line.split(b"\t")
        if head in heads:
            routes.setdefault(head, set()).add(file)
assert (SCRATCH / "census/discovery.tsv").stat().st_size == 0
assert all(len(paths) == 1 for paths in routes.values())
catalog = json.loads((SCRATCH / "catalog.json").read_bytes())["problems"]
allowed = {f"proofs/{p['id']}.lean".encode() for p in catalog
           if p['module'] == 'Mathlib' or p['module'].startswith('FormalConjectures.')}
files = [next(iter(paths)) for paths in routes.values()]
print("unique_heads_with_prior_hint", len(files), "matching_standalone_catalog", sum(f in allowed for f in files))
print("hinted_path_kinds", dict(collections.Counter(f.split(b"/")[0].decode() for f in files)))
