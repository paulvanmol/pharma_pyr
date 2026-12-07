# pharma_pyr — Extending SAS Viya with Python & R (Life Sciences)

Two half-day workshops (2 × 3.5 h) on **PROC PYTHON** and **PROC R** in SAS Viya for pharma / life-sciences
customers. Built on [paulvanmol/opensource-integration](https://github.com/paulvanmol/opensource-integration),
with its combined demo split into separate Python (Session A) and R (Session B) topics.

Every topic: **theory (10–15 min) → instructor demo (10–15 min) → practice (10–15 min) → quiz/poll → recap & conclusion**.

## Quick start
1. Copy or clone this folder to `$HOME/pharma_pyr`.
2. Edit `setup/00_config.sas` for the customer (sponsor, therapeutic area, drug, internet on/off).
3. Run `setup/00_env_check.sas` and `setup/01_create_adam.sas`.
4. Instructor only: `setup/02_prepare_wheels.sas` (local wheels for topic 5), `setup/00_git_clone.sas` (reference repo).

## Agenda
| Session A — PROC PYTHON | Demo (`demos/`) | Practice (`practices/`) |
|---|---|---|
| T1 Context: IML/RLANG, SASPy, SASkernel, SWAT, PROC PYTHON, PROC GATEWAY, PROC R | — | quiz |
| T2 Fundamentals & callbacks | DP1 | P1 |
| T3 REST APIs & JSON | DP2 | P2 |
| T4 Graphics & external scripts | DP3 | P3 |
| T5 Python environments: code & point-and-click (custom steps, local wheels) | DP5 (+ DP4 code) | P5 |

| Session B — PROC R and cross-language | Demo | Practice |
|---|---|---|
| T6 Fundamentals & callbacks | DR1 | R1 |
| T7 Clinical graphics: ggplot2 & Kaplan-Meier | DR2 | R2 |
| T8 Models, external R scripts & flows | DR3 | R3 |
| T9 Big data transfer | DB1 | quiz |
| T10 Administration | DA1 (+ optional D2 renv, D3 PROC GATEWAY) | quiz |
| T11 Troubleshooting & pitfalls | — | P4 or R4 |
| Take-home | — | C1 (Python capstone), R5 (SAS + Python + R) |

## Folders
| Folder | Content |
|---|---|
| `setup/` | config, git clone, environment check, synthetic ADaM, wheel preparation |
| `python/`, `r/` | demo programs, starter programs, helpers.py, R scripts |
| `bigdata/`, `admin/` | big data demo; admin guide, admin checks, PROC GATEWAY, lab extlang.xml |
| `demos/` | **instructor** demo scripts in Markdown (purpose, preparation, script, expected results, talking points, troubleshooting, full program) |
| `practices/` | **participant** practices in Markdown (tasks by level, folded solutions, hints, starter program) |
| `docs/` | PITFALLS.md, CUSTOMIZE.md |
| `slides/` | slides.md — Markdown version of the deck |
| `data/`, `wheels/` | synthetic openFDA sample; local wheel files |

Not yet verified end-to-end in a lab: check `SAS.show()`, the PARQUET engine (DB1), interpreter switching
(DP4/DP5/P5), renv (D2) and extlang.xml (D3) before delivery.
