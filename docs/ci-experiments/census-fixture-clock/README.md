# Bounding the mock workload in the batch census test

The existing fixture derives its simulated present from the actual day, but bootstrap scans always start on November 24, 2026 at 18:00 UTC. That combination makes the same assertions issue more calls to the **local mock GitHub** each day. The staged change fixes the test clock at November 29 at 02:17 UTC. The clock stays after the November 28 rejection-history cutoff and leaves both complete and partial six-hour windows.

| Simulated clock, UTC | All mock calls | Check-run listing calls | Full fixture on a hosted runner |
|---|---:|---:|---:|
| Nov 29, 02:17 | 1,993 | 1,866 | 62 s |
| Dec 6, 02:17 | 2,385 | 2,258 | 84 s |
| Dec 7, 02:17 | 2,441 | 2,314 | 97 s |

All three fixtures passed, including failure retries, partial reads, historical recovery, and window-boundary assertions. Advancing the simulated clock by a week added **392 calls**, and a further day added **56**. Each day adds four six-hour windows. For each full window, the three bootstrap cases require one successful listing, one single failed attempt, and twelve attempts in the retry-and-split case (three attempts at each of four widths). This accounts for 4 × (1 + 1 + 12) = 56 additional mock calls per day under this fixture. Durations are one observation per date on independently scheduled runners. [Hosted run](https://github.com/aviadr1/open-math-agents/actions/runs/47671151005) · [Count ledger](hosted-dates.csv)

An earlier local exploratory date of November 25 failed because several fixture rejections predated the production history cutoff. The November 29 fixture passed locally as well as on the fork. The latest candidate changes the test’s reference time only. The production census still receives the current time. [Original worker and test](https://github.com/aviadr1/open-math-agents/tree/cda26a81d609a8d0554b7dbbb2c33a0fa485557a)

Run `bash tests/test_batch_census.sh` from the candidate checkout. The [pinned fork workflow](https://github.com/aviadr1/open-math-agents/blob/049ef0f3fbe00d4d5a4851e27b26cec0e2f068d1/.github/workflows/census-clock.yml) records every mock call while leaving the production checker untouched. This candidate is staged independently of upstream PR #209732.
