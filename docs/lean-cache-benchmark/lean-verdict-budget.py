"""Count which observed proof verdicts could halve if just one step got faster."""
import json
from pathlib import Path
from statistics import median

report = json.loads(Path(__file__).with_name("lean-checks-1855.json").read_text())
for stage in ("cache_s", "proof_s"):
    pairs = [(job["verdict_s"], job[stage]) for job in report["jobs"]
             if job.get("verdict_s") is not None and job.get(stage) is not None]
    assert all(0 <= step <= elapsed for elapsed, step in pairs)
    # A fourfold improvement saves three quarters of the old step time.
    at_four = sum(3 * step >= 2 * elapsed for elapsed, step in pairs)
    perfect = sum(2 * step >= elapsed for elapsed, step in pairs)
    print(f"{stage}: n={len(pairs)}, median step={median(s for _, s in pairs)}s,"
          f" 2x verdict at 4x step={at_four}, 2x at zero step time={perfect}")
