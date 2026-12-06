# Batch checkout and shared Lean prerequisites

Three hosted pairs cut the materialized prerequisite tree from 62,904 paths to seven. The last verdict arrived 3.8 s sooner, 26.4 s sooner and 22.6 s later across the three pairs. Each arm accepted the same three proofs and rejected the same ill-typed proof in the compiler. Every narrow arm also passed a forced full-checkout fallback outside the timed batch. [Checkout data](checkout/summary.csv) · [Run](https://github.com/aviadr1/open-math-agents/actions/runs/47690175577)

With just the core Lean cache, building the shared reduction prefix saved 29.5 s and 24.6 s across two paired batches after charging 57.6 s and 58.6 s of seed preparation. Both unrelated first proofs waited nearly a minute longer. [Seed data](seed/summary.csv) · [Run](https://github.com/aviadr1/open-math-agents/actions/runs/47690400187)

The production-matched comparison adds the existing four warmed modules on both arms and tests an edited prerequisite after the timed run. The independent history comparison measures a production-style full-history clone. [Production cache control](https://github.com/aviadr1/open-math-agents/actions/runs/47690960920) · [Full-history control](https://github.com/aviadr1/open-math-agents/actions/runs/47690722515)
