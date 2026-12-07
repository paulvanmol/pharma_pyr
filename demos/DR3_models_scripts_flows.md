# Demo DR3 — MMRM vs PROC MIXED, external R scripts and flows

| Topic | Duration | Program | Source |
|---|---|---|---|
| T8 · Session B | 10–15 min | `r/DR3_models_scripts_demo.sas` | opensource-integration Sections 5 + 6 |

> Instructor demo. Participants watch; they practise in the next block.

## Purpose
Fit the same longitudinal model in R and SAS, run a parameterised external .R script, and show the R Program step in a flow.

## Preparation
- nlme installed (mmrm optional)
- Open a new flow in a second tab for step 3

## Script
1. **Model in R** — mmrm with Kenward-Roger if installed, otherwise nlme random intercept.
2. **PROC MIXED** — UN covariance, DDFM=KR — compare estimates.
3. **External script** — `%let make=DrugA;` + `proc r infile=kmR;` — the R file never changes.
4. **Flow** — Steps > SAS Steps > Develop > R Program; paste `r/scripts/flow_r_step.R`.

## Expected results
- Fixed-effects table in R and SAS
- `&r_median_os` in the log
- WORK.KM_FROM_SCRIPT

## Talking points
- Differences come from covariance structure and degrees of freedom, not from bugs
- Keep .R files in Git; SAS passes parameters

## If something goes wrong
- Fileref longer than 8 characters
- survminer not installed: the script uses base survival

## Program
```sas
/*====================================================================
  DEMO DR3 - MMRM vs PROC MIXED, external R scripts, flows    (10-15 min)
  From opensource-integration Sections 5 and 6.
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%if not %sysfunc(exist(work.adsl)) %then %do; %include "&wsroot/setup/01_create_adam.sas"; %end;

/* ---- 1. Mixed model in R: mmrm if installed, else nlme ---------- */
%let endpoint = HbA1c (%);
proc r;
submit;
library(nlme); library(dplyr); library(ggplot2)
endpoint <- symget("endpoint")
df <- sd2df("work.adlb") %>% filter(PARAM == endpoint) %>%
  mutate(CHG = AVAL - BASE, VISIT = factor(VISIT, levels = c("WEEK12", "WEEK24")),
         TRT01P = factor(TRT01P, levels = c("Placebo", "DrugA")))
if (requireNamespace("mmrm", quietly = TRUE)) {
  cat("NOTE: mmrm available - unstructured covariance, Kenward-Roger\n")
  df$USUBJID <- factor(df$USUBJID)
  fit <- mmrm::mmrm(CHG ~ TRT01P * VISIT + BASE + us(VISIT | USUBJID), data = df, method = "Kenward-Roger")
  tt  <- as.data.frame(summary(fit)$coefficients)
  coef_tbl <- data.frame(PARAMETER = rownames(tt), ESTIMATE = tt[, 1], STDERR = tt[, 2],
                         TVALUE = tt[, "t value"], PVALUE = tt[, "Pr(>|t|)"])
} else {
  cat("NOTE: mmrm not installed - falling back to nlme::lme (random intercept)\n")
  fit <- lme(CHG ~ TRT01P * VISIT + BASE, random = ~1 | USUBJID, data = df, na.action = na.omit)
  tt  <- as.data.frame(summary(fit)$tTable)
  coef_tbl <- data.frame(PARAMETER = rownames(tt), ESTIMATE = tt$Value, STDERR = tt$Std.Error,
                         TVALUE = tt$`t-value`, PVALUE = tt$`p-value`)
}
show(coef_tbl, title = paste("Fixed effects -", endpoint), count = nrow(coef_tbl))
df2sd(coef_tbl, "work.r_mmrm")
means <- df %>% group_by(TRT01P, VISIT) %>% summarise(MeanCHG = mean(CHG), .groups = "drop")
rplot(ggplot(means, aes(VISIT, MeanCHG, group = TRT01P, color = TRT01P)) +
        geom_line(linewidth = 1.2) + geom_point(size = 3) +
        geom_hline(yintercept = 0, linetype = "dashed", color = "grey50") + theme_minimal() +
        labs(title = paste("Mean change from baseline -", endpoint), x = "Visit", y = "Mean change"))
endsubmit;
run;

proc mixed data=work.adlb;               /* SAS reference model */
  where PARAM="&endpoint";
  class USUBJID TRT01P VISIT;
  model CHG = TRT01P VISIT TRT01P*VISIT BASE / ddfm=KR s;
  repeated VISIT / subject=USUBJID type=UN;
  lsmeans TRT01P*VISIT / diff cl;
  ods output LSMeans=work.sas_lsmeans SolutionF=work.sas_solution;
  title "PROC MIXED - &endpoint";
run;
title;

/* ---- 2. External R script with INFILE= ------------------------- */
%let make = DrugA;
filename kmR "&wsroot/r/scripts/adsl_km_analysis.R";   /* fileref max 8 characters */
proc r infile=kmR;
run;
%put NOTE: Median OS from external R script for &make: &r_median_os days;
proc print data=work.km_from_script noobs; run;

/* SAS Content variant:
filename kmR filesrvc folderPath='/Users/&sysuserid/My Folder' filename='adsl_km_analysis.R';
proc r infile=kmR; run;  */

/* ---- 3. Flows: New > Flow, Steps > SAS Steps > Develop > R Program,
          paste r/scripts/flow_r_step.R                                 */
```

### r/scripts/adsl_km_analysis.R
```r
# adsl_km_analysis.R - external R script called from SAS with PROC R INFILE=
# Input : macro variable MAKE (treatment arm), WORK.ADTTE
# Output: macro variable R_MEDIAN_OS, data set WORK.KM_FROM_SCRIPT
# Base 'survival' only (survminer is not on the standard Viya image).
library(survival)
trt_arm <- symget("make")
adtte   <- sd2df("work.adtte")
sub     <- adtte[adtte$TRT01P == trt_arm, ]
km_fit  <- survfit(Surv(AVAL, CNSR == 0) ~ 1, data = sub)
med_os  <- unname(summary(km_fit)$table["median"])
symput("r_median_os", ifelse(is.na(med_os), "NE", as.character(med_os)))
df2sd(data.frame(TRT01P = trt_arm, N = nrow(sub), MEDIANOS = med_os), "work.km_from_script")
```

### r/scripts/flow_r_step.R
```r
# Code for the "R Program" step in a SAS Studio flow
# Upstream: WORK.ADSL -> Query (BMI not missing) -> Table WORK.ADSL_FLOW
library(dplyr)
library(ggplot2)
adsl <- sd2df("work.adsl_flow")
adsl <- adsl %>% mutate(BMICAT = case_when(BMI < 25 ~ "Normal", BMI < 30 ~ "Overweight", TRUE ~ "Obese"))
summary_tbl <- adsl %>% count(TRT01P, BMICAT, name = "N")
df2sd(adsl, "work.adsl_bmicat")
show(summary_tbl, title = "Subjects by treatment and BMI category", count = nrow(summary_tbl))
rplot(ggplot(adsl, aes(TRT01P, fill = BMICAT)) + geom_bar(position = "fill") +
        theme_minimal() + labs(y = "Proportion", fill = "BMI category"))
```
