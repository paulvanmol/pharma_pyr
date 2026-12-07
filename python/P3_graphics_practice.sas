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
