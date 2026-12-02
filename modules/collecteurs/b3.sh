#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
read T A ST SF <<< $(awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}/SwapTotal/{st=$2}/SwapFree/{sf=$2}END{printf "%.1f %.1f %.1f %.1f",t/1048576,a/1048576,st/1048576,(st-sf)/1048576}' /proc/meminfo)
T=$(format_nombre "$T")
A=$(format_nombre "$A")
ST=$(format_nombre "$ST")
SF=$(format_nombre "$SF")
P=$(awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{printf "%d",(t-a)*100/t}' /proc/meminfo)
RAW=$(ps -eo pmem,comm --sort=-pmem --no-headers | head -3)
TOP=""
while read -r mem nom; do [ -z "$nom" ] && continue; TOP="$TOP${NL}$(tr_cle b3.top.ligne nom="$nom" mem="$mem")"; done <<< "$RAW"
if [ $P -ge 85 ]; then PL=2; elif [ $P -ge 50 ]; then PL=1; else PL=0; fi
O=$(tr_cle b3.observations p="$P" t="$T" a="$A" top="$TOP" sf="$SF" st="$ST")
R=$(tr_cle b3.verdict.$PL)
X=$(tr_cle b3.xu.$PL)
export NV=$PL X
j "$(tr_cle b3.comp)" "$O" "$R" "/proc/meminfo, ps"
