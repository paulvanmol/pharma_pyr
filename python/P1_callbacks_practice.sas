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
