# Practice R2 — ggplot2 and Kaplan-Meier

| Topic | Duration | Starter program | After |
|---|---|---|---|
| T7 | 15 min | `r/R2_graphics_practice.sas` | DR2 |

**Goal:** Build clinical graphics with ggplot2 and survival and compare with PROC LIFETEST.

Levels: 🟢 Starter · 🟡 Core · 🔴 Stretch (optional / take-home). Try first, then open the solution.

## Tasks
### 🟢 Starter — R2.1 Colours
In DR2 plot 1 use `scale_fill_manual(values = c("#CC0000", "#999999"))`.

### 🟡 Core — R2.2 Race distribution
Horizontal bar chart of RACE sorted by frequency.

<details><summary>Solution</summary>

```r
library(ggplot2); library(forcats)
adsl <- sd2df("work.adsl")
rplot(ggplot(adsl, aes(y = fct_infreq(RACE))) + geom_bar(fill = "#0072B2") +
        theme_minimal() + labs(title = "Race (all subjects)", y = "Race", x = "Count"))
```

</details>

### 🟡 Core — R2.3 KM for DrugA with the median
Dashed vertical line at the median and a label.

<details><summary>Solution</summary>

```r
library(survival); library(ggplot2)
sub <- subset(sd2df("work.adtte"), TRT01P == "DrugA")
fit <- survfit(Surv(AVAL, CNSR == 0) ~ 1, data = sub)
med <- unname(summary(fit)$table["median"])
km  <- data.frame(time = fit$time, surv = fit$surv, lower = fit$lower, upper = fit$upper)
rplot(ggplot(km, aes(time, surv)) + geom_step(color = "#0072B2", linewidth = 1.2) +
        geom_ribbon(aes(ymin = lower, ymax = upper), fill = "#0072B2", alpha = 0.15) +
        geom_vline(xintercept = med, linetype = "dashed") +
        annotate("text", x = med + 15, y = 0.55, label = paste("Median OS =", med, "days"), hjust = 0) +
        theme_minimal() + labs(title = "KM: Overall Survival - DrugA", x = "Days", y = "Survival"))
```

</details>

### 🔴 Stretch — R2.4 Compare medians
R vs PROC LIFETEST.

<details><summary>Solution</summary>

```sas
proc print data=work.km_median noobs; title "R"; run;
proc print data=work.sas_km_quartiles noobs; where Percent = 50; title "PROC LIFETEST"; run;
```

</details>

## Hints
- Use rplot(), not png()
- In ADaM, CNSR = 0 is the event

## Starter program
```sas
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
```
