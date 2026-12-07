/*====================================================================
  DEMO DP3 - Python graphics and external Python scripts      (10-15 min)
  From opensource-integration Sections 3a (matplotlib) and 6 (INFILE=).
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%if not %sysfunc(exist(work.adsl)) %then %do; %include "&wsroot/setup/01_create_adam.sas"; %end;

/* ---- 1. matplotlib in the SAS Results -------------------------- */
proc python;
submit;
import matplotlib
matplotlib.use('Agg')          # headless compute server - set BEFORE pyplot
import matplotlib.pyplot as plt

adsl = SAS.sd2df("work.adsl")
fig, axes = plt.subplots(1, 2, figsize=(10, 4))
fig.suptitle("Baseline Demographics", fontsize=13, fontweight='bold')
for trt, grp in adsl.groupby("TRT01P"):
    axes[0].hist(grp["AGE"], bins=7, alpha=0.6, label=trt)
axes[0].set_xlabel("Age (years)"); axes[0].set_ylabel("Count")
axes[0].set_title("Age Distribution"); axes[0].legend()

groups = [grp["BMI"].values for _, grp in adsl.groupby("TRT01P")]
labels = list(adsl.groupby("TRT01P").groups.keys())
axes[1].boxplot(groups, patch_artist=True)
axes[1].set_xticks(range(1, len(labels) + 1))
axes[1].set_xticklabels(labels)            # labels= was removed in matplotlib 3.9
axes[1].set_title("Baseline BMI")
plt.tight_layout()
SAS.show(fig)                              # or: SAS.pyplot(plt)
endsubmit;
run;

proc sgplot data=work.adsl;                /* SAS equivalent for TLF production */
  vbox BMI / category=TRT01P;
  title "PROC SGPLOT - Baseline BMI";
run;
title;

/* ---- 2. External Python script with INFILE= -------------------- */
filename helpers "&wsroot/python/helpers.py";
proc python infile=helpers;        /* script loaded first, then the SUBMIT block runs */
submit;
heart = std_columns(SAS.sd2df("sashelp.heart"), "upper")
heart["BMI"] = 703 * heart["WEIGHT"] / heart["HEIGHT"] ** 2
heart = make_indicator(heart, ["BMI"], [30])
SAS.df2sd(heart, "work.heart_py")
print(heart["BMI_IND"].value_counts(dropna=False))
endsubmit;
run;

/* ---- 3. Same script stored in SAS Content (adjust the folder) ---
filename pyScript filesrvc folderPath='/Users/&sysuserid/My Folder' filename='helpers.py';
proc python infile=pyScript; run;
*/
