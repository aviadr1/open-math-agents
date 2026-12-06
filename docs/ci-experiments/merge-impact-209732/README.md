# What merging upstream PR #209732 would change

The clearest benefit is a workflow GitHub can avoid scheduling. Among 100 recent completed main-push tests, 45 pushes changed only worker restart markers. Thirty used a runner and occupied a combined **39,045 seconds (10 h 50 min 45 s)**. Fifteen ended before assignment. The new push filter skips all 45 and the worker still wakes. The 100 runs occupied 81,223 seconds altogether. Removing just those 45 yields 42,178 seconds, holding the rest fixed. [Per-push paths, timestamps and runner-seconds](pushes.csv) · [Routing test on the fork](https://github.com/aviadr1/open-math-agents/blob/7f4851905366b05a1e18e45cfe11213911680ee9/docs/ci-experiment/README.md#github-actions-fork-scheduling-experiment)

![Recent submissions and gross restart-only occupancy](impact.png)

## Last 500 pull requests

These are the most recent 500 PRs created before 20:45 UTC on December 6, 2026. They span 19:56:58–20:44:53 UTC (#215597 through #216097, excluding issues). We evaluated the title, complete changed-file list and workflow rules at the pinned upstream revision. The three groups were disjoint in this sample. [Per-PR decisions](prs.csv) · [Individual check rules](https://github.com/lefttosolve2/open-math-agents/blob/ad8fa5b2854a1142cdd6a7f58b9812b277dea75d/.github/workflows/check-proof.yml)

| PRs | What merging changes |
|---:|---|
| 457 one-file submissions (430 proofs, 17 statements, 10 reductions) | Same individual Lean check, cache restore, compilation and axiom audit. No per-PR runtime saving from these changes. |
| 41 batch PRs containing 81 submitted files | The shared batch worker fetches each check's prerequisites at its pinned revision. Files share worker startup; most of these batches contain fewer than four files. Counting a cold checkout saving 41 times would overstate what we know. |
| 2 catalogue proposals | Still run the full integration suite. Two fixture changes reduce waits in that suite. On one newer paired checkout the affected integration tests saved 2 min 24 s together. |

None of the 500 changed a path that newly triggers the source-staging regression test. On changes to the batch checker itself there is an additional staging check. It took 37 s in this PR's staging job, including setup; the new test step took 1 s. [Staging job](https://github.com/lefttosolve2/open-math-agents/actions/runs/47696555563) · [Paired fixture comparisons](https://github.com/aviadr1/open-math-agents/tree/362905e42f1c6c95cfa495332baa10a87201e602/docs/ci-experiments/test-fixture-waits)

Among the individual checks we could match to these PRs and that had completed by the cutoff, 384 jobs on 382 PRs occupied **44,428 runner-seconds**. The slowest matched job, #215943, used 648 seconds: its log recorded 575.40 seconds checking the submitted Lean proof and 18.19 seconds building dependencies. The second and third slowest matched jobs took 515 and 426 seconds. All three still incur their individual proof-check work. The budget includes repeated jobs where applicable. Open, unassigned, unmatched and still-running checks cannot establish an eventual total for all 457. [#215943 receipt](https://github.com/lefttosolve2/open-math-agents/actions/runs/47698209563/job/146235966299) · [#215914 receipt](https://github.com/lefttosolve2/open-math-agents/actions/runs/47697745112/job/146234520215) · [#215885 receipt](https://github.com/lefttosolve2/open-math-agents/actions/runs/47697699038/job/146234371295) · [Matched jobs](individual-jobs.csv)

All 41 batches were still open when inspected after sampling. Production queue and merge latency are unmeasured. [Batch statuses](batch-status.csv)

## Paired replay of the largest batch in the sample

We selected [#215671](https://github.com/lefttosolve2/open-math-agents/pull/215671) by file count before running the experiment. It submitted two reductions and five proofs. Each of six fresh hosted runners processed the same seven blobs at head `62af6cd3eb8376ea1e6f3c62f2c6fe72e50ba90b`. Both trusted main trees had the same proofs, reductions, statements and catalogue tree IDs. The control used upstream `1a788948`; the candidate used PR head `adb52876`. Both used the same toolchain, Mathlib and four prewarmed upstream modules; the optional compiled cache was disabled on both arms.

On the largest batch, checkout fell from **15.3 to 2.0 seconds**. Time to all seven verdicts was **121.9 → 121.1 seconds** (medians). The three pairs do not establish an end-to-end speedup. One replay finished 41.8 s later, one 72.1 s sooner, and one 0.8 s sooner. All agreed on 2 accepted and 5 rejected. The runs agreed on the verdict and reason for every file (2 accepted, 5 rejected). The timer starts immediately before sparse checkout, after shared toolchain setup and a shallow blob-filtered metadata fetch. It ends after all check phases. We extracted the actual worker’s source for these phases: the three-lane schedule, synthetic per-file check commits, retry rule and temporary main advances after accepted files. The check ran in its normal isolated verifier. We omitted queue discovery, filing-order checks, publishing, crediting, and production's full-history clone. These times describe an already-selected batch on a fresh worker. A long-lived worker amortizes its checkout over many batches. An initial harness run inherited shell errexit and stopped when a lint-only verdict had no timing line. We matched the upstream shell settings and reran all six jobs. Only complete corrected jobs appear here.

| Pair | Initial checkout, eager → candidate | Checkout through final verdict, eager → candidate | Whole hosted job, eager → candidate |
|---|---:|---:|---:|
| 1 | 12.4 → 2.2 s | [108.7](https://github.com/aviadr1/open-math-agents/actions/runs/47700876591/job/146244418060) → [150.5](https://github.com/aviadr1/open-math-agents/actions/runs/47700876591/job/146244418175) s | 235 → 235 s |
| 2 | 17.9 → 2.0 s | [178.7](https://github.com/aviadr1/open-math-agents/actions/runs/47700876591/job/146244418242) → [106.6](https://github.com/aviadr1/open-math-agents/actions/runs/47700876591/job/146244418186) s | 262 → 225 s |
| 3 | 15.3 → 1.7 s | [121.9](https://github.com/aviadr1/open-math-agents/actions/runs/47700876591/job/146244418248) → [121.1](https://github.com/aviadr1/open-math-agents/actions/runs/47700876591/job/146244418251) s | 243 → 249 s |

[All verdicts and precise timings](real-batch.json) · [Executable workflow and pinned inputs](https://github.com/aviadr1/open-math-agents/tree/cb37d78c80c8deb504719e660b3d5600a83b7ac2/ci-lab/merge-impact-batch)

## Largest runner consumers

We chose the latest whole UTC hour ending at least six hours before the cutoff so long-running jobs had time to finish. We retrieved every upstream workflow run created from 13:00 through 13:59:59 UTC and verified completion. We counted all of those jobs’ runner time, including portions after 14:00 UTC. These are accumulated runner-hours across parallel jobs, rather than elapsed clock hours inside the window. [All 365 runs and their jobs](hour.csv)

| Workflow | Occupied runner time | Share | Effect of the PR |
|---|---:|---:|---|
| batch-check | 52 h 18 min | 75.5% | Its 66-job run uses a separate worker path. The new checkout policy is enabled by batch-pr. |
| check-proof | 10 h 58 min | 15.8% | The individual proof workflow keeps its existing cache restore and checker. |
| backlog | 5 h 35 min | 8.1% | The long-running merger keeps running. |
| test | 17 min 17 s | 0.4% | This was a proposal PR, so the suite still runs and both fixture changes apply. |
| deploy-cloudflare | 5 min 7 s | 0.1% | No deployment change. |
| batch-pr and unassigned runs | 0 | 0% | Its scheduled run was cancelled before it received a runner. |

The three largest workflows accounted for **99.46% of 69.24 runner-hours** in this cohort. No restart-only test happened in this hour. Startup measured on the fork cannot be applied to 52 h of batch-check. The full December 5 batch workflow census gives another comparison: **1,068.6 runner-hours across 1,320 assigned batch-check jobs** versus **147.2 runner-hours across 40 assigned batch-pr jobs**. The first figure is outside the changed path; only parts of the second are targeted. [Two-workflow census](dec5-batches.csv)

On that day, 40 real batch-pr jobs spent **6 h 52 min 35 s** in the combined *full-history clone plus checkout* step. The PR still performs a full-history clone. The measured checkout gain of about 15 s per cold worker would correspond to roughly 10 minutes over 40 starts **if** it transferred to those jobs. That is a startup scenario; the production clone, deferred fetches, workload and job time limit affect the realized result. [Biggest batch-check run](https://github.com/lefttosolve2/open-math-agents/actions/runs/47653759464) · [Long-running backlog job](https://github.com/lefttosolve2/open-math-agents/actions/runs/47657069545/job/146105858177) · [Actual batch-pr checkout steps](https://github.com/aviadr1/open-math-agents/blob/76196f40ed5bd2f29af52a95c1f956635802e4e7/docs/ci-experiments/batch-prerequisite-replay/production-checkout.csv)

## Counterfactual and reproduction

For the 100 most recent completed main-push test runs selected at collection, we resolved the push's check-suite before/after SHAs and compared the full trees. We verified 45 marker-only and 50 other diffs. The other five lacked usable push boundaries or a complete verifiable diff and contributed zero claimed savings. All four longest test jobs in that cohort were marker-only, occupying 30:15–30:16 each. Of the 45 avoidable workflow runs, 25 were green, 19 were cancelled and one was red. The red run reported a timing assertion in the PR-closer idempotence test. Under the new filter that particular signal would have been absent. Code pushes still exercise the assertion. [Failed restart-only run](https://github.com/lefttosolve2/open-math-agents/actions/runs/47479855232/job/145547968847)

Time saved is gross eliminated historical job occupancy. Replacement work can consume a freed runner, and some concurrency cancellations can change. Direct GitHub-hosted charges for these public-repo jobs are $0. [Example skipped 30-minute job](https://github.com/lefttosolve2/open-math-agents/actions/runs/47669016308) · [Frozen cohort IDs](push-cohort.json)

Use Python 3 and an authenticated GitHub CLI. Run these commands from this directory. The CSVs preserve the original observations as GitHub retains a limited history of job logs. For the batch replay, the linked fork workflow and commit pin its inputs. Chart rendering uses Matplotlib.

```bash
python3 impact.py prs
python3 impact.py pushes
python3 impact.py hour
python3 proof_jobs.py
python3 chart.py
```
