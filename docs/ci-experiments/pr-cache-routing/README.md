# Which proof PRs should restore an optional compiled cache?

**The changed path identifies the submission. Its trusted import graph identifies which compiled artifact it can use.** We tested one candidate artifact for an Erdős 1052 reduction. Of 100 consecutive upstream PRs, **five reached its full prefix, one used only an ancestor, 88 had zero overlap, four had unresolved imports, and two were outside the proof checker.** The five candidates all modified a single existing proof. Each passed the shortest-proof rule and received a kernel-accepted verdict in upstream CI. [Changed files and original headers](https://github.com/aviadr1/open-math-agents/tree/61bbed406663ba57333bcbf7e01708cdde6aa455/docs/ci-experiments/submission-locality) · [100 PR decisions](pr-decisions.csv) · [File-level imports and overlap](routes.csv) · [Upstream job receipts](receipts.csv)

![PR routing and paired elapsed times](routing.png)

## What the five checks actually cost

**All five accepted proofs finished sooner with the prebuilt prefix.** Median restore-to-verdict time was 72.8 s cold and 23.6 s on a hit. Paired savings totaled 215.0 runner-seconds inside the measured intervals. The hit arms spent 0.4–1.1 s between starting the restore and finishing installation.

| Original PR | Upstream dependency build | Cold fork check | Delivered hit | Time saved |
|---|---:|---:|---:|---:|
| [#215128](https://github.com/lefttosolve2/open-math-agents/actions/runs/47688966122/job/146206833533) | 50.2 s | [54.2 s](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517730) | [20.5 s](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517988) | **+33.7 s** |
| [#215124](https://github.com/lefttosolve2/open-math-agents/actions/runs/47688910042/job/146206656490) | 52.9 s | [72.8 s](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517921) | [24.2 s](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517955) | **+48.5 s** |
| [#215123](https://github.com/lefttosolve2/open-math-agents/actions/runs/47688916214/job/146206676050) | 57.2 s | [79.1 s](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517983) | [33.9 s](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517940) | **+45.2 s** |
| [#215121](https://github.com/lefttosolve2/open-math-agents/actions/runs/47688940382/job/146206752785) | 63.5 s | [59.3 s](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517976) | [23.6 s](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517888) | **+35.7 s** |
| [#215119](https://github.com/lefttosolve2/open-math-agents/actions/runs/47688912975/job/146206665774) | 56.9 s | [75.3 s](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517950) | [23.4 s](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233518018) | **+52.0 s** |

GitHub stored **2,891,673 bytes** for the 22,865,920-byte uncompressed tar. Building and publishing it took **42 s** on an already-warm runner. The dedicated builder occupied a runner for **174 s** all-in. At the observed mean saving of 43.0 s per hit, the first whole number of similar hits that would repay each cost is **1** and **5**, respectively. Within the restore-to-verdict intervals, subtracting builder costs gives **+173.0 s** against incremental preparation and **+41.0 s** against a standalone builder. These figures compare runner time. They exclude queue delay and the cost of retaining the artifact. The five individual consumers could run concurrently.

**Whole-job accounting changes the cost conclusion.** CI-esta measured 911 runner-seconds across the five cold jobs and 748 across the five hit jobs, saving 163 s including setup and teardown. Adding the standalone 174 s builder gives **922 s total versus 911 s cold**, an 11 s increase. Adding just the 42 s build/upload to an otherwise necessary warm job gives an estimated **790 s versus 911 s**, a 121 s reduction. At this scale, restore an existing artifact on a match and add the seed to an already-warm trusted build. A dedicated builder needs more reuse to justify its fixed cost. [Trusted builder and upload](https://github.com/aviadr1/open-math-agents/actions/runs/47696756155/job/146231374574) · [CI-esta whole-job accounting](ci-esta-47697433476/ci-observability.md)

The controlled fork replay uses each original head, its original parent and a fresh hosted runner per arm. All five heads have the same parent. Both arms restore the same toolchain/Mathlib baseline and prebuild the four production batch warm-list modules. Timing begins immediately before the optional cache step and ends when the batch checker returns the kernel and axiom verdict. The builder reads trusted parent sources only. A run-specific key prevents accidental reuse from an earlier experiment. The individual upstream jobs and the fork batch replay have different setup paths, and each timing pair compares the two fork jobs. [Original inputs](inputs.json) · [Executable consumer](https://github.com/aviadr1/open-math-agents/tree/ff2e8a9680cded4edd44f5f184c98903f6272fef/ci-lab/verified-cache-routing) · [All measured verdicts](47697433476.json)

The first consumer run tried to read a phase-timing file that this historical checker does not write. The corrected run reused the same trusted artifact, measured elapsed time externally, and checked each verdict. Only corrected consumer timings appear in the table.

## Choosing a cache before building

1. **Run the existing diff, shortest-proof and lint checks first.** A check that ends here needs no Lean artifacts. A valid proof still needs the ordinary Lean/Mathlib environment. This study concerns an additional cache of already-merged project modules. [Upstream proof workflow](https://github.com/lefttosolve2/open-math-agents/blob/1a788948d4d4d28c200f6e8a6218740e9998ffd1/.github/workflows/check-proof.yml)
2. **Trace the validated import to its transitive dependencies at the worker’s pinned revision.** Intersect that set with the artifact’s module manifest. An empty intersection makes the lookup unnecessary. If resolution fails, use the normal compile path. A partial overlap only prices the matched ancestors. For example, #215117 uses the root reduction alone. #215027 belongs to the same Erdős problem but follows a different reduction and spent 49.32 seconds building dependencies. [Partial-overlap PR](https://github.com/lefttosolve2/open-math-agents/pull/215117) · [Different branch](https://github.com/lefttosolve2/open-math-agents/pull/215027)
3. **Check identity and cost.** A production manifest must bind the trusted sources and their transitive ancestors, toolchain, package locks, target platform and effective build options. Only a trusted build publishes it. A known compatible hit is worth restoring when expected elapsed time avoided exceeds lookup, transfer and installation. A miss continues compiling immediately. A wide batch with concurrently checked siblings can save less wall time than the sum of the individual build savings. [Three-lane counterexample and forced-miss control](https://github.com/aviadr1/open-math-agents/blob/76196f40ed5bd2f29af52a95c1f956635802e4e7/docs/ci-experiments/batch-prerequisite-replay/delivered/summary.csv)
4. **Price creation separately.** For independent future jobs, build a missing artifact when the expected sum of per-job savings exceeds the incremental cost of producing and publishing it. For latency on one multi-lane worker, compare the critical path instead. Pay attention to which runner pays for the warm environment and how long the key survives. When the horizon is uncertain, log the would-be decision and finish the proof on the cold path.

The path-only heuristics had substantial overreach. Among the 109 fully traced submissions in this intake window, eight had “Erdos1052” in the path but only five needed the complete measured prefix. Seventeen paths with at least three numbered reduction segments included twelve outside that full-prefix group. Unrelated proof changes can leave every input to a trusted artifact identical. A change to one of its own ancestors can invalidate it. The correct unit of cache identity is the artifact’s inputs.

### What the worker knows when

| Observation before compilation | Decision for this optional artifact |
|---|---|
| A non-proof change or an existing preflight rejection | Skip |
| Lint passed and the manifest is disjoint from the transitive imports | Skip |
| Applicable trusted artifact exists, build identity matches, measured time saved exceeds delivery | Restore |
| Eligible expensive inputs recur and no compatible artifact exists | Price a trusted build against expected reuse |
| Unknown import graph, stale manifest or unmeasured partial overlap | Keep the cold verifier available and log the case |

A prior successful build can pay off for a single submission. Repeated demand matters when someone has to **create** the artifact. The submitter’s new proof is always checked independently.

## Why measure build time separately?

We recovered checker phase timings on 80 of the 100 original heads. The five full-prefix PRs were the **five most expensive dependency builds**, 50.22–63.54 seconds. They accounted for **280.76 of 1,497.96 dependency-build seconds (18.7%)**. This measures time spent in the original jobs. Twenty heads had no available completed timing receipt. The slowest timed checker overall was #215030. Of its 92.97 seconds, 75.38 went to the submitted proof itself and 14.50 to dependencies. A dependency cache cannot eliminate the time spent checking that proof. [Slowest checker receipt](https://github.com/lefttosolve2/open-math-agents/actions/runs/47687592957/job/146202550828) · [Cohort timings](receipts.csv)

The intake sample covers 12 minutes on December 6. The cost comparison uses one cold/hit pair per head and the seed was selected after observing this workload. Treat these as measurements for these five heads. Another potential artifact is the distinct Erdős 1052 R2 branch shared by #215027 and #215093, whose dependency phases took 49.32 and 44.93 seconds. Those times include every dependency. Its incremental benefit still needs a paired trial. [First PR](https://github.com/lefttosolve2/open-math-agents/pull/215027) · [Second PR](https://github.com/lefttosolve2/open-math-agents/pull/215093)

## Later cohort and controls

We froze the seed choice and tested 100 different PRs opened between 19:52:31 and 19:59:33 UTC. **Zero full-prefix matches, seven ancestor-only matches, 71 disjoint and 22 unresolved** at the [pinned main revision](https://github.com/lefttosolve2/open-math-agents/tree/1a788948d4d4d28c200f6e8a6218740e9998ffd1). The three compiled reduction source blobs were identical to the discovery snapshot. All seven partial matches import two of the three archived project modules. The single partial match in the discovery cohort imported only one. Twenty-one PRs had “Erdos1052” in the path. Fourteen followed a different root reduction, R2; their original dependency build times ranged from 30.69 to 49.59 s. That branch warrants its own measurement. The 22 unresolved PRs contributed no usable build-phase receipt, and their overlap remains unknown. [Per-PR decisions](holdout/pr-decisions.csv) · [R2 comparison](holdout/r2-decisions.csv) · [Upstream phase timings](holdout/receipts.csv)

We reused the **same previously published artifact** on the three highest-numbered partial matches and the two highest-numbered disjoint R2 matches. Selection used only coverage and PR number. Every head had the same parent as the original builder. Each ran once cold and once with a forced hit so we could measure what an unnecessary restore does. Both arms include the ordinary sandbox and kernel checks.

| Eligibility for this artifact | PR | Cold | Forced hit | Cold minus hit |
|---|---|---:|---:|---:|
| ancestor-only | [#215618](https://github.com/lefttosolve2/open-math-agents/pull/215618) | [47.5 s](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186265) | [23.6 s](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186531) | +23.9 s |
| ancestor-only | [#215616](https://github.com/lefttosolve2/open-math-agents/pull/215616) | [72.7 s](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186551) | [22.1 s](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186621) | +50.5 s |
| disjoint | [#215613](https://github.com/lefttosolve2/open-math-agents/pull/215613) | [32.4 s](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186614) | [44.6 s](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186508) | -12.3 s |
| disjoint | [#215612](https://github.com/lefttosolve2/open-math-agents/pull/215612) | [49.6 s](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186573) | [41.6 s](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186498) | +8.0 s |
| ancestor-only | [#215544](https://github.com/lefttosolve2/open-math-agents/pull/215544) | [50.5 s](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236187310) | [24.7 s](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186595) | +25.7 s |

The median signed saving on three partial matches was **+25.7 s**. On the two disjoint controls the differences were **-12.3 s and +8.0 s**. A disjoint proof cannot import any of the archived modules. Differences on those controls show the variability of independent hosted runners. A single elapsed-time pair cannot establish a marginal benefit for either shared module individually. These measurements support selecting by exact inputs and keeping partial matches as a separate pricing decision. [Ten control receipts](holdout/47698280927.json) · [Gate and runner accounting](holdout/ci-esta/ci-observability.md)

**Reuse across the two windows.** For the three two-module matches, CI-esta counted 529 s across the cold jobs and 433 s across the hit jobs. Combining those with the five first-window full matches gives **1,440 s cold versus 1,355 s with hits and the 174 s standalone builder**, an observed net saving of 85 runner-seconds across eight consumers. Restricting the comparison to the first five had left the standalone builder 11 s behind. This calculation charges the same artifact once and includes whole-job startup and teardown. Runner placement and setup vary. The two disjoint controls consumed 286 s cold and 370 s with forced restores, despite having no reusable module; they are excluded from the selective policy comparison.

Reproduce the two classifications with `python3 classify.py --by-pr holdout` and `python3 classify.py --by-pr --seed OMAReductions.R_Erdos1052_erdos_1052_R2 holdout`. The held-out PR list, submitted headers and pinned graph are included alongside the receipts.

## Source checkout has a separate payoff

The production worker in upstream PR #209732 fetches trusted source prerequisites on demand. In three pairs starting with zero resident prerequisite blobs, eager workers fetched 62,904 blobs and private-snapshot workers fetched seven. Median checkout was 17.43→2.55 seconds, first verdict 29.97→15.76 seconds, and all four verdicts 127.08→111.32 seconds. All six workers agreed on the three accepted submissions and the ill-typed rejection. The moving-main test changes an ancestor during preparation and then checks two later jobs concurrently. [Upstream PR](https://github.com/lefttosolve2/open-math-agents/pull/209732) · [Paired checkout timings](47696261000.json) · [CI-esta whole-job accounting](ci-esta-47696261000/ci-observability.md)

## Reproduction

Run these commands from this directory. The offline classifier uses the published pinned dependency graph and simple parsed headers. A production decision should use the existing Lean import parser and trusted manifests. The cohort overlap column can use later rows in this sample and is descriptive only.

```bash
python3 classify.py cohort > routes.csv
python3 classify.py --by-pr cohort > pr-decisions.csv
python3 collect_receipts.py cohort/pr-sample.json
python3 chart.py
```

The optional `--seed MODULE` argument evaluates a different root present in the frozen graph. Its full-prefix matches identify possible consumers. Each new root needs its own build and delivery timings. Live receipt collection uses the authenticated GitHub CLI. The chart uses Matplotlib.
