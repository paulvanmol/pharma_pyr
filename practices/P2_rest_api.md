# Practice P2 — REST APIs and JSON

| Topic | Duration | Starter program | After |
|---|---|---|---|
| T3 | 15 min | `python/P2_rest_api_practice.sas` | DP2 |

**Goal:** Call web APIs with parameters from SAS and turn nested JSON into SAS tables.

Levels: 🟢 Starter · 🟡 Core · 🔴 Stretch (optional / take-home). Try first, then open the solution.

## Tasks
### 🟢 Starter — P2.1 Another therapeutic area
Set `search_term` to another area (obesity, oncology …) and rerun DP2.

### 🟡 Core — P2.2 Parameterise the status
Replace the hard-coded `"COMPLETED"` in DP2 with `SAS.symget("status")`.

<details><summary>Solution</summary>

```python
params = {"query.term": SAS.symget("search_term"),
          "filter.overallStatus": SAS.symget("status"),
          "pageSize": 10}
```

</details>

### 🟡 Core — P2.3 openFDA adverse events
Run the step, inspect the PT frequencies, then change `&drug`. Without internet set `%let use_api=0;` — the **synthetic** sample is used (not real safety data).

### 🔴 Stretch — P2.4 Primary outcomes
Extract `protocolSection.outcomesModule.primaryOutcomes` into WORK.CT_OUTCOMES (one row per outcome).

<details><summary>Solution</summary>

```python
rows = []
for s in resp.json().get("studies", []):
    pm  = s.get("protocolSection", {})
    nct = pm.get("identificationModule", {}).get("nctId", "")
    for o in pm.get("outcomesModule", {}).get("primaryOutcomes", []):
        rows.append({"NCTID": nct, "OUTCOMEMEASURE": o.get("measure", "")})
SAS.df2sd(pd.DataFrame(rows), "work.ct_outcomes")
```
Add `PrimaryOutcomes` to the `fields` parameter.

</details>

## Hints
- Look at `resp.json().keys()` first
- `json_normalize(record_path=…, meta=…)` turns nested lists into rows

## Starter program
```sas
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
```
