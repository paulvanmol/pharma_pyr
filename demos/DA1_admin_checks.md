# Demo DA1 — Administrator checks from a SAS session

| Topic | Duration | Program | Source |
|---|---|---|---|
| T10 · Session B | 5 min | `admin/DA1_admin_checks.sas` | new |

> Instructor demo. Participants watch; they practise in the next block.

## Purpose
Show which interpreters and settings a session uses, as a bridge to the administrator configuration.

## Preparation
- Have `admin/ADMIN_GUIDE.md` open

## Script
1. **Environment variables** — PROC_PYPATH, PROC_RPATH, R_HOME, SAS_EXTLANG_SETTINGS.
2. **Lockdown** — `lockdown list;`
3. **Interpreters** — Python and R versions and library paths.

## Expected results
- Paths to the sas-pyconfig Python and R

## Talking points
- Install → visible → allowed → who
- Optional: D2 (renv) and D3 (PROC GATEWAY)

## If something goes wrong
- Variables not set: the compute context may set them differently — ask the admin

## Program
```sas
/*====================================================================
  DEMO DA1 - What an administrator (and a user) can check     (5 min)
====================================================================*/
%macro showenv(v);
  %if %sysfunc(sysexist(&v)) %then %do; %put NOTE: &v = %sysget(&v); %end;
  %else %put NOTE: &v is not set in this session;
%mend showenv;
%showenv(PROC_PYPATH)
%showenv(PROC_RPATH)
%showenv(R_HOME)
%showenv(LD_LIBRARY_PATH)
%showenv(SAS_EXTLANG_SETTINGS)

lockdown list;                     /* allowed paths and access methods */

proc python;
submit;
import sys
print("Python interpreter:", sys.executable, "| version", sys.version.split()[0])
endsubmit;
run;

proc r;
submit;
cat("R:", R.version.string, "| R_HOME:", Sys.getenv("R_HOME"), "\n")
cat("Libraries:", paste(.libPaths(), collapse = " | "), "\n")
endsubmit;
run;
```
