# Practice R3 — Models, external R scripts and flows

| Topic | Duration | Starter program | After |
|---|---|---|---|
| T8 | 10 min | `r/R3_models_scripts_practice.sas` | DR3 |

**Goal:** Run parameterised external R programs and connect R to SAS results.

Levels: 🟢 Starter · 🟡 Core · 🔴 Stretch (optional / take-home). Try first, then open the solution.

## Tasks
### 🟡 Core — R3.1 One script, two runs
Run heart_analysis.R for Female, then `%let sex=Male;` and rerun — the R file stays unchanged.

### 🟡 Core — R3.2 Your own R program
New > R Program: min/median/max AGE per TRT01P to WORK.AGE_SUMMARY and the overall median to `&r_median_age`; call it with INFILE=.

<details><summary>Solution</summary>

```r
library(dplyr)
adsl <- sd2df("work.adsl")
age_summary <- adsl %>% group_by(TRT01P) %>%
  summarise(MIN = min(AGE), MEDIAN = median(AGE), MAX = max(AGE), .groups = "drop")
df2sd(as.data.frame(age_summary), "work.age_summary")
symput("r_median_age", as.character(median(adsl$AGE)))
```
```sas
filename ageR "&wsroot/r/scripts/adsl_age_summary.R";
proc r infile=ageR; run;
```

</details>

### 🔴 Stretch — R3.3 SAS LS-mean into a macro variable
From WORK.SAS_LSMEANS (DR3).

<details><summary>Solution</summary>

```sas
proc sql noprint;
  select Estimate into :sas_est trimmed from work.sas_lsmeans
  where TRT01P = "DrugA" and VISIT = "WEEK24";
quit;
%put NOTE: PROC MIXED DrugA WEEK24 LS-mean = &sas_est;
```

</details>

### 🔴 Stretch — R3.4 Flow with an R Program step
WORK.ADSL → Query (BMI not missing) → Table WORK.ADSL_FLOW → R Program step with `r/scripts/flow_r_step.R`.

## Hints
- Fileref names are max 8 characters

## Starter program
```sas
/*====================================================================
  PRACTICE R3 - Models, external R scripts and flows         (10 min)
  Instructions and solutions: practices/R3_models_scripts.md
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%if not %sysfunc(exist(work.adsl)) %then %do; %include "&wsroot/setup/01_create_adam.sas"; %end;

/* R3.1 (core) - run heart_analysis.R for Female and Male without editing the .R file */
%let sex=Female;
filename heartr "&wsroot/r/scripts/heart_analysis.R";
proc r infile=heartr; run;
%put NOTE: Mean cholesterol for &sex = &mean_chol;

/* R3.2 (core) - your own R program (min/median/max AGE per TRT01P) called with INFILE= */

/* R3.3 (stretch) - DrugA WEEK24 LS-mean from WORK.SAS_LSMEANS into &SAS_EST */

/* R3.4 (stretch) - flow: WORK.ADSL -> Query -> Table WORK.ADSL_FLOW -> R Program step */
```
