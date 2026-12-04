#!/bin/bash
source "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/../i18n/langues.sh"
d=/sys/class/dmi/id
V=$(cat $d/board_vendor 2>/dev/null); N=$(cat $d/board_name 2>/dev/null); B=$(cat $d/bios_version 2>/dev/null); Y=$(cat $d/bios_date 2>/dev/null)
if [ -z "$V$N" ]; then j "$(tr_cle a6.comp_no)" "$(tr_cle a6.no_o)" "$(tr_cle a6.no_r)" "/sys/class/dmi/id"; exit; fi
yr=${Y##*/}; XA=""
if [[ "$yr" =~ ^[0-9]{4}$ ]]; then XA=$(( $(date +%Y) - yr )); fi
if [ -n "$XA" ]; then
 if [ "$XA" -le 1 ]; then AN=$(tr_cle a6.age.1 a="$XA"); else AN=$(tr_cle a6.age.n a="$XA"); fi
 XU=$(tr_cle a6.xu.age y="$yr" an="$AN")
else XU=$(tr_cle a6.xu.sans_age); fi
X=$(tr_cle a6.suffit xu="$XU")
Y_FMT="$Y"; if { [ "${DMP_LANG:-fr}" = "fr" ] || [ "${DMP_LANG:-fr}" = "de" ] || [ "${DMP_LANG:-fr}" = "es" ]; } && [[ "$Y" =~ ^[0-9]{2}/[0-9]{2}/[0-9]{4}$ ]]; then Y_FMT=$(echo "$Y" | awk -F/ '{printf "%s/%s/%s",$2,$1,$3}'); fi
O=$(tr_cle a6.observations n="$N" v="$V" b="$B" y="$Y_FMT")
R=$(tr_cle a6.verdict)
export NV=0
export X
j "$(tr_cle a6.comp)" "$O" "$R" "/sys/class/dmi/id"
