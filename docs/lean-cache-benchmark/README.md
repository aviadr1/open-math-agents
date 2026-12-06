# Should proof CI mount its Lean cache as an image?

On the small proof, the compressed image reduced median restore-through-check time from **111 to 80 seconds**. On the composite workload it increased that median from **175.5 to 195 seconds**. Keep the directory cache as the upstream default. The slower extraction seen in every small-proof control makes a general rollout estimate premature.

![Paired changes through checking](cache-benchmark.png)

| Workload and hosted run | Pairs | Directory → image, seconds through checks¹ | Mean paired seconds saved¹ | Whole job, mean seconds saved |
|---|---:|---:|---:|---:|
| [Small proof, compressed image](https://github.com/aviadr1/open-math-agents/actions/runs/47666743049) | 4 | 111 → 80 | +27.25 | +27.25 |
| [Larger proof, compressed image](https://github.com/aviadr1/open-math-agents/actions/runs/47668092533) | 3 | 166 → 193 | -20.00 | -17.67 |
| [Preflight + three checks, compressed image](https://github.com/aviadr1/open-math-agents/actions/runs/47666153413) | 6 | 175.5 → 195 | -18.67 | -20.33 |
| [Small proof, uncompressed image](https://github.com/aviadr1/open-math-agents/actions/runs/47667071869) | 3 | 93 → 94 | -1.33 | +5.33 |

¹ Each arm’s median covers restore start through the end of the final checker step. The signed columns average the directory time minus the image time *within each pair*. Positive means faster. A whole job also includes checkout, fetching the pinned sources, and cleanup. The timer excludes queueing and publication of the verdict.

## Where the time went

- On the small proof, the compressed image saved **47.5 s** in cache setup and added **20.25 s** inside the checker on average. All four whole jobs finished faster.
- With preflight and three checks, the same image saved **30.3 s** in setup but added **49.2 s** inside verification on average. All six whole jobs finished slower. This workload exercises repeated checks, a no-rebuild guard and compiler rejection. It does not measure a production batch worker.
- Removing inner compression gave an inconclusive small-proof result. The cache-through-check changes were **−1, −30 and +27 s**. In the first pair CI-esta measured checkout at 62 s versus 4 s. That delay explains why the whole-job comparison suggests a different result.
- The larger proof ran alone in three pairs. The image saved -8, +9, -61 s through checking (positive is faster). File size alone cannot separate the preflight, import and machine effects.

| Workload | Paired seconds saved through checks | Paired whole-job seconds saved |
|---|---|---|
| Small proof, compressed image | +35, +11, +26, +37 | +35, +11, +26, +37 |
| Larger proof, compressed image | -8, +9, -61 | -2, +8, -59 |
| Preflight + three checks, compressed image | -24, -28, -9, -15, +2, -38 | -21, -30, -9, -13, -8, -41 |
| Small proof, uncompressed image | -1, -30, +27 | +55, -59, +20 |

## What production sees

CI-esta sampled the 50 most recent completed upstream individual-check workflows at 15:12 UTC on December 6, 2026. Job timings were available for 49, and 47 reached both restore and compile. Median job queue was **3 s**, median restore **54 s**, and median compile **15 s**. The median time from workflow creation to the completed check was **94 s**. [Frozen queue report](upstream-queue.json)

All 47 restores used the same key, image version, and **3,317,829,842-byte** archive. From the tar invocation to the cache action’s success line, 26 extractions took **25.66–26.04 s** and 21 took **55.15–72.91 s**. Among the 12 fastest and 12 slowest total restores, median extraction was 25.87 s and 64.77 s, respectively. Six of eight runner regions had both fast and slow extractions. Region alone was insufficient for routing. [Per-job production timings](upstream-extraction.csv) · [Log parser](profile_restore.py)

All four directory controls in the compressed small-proof trial took **53.88–66.84 s** to extract. The experiment samples the slower end of upstream. An illustrative break-even native restore is image setup plus the extra checking cost on the same pair. Those four thresholds were 67, 63, 68 and 66 s. Only **21 of 47** production restores exceeded their median of 66.5 s. This sensitivity check holds the image and proof costs fixed. It cannot classify which production jobs would actually improve. [Fork job timings](fork-extraction.csv)

## Preparation and storage

| Archive on the fork | Stored bytes | Measured preparation after the shared build |
|---|---:|---|
| Directory cache | 3,324,839,987 | 40 s to save |
| Compressed SquashFS | 3,384,710,253 | 96 s to pack + 13 s to save |
| SquashFS with uncompressed blocks | 3,305,910,942 | 160 s to pack and estimate compressed size + 31 s to save |

Replacing the directory artifact with the compressed image adds 69 s of preparation per pin and 1.8% to its size. Keeping both adds the full 109 s and another 3.385 GB per pin. The raw-image experiment timed a quota check together with packing. Actions compressed the outer transport for all three artifacts. [Seed build](https://github.com/aviadr1/open-math-agents/actions/runs/47665131268) · [Raw-image build](https://github.com/aviadr1/open-math-agents/actions/runs/47667071869)

## Evidence and reproduction

Both arms used fresh GitHub-hosted Ubuntu runners, the same upstream toolchain, Mathlib and pinned formal-conjectures revision `9097e2f90e66d2f6244209cb1c07f7120d17ec53`. The two accepted submissions have 2,347 bytes (`mo-100099`) and 232,462 bytes (`Erdos1005.erdos_1005`). The composite adds a type error to the small submission and requires a compiler rejection after lint. The first smoke attempt failed on both arms because sparse checkout omitted a merged prerequisite. All corrected trials use the production prerequisite checkout. The failed run is excluded from speed comparisons and linked above as the seed build.

The [original plan](PLAN.md) covered the composite workload. The standalone proofs and the raw image were follow-ups. Pair labels identify trials with alternating submission order on separate hosted runners. GitHub controlled actual placement and start times. [Workflow definitions used by the fork](https://github.com/aviadr1/open-math-agents/tree/c2897d552793d5a8007e9b7854f09e08647b7aca/.github/workflows)

```sh
python3 report_results.py
python3 plot_results.py  # requires matplotlib
python3 validate_pairs.py mixed.csv mixed-report/ci-observability.json 6 accepted/accepted/rejected
python3 validate_pairs.py single.csv single-report/ci-observability.json 4 accepted
python3 validate_pairs.py heavy.csv heavy-report/ci-observability.json 3 accepted
python3 validate_pairs.py raw.csv raw-report/ci-observability.json 3 accepted
```

All 32 measured durations agree with CI-esta’s job records and all jobs returned their planned verdict sequences. To recollect a run, use `python3 measure.py RUN_ID --csv FILE.csv` with an authenticated GitHub CLI. With CI-esta installed and a GitHub read token available to it, run `bash collect_report.sh RUN_ID PAIR_COUNT OUTPUT_DIRECTORY` for the job report. GitHub log retention limits recollection. The CSVs and reports preserve the measured values.
