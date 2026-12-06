# Lean cache layouts through proof verdicts

The compressed image saved **27.25 s per job on the small proof**. It added **17.67 s on the larger proof** and **20.33 s on the preflight and three-check workload**, on average. Keep the directory cache as the upstream default. This fork PR preserves 16 matched pairs with 32 verified job timings and the complete proof verdicts.

![Time saved through the final checker step](https://raw.githubusercontent.com/aviadr1/open-math-agents/5b42ed4be51dde6f8d4ac7be76e90a552e6583eb/docs/lean-cache-benchmark/cache-benchmark.png)

| Workload and hosted run | Pairs | Directory → image, seconds through checks¹ | Mean paired seconds saved¹ | Whole job, mean seconds saved |
|---|---:|---:|---:|---:|
| [Small proof, compressed image](https://github.com/aviadr1/open-math-agents/actions/runs/47666743049) | 4 | 111 → 80 | +27.25 | +27.25 |
| [Larger proof, compressed image](https://github.com/aviadr1/open-math-agents/actions/runs/47668092533) | 3 | 166 → 193 | -20.00 | -17.67 |
| [Preflight + three checks, compressed image](https://github.com/aviadr1/open-math-agents/actions/runs/47666153413) | 6 | 175.5 → 195 | -18.67 | -20.33 |
| [Small proof, uncompressed image](https://github.com/aviadr1/open-math-agents/actions/runs/47667071869) | 3 | 93 → 94 | -1.33 | +5.33 |

¹ Restore start through the end of the last checker step. The before/after column shows medians. Positive signed values are seconds saved.

```text
Before   restore toolchain and Mathlib directories → run checker → proof verdict
Trial    restore one filesystem image → mount writable view → same checker → proof verdict
```

All six wider-workload jobs finished slower despite faster setup. All four compressed small-proof controls had slow directory extraction. In the 47 upstream logs for the same production archive, 26 extractions finished in 25.66–26.04 s and 21 took 55.15–72.91 s. The fork results depend on that runner mix.

Replacing the directory artifact would add 69 s to preparing a pin and 1.8% to its storage. The initial paired smoke test exposed a sparse-checkout error. The corrected trials restored the same seeded artifacts and all produced their expected verdicts.

[Data, CI-esta reports, chart source and reproduction](https://github.com/aviadr1/open-math-agents/tree/5b42ed4be51dde6f8d4ac7be76e90a552e6583eb/docs/lean-cache-benchmark)
