# Practice R1 — PROC R callbacks

| Topic | Duration | Starter program | After |
|---|---|---|---|
| T6 | 15 min | `r/R1_callbacks_practice.sas` | DR1 |

**Goal:** Use the PROC R callbacks and compare with Python.

Levels: 🟢 Starter · 🟡 Core · 🔴 Stretch (optional / take-home). Try first, then open the solution.

## Tasks
### 🟢 Starter — R1.1 Is a package installed?
Check survminer and mmrm.

<details><summary>Solution</summary>

```r
for (p in c("survminer", "mmrm"))
  cat(p, if (p %in% rownames(installed.packages())) "is available" else "is NOT installed", "\n")
```

</details>

### 🟡 Core — R1.2 R version to macro variables
Return `&r_major` and `&r_minor`.

<details><summary>Solution</summary>

```r
symput("r_major", R.version$major)
symput("r_minor", R.version$minor)
```
`%put NOTE: R version is &r_major..&r_minor;`

</details>

### 🟡 Core — R1.3 Python P1.2 summary in R
N, MeanAge, SDAge, MeanBMI, PctFemale for `&trt_filter` into WORK.R_DEMO_STATS2.

<details><summary>Solution</summary>

```r
library(dplyr)
trt <- symget("trt_filter")
stats <- sd2df("work.adsl") %>% filter(TRT01P == trt) %>%
  summarise(TRT01P = first(TRT01P), N = n(), MeanAge = round(mean(AGE), 1),
            SDAge = round(sd(AGE), 1), MeanBMI = round(mean(BMI), 1),
            PctFemale = round(100 * sum(SEX == "F") / n(), 1))
df2sd(as.data.frame(stats), "work.r_demo_stats2")
show(stats)
```

</details>

### 🔴 Stretch — R1.4 Two-way macro flow
Mean WEIGHTBL in R → `&r_mean_weight` → TITLE of a PROC PRINT.

<details><summary>Solution</summary>

```sas
proc r;
submit;
trt  <- symget("trt_filter")
adsl <- sd2df("work.adsl")
symput("r_mean_weight", as.character(round(mean(adsl$WEIGHTBL[adsl$TRT01P == trt]), 1)))
endsubmit;
run;
proc print data=work.adsl noobs;
  where TRT01P = "&trt_filter";
  title "ADSL - &trt_filter (mean baseline weight: &r_mean_weight kg)";
run;
```

</details>

## Hints
- No `SAS.` prefix in R
- symput values arrive in SAS as text

## Starter program
```sas
/*====================================================================
  PRACTICE R1 - PROC R callbacks                              (15 min)
  Instructions and solutions: practices/R1_callbacks.md
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%if not %sysfunc(exist(work.adsl)) %then %do; %include "&wsroot/setup/01_create_adam.sas"; %end;
%let trt_filter = DrugA;

/* R1.1 (starter) - is survminer / mmrm installed? write the answer to the log */
proc r;
submit;
# TODO
endsubmit;
run;

/* R1.2 (core) - R major and minor version into &R_MAJOR and &R_MINOR */

/* R1.3 (core) - the Python P1.2 summary in R (N, MeanAge, SDAge, MeanBMI, PctFemale)
   for &trt_filter into WORK.R_DEMO_STATS2 */

/* R1.4 (stretch) - mean WEIGHTBL in R -> &R_MEAN_WEIGHT -> TITLE of a PROC PRINT */
```
