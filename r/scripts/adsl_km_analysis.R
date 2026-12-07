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
