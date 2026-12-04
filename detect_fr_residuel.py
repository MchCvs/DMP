#!/usr/bin/env python3
"""
Détecte les valeurs non traduites dans en.json et de.json.
Critère : la valeur en/de est STRICTEMENT IDENTIQUE à la valeur fr.
"""
import json, sys
from pathlib import Path

def main():
    base = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("modules/i18n/langues")
    fr = json.loads((base / "fr.json").read_text(encoding="utf-8"))
    en = json.loads((base / "en.json").read_text(encoding="utf-8"))
    de = json.loads((base / "de.json").read_text(encoding="utf-8"))
    es = json.loads((base / "es.json").read_text(encoding="utf-8"))

    for loc, d in (("en", en), ("de", de), ("es", es)):
        print(f"\n{'='*60}")
        print(f"VALEURS NON TRADUITES DANS {loc.upper()}.JSON")
        print(f"{'='*60}")
        suspects = []
        for k, v in d.items():
            if k not in fr:
                continue
            fv = fr[k]
            if isinstance(v, str) and isinstance(fv, str) and v == fv:
                if len(fv.strip()) < 3:
                    continue
                if not any(c.isalpha() for c in fv):
                    continue
                suspects.append((k, fv))
        if not suspects:
            print("✅ Aucune valeur identique au français.")
        else:
            print(f"⚠️  {len(suspects)} clé(s) non traduite(s) :\n")
            for k, v in suspects:
                print(f"  ❌ {k}")
                print(f"     {v[:200]}{'...' if len(v) > 200 else ''}")
                print()
        print(f"\n>>> {len(suspects)} clé(s) à traduire en {loc}.")

if __name__ == "__main__":
    main()
