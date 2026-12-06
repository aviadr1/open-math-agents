# Lean cache benchmark

The December 5 upstream cohort spent 108,007 runner-seconds on 1,601 successful restores of the same core Lean cache. Recovering more than 16,981 seconds on that cohort requires more than **10.61 seconds per restore**, plus the amortized cost of extra preparation and storage. This is a capacity target. The experiment also measures elapsed time through checking proofs.

## Compare

Both arms run on fresh standard Ubuntu runners, check out the same code, clone the same pinned formal-conjectures revision and restore data made by one invocation of the upstream trusted builder. The baseline uses the existing pair of directory paths in actions/cache/restore@v4. The candidate uses the same action to restore a SquashFS file made from both directories, then mounts its two trees through OverlayFS. The runner account can write to both views. The candidate keeps the complete tree and can defer I/O into compilation. All timestamps include such deferred work where applicable.

The only workflow lives on a dedicated fork branch. One paired smoke test gates five additional pairs. Launch order alternates by pair. Each pair gets distinct fresh hosted runners and the matrix allows two at a time. Compare within the pair and retain unsuccessful attempts. GitHub controls actual start times. No production workflow reads either experiment key.

## Decide

1. **Correctness gate.** Both arms must pass the upstream no-rebuild guard, accept the same two merged proofs through the real compile/axiom audit, and reject the same deliberately ill-typed proof after lint. Any fault or divergent verdict blocks a rollout recommendation.
2. **Gross setup.** Compare action restore time plus mount time. Report archive sizes and one-time build/pack cost.
3. **Payoff.** Compare from restore start through the final verdict check and compare whole-job times. A faster mount that shifts cost to the checker must earn back that cost before an improvement counts. Report the individual deltas, mean and range, and how many paired end-to-end improvements exceed the 10.61-second threshold. A noisy or negative result is still a result.
4. **Transfer.** Per-day estimates would assume this pin, corpus, restore count and runner mix are representative. Batch workers may touch many more files and have different deadlines. The hosted experiment does not by itself establish faster public verdicts, a 2× individual check or a smaller bill.

Before this run, the fork had zero Actions caches. The test only creates its run-scoped baseline and image on this branch. Avoiding overlap with the upstream cache keys makes the experiment independently reproducible.
