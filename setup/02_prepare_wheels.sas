/*====================================================================
  02_prepare_wheels.sas  (INSTRUCTOR / ADMIN, before class)
  Downloads wheel (.whl) files into &wsroot/wheels so participants can
  install packages from a LOCAL folder with the custom step
  "Python - Create a Virtual Environment" (option: install local
  Python packages). Needs internet access at preparation time only.
  On an air-gapped server: run the same pip download on a connected
  machine with the same Python version and copy the folder across.
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;
%let wheel_pkgs = tabulate pyreadstat;

proc python;
submit;
import sys, subprocess, os
dest = os.path.join(SAS.symget("wsroot"), "wheels")
os.makedirs(dest, exist_ok=True)
pkgs = SAS.symget("wheel_pkgs").split()
print("Python", sys.version.split()[0], "- downloading", pkgs, "to", dest)
subprocess.run([sys.executable, "-m", "pip", "download", "--only-binary=:all:", "-d", dest, *pkgs], check=True)
for f in sorted(os.listdir(dest)):
    print("  ", f)
endsubmit;
run;
