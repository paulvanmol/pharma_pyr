# Practice P4 — Fix the bugs — PROC PYTHON

| Topic | Duration | Starter program | After |
|---|---|---|---|
| T11 | 10 min | `python/P4_fix_the_bugs.sas` | T11 theory |

**Goal:** Recognise the most common PROC PYTHON errors from the log. (Choose P4 or R4 in topic 11.)

Levels: 🟢 Starter · 🟡 Core · 🔴 Stretch (optional / take-home). Try first, then open the solution.

## Tasks
### 🟡 Core — Run, read, fix
Each step contains one mistake. Run it, read the log, fix it.

<details><summary>Solution</summary>

1. `/* … */` is a SAS comment — inside SUBMIT the code is Python: use `#`.
2. `symget()` returns text: `float(SAS.symget("min_age"))`.
3. SASHELP columns are mixed case: `heart["Cholesterol"]`, or standardise with `heart.columns.str.upper()`.
4. Missing `matplotlib.use("Agg")`, and `labels=` was removed from `boxplot()` in matplotlib 3.9: use `set_xticks()` / `set_xticklabels()`.
5. A new `PROC_PYPATH` is only picked up after `proc python restart;`.

</details>

## Hints
- Read the first ERROR or Traceback line in the log

## Starter program
```sas
/*====================================================================
  PRACTICE P4 - Fix the bugs (PROC PYTHON pitfalls)          (10 min)
  Each step contains ONE typical mistake. Run, read the log, fix.
  Answers: practices/P4_fix_the_bugs.md and docs/PITFALLS.md
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%if not %sysfunc(exist(work.adsl)) %then %do; %include "&wsroot/setup/01_create_adam.sas"; %end;

/* Bug 1 */
proc python;
submit;
/* read the subject-level data */
adsl = SAS.sd2df("work.adsl")
print(adsl.shape)
endsubmit;
run;

/* Bug 2 */
%let min_age = 55;
proc python;
submit;
adsl = SAS.sd2df("work.adsl")
old  = adsl[adsl["AGE"] > SAS.symget("min_age")]
print(len(old))
endsubmit;
run;

/* Bug 3 */
proc python;
submit;
heart = SAS.sd2df("sashelp.heart")
print(heart["CHOLESTEROL"].mean())
endsubmit;
run;

/* Bug 4 */
proc python;
submit;
import matplotlib.pyplot as plt
adsl = SAS.sd2df("work.adsl")
fig, ax = plt.subplots()
ax.boxplot([g["BMI"].values for _, g in adsl.groupby("TRT01P")], labels=["DrugA", "Placebo"])
SAS.show(fig)
endsubmit;
run;

/* Bug 5 */
options set=PROC_PYPATH="/opt/sas/viya/home/sas-pyconfig/default_py/bin/python3";
proc python;
submit;
import sys
print("Interpreter:", sys.executable)   # why might this still show the OLD interpreter?
endsubmit;
run;
```
