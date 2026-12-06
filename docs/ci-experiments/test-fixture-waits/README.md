# Recovering time from two waits in the proof-queue test suite

| Full test, fresh hosted runners | Pair 1 | Pair 2 | Mean saving |
|---|---:|---:|---:|
| Batch pull-request integration | 187 → 55 s | 194 → 60 s | 133 s |
| Site batch integration | 255 → 198 s | 255 → 160 s | 76 s |

![Paired seconds saved on the original and updated upstream revisions](test-waits.png)

The **batch** test creates an independent local Git origin for each scenario. It used to leave the last-push timestamp from the old origin in the temporary directory. In scenario 12c a worker landed its first group on the new origin and found a timestamp left by scenario 12b. A local trace recorded the two mock submissions passing and the worker announcing a 138-second wait. Clearing that one file when resetting the mock repository reduced the observed local duration of scenario 12c from 141.72 to 3.78 seconds. All cases passed. The dedicated push-spacing case seeds a separate timestamp. Disabling the production spacing guard still causes the corresponding assertion to fail. For the isolated regression control we left eight seconds on the seeded deadline because the fixture setup consumed the original two-second window on the first attempt. The hosted pairs ran the original dedicated check exactly as written. [Trace excerpt](observed-gap.txt) · [Regression control](verify_spacing.py) · [Outcomes](spacing-verdicts.txt) · [Hosted job data](batch-hosted.csv) · [Run](https://github.com/aviadr1/open-math-agents/actions/runs/47669734106)

The **site** test now releases one 60-second lease timer while the checker is waiting, then requires the mock site to receive a fresh renewal. Both disabling the background worker and breaking the minimum interval still fail the test. The complete integration fixture passed on both arms of both pairs. [Full timer experiment and mutation controls](https://github.com/aviadr1/open-math-agents/tree/7819115ed35f79890fa5ad01347f825bdd96b401/docs/ci-experiments/site-renewal-clock) · [Hosted job data](site-hosted.csv) · [Run](https://github.com/aviadr1/open-math-agents/actions/runs/47668781788)

The 209-second sum is the sum of two independent step-level mean differences. In the [earlier replay of 100 upstream push test runs](https://github.com/aviadr1/open-math-agents/blob/7f4851905366b05a1e18e45cfe11213911680ee9/docs/ci-experiment/push-runs.csv), 33 jobs outside the verified marker-only set completed both steps using both exact tested fixture revisions. Applying 209 s to those jobs gives 6,897 runner-seconds (1h 55m) of additional capacity **as an estimate**. The production worker, queue policies, and GitHub billing were outside these fork comparisons. [Batch fixture exposure](batch-exposure.csv) · [Site fixture exposure](site-exposure.csv)

To reproduce, compare the pinned original at `cda26a81d609a8d0554b7dbbb2c33a0fa485557a` with `e747809241c2372fd381f87d40e09da17e754b95` for `bash tests/test_batch_pr.sh` and `83ba4eb9f25992ad895ca39c51b675051c7e2ddc` for `bash tests/test_site_batch.sh`. Each experiment ran the complete original checker and candidate on two pairs of fresh hosted runners. Use `python3 figure.py` to recreate the plot and `python3 verify_spacing.py /path/to/candidate` to reproduce the isolated control. CI-esta records step and whole-job timings. [Batch CI-esta report](batch-report.json) · [Site CI-esta report](site-report.json)

## Complete upstream PR validation

**Full upstream CI.** On this PR the time from workflow creation to the green test was **23m 09s → 28m 33s**. The two affected steps together took **8m 10s → 5m 26s**. The newer suite added purge and index tests (6m 21s together). The paired runs in the table hold production code fixed within each comparison. [Earlier green run](https://github.com/lefttosolve2/open-math-agents/actions/runs/47659691143) · [Current green run](https://github.com/lefttosolve2/open-math-agents/actions/runs/47670022485) · [Same-base controls](https://github.com/aviadr1/open-math-agents/actions/runs/47671824469)

Whole test-job occupancy was **23m 06s → 28m 11s**. The paired experiments isolate each test change. The two production runs measure elapsed time from workflow creation until the required test concluded. Proof submission, merging and publication have separate clocks. Their Git merge commits used different upstream bases. The updated-base fork run explicitly checked that production tools were identical between its arms. [Step-by-step comparison](upstream-steps.csv) · [Actual checkouts](checkout-revisions.json) · [Updated-base timing rows](updated-base.csv) · [Updated-base CI-esta report](updated-base-report.json)

A later push outside the 100-run replay changed only the batch-restart marker. Its test job hit the 30-minute limit in the 2,000-page sweep. [Push range](timeout-marker.json) · [Job annotation and timing](contemporary-main.json) · [Upstream run](https://github.com/lefttosolve2/open-math-agents/actions/runs/47669016308)

Run `python3 measure_pr.py` in this directory to reproduce the upstream step comparison from the two archived CI-esta reports.
