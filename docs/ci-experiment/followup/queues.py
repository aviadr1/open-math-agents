"""Measure job wait for upstream PR proof checks around the sampled restart."""
import csv, json, pathlib, subprocess, time, concurrent.futures
from datetime import datetime, timedelta, timezone
from urllib.parse import urlencode

HERE=pathlib.Path(__file__).parent
REPO="repos/lefttosolve2/open-math-agents/"
START=datetime.fromisoformat("2026-12-06T12:16:57+00:00")
END=datetime.fromisoformat("2026-12-06T12:39:21+00:00")
def get(path):
 for attempt in range(4):
  r=subprocess.run(["gh","api",REPO+path],capture_output=True)
  if not r.returncode:return json.loads(r.stdout)
  time.sleep(2**attempt)
 raise RuntimeError(path+" "+r.stderr.decode()[:150])
def seconds(a,b):return round((b-a).total_seconds())
def instant(s):return datetime.fromisoformat(s.replace("Z","+00:00"))
def runs():
 a,b=START-(END-START),END+(END-START)
 query={"event":"pull_request","created":a.strftime("%Y-%m-%dT%H:%M:%SZ")+".."+b.strftime("%Y-%m-%dT%H:%M:%SZ"),"per_page":100}
 rows=[]
 for pg in range(1,11):
  page=get("actions/workflows/check-proof.yml/runs?"+urlencode(dict(query,page=pg)))
  rows.extend(page["workflow_runs"])
  if len(rows)>=page["total_count"]:break
 assert len(set(r["id"] for r in rows))==page["total_count"]<1000
 return rows
def job(r):
 rows=[]
 for j in get(f"actions/runs/{r['id']}/attempts/1/jobs?per_page=100")["jobs"]:
  if j["name"]!="check" or j["conclusion"]=="skipped" or not j["started_at"] or not j.get("runner_id"):continue
  born,ready,start,end=map(instant,[r["created_at"],j["created_at"],j["started_at"],j["completed_at"]])
  if start<ready:raise ValueError(r["id"])
  group="before" if born<START else "during" if born<END else "after"
  overlap=max(0,seconds(max(ready,START),min(start,END)))
  rows.append([r['id'],j['id'],group,born.isoformat(),ready.isoformat(),start.isoformat(),end.isoformat(),seconds(ready,start),seconds(born,start),overlap,j["conclusion"]])
 return rows
if __name__=="__main__":
 data=runs()
 with concurrent.futures.ThreadPoolExecutor(5) as pool:
  rows=[r for rr in pool.map(job,data) for r in rr]
 with (HERE/"proof-queue.csv").open("w") as f:
  writer=csv.writer(f);writer.writerow(["run","job","window_by_run_creation","run_created","job_created","job_started","job_finished","job_wait_s","run_to_start_s","wait_overlapping_marker_s","result"]);writer.writerows(rows)
 print("workflow attempts queried",len(data),"jobs",len(rows),flush=True)
 for group in ["before","during","after"]:
  rr=[r for r in rows if r[2]==group];times=sorted(r[7] for r in rr)
  if times:print(group,len(rr),times[len(times)//2],times[(len(times)*9-1)//10],max(times),sum(r[9] for r in rr),sum(r[9]>0 for r in rr))
