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
