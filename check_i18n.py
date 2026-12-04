#!/usr/bin/env python3
"""
Vérifie la cohérence des fichiers de langue DMP.
Usage :
    python3 check_i18n.py                    # cherche fr/en/de.json dans le dossier courant
    python3 check_i18n.py /chemin/vers/dir   # cherche dans ce dossier
    python3 check_i18n.py fr.json en.json de.json  # chemins explicites
Sortie : 0 si tout est cohérent, 1 sinon.
"""
import json, re, sys
from pathlib import Path

PH = re.compile(r"\{[a-zA-Z0-9_]+\}")
EMOJI = re.compile(
    r"[\U0001F000-\U0001FAFF\u2600-\u27BF\u2B00-\u2BFF\uFE0F\u2705\u274C\u26AA\u26AB\u2B1B\u2B1C]"
)

def load(p):
    p = Path(p)
    if not p.exists():
        sys.exit(f"❌ Fichier introuvable : {p}")
    return json.loads(p.read_text(encoding="utf-8"))

def resolve_paths(args):
    if len(args) == 3:
        return [Path(a) for a in args]
    if len(args) == 1:
        base = Path(args[0])
    elif len(args) == 0:
        base = Path(".")
    else:
        sys.exit("Usage : check_i18n.py [dir] | check_i18n.py fr.json en.json de.json")
    files = []
    for loc in ("fr", "en", "de", "es"):
        for name in (f"{loc}.json", f"{loc}.JSON"):
            cand = base / name
            if cand.exists():
                files.append(cand)
                break
        else:
            sys.exit(f"❌ {loc}.json introuvable dans {base}")
    return files

def main():
    paths = resolve_paths(sys.argv[1:])
    print("Fichiers analysés :")
    for p in paths:
        print(f"  • {p.resolve()}")
    data = {loc: load(p) for loc, p in zip(("fr", "en", "de", "es"), paths)}
    fr, en, de, es = data["fr"], data["en"], data["de"], data["es"]
    ref = fr
    problems = 0

    print("\n" + "=" * 60)
    print("1) PARITÉ DES CLÉS (référence = fr)")
    print("=" * 60)
    for name, d in [("en", en), ("de", de), ("es", es)]:
        miss = sorted(set(ref) - set(d))
        extra = sorted(set(d) - set(ref))
        print(f"\n--- {name} ---")
        if miss:
            print(f"❌ manquantes ({len(miss)}) :")
            for k in miss:
                print(f"   {k}")
            problems += len(miss)
        else:
            print("✅ aucune clé manquante")
        if extra:
            print(f"➕ en trop ({len(extra)}) :")
            for k in extra:
                print(f"   {k}")
            problems += len(extra)
        else:
            print("✅ aucune clé en trop")

    print("\n" + "=" * 60)
    print("2) PLACEHOLDERS DIVERGENTS")
    print("=" * 60)
    ph_problems = 0
    for k in sorted(ref):
        if k in en and k in de and k in es:
            p = {n: set(PH.findall(d[k])) for n, d in (("fr", fr), ("en", en), ("de", de), ("es", es))}
            if not (p["fr"] == p["en"] == p["de"] == p["es"]):
                ph_problems += 1
                print(f"⚠️  {k}")
                for n in ("fr", "en", "de", "es"):
                    print(f"     {n}: {sorted(p[n])}")
    if not ph_problems:
        print("✅ aucun placeholder divergent")
    problems += ph_problems

    print("\n" + "=" * 60)
    print("3) EMOJIS DIVERGENTS")
    print("=" * 60)
    em_problems = 0
    for k in sorted(ref):
        if k in en and k in de and k in es:
            e = {n: set(EMOJI.findall(d[k])) for n, d in (("fr", fr), ("en", en), ("de", de), ("es", es))}
            if not (e["fr"] == e["en"] == e["de"] == e["es"]):
                em_problems += 1
                print(f"⚠️  {k}  fr={e['fr']} en={e['en']} de={e['de']} es={e['es']}")
    if not em_problems:
        print("✅ aucun emoji divergent")
    problems += em_problems

    print("\n" + "=" * 60)
    print("4) DOUBLONS (même texte, clés différentes)")
    print("=" * 60)
    for name, d in (("fr", fr), ("en", en), ("de", de), ("es", es)):
        seen = {}
        for k, v in d.items():
            if isinstance(v, str):
                seen.setdefault(v, []).append(k)
        dups = {v: ks for v, ks in seen.items() if len(ks) > 1}
        if dups:
            print(f"\n[{name}]")
            for v, ks in dups.items():
                print(f"  {ks}")
                print(f"     → {v!r}")
        else:
            print(f"[{name}] ✅ aucun doublon")

    print("\n" + "=" * 60)
    print("RÉSUMÉ")
    print("=" * 60)
    if problems == 0:
        print("✅ Tout est cohérent (parité, placeholders, emojis).")
        sys.exit(0)
    else:
        print(f"❌ {problems} problème(s) structurel(s) détecté(s).")
        print("   (les doublons sont listés à part, à toi de juger)")
        sys.exit(1)

if __name__ == "__main__":
    main()
