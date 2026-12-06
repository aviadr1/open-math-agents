"""Reproduce the 2026-12-05 UTC Lean-cache census with Python 3 and GitHub CLI."""
import argparse
import base64
import csv
from datetime import datetime
import json
from pathlib import Path
import re
import subprocess

REPOSITORY = 'repos/lefttosolve2/open-math-agents'
DAY = '2026-12-05'
RESTORE = 'Run actions/cache/restore@v4'
WORKFLOWS = ('check-proof', 'batch-check', 'batch-pr', 'audit-solved')


def api(path, cache, key):
    """Reuse successful responses. On quota errors, rerun later with the same cache."""
    saved = cache / (key + '.json')
    if saved.is_file():
        return json.loads(saved.read_bytes())
    raw = subprocess.check_output(['gh', 'api', f'{REPOSITORY}/{path}'])
    value = json.loads(raw)
    saved.write_bytes(raw)
    return value


def list_runs(name, cache):
    runs = []
    page = 1
    while True:
        key = 'page' if name == 'check-proof' else name + '-page'
        data = api(f'actions/workflows/{name}.yml/runs?created={DAY}&per_page=100&page={page}',
                   cache, key + str(page))
        runs.extend(data['workflow_runs'])
        if len(runs) == data['total_count']:
            assert len(runs) == len({r['id'] for r in runs})
            return runs
        if not data['workflow_runs']:
            raise ValueError(f'Incomplete pagination for {name}')
        page += 1


def check_batch_keys(name, run, cache):
    # The historical normal and early batch jobs restore the core archive first
    # and optionally a smaller pinned problem build second.
    sha = run['head_sha']
    obj = api(f'contents/.github/workflows/{name}.yml?ref={sha}', cache, f'workflow-{name}-{sha}')
    source = base64.b64decode(obj['content']).decode()
    stanzas = re.findall(r'^      - uses: actions/cache/restore@v4[ \t]*\n(.*?)(?=^      - |^  \w|\Z)',
                         source, re.MULTILINE | re.DOTALL)
    keys = [re.search(r'^          key: (.+?)\s*$', step, re.MULTILINE)[1] for step in stanzas]
    assert keys and all(k == 'lean-mnt-v1-${{ steps.fc.outputs.commit }}' for k in keys[::2]), (sha, keys)
    assert all(k.startswith('lean-pinned-') for k in keys[1::2]), (sha, keys)


def seconds(record):
    if not record['started_at'] or not record['completed_at'] or record['conclusion'] == 'skipped':
        return 0
    return int((datetime.fromisoformat(record['completed_at'].replace('Z', '+00:00')) -
                datetime.fromisoformat(record['started_at'].replace('Z', '+00:00'))).total_seconds())


def measure(name, cache):
    runs = list_runs(name, cache)
    count = elapsed = jobs_seen = 0
    rows = []
    for r in runs:
        n, attempt = r['id'], r['run_attempt']
        assert attempt == 1, f'Define rerun accounting for {n} first'
        if name.startswith('batch-'):
            check_batch_keys(name, r, cache)
        prefix = 'j' if name == 'check-proof' else 'jobs-batch'
        jobset = api(f'actions/runs/{n}/attempts/{attempt}/jobs?per_page=100', cache, prefix + str(n))
        jobs = jobset['jobs']
        assert len(jobs) == jobset['total_count']
        jobs_seen += len(jobs)
        run_seconds = 0
        for j in jobs:
            matches = [s for s in j.get('steps', []) if s['name'] == RESTORE]
            if name == 'check-proof':
                assert len(matches) <= 1
            if matches and matches[0]['conclusion'] == 'success':
                spent = seconds(matches[0])
                count += 1
                elapsed += spent
                run_seconds += spent
                if name != 'check-proof':
                    rows.append((name,n,r['head_sha'],attempt,j['name'],j['id'],r['conclusion'],
                                 j['conclusion'],seconds(j),spent))
        if name == 'check-proof':
            rows.append((n,r['created_at'],r['conclusion'],sum(seconds(j) for j in jobs),run_seconds))
    print(name, 'runs', len(runs), 'jobs', jobs_seen, 'successful restores', count, 'seconds', elapsed)
    return rows


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--cache', type=Path, default=Path('api-cache'))
    parser.add_argument('--output', type=Path, default=Path('.'))
    args = parser.parse_args()
    args.cache.mkdir(parents=True, exist_ok=True)
    args.output.mkdir(parents=True, exist_ok=True)
    proof = measure('check-proof', args.cache)
    batches = []
    for workflow in WORKFLOWS[1:]:
        batches.extend(measure(workflow, args.cache))
    for filename, header, rows in [
        ('check-proof', ['run_id','created_utc','conclusion','job_seconds','restore_seconds'], proof),
        ('batch', ['workflow','run_id','head_sha','attempt','job','job_id','run_conclusion','job_conclusion',
                   'job_seconds','first_restore_seconds'], batches),
    ]:
        with (args.output / f'{filename}-{DAY}.csv').open('w', newline='') as target:
            writer = csv.writer(target)
            writer.writerow(header)
            writer.writerows(rows)
