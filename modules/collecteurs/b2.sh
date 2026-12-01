#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
read -r _ a b c d e f g _ < /proc/stat; t1=$((a+b+c+d+e+f+g)); i1=$((d+e)); sleep 1
read -r _ a b c d e f g _ < /proc/stat; t2=$((a+b+c+d+e+f+g)); i2=$((d+e))
dt=$((t2-t1)); [ $dt -le 0 ] && dt=1; P=$(( (dt-(i2-i1))*100/dt ))
RAW=$(ps -eo pcpu,comm --sort=-pcpu --no-headers | grep -v '^ *[0-9.]* *ps$' | head -3)
TOP=""
while read -r cpu nom; do [ -z "$nom" ] && continue; TOP="$TOP${NL}$(tr_cle b2.top.ligne nom="$nom" cpu="$cpu")"; done <<< "$RAW"
if [ $P -ge 85 ]; then PL=2; elif [ $P -ge 50 ]; then PL=1; else PL=0; fi
O=$(tr_cle b2.observations p="$P" top="$TOP")
R=$(tr_cle b2.verdict.$PL)
X=$(tr_cle b2.xu.$PL)
export NV=$PL X
export CHARGE=$P; j "$(tr_cle b2.comp)" "$O" "$R" "/proc/stat, ps"
