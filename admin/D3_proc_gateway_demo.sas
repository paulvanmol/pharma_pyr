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
