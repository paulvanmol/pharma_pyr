/*====================================================================
  DEMO DP1 - PROC PYTHON fundamentals and callbacks           (10-15 min)
  From opensource-integration Sections 0a + 2a, plus column-name case.
  Run block by block (F3 on a selection) and discuss after each block.
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas";%end; 
%if not %sysfunc(exist(work.adsl)) %then %do;%include "&wsroot/setup/01_create_adam.sas"; %end;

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
