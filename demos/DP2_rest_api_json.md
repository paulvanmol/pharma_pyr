# Demo DP2 — REST API and JSON with PROC PYTHON

| Topic | Duration | Program | Source |
|---|---|---|---|
| T3 · Session A | 10–15 min | `python/DP2_rest_api_demo.sas` | opensource-integration Section 7 |

> Instructor demo. Participants watch; they practise in the next block.

## Purpose
Call the public ClinicalTrials.gov v2 API with parameters from SAS, walk the nested JSON and return a tidy SAS table.

## Preparation
- Test outbound HTTPS to clinicaltrials.gov from the lab
- Set `sponsor` and `search_term` in `setup/00_config.sas` for the customer (or leave sponsor blank)

## Script
1. **Run with the configured parameters** — Show the HTTP status in the log and the table in Results.
2. **Walk the JSON** — Explain `protocolSection` → modules → fields; one dict per study becomes one row.
3. **Change the parameter live** — Set `%let sponsor = <customer>;` or another term and rerun — same code, different data.
4. **Failure path** — Explain `raise_for_status()` and the `except` branch: failures are visible in the SAS log.

## Expected results
- `HTTP status: 200`
- WORK.CT_TRIALS with NCTID, TITLE, SPONSOR, dates and enrollment

## Talking points
- Native SAS can do this too (PROC HTTP + JSON engine) — Python is shorter for nested JSON
- Internal APIs (CTMS, PV, EDC): tokens from environment variables or protected files, never in code

## If something goes wrong
- No internet: show the code, then use practice P2.3 with `use_api=0` (synthetic openFDA sample)
- HTTP 429: rate limit — wait and retry

## Program
```sas
/*====================================================================
  DEMO DP2 - REST API and JSON with PROC PYTHON               (10-15 min)
  From opensource-integration Section 7: ClinicalTrials.gov v2 API.
  Sponsor and search term come from setup/00_config.sas - change them
  live (e.g. blank -> Servier) to show that parameters come from SAS.
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;

proc python;
submit;
import requests
import pandas as pd

sponsor     = SAS.symget("sponsor").strip()
search_term = SAS.symget("search_term").strip()
print(f"Querying ClinicalTrials.gov - sponsor: {sponsor or '(all)'}, term: {search_term}")

params = {"query.term": search_term, "filter.overallStatus": "COMPLETED", "pageSize": 10,
          "fields": "NCTId,BriefTitle,LeadSponsorName,StartDate,CompletionDate,EnrollmentCount"}
if sponsor:
    params["query.spons"] = sponsor
try:
    resp = requests.get("https://clinicaltrials.gov/api/v2/studies", params=params, timeout=15)
    print("HTTP status:", resp.status_code)
    resp.raise_for_status()
    rows = []
    for s in resp.json().get("studies", []):          # walk the nested JSON
        pm = s.get("protocolSection", {})
        rows.append({
            "NCTID":      pm.get("identificationModule", {}).get("nctId", ""),
            "TITLE":      pm.get("identificationModule", {}).get("briefTitle", ""),
            "SPONSOR":    pm.get("sponsorCollaboratorsModule", {}).get("leadSponsor", {}).get("name", ""),
            "STARTDATE":  pm.get("statusModule", {}).get("startDateStruct", {}).get("date", ""),
            "ENDDATE":    pm.get("statusModule", {}).get("completionDateStruct", {}).get("date", ""),
            "ENROLLMENT": pm.get("designModule", {}).get("enrollmentInfo", {}).get("count")})
    df = pd.DataFrame(rows)
    SAS.symput("api_n_trials", str(len(df)))
    SAS.df2sd(df, "work.ct_trials")
    SAS.show(df)
except requests.exceptions.RequestException as e:
    print("NOTE: API not reachable -", e)
    SAS.symput("api_n_trials", "0")
endsubmit;
run;

%put NOTE: Retrieved &api_n_trials completed trials (sponsor=&sponsor, term=&search_term);
%if &api_n_trials > 0 %then %do;
  proc print data=work.ct_trials noobs;
    title "ClinicalTrials.gov - completed trials (term: &search_term)";
  run;
  title;
%end;

/* Talking point - authenticated internal APIs (CTMS, PV, EDC):
   token = os.environ["API_TOKEN"]          # provisioned, never hard-coded
   requests.get(url, headers={"Authorization": f"Bearer {token}"}, timeout=20) */
```
