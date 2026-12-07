/*====================================================================
  00_config.sas - workshop settings (edit once per customer / lab)
  Every program includes this file if WSROOT is not yet defined.
====================================================================*/
%global wsroot customer sponsor search_term drug use_api venv_root;

%let wsroot      = /mnt/viya-share/data/pharma_pyr;   /* where the package lives        */
%let customer    = Servier;            /* shown in titles only           */
%let sponsor     = Servier;                           /* ClinicalTrials.gov sponsor, e.g. Servier - blank = all sponsors */
%let search_term = GLP-1;                      /* therapeutic-area term, e.g. oncology, diabetes, obesity */
%let drug        = metformin;                  /* openFDA product for the adverse-event practice */
%let use_api     = 1;                          /* 0 = no internet: use the synthetic openFDA sample */
%let venv_root   = &wsroot/venvs;        /* persistent location for Python virtual environments */

%put NOTE: Workshop root=&wsroot  customer=&customer  sponsor=&sponsor  term=&search_term;
%put NOTE: &=venv_root;
