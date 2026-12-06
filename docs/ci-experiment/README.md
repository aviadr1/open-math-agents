# Where Left to Solve spends CI time

See the [follow-up investigation](followup/README.md) for a main-branch cancellation, PR-to-check times, the full-day cache census, and a frozen replay of 54 batch verdicts.

## 1. Restart pushes consumed nearly ten hours of test capacity

In 100 consecutive push-triggered runs of upstream `test.yml` created December 3 at 07:52 through December 6 at 12:39 UTC, 2026, 38 pushes changed only worker restart markers. The corresponding test jobs consumed 35,516 of 89,141 runner-seconds (39.8%). Of those 38 runs, 29 consumed runner time and nine were cancelled before using any. Ignoring just the batch-submission restart alone would have avoided 28,155 seconds. Covering all three markers adds another 7,361 seconds.

The [100-run manifest](push-runs.csv) records the exact runs and attempts, including the other 62 runs in the denominator. The classification requires the sole parent of the head commit to match the check suite's before SHA, its after SHA to match the head, and the complete changed path set to contain only markers. This conservative rule gives no credit for multi-commit pushes. Runner time sums completed minus started for jobs with both timestamps and excludes skipped jobs. It excludes time waiting for a runner. The figure measures gross occupancy of marker-only jobs the filter suppresses. Filtering those pushes can also allow pending tests of configuration or code to execute. Other workflows can compete for the freed capacity. The effect on proof queue time needs measurement after deployment.

A representative restart occupied a standard hosted runner for **22m24s**. CI-esta measured **22m51s** to the gate including wait. GitHub also dispatched the batch worker for the same commit. The reporting tool was run once against public metadata and adds no dependency to CI. Standard hosted runner compute in a public repo is free. [Upstream test run](https://github.com/lefttosolve2/open-math-agents/actions/runs/47648323598) · [Batch worker](https://github.com/lefttosolve2/open-math-agents/actions/runs/47648323616) · [CI-esta report](ci-observability.md) · [Machine-readable report](ci-observability.json) · [GitHub billing](https://docs.github.com/en/billing/concepts/product-billing/github-actions)

## 2. Lean cache restore is a candidate for doubling proof-check speed

The [proof sample](proof-runs.csv) covers the 30 most recent successful upstream proof checks in the December 6 14:02 UTC snapshot. All 30 compiled and audited a proof. Median job duration was 117.5s, median restore 77s and median compile and audit 17s. Restore alone took more than half of 24 jobs. Across the 30 jobs it consumed 2,090 of 3,714 runner-seconds.

A fourfold improvement in restore time, holding all other steps fixed, would yield a twofold whole-job improvement on 9 of 30 jobs. For each row the projected duration is `job_seconds - 0.75 * restore_seconds`. Check [this 120s job](https://github.com/lefttosolve2/open-math-agents/actions/runs/47658025086) with a 76s restore. A separate [330s job](https://github.com/lefttosolve2/open-math-agents/actions/runs/47657854498) spent 157s compiling and 124s restoring. A cache change alone cannot halve that job.

A useful fork experiment would compare the current complete trusted cache with a smaller trusted archive of the same pinned toolchain and required library artifacts. Time the entire job on the same proof corpus, report cache size and verify identical compile and audit verdicts. The fourfold restore improvement is a target to test.

## 3. Investigate time to first new verdict on batch workers

One December 5 batch run used 53.72 runner-hours across 66 jobs. Its normal shard zero started work at 14:01:01 UTC, reported a merge-probe timeout at 14:18:38, and reached the discovery deadline with 7,603 merge refs still unfetched at 14:47:00. It logged a new pre-compilation rejection at 14:47:48. The trace identifies discovery as a place to investigate. The other shards may have been productive throughout. [Upstream batch run](https://github.com/lefttosolve2/open-math-agents/actions/runs/47523117922) · [Shard zero log](https://github.com/lefttosolve2/open-math-agents/actions/runs/47523117922/job/145698700985)

Measure time to the first newly computed verdict and distinct verdicts per runner-hour. Compare the current shared discovery and routing logic against a version which begins processing verified candidates in smaller groups while continuing discovery. A 2× improvement on this shard would mean its first new verdict within about 23 minutes and a 10× improvement within about five minutes. These are experimental targets. Check total distinct verdicts as well as startup latency.

## Reproduce the restart result

With an authenticated GitHub CLI, run `python3 replay.py` from this directory. It reads the pinned run manifest, rechecks upstream job timings and the source of each classified push, and reports any mismatch. GitHub retains run metadata and logs for a limited time.

To regenerate the detailed report, use [CI-esta](https://github.com/gigaverse-app/ci-esta/tree/0fef426635007de04fa59ca7f5199e2a085ab295) with a read-only GitHub token available to the process.

```sh
ci-esta report --repository lefttosolve2/open-math-agents --run-id 47648323598 --gate test --critical-path
```

## GitHub Actions fork scheduling experiment

The fork used the upstream trigger configuration with a one-line job body. A separate receipt recorded every push to the experimental branch. These controls measure workflow scheduling. The runner durations above come from production upstream jobs.

| Push | Receipt | Test workflow |
| --- | --- | --- |
| Original filter, batch marker | [47659061392](https://github.com/aviadr1/open-math-agents/actions/runs/47659061392) | [47659059842](https://github.com/aviadr1/open-math-agents/actions/runs/47659059842) |
| Updated filter, batch marker | [47659088916](https://github.com/aviadr1/open-math-agents/actions/runs/47659088916) | No run |
| Updated filter, check marker | [47659112283](https://github.com/aviadr1/open-math-agents/actions/runs/47659112283) | No run |
| Updated filter, merger marker | [47659136613](https://github.com/aviadr1/open-math-agents/actions/runs/47659136613) | No run |
| Updated filter, batch marker and test file | [47659156697](https://github.com/aviadr1/open-math-agents/actions/runs/47659156697) | [47659156678](https://github.com/aviadr1/open-math-agents/actions/runs/47659156678) |
