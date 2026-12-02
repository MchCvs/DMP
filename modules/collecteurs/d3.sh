#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C; S=0
. "$(dirname "$0")/../i18n/langues.sh"
read DF DP <<< $(df -h --output=avail,pcent / | tail -1); DF=$(fmt_taille "$DF"); [ ${DP%\%} -lt 75 ] && { E1="✅"; S=$((S+1)); } || E1="🟡"
MA=$(awk '/MemAvailable/{a=$2}/MemTotal/{t=$2}END{printf "%d %.1f",a*100/t,a/1048576}' /proc/meminfo)
MP=${MA% *}
MG=$(format_nombre "${MA#* }")
[ $MP -ge 30 ] && { E2="✅"; S=$((S+1)); } || E2="🟡"
UP=$(apt list --upgradable 2>/dev/null | tail -n +2 | wc -l); [ $UP -eq 0 ] && { E3="✅"; S=$((S+1)); } || E3="🟡"
[ $UP -eq 0 ] && UPT=$(tr_cle d3.maj.tout) || UPT=$(tr_cle d3.maj.attente n="$UP")
{ systemctl is-active --quiet ufw || grep -qi "^ENABLED=yes" /etc/ufw/ufw.conf; } && { FW=$(tr_cle d3.fw.actif); E4="✅"; S=$((S+1)); } || { FW=$(tr_cle d3.fw.inactif); E4="🟡"; }
O=$(tr_cle d3.observations e1="$E1" df="$DF" dp="$DP" e2="$E2" mg="$MG" mp="$MP" e3="$E3" maj="$UPT" e4="$E4" fw="$FW" sujets=22)
O="$O${NL}${NL}$(tr_cle d3.resume sujets=22)"
R=$(tr_cle d3.verdict s="$S" total=4)
export X=$(tr_cle d3.x)
if [ "$S" -ge 4 ]; then NV=0; elif [ "$S" -ge 2 ]; then NV=1; else NV=2; fi
export NV
j "$(tr_cle d3.comp)" "$O" "$R" "$(tr_cle d3.cmd)"
