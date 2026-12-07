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
