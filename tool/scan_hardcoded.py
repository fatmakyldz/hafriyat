#!/usr/bin/env python3
"""Ajan 0 — lib/ altında koda gömülü metin ve sayı taraması.

Metin (HATA): Türkçe harf / ₺ içeren dize; Text('…'), label:/title:/tooltip: gibi
alanlara doğrudan verilen harfli dize.
Sayı (UYARI): 0, 1, 2, -1, 0.0, 1.0, 0.5, 100 dışındaki sayısal sabitler.
Muaf: lib/l10n/ (üretilmiş), *tokens.dart (görsel ölçü), yorum satırları,
hata/assert mesajları, `3 =>` biçimli switch kolları,
satır sonunda `// l10n-ok` ya da `// num-ok` işareti olanlar.
Çıkış kodu: gömülü metin varsa 1.
"""
import pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent / "lib"
TR = re.compile(r"[çğıöşüÇĞİÖŞÜ₺]")
STR = re.compile(r"""(?<![A-Za-z0-9_])(?:r)?('(?:[^'\\\n]|\\.)*'|"(?:[^"\\\n]|\\.)*")""")
UI_FIELD = re.compile(r"""(?:Text|TextSpan|Tooltip|SnackBar)\(\s*(?:text:\s*)?['"][^'"]*[A-Za-z]|(?:label|title|tooltip|hintText|labelText|semanticLabel|message)\s*:\s*['"][^'"]*[A-Za-z]""")
NUM = re.compile(r"(?<![\w.$#'\"])-?\d+(?:\.\d+)?(?:e-?\d+)?(?![\w.])")
ALLOWED_NUM = {"0", "1", "2", "-1", "0.0", "1.0", "0.5", "100"}

def strip_comment(line: str) -> str:
    # dize dışındaki // yorumunu at
    out, q = [], None
    i = 0
    while i < len(line):
        c = line[i]
        if q:
            out.append(c)
            if c == "\\":
                out.append(line[i + 1:i + 2]); i += 2; continue
            if c == q: q = None
        else:
            if line.startswith("//", i): break
            if c in "'\"": q = c
            out.append(c)
        i += 1
    return "".join(out)

texts, nums = [], []
for path in sorted(ROOT.rglob("*.dart")):
    rel = path.relative_to(ROOT.parent)
    if "lib/l10n/" in str(rel): continue
    tokens_file = path.name.endswith("tokens.dart")
    in_block = False
    for n, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        s = raw.strip()
        if in_block:
            if "*/" in s: in_block = False
            continue
        if s.startswith("/*"):
            in_block = "*/" not in s; continue
        if s.startswith("//") or s.startswith("import ") or s.startswith("export ") or s.startswith("part "):
            continue
        code = strip_comment(raw)
        dev_message = re.search(r"(Error|Exception)\(|assert\(|debugPrint\(", code)
        if "l10n-ok" not in raw and not dev_message:
            strings = [m.group(1) for m in STR.finditer(code)]
            if any(TR.search(x) for x in strings) or UI_FIELD.search(code):
                texts.append(f"{rel}:{n}: {s}")
        switch_case = re.match(r"^\s*\d+\s*=>", code)
        if not tokens_file and "num-ok" not in raw and not switch_case:
            no_str = STR.sub("''", code)
            for m in NUM.finditer(no_str):
                if m.group(0) not in ALLOWED_NUM:
                    nums.append(f"{rel}:{n}: {s}")
                    break

print(f"Gömülü metin: {len(texts)}")
for t in texts: print("  HATA  " + t)
print(f"Gömülü sayı (uyarı): {len(nums)}")
for t in nums: print("  UYARI " + t)
sys.exit(1 if texts else 0)
