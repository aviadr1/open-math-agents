"""Reproduce the upstream CI impact cohorts. Requires gh with public Actions read access."""
import csv
from collections import Counter
import concurrent.futures
import json
from datetime import datetime
import subprocess
from pathlib import Path
import sys
import time

BASE = Path(__file__).parent.resolve()
REPO = "lefttosolve2/open-math-agents"
OUTPUT = BASE
PREFIX = "repos/" + REPO + "/"
MARKERS = {".github/batch-check-restart", ".github/batch-restart", ".github/merger-restart"}
CORPUS = ("proofs/", "reductions/", "statements/")
CUTOFF = "2026-12-06T20:45:00Z"


def request(args):
    for delay in (1, 4, 12, 30):
        result = subprocess.run(["gh", "api", *args], capture_output=True)
        if result.returncode == 0:
            return json.loads(result.stdout)
        if "403" in result.stderr.decode() or "429" in result.stderr.decode():
            time.sleep(60)
        else:
            time.sleep(delay)
    raise RuntimeError(result.stderr.decode()[:300])


def api(endpoint):
    return request([PREFIX + endpoint])


def parallel(fn, rows):
    with concurrent.futures.ThreadPoolExecutor(4) as executor:
        return list(executor.map(fn, rows))


def store(name, rows):
    with (OUTPUT / (name + ".csv")).open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=rows[0])
        writer.writeheader()
        writer.writerows(rows)


def sec(start, end):
    return int((datetime.fromisoformat(end) - datetime.fromisoformat(start)).total_seconds())


def jobs(run, attempt):
    prefix = f"actions/runs/{run}/attempts/{attempt}/jobs"
    data = api(prefix + "?per_page=100")
    assert len(data["jobs"]) == data["total_count"]
    return data["jobs"]


def duration(j):
    # A cancelled, unassigned job may carry synthetic creation/completion timestamps.
    if not j.get("runner_name") or j["conclusion"] == "skipped":
        return 0
    assert j["started_at"] and j["completed_at"]
    return max(0, sec(j["started_at"], j["completed_at"]))


def switches(r):
    suite = api("check-suites/" + str(r["check_suite_id"]))
    before, after = suite["before"], suite["after"]
    # A cancelled/merged suite can omit the push boundary. Expose that as unknown.
    simple = False
    paths = set()
    names = []
    cmp = {"total_commits": ""}
    if after == r["head_sha"] and before and set(before) != {"0"}:
        cmp = api(f"compare/{before}...{after}?per_page=1")
        names = [f["filename"] for f in cmp["files"]]
        simple = (cmp["status"] == "ahead" and cmp["merge_base_commit"]["sha"] == before
                  and len(names) < 300 and cmp["total_commits"] <= 1000)
        oldnames = [f["previous_filename"] for f in cmp["files"] if "previous_filename" in f]
        paths = set(names + oldnames)
    skip = bool(simple and paths & MARKERS and all(f in MARKERS or f.startswith(CORPUS) for f in paths))
    js = jobs(r["id"], r["run_attempt"])
    steps = [s for j in js for s in j["steps"] if s["conclusion"] == "success"]
    fixture = [s for s in steps if s["name"].startswith(("Shared batch proof discovery", "The site's queue landed by the batch job"))]
    return dict(run=r["id"], created=r["created_at"], conclusion=r["conclusion"], before=before, after=after,
                commits=cmp["total_commits"], files=len(names), diff_verified=int(simple), paths=" ".join(sorted(paths)),
                skip=int(skip), runner_s=sum(map(duration, js)), fixture_steps=len(fixture),
                fixture_s=sum(sec(s["started_at"], s["completed_at"]) for s in fixture))


def pushes():
    frozen = BASE / "push-cohort.json"
    if frozen.exists():
        runs = json.loads(frozen.read_text())
    else:
        runs = api(f"actions/workflows/test.yml/runs?event=push&branch=main&status=completed&created=%3C{CUTOFF}&per_page=100")["workflow_runs"]
        keys = ("id","head_sha","check_suite_id","run_attempt","created_at","conclusion")
        frozen.write_text(json.dumps([{k:r[k] for k in keys} for r in runs],indent=2)+"\n")
    assert len(runs) == 100 and all(r["run_attempt"]==1 for r in runs)
    rows=parallel(switches,runs)
    store("pushes",rows)
    print("Push totals", Counter(r["skip"] for r in rows),
          sum(r["runner_s"] for r in rows), sum(r["runner_s"] for r in rows if r["skip"]))


