# Demo DP1 — PROC PYTHON fundamentals and callbacks

| Topic | Duration | Program | Source |
|---|---|---|---|
| T2 · Session A | 10–15 min | `python/DP1_python_callbacks_demo.sas` | opensource-integration Sections 0a + 2a |

> Instructor demo. Participants watch; they practise in the next block.

## Purpose
Show how Python runs inside a SAS program and how data and values move between SAS and Python with the SAS callback object.

## Preparation
- Run `setup/00_env_check.sas` and `setup/01_create_adam.sas`
- Open the program in SAS Studio; run block by block (select + F3)

## Script
1. **Environment check** — Run block 1. Point out the Python version and that `print()` output goes to the SAS log.
2. **Callback round-trip** — Run block 2. Narrate: `symget` brings the macro variable in, `sd2df` copies ADSL into pandas, `df2sd` writes the summary back, `symput` returns a value, `SAS.show` renders the table in Results.
3. **Validate** — Show PROC CONTENTS on WORK.PY_DEMO_STATS: types and lengths after the round-trip.
4. **Case pitfall** — Run block 3. The KeyError shows that pandas column names are case-sensitive; standardise to UPPERCASE (CDISC).

## Expected results
- Log: Python version and package versions
- Results: summary table (N=10 for DrugA)
- `NOTE: Python found 10 subjects in treatment DrugA`
- Block 3: KeyError message, then UPPERCASE column names

## Talking points
- The SAS. prefix is the bridge object; in PROC R the same functions have no prefix
- Macro variables are always text in Python
- State persists until `PROC PYTHON RESTART`

## If something goes wrong
- `ModuleNotFoundError`: package not in the active environment — check `00_env_check`
- IndentationError: Python lines must start in column 1 inside SUBMIT

## Program
```sas
/*====================================================================
  DEMO DP1 - PROC PYTHON fundamentals and callbacks           (10-15 min)
  From opensource-integration Sections 0a + 2a, plus column-name case.
  Run block by block (F3 on a selection) and discuss after each block.
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%if not %sysfunc(exist(work.adsl)) %then %do; %include "&wsroot/setup/01_create_adam.sas"; %end;

/* ---- 1. Environment check ------------------------------------- */
proc python restart;
submit;
import sys
from importlib.metadata import distributions
print(f"Python version: {sys.version}")
for d in sorted(distributions(), key=lambda d: d.name.lower()):
    if d.name.lower() in ("pandas", "numpy", "matplotlib", "requests", "swat", "saspy"):
        print(f"  {d.name:<20} {d.version}")
endsubmit;
run;

/* ---- 2. Callback round-trip ------------------------------------ */
%let trt_filter = DrugA;

proc python;
submit;
import pandas as pd
trt  = SAS.symget("trt_filter")          # macro variable -> Python string
adsl = SAS.sd2df("work.adsl")            # SAS data set   -> pandas DataFrame
sub  = adsl[adsl["TRT01P"] == trt]
stats = (sub.groupby("TRT01P")
           .agg(N=("USUBJID", "count"), MeanAge=("AGE", "mean"),
                SDAge=("AGE", "std"), MeanBMI=("BMI", "mean"))
           .round(1).reset_index())
SAS.df2sd(stats, "work.py_demo_stats")   # DataFrame -> SAS data set
SAS.symput("py_n_subjects", str(len(sub)))
SAS.show(stats)                          # table -> Results
endsubmit;
run;

%put NOTE: Python found &py_n_subjects subjects in treatment &trt_filter;
proc contents data=work.py_demo_stats varnum; run;

/* ---- 3. Pitfall preview: column names are case-sensitive -------- */
proc python;
submit;
heart = SAS.sd2df("sashelp.heart")
print("As stored in SAS:", list(heart.columns[:6]))
try:
    print(heart["SEX"].head(2))
except KeyError as e:
    print("KeyError:", e, "- Python column names are case-sensitive")
heart.columns = heart.columns.str.upper()          # CDISC convention: UPPERCASE
print("Standardised:", list(heart.columns[:6]))
endsubmit;
run;
```
