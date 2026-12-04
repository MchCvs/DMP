j(){ python3 - "$@" <<'P'
import sys,json,os
c,o,r,t=sys.argv[1:5]
x=os.environ.get("X","").strip()
if x: r=r+". "+x
nv_raw = os.environ.get("NV", "").strip()
NV = int(nv_raw) if nv_raw.isdigit() else 3
d={"comprendre":c,"observations":o,"resultat":r,"niveau":NV,"informations_techniques":{"cmd":t+{"en":" (DMP only)","de":" (nur DMP)","es":" (solo DMP)"}.get(os.environ.get("DMP_LANG","fr")," (DMP uniquement)")}}
ch=os.environ.get("CHARGE","").strip()
if ch.isdigit(): d["informations_techniques"]["charge"]=int(ch)
p=os.environ.get("POSS","").strip()
if p: d["possibilities"]=json.loads(p)
print(json.dumps(d,ensure_ascii=False))
P
}

fmt_taille(){ echo "$1" | sed -E 's/^([0-9.,]+)([KMGT])$/\1 \2o/; s/\./,/; s/ Ko/ Ko/'; }

# Formate un nombre selon la langue : virgule en fr/de, point en en.
format_nombre() {
  local n="$1"
  if [ "${DMP_LANG:-fr}" = "fr" ] || [ "${DMP_LANG:-fr}" = "de" ] || [ "${DMP_LANG:-fr}" = "es" ]; then
    echo "$n" | tr . ,
  else
    echo "$n"
  fi
}
