/*====================================================================
  PRACTICE R3 - Models, external R scripts and flows         (10 min)
  Instructions and solutions: practices/R3_models_scripts.md
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%if not %sysfunc(exist(work.adsl)) %then %do; %include "&wsroot/setup/01_create_adam.sas"; %end;

/* R3.1 (core) - run heart_analysis.R for Female and Male without editing the .R file */
%let sex=Female;
filename heartr "&wsroot/r/scripts/heart_analysis.R";
proc r infile=heartr; run;
%put NOTE: Mean cholesterol for &sex = &mean_chol;

/* R3.2 (core) - your own R program (min/median/max AGE per TRT01P) called with INFILE= */

/* R3.3 (stretch) - DrugA WEEK24 LS-mean from WORK.SAS_LSMEANS into &SAS_EST */

/* R3.4 (stretch) - flow: WORK.ADSL -> Query -> Table WORK.ADSL_FLOW -> R Program step */
