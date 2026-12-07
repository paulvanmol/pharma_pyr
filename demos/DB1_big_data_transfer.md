# Demo DB1 — Moving larger data between SAS and open source

| Topic | Duration | Program | Source |
|---|---|---|---|
| T9 · Session B | 10 min | `bigdata/DB1_big_data_transfer_demo.sas` | new |

> Instructor demo. Participants watch; they practise in the next block.

## Purpose
Compare full sd2df, a reduced view and a Parquet hand-off in Python and R, and return results both ways.

## Preparation
- Check that the PARQUET LIBNAME engine is available
- Optionally raise nrows to 5,000,000

## Script
1. **Generate data** — 1M lab-like rows.
2. **Python timings** — sd2df full vs view vs Parquet; results back with df2sd and Parquet.
3. **R timings** — The same with arrow::read_parquet.
4. **Compare** — WORK.TIMINGS and PROC CONTENTS on the df2sd result.

## Expected results
- Reduced view and Parquet clearly faster than a full sd2df
- Character lengths correct (2026.03 returned $32767; fixed since May 2026)

## Talking points
- Move the question to the data: reduce first, columnar for volume, CAS (SWAT, PROC GATEWAY) for very large data

## If something goes wrong
- Parquet engine missing: show the timings for sd2df full vs view only

## Program
```sas
/*====================================================================
  DEMO DB1 - Moving larger data between SAS and Python / R    (10 min)
  sd2df on the full table | reduce in SAS first (view) | Parquet hand-off
  Verify in the lab that the PARQUET LIBNAME engine is available and
  that sd2df accepts a view.
====================================================================*/
%let nrows = 1000000;                         /* 5000000 for a stronger effect */
%let pqdir = %sysfunc(pathname(work))/pq;
options dlcreatedir;
libname pq parquet "&pqdir";
options nodlcreatedir;

data work.big;                                 /* 1M lab-like records */
  length USUBJID $8 PARAMCD $8;
  call streaminit(2026);
  do ID = 1 to &nrows;
    USUBJID  = cats('S', put(mod(ID, 50000), z6.));
    VISITNUM = mod(ID, 20) + 1;
    PARAMCD  = 'HBA1C';
    AVAL     = round(rand('normal', 7.5, 1), 0.1);
    output;
  end;
  drop ID;
run;

proc sql;                                      /* reduce in SAS first */
  create view work.big_v as select USUBJID, AVAL from work.big where VISITNUM = 20;
quit;

%let t0=%sysfunc(datetime());
data pq.big; set work.big; run;                /* columnar hand-off */
%let t_sas_pq=%sysevalf(%sysfunc(datetime()) - &t0);

proc python;
submit;
import time, os, glob
import pandas as pd, pyarrow as pa, pyarrow.parquet as pq
def timed(fn):
    t = time.perf_counter(); out = fn(); return out, round(time.perf_counter() - t, 2)
pqdir = SAS.symget("pqdir")
full, t_full = timed(lambda: SAS.sd2df("work.big"))
view, t_view = timed(lambda: SAS.sd2df("work.big_v"))
src = (glob.glob(os.path.join(pqdir, "big.parquet")) or glob.glob(os.path.join(pqdir, "big*")))[0]
pqdf, t_pq = timed(lambda: pq.read_table(src).to_pandas())
print(f"sd2df full : {len(full):>9,} rows {t_full:6.2f}s {full.memory_usage(deep=True).sum()/1e6:8.1f} MB")
print(f"sd2df view : {len(view):>9,} rows {t_view:6.2f}s")
print(f"parquet    : {len(pqdf):>9,} rows {t_pq:6.2f}s")
summ = pqdf.groupby("USUBJID", as_index=False)["AVAL"].mean().rename(columns={"AVAL": "MEANAVAL"})
_, t_back_pq = timed(lambda: pq.write_table(pa.Table.from_pandas(summ, preserve_index=False),
                                            os.path.join(pqdir, "py_out.parquet")))
_, t_back_df = timed(lambda: SAS.df2sd(summ, "work.py_out_df2sd"))
SAS.df2sd(pd.DataFrame({"LANGUAGE": "Python",
                        "METHOD": ["sd2df full", "sd2df view (reduced)", "parquet read",
                                   "df2sd summary", "parquet write summary"],
                        "SECONDS": [t_full, t_view, t_pq, t_back_df, t_back_pq]}), "work.py_timings")
endsubmit;
run;
data work.py_out_pq; set pq.py_out; run;

proc r;
submit;
library(arrow)
pqdir  <- symget("pqdir")
t_full <- system.time(full <- sd2df("work.big"))["elapsed"]
t_view <- system.time(view <- sd2df("work.big_v"))["elapsed"]
src    <- list.files(pqdir, pattern = "^big", full.names = TRUE)[1]
t_pq   <- system.time(pqdf <- as.data.frame(read_parquet(src)))["elapsed"]
df2sd(data.frame(LANGUAGE = "R", METHOD = c("sd2df full", "sd2df view (reduced)", "parquet read"),
                 SECONDS = round(c(t_full, t_view, t_pq), 2)), "work.r_timings")
endsubmit;
run;

data work.timings; set work.py_timings work.r_timings; run;
proc print data=work.timings noobs;
  title "Transfer timings - &nrows rows (SAS write to Parquet: %sysfunc(round(&t_sas_pq,0.01))s)";
run;
title;
proc contents data=work.py_out_df2sd varnum; run;   /* check lengths after df2sd */
```
