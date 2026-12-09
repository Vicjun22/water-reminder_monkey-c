"""Valida os arquivos de textos: XML válido, mesmas chaves, mesmo escopo e mesmos
placeholders ($1$, $2$...) em todos os idiomas."""
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BASE = ROOT / "resources" / "strings" / "strings.xml"
LANGS = sorted(ROOT.glob("resources-*/strings/strings.xml"))
PH = re.compile(r"\$\d+\$")


def load(path):
    try:
        root = ET.parse(path).getroot()
    except ET.ParseError as e:
        sys.exit(f"ERRO: {path.relative_to(ROOT)} não é um XML válido: {e}")
    out = {}
    for s in root.iter("string"):
        sid = s.get("id")
        if sid in out:
            sys.exit(f"ERRO: {path.relative_to(ROOT)}: chave duplicada {sid}")
        out[sid] = (s.get("scope"), sorted(PH.findall(s.text or "")))
    return out


base = load(BASE)
errors = []
for path in LANGS:
    other = load(path)
    rel = path.relative_to(ROOT)
    for k in sorted(set(base) - set(other)):
        errors.append(f"{rel}: falta a chave {k}")
    for k in sorted(set(other) - set(base)):
        errors.append(f"{rel}: chave {k} não existe em inglês")
    for k in sorted(set(base) & set(other)):
        if base[k][0] != other[k][0]:
            errors.append(f"{rel}: {k} tem scope diferente do inglês")
        if base[k][1] != other[k][1]:
            errors.append(f"{rel}: {k} tem placeholders diferentes do inglês")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print(f"OK: {len(base)} chaves em {1 + len(LANGS)} idiomas.")
