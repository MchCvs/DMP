# Lit une clé dans langues/<langue>.json, repli sur le français.
# Cache en mémoire (tableau associatif Bash) pour éviter de relancer Python à chaque clé.
declare -gA _DMP_TR=()
_DMP_TR_LANG=""

_dmp_load_lang() {
  local L="${DMP_LANG:-fr}"
  local dir="$(dirname "${BASH_SOURCE[0]}")/langues"
  [ -f "$dir/$L.json" ] || L=fr
  [ "$_DMP_TR_LANG" = "$L" ] && return 0
  _DMP_TR=()
  eval "$(python3 - "$dir/$L.json" "$dir/fr.json" << 'PY'
import json, sys, shlex
d = json.load(open(sys.argv[1], encoding="utf-8"))
f = json.load(open(sys.argv[2], encoding="utf-8"))
merged = {**f, **{k: v for k, v in d.items() if v}}
for k, v in merged.items():
    print(f"_DMP_TR[{shlex.quote(k)}]={shlex.quote(str(v))}")
PY
)"
  _DMP_TR_LANG="$L"
}

tr_cle() {
  local cle="$1"; shift
  _dmp_load_lang
  local txt="${_DMP_TR[$cle]-$cle}"
  for kv in "$@"; do txt="${txt//\{${kv%%=*}\}/${kv#*=}}"; done
  printf '%s' "$txt"
}
_dmp_load_lang