def hour():
    prefix = "actions/runs?created=2026-12-06T13:00:00Z..2026-12-06T13:59:59Z&per_page=100"
    first=api(prefix); runs=first["workflow_runs"]
    assert first["total_count"]<=1000
    for page in range(2,(first["total_count"]+99)//100+1):
        runs.extend(api(prefix+f"&page={page}")["workflow_runs"])
    assert len({r["id"] for r in runs})==first["total_count"] and all(r["status"]=="completed" for r in runs)
    def one(r):
        out=[]
        for attempt in range(1,r["run_attempt"]+1):
            js=jobs(r["id"],attempt)
            for j in js:
                out.append(dict(workflow=r["path"].split("/")[-1], run=r["id"], attempt=attempt, event=r["event"], created=r["created_at"],
                                job=j["id"], name=j["name"], conclusion=j["conclusion"], runner_s=duration(j),
                                checkout_s=sum(sec(s["started_at"],s["completed_at"]) for s in j["steps"] if s["name"]=="Main with history, for the checks and the batch commit" and s["conclusion"]=="success")))
        if not out:
            out.append(dict(workflow=r["path"].split("/")[-1],run=r["id"],attempt=r["run_attempt"],event=r["event"],created=r["created_at"],job="",name="",conclusion=r["conclusion"],runner_s=0,checkout_s=0))
        return out
    rows=[row for group in parallel(one,runs) for row in group]
    store("hour",rows)
    print("hour",len(runs),len(rows),sum(r['runner_s'] for r in rows))


def prs():
    query='''query($after:String){repository(owner:"lefttosolve2",name:"open-math-agents"){pullRequests(first:60,orderBy:{field:CREATED_AT,direction:DESC},after:$after){pageInfo{endCursor}nodes{number title createdAt changedFiles files(first:100){nodes{path}}}}}}'''
    cursor=None; data=[]
    while len(data)<500:
        req=["graphql","-f","query="+query]
        if cursor:req+=["-f","after="+cursor]
        batch=request(req)["data"]["repository"]["pullRequests"]
        data += [p for p in batch["nodes"] if p["createdAt"]<CUTOFF]
        cursor=batch["pageInfo"]["endCursor"]
    data=data[:500]
    assert len({p["number"] for p in data})==500
    rows=[]
    for p in data:
        paths=[f["path"] for f in p["files"]["nodes"]]
        if len(paths)!=p["changedFiles"]:
            pages=request(["--paginate","--slurp",PREFIX+f'pulls/{p["number"]}/files?per_page=100'])
            paths=[f["filename"] for page in pages for f in page]
        assert len(paths)==p["changedFiles"]
        title=p["title"].lower()
        batch=title.startswith("[batch]")
        infra=title.startswith("[infra]")
        suite=any(not f.startswith(CORPUS) for f in paths)
        proof=any(f.startswith(CORPUS) for f in paths) and not batch and not infra
        staging=lambda f: f in {".github/workflows/checker-staging.yml",".github/workflows/check-proof.yml","tools/check.sh","tools/lint.py","tools/oma_stage.lean","tools/proof_checkout.py","tests/test_check_staging.py"}
        added_stage=any(f in {"tools/batch_check.sh","tests/test_batch_source_snapshot.sh"} for f in paths) and not any(map(staging,paths))
        rows.append(dict(pr=p["number"],created=p["createdAt"],title=p["title"],changed_files=len(paths),batch=int(batch),infra=int(infra),test_suite=int(suite),
                         individual_proof_route=int(proof),added_staging_trigger=int(added_stage),paths=" ".join(paths)))
    store("prs",rows)
    print("PRs",rows[0]["pr"],rows[-1]["pr"],[sum(r[k] for r in rows) for k in ("batch","infra","test_suite","individual_proof_route","added_staging_trigger")])

if __name__=="__main__":
    {"prs":prs,"pushes":pushes,"hour":hour}[sys.argv[1]]()
