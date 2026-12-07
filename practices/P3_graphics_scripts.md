# Practice P3 — Python graphics and external scripts

| Topic | Duration | Starter program | After |
|---|---|---|---|
| T4 | 10 min | `python/P3_graphics_practice.sas` | DP3 |

**Goal:** Create a matplotlib figure in the Results and reuse your own function from a .py file.

Levels: 🟢 Starter · 🟡 Core · 🔴 Stretch (optional / take-home). Try first, then open the solution.

## Tasks
### 🟡 Core — P3.1 Scatter plot
BMI (y) vs AGE (x) from WORK.ADSL, coloured by TRT01P.

<details><summary>Solution</summary>

```python
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
adsl = SAS.sd2df("work.adsl")
fig, ax = plt.subplots(figsize=(7, 5))
for trt, grp in adsl.groupby("TRT01P"):
    ax.scatter(grp["AGE"], grp["BMI"], label=trt, alpha=0.75, s=60)
ax.set_xlabel("Age (years)"); ax.set_ylabel("BMI (kg/m2)"); ax.legend(title="Treatment")
SAS.show(fig)
```

</details>

### 🟡 Core — P3.2 Your own helper
Add `bmi_class()` to `my_helpers.py`, load it with INFILE=, create WORK.ADSL_BMI with BMICAT.

<details><summary>Solution</summary>

```python
# my_helpers.py
import pandas as pd
def bmi_class(bmi):
    if pd.isna(bmi): return None
    return "Normal" if bmi < 25 else ("Overweight" if bmi < 30 else "Obese")
```
```sas
filename myhelp "&wsroot/python/my_helpers.py";
proc python infile=myhelp;
submit;
adsl = SAS.sd2df("work.adsl")
adsl["BMICAT"] = adsl["BMI"].apply(bmi_class)
SAS.df2sd(adsl, "work.adsl_bmi")
endsubmit;
run;
```

</details>

## Hints
- Set the Agg backend before importing pyplot

## Starter program
```sas
/*====================================================================
  PRACTICE P3 - Python graphics and external scripts         (10 min)
  Instructions and solutions: practices/P3_graphics_scripts.md
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%if not %sysfunc(exist(work.adsl)) %then %do; %include "&wsroot/setup/01_create_adam.sas"; %end;

/* P3.1 (core) - scatter plot BMI (y) vs AGE (x) by TRT01P, SAS.show(fig) */
proc python;
submit;
# TODO - remember matplotlib.use('Agg') before importing pyplot
endsubmit;
run;

/* P3.2 (core) - add bmi_class() to a copy of helpers.py (my_helpers.py),
   load it with INFILE= and create WORK.ADSL_BMI with column BMICAT */
```
