# Demo DP5 — Python virtual environments with point-and-click (SAS Studio custom steps)

| Topic | Duration | Tools | Source |
|---|---|---|---|
| T5 · Session A | 10 min | SAS Studio flow + custom steps | github.com/sassoftware/sas-studio-custom-steps |

> Instructor demo. Participants build the same flow in practice P5.

## Purpose
Create, use, document and leave a project-specific Python environment **without writing code**, using three
SAS Studio custom steps maintained on the sassoftware GitHub:

| Custom step | What it does |
|---|---|
| **Python - Create a Virtual Environment** | creates a venv in a path you choose (persistent if on the file system), installs packages from a space-delimited list or a `requirements.txt`, optionally keeps the system-site packages of the base Python, and — since version 3.0.0 — installs **local `.whl` files** from a folder on the SAS Server file system (not SAS Content) |
| **Python - Switch Environments** | activates a venv for the SAS session, or switches back to the original environment |
| **Python - Generate Requirements** | writes the packages of an environment to a `requirements.txt` for reproducibility |

These steps replace the older, deprecated "Python Virtual environments" steps. The local-wheel option targets
servers without internet access; see also the SAS Communities article *Installing Local Python Packages In SAS Viya*.

## Preparation (before class)
1. **Get the steps** — download the three `.step` files from the GitHub folders
   `Python - Create a Virtual Environment`, `Python - Switch Environments`, `Python - Generate Requirements`
   (or clone the repository with Git in SAS Studio).
2. **Upload** them to a shared SAS Content folder, e.g. `/Public/Custom Steps/Python` (Explorer > SAS Content >
   right-click folder > Upload). Participants then find them under **Steps > Shared** — or let them upload
   into **My Folder** as part of P5.
3. **Wheels (optional)** — run `setup/02_prepare_wheels.sas` to download `tabulate` and `pyreadstat` wheels into
   `&wsroot/wheels`. On an air-gapped server run `pip download` on a connected machine with the **same Python
   version and platform** and copy the folder.
4. Check the release requirements on the step's GitHub page (the latest version targets recent monthly
   releases) and that the compute context allows switching interpreters.
5. Dry-run the full flow once; delete the venv afterwards if you want to show creation live.

## Script
1. **New flow** — New > Flow. Open the Steps pane and find the three Python steps.
2. **Create a Virtual Environment** — drag it onto the canvas. Fill in:
   - Path: `/home/<user>/venvs/pharma_demo` (file system path = persistent)
   - Requirements: `tabulate pyreadstat` (or the path to a `requirements.txt`)
   - Keep **system-site packages** checked, so pandas from the base environment stays available
   - Optional: check **Install local Python packages** and select the folder `…/pharma_pyr/wheels`
3. **Switch Environments** — connect it after step 2 and point it to the same venv path.
4. **Python Program step** — connect it next and paste `python/DP5_python_program_step.py`. It prints the
   active interpreter and imports `tabulate`.
5. **Generate Requirements** — connect it and write `/home/<user>/venvs/pharma_demo_requirements.txt`.
6. **Switch Environments** (second copy) — switch back to the original environment.
7. **Run the flow**. Open the log of each node: venv created, interpreter switched, packages listed,
   requirements written, original environment restored.
8. **Show the requirements file** in Explorer — this is the blueprint for test/production and validation evidence.
9. **Compare with DP4** — the same work in ~60 lines of SAS/Python code.

Each step has an **About** tab: show it, it documents every parameter.

## Expected results
- A new folder `venvs/pharma_demo` with `bin/python3`
- Python Program step log: interpreter inside the venv, `tabulate OK`
- `pharma_demo_requirements.txt` with pinned versions
- After the last step, `python/P5_check_venv.sas` shows the original interpreter again

## Talking points
- Point-and-click lowers the barrier for programmers who do not want to manage venvs in code
- The flow itself is a **reproducible recipe**: save it next to the project and rerun in test/prod
- Local wheels solve the "no internet on the server" problem — but they must match the server's Python version
- Governance: the admin still decides whether interpreters may be switched and where venvs and wheels may live

## Python Program step code
```python
# DP5_python_program_step.py
# Paste into a "Python Program" step placed AFTER "Python - Switch Environments"
# in the point-and-click flow (DEMO DP5 / PRACTICE P5).
# Shows which interpreter is active and whether the venv packages are importable.
import sys, importlib

print("Active interpreter :", sys.executable)
print("In a virtual env   :", sys.prefix != getattr(sys, "base_prefix", sys.prefix))

for pkg in ["tabulate", "pyreadstat", "pandas"]:
    try:
        m = importlib.import_module(pkg)
        print(f"{pkg:12s} OK  {getattr(m, '__version__', 'n/a')}")
    except ImportError:
        print(f"{pkg:12s} not available in this environment")

try:
    from tabulate import tabulate
    adsl = SAS.sd2df("work.adsl")
    print(tabulate(adsl.groupby("TRT01P")["AGE"].describe().round(1), headers="keys"))
except Exception as e:
    print("Table preview skipped:", e)
```

## If something goes wrong
- **Steps not visible** — they are not uploaded, or uploaded to a folder you cannot read; check SAS Content
- **pip cannot reach PyPI** — use the local wheels option or an internal mirror
- **"not a supported wheel on this platform"** — wheels downloaded for another Python version/OS
- **Interpreter does not change** — the compute context does not allow switching; show DP4 slides instead
