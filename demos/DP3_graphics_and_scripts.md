# Demo DP3 — Python graphics and external Python scripts

| Topic | Duration | Program | Source |
|---|---|---|---|
| T4 · Session A | 10–15 min | `python/DP3_graphics_scripts_demo.sas` | opensource-integration Sections 3a + 6 |

> Instructor demo. Participants watch; they practise in the next block.

## Purpose
Render matplotlib figures in the SAS Results and reuse Python code from a .py file with INFILE=.

## Preparation
- WORK.ADSL exists
- `python/helpers.py` is in the package

## Script
1. **matplotlib panel** — Run block 1. Stress `matplotlib.use("Agg")` before importing pyplot.
2. **SAS equivalent** — Run the PROC SGPLOT step: regulated outputs stay in ODS.
3. **INFILE=** — Run block 2: helpers.py is loaded first, then the SUBMIT block uses `std_columns` and `make_indicator`.
4. **SAS Content** — Show the commented filesrvc variant for shared scripts.

## Expected results
- Two-panel figure in Results
- SGPLOT box plot
- Value counts of BMI_IND including missing

## Talking points
- `labels=` was removed from `boxplot()` in matplotlib 3.9
- make_indicator keeps missing BMI missing (the published version coded it as 0)

## If something goes wrong
- Backend/display error: Agg not set before pyplot import
- Function not found after RESTART: reload with INFILE=

## Program
```sas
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
```

### helpers.py
```python
"""
helpers.py - reusable functions for the PROC PYTHON workshop.
Load with:  filename helpers "&wsroot/python/helpers.py";  proc python infile=helpers; ...
Inside PROC PYTHON the callback object is available as the global name SAS.
import_data / make_indicator are adapted from Lafler & Bravo (MWSUG 2024 / PharmaSUG 2026),
fixed: no stray 'self' argument, the function returns the DataFrame, missing stays missing.
"""
import json
import numpy as np
import pandas as pd


def std_columns(df, case="upper"):
    """Standardise column names: 'upper' (CDISC convention) or 'lower'."""
    df = df.copy()
    df.columns = df.columns.str.upper() if case == "upper" else df.columns.str.lower()
    return df


def import_data(file_name, export_name, delim=",", libname="work"):
    """Read a delimited file into pandas and write it to a SAS data set."""
    try:
        df = pd.read_csv(file_name, delimiter=delim, header="infer")
    except Exception as exc:
        raise RuntimeError(f"There was an issue importing {file_name}: {exc}")
    SAS.df2sd(df, f"{libname}.{export_name}")
    return df


def make_indicator(df, columns, thresholds):
    """Add <col>_IND: 1 if value > threshold, 0 if not, missing if value is missing."""
    if len(columns) != len(thresholds):
        raise ValueError("columns and thresholds must have the same length")
    out = df.copy()
    for col, thr in zip(columns, thresholds):
        if col not in out.columns:
            raise ValueError(f"{col} not found in DataFrame")
        out[f"{col}_IND"] = np.where(out[col].isna(), np.nan, (out[col] > thr).astype(float))
    return out


def load_openfda(drug, sample_path, use_api=True, limit=100):
    """Return the openFDA drug/event JSON payload; fall back to a local (synthetic) sample."""
    payload = None
    if use_api:
        try:
            import requests
            url = "https://api.fda.gov/drug/event.json"
            params = {"search": f'patient.drug.medicinalproduct:"{drug}"', "limit": limit}
            resp = requests.get(url, params=params, timeout=20)
            SAS.logMessage(f"openFDA HTTP status: {resp.status_code}")
            resp.raise_for_status()
            payload = resp.json()
        except Exception as exc:
            SAS.logMessage(f"API call failed ({exc}) - using local sample file", "WARNING")
    if payload is None:
        with open(sample_path, encoding="utf-8") as f:
            payload = json.load(f)
    return payload


def reactions_frame(payload):
    """Flatten nested openFDA reports to one row per reported reaction (UPPERCASE columns)."""
    df = pd.json_normalize(payload["results"], record_path=["patient", "reaction"],
                           meta=["safetyreportid", "receivedate", "serious"], errors="ignore")
    df = df.rename(columns={"reactionmeddrapt": "PT", "reactionoutcome": "OUTCOME",
                            "safetyreportid": "SAFETYREPORTID", "receivedate": "RECEIVEDATE",
                            "serious": "SERIOUS"})
    df["RECEIVEDATE"] = pd.to_datetime(df["RECEIVEDATE"], format="%Y%m%d", errors="coerce")
    keep = [c for c in ["SAFETYREPORTID", "RECEIVEDATE", "SERIOUS", "PT", "OUTCOME"] if c in df.columns]
    return df[keep]
```
