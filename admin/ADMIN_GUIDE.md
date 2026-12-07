# Administrator guide — enabling PROC PYTHON, PROC R and PROC GATEWAY in SAS Viya

> Paths and option names below are the usual defaults. Always check them against the README files in your
> deployment (`$deploy/sas-bases/examples/sas-open-source-config/python/README.md` and `.../r/README.md`)
> and the SAS Help Center for your release.

## 1. The layers
| Layer | Python | R | Who |
|---|---|---|---|
| Install runtime + packages | SAS Configurator for Open Source (`sas-pyconfig`) | `sas-pyconfig` (R support) | Platform admin |
| Visible to SAS Compute (and CAS) | open-source-config overlay: mounts the volume, sets `PROC_PYPATH` | overlay: mounts the volume, sets `R_HOME` / `PROC_RPATH` | Platform admin |
| Allowed in Compute | `lockdown enable_ams=python;` in the compute server autoexec | see the PROC R configuration for your release | SAS admin |
| Allowed in CAS (PROC GATEWAY) | `extlang.xml` via `SAS_EXTLANG_SETTINGS` | same file, `LANGUAGE name="R"` | SAS admin |
| Who may use it | compute contexts per group, lockdown paths, network egress | same | SAS admin |
| Packages | central list in `sas-pyconfig`; project venvs (code or custom steps) | central list; project renv | Admin + project teams |

There is no single "PROC R on/off" option: R must be installed, visible to compute and allowed by the compute configuration.

## 2. Install Python and R with sas-pyconfig
```yaml
# $deploy/site-config/sas-pyconfig/change-configuration.yaml (excerpt)
global:
  enabled: true
  python_enabled: true
  r_enabled: true
```
Add packages to the Python and R package lists (for example `pandas pyarrow requests matplotlib` and
`dplyr ggplot2 survival nlme mmrm haven arrow jsonlite logger renv`), rebuild and apply, then run the job:
```bash
kubectl -n <ns> create job sas-pyconfig-manual --from=cronjob/sas-pyconfig
kubectl -n <ns> logs -f job/sas-pyconfig-manual
```

## 3. Make the runtimes visible and allowed in Compute
Apply the Python and R overlays from the `sas-open-source-config` README files. Allow PROC PYTHON in the
compute server autoexec (Environment Manager > Configuration > Compute service > `autoexec_code`, or a
specific compute context): `lockdown enable_ams=python;`. Check with `lockdown list;` and `admin/DA1_admin_checks.sas`.

## 4. Allow Python and R in CAS (PROC GATEWAY)
CAS reads its policy from the file in `SAS_EXTLANG_SETTINGS`. Without it every user gets
*"not authorized to execute programs written in external languages"*. See `extlang_lab.xml` (lab only).

## 5. Project environments and point-and-click
- Users can create project Python environments with the SAS Studio custom steps from
  github.com/sassoftware/sas-studio-custom-steps: **Python - Create a Virtual Environment**,
  **Python - Switch Environments**, **Python - Generate Requirements**.
- Since version 3.0.0 of *Create a Virtual Environment* the step can install local `.whl` files from a
  folder on the SAS Server file system (not SAS Content) — useful for air-gapped servers.
- Decide as admin: may users change `PROC_PYPATH`? Which folders may hold venvs and wheels (lockdown paths)?
  Is there an internal PyPI mirror? Where do the custom steps live in SAS Content (shared folder)?

## 6. Troubleshooting
| Symptom | Likely cause | Fix |
|---|---|---|
| PROC PYTHON / R not available or blocked | not enabled / lockdown | overlay + `lockdown enable_ams=python;` |
| `ModuleNotFoundError` / `there is no package called` | package not in active environment | sas-pyconfig list or project env |
| `WARNING: ignoring environment value of R_HOME` | R uses its compiled-in R_HOME | informational |
| `not authorized to execute programs written in external languages` | no extlang.xml for CAS | create it, new CAS session |
| venv step fails on wheels | wheels built for another Python version/platform | `pip download` with the server's Python |
