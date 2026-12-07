# Demo DR1 — PROC R fundamentals and callbacks

| Topic | Duration | Program | Source |
|---|---|---|---|
| T6 · Session B | 10–15 min | `r/DR1_r_callbacks_demo.sas` | opensource-integration Sections 0b + 2b + 2c |

> Instructor demo. Participants watch; they practise in the next block.

## Purpose
Show the same bridge as in Session A, now in R without the SAS. prefix, and compare the result with Python.

## Preparation
- Rerun DP1 block 2 if you want the PROC COMPARE step to run

## Script
1. **Environment check** — Full package list via df2sd + PROC PRINT (show() displays only a few rows).
2. **Round-trip in dplyr** — symget → sd2df → summarise → df2sd → symput → show.
3. **Cross-check** — PROC COMPARE Python vs R result — dual programming in miniature.
4. **Case** — Standardise SASHELP column names with toupper().

## Expected results
- R version in the log
- R summary identical to the Python summary

## Talking points
- PROC R since SAS Viya 2026.03; R editor since 2026.04
- RESTART clears objects and functions

## If something goes wrong
- `there is no package called dplyr`: check 00_env_check / admin

## Program
```sas
/*====================================================================
  DEMO DR1 - PROC R fundamentals and callbacks                (10-15 min)
  From opensource-integration Sections 0b, 2b and 2c.
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%if not %sysfunc(exist(work.adsl)) %then %do; %include "&wsroot/setup/01_create_adam.sas"; %end;

/* ---- 1. Environment check ------------------------------------- */
proc r restart;
submit;
cat("R version:", R.version.string, "\n")
ip <- as.data.frame(installed.packages()[, c("Package", "Version")])
ip <- ip[order(ip$Package), ]
cat(sprintf("Installed R packages: %d\n", nrow(ip)))
df2sd(ip, "work.r_packages")       # full list -> SAS (show() would display a few rows)
endsubmit;
run;
proc print data=work.r_packages noobs; title "Installed R packages"; run;
title;

/* ---- 2. Callback round-trip - no SAS. prefix in R --------------- */
%let trt_filter = DrugA;
proc r;
submit;
library(dplyr)
trt  <- symget("trt_filter")
adsl <- sd2df("work.adsl")
stats <- adsl %>% filter(TRT01P == trt) %>%
  summarise(TRT01P = first(TRT01P), N = n(),
            MeanAge = round(mean(AGE, na.rm = TRUE), 1),
            SDAge   = round(sd(AGE, na.rm = TRUE), 1),
            MeanBMI = round(mean(BMI, na.rm = TRUE), 1))
df2sd(as.data.frame(stats), "work.r_demo_stats")
symput("r_n_subjects", as.character(stats$N))
show(stats, title = paste("R summary -", trt))
endsubmit;
run;
%put NOTE: R found &r_n_subjects subjects in treatment &trt_filter;
proc contents data=work.r_demo_stats varnum; run;

/* ---- 3. Same numbers as Python? -------------------------------- */
%macro cmp;
  %if %sysfunc(exist(work.py_demo_stats)) %then %do;
    proc compare data=work.py_demo_stats compare=work.r_demo_stats criterion=1e-8;
      title "Python vs R summary";
    run;
    title;
  %end;
  %else %put NOTE: Run DEMO DP1 block 2 first to compare with the Python result.;
%mend;
%cmp

/* ---- 4. Case sensitivity: SASHELP uses mixed case -------------- */
proc r;
submit;
heart <- sd2df("sashelp.heart")
cat("As stored:", head(names(heart), 6), "\n")
names(heart) <- toupper(names(heart))          # CDISC convention: UPPERCASE
cat("Standardised:", head(names(heart), 6), "\n")
endsubmit;
run;
```
