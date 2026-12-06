#!/usr/bin/env bash
set -euo pipefail
start=$SECONDS
bash ci-lab/batch-delivered/seed.sh
python3 - <<'END'
from pathlib import Path
import os,shutil
build=Path(os.environ['OMA_FC'])/'.lake/build'; dest=Path('/mnt/oma/oma-sibling-seed')
dest.mkdir()
count=size=0
for f in build.rglob('*'):
    if not f.is_file():continue
    rel=f.relative_to(build)
    if not any(k in rel.parts for k in ('OMAStatements','OMAReductions')):continue
    to=dest/rel;to.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(f,to)
    size+=f.stat().st_size;count+=1
assert any(dest.rglob('R_mo_306499_R1.olean'))
print('SEED_ARCHIVE',count,size)
END
echo "SEED_PREP_SECONDS $((SECONDS-start))"
