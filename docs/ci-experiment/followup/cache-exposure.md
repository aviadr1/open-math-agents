# Which CI change buys the most runner time?

Two changes target different populations. The restart filter eliminates a suite that never needed to run. A faster cache restore would change setup for each individual checker and every batch worker that restores the same core Lean tree. The ranking depends on including those workers.

## Complete UTC day of December 5, 2026

The cohort consists of runs **created that day**, each at its sole attempt. Job durations can extend into the next day. Durations exclude time spent in the queue. Exactly 46 push-triggered test runs fell inside the date. Their verified marker-only subset accounts for 16,981 test-runner seconds in the push manifest.

| Workflow | Runs created | Successful core restores | Seconds spent on those restores |
| --- | ---: | ---: | ---: |
| Individual proof check | 382 | 261 | 17,374 |
| Batch proof check | 23 | 1,300 | 88,087 |
| Batch submissions | 16 | 40 | 2,546 |
| Audit solved | 0 | 0 | 0 |
| **Total** | **421** | **1,601** | **108,007** |

Successful core-restore steps alone consumed 30h 00m 07s across these workflows. The total excludes secondary pinned-problem restores, the cache builder, skipped steps and failed restores. Start and end timestamps come from GitHub Actions' jobs API. Multiple workers run concurrently. Summed step time measures occupied runner capacity. Workflow critical-path and contributor turnaround require separate measurements.

Considering individual checks alone, even eliminating all restore time would beat the filter by just 393s for this date. Including the two batch workflows reverses the break-even arithmetic. An improvement averaging more than 16,981 / 1,601 = **10.61s per restore** would recover more *setup time* than the filter avoids, holding all subsequent work fixed. That is a 15.72% reduction in total restore time. This arithmetic neither measures a candidate nor ranks implementation effort.

The batch checker sets its 45-minute worker deadline after restoration. In the 1,300 batch jobs with a successful core restore, restore consumed 88,087 of 3,843,938 job-seconds (2.29%). Reducing restore time can start work sooner. A proof counted as new must be tied to a distinct submitted head and its first published verdict. Re-publications, concurrent jobs and changes in input load make this a different measurement. [Worker ordering](https://github.com/lefttosolve2/open-math-agents/blob/cda26a81d609a8d0554b7dbbb2c33a0fa485557a/.github/workflows/batch-check.yml#L150-L161)

## A marker displaced a configuration check

On December 6, one main test job was running from 08:09:21 to 08:31:39 UTC. A push changing `.github/merger-dedicated-writer` queued a test at 08:14:19. A marker-only push queued another test at 08:19:02. GitHub cancelled the configuration test at 08:19:03. Its public summary says, “Canceling since a higher priority waiting request for test-refs/heads/main exists”. The marker test occupied the next runner slot from 08:31:42 to 08:52:17. This illustrates both sides of the accounting. The filter suppresses marker work and can preserve a pending useful check whose duration the baseline never recorded. The measured marker time is gross avoidable occupancy. Net runner-time savings require observing the replacement work. [Running test](https://github.com/lefttosolve2/open-math-agents/actions/runs/47626392633) · [Cancelled configuration check and annotation](https://github.com/lefttosolve2/open-math-agents/actions/runs/47626822868) · [Marker test](https://github.com/lefttosolve2/open-math-agents/actions/runs/47627243852)

## Which part of restore?

In one 100-second successful proof check, all 3,317,829,842 bytes arrived at 13:57:31.342 UTC. Archive extraction started at 13:57:31.350, and the cache action logged success at 13:58:29.057. Extraction occupied **57.7s of a 75s restore**. Improving download alone cannot get that job under 50s. Upstream already prebuilds and restores the trusted tree and warms common problem modules. [Job log](https://github.com/lefttosolve2/open-math-agents/actions/runs/47657932168) · [Prebuilt tree](https://github.com/lefttosolve2/open-math-agents/commit/889229ce) · [Pinned warm modules](https://github.com/lefttosolve2/open-math-agents/commit/3c1a33ec)

## Cheapest discriminating experiment

Time the current complete artifact and a candidate using the same pinned tree on fresh fork workflow jobs with the same standard GitHub-hosted runner label. Interleave arms in randomized pairs, record restore and complete job seconds, compare identical submissions and require matching audit verdicts. Include accepted and rejected inputs, different import families, and the no-rebuild checks from the warm workflow. Measure any extra artifact-generation, storage or fallback work. A go/no-go bound on this day's capacity metric is a lower confidence bound above 10.61s saved per successful core restore plus incremental setup cost amortized across 1,601 uses. An estimate below it still matters if it buys material contributor latency at lower cost. Assess contributor latency directly from submission acceptance to the first published verdict on an identical head.

## Reproduce

Run `python3 cache-census.py` with an authenticated, read-only GitHub CLI. It caches API responses to disk for rate-limit recovery, validates the historical batch workflow keys, and regenerates `check-proof-2026-12-05.csv` and `batch-2026-12-05.csv`. The latter contains jobs with a successful core restore. The former contains every individual proof run, including those with no job. Public Actions metadata can expire.
