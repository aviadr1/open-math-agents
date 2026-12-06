"""Time or mutation-check section 9 of the site-batch test against its real worker."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory
import time


def measure(checkout, mode):
    source = (checkout / "tests/test_site_batch.sh").read_text()
    fixture = (source[:source.index("# 1. Not live:")]
               + source[source.index("# 9. Checks longer"):source.index("# 9b.")]
               + '\nexit "$FAILS"\n')
    worker = (checkout / "tools/site_batch.sh").read_text()
    if mode == "wrong_clamp":
        if worker.count("< 60 ? 60 :") != 1:
            raise ValueError("could not identify the minimum renewal interval")
        worker = worker.replace("< 60 ? 60 :", "< 60 ? 1 :")
    elif mode == "missing_background_renewal":
        begin = worker.index("      queue_api ", worker.index('command sleep "$renew_every"'))
        end = worker.index("\n", begin)
        worker = worker[:begin] + "      :" + worker[end:]
    with TemporaryDirectory() as name:
        dest = Path(name)
        (dest / "tests").mkdir()
        (dest / "tools").mkdir()
        (dest / "tests/test_site_batch.sh").write_text(fixture)
        (dest / "tools/site_batch.sh").write_text(worker)
        for path in ["tests/mock_site.py", "tools/batch_lib.sh", "tools/git_merge.sh"]:
            shutil.copyfile(checkout / path, dest / path)
        started = time.monotonic()
        result = subprocess.run(["bash", "tests/test_site_batch.sh"], cwd=dest,
                                capture_output=True, text=True, timeout=150)
        duration = round(time.monotonic()-started, 2)
        failures = [line for line in result.stderr.splitlines() if line.startswith("FAIL:")]
        expected = 0 if mode == "normal" else 1
        passed = ((result.returncode != 0) == expected
                  and (mode == "normal" or any("slow checks:" in line for line in failures)))
        return {"case": mode, "seconds": duration, "returncode": result.returncode,
                "matched_expectation": passed, "failures": failures}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkout", type=Path)
    parser.add_argument("--mutations", action="store_true")
    args = parser.parse_args()
    modes = ["normal", "wrong_clamp", "missing_background_renewal"] if args.mutations else ["normal"]
    with ThreadPoolExecutor(max_workers=len(modes)) as pool:
        results = list(pool.map(lambda mode: measure(args.checkout,mode), modes))
    print(json.dumps(results, indent=2))
    if not all(row["matched_expectation"] for row in results):
        raise SystemExit(1)
