<a href="https://github.com/gigaverse-app/ci-esta"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/gigaverse-app/ci-esta/main/docs/assets/sticky-banner-dark.svg"><img alt="CI-esta pull request report" src="https://raw.githubusercontent.com/gigaverse-app/ci-esta/main/docs/assets/sticky-banner-light.svg" width="640"></picture></a>

![CI gates passed: 3m 40s](https://img.shields.io/badge/CI_gates_passed-3m_40s-2EA043?style=flat-square&labelColor=24292F) ![selected: unavailable](https://img.shields.io/badge/selected-unavailable-6E7781?style=flat-square&labelColor=24292F) ![executed: 6 jobs](https://img.shields.io/badge/executed-6_jobs-2563EB?style=flat-square&labelColor=24292F) ![reused: unavailable](https://img.shields.io/badge/reused-unavailable-6E7781?style=flat-square&labelColor=24292F) ![runner: 24 min](https://img.shields.io/badge/runner-24_min-6E7781?style=flat-square&labelColor=24292F) ![est. cost: $0.00](https://img.shields.io/badge/est._cost-%240.00-6E7781?style=flat-square&labelColor=24292F)

![✓ Required checks passed](https://img.shields.io/badge/%E2%9C%93_Required_checks_passed-2EA043?style=flat) Private source snapshot through four Lean verdicts · `6dcfc9d` · attempt 1 · complete snapshot

Runners: `ubuntu-latest`

---

<details>
<summary><strong>Selection and execution</strong><br>
&emsp;<strong>unavailable</strong> selected · <strong>6 jobs</strong> executed · <strong>unavailable</strong> reused
</summary>

Selected is the plan; executed is observed; reused requires a receipt. Units can differ.

When executed is shown in jobs, it counts started jobs in this attempt and includes setup, checks and reporting. Measured shards count child processes, including failed ones; neither count asserts test success.

No selection plan was recorded. Execution uses the available observations above.

</details>

---

<details>
<summary><strong>Runner CPU allocation</strong><br>
&emsp;<strong>CPU usage unavailable</strong><br>
&emsp;<strong>0% coverage of 5,044 reserved core-s across 6 jobs</strong>
</summary>

Unused = covered reservation minus measured CPU time. Bursts above reservation appear as negative values. Peak is the fastest sampled interval. Missing intervals are excluded.

| Job (attempt) | Pool | Reserved cores | Coverage | Used / unused core-s | Peak cores | Queue |
|---|---|---:|---:|---:|---:|---:|
| pair 1 / eager (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| pair 1 / lazy (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 2 s |
| pair 2 / eager (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 2 s |
| pair 3 / eager (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 2 s |
| pair 3 / lazy (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |
| pair 2 / lazy (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 3 s |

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
&emsp;<strong>3m 40s</strong> CI gates passed · <strong>24 min</strong> runner · <strong>$0.00</strong> est. cost
</summary>

Configured CI gates only. Reviews, draft status, conflicts and deployment decisions are not assessed.

Runner minutes use per-job rounding; cost is an estimate.

| Workflow | CI gates passed | First runner | Longest runner wait | Longest job | Runner time | Cost |
|:--|--:|--:|:--|:--|--:|--:|
| Private source snapshot through four Lean verdicts | 3m 40s | after 3s | pair 3 / lazy · 3s | pair 3 / eager · 3m 37s | 24 min | $0 |

<details>
<summary>Timeline and critical path</summary>

```mermaid
%%{init: {"theme": "base", "themeVariables": {"fontFamily": "-apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif", "fontSize": "13px", "doneTaskBkgColor": "#3B82F6", "doneTaskBorderColor": "#2563EB", "critBkgColor": "#EA580C", "activeTaskBkgColor": "#2EA043", "activeTaskBorderColor": "#1A7F37", "critBorderColor": "#C2410C", "taskBkgColor": "#3B82F6", "taskBorderColor": "#2563EB", "taskTextColor": "#FFFFFF", "taskTextDarkColor": "#FFFFFF", "taskTextLightColor": "#FFFFFF", "taskTextOutsideColor": "#8B949E", "titleColor": "#8B949E", "sectionBkgColor": "rgba(234, 88, 12, 0.07)", "altSectionBkgColor": "rgba(139, 148, 158, 0.05)", "sectionBkgColor2": "rgba(234, 88, 12, 0.07)", "gridColor": "rgba(139, 148, 158, 0.3)", "todayLineColor": "rgba(0, 0, 0, 0)"}, "gantt": {"barHeight": 20, "barGap": 6, "topPadding": 44, "leftPadding": 230, "sectionFontSize": 13, "fontSize": 12}}}%%
gantt
    title 3m 40s to CI gates passed · orange is what the CI gates waited on
    dateFormat YYYY-MM-DD HH:mm:ss
    axisFormat %M:%S
    todayMarker off
    section lazy
    3m 20s :done, j0, 2000-01-01 00:00:03, 2000-01-01 00:03:23
    section eager
    3m 31s :done, j1, 2000-01-01 00:00:03, 2000-01-01 00:03:34
    section eager
    3m 37s :crit, j2, 2000-01-01 00:00:03, 2000-01-01 00:03:40
    section eager
    3m 35s :done, j3, 2000-01-01 00:00:04, 2000-01-01 00:03:39
    section lazy
    3m 23s :done, j4, 2000-01-01 00:00:04, 2000-01-01 00:03:27
    section lazy
    3m 35s :done, j5, 2000-01-01 00:00:04, 2000-01-01 00:03:39
    section ✅ CI gates passed 3m 40s
    ✅ :active, m, 2000-01-01 00:03:40, 2000-01-01 00:04:46
```

<sub>⏳: job creation-to-start delay, including scheduling/admission. Orange: the critical path through the workflow's `needs` graph. Bars are observed API timestamps.</sub>

### Critical path

Observed dependency chain (3m 40s): pair 3 / eager

Execution-only CPM (3m 37s): pair 3 / eager

| Job | Execution (s) | Delay after prerequisites (s) | Execution slack (s) |
| --- | ---: | ---: | ---: |
| pair 1 / eager | 215 | 4 | 2 |
| pair 1 / lazy | 200 | 3 | 17 |
| pair 2 / eager | 211 | 3 | 6 |
| pair 2 / lazy | 203 | 4 | 14 |
| pair 3 / eager | 217 | 3 | 0 |
| pair 3 / lazy | 215 | 4 | 2 |

Delay includes scheduling, runner admission and other waits; it is not isolated queue time. Execution CPM holds measured durations constant and excludes those delays. The declared DAG must cover every prerequisite; this analysis does not assert validation success.


</details>

<details>
<summary>Runner minutes and cost by runner and job</summary>

Estimated runner usage for this run: **24 rounded min** from **21.0 raw min**; **3.0 min (12%)** is per-job rounding.

Estimated runner cost at recorded rates: **$0**.

| runner SKU | rounded min | USD/min | estimated cost |
|---|--:|--:|--:|
| github_public_actions_linux | 24 | $0 | $0 |

Hosted runner rates: [GitHub pricing](https://docs.github.com/en/billing/reference/actions-runner-pricing), verified 2026-10-24. List-price estimates are before included minutes, discounts and taxes; they are not an invoice. Known public repositories use the free standard-runner rate; larger runners remain billable. Explicit configured rates take precedence.

| job | runner labels | runner / group | attempt | wall | rounded min | save 1 min | headroom |
|---|---|---|--:|--:|--:|--:|--:|
| pair 3 / eager | `ubuntu-latest` | `GitHub Actions 1000017141` / `GitHub Actions` | 1 | 217s | 4 | 37s | 23s |
| pair 3 / lazy | `ubuntu-latest` | `GitHub Actions 1000017139` / `GitHub Actions` | 1 | 215s | 4 | 35s | 25s |
| pair 1 / eager | `ubuntu-latest` | `GitHub Actions 1000017138` / `GitHub Actions` | 1 | 215s | 4 | 35s | 25s |
| pair 2 / eager | `ubuntu-latest` | `GitHub Actions 1000017142` / `GitHub Actions` | 1 | 211s | 4 | 31s | 29s |
| pair 2 / lazy | `ubuntu-latest` | `GitHub Actions 1000017143` / `GitHub Actions` | 1 | 203s | 4 | 23s | 37s |
| pair 1 / lazy | `ubuntu-latest` | `GitHub Actions 1000017140` / `GitHub Actions` | 1 | 200s | 4 | 20s | 40s |

_The organization billing ledger is authoritative; this estimate applies a per-job minute ceiling to GitHub timestamps._

</details>

<details>
<summary>Slowest step in each job</summary>

| job | result | job time | slowest timed step | step time |
|---|---|--:|---|--:|
| [`pair 3 / eager`](https://github.com/aviadr1/open-math-agents/actions/runs/47696261000/job/146229819120) | success | 217s (complete) | `Replay batch checks through the last verdict` | 130s (complete) |
| [`pair 1 / eager`](https://github.com/aviadr1/open-math-agents/actions/runs/47696261000/job/146229818933) | success | 215s (complete) | `Replay batch checks through the last verdict` | 154s (complete) |
| [`pair 3 / lazy`](https://github.com/aviadr1/open-math-agents/actions/runs/47696261000/job/146229819130) | success | 215s (complete) | `Replay batch checks through the last verdict` | 120s (complete) |
| [`pair 2 / eager`](https://github.com/aviadr1/open-math-agents/actions/runs/47696261000/job/146229819087) | success | 211s (complete) | `Replay batch checks through the last verdict` | 126s (complete) |
| [`pair 2 / lazy`](https://github.com/aviadr1/open-math-agents/actions/runs/47696261000/job/146229819202) | success | 203s (complete) | `Replay batch checks through the last verdict` | 112s (complete) |
| [`pair 1 / lazy`](https://github.com/aviadr1/open-math-agents/actions/runs/47696261000/job/146229819081) | success | 200s (complete) | `Replay batch checks through the last verdict` | 113s (complete) |

_Latest attempt only. All observed steps are retained in the JSON report. Unavailable timestamps are not zero; accrued time is measured at the snapshot. Step times explain job time and are not added to runner usage._

</details>

</details>


---

<sub>Savings across selection, reuse, and caching are not additive.</sub><br>
<sub><img src="https://raw.githubusercontent.com/gigaverse-app/ci-esta/main/docs/assets/ci-esta-mark.svg" alt="" width="14" height="14"> [CI-esta](https://github.com/gigaverse-app/ci-esta) · Let proven work rest. Measure the rest.</sub><br>
<!-- ci-observability-snapshot {"run_id":47696261000,"run_attempt":1,"completed_gates":6,"observed_at":"2026-12-06T20:21:43.859376Z","gate_identities":["actions_job:pair 1 / eager","actions_job:pair 1 / lazy","actions_job:pair 2 / eager","actions_job:pair 2 / lazy","actions_job:pair 3 / eager","actions_job:pair 3 / lazy"]} -->
<!-- ci-observability-v1 -->
<sub>[Reading this report](https://github.com/gigaverse-app/ci-esta/blob/main/docs/github-actions-observability.md) · [run 47696261000](https://github.com/aviadr1/open-math-agents/actions/runs/47696261000) · schema `ci-observability/v1`</sub>