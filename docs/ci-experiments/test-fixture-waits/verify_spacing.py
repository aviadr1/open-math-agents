"""Run the fixture's dedicated push-spacing check with its real and disabled guard."""
import argparse
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("checkout", type=Path)
args = parser.parse_args()
source = (args.checkout / "tests/test_batch_pr.sh").read_text()
section = source[:source.index("# 1. Not titled")] + source[source.index("echo $(( $(date +%s) - 10 ))"):source.index("# 12c.")]
# The original hosted fixture leaves a two-second gap, including Git setup.
# Leave eight seconds in this isolated control so local setup jitter cannot
# consume the gap before the worker gets to evaluate its spacing policy.
section = section.replace("$(date +%s) - 10", "$(date +%s) - 4")
for broken in (False, True):
    with TemporaryDirectory() as name:
        dest=Path(name)
        (dest / "tests").mkdir()
        (dest / "tools").mkdir()
        (dest / "tests/test_batch_pr.sh").write_text(section)
        for file in ("batch_pr.sh", "batch_lib.sh", "gh_get.sh"):
            shutil.copyfile(args.checkout / "tools" / file, dest / "tools" / file)
        if broken:
            with (dest / "tools/batch_lib.sh").open("a") as out:
                out.write('\ngap_wait_for() { echo 0; }\n')
        p=subprocess.run(["bash","tests/test_batch_pr.sh"],cwd=dest,text=True,capture_output=True,timeout=45)
        if (p.returncode != 0) != broken or (broken and "the push gap was not kept" not in p.stderr):
            raise SystemExit(p.stderr)
        print(f"spacing guard {'disabled' if broken else 'enabled'}: fixture exit {p.returncode}")
