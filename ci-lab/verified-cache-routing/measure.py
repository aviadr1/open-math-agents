import json, os, subprocess, time
from pathlib import Path

env = os.environ
start = float((Path(env["RUNNER_TEMP"]) / "receipt.start").read_text())
if env["ARM"] == "hit":
    subprocess.run(["tar", "-xf", "/mnt/oma/prefix.tar", "-C", env["OMA_FC"] + "/.lake/build"], check=True)
delivery = time.monotonic() - start
work = Path(env["RUNNER_TEMP"]) / "case"
result = json.loads(subprocess.check_output(["bash", env["WS"] + "/tools/batch_check.sh", "commit",
                                            str(work), env["PR"], env["SUBMISSION"]]))
elapsed = time.monotonic() - start
assert result["verdict"] == "accepted", result
print("ROUTING_RESULT " + json.dumps(dict(pr=env["PR"], arm=env["ARM"], seconds=round(elapsed, 3),
      delivery_s=round(delivery, 3), verdict=result["verdict"], phases=(work/"times").read_text().strip())))
