# Practice R5 — Bonus — SAS + Python + R pipeline

| Topic | Duration | Starter program | After |
|---|---|---|---|
| take-home | 20–30 min | `r/R5_bonus_polyglot_pipeline.sas` | Session B |

**Goal:** Combine all three languages: Python fetches trials, SAS flags large trials, Python computes a percentage, R draws the chart.

Levels: 🟢 Starter · 🟡 Core · 🔴 Stretch (optional / take-home). Try first, then open the solution.

## Tasks
### 🔴 Stretch — Run and extend
Run the program. Then add the median enrollment (computed in R) to the PROC PRINT title.

<details><summary>Solution</summary>

```r
symput("median_enrol", as.character(median(df$ENROLLMENT, na.rm = TRUE)))
```
`title "Completed trials - &pct_large% large, median enrollment &median_enrol";`

</details>

## Hints
- Without internet the program uses a small synthetic table

## Starter program
```sas
/*====================================================================
  BONUS (take-home) - SAS + Python + R in one pipeline
  From opensource-integration practice.md "Bonus Challenge".
  Python: ClinicalTrials.gov -> WORK.CT_TRIALS
  SAS   : flag LARGE_TRIAL (enrollment > 500)
  Python: % large trials -> &PCT_LARGE
  R     : bar chart large vs small with rplot()
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;

proc python;
submit;
import requests, pandas as pd
params = {"query.term": SAS.symget("search_term"), "filter.overallStatus": "COMPLETED",
          "pageSize": 50, "fields": "NCTId,EnrollmentCount"}
if SAS.symget("sponsor").strip():
    params["query.spons"] = SAS.symget("sponsor").strip()
try:
    r = requests.get("https://clinicaltrials.gov/api/v2/studies", params=params, timeout=15)
    r.raise_for_status()
    rows = [{"NCTID": s["protocolSection"]["identificationModule"].get("nctId", ""),
             "ENROLLMENT": s["protocolSection"].get("designModule", {}).get("enrollmentInfo", {}).get("count")}
            for s in r.json().get("studies", [])]
except requests.exceptions.RequestException as e:
    print("NOTE: API not reachable -", e, "- using a small synthetic table")
    rows = [{"NCTID": f"SYN{i:04d}", "ENROLLMENT": n} for i, n in enumerate([120, 640, 85, 1500, 300, 720])]
SAS.df2sd(pd.DataFrame(rows), "work.ct_trials")
endsubmit;
run;

data work.ct_flagged;
  set work.ct_trials;
  LARGE_TRIAL = (ENROLLMENT > 500);
run;

proc python;
submit;
df = SAS.sd2df("work.ct_flagged")
SAS.symput("pct_large", f"{100 * df['LARGE_TRIAL'].mean():.1f}")
endsubmit;
run;

proc r;
submit;
library(ggplot2)
df <- sd2df("work.ct_flagged")
names(df) <- toupper(names(df))
df$SIZE <- ifelse(df$LARGE_TRIAL == 1, "Large (> 500)", "Small")
rplot(ggplot(df, aes(SIZE)) + geom_bar(fill = "#0766D1") + theme_minimal() +
        labs(title = paste("Completed", symget("search_term"), "trials"), x = NULL, y = "Trials"))
endsubmit;
run;

proc print data=work.ct_flagged noobs;
  title "Completed trials - &pct_large% large (> 500 participants)";
run;
title;
```
