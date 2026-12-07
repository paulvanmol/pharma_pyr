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
