# Lean cache layouts on GitHub Actions

Mounting the Lean cache as a compressed filesystem image saved 27.3 seconds per small-proof job on average across four paired trials. Running the wider preflight and three-check workload with the same image cost 20.3 seconds per job across six pairs. The upstream rollout decision depends on workload and runner mix.

| Matched fork trials | Pairs | Median directory → image, restore start through checker end | Mean whole-job change |
|---|---:|---:|---:|
| [One accepted proof, compressed image](https://github.com/aviadr1/open-math-agents/actions/runs/47666743049) | 4 | 111 → 80 s | 27.3 s faster |
| [Preflight and three checks, compressed image](https://github.com/aviadr1/open-math-agents/actions/runs/47666153413) | 6 | 175.5 → 195 s | 20.3 s slower |
| [One accepted proof, uncompressed image](https://github.com/aviadr1/open-math-agents/actions/runs/47667071869) | 3 | 93 → 94 s | 5.3 s faster |

GitHub-hosted runner checkout delays affected the whole-job comparison for the uncompressed image. In one pair checkout took 62 seconds on the directory arm and four on the image arm.

Across 47 upstream proof checks, GitHub restored the same 3.318 GB archive. Its timed extraction took 25.66–26.04 seconds on 26 runners and 55.15–72.91 seconds on 21 runners. All four small-proof directory controls in the compressed trial took 53.88–66.84 seconds to extract. The measured saving is most informative about that slower baseline. [Per-job upstream extraction measurements](https://github.com/aviadr1/open-math-agents/blob/8362986755389c157380fdc4fa0cfde30261596e/docs/lean-cache-benchmark/upstream-extraction.csv)

[Preregistered comparison and first proof-job measurements](https://github.com/aviadr1/open-math-agents/tree/8362986755389c157380fdc4fa0cfde30261596e/docs/lean-cache-benchmark) · [Larger proof in isolation](https://github.com/aviadr1/open-math-agents/actions/runs/47668092533)
