# Customising the workshop for a pharma customer

The material is customer-neutral. Before each delivery:

1. **setup/00_config.sas** — set `customer` (titles), `sponsor` (ClinicalTrials.gov sponsor name, e.g. the
   customer's company — leave blank for all sponsors), `search_term` (the customer's therapeutic area,
   e.g. `GLP-1`, `obesity`, `oncology`, `cardiovascular`), `drug` (openFDA product) and `use_api`.
2. **Slides** — replace the customer placeholder on the title slide; keep the rest generic.
3. **Opening polls** — add one or two customer-specific options (their systems: CTMS, PV, EDC, data lake).
4. **Lab** — confirm the virtual lab image (e.g. PGAI62 with VYOV61 on SAS Viya Stable 2026.09), internet
   access for the APIs, and whether `PROC_PYPATH` may be changed (DP4/DP5/P5).
5. **Custom steps** — upload the three Python environment steps to a shared SAS Content folder, or plan
   time for participants to upload them (P5). Run `setup/02_prepare_wheels.sas` if you show local wheels.
6. **Optional demos** — D2 (renv) and D3 (PROC GATEWAY) only if the lab supports them.
