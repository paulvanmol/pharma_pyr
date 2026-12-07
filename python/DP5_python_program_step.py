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
