# What changes in Left to Solve, and what does CI already reuse?

At the December 6 snapshot, **112,888 of 113,497 tracked files (99.46%)** were in the three submission directories. Of 140 PRs sampled at the same time of day across seven dates, **137 touched only these directories, 112 touched one file, and 120 contained additions only**. All 20 modification-only PRs edited proofs. One sampled batch changed 100 files. The sample is clustered by time of day and includes open and closed PRs. [PR classifications](pr-shapes.csv) · [Changed paths](pr-seven-days.json)

| Area | November 30 | Identical original files on December 6 | Modified original files | Added paths | December 6 |
|---|---:|---:|---:|---:|---:|
| Statements | 25,358 | 25,358 | 0 | 13,872 | 39,230 |
| Reductions | 15,503 | 15,503 | 0 | 8,171 | 23,674 |
| Proofs | 30,054 | 22,687 | 7,367 | 19,930 | 49,984 |
| Everything else | 461 | 322 | 139 | 148 | 609 |

No original path disappeared at the endpoints. Across all six daily comparisons every previously present statement and reduction kept its blob and file mode. A change followed by a revert between snapshots is invisible. These counts include all files within each directory. [Daily counts](inventory.csv) · [Seven main revisions, with provenance](main-tips.json)

## Selection already in production

- The general test workflow excludes proof-, reduction- and statement-only diffs on pushes and PRs. Once eligible, a successful run exercises a broad fixed set of steps in one job, including database, merger, site, browser and catalogue validation. It restores npm's download cache and runs npm ci. Checker-staging and CodeQL workflows have narrower path triggers of their own. [General suite](https://github.com/lefttosolve2/open-math-agents/blob/88c83838eae17c73a44a6a1f8939f909b13c0a5b/.github/workflows/test.yml) · [Checker staging](https://github.com/lefttosolve2/open-math-agents/blob/88c83838eae17c73a44a6a1f8939f909b13c0a5b/.github/workflows/checker-staging.yml)
- The individual proof checker verifies one changed file, checks for duplicates and sufficient shortening, and lints before restoring Lean. For merged statements and reductions it stages the transitive imports using Lean's header parser, with a full-copy fallback. It builds the required module and runs the submitted proof and axiom checks. Batch submissions go through their own workers. [PR routing](https://github.com/lefttosolve2/open-math-agents/blob/88c83838eae17c73a44a6a1f8939f909b13c0a5b/.github/workflows/check-proof.yml) · [Import closure](https://github.com/lefttosolve2/open-math-agents/blob/88c83838eae17c73a44a6a1f8939f909b13c0a5b/tools/oma_stage.lean) · [Checker](https://github.com/lefttosolve2/open-math-agents/blob/88c83838eae17c73a44a6a1f8939f909b13c0a5b/tools/check.sh)
- Main warms the shared Lean toolchain, Mathlib and common formal-conjectures libraries, keyed by the upstream revision. The observed core archive was 3,317,829,842 bytes. Main also publishes a 991,290-byte delta for four frequently used formal-conjectures modules, keyed by architecture, pin and module-list hash. Both batch workflows restore it. The individual checker restores only the core archive. [Observed cache entries](verified-cache-entries.json) · [Builder and keys](https://github.com/lefttosolve2/open-math-agents/blob/88c83838eae17c73a44a6a1f8939f909b13c0a5b/.github/workflows/warm-lean-cache.yml) · [Four modules](lean_warm_modules.txt)
- The batch checker amortizes a runner restore across submissions, identifies heads already answered, and isolates each proof's writable build. Batch PR workers also reuse an open-head path map, but the batch PR workspace checks out the two complete prerequisite directories. The current snapshot has 62,904 paths in these directories. This is checkout scope, not the number each proof compiles. [Batch checker](https://github.com/lefttosolve2/open-math-agents/blob/88c83838eae17c73a44a6a1f8939f909b13c0a5b/tools/batch_check.sh) · [Batch PR checkout and map](https://github.com/lefttosolve2/open-math-agents/blob/88c83838eae17c73a44a6a1f8939f909b13c0a5b/.github/workflows/batch-pr.yml#L149)

## Where prerequisite reuse might pay

A separate snapshot of 100 consecutive PRs covered 12 minutes and 113 submitted Lean files. Twenty of these PRs also appear in the seven-day sample. **112 of 113 files directly imported a repository statement or reduction**. The four prewarmed upstream modules are a different layer. We traced textual import headers against the pinned main tree. For **109 fully resolved files**, we found **236 visits to 199 distinct repository modules**, including 26 modules used by multiple PRs. **11 of the 109** reached a member of the warm list through these imports. Four other files referenced a prerequisite unresolved on that snapshot. We excluded them from repeat counts. [Submitted headers](imports.json) · [Pinned prerequisite blobs and edges](merged-imports.json) · [Per-file reachability](reachable.csv)

Two fork experiments follow from those observations. First, compare eager checkout against fetching each batch's required source closure, including all fallbacks, through the last proof verdict. Second, test trusted compiled artifacts for repeated statement and reduction closures. Key each entry on the transitive source blobs, toolchain, package pin and effective build options. Only a trusted build can publish a reusable artifact. Check each submission and its axioms independently. A real benchmark needs cache lookup and transfer times, a cold miss, an edited prerequisite, and a wide batch. The 37 repeated module visits measure opportunities in this sample. Their elapsed cost and distribution on the same runner remain unmeasured.

## Reproduce

The PR samples are frozen observations. Pull requests can change after sampling. For the main inventory, the trees are identified by immutable revisions. The collector handles truncated GitHub recursive tree responses by descending into their subtrees. Use an authenticated GitHub CLI with read access.

```sh
python3 main_trees.py
python3 analyze.py
```

The analysis reads the archived changed paths, import graph and module list. To reconstruct the pinned prerequisite graph from its Git blobs, run `python3 closures.py` after collecting the trees. The import counts concern explicit header import lines on this corpus. They do not measure executed compilations or replace the production Lean header parser.
