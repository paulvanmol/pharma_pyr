/*====================================================================
  PRACTICE P2 - REST APIs and JSON                           (15 min)
  Instructions and solutions: practices/P2_rest_api.md
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;

/* P2.1 (starter) - change search_term (e.g. obesity, oncology) and rerun DEMO DP2 */
%let search_term = obesity;

/* P2.2 (core) - parameterise the study status: use SAS.symget("status") in DP2 */
%let status = RECRUITING;     /* COMPLETED | RECRUITING */

/* P2.3 (core) - openFDA adverse events flattened with json_normalize.
   use_api=0 reads the SYNTHETIC offline sample (not real safety data). */
filename helpers "&wsroot/python/helpers.py";
proc python infile=helpers;
submit;
drug    = SAS.symget("drug")
use_api = SAS.symget("use_api") == "1"
sample  = SAS.symget("wsroot") + "/data/openfda_sample_metformin.json"
payload = load_openfda(drug, sample, use_api=use_api, limit=100)
print("Top-level keys:", list(payload.keys()))
reactions = reactions_frame(payload)
print(reactions.head())
SAS.df2sd(reactions, "work.fda_reactions")
endsubmit;
run;

proc freq data=work.fda_reactions order=freq;
  tables PT / maxlevels=10 nocum;
  title "Most frequently reported preferred terms - &drug";
run;
title;

/* P2.4 (stretch) - primary outcome measures of each study into WORK.CT_OUTCOMES */
