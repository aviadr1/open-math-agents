# Lease renewal in proof-queue CI

The mock site integration test pays for one real minute to see a lease renewed while a check is active. The candidate supplies the production background loop with a tick only after the test checker has started waiting. It waits for the mock site to receive a new renewal before completing the proof. Only that test invocation receives the alternate sleep command. A watchdog fails the test if either side stops responding.

![Measured duration for the lease section and the full test](renewal.png)

| Scope | Original | Controlled tick | Measurement |
|---|---:|---:|---|
| Renewal section on the same local host | 72.69 s | 7.87 s | 9.24× as fast, one run per version |
| Full hosted fixture, pair 1 | 255 s | 198 s | 57 s saved |
| Full hosted fixture, pair 2 | 255 s | 160 s | 95 s saved |
| Whole hosted jobs, pairs 1 and 2 | 261, 261 s | 204, 168 s | 57, 93 s saved |

The mean full-fixture duration fell from 255 s to 179 s (29.8%). Each job used a fresh standard GitHub-hosted Ubuntu runner. Between-run variation makes 76 s a sample mean. The isolated section directly measures the 65-second wait. [Hosted run](https://github.com/aviadr1/open-math-agents/actions/runs/47668781788) · [Paired job data](hosted.csv) · [CI-esta report](ci-observability.json)

## Preserving what the fixture tests

The production worker requests an interval clamped to at least 60 seconds. Only an actual request to sleep for 60 seconds can read the test tick. The production worker must then send a new renewal request while the checker is waiting. The original process cleanup, receipt landing, malformed interval and request-count assertions still run.

The normal isolated fixture passed. Two deliberately broken copies of the production worker both failed the test. One used a one-second minimum and the other omitted background renewal. Each failure occurred in the expected slow-check case. The production worker is identical in both benchmark arms. [Mutation results](mutation-results.json)

## How often it runs

Of the 100 previously sampled upstream push runs, 73 completed the site fixture. In 59 the fixture was byte-for-byte identical to the tested baseline. Of these, 26 would already be filtered under the pending restart-marker PR and 33 fall outside its verified marker-only set. The latter 33 had a median fixture time of 243 s. Applying the isolated 64.82 s difference once per qualifying execution gives roughly **36 additional runner-minutes across those 33 runs**. This is a replay estimate. The four hosted jobs above are the measured before/after result. [Historical job ledger with fixture blob IDs](exposure.csv) · [Original push manifest](https://github.com/aviadr1/open-math-agents/blob/c0447a1494c1b766b54f247038a0529914f48ad0/docs/ci-experiment/push-runs.csv)

## Reproduction

The fork benchmark has both arms at commit `83ba4eb9f25992ad895ca39c51b675051c7e2ddc`. The control checks out the original fixture from `cda26a81d609a8d0554b7dbbb2c33a0fa485557a`. Both run `bash tests/test_site_batch.sh` in full. All four passed. To reproduce only the lease section, run `python3 check_renewal.py /path/to/checkout` against each revision. To verify the failures on the candidate, add `--mutations`. These local checks need Bash, jq, Git, Python, GNU timeout and a loopback port for the mock site. [Workflow and fixture](https://github.com/aviadr1/open-math-agents/tree/83ba4eb9f25992ad895ca39c51b675051c7e2ddc)
