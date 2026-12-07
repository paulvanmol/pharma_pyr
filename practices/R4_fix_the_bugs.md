# Practice R4 — Fix the bugs — PROC R

| Topic | Duration | Starter program | After |
|---|---|---|---|
| T11 | 10 min | `r/R4_fix_the_bugs.sas` | T11 theory |

**Goal:** Recognise the most common PROC R errors from the log. (Choose P4 or R4 in topic 11.)

Levels: 🟢 Starter · 🟡 Core · 🔴 Stretch (optional / take-home). Try first, then open the solution.

## Tasks
### 🟡 Core — Run, read, fix
Each step contains one mistake.

<details><summary>Solution</summary>

1. SASHELP columns are mixed case: `heart$Cholesterol`, or `names(heart) <- toupper(names(heart))`.
2. `png()` needs X11 on a headless server: `png(..., type = "cairo")`, or use `rplot()`.
3. `PROC R RESTART` removed `bmi_class()`: define or `source()` it again after the restart.
4. survminer is not on the standard image: base `survival` + ggplot2, or `requireNamespace()` with a fallback.
5. `show()` displays a limited number of rows: `show(ip, count = nrow(ip))`, or `df2sd()` + PROC PRINT.

</details>

## Hints
- R errors appear in the SAS log as `ERROR: [R] …`

## Starter program
```sas
/*====================================================================
  PRACTICE R4 - Fix the bugs (PROC R pitfalls)               (10 min)
  Each step contains ONE typical mistake. Run, read the log, fix.
  Answers: practices/R4_fix_the_bugs.md and docs/PITFALLS.md
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%if not %sysfunc(exist(work.adsl)) %then %do; %include "&wsroot/setup/01_create_adam.sas"; %end;

/* Bug 1 */
proc r;
submit;
heart <- sd2df("sashelp.heart")
cat(mean(heart$CHOLESTEROL, na.rm = TRUE), "\n")
endsubmit;
run;

/* Bug 2 */
proc r;
submit;
png("/tmp/age.png", width = 800, height = 600)
hist(sd2df("work.adsl")$AGE)
dev.off()
endsubmit;
run;

/* Bug 3 */
proc r;
submit;
bmi_class <- function(x) ifelse(x < 25, "Normal", ifelse(x < 30, "Overweight", "Obese"))
endsubmit;
run;
proc r restart;
submit;
adsl <- sd2df("work.adsl")
adsl$BMICAT <- bmi_class(adsl$BMI)
endsubmit;
run;

/* Bug 4 */
proc r;
submit;
library(survminer)
endsubmit;
run;

/* Bug 5 */
proc r;
submit;
ip <- as.data.frame(installed.packages()[, c("Package", "Version")])
show(ip, title = "All installed packages")     # why do I only see a few rows?
endsubmit;
run;
```
