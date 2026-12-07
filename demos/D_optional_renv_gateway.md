# Optional demos — D2 renv and D3 PROC GATEWAY

## D2 — Reproducible R environment with renv (`r/D2_renv_demo.sas`)
| Topic | Duration | Needs |
|---|---|---|
| T10 · Session B | 5–10 min | Posit Package Manager or an internal CRAN mirror; run step 1 the day before |

1. Step 1 creates a project library in `$HOME/r_workspace/PROJECT`, installs packages and writes `renv.lock`.
   If renv is not in the shared library, `r_env.R` installs it into a personal library first.
2. Step 2 shows the rule: every PROC R block starts with `source(r_env.R)` + `load_env()` — also after RESTART.

```sas
/*====================================================================
  DEMO D2 (optional) - reproducible R environment with renv,
  independent of the administrator's shared R library.
  Needs Posit Package Manager or an internal mirror
  (options set=R_PPM_URL="https://<mirror>/cran/latest";).
  Run step 1 the day before class - arrow builds slowly from source.
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%let r_scripts  = &wsroot/r/scripts/r_env.R;
%let r_env_path = %sysget(HOME)/r_workspace/PROJECT;
%let r_packages = haven arrow dplyr ggplot2;

proc r restart;
submit;
source(symget("r_scripts"))
p <- symget("r_env_path")
create_r_env(p)
install_and_lock(p, strsplit(symget("r_packages"), " +")[[1]])
r_env_status()
endsubmit;
run;

proc r restart;            /* every later block: source() + load_env() first */
submit;
source(symget("r_scripts"))
load_env(symget("r_env_path"))
r_env_status()
endsubmit;
run;
```

## D3 — PROC GATEWAY (`admin/D3_proc_gateway_demo.sas`)
| Topic | Duration | Needs |
|---|---|---|
| T10 · Session B | 5 min | extlang.xml in place (see `admin/extlang_lab.xml`), pandas + pyarrow in the CAS Python |

Only run it if CAS Gateway is enabled in the lab. Without extlang.xml you get
*"not authorized to execute programs written in external languages"* — a useful talking point about central governance.

```sas
/*====================================================================
  DEMO D3 (optional) - PROC GATEWAY
  Python / R code runs in a session inside the CAS pod (CAS Gateway action set).
  Requires extlang.xml at the path in SAS_EXTLANG_SETTINGS (see extlang_lab.xml),
  Python: pandas + pyarrow >= 8;  R: arrow >= 8, jsonlite, logger.
  Without extlang.xml: "User ... is not authorized to execute programs written
  in external languages because the administrator disabled this functionality."
====================================================================*/
cas mysess;
proc gateway lang=python;
  args key="drug" strvalue="metformin";      /* STRVALUE=, not STRVAL= */
  submit;
import sys
print("Running inside CAS - Python", sys.version)
print("Argument received:", args["drug"])
  endsubmit;
run;
cas mysess terminate;
```
