#!/bin/bash
source "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/../i18n/langues.sh"
T=$(format_nombre "$(LC_NUMERIC=C awk '/MemTotal/{printf "%.1f",$2/1048576}' /proc/meminfo)")
D=$(format_nombre "$(awk '/MemAvailable/{printf "%.1f",$2/1048576}' /proc/meminfo)")
P=$(awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{printf "%d",(t-a)*100/t}' /proc/meminfo)
I=${T%%[.,]*}
if [ "$I" -ge 16 ]; then LV=3; elif [ "$I" -ge 8 ]; then LV=2; elif [ "$I" -ge 4 ]; then LV=1; else LV=0; fi
if [ "$P" -lt 50 ]; then PL=0; elif [ "$P" -lt 85 ]; then PL=1; else PL=2; fi

T_COMP=$(tr_cle "a2.comp")
T_CMD=$(tr_cle "a2.cmd")
Q=$(tr_cle "a2.quantite.$LV")
O=$(tr_cle "a2.observations" t="$T" q="$Q" p="$P" d="$D")
R=$(tr_cle "a2.verdict.$PL")
M=$(tr_cle "a2.marge" p="$P")
if grep -q "zram" /proc/swaps 2>/dev/null || [ -e /dev/zram0 ]; then
  ZTXT=$(tr_cle "a2.zram.ok")
elif [ "$I" -le 8 ]; then
  ZTXT=$(tr_cle "a2.zram.conseil" t="$T")
else
  ZTXT=$(tr_cle "a2.zram.non_requis" t="$T")
fi
O="$O

$M

$ZTXT"

T_COMP=$(printf '%s' "$T_COMP" | python3 -c "import json,sys; print(json.dumps(sys.stdin.read()))")
O=$(printf '%s' "$O" | python3 -c "import json,sys; print(json.dumps(sys.stdin.read()))")
R=$(printf '%s' "$R" | python3 -c "import json,sys; print(json.dumps(sys.stdin.read()))")
T_CMD=$(printf '%s' "$T_CMD" | python3 -c "import json,sys; print(json.dumps(sys.stdin.read()))")

printf '{"comprendre":%s,"observations":%s,"resultat":%s,"informations_techniques":{"total":"%s","libre":"%s","pourcentage":%s},"niveau":%s}\n' "$T_COMP" "$O" "$R" "$T" "$D" "$P" "$PL"
