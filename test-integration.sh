#!/bin/bash
# Contrôle de non-régression DMP : collecteurs, niveaux, pages, syntaxe
DMP_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT="${DMP_PORT:-8765}"
ERR=0
echo "🧪 Syntaxe des scripts"
for f in "$DMP_ROOT"/modules/collecteurs/*.sh "$DMP_ROOT"/modules/i18n/*.sh "$DMP_ROOT"/modules/i18n/*/*.sh; do
  bash -n "$f" 2>/dev/null || { echo "❌ syntaxe : $f"; ERR=1; }
done
echo "🧪 Pages"
for p in menu tableau-bord verification-sante aide a1 a2 a3 a4 a5 a6 a7 a8 a9 b1 b2 b3 b4 b5 b6 b7 b8 b9 c1 c2 c3 c4 c5 c6 c7 c8 c9 c10 c11 c12 d1 d2 d3 d4 e1-analyse e2-resume e3-score e4-rapport e5-graphiques f1-1 f1-2 f1-3 f2-extensions f3-f4; do
  code=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:$PORT/$p.html")
  [ "$code" = 200 ] || { echo "❌ page $p : $code"; ERR=1; }
done
echo "🧪 Niveaux des collecteurs"
for k in a1 a2 a3 a4 a5 a6 a7 a8 a9 b1 b2 b3 b4 b5 b6 b7 b8 b9 c1 c2 c3 c4 c5 c6 c7 c8 c9 c10 c11 c12 d1 d2 d3 d4 e1 e2 e3_1 e3_2 e3_3 e4_1 e4_2 e4_3 e5 f1_1 f1_2 f1_3 f2_1 f2_2 f2_3 f3 f4; do
  for l in fr en de es; do
  n=$(curl -s "http://localhost:$PORT/api/$k?lang=$l" | jq -r '.niveau' 2>/dev/null)
  case "$n" in 0|1|2|3) ;; *) echo "❌ niveau $k $l : '$n'"; ERR=1;; esac
  done
done
echo "🧪 Cohérence de la version"
V=$(cat "$DMP_ROOT/modules/VERSION" 2>/dev/null)
R=$(grep -o 'dmp_[0-9][0-9.]*-[0-9]*_all\.deb' "$DMP_ROOT/README.md" | head -1 | sed 's/dmp_\(.*\)-[0-9]*_all\.deb/\1/')
[ -n "$R" ] && [ "$V" = "$R" ] || { echo "❌ README ($R) et VERSION ($V) diffèrent"; ERR=1; }
echo "🧪 Persistance SQLite (/api/storage)"
python3 - "$PORT" <<'EOF' || { echo "❌ /api/storage a échoué"; ERR=1; }
import sys, json, sqlite3, urllib.request
from pathlib import Path
port = sys.argv[1]
base = "http://" + "127.0.0.1" + ":" + port + "/api/storage"
db = Path.home() / ".local" / "share" / "dmp" / "dmp-history.db"
orig = None
if db.exists():
    with sqlite3.connect(db) as c:
        orig = c.execute("SELECT v, updated FROM kv WHERE k='dmp-hist'").fetchone()
try:
    payload = json.dumps({"key": "dmp-hist", "value": json.dumps([{"t": 9999999999999, "g": 99}])}).encode()
    req = urllib.request.Request(base, data=payload, headers={"Content-Type": "application/json"}, method="POST")
    res_post = json.loads(urllib.request.urlopen(req, timeout=5).read().decode())
    assert res_post.get("ok") is True
    res_get = json.loads(urllib.request.urlopen(base + "?key=dmp-hist", timeout=5).read().decode())
    assert res_get.get("ok") is True and "9999999999999" in (res_get.get("value") or "")
finally:
    if db.exists():
        with sqlite3.connect(db) as c:
            if orig is None: c.execute("DELETE FROM kv WHERE k='dmp-hist'")
            else: c.execute("REPLACE INTO kv (k, v, updated) VALUES ('dmp-hist', ?, ?)", (orig[0], orig[1]))
EOF
echo "🧪 Dictionnaires de langue"
for l in fr en de es; do
  python3 -m json.tool "$DMP_ROOT/modules/i18n/langues/$l.json" >/dev/null 2>&1 || { echo "❌ JSON invalide : $l.json"; ERR=1; }
done
python3 -c "import json,sys; d=json.load(open('$DMP_ROOT/modules/i18n/langues/en.json',encoding='utf-8')); sys.exit(1 if [k for k,v in d.items() if '\"' in v] else 0)" || { echo "❌ guillemets droits dans en.json"; ERR=1; }
[ "$ERR" = 0 ] && echo "✅ Tous les contrôles sont passés" || echo "⚠️ Des contrôles ont échoué"
for f in web/server/dmp_simple.py README.md CHANGELOG.md debian/dmp.1; do
  [ -s "$f" ] || { echo "❌ Fichier vide détecté : $f"; exit 1; }
done
exit $ERR
