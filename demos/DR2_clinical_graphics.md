# Demo DR2 — Clinical graphics with ggplot2 and Kaplan-Meier

| Topic | Duration | Program | Source |
|---|---|---|---|
| T7 · Session B | 10–15 min | `r/DR2_clinical_graphics_demo.sas` | opensource-integration Sections 3b + 4 |

> Instructor demo. Participants watch; they practise in the next block.

## Purpose
Build ggplot2 figures on ADaM data, a KM curve from ADTTE, return medians and numbers at risk to SAS and compare with PROC LIFETEST.

## Preparation
- survival, ggplot2 and scales installed

## Script
1. **Demographic panel** — Three rplot() calls in one step = three outputs.
2. **KM curve** — `Surv(AVAL, CNSR == 0)` — CNSR = 0 is the event in ADaM; log-rank p in the annotation.
3. **Back to SAS** — Median OS with CI and numbers at risk as SAS tables.
4. **SAS reference** — PROC LIFETEST with at-risk table.

## Expected results
- Three ggplot2 figures, one KM figure
- WORK.KM_MEDIAN and WORK.KM_ATRISK
- LIFETEST medians equal R medians

## Talking points
- R for exploration and QC; validated ODS output for submissions
- survminer gives a full clinical KM layout if installed

## If something goes wrong
- Use rplot(), not png() — png() needs X11 on a headless server

## Program
```sas
/*====================================================================
  DEMO DR2 - Clinical graphics with ggplot2 and Kaplan-Meier  (10-15 min)
  From opensource-integration Sections 3b and 4; compared with PROC LIFETEST.
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%if not %sysfunc(exist(work.adsl)) %then %do; %include "&wsroot/setup/01_create_adam.sas"; %end;

/* ---- 1. ggplot2 demographic panel - three plots in one step ----- */
proc r;
submit;
library(ggplot2)
adsl <- sd2df("work.adsl")
p1 <- ggplot(adsl, aes(x = AGE, fill = TRT01P)) +
  geom_histogram(binwidth = 5, alpha = 0.7, position = "identity", color = "white") +
  scale_fill_manual(values = c("#0072B2", "#E69F00")) + theme_minimal(base_size = 12) +
  labs(title = "Age Distribution by Treatment", x = "Age (years)", y = "Count", fill = "Treatment")
rplot(p1)
p2 <- ggplot(adsl, aes(x = TRT01P, fill = SEX)) + geom_bar(position = "fill") +
  scale_y_continuous(labels = scales::percent_format()) +
  scale_fill_manual(values = c("#CC79A7", "#56B4E9"), labels = c("Female", "Male")) +
  theme_minimal(base_size = 12) + labs(title = "Sex by Treatment", x = "Treatment", y = "Proportion", fill = "Sex")
rplot(p2)
p3 <- ggplot(adsl, aes(x = TRT01P, y = BMI, fill = TRT01P)) +
  geom_boxplot(alpha = 0.7) + scale_fill_manual(values = c("#0072B2", "#E69F00")) +
  theme_minimal(base_size = 12) + theme(legend.position = "none") +
  labs(title = "Baseline BMI by Treatment", x = "Treatment", y = "BMI (kg/m2)")
rplot(p3)
endsubmit;
run;

/* ---- 2. Kaplan-Meier from ADTTE (survival + ggplot2) ------------ */
proc r;
submit;
library(survival)
library(ggplot2)
adtte  <- sd2df("work.adtte")
km_fit <- survfit(Surv(AVAL, CNSR == 0) ~ TRT01P, data = adtte)   # ADaM: CNSR = 0 is the event
km_df  <- data.frame(time = km_fit$time, surv = km_fit$surv, upper = km_fit$upper,
                     lower = km_fit$lower, strata = rep(names(km_fit$strata), km_fit$strata))
km_df$Treatment <- gsub("TRT01P=", "", km_df$strata)
lr   <- survdiff(Surv(AVAL, CNSR == 0) ~ TRT01P, data = adtte)
pval <- pchisq(lr$chisq, df = length(lr$n) - 1, lower.tail = FALSE)
p <- ggplot(km_df, aes(time, surv, color = Treatment, fill = Treatment)) +
  geom_step(linewidth = 1.1) +
  geom_ribbon(aes(ymin = lower, ymax = upper), alpha = 0.15, color = NA) +
  annotate("text", x = max(km_df$time) * 0.6, y = 0.95,
           label = paste0("Log-rank p = ", format.pval(pval, digits = 3)), hjust = 0) +
  scale_y_continuous(limits = c(0, 1), labels = scales::percent_format()) +
  theme_minimal(base_size = 12) +
  labs(title = "Kaplan-Meier: Overall Survival", x = "Time (Days)", y = "Survival Probability")
rplot(p)

tab <- summary(km_fit)$table
df2sd(data.frame(TREATMENT = gsub("TRT01P=", "", rownames(tab)),
                 MEDIANOS = as.numeric(tab[, "median"]),
                 LCL95 = as.numeric(tab[, "0.95LCL"]), UCL95 = as.numeric(tab[, "0.95UCL"]),
                 row.names = NULL), "work.km_median")
s <- summary(km_fit, times = seq(0, 500, 100), extend = TRUE)
df2sd(data.frame(TREATMENT = gsub("TRT01P=", "", as.character(s$strata)),
                 TIME = s$time, NRISK = s$n.risk), "work.km_atrisk")
symput("r_logrank_p", format(round(pval, 4), nsmall = 4))
endsubmit;
run;
%put NOTE: Log-rank p (R) = &r_logrank_p;
proc print data=work.km_median noobs; title "Median OS by treatment (R)"; run;
proc print data=work.km_atrisk noobs; title "Number at risk (R)"; run;

/* ---- 3. The SAS reference - validated output for submissions ---- */
proc lifetest data=work.adtte plots=survival(atrisk=0 to 500 by 100);
  time AVAL * CNSR(1);
  strata TRT01P;
  ods output Quartiles=work.sas_km_quartiles;
  title "PROC LIFETEST - Overall Survival";
run;
title;
```
