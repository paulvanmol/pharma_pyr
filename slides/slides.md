# Extending SAS Viya with Python & R

*PROC PYTHON and PROC R for Life Sciences*

2 × half-day (3.5 hours)  ·  SAS Viya virtual lab  ·  SAS Viya Stable 2026.09

> Markdown version of the slide deck. Speaker notes are shown as quotes.

---

# Half-day 1 · Session A — PROC PYTHON

---

## Agenda — Session A: PROC PYTHON

| Time | Topic | Blocks | Min |
|---|---|---|---|
| 09:00–09:15 | Welcome, lab set-up & opening poll | A | 15 |
| 09:15–09:30 | T1 Context: 20 years of SAS ↔ open source | T · A | 15 |
| 09:30–10:10 | T2 PROC PYTHON fundamentals & callbacks | T · D · P · A | 40 |
| 10:10–10:25 | Break |  | 15 |
| 10:25–11:05 | T3 REST APIs & JSON | T · D · P · A | 40 |
| 11:05–11:40 | T4 Python graphics & external scripts | T · D · P · A | 35 |
| 11:40–12:20 | T5 Python environments: code & point-and-click | T · D · P · A | 40 |
| 12:20–12:30 | Conclusion Session A | A | 10 |

> Times assume 09:00–12:30. Every topic follows the same rhythm: theory, demo, practice, activity, recap and conclusion. Break at 10:10.

---

## How every topic works

- **Theory** — 10–15 min · concepts, decision points
- **Demo** — 10–15 min · instructor runs the program
- **Practice** — 10–15 min · participants, starter / core / stretch
- **Activity** — 3–5 min · quiz, poll, recap

