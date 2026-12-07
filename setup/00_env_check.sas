/*====================================================================
  00_env_check.sas - run at the start of each half-day
  Python and R runtimes, required packages and workshop files.
====================================================================*/
%if not %symexist(wsroot) %then %do; 
%include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; 
%end;

proc python;
submit;
import sys, importlib
print("Python:", sys.version)
print("Interpreter:", sys.executable)
for pkg in ["pandas", "numpy", "matplotlib", "requests", "pyarrow", "sklearn"]:
    try:
        m = importlib.import_module(pkg)
        print(f"{pkg:12s} OK       {getattr(m, '__version__', 'n/a')}")
    except ImportError:
        print(f"{pkg:12s} MISSING")
endsubmit;
run;

proc r;
submit;
cat("R:", R.version.string, "\n")
pk <- c("dplyr", "ggplot2", "survival", "nlme", "haven", "arrow", "scales", "forcats", "renv", "mmrm", "survminer")
show(data.frame(package = pk, installed = pk %in% rownames(installed.packages())),
     title = "R packages (renv, mmrm, survminer are optional)", count = length(pk))
endsubmit;
run;

%macro chk(f);
  %if %sysfunc(fileexist(&wsroot/&f)) %then %do; %put NOTE: found &f; %end;
  %else %put WARNING: missing &wsroot/&f;
%mend;
%chk(setup/01_create_adam.sas)
%chk(python/helpers.py)
%chk(r/scripts/r_env.R)
%chk(r/scripts/adsl_km_analysis.R)
%chk(data/openfda_sample_metformin.json)
