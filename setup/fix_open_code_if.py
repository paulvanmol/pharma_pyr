"""
fix_open_code_if.py - wrap open-code %IF ... %THEN <statement>; in %DO; ... %END;
Run from the folder that contains pharma_pyr:   python fix_open_code_if.py pharma_pyr
Patches .sas and .md files (the demo/practice Markdown embeds the programs).
Lines that already use %THEN %DO are left unchanged, so the script is rerunnable.
"""
import re, sys, pathlib

root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "pharma_pyr")
pat = re.compile(r'(%if\b[^;\n]*?%then)\s+(?!%do\b)(%(?:include|let|put)\b[^;\n]*;)', re.I)

changed = 0
for f in list(root.rglob("*.sas")) + list(root.rglob("*.md")):
    txt = f.read_text(encoding="utf-8")
    new, n = pat.subn(r'\1 %do; \2 %end;', txt)
    if n:
        f.write_text(new, encoding="utf-8")
        changed += n
        print(f"{f}: {n} fix(es)")
print(f"Total: {changed} statement(s) wrapped in %DO; ... %END;")