> Theory is short and decision-oriented; the instructor demo uses the programs in the pharma_pyr package (demos/*.md has the script); participants practise with starter programs (practices/*.md). Activities: quizzes check understanding, polls collect use cases reused in the conclusion.

---

## Your lab and the pharma_pyr package

- **Virtual lab** — SAS Viya Stable 2026.09 · SAS Studio (e.g. PGAI62 with VYOV61)
- **pharma_pyr package** — setup · python · r · bigdata · admin · demos · practices · docs · slides
- **Run first** — setup/00_env_check.sas · setup/01_create_adam.sas (synthetic ADaM)
- **One config file** — setup/00_config.sas: sponsor, therapeutic area, drug, internet on/off
- **Practices in Markdown** — practices/P1–P5 (Python), R1–R5 (R) — solutions folded
- **Help** — docs/PITFALLS.md · admin/ADMIN_GUIDE.md

> Everyone uploads or clones pharma_pyr into HOME, runs 00_env_check.sas and 01_create_adam.sas. Do not continue until everybody has OK for the Python packages and TRUE for the core R packages.

---

## Opening poll

**Which languages do you use in your daily work today?**

A. SAS only
B. SAS + R
C. SAS + Python
D. SAS + R + Python

Word cloud: name ONE task where you would like Python or R inside your SAS program.

> Use Teams, Slido, Mentimeter or a show of hands. Keep the word-cloud answers — we return to them in T3 and the conclusions.

---

## Topic 1 — Context: 20 years of SAS ↔ open source (15 min)

- Place PROC PYTHON and PROC R in the history of SAS–open-source integration
- Know which tool fits which direction
- Apply a simple decision framework

**Theory** 12 min · **Activity** 3 min

---

## From PROC IML to PROC R

- **SAS 9.x** — PROC IML SUBMIT / R (RLANG · SAS/IML licence)
- **SAS 9.4 & Viya** — SASPy & SASkernel (Jupyter → SAS session)
- **SAS Viya** — SWAT (Python & R) (clients → CAS)
- **SAS Viya** — PROC PYTHON (Python step in SAS)
- **End 2023** — CAS Gateway PROC GATEWAY (Python / R in CAS)
- **Viya 2026.03** — PROC R (+ R editor) (R step in SAS)

> Tell the story. PROC IML could submit R code when the RLANG option was set — with the separate SAS/IML licence. Then open source started to drive SAS: SASPy and the SASkernel let notebooks run code in a SAS 9.4 or Viya compute session; SWAT lets Python and R call CAS actions. In Viya, PROC PYTHON made Python a step inside SAS programs; the CAS Gateway action set and PROC GATEWAY run Python/R inside CAS; Viya 2026.03 added PROC R.

---

## Who drives whom? The integration options

| Tool | Direction | Runs in | Data exchange | Typical user |
|---|---|---|---|---|
| PROC IML SUBMIT/R | SAS → R | SAS 9 / Viya Compute | ExportDataSetToR, ImportDataSetFromR | IML users (licence) |
| SASPy / SASkernel | Python → SAS | SAS 9.4 / Viya Compute | sd2df / df2sd from Python | Notebook-first teams |
| SWAT (Python, R) | Python / R → CAS | CAS | CASTable, to_frame, upload | Big data, CAS actions |
| PROC PYTHON | SAS → Python | Viya Compute | SAS.sd2df / SAS.df2sd | SAS programmers |
| PROC R | SAS → R | Viya Compute (2026.03+) | sd2df / df2sd | SAS programmers |
| PROC GATEWAY | SAS → Python / R | CAS pod | table readers, return_table() | Parallel, near CAS data |
| R Runner step | Flow → R (rpy2) | Viya Compute | step ports | Low-code flows |

> Two directions: open source inside SAS (IML, PROC PYTHON, PROC R, PROC GATEWAY) and SAS inside open source (SASPy, SASkernel, SWAT). This workshop focuses on the first — SAS stays the governed backbone.

---

## Then and now: the same R call

#### PROC IML (RLANG + SAS/IML)
```
/* RLANG set at SAS start-up */
proc iml;
  call ExportDataSetToR("work.adsl",
                        "adsl");
  submit / R;
    fit   <- lm(BMI ~ AGE, data = adsl)
    coefs <- data.frame(coef(fit))
  endsubmit;
  call ImportDataSetFromR("work.coefs",
                          "coefs");
quit;
```

#### SAS Viya · PROC R (2026.03+)
```
proc r;
submit;
adsl <- sd2df("work.adsl")
fit  <- lm(BMI ~ AGE, data = adsl)
df2sd(data.frame(coef(fit)),
      "work.coefs")
symput("r2", summary(fit)$r.squared)
endsubmit;
run;
```

> Same task, two generations. PROC IML needs RLANG and the IML licence; PROC R is part of the Viya programming environment with direct data-frame exchange, macro variables, plots in the Results and external .R files.

---

## Decision framework: stay in SAS or call out?

#### Stay in SAS when…
- Validated procedures and regulated outputs (TLFs)
- Set-based DATA step / SQL processing
- Large data — pandas and R work in memory
- One-language governance matters

#### Call Python / R when…
- A library or method SAS lacks
- APIs, JSON, cloud storage, unusual formats
- Existing Python / R assets to reuse
- Exploration, specialised graphics, independent QC

> The hybrid model: open source where it adds value; SAS where results must be validated and audited.

---

## Quiz T1

1. **Which approach needed the RLANG option and a separate SAS/IML licence?**
   - A) PROC R
   - B) PROC IML SUBMIT / R
   - C) SWAT
   - D) PROC GATEWAY

   <details><summary>Answer</summary>B) PROC IML SUBMIT / R</details>

2. **Which package lets a Jupyter notebook run code in a SAS 9.4 or SAS Viya compute session?**
   - A) SWAT
   - B) SASPy
   - C) rpy2
   - D) renv

   <details><summary>Answer</summary>B) SASPy</details>

3. **Where does PROC GATEWAY run the Python or R code?**
   - A) On your laptop
   - B) In the SAS Compute session
   - C) Inside the CAS server pod
   - D) In SAS Studio

   <details><summary>Answer</summary>C) Inside the CAS server pod</details>

---

## Recap & conclusion T1

- ✅ IML/RLANG → SASPy/SWAT → PROC PYTHON → PROC GATEWAY → PROC R
- ✅ Two directions: open source inside SAS, or SAS inside open source
- ✅ Hybrid model: open source where it adds value, SAS where it must be validated

**Conclusion:** Pick the tool by direction: PROC PYTHON / PROC R for SAS-led work; SASPy / SWAT when the notebook leads.

---

## Topic 2 — PROC PYTHON fundamentals & callbacks (40 min)

- Run Python inside a SAS program and control its state
- Move data and values with the SAS callback object
- Standardise column names and validate the round-trip

**Theory** 10 min · **Demo** 10 min · **Practice** 15 min · **Activity** 5 min

---

## How PROC PYTHON runs

SAS program PROC PYTHON → SAS Compute server → Python subprocess (one per session) → SAS object callbacks → SAS log · Results · tables

- **State persists** — Objects survive between PROC PYTHON steps in the same session.
- **RESTART / TERMINATE** — RESTART = fresh interpreter. TERMINATE = stop and free memory.
- **Governed log** — print() and errors go to the SAS log.

> Start production code with PROC PYTHON RESTART so results never depend on leftover state.

---

## The SAS callback object

| Task | PROC PYTHON | Note |
|---|---|---|
| SAS data set → DataFrame | SAS.sd2df("work.adsl") | copy into memory |
| DataFrame → SAS data set | SAS.df2sd(df, "work.out") | check types/lengths |
| Read / set macro variable | SAS.symget("x") / SAS.symput("x", v) | always text |
| Run SAS code / function | SAS.submit("…") / SAS.sasfnc("upcase", x) |  |
| Table / figure → Results | SAS.show(obj) · SAS.pyplot(plt) |  |
| Message → SAS log | SAS.logMessage(msg, "WARNING") |  |

> In PROC R the same names are plain functions (Session B).

---

## Python for SAS programmers — and the case trap

#### Building blocks
```
# list - ordered, 0-based
visits = ["SCREEN", "BASE", "WEEK4"]
visits[0]          # 'SCREEN' = FIRST
# tuple - fixed
arms = ("PLACEBO", "ACTIVE")
# set - unique values only
sites = {"S01", "S02", "S01"}
# dict - key/value, like JSON
subj = {"USUBJID": "01-001", "AGE": 54}
# missing numeric = NaN, not .
float("nan")
```

#### Column names are case-sensitive
```
heart = SAS.sd2df("sashelp.heart")
heart["SEX"]
# KeyError: stored as 'Sex'

# standardise once, after sd2df():
heart.columns = \
    heart.columns.str.upper()  # CDISC
heart["SEX"]                   # works

# or .str.lower() - be consistent
```

> SAS variable names are case-insensitive, pandas columns are not. Clinical data is UPPERCASE by convention.

---

## Demo DP1: Callbacks round-trip

▶ `python/DP1_python_callbacks_demo.sas` · script: [demos/DP1_python_callbacks.md](../demos/DP1_python_callbacks.md)

1. Environment check: Python version and key packages
2. ADSL round-trip: symget → sd2df → pandas → df2sd → symput → SAS.show
3. PROC CONTENTS on the result
4. Case pitfall on SASHELP.HEART

---

## Practice P1 — Callbacks (15 min)

`python/P1_callbacks_practice.sas` · instructions: [practices/P1_callbacks.md](../practices/P1_callbacks.md)

- 🟢 P1.1 Switch the arm to Placebo
- 🟡 P1.2 Add PctFemale
- 🟡 P1.3 Macro parameter in, count out
- 🔴 P1.4 Packages starting with "s"

Instructions and solutions: practices/P1_callbacks.md

---

## Quiz T2

1. **What type does SAS.symget("bmi_cut") return when bmi_cut=25?**
   - A) int
   - B) float
   - C) str
   - D) Depends

   <details><summary>Answer</summary>C) str</details>

2. **adsl.columns shows "Sex". What does adsl["SEX"] do?**
   - A) Works
   - B) Raises a KeyError
   - C) Returns missing values
   - D) Creates a column

   <details><summary>Answer</summary>B) Raises a KeyError</details>

3. **What does PROC PYTHON RESTART do?**
   - A) Reruns the last step
   - B) Starts a fresh interpreter
   - C) Reinstalls packages
   - D) Restarts SAS

   <details><summary>Answer</summary>B) Starts a fresh interpreter</details>

---

## Recap & conclusion T2

- ✅ One Python subprocess per SAS session — state persists until RESTART
- ✅ sd2df / df2sd for tables, symget / symput for values — then validate
- ✅ Standardise column names right after sd2df()

**Conclusion:** Callbacks are the foundation for every Python use case that follows.

---

## Topic 3 — REST APIs & JSON (40 min)

- Call a REST API from PROC PYTHON with parameters from SAS
- Turn nested JSON into a tidy SAS table
- Handle errors and credentials safely

**Theory** 10 min · **Demo** 10 min · **Practice** 15 min · **Activity** 5 min

---

## Why Python for APIs and JSON?

#### Native SAS
- PROC HTTP + JSON libname engine
- One table per nesting level
- Join back or build a JSON map
- No extra runtime

#### PROC PYTHON
- requests: params, time-outs, headers
- Walk dicts or json_normalize()
- One tidy table in one step
- Same SAS log and session

> Be fair to SAS. For deeply nested JSON Python is shorter.

---

## Anatomy of a REST call

```
proc python;
submit;
import requests
url = "https://clinicaltrials.gov/api/v2/studies"
params = {"query.term": SAS.symget("search_term"),
          "filter.overallStatus": "COMPLETED",
          "pageSize": 10}
resp = requests.get(url, params=params,
                    timeout=15)
resp.raise_for_status()    # 4xx/5xx -> error
studies = resp.json()["studies"]
endsubmit;
run;
```

| Status | Meaning |
|---|---|
| 200 | OK |
| 401 / 403 | Not authenticated / allowed |
| 404 | Not found |
| 429 | Rate limit |
| 5xx | Server error |

> **NEVER** hard-code tokens: os.environ["API_TOKEN"]

> Parameters come from setup/00_config.sas (search_term, optional sponsor).

---

## Same pattern, many sources

- **Registries** — ClinicalTrials.gov, openFDA, EMA pages
- **Internal services** — CTMS, pharmacovigilance, EDC — with tokens
- **Cloud storage** — Azure Blob, AWS S3
- **Office 365** — SharePoint / OneDrive files
- **Formats** — Nested JSON, XML, Avro, Parquet
- **Governance** — Parameters from SAS, errors in the log, results as SAS tables

> Link to the opening word cloud.

---

## Demo DP2: ClinicalTrials.gov API

▶ `python/DP2_rest_api_demo.sas` · script: [demos/DP2_rest_api_json.md](../demos/DP2_rest_api_json.md)

1. Run with the configured search term (and sponsor)
2. Walk the nested JSON into rows
3. Change the sponsor or term live — same code, different data
4. Show the graceful fallback

---

## Practice P2 — REST APIs & JSON (15 min)

`python/P2_rest_api_practice.sas` · instructions: [practices/P2_rest_api.md](../practices/P2_rest_api.md)

- 🟢 P2.1 Another therapeutic area
- 🟡 P2.2 Parameterise the study status
- 🟡 P2.3 openFDA adverse events
- 🔴 P2.4 Primary outcomes

No internet? %let use_api=0; uses a SYNTHETIC openFDA sample (not real safety data).

---

## Poll T3

**Which external source would you bring into SAS first with PROC PYTHON?**

A. Internal API (CTMS, PV, EDC)
B. Public registries
C. Cloud storage (Azure, S3)
D. SharePoint / Office files
E. Something else — tell us!

---

## Recap & conclusion T3

- ✅ Parameters from SAS (symget), results back as SAS tables (df2sd)
- ✅ raise_for_status + try/except keep failures visible in the log
- ✅ Credentials from the environment, never in code

**Conclusion:** Use PROC PYTHON when data lives behind an API or in nested JSON; keep the result as a SAS table.

---

## Topic 4 — Python graphics & external scripts (35 min)

- Render matplotlib figures in the SAS Results
- Reuse Python code from files and SAS Content with INFILE=

**Theory** 10 min · **Demo** 10 min · **Practice** 10 min · **Activity** 5 min

---

## matplotlib in the Results vs PROC SGPLOT

#### Python
```
import matplotlib
matplotlib.use('Agg')   # no display
import matplotlib.pyplot as plt
adsl = SAS.sd2df("work.adsl")
grp  = adsl.groupby("TRT01P")
fig, ax = plt.subplots()
ax.boxplot([g["BMI"].values
            for _, g in grp])
ax.set_xticks([1, 2])     # 3.9+: no
ax.set_xticklabels(["DrugA",
                    "Placebo"])  # labels=
SAS.show(fig)
```

#### SAS (ODS graphics)
```
proc sgplot data=work.adsl;
  vbox BMI / category=TRT01P;
run;

/* Regulated outputs -> ODS styles,
   templates, RTF/PDF destinations */
```

> Explore with either; publish regulated graphics with ODS.

---

## External Python scripts with INFILE=

| Location | Statement | Good for |
|---|---|---|
| Server path | proc python infile='/home/me/helpers.py'; | quick reuse |
| Fileref | filename helpers "&wsroot/python/helpers.py";<br>proc python infile=helpers; | parameterised paths |
| SAS Content | filename pyScript filesrvc folderPath='/Users/&sysuserid/My Folder' filename='helpers.py'; | teams, flows, jobs |

> Keep shared logic in version-controlled .py files.

---

## Demo DP3: matplotlib + INFILE=

▶ `python/DP3_graphics_scripts_demo.sas` · script: [demos/DP3_graphics_and_scripts.md](../demos/DP3_graphics_and_scripts.md)

1. Demographics panel in matplotlib
2. Same idea with PROC SGPLOT
3. helpers.py with INFILE=
4. SAS Content variant

---

## Practice P3 — Graphics & scripts (10 min)

`python/P3_graphics_practice.sas` · instructions: [practices/P3_graphics_scripts.md](../practices/P3_graphics_scripts.md)

- 🟡 P3.1 Scatter BMI vs AGE by treatment
- 🟡 P3.2 Your own helper with INFILE=

Instructions and solutions: practices/P3_graphics_scripts.md

---

## Quiz T4

1. **Why call matplotlib.use("Agg") first?**
   - A) Faster plots
   - B) The compute server has no display
   - C) Required by SAS.show
   - D) SVG output

   <details><summary>Answer</summary>B) The compute server has no display</details>

2. **You need a KM figure for a submission. Best choice?**
   - A) matplotlib
   - B) ggplot2
   - C) ODS graphics with validated templates
   - D) Excel

   <details><summary>Answer</summary>C) ODS graphics with validated templates</details>

---

## Recap & conclusion T4

- ✅ Agg + SAS.show = Python figures in the Results
- ✅ INFILE= for reusable, version-controlled code
- ✅ Regulated graphics stay in ODS

**Conclusion:** Python graphics for exploration; ODS for regulated figures. Keep reusable Python in files.

---

## Topic 5 — Python environments: code & point-and-click (40 min)

- Explain shared vs project-specific Python environments
- Create, switch and document a venv with SAS Studio custom steps
- Install packages from local wheel files when the server has no internet

**Theory** 10 min · **Demo** 10 min · **Practice** 15 min · **Activity** 5 min

---

## Shared environment or project environment?

- **Shared (admin)** — Installed with sas-pyconfig. Same for everyone; versions change with updates.
- **Project venv** — Own packages per project, pinned in requirements.txt. Rebuild anywhere.
- **No internet?** — Install from local wheel files or an internal mirror.

> **GxP** Pinned versions + requirements.txt + package inventory = validation evidence.

> Whether users may switch interpreters depends on the compute context configured by the administrator.

---

## Point-and-click: three SAS Studio custom steps

- **Python - Create a Virtual Environment** — Path (persistent on the file system) · requirements as a list or requirements.txt · keep system-site packages · install local .whl files from a server folder (v3.0.0)
- **Python - Switch Environments** — Activate a venv for the session — or switch back to the original environment
- **Python - Generate Requirements** — Write the packages of an environment to requirements.txt — the blueprint for test/prod

github.com/sassoftware/sas-studio-custom-steps — replaces the deprecated "Python Virtual environments" steps. Every step has an About tab.

> The custom steps are maintained on the sassoftware GitHub. Version 3.0.0 of Create a Virtual Environment (Nov 2026) added installing local wheel files from a folder on the SAS Server file system, which is the topic of the SAS Communities article "Installing Local Python Packages In SAS Viya". Check the release requirement on the step page.

---

## The flow you will build — and the same in code

Create a Virtual Environment → Switch Environments → Python Program step → Generate Requirements → Switch back

```
/* DP4 - the same in code */
options set=PROC_PYPATH=
  "&venv_root/projectx/bin/python3";
proc python restart;
submit;
import sys; print(sys.executable)
endsubmit;
run;
/* ... pip install -r / pip freeze ... */
options set=PROC_PYPATH="&orig_pypath";
proc python restart; run;
```

**LOCAL WHEELS (NO INTERNET)**
- pip download on a connected machine
- same Python version + platform
- folder on the SAS Server file system

setup/02_prepare_wheels.sas

> Show the flow first (DP5); show DP4 only briefly to explain what happens under the hood.

---

## Demo DP5: Virtual environment with point-and-click (+ DP4 in code)

▶ `SAS Studio flow + python/DP5_python_program_step.py` · script: [demos/DP5_venv_point_and_click.md](../demos/DP5_venv_point_and_click.md)

1. Flow: Create a Virtual Environment (tabulate pyreadstat, local wheels optional)
2. Switch Environments → Python Program step shows the venv interpreter
3. Generate Requirements → requirements.txt
4. Switch back; compare briefly with DP4 in code

---

## Practice P5 — Point-and-click venv (15 min)

`SAS Studio flow + python/P5_check_venv.sas` · instructions: [practices/P5_venv_point_and_click.md](../practices/P5_venv_point_and_click.md)

- 🟢 P5.1 Find or upload the custom steps
- 🟡 P5.2 Build and run the five-node flow
- 🟡 P5.3 Verify the active interpreter in code
- 🔴 P5.4 Install from local wheels
- 🔴 P5.5 Rebuild from requirements.txt

Instructions and solutions: practices/P5_venv_point_and_click.md

---

## Quiz T5

1. **Where must the folder with local .whl files be?**
   - A) SAS Content
   - B) On the SAS Server file system
   - C) In a CAS library
   - D) On your laptop

   <details><summary>Answer</summary>B) On the SAS Server file system</details>

2. **What does "keep system-site packages" give you?**
   - A) Nothing
   - B) Packages of the base Python stay available in the venv
   - C) Admin rights
   - D) R packages

   <details><summary>Answer</summary>B) Packages of the base Python stay available in the venv</details>

3. **Which file documents the exact package versions for validation?**
   - A) autoexec.sas
   - B) requirements.txt
   - C) extlang.xml
   - D) helpers.py

   <details><summary>Answer</summary>B) requirements.txt</details>

---

## Recap & conclusion T5

- ✅ Project venvs isolate and pin packages
- ✅ Three custom steps: create, switch, generate requirements — no code
- ✅ Local wheels for servers without internet; requirements.txt as the blueprint

**Conclusion:** Reproducibility = pinned environment (code or point-and-click) + RESTART + a validated round-trip.

---

## Key takeaways — PROC PYTHON

- **Python inside SAS** — SUBMIT blocks, persistent state, RESTART for clean runs
- **The SAS object** — sd2df / df2sd, symget / symput — then validate
- **APIs & JSON** — requests + JSON → tidy SAS tables
- **Environments** — Project venvs in code or point-and-click, pinned and documented

> Link back to the opening word cloud.

---

## Closing poll — Session A

**Which Python use case will you try first?**

A. Registry / internal API data into SAS
B. Cloud or SharePoint files into SAS
C. ML or special libraries on SAS data
D. Project venvs for my team
E. Not yet — I need …

Take-home: Capstone A (python/C1_capstone_python.sas).

> Collect answers for the follow-up.

---

# Half-day 2 · Session B — PROC R

---

## Agenda — Session B: PROC R

| Time | Topic | Blocks | Min |
|---|---|---|---|
| 09:00–09:10 | Recap Session A, lab check & opening poll | A | 10 |
| 09:10–09:50 | T6 PROC R fundamentals & callbacks | T · D · P · A | 40 |
| 09:50–10:30 | T7 Clinical graphics: ggplot2 & Kaplan-Meier | T · D · P · A | 40 |
| 10:30–10:45 | Break |  | 15 |
| 10:45–11:20 | T8 Models, external R scripts & flows | T · D · P · A | 35 |
| 11:20–11:45 | T9 Moving big data between SAS and open source | T · D · A | 25 |
| 11:45–12:05 | T10 Administration: enabling Python & R | T · D · A | 20 |
| 12:05–12:20 | T11 Troubleshooting & pitfalls | T · P | 15 |
| 12:20–12:30 | Conclusion & evaluation | A | 10 |

> Topics 9–11 apply to both languages.

---

## Opening poll — Session B

**Where would R help you most?**

A. Clinical graphics (ggplot2)
B. Survival and mixed models
C. Pharmaverse (admiral, rtables, tern)
D. Independent QC of SAS results
E. Reusing statisticians’ R code

Lab check: rerun setup/00_env_check.sas and setup/01_create_adam.sas.

> Use the answers to stress the relevant demos.

---

## Topic 6 — PROC R fundamentals & callbacks (40 min)

- Run R inside a SAS program (Viya 2026.03+)
- Move data and values with the PROC R callbacks
- Compare the result with Python and SAS

**Theory** 10 min · **Demo** 10 min · **Practice** 15 min · **Activity** 5 min

---

## PROC R: the same bridge, without the prefix

| Task | PROC PYTHON | PROC R |
|---|---|---|
| SAS data set → data frame | SAS.sd2df("work.adsl") | sd2df("work.adsl") |
| Data frame → SAS data set | SAS.df2sd(df, "work.out") | df2sd(df, "work.out") |
| Macro variables | SAS.symget() / SAS.symput() | symget() / symput() |
| Run SAS code / function | SAS.submit() / SAS.sasfnc() | submit() / sasfnc() |
| Table to Results | SAS.show(df) | show(df, title=, count=) |
| Plot to Results | SAS.show(fig) | rplot(p) · renderImage(file) |
| External program | PROC PYTHON INFILE= | PROC R INFILE= |

> Python uses an object; R injects the callbacks directly.

---

## PROC R statements and where output goes

- **proc r;** — start or reuse the R subprocess of this session
- **proc r restart;** — fresh R session — clears objects AND functions
- **proc r terminate;** — stop R and release memory
- **proc r infile=ref;** — run an external .R file (path, fileref ≤ 8 chars, filesrvc)
- **cat() / print()** — to the SAS log
- **show() / rplot()** — to the Results — show() displays a limited number of rows: use count=

> The standalone R editor uses the same exchange functions but has no macro variables.

---

## Demo DR1: R round-trip and cross-check

▶ `r/DR1_r_callbacks_demo.sas` · script: [demos/DR1_r_callbacks.md](../demos/DR1_r_callbacks.md)

1. Environment check via df2sd + PROC PRINT
2. ADSL round-trip in dplyr
3. PROC COMPARE with the Python result
4. Case standardisation

---

## Practice R1 — Callbacks in R (15 min)

`r/R1_callbacks_practice.sas` · instructions: [practices/R1_callbacks.md](../practices/R1_callbacks.md)

- 🟢 R1.1 Is a package installed?
- 🟡 R1.2 R version into macro variables
- 🟡 R1.3 Python P1.2 summary in R
- 🔴 R1.4 Two-way macro flow

Instructions and solutions: practices/R1_callbacks.md

---

## Quiz T6

1. **Which call reads a SAS data set in PROC R?**
   - A) SAS.sd2df("work.adsl")
   - B) sd2df("work.adsl")
   - C) read_sas("work.adsl")
   - D) proc r data=work.adsl

   <details><summary>Answer</summary>B) sd2df("work.adsl")</details>

2. **You defined a function, then ran PROC R RESTART. The function is…**
   - A) still available
   - B) gone — define or source it again
   - C) saved in WORK
   - D) a macro

   <details><summary>Answer</summary>B) gone — define or source it again</details>

---

## Recap & conclusion T6

- ✅ Same callbacks as Python, no prefix
- ✅ show(count=) or df2sd + PROC PRINT for complete tables
- ✅ RESTART clears functions too

**Conclusion:** PROC R reuses everything from Session A — only the prefix disappears.

---

## Topic 7 — Clinical graphics: ggplot2 & Kaplan-Meier (40 min)

- Build ggplot2 graphics on ADaM data with rplot()
- Produce a KM curve from ADTTE and compare with PROC LIFETEST

**Theory** 10 min · **Demo** 10 min · **Practice** 15 min · **Activity** 5 min

---

## ggplot2: a figure in layers

data ADSL → aes() x, y, fill → geom_*() → scales & theme → labs() → rplot(p)

```
p1 <- ggplot(adsl, aes(x = AGE, fill = TRT01P)) +
  geom_histogram(binwidth = 5, alpha = 0.7, position = "identity") +
  scale_fill_manual(values = c("#0072B2", "#E69F00")) +
  theme_minimal(base_size = 12) +
  labs(title = "Age by Treatment", x = "Age (years)", fill = "Treatment")
rplot(p1)      # several rplot() calls = several outputs
```

> rplot(p, filename="x.png") saves a copy; renderImage() shows any saved image.

---

## Kaplan-Meier: R and SAS side by side

#### R — survival + ggplot2
```
library(survival)
adtte  <- sd2df("work.adtte")
# ADaM: CNSR = 0 is the event
km_fit <- survfit(
  Surv(AVAL, CNSR == 0) ~ TRT01P,
  data = adtte)
lr  <- survdiff(
  Surv(AVAL, CNSR == 0) ~ TRT01P,
  data = adtte)
tab <- summary(km_fit)$table  # medians
rplot(p)   # ggplot2 step curve
```

#### SAS — PROC LIFETEST
```
proc lifetest data=work.adtte
  plots=survival(atrisk=0 to 500
                 by 100);
  time AVAL * CNSR(1);
  strata TRT01P;
  ods output
    Quartiles=work.sas_km_quartiles;
run;
```

> Both give the same KM estimates.

---

## Demo DR2: ggplot2 panel and KM curve

▶ `r/DR2_clinical_graphics_demo.sas` · script: [demos/DR2_clinical_graphics.md](../demos/DR2_clinical_graphics.md)

1. Three ggplot2 plots in one step
2. KM curve with CI and log-rank p
3. Median OS and numbers at risk to SAS
4. PROC LIFETEST

---

## Practice R2 — Clinical graphics (15 min)

`r/R2_graphics_practice.sas` · instructions: [practices/R2_clinical_graphics.md](../practices/R2_clinical_graphics.md)

- 🟢 R2.1 Colour palette
- 🟡 R2.2 Race distribution
- 🟡 R2.3 KM for DrugA with median
- 🔴 R2.4 Medians R vs LIFETEST

Instructions and solutions: practices/R2_clinical_graphics.md

---

## Quiz T7

1. **In ADaM ADTTE, which expression marks an event for Surv()?**
   - A) CNSR == 1
   - B) CNSR == 0
   - C) AVAL > 0
   - D) PARAM == "OS"

   <details><summary>Answer</summary>B) CNSR == 0</details>

2. **How do you get three plots from one PROC R step?**
   - A) Not possible
   - B) Three rplot() calls
   - C) ods graphics on
   - D) png() three times

   <details><summary>Answer</summary>B) Three rplot() calls</details>

---

## Recap & conclusion T7

- ✅ ggplot2 layers mirror the SAP figure spec
- ✅ rplot() for every plot — no X11 needed
- ✅ KM in R = exploration / QC; LIFETEST = submission

**Conclusion:** R is the exploration and QC partner for clinical figures; SAS stays the submission reference.

---

## Topic 8 — Models, external R scripts & flows (35 min)

- Fit a mixed model in R and compare with PROC MIXED
- Run parameterised external .R programs
- Use the R Program step in a flow

**Theory** 10 min · **Demo** 10 min · **Practice** 10 min · **Activity** 5 min

---

## MMRM: R and PROC MIXED

#### R — mmrm if installed, else nlme
```
if (requireNamespace("mmrm",
                      quietly = TRUE)) {
  fit <- mmrm::mmrm(
    CHG ~ TRT01P * VISIT + BASE +
          us(VISIT | USUBJID),
    data = df, method = "Kenward-Roger")
} else {                 # fallback
  fit <- nlme::lme(
    CHG ~ TRT01P * VISIT + BASE,
    random = ~1 | USUBJID, data = df)
}
```

#### SAS — reference model
```
proc mixed data=work.adlb;
  class USUBJID TRT01P VISIT;
  model CHG = TRT01P VISIT
              TRT01P*VISIT BASE
        / ddfm=KR s;
  repeated VISIT / subject=USUBJID
                   type=UN;
  lsmeans TRT01P*VISIT / diff cl;
run;
```

> mmrm with Kenward-Roger reproduces PROC MIXED closely. Submission: PROC MIXED; R for QC.

---

## Reusable R: scripts and flows

- **PROC R INFILE=** — filename kmR "&wsroot/r/scripts/adsl_km_analysis.R"; proc r infile=kmR; run;
- **Parameters** — In: symget("make") · Out: symput(…), df2sd(…)
- **SAS Content** — filename … filesrvc folderPath=… filename=…;
- **R Program step** — Query → Table → R Program step → output table
- **Version control** — .R files in Git; SAS only passes parameters
- **Dual programming** — Same model in R and SAS, compared in one program

> Fileref names are max 8 characters.

---

## Demo DR3: MMRM vs PROC MIXED, external script

▶ `r/DR3_models_scripts_demo.sas` · script: [demos/DR3_models_scripts_flows.md](../demos/DR3_models_scripts_flows.md)

1. Mixed model in R + mean-change plot
2. PROC MIXED with Kenward-Roger
3. adsl_km_analysis.R via INFILE=
4. R Program step in a flow

---

## Practice R3 — Scripts & models (10 min)

`r/R3_models_scripts_practice.sas` · instructions: [practices/R3_models_scripts.md](../practices/R3_models_scripts.md)

- 🟡 R3.1 One script, two runs
- 🟡 R3.2 Your own R program
- 🔴 R3.3 LS-mean into a macro variable
- 🔴 R3.4 Flow with an R Program step

Instructions and solutions: practices/R3_models_scripts.md

---

## Quiz T8

1. **R (nlme) and PROC MIXED give slightly different p-values. Most likely reason?**
   - A) A bug in R
   - B) Different covariance structure and df
   - C) Different data
   - D) Rounding in df2sd

   <details><summary>Answer</summary>B) Different covariance structure and df</details>

---

## Recap & conclusion T8

- ✅ Same model in R and SAS = built-in QC
- ✅ External .R files + macro parameters = reusable code
- ✅ Flows add R as one step in a governed pipeline

**Conclusion:** Dual programming in one SAS program: same model in R and SAS, compared automatically.

---

## Topic 9 — Moving big data between SAS and open source (25 min)

- Understand what sd2df / df2sd do with memory
- Choose a transfer strategy for large tables

**Theory** 10 min · **Demo** 10 min · **Activity** 5 min

---

## What sd2df and df2sd really do

- **A full copy** — The whole table is copied into the Python / R process — RAM, not disk.
- **Memory × 2–5** — pandas and R objects are often larger than the SAS data set.
- **Types & lengths** — Check after df2sd. 2026.03 returned $32767 characters — fixed since May 2026.

> **RULE** Move the question to the data: reduce first, hand off columnar, keep very large data in CAS.

> Stable 2026.09 is fine; checking PROC CONTENTS after df2sd remains good practice.

---

## Choosing a transfer strategy

| Strategy | How | When |
|---|---|---|
| Reduce in SAS first | PROC SQL view / WHERE / KEEP, then sd2df | Always |
| Parquet hand-off | libname pq parquet "…"; pyarrow / arrow::read_parquet | > ~1M rows, many columns |
| Results back | small: df2sd · large: Parquet + PARQUET engine | Model scores, long tables |
| Keep it in CAS | SWAT CASTable · PROC GATEWAY batch readers | Very large / distributed data |
| Read sas7bdat directly | pandas.read_sas / haven::read_sas (read-only) | Exploration outside SAS |

> Verify the PARQUET engine in the lab.

---

## Demo DB1: Transfer timings: sd2df vs view vs Parquet

▶ `bigdata/DB1_big_data_transfer_demo.sas` · script: [demos/DB1_big_data_transfer.md](../demos/DB1_big_data_transfer.md)

1. Generate 1M rows
2. Python timings, results back both ways
3. R timings with arrow
4. Compare in WORK.TIMINGS

---

## Quiz T9

1. **You need 3 columns of a 30M-row ADLB in R. Best first step?**
   - A) sd2df the full table
   - B) Reduced view / Parquet in SAS first
   - C) Export to Excel
   - D) More RAM

   <details><summary>Answer</summary>B) Reduced view / Parquet in SAS first</details>

2. **Data lives in CAS and is huge. Which keeps it there?**
   - A) sd2df
   - B) SWAT or PROC GATEWAY
   - C) PROC EXPORT
   - D) renderImage

   <details><summary>Answer</summary>B) SWAT or PROC GATEWAY</details>

---

## Recap & conclusion T9

- ✅ sd2df / df2sd = full in-memory copy
- ✅ Reduce first, Parquet for volume, CAS for very large data
- ✅ Always check types and lengths after df2sd

**Conclusion:** Move as little data as possible: reduce in SAS, hand off columnar, keep very large data in CAS.

---

## Topic 10 — Administration: enabling PROC PYTHON & PROC R (20 min)

- Know what the administrator configures to enable Python and R
- Check the configuration from a SAS session

**Theory** 12 min · **Demo** 5 min · **Activity** 3 min

---

## Enabling Python and R: the layers

| Layer | Python | R |
|---|---|---|
| Install runtime + packages | sas-pyconfig (python_enabled) | sas-pyconfig (r_enabled) |
| Visible to Compute | overlay mounts volume, sets PROC_PYPATH | overlay mounts volume, sets R_HOME |
| Allowed in Compute | lockdown enable_ams=python; (autoexec) | see PROC R configuration for your release |
| Allowed in CAS (GATEWAY) | extlang.xml — LANGUAGE PYTHON3 | extlang.xml — LANGUAGE R |
| Who | compute contexts per group, lockdown paths | same |
| Packages | central list + project venv (code / custom steps) | central list + project renv |

> Check paths and option names against the sas-open-source-config README files and the Help Center for your release.

---

## What the administrator runs

#### sas-pyconfig (Kubernetes)
```
# site-config/sas-pyconfig/
#   change-configuration.yaml
global:
  enabled: true
  python_enabled: true
  r_enabled: true
# + Python and R package lists

kubectl -n <ns> create job \
  sas-pyconfig-manual \
  --from=cronjob/sas-pyconfig
```

#### Compute and CAS
```
/* compute server autoexec */
lockdown enable_ams=python;

<!-- CAS: $SAS_EXTLANG_SETTINGS -->
<EXTLANG version="1.0" mode="ALLOW"
         allowAllUsers="BLOCK">
  <GROUP name="ClinProg"> ...
  <LANGUAGE name="PYTHON3"
    userInlineCode="ALLOW"
    interpreter=".../python3"/>
```

> admin/extlang_lab.xml is a permissive lab version — never for production.

---

## Governance choices

- **Compute contexts** — An "Open Source" context for authorised groups
- **Central baseline** — One validated package list in sas-pyconfig
- **Project envs** — venv (code or custom steps) / renv, pinned and versioned
- **Lockdown & network** — Allowed paths for venvs and wheels, egress rules
- **Air-gapped** — Local wheels, internal PyPI / CRAN mirror
- **Monitoring** — Environment Manager sessions, Viya logging, SAS log

> Optional: D2 (renv) and D3 (PROC GATEWAY) — see demos/D_optional_renv_gateway.md.

---

## Demo DA1: Admin checks from a SAS session

▶ `admin/DA1_admin_checks.sas` · script: [demos/DA1_admin_checks.md](../demos/DA1_admin_checks.md)

1. PROC_PYPATH, PROC_RPATH, R_HOME, SAS_EXTLANG_SETTINGS
2. lockdown list;
3. Interpreters and library paths
4. Optional: D2 renv, D3 PROC GATEWAY

---

## Quiz T10

1. **Which tool installs Python and R for SAS Viya?**
   - A) pip
   - B) SAS Configurator for Open Source
   - C) SAS Studio
   - D) SASPy

   <details><summary>Answer</summary>B) SAS Configurator for Open Source</details>

2. **Which file controls Python / R execution in CAS?**
   - A) autoexec.sas
   - B) requirements.txt
   - C) extlang.xml
   - D) renv.lock

   <details><summary>Answer</summary>C) extlang.xml</details>

---

## Recap & conclusion T10

- ✅ Install → visible → allowed (lockdown / extlang.xml)
- ✅ Control who with compute contexts
- ✅ Central baseline + project environments

**Conclusion:** Enabling open source is a platform decision: install, make visible, allow, and control who.

---

## Topic 11 — Troubleshooting & pitfalls (15 min)

- Recognise and fix the most common PROC PYTHON and PROC R errors

**Theory** 5 min · **Practice** 10 min

---

## Top pitfalls — PROC R and PROC PYTHON

| Pitfall | Symptom | Fix |
|---|---|---|
| png() on headless server | X11 is not available | png(…, type = "cairo") or rplot() |
| Case of column names | KeyError 'SEX' / NULL in R | standardise UPPERCASE right after sd2df |
| df2sd lengths (2026.03) | character columns $32767 | fixed since May 2026; check PROC CONTENTS |
| RESTART | could not find function / NameError | source() / INFILE= after RESTART |
| Package not installed | there is no package called … | requireNamespace() + fallback; admin |
| show() row limit | only a few rows | show(df, count = nrow(df)) |
| Local wheels | not a supported wheel on this platform | download with the server’s Python |
| New PROC_PYPATH ignored | old sys.executable | PROC PYTHON RESTART |

> Full list in docs/PITFALLS.md.

---

## Practice P4 / R4 — Fix the bugs (10 min)

`python/P4_fix_the_bugs.sas or r/R4_fix_the_bugs.sas` · instructions: [practices/P4_fix_the_bugs.md](../practices/P4_fix_the_bugs.md) · [practices/R4_fix_the_bugs.md](../practices/R4_fix_the_bugs.md)

- Choose Python (P4) or R (R4)
- Run each step and read the log
- Fix the single mistake
- Compare with the answers

Answers folded in the practice Markdown and in docs/PITFALLS.md.

---

## Recap & conclusion T11

- ✅ Read the log first
- ✅ Standardise names, check lengths, prefer rplot()
- ✅ A missing package is a governance question

**Conclusion:** Most problems are environment or naming issues — standardise early and read the log.

---

## Open source where it adds value. SAS where it must be validated.

- **Python** — APIs, JSON, cloud and Office files, ML libraries
- **R** — clinical graphics, survival and mixed models, independent QC
- **SAS** — validated procedures, TLFs, governance, scale

> Close with the hybrid model.

---

## Closing poll

**What is your biggest blocker to using Python / R inside SAS?**

A. Validation / regulatory acceptance
B. Administration and package governance
C. Skills in Python or R
D. Performance with large data
E. Nothing — ready to start!

Then: course evaluation. Take-home: R5 SAS + Python + R pipeline.

> Use the answers for follow-up.

---

## Further resources

- **Repositories** — pharma_pyr package · github.com/paulvanmol/opensource-integration
- **Custom steps** — github.com/sassoftware/sas-studio-custom-steps — Python environment steps
- **SAS Communities** — Introducing PROC R (Parts 1–4) · Installing Local Python Packages In SAS Viya
- **Notilyze blogs** — Getting Started with Python in SAS Viya · R in SAS Viya
- **Recordings** — SAS Innovate 2026 “We Are Family” · Ask the Expert “R and SAS Working Seamlessly Together”
- **Papers** — PharmaSUG 2025 AP-141 (PROC GATEWAY) · MWSUG 2024 BB-093 (PROC PYTHON)

> Point to docs/, demos/ and practices/ in the package.
