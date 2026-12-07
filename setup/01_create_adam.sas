/* ============================================================
   01_create_adam.sas - synthetic ADaM data used by all demos
   (from the opensource-integration repository, Section 1).
   Variable names are UPPERCASE (CDISC convention).
   ============================================================ */
data work.adsl;
  length USUBJID $10 TRT01P $20 SEX $1 RACE $30;
  input USUBJID $ TRT01P $ AGE SEX $ RACE $ WEIGHTBL HEIGHTBL;
  BMI = WEIGHTBL / (HEIGHTBL/100)**2;
  label USUBJID="Unique Subject Identifier" TRT01P="Planned Treatment for Period 01"
        AGE="Age (years)" SEX="Sex" RACE="Race" WEIGHTBL="Baseline Weight (kg)"
        HEIGHTBL="Baseline Height (cm)" BMI="Baseline BMI (kg/m2)";
  datalines;
01-001 DrugA   52 F White 72.3 165
01-002 Placebo 61 M White 88.5 178
01-003 DrugA   47 M Asian 68.0 172
01-004 Placebo 55 F White 65.2 160
01-005 DrugA   63 F Black 80.1 163
01-006 Placebo 49 M White 92.3 182
01-007 DrugA   58 F Asian 58.7 155
01-008 Placebo 44 M White 95.0 185
01-009 DrugA   70 M White 77.4 175
01-010 Placebo 66 F Black 69.8 162
01-011 DrugA   51 F White 74.5 167
01-012 Placebo 53 M Asian 84.2 176
01-013 DrugA   48 F White 61.3 158
01-014 Placebo 60 M White 90.8 180
01-015 DrugA   55 F White 70.1 164
01-016 Placebo 57 M Black 87.6 179
01-017 DrugA   42 M White 79.2 174
01-018 Placebo 65 F White 66.4 161
01-019 DrugA   59 F Asian 63.0 157
01-020 Placebo 50 M White 93.1 183
;
run;

/* ADTTE: AVAL = days, CNSR = 1 censored / 0 event */
data work.adtte;
  length USUBJID $10 TRT01P $20 PARAM $40;
  input USUBJID $ TRT01P $ AVAL CNSR;
  PARAM = "Overall Survival";
  label AVAL="Time to Event (Days)" CNSR="Censoring Indicator (1=Censored)";
  datalines;
01-001 DrugA   365 0
01-002 Placebo 180 0
01-003 DrugA   420 1
01-004 Placebo 210 0
01-005 DrugA   510 1
01-006 Placebo 155 0
01-007 DrugA   390 0
01-008 Placebo 270 1
01-009 DrugA   480 1
01-010 Placebo 195 0
01-011 DrugA   350 0
01-012 Placebo 240 1
01-013 DrugA   430 1
01-014 Placebo 165 0
01-015 DrugA   400 0
01-016 Placebo 220 0
01-017 DrugA   460 1
01-018 Placebo 185 0
01-019 DrugA   395 1
01-020 Placebo 260 1
;
run;

/* ADLB: HbA1c at WEEK12 and WEEK24 */
data work.adlb;
  length USUBJID $10 TRT01P $20 PARAM $40 VISIT $10;
  input USUBJID $ TRT01P $ VISIT $ AVAL BASE;
  PARAM = "HbA1c (%)";
  CHG   = AVAL - BASE;
  datalines;
01-001 DrugA   WEEK12 7.2 8.1
01-001 DrugA   WEEK24 6.8 8.1
01-002 Placebo WEEK12 8.0 8.0
01-002 Placebo WEEK24 7.9 8.0
01-003 DrugA   WEEK12 7.0 8.3
01-003 DrugA   WEEK24 6.5 8.3
01-004 Placebo WEEK12 7.8 7.9
01-004 Placebo WEEK24 7.7 7.9
01-005 DrugA   WEEK12 6.9 8.2
01-005 DrugA   WEEK24 6.4 8.2
01-006 Placebo WEEK12 8.1 8.1
01-006 Placebo WEEK24 8.0 8.1
01-007 DrugA   WEEK12 7.1 8.0
01-007 DrugA   WEEK24 6.7 8.0
01-008 Placebo WEEK12 7.9 8.2
01-008 Placebo WEEK24 7.8 8.2
01-009 DrugA   WEEK12 7.3 8.4
01-009 DrugA   WEEK24 6.9 8.4
01-010 Placebo WEEK12 8.2 8.3
01-010 Placebo WEEK24 8.1 8.3
;
run;
%put NOTE: Synthetic ADaM data sets WORK.ADSL, WORK.ADTTE and WORK.ADLB created.;
