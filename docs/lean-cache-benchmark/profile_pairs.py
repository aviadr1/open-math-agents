"""Profile the hosted-runner region, archive extraction, and checkout for both arms."""
import csv
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
import io
import json
from pathlib import Path
import re
import subprocess
import sys
import zipfile

root = Path(__file__).parent
repo = "aviadr1/open-math-agents"


def profile(kind):
    with (root / f"{kind}.csv").open() as stream:
        measured = list(csv.DictReader(stream))
    report = json.loads((root / f"{kind}-report/ci-observability.json").read_text())
    jobs = {str(j["job_id"]):j for j in report["latest_attempt_jobs"]}
    run = measured[0]["run_id"]
    blob = subprocess.check_output(["gh","api",f"repos/{repo}/actions/runs/{run}/logs"])
    archive = zipfile.ZipFile(io.BytesIO(blob))
    records = []
    for row in measured:
        arm, pair = row["arm"], row["pair"]
        prefix = f"pair {pair} _ {arm}/"
        setup = archive.read(prefix+"1_Set up job.txt").decode(errors="replace")
        restore_name, = [n for n in archive.namelist()
                         if n.startswith(prefix) and n.endswith("_Restore "+arm+".txt")]
        restore = archive.read(restore_name).decode(errors="replace")
        start, = re.findall(r"^(\S+) \[command\]/usr/bin/tar -xf .*/cache\.tzst .*",restore,re.M)
        end, = re.findall(r"^(\S+) Cache restored successfully",restore,re.M)
        region, = re.findall(r"^\S+ Region: ([\w-]+)$",setup,re.M)
        dt = datetime.fromisoformat(end) - datetime.fromisoformat(start)
        checkout, = [s for s in jobs[row["job_id"]]["steps"] if s["name"]=="Run actions/checkout@v4"]
        records.append(dict(workload=kind,job_id=row["job_id"],pair=pair,arm=arm,
                            region=region,checkout_s=checkout["wall_seconds"],
                            archive_extraction_s=round(dt.total_seconds(),2)))
    return records


if __name__ == "__main__":
    with ThreadPoolExecutor(max_workers=2) as pool:
        groups = list(pool.map(profile, sys.argv[1:]))
    with (root / "fork-extraction.csv").open("w",newline="") as out:
        writer=csv.DictWriter(out,fieldnames=groups[0][0])
        writer.writeheader()
        for group in groups:
            writer.writerows(group)
