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
