<a href="https://github.com/gigaverse-app/ci-esta"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/gigaverse-app/ci-esta/main/docs/assets/sticky-banner-dark.svg"><img alt="CI-esta pull request report" src="https://raw.githubusercontent.com/gigaverse-app/ci-esta/main/docs/assets/sticky-banner-light.svg" width="640"></picture></a>

![CI gates passed: 3m 20s](https://img.shields.io/badge/CI_gates_passed-3m_20s-2EA043?style=flat-square&labelColor=24292F) ![selected: unavailable](https://img.shields.io/badge/selected-unavailable-6E7781?style=flat-square&labelColor=24292F) ![executed: 10 jobs](https://img.shields.io/badge/executed-10_jobs-2563EB?style=flat-square&labelColor=24292F) ![reused: unavailable](https://img.shields.io/badge/reused-unavailable-6E7781?style=flat-square&labelColor=24292F) ![runner: 31 min](https://img.shields.io/badge/runner-31_min-6E7781?style=flat-square&labelColor=24292F) ![est. cost: $0.00](https://img.shields.io/badge/est._cost-%240.00-6E7781?style=flat-square&labelColor=24292F)

![✓ Required checks passed](https://img.shields.io/badge/%E2%9C%93_Required_checks_passed-2EA043?style=flat) Partial and disjoint cache matches on original holdout PRs · `6c8849f` · attempt 1 · complete snapshot

Runners: `ubuntu-latest`

---

<details>
<summary><strong>Selection and execution</strong><br>
&emsp;<strong>unavailable</strong> selected · <strong>10 jobs</strong> executed · <strong>unavailable</strong> reused
</summary>

Selected is the plan; executed is observed; reused requires a receipt. Units can differ.

When executed is shown in jobs, it counts started jobs in this attempt and includes setup, checks and reporting. Measured shards count child processes, including failed ones; neither count asserts test success.

No selection plan was recorded. Execution uses the available observations above.

</details>

---

<details>
<summary><strong>Runner CPU allocation</strong><br>
&emsp;<strong>CPU usage unavailable</strong><br>
&emsp;<strong>0% coverage of 6,472 reserved core-s across 10 jobs</strong>
</summary>

Unused = covered reservation minus measured CPU time. Bursts above reservation appear as negative values. Peak is the fastest sampled interval. Missing intervals are excluded.

| Job (attempt) | Pool | Reserved cores | Coverage | Used / unused core-s | Peak cores | Queue |
|---|---|---:|---:|---:|---:|---:|
| PR 215618 / cold (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| PR 215612 / hit (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| PR 215613 / hit (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| PR 215618 / hit (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| PR 215616 / cold (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| PR 215612 / cold (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| PR 215544 / hit (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| PR 215613 / cold (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| PR 215616 / hit (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| PR 215544 / cold (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 2 s |

</details>

---

<details>
<summary><strong>What else avoided work?</strong><br>
&emsp;<strong>unavailable</strong> reused · <strong>not recorded</strong> environment caches
</summary>

#### Reused validation evidence

Reuse evidence was not recorded. Skipped jobs alone do not prove reuse.

#### Environment caching

No validated environment cache outcomes were recorded.

Cache time saved is unavailable without a comparable cold run.


Incremental test evidence is not inferred from skipped jobs or added to whole-lane reuse totals.

</details>

---

<details>
<summary><strong>CI time and cost</strong><br>
&emsp;<strong>3m 20s</strong> CI gates passed · <strong>31 min</strong> runner · <strong>$0.00</strong> est. cost
</summary>

Configured CI gates only. Reviews, draft status, conflicts and deployment decisions are not assessed.

Runner minutes use per-job rounding; cost is an estimate.

| Workflow | CI gates passed | First runner | Longest runner wait | Longest job | Runner time | Cost |
|:--|--:|--:|:--|:--|--:|--:|
| Partial and disjoint cache matches on original holdout PRs | 3m 20s | after 3s | PR 215618 / hit · 3s | PR 215613 / hit · 3m 17s | 31 min | $0 |

<details>
<summary>Timeline and critical path</summary>

```mermaid
%%{init: {"theme": "base", "themeVariables": {"fontFamily": "-apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif", "fontSize": "13px", "doneTaskBkgColor": "#3B82F6", "doneTaskBorderColor": "#2563EB", "critBkgColor": "#EA580C", "activeTaskBkgColor": "#2EA043", "activeTaskBorderColor": "#1A7F37", "critBorderColor": "#C2410C", "taskBkgColor": "#3B82F6", "taskBorderColor": "#2563EB", "taskTextColor": "#FFFFFF", "taskTextDarkColor": "#FFFFFF", "taskTextLightColor": "#FFFFFF", "taskTextOutsideColor": "#8B949E", "titleColor": "#8B949E", "sectionBkgColor": "rgba(234, 88, 12, 0.07)", "altSectionBkgColor": "rgba(139, 148, 158, 0.05)", "sectionBkgColor2": "rgba(234, 88, 12, 0.07)", "gridColor": "rgba(139, 148, 158, 0.3)", "todayLineColor": "rgba(0, 0, 0, 0)"}, "gantt": {"barHeight": 20, "barGap": 6, "topPadding": 44, "leftPadding": 230, "sectionFontSize": 13, "fontSize": 12}}}%%
gantt
    title 3m 20s to CI gates passed · orange is what the CI gates waited on
    dateFormat YYYY-MM-DD HH:mm:ss
    axisFormat %M:%S
    todayMarker off
    section hit
    2m 28s :done, j0, 2000-01-01 00:00:03, 2000-01-01 00:02:31
    section cold
    2m 25s :done, j1, 2000-01-01 00:00:03, 2000-01-01 00:02:28
    section hit
    2m 53s :done, j2, 2000-01-01 00:00:03, 2000-01-01 00:02:56
    section cold
    2m 21s :done, j3, 2000-01-01 00:00:03, 2000-01-01 00:02:24
    section hit
    3m 17s :crit, j4, 2000-01-01 00:00:03, 2000-01-01 00:03:20
    section cold
    2m 57s :done, j5, 2000-01-01 00:00:03, 2000-01-01 00:03:00
    section hit
    2m 13s :done, j6, 2000-01-01 00:00:03, 2000-01-01 00:02:16
    section cold
    2m 54s :done, j7, 2000-01-01 00:00:03, 2000-01-01 00:02:57
    section hit
    2m 32s :done, j8, 2000-01-01 00:00:03, 2000-01-01 00:02:35
    section cold
    2m 58s :done, j9, 2000-01-01 00:00:03, 2000-01-01 00:03:01
    section ✅ CI gates passed 3m 20s
    ✅ :active, m, 2000-01-01 00:03:20, 2000-01-01 00:04:20
```

<sub>⏳: job creation-to-start delay, including scheduling/admission. Orange: the critical path through the workflow's `needs` graph. Bars are observed API timestamps.</sub>

### Critical path

Observed dependency chain (3m 20s): PR 215613 / hit

Execution-only CPM (3m 17s): PR 215613 / hit

| Job | Execution (s) | Delay after prerequisites (s) | Execution slack (s) |
| --- | ---: | ---: | ---: |
| PR 215544 / cold | 178 | 3 | 19 |
| PR 215544 / hit | 148 | 3 | 49 |
| PR 215612 / cold | 145 | 3 | 52 |
| PR 215612 / hit | 173 | 3 | 24 |
| PR 215613 / cold | 141 | 3 | 56 |
| PR 215613 / hit | 197 | 3 | 0 |
| PR 215616 / cold | 177 | 3 | 20 |
| PR 215616 / hit | 133 | 3 | 64 |
| PR 215618 / cold | 174 | 3 | 23 |
| PR 215618 / hit | 152 | 3 | 45 |

Delay includes scheduling, runner admission and other waits; it is not isolated queue time. Execution CPM holds measured durations constant and excludes those delays. The declared DAG must cover every prerequisite; this analysis does not assert validation success.


</details>

<details>
<summary>Runner minutes and cost by runner and job</summary>

Estimated runner usage for this run: **31 rounded min** from **27.0 raw min**; **4.0 min (13%)** is per-job rounding.

Estimated runner cost at recorded rates: **$0**.

| runner SKU | rounded min | USD/min | estimated cost |
|---|--:|--:|--:|
| github_public_actions_linux | 31 | $0 | $0 |

Hosted runner rates: [GitHub pricing](https://docs.github.com/en/billing/reference/actions-runner-pricing), verified 2026-10-24. List-price estimates are before included minutes, discounts and taxes; they are not an invoice. Known public repositories use the free standard-runner rate; larger runners remain billable. Explicit configured rates take precedence.

| job | runner labels | runner / group | attempt | wall | rounded min | save 1 min | headroom |
|---|---|---|--:|--:|--:|--:|--:|
| PR 215613 / hit | `ubuntu-latest` | `GitHub Actions 1000017182` / `GitHub Actions` | 1 | 197s | 4 | 17s | 43s |
| PR 215544 / cold | `ubuntu-latest` | `GitHub Actions 1000017185` / `GitHub Actions` | 1 | 178s | 3 | 58s | 2s |
| PR 215616 / cold | `ubuntu-latest` | `GitHub Actions 1000017176` / `GitHub Actions` | 1 | 177s | 3 | 57s | 3s |
| PR 215618 / cold | `ubuntu-latest` | `GitHub Actions 1000017183` / `GitHub Actions` | 1 | 174s | 3 | 54s | 6s |
| PR 215612 / hit | `ubuntu-latest` | `GitHub Actions 1000017184` / `GitHub Actions` | 1 | 173s | 3 | 53s | 7s |
| PR 215618 / hit | `ubuntu-latest` | `GitHub Actions 1000017181` / `GitHub Actions` | 1 | 152s | 3 | 32s | 28s |
| PR 215544 / hit | `ubuntu-latest` | `GitHub Actions 1000017180` / `GitHub Actions` | 1 | 148s | 3 | 28s | 32s |
| PR 215612 / cold | `ubuntu-latest` | `GitHub Actions 1000017178` / `GitHub Actions` | 1 | 145s | 3 | 25s | 35s |
| PR 215613 / cold | `ubuntu-latest` | `GitHub Actions 1000017179` / `GitHub Actions` | 1 | 141s | 3 | 21s | 39s |
| PR 215616 / hit | `ubuntu-latest` | `GitHub Actions 1000017177` / `GitHub Actions` | 1 | 133s | 3 | 13s | 47s |

_The organization billing ledger is authoritative; this estimate applies a per-job minute ceiling to GitHub timestamps._

</details>

<details>
<summary>Slowest step in each job</summary>

| job | result | job time | slowest timed step | step time |
|---|---|--:|---|--:|
| [`PR 215613 / hit`](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186508) | success | 197s (complete) | `Run actions/cache/restore@v4` | 98s (complete) |
| [`PR 215544 / cold`](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236187310) | success | 178s (complete) | `Run actions/cache/restore@v4` | 82s (complete) |
| [`PR 215616 / cold`](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186551) | success | 177s (complete) | `Verify the original submission with the batch checker` | 72s (complete) |
| [`PR 215618 / cold`](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186265) | success | 174s (complete) | `Run actions/cache/restore@v4` | 79s (complete) |
| [`PR 215612 / hit`](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186498) | success | 173s (complete) | `Run actions/cache/restore@v4` | 85s (complete) |
| [`PR 215618 / hit`](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186531) | success | 152s (complete) | `Run actions/cache/restore@v4` | 80s (complete) |
| [`PR 215544 / hit`](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186595) | success | 148s (complete) | `Run actions/cache/restore@v4` | 81s (complete) |
| [`PR 215612 / cold`](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186573) | success | 145s (complete) | `Prepare trusted baseline at the common parent` | 50s (complete) |
| [`PR 215613 / cold`](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186614) | success | 141s (complete) | `Run actions/cache/restore@v4` | 61s (complete) |
| [`PR 215616 / hit`](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927/job/146236186621) | success | 133s (complete) | `Run actions/cache/restore@v4` | 61s (complete) |

_Latest attempt only. All observed steps are retained in the JSON report. Unavailable timestamps are not zero; accrued time is measured at the snapshot. Step times explain job time and are not added to runner usage._

</details>

</details>


---

<sub>Savings across selection, reuse, and caching are not additive.</sub><br>
<sub><img src="https://raw.githubusercontent.com/gigaverse-app/ci-esta/main/docs/assets/ci-esta-mark.svg" alt="" width="14" height="14"> [CI-esta](https://github.com/gigaverse-app/ci-esta) · Let proven work rest. Measure the rest.</sub><br>
<!-- ci-observability-snapshot {"run_id":47698280927,"run_attempt":1,"completed_gates":10,"observed_at":"2026-12-06T20:37:04.189732Z","gate_identities":["actions_job:PR 215544 / cold","actions_job:PR 215544 / hit","actions_job:PR 215612 / cold","actions_job:PR 215612 / hit","actions_job:PR 215613 / cold","actions_job:PR 215613 / hit","actions_job:PR 215616 / cold","actions_job:PR 215616 / hit","actions_job:PR 215618 / cold","actions_job:PR 215618 / hit"]} -->
<!-- ci-observability-v1 -->
<sub>[Reading this report](https://github.com/gigaverse-app/ci-esta/blob/main/docs/github-actions-observability.md) · [run 47698280927](https://github.com/aviadr1/open-math-agents/actions/runs/47698280927) · schema `ci-observability/v1`</sub>