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
