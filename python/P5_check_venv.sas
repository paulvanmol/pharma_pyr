/*====================================================================
  PRACTICE P5 - Point-and-click virtual environment: verification (15 min)
  The practice itself is done in a SAS Studio FLOW with custom steps -
  see practices/P5_venv_point_and_click.md. Run this program afterwards
  to confirm what the SAS session is using now.
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;

%macro showpypath;
  %if %sysfunc(sysexist(PROC_PYPATH)) %then %do; %put NOTE: PROC_PYPATH=%sysget(PROC_PYPATH); %end;
  %else %put NOTE: PROC_PYPATH is not set in this session;
%mend;
%showpypath

proc python;
submit;
import sys, os
print("Interpreter:", sys.executable)
print("Virtual env:", sys.prefix != getattr(sys, "base_prefix", sys.prefix))
root = SAS.symget("venv_root")
if os.path.isdir(root):
    print("Environments in", root, ":", sorted(os.listdir(root)))
endsubmit;
run;
