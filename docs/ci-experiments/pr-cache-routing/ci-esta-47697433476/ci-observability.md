<a href="https://github.com/gigaverse-app/ci-esta"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/gigaverse-app/ci-esta/main/docs/assets/sticky-banner-dark.svg"><img alt="CI-esta pull request report" src="https://raw.githubusercontent.com/gigaverse-app/ci-esta/main/docs/assets/sticky-banner-light.svg" width="640"></picture></a>

![CI gates passed: 3m 30s](https://img.shields.io/badge/CI_gates_passed-3m_30s-2EA043?style=flat-square&labelColor=24292F) ![selected: unavailable](https://img.shields.io/badge/selected-unavailable-6E7781?style=flat-square&labelColor=24292F) ![executed: 10 jobs](https://img.shields.io/badge/executed-10_jobs-2563EB?style=flat-square&labelColor=24292F) ![reused: unavailable](https://img.shields.io/badge/reused-unavailable-6E7781?style=flat-square&labelColor=24292F) ![runner: 32 min](https://img.shields.io/badge/runner-32_min-6E7781?style=flat-square&labelColor=24292F) ![est. cost: $0.00](https://img.shields.io/badge/est._cost-%240.00-6E7781?style=flat-square&labelColor=24292F)

![✓ Required checks passed](https://img.shields.io/badge/%E2%9C%93_Required_checks_passed-2EA043?style=flat) Optional compiled prefix on five original PR heads · `ff2e8a9` · attempt 1 · complete snapshot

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
&emsp;<strong>0% coverage of 6,636 reserved core-s across 10 jobs</strong>
</summary>

Unused = covered reservation minus measured CPU time. Bursts above reservation appear as negative values. Peak is the fastest sampled interval. Missing intervals are excluded.

| Job (attempt) | Pool | Reserved cores | Coverage | Used / unused core-s | Peak cores | Queue |
|---|---|---:|---:|---:|---:|---:|
| PR 215128 / cold (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 2 s |
| PR 215121 / hit (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 2 s |
| PR 215124 / cold (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 2 s |
| PR 215123 / hit (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| PR 215119 / cold (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| PR 215124 / hit (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 2 s |
| PR 215121 / cold (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| PR 215123 / cold (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 2 s |
| PR 215128 / hit (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 2 s |
| PR 215119 / hit (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |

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
&emsp;<strong>3m 30s</strong> CI gates passed · <strong>32 min</strong> runner · <strong>$0.00</strong> est. cost
</summary>

Configured CI gates only. Reviews, draft status, conflicts and deployment decisions are not assessed.

Runner minutes use per-job rounding; cost is an estimate.

| Workflow | CI gates passed | First runner | Longest runner wait | Longest job | Runner time | Cost |
|:--|--:|--:|:--|:--|--:|--:|
| Optional compiled prefix on five original PR heads | 3m 30s | after 3s | PR 215123 / hit · 3s | PR 215121 / cold · 3m 26s | 32 min | $0 |

<details>
<summary>Timeline and critical path</summary>

```mermaid
%%{init: {"theme": "base", "themeVariables": {"fontFamily": "-apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif", "fontSize": "13px", "doneTaskBkgColor": "#3B82F6", "doneTaskBorderColor": "#2563EB", "critBkgColor": "#EA580C", "activeTaskBkgColor": "#2EA043", "activeTaskBorderColor": "#1A7F37", "critBorderColor": "#C2410C", "taskBkgColor": "#3B82F6", "taskBorderColor": "#2563EB", "taskTextColor": "#FFFFFF", "taskTextDarkColor": "#FFFFFF", "taskTextLightColor": "#FFFFFF", "taskTextOutsideColor": "#8B949E", "titleColor": "#8B949E", "sectionBkgColor": "rgba(234, 88, 12, 0.07)", "altSectionBkgColor": "rgba(139, 148, 158, 0.05)", "sectionBkgColor2": "rgba(234, 88, 12, 0.07)", "gridColor": "rgba(139, 148, 158, 0.3)", "todayLineColor": "rgba(0, 0, 0, 0)"}, "gantt": {"barHeight": 20, "barGap": 6, "topPadding": 44, "leftPadding": 230, "sectionFontSize": 13, "fontSize": 12}}}%%
gantt
    title 3m 30s to CI gates passed · orange is what the CI gates waited on
    dateFormat YYYY-MM-DD HH:mm:ss
    axisFormat %M:%S
    todayMarker off
    section hit
    2m 29s :done, j0, 2000-01-01 00:00:03, 2000-01-01 00:02:32
    section cold
    2m 54s :done, j1, 2000-01-01 00:00:03, 2000-01-01 00:02:57
    section cold
    2m 48s :done, j2, 2000-01-01 00:00:03, 2000-01-01 00:02:51
    section hit
    2m 30s :done, j3, 2000-01-01 00:00:03, 2000-01-01 00:02:33
    section cold
    3m 7s :done, j4, 2000-01-01 00:00:03, 2000-01-01 00:03:10
    section hit
    2m 30s :done, j5, 2000-01-01 00:00:03, 2000-01-01 00:02:33
    section cold
    2m 56s :done, j6, 2000-01-01 00:00:04, 2000-01-01 00:03:00
    section hit
    2m 51s :done, j7, 2000-01-01 00:00:04, 2000-01-01 00:02:55
    section cold
    3m 26s :crit, j8, 2000-01-01 00:00:04, 2000-01-01 00:03:30
    section hit
    2m 8s :done, j9, 2000-01-01 00:00:04, 2000-01-01 00:02:12
    section ✅ CI gates passed 3m 30s
    ✅ :active, m, 2000-01-01 00:03:30, 2000-01-01 00:04:33
```

<sub>⏳: job creation-to-start delay, including scheduling/admission. Orange: the critical path through the workflow's `needs` graph. Bars are observed API timestamps.</sub>

### Critical path

Observed dependency chain (3m 30s): PR 215121 / cold

Execution-only CPM (3m 26s): PR 215121 / cold

| Job | Execution (s) | Delay after prerequisites (s) | Execution slack (s) |
| --- | ---: | ---: | ---: |
| PR 215119 / cold | 176 | 4 | 30 |
| PR 215119 / hit | 171 | 4 | 35 |
| PR 215121 / cold | 206 | 4 | 0 |
| PR 215121 / hit | 149 | 3 | 57 |
| PR 215123 / cold | 174 | 3 | 32 |
| PR 215123 / hit | 128 | 4 | 78 |
| PR 215124 / cold | 168 | 3 | 38 |
| PR 215124 / hit | 150 | 3 | 56 |
| PR 215128 / cold | 187 | 3 | 19 |
| PR 215128 / hit | 150 | 3 | 56 |

Delay includes scheduling, runner admission and other waits; it is not isolated queue time. Execution CPM holds measured durations constant and excludes those delays. The declared DAG must cover every prerequisite; this analysis does not assert validation success.


</details>

<details>
<summary>Runner minutes and cost by runner and job</summary>

Estimated runner usage for this run: **32 rounded min** from **27.6 raw min**; **4.3 min (14%)** is per-job rounding.

Estimated runner cost at recorded rates: **$0**.

| runner SKU | rounded min | USD/min | estimated cost |
|---|--:|--:|--:|
| github_public_actions_linux | 32 | $0 | $0 |

Hosted runner rates: [GitHub pricing](https://docs.github.com/en/billing/reference/actions-runner-pricing), verified 2026-10-24. List-price estimates are before included minutes, discounts and taxes; they are not an invoice. Known public repositories use the free standard-runner rate; larger runners remain billable. Explicit configured rates take precedence.

| job | runner labels | runner / group | attempt | wall | rounded min | save 1 min | headroom |
|---|---|---|--:|--:|--:|--:|--:|
| PR 215121 / cold | `ubuntu-latest` | `GitHub Actions 1000017170` / `GitHub Actions` | 1 | 206s | 4 | 26s | 34s |
| PR 215128 / cold | `ubuntu-latest` | `GitHub Actions 1000017162` / `GitHub Actions` | 1 | 187s | 4 | 7s | 53s |
| PR 215119 / cold | `ubuntu-latest` | `GitHub Actions 1000017165` / `GitHub Actions` | 1 | 176s | 3 | 56s | 4s |
| PR 215123 / cold | `ubuntu-latest` | `GitHub Actions 1000017167` / `GitHub Actions` | 1 | 174s | 3 | 54s | 6s |
| PR 215119 / hit | `ubuntu-latest` | `GitHub Actions 1000017169` / `GitHub Actions` | 1 | 171s | 3 | 51s | 9s |
| PR 215124 / cold | `ubuntu-latest` | `GitHub Actions 1000017164` / `GitHub Actions` | 1 | 168s | 3 | 48s | 12s |
| PR 215128 / hit | `ubuntu-latest` | `GitHub Actions 1000017171` / `GitHub Actions` | 1 | 150s | 3 | 30s | 30s |
| PR 215124 / hit | `ubuntu-latest` | `GitHub Actions 1000017168` / `GitHub Actions` | 1 | 150s | 3 | 30s | 30s |
| PR 215121 / hit | `ubuntu-latest` | `GitHub Actions 1000017163` / `GitHub Actions` | 1 | 149s | 3 | 29s | 31s |
| PR 215123 / hit | `ubuntu-latest` | `GitHub Actions 1000017166` / `GitHub Actions` | 1 | 128s | 3 | 8s | 52s |

_The organization billing ledger is authoritative; this estimate applies a per-job minute ceiling to GitHub timestamps._

</details>

<details>
<summary>Slowest step in each job</summary>

| job | result | job time | slowest timed step | step time |
|---|---|--:|---|--:|
| [`PR 215121 / cold`](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517976) | success | 206s (complete) | `Run actions/cache/restore@v4` | 94s (complete) |
| [`PR 215128 / cold`](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517730) | success | 187s (complete) | `Run actions/cache/restore@v4` | 84s (complete) |
| [`PR 215119 / cold`](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517950) | success | 176s (complete) | `Verify the original submission with the batch checker` | 76s (complete) |
| [`PR 215123 / cold`](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517983) | success | 174s (complete) | `Verify the original submission with the batch checker` | 79s (complete) |
| [`PR 215119 / hit`](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233518018) | success | 171s (complete) | `Run actions/cache/restore@v4` | 88s (complete) |
| [`PR 215124 / cold`](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517921) | success | 168s (complete) | `Verify the original submission with the batch checker` | 73s (complete) |
| [`PR 215124 / hit`](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517955) | success | 150s (complete) | `Run actions/cache/restore@v4` | 78s (complete) |
| [`PR 215128 / hit`](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517988) | success | 150s (complete) | `Run actions/cache/restore@v4` | 75s (complete) |
| [`PR 215121 / hit`](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517888) | success | 149s (complete) | `Run actions/cache/restore@v4` | 77s (complete) |
| [`PR 215123 / hit`](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476/job/146233517940) | success | 128s (complete) | `Prepare trusted baseline at the common parent` | 49s (complete) |

_Latest attempt only. All observed steps are retained in the JSON report. Unavailable timestamps are not zero; accrued time is measured at the snapshot. Step times explain job time and are not added to runner usage._

</details>

</details>


---

<sub>Savings across selection, reuse, and caching are not additive.</sub><br>
<sub><img src="https://raw.githubusercontent.com/gigaverse-app/ci-esta/main/docs/assets/ci-esta-mark.svg" alt="" width="14" height="14"> [CI-esta](https://github.com/gigaverse-app/ci-esta) · Let proven work rest. Measure the rest.</sub><br>
<!-- ci-observability-snapshot {"run_id":47697433476,"run_attempt":1,"completed_gates":10,"observed_at":"2026-12-06T20:28:21.735716Z","gate_identities":["actions_job:PR 215119 / cold","actions_job:PR 215119 / hit","actions_job:PR 215121 / cold","actions_job:PR 215121 / hit","actions_job:PR 215123 / cold","actions_job:PR 215123 / hit","actions_job:PR 215124 / cold","actions_job:PR 215124 / hit","actions_job:PR 215128 / cold","actions_job:PR 215128 / hit"]} -->
<!-- ci-observability-v1 -->
<sub>[Reading this report](https://github.com/gigaverse-app/ci-esta/blob/main/docs/github-actions-observability.md) · [run 47697433476](https://github.com/aviadr1/open-math-agents/actions/runs/47697433476) · schema `ci-observability/v1`</sub>