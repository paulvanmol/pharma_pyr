# Practice P1 — PROC PYTHON callbacks

| Topic | Duration | Starter program | After |
|---|---|---|---|
| T2 | 15 min | `python/P1_callbacks_practice.sas` | DP1 |

**Goal:** Move data and values between SAS and Python with sd2df / df2sd and symget / symput.

Levels: 🟢 Starter · 🟡 Core · 🔴 Stretch (optional / take-home). Try first, then open the solution.

## Tasks
### 🟢 Starter — P1.1 Switch the arm
Set `%let trt_filter = Placebo;` and rerun block 2 of DP1. Check that `&py_n_subjects` is 10.

### 🟡 Core — P1.2 Add PctFemale
Add the percentage of `SEX = "F"` (1 decimal) to the summary.

<details><summary>Solution</summary>

```python
stats = (sub.groupby("TRT01P")
           .agg(N=("USUBJID", "count"), MeanAge=("AGE", "mean"), MeanBMI=("BMI", "mean"),
                PctFemale=("SEX", lambda x: 100 * (x == "F").sum() / len(x)))
           .round(1).reset_index())
```

</details>

### 🟡 Core — P1.3 Parameter in, result out
Read `&bmi_cut`, count subjects in WORK.ADSL with BMI above it, return `&n_high_bmi`.

<details><summary>Solution</summary>

```python
cut  = float(SAS.symget("bmi_cut"))        # macro variables are always text
adsl = SAS.sd2df("work.adsl")
SAS.symput("n_high_bmi", str(int((adsl["BMI"] > cut).sum())))
```

</details>

### 🔴 Stretch — P1.4 Packages starting with "s"
List installed packages whose name starts with "s".

<details><summary>Solution</summary>

```python
from importlib.metadata import distributions
for d in sorted(distributions(), key=lambda d: d.name.lower()):
    if d.name.lower().startswith("s"):
        print(f"{d.name:<30} {d.version}")
```

</details>

## Hints
- `symget()` returns a string — convert with `float()`
- Check the result with PROC CONTENTS

## Starter program
```sas
/*====================================================================
  PRACTICE P1 - PROC PYTHON callbacks                        (15 min)
  Instructions and solutions: practices/P1_callbacks.md
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%if not %sysfunc(exist(work.adsl)) %then %do; %include "&wsroot/setup/01_create_adam.sas"; %end;

/* P1.1 (starter) - switch the arm and rerun block 2 of DEMO DP1 */
%let trt_filter = Placebo;

/* P1.2 (core) - add PctFemale (% SEX='F', 1 decimal) to the summary */
proc python;
submit;
import pandas as pd
trt  = SAS.symget("trt_filter")
adsl = SAS.sd2df("work.adsl")
sub  = adsl[adsl["TRT01P"] == trt]
stats = (sub.groupby("TRT01P")
           .agg(N=("USUBJID", "count"), MeanAge=("AGE", "mean"), MeanBMI=("BMI", "mean"))
                # TODO: add PctFemale here
           .round(1).reset_index())
SAS.df2sd(stats, "work.py_demo_stats2")
SAS.show(stats)
endsubmit;
run;

/* P1.3 (core) - read BMI_CUT, count subjects above it, return &N_HIGH_BMI */
%let bmi_cut = 25;
proc python;
submit;
# TODO
endsubmit;
run;
%put NOTE: Subjects with BMI above &bmi_cut: &n_high_bmi;

/* P1.4 (stretch) - list the installed packages whose name starts with "s" */
```
