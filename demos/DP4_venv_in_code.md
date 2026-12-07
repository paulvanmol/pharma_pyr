# Demo DP4 — Project virtual environment in code

| Topic | Duration | Program | Source |
|---|---|---|---|
| T5 · Session A | 5 min | `python/DP4_venv_code_demo.sas` | Notilyze "Getting Started with Python in SAS Viya" |

> Instructor demo. Participants watch; they practise in the next block.

## Purpose
Show what happens under the hood: create a venv, point PROC_PYPATH to it, RESTART, install and freeze, then switch back.

## Preparation
- Confirm that PROC_PYPATH may be changed in the compute context and that PyPI or a mirror is reachable
- Run once before class so the venv exists (the program is rerunnable)

## Script
1. **Save and create** — Save the original PROC_PYPATH, create the venv with the default interpreter.
2. **Switch** — Set PROC_PYPATH and RESTART — `sys.executable` changes.
3. **Install and freeze** — `pip install -r` then `pip freeze` back into requirements.txt.
4. **Switch back** — Restore PROC_PYPATH and RESTART.

## Expected results
- Interpreter path changes to the venv and back
- requirements.txt with pinned versions

## Talking points
- This is exactly what the point-and-click steps in DP5 do for you

## If something goes wrong
- Interpreter unchanged: RESTART missing
- pip cannot reach PyPI: use local wheels (DP5) or an internal mirror

## Program
```sas
/*====================================================================
  DEMO DP4 - Project virtual environment IN CODE              (5-10 min)
  Code pattern from Notilyze "Getting Started with Python in SAS Viya".
  The point-and-click alternative is DEMO DP5 (demos/DP5_venv_point_and_click.md).
  Needs: PROC_PYPATH may be changed in the compute context, and access
  to PyPI or an internal mirror. Dry-run in the lab first.
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%let env_name = projectx;
%let req      = &venv_root/&env_name-requirements.txt;

/* 0. Save the current (default) interpreter setting */
%macro save_pypath;
  %global orig_pypath;
  %if %sysfunc(sysexist(PROC_PYPATH)) %then %do; %let orig_pypath=%sysget(PROC_PYPATH); %end;
  %else %let orig_pypath=;
  %put NOTE: Original PROC_PYPATH=&orig_pypath;
%mend save_pypath;
%save_pypath

/* 1. Create the venv once with the default interpreter (rerunnable) */
proc python;
submit;
import sys, subprocess, os
print("Default interpreter:", sys.executable)
venv = os.path.join(SAS.symget("venv_root"), SAS.symget("env_name"))
if os.path.exists(os.path.join(venv, "bin", "python3")):
    print("Venv already exists - left unchanged:", venv)
else:
    subprocess.run([sys.executable, "-m", "venv", venv], check=True)
    print("Created", venv)
req = SAS.symget("req")
if not os.path.exists(req):
    with open(req, "w") as f:
        f.write("pandas\nrequests\n")
endsubmit;
run;

/* 2. Switch to the venv - RESTART loads the new interpreter */
options set=PROC_PYPATH="&venv_root/&env_name/bin/python3";
proc python restart;
submit;
import sys, subprocess
print("Interpreter now:", sys.executable)
req = SAS.symget("req")
subprocess.check_call([sys.executable, "-m", "pip", "install", "-r", req])
with open(req, "w") as f:                      # snapshot exact versions
    subprocess.call([sys.executable, "-m", "pip", "freeze"], stdout=f)
print(open(req).read())
endsubmit;
run;

/* 3. Switch back: restore the saved value or the usual sas-pyconfig default */
%let default_pypath=/opt/sas/viya/home/sas-pyconfig/default_py/bin/python3;
%macro reset_pypath;
  %if %superq(orig_pypath) ne %then %do; options set=PROC_PYPATH="&orig_pypath"; %end;
  %else %do; options set=PROC_PYPATH="&default_pypath"; %end;
%mend reset_pypath;
%reset_pypath

proc python restart;
submit;
import sys
print("Back on the default interpreter:", sys.executable)
endsubmit;
run;
```
