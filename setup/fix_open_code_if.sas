/* Wrap open-code %IF ... %THEN <statement>; in %DO; ... %END;
   in every .sas and .md file under $HOME/pharma_pyr.
   Rerunnable: lines that already have %THEN %DO are left unchanged.
   Set DRY_RUN = True first to only list what would change. */
proc python;
submit;
import re, os, pathlib

DRY_RUN = False
root = pathlib.Path(os.environ["HOME"]) / "pharma_pyr"
root = pathlib.Path("/mnt/viya-share/data/pharma_pyr")

P = chr(37)   # percent sign, so no macro keywords appear literally in the code
pat = re.compile(
    "(" + P + r"if\b[^;\n]*?" + P + r"then)\s+(?!" + P + r"do\b)"
    "(" + P + r"(?:include|let|put)\b[^;\n]*;)",
    re.I)
repl = r"\1 " + P + "do; " + r"\2 " + P + "end;"

total = 0
for f in sorted(list(root.rglob("*.sas")) + list(root.rglob("*.md"))):
    txt = f.read_text(encoding="utf-8")
    new, n = pat.subn(repl, txt)
    if n:
        total += n
        print(f"{f.relative_to(root)}: {n} fix(es)")
        if not DRY_RUN:
            f.write_text(new, encoding="utf-8")
print(f"Total: {total} statement(s) {'would be ' if DRY_RUN else ''}wrapped in " + P + "DO; ... " + P + "END;")
print("Root folder:", root)
endsubmit;
run;