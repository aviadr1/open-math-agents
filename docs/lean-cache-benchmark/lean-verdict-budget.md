# What could halve an individual Lean proof's time to verdict?

CI-esta sampled 50 completed upstream proof workflows at 18:55 UTC on December 6. The profiler returned 41 jobs with a measured workflow-to-verdict interval, cache restore, and compile-and-audit step (40 successful, one failed). Median time from workflow creation to the end of the check was 113 s. Median queue time was 2 s. Each row below compares the step and the verdict **in the same job**.

| Step | Median observed | Verdicts at least 2× faster if step ran 4× faster | Verdicts at least 2× faster if step took zero time |
|---|---:|---:|---:|
| Lean / Mathlib cache restore | 57 s | 10 / 41 | 26 / 41 |
| Compile and audit axioms | 26 s | 0 / 41 | 2 / 41 |

These are counterfactuals holding all other steps fixed. A job with elapsed time T and stage length S reaches twice its original speed at a fourfold stage speedup exactly when 3S ≥ 2T. Deferred reads can eat the setup gain, as the [paired mounted-image experiment](README.md) shows. The individual proof workflow and the long-running batch worker have different cost profiles. These samples measure the individual check only, through its verdict.

The next candidate worth benchmarking is a trusted runner image containing the pinned toolchain and Mathlib already on disk. CI-esta provides a [prehydrated package action](https://github.com/gigaverse-app/ci-esta/blob/main/docs/lean-packages.md). A standard hosted runner starts without a project seed. Include seed delivery in the fork comparison and preserve the original checker and axiom audit on both arms. Persistent runners require a separate provisioning and isolation decision. The table measures the ceiling for this idea.

[CI-esta queue snapshot](lean-checks-1855.json) · [Reproduce the counts](lean-verdict-budget.py)

```sh
ci-esta-lean queue --repo lefttosolve2/open-math-agents --workflow check-proof.yml --job check --cache-step 'Run actions/cache/restore@v4' --work-step 'Compile and audit axioms' --event pull_request --per-event 50
python3 lean-verdict-budget.py
```
