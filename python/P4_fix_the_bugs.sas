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
