#!/bin/bash
. "$(dirname "$0")/../i18n/langues.sh"
T_COMP=$(tr_cle "e3_3.comp")
T_CMD=$(tr_cle "e3_3.cmd")
O=$(tr_cle "e3_3.observations")
T_R=$(tr_cle "e3_3.resultat")

T_COMP=$(printf '%s' "$T_COMP" | python3 -c "import json,sys; print(json.dumps(sys.stdin.read()))")
O=$(printf '%s' "$O" | python3 -c "import json,sys; print(json.dumps(sys.stdin.read()))")
T_R=$(printf '%s' "$T_R" | python3 -c "import json,sys; print(json.dumps(sys.stdin.read()))")
T_CMD=$(printf '%s' "$T_CMD" | python3 -c "import json,sys; print(json.dumps(sys.stdin.read()))")

printf '{"comprendre":%s,"observations":%s,"resultat":%s,"niveau":3,"informations_techniques":{"cmd":%s,"records":10,"status":"available"}}\n' "$T_COMP" "$O" "$T_R" "$T_CMD"
