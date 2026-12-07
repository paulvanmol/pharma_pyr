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
