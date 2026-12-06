<a href="https://github.com/gigaverse-app/ci-esta"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/gigaverse-app/ci-esta/main/docs/assets/sticky-banner-dark.svg"><img alt="CI-esta pull request report" src="https://raw.githubusercontent.com/gigaverse-app/ci-esta/main/docs/assets/sticky-banner-light.svg" width="640"></picture></a>

![CI gates passed: 1m 43s](https://img.shields.io/badge/CI_gates_passed-1m_43s-2EA043?style=flat-square&labelColor=24292F) ![selected: unavailable](https://img.shields.io/badge/selected-unavailable-6E7781?style=flat-square&labelColor=24292F) ![executed: 1 job](https://img.shields.io/badge/executed-1_job-2563EB?style=flat-square&labelColor=24292F) ![reused: unavailable](https://img.shields.io/badge/reused-unavailable-6E7781?style=flat-square&labelColor=24292F) ![runner: 2 min](https://img.shields.io/badge/runner-2_min-6E7781?style=flat-square&labelColor=24292F) ![est. cost: $0.00](https://img.shields.io/badge/est._cost-%240.00-6E7781?style=flat-square&labelColor=24292F)

![✓ Required checks passed](https://img.shields.io/badge/%E2%9C%93_Required_checks_passed-2EA043?style=flat) check-proof #209479 · `77674c2` · attempt 1 · complete snapshot

Runners: `ubuntu-latest`

---

<details>
<summary><strong>Selection and execution</strong><br>
&emsp;<strong>unavailable</strong> selected · <strong>1 job</strong> executed · <strong>unavailable</strong> reused
</summary>

Selected is the plan; executed is observed; reused requires a receipt. Units can differ.

When executed is shown in jobs, it counts started jobs in this attempt and includes setup, checks and reporting. Measured shards count child processes, including failed ones; neither count asserts test success.

No selection plan was recorded. Execution uses the available observations above.

</details>

---

<details>
<summary><strong>Runner CPU allocation</strong><br>
&emsp;<strong>CPU usage unavailable</strong><br>
&emsp;<strong>0% coverage of 400 reserved core-s across 1 jobs</strong>
</summary>

Unused = covered reservation minus measured CPU time. Bursts above reservation appear as negative values. Peak is the fastest sampled interval. Missing intervals are excluded.

| Job (attempt) | Pool | Reserved cores | Coverage | Used / unused core-s | Peak cores | Queue |
|---|---|---:|---:|---:|---:|---:|
| check (1) | ubuntu-latest | 4 | 0% | unknown | unknown | 2 s |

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
&emsp;<strong>1m 43s</strong> CI gates passed · <strong>2 min</strong> runner · <strong>$0.00</strong> est. cost
</summary>

Configured CI gates only. Reviews, draft status, conflicts and deployment decisions are not assessed.

Runner minutes use per-job rounding; cost is an estimate.

| Workflow | CI gates passed | First runner | Longest runner wait | Longest job | Runner time | Cost |
|:--|--:|--:|:--|:--|--:|--:|
| check-proof #209479 | 1m 43s | after 3s | check · 2s | check · 1m 40s | 2 min | $0 |

<details>
<summary>Timeline and critical path</summary>

```mermaid
%%{init: {"theme": "base", "themeVariables": {"fontFamily": "-apple-system, BlinkMacSystemFont, Segoe UI, Helvetica, Arial, sans-serif", "fontSize": "13px", "doneTaskBkgColor": "#3B82F6", "doneTaskBorderColor": "#2563EB", "critBkgColor": "#EA580C", "activeTaskBkgColor": "#2EA043", "activeTaskBorderColor": "#1A7F37", "critBorderColor": "#C2410C", "taskBkgColor": "#3B82F6", "taskBorderColor": "#2563EB", "taskTextColor": "#FFFFFF", "taskTextDarkColor": "#FFFFFF", "taskTextLightColor": "#FFFFFF", "taskTextOutsideColor": "#8B949E", "titleColor": "#8B949E", "sectionBkgColor": "rgba(234, 88, 12, 0.07)", "altSectionBkgColor": "rgba(139, 148, 158, 0.05)", "sectionBkgColor2": "rgba(234, 88, 12, 0.07)", "gridColor": "rgba(139, 148, 158, 0.3)", "todayLineColor": "rgba(0, 0, 0, 0)"}, "gantt": {"barHeight": 20, "barGap": 6, "topPadding": 44, "leftPadding": 230, "sectionFontSize": 13, "fontSize": 12}}}%%
gantt
    title 1m 43s to CI gates passed · orange is what the CI gates waited on
    dateFormat YYYY-MM-DD HH:mm:ss
    axisFormat %M:%S
    todayMarker off
    section check
    1m 40s :crit, j0, 2000-01-01 00:00:03, 2000-01-01 00:01:43
    section ✅ CI gates passed 1m 43s
    ✅ :active, m, 2000-01-01 00:01:43, 2000-01-01 00:02:14
```

<sub>⏳: job creation-to-start delay, including scheduling/admission. Orange: the critical path through the workflow's `needs` graph. Bars are observed API timestamps.</sub>

### Critical path

Observed dependency chain (1m 43s): check

Execution-only CPM (1m 40s): check

| Job | Execution (s) | Delay after prerequisites (s) | Execution slack (s) |
| --- | ---: | ---: | ---: |
| check | 100 | 3 | 0 |

Delay includes scheduling, runner admission and other waits; it is not isolated queue time. Execution CPM holds measured durations constant and excludes those delays. The declared DAG must cover every prerequisite; this analysis does not assert validation success.


</details>

<details>
<summary>Runner minutes and cost by runner and job</summary>

Estimated runner usage for this run: **2 rounded min** from **1.7 raw min**; **0.3 min (17%)** is per-job rounding.

Estimated runner cost at recorded rates: **$0**.

| runner SKU | rounded min | USD/min | estimated cost |
|---|--:|--:|--:|
| github_public_actions_linux | 2 | $0 | $0 |

Hosted runner rates: [GitHub pricing](https://docs.github.com/en/billing/reference/actions-runner-pricing), verified 2026-10-24. List-price estimates are before included minutes, discounts and taxes; they are not an invoice. Known public repositories use the free standard-runner rate; larger runners remain billable. Explicit configured rates take precedence.

| job | runner labels | runner / group | attempt | wall | rounded min | save 1 min | headroom |
|---|---|---|--:|--:|--:|--:|--:|
| check | `ubuntu-latest` | `GitHub Actions 1000171815` / `GitHub Actions` | 1 | 100s | 2 | 40s | 20s |

_The organization billing ledger is authoritative; this estimate applies a per-job minute ceiling to GitHub timestamps._

</details>

<details>
<summary>Slowest step in each job</summary>

| job | result | job time | slowest timed step | step time |
|---|---|--:|---|--:|
| [`check`](https://github.com/lefttosolve2/open-math-agents/actions/runs/47657932168/job/146108587201) | success | 100s (complete) | `Run actions/cache/restore@v4` | 75s (complete) |

_Latest attempt only. All observed steps are retained in the JSON report. Unavailable timestamps are not zero; accrued time is measured at the snapshot. Step times explain job time and are not added to runner usage._

</details>

</details>


---

<sub>Savings across selection, reuse, and caching are not additive.</sub><br>
<sub><img src="https://raw.githubusercontent.com/gigaverse-app/ci-esta/main/docs/assets/ci-esta-mark.svg" alt="" width="14" height="14"> [CI-esta](https://github.com/gigaverse-app/ci-esta) · Let proven work rest. Measure the rest.</sub><br>
<!-- ci-observability-snapshot {"run_id":47657932168,"run_attempt":1,"completed_gates":1,"observed_at":"2026-12-06T15:09:56.100224Z","gate_identities":["actions_job:check"]} -->
<!-- ci-observability-v1 -->
<sub>[Reading this report](https://github.com/gigaverse-app/ci-esta/blob/main/docs/github-actions-observability.md) · [run 47657932168](https://github.com/lefttosolve2/open-math-agents/actions/runs/47657932168) · schema `ci-observability/v1`</sub>