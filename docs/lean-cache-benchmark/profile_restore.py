"""Split upstream cache restores into extraction and remaining step time."""
import csv
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
import json
from pathlib import Path
import re
import subprocess

root = Path(__file__).parent
repo = "lefttosolve2/open-math-agents"


def parse(job):
    path = root / f"upstream-{job['job_id']}.log"
    log = path.read_text(errors="replace") if path.exists() else subprocess.check_output(
        ["gh", "api", f"repos/{repo}/actions/jobs/{job['job_id']}/logs"]).decode(errors="replace")
    matches = re.findall(r"^(\S+) \[command\]/usr/bin/tar -xf .*/cache\.tzst .*", log, re.M)
    ends = re.findall(r"^(\S+) Cache restored successfully", log, re.M)
    sizes = re.findall(r"Cache Size: .*?\((\d+) B\)", log)
    keys = re.findall(r"Cache restored from key: (\S+)", log)
    if any(len(x) != 1 for x in (matches, ends, sizes, keys)):
        raise ValueError(f"ambiguous restore for {job['job_id']}")
    start, end = [datetime.fromisoformat(t.replace("Z", "+00:00")) for t in (matches[0], ends[0])]
    extract = round((end-start).total_seconds(), 2)
    region = re.search(r"^\S+ Region: ([\w-]+)$", log, re.M)
    image = re.search(r"Runner Image\n\S+ Image: ([^\n]+)\n\S+ Version: ([^\n]+)", log)
    return dict(region=region[1] if region else "unknown", image=image[2] if image else "unknown", job_id=job["job_id"], run_id=job["run_id"], key=keys[0], archive_bytes=int(sizes[0]),
                restore_s=job["cache_s"], extraction_s=extract,
                transfer_and_overhead_s=round(job["cache_s"]-extract, 2))


if __name__ == "__main__":
    jobs = json.loads((root / "upstream-queue.json").read_text())["jobs"]
    with ThreadPoolExecutor(max_workers=4) as pool:
        rows = list(pool.map(parse, [j for j in jobs if j["cache_s"] is not None]))
    with (root / "upstream-extraction.csv").open("w", newline="") as out:
        writer = csv.DictWriter(out, fieldnames=rows[0])
        writer.writeheader()
        writer.writerows(rows)
