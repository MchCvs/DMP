j(){ python3 - "$@" <<'P'
import sys,json
c,o,r,t=sys.argv[1:5]
print(json.dumps({"comprendre":c,"observations":o,"resultat":r,"informations_techniques":{"cmd":t+" (DMP uniquement)"}},ensure_ascii=False))
P
}
