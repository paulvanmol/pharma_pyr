# Practice P5 — Python virtual environment with point-and-click

| Topic | Duration | Starter program | After |
|---|---|---|---|
| T5 | 15 min | `python/P5_check_venv.sas` | DP5 |

**Goal:** Build a SAS Studio flow with custom steps that creates a project venv, uses it, documents it and switches back — without writing environment code.

Levels: 🟢 Starter · 🟡 Core · 🔴 Stretch (optional / take-home). Try first, then open the solution.

## Tasks
### 🟢 Starter — P5.1 Find or upload the steps
In the Steps pane look for **Python - Create a Virtual Environment**, **Python - Switch Environments** and **Python - Generate Requirements** (shared folder from the instructor). Not there? Download the `.step` files from github.com/sassoftware/sas-studio-custom-steps and upload them to **My Folder**.

### 🟡 Core — P5.2 Build the flow
New > Flow, then connect:
   1. Create a Virtual Environment — path `/home/<you>/venvs/my_project`, requirements `tabulate`, keep system-site packages checked
   2. Switch Environments — to the same path
   3. Python Program — paste `python/DP5_python_program_step.py`
   4. Generate Requirements — `/home/<you>/venvs/my_project_requirements.txt`
   5. Switch Environments — back to the original environment

   Run the flow and read the log of every node.

<details><summary>Solution</summary>

Expected: venv folder created; the Python Program log shows an interpreter under `venvs/my_project` and `tabulate OK`; the requirements file lists pinned versions; after the last step `python/P5_check_venv.sas` shows the original interpreter again.

</details>

### 🟡 Core — P5.3 Verify in code
Run `python/P5_check_venv.sas`. Which interpreter is active now? Which environments exist in `&venv_root`?

### 🔴 Stretch — P5.4 Install from local wheels
Create a second venv `my_project_offline` with **Install local Python packages** checked and the folder `…/pharma_pyr/wheels` (prepared by the instructor). Leave the requirements field empty. Check that `pyreadstat` imports.

<details><summary>Solution</summary>

If installation fails with *"not a supported wheel on this platform"*, the wheels were downloaded for another Python version or OS — download them with the server's Python (`setup/02_prepare_wheels.sas`).

</details>

### 🔴 Stretch — P5.5 Reuse the blueprint
Create a third venv using the requirements file from P5.2 as input. Why is this useful for validation?

<details><summary>Solution</summary>

The requirements file pins exact versions; the same file rebuilds the same environment in test and production and documents what was used.

</details>

## Hints
- Every custom step has an **About** tab that documents its parameters
- Use a path on the file system (not SAS Content) for the venv and for the wheels folder
- Switching interpreters must be allowed in the compute context — ask the instructor if the interpreter does not change

## Starter program
```sas
/*====================================================================
  PRACTICE P5 - Point-and-click virtual environment: verification (15 min)
  The practice itself is done in a SAS Studio FLOW with custom steps -
  see practices/P5_venv_point_and_click.md. Run this program afterwards
  to confirm what the SAS session is using now.
====================================================================*/
%if not %symexist(wsroot) %then %do; %include "%sysget(HOME)/pharma_pyr/setup/00_config.sas"; %end;

%macro showpypath;
  %if %sysfunc(sysexist(PROC_PYPATH)) %then %do; %put NOTE: PROC_PYPATH=%sysget(PROC_PYPATH); %end;
  %else %put NOTE: PROC_PYPATH is not set in this session;
%mend;
%showpypath

proc python;
submit;
import sys, os
print("Interpreter:", sys.executable)
print("Virtual env:", sys.prefix != getattr(sys, "base_prefix", sys.prefix))
root = SAS.symget("venv_root")
if os.path.isdir(root):
    print("Environments in", root, ":", sorted(os.listdir(root)))
endsubmit;
run;
```
