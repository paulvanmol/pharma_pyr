/*====================================================================
  PRACTICE R2 - ggplot2 and Kaplan-Meier                     (15 min)
  Instructions and solutions: practices/R2_clinical_graphics.md
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%if not %sysfunc(exist(work.adsl)) %then %do; %include "&wsroot/setup/01_create_adam.sas"; %end;

/* R2.1 (starter) - DEMO DR2 plot 1: colours "#CC0000" (DrugA) and "#999999" (Placebo) */

/* R2.2 (core) - horizontal bar chart of RACE sorted by frequency (forcats::fct_infreq) */
proc r;
submit;
# TODO
endsubmit;
run;

/* R2.3 (core) - KM for DrugA only with the median as a dashed line + label */

/* R2.4 (stretch) - compare WORK.KM_MEDIAN (R) with WORK.SAS_KM_QUARTILES (LIFETEST) */
