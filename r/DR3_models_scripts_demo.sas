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
