# Troubleshooting and pitfalls — PROC PYTHON and PROC R

## Both languages
| Pitfall | Symptom | Fix |
|---|---|---|
| Column names are case-sensitive | `KeyError: 'SEX'` (Python), `NULL` / `object not found` (R) | Standardise right after `sd2df()`: Python `df.columns = df.columns.str.upper()`, R `names(df) <- toupper(names(df))`. Clinical (CDISC) data: UPPERCASE; otherwise choose lowercase — but be consistent. SASHELP tables are mixed case. |
| Macro variables are text | `TypeError`, wrong comparisons | `float(SAS.symget("x"))`, `as.numeric(symget("x"))` |
| RESTART clears everything | `NameError` / `could not find function` | define again, `source()` or `INFILE=` after every RESTART |
| Package missing | `ModuleNotFoundError` / `there is no package called` | check first (`importlib`, `requireNamespace()`), fall back, ask the admin or use a project environment |
| Non-ASCII characters in code | SUBMIT block split, odd syntax errors | save as UTF-8, replace smart quotes and long dashes |
| Whole table pulled into memory | slow, out of memory | reduce in SAS first (views, WHERE, KEEP), Parquet hand-off, keep very large data in CAS |
| Character lengths after `df2sd()` | `$32767` columns — **SAS Viya 2026.03 only, fixed since the May 2026 release** | check with PROC CONTENTS; on 2026.03 apply a LENGTH statement (appendix) |

## PROC PYTHON
| Pitfall | Symptom | Fix |
|---|---|---|
| SAS comment inside SUBMIT | `SyntaxError` | use `#` |
| Indentation | `IndentationError` | Python lines start in column 1 inside SUBMIT |
| Missing values | NaN vs `.`; integers with NaN become float | `isna()`, keep indicators missing |
| Headless server | display / backend errors | `matplotlib.use('Agg')` before importing pyplot |
| matplotlib 3.9+ | `labels=` error in `boxplot()` | `set_xticks()` + `set_xticklabels()` |
| New PROC_PYPATH ignored | `sys.executable` unchanged | `proc python restart;` |
| Local wheels fail to install | "not a supported wheel on this platform" | download wheels with the same Python version and platform as the server |
| rpy2 ≥ 3.5 (R Runner step) | `pandas2ri.activate()` deprecated | `with localconverter(pandas2ri.converter): ...` |

## PROC R
| Pitfall | Symptom | Fix |
|---|---|---|
| `png()` on a headless server | `X11 is not available` / `unable to start device PNG` | `png(..., type = "cairo")` or simply `rplot()` |
| `show()` row limit | only a few rows | `show(df, count = nrow(df))` or `df2sd()` + PROC PRINT |
| survminer / mmrm not on the image | `there is no package called` | base `survival` + ggplot2, `nlme`; ask the admin |
| Factors | unexpected codes / levels | convert to character before `df2sd()` |
| `R_HOME` warning on RESTART | `ignoring environment value of R_HOME` | informational |

## Appendix — `$32767` workaround (SAS Viya 2026.03 only)
```r
sas_length_stmt <- function(df, min_width = 1L) {
  char_cols <- names(df)[sapply(df, is.character)]
  if (length(char_cols) == 0) return("")
  parts <- sapply(char_cols, function(col)
    paste0(col, " $", max(max(nchar(df[[col]], type = "bytes"), na.rm = TRUE), min_width)))
  paste("length", paste(parts, collapse = " "), ";")
}
symput("my_lengths", sas_length_stmt(df))
df2sd(df, "work.my_ds_raw")
```
```sas
data work.my_ds;
  &my_lengths.          /* LENGTH before SET */
  set work.my_ds_raw;
run;
```
