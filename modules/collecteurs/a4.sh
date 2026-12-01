#!/bin/bash
source "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/../i18n/langues.sh"
F=$(ip route | awk '/default/{print $5;exit}')
if [ -z "$F" ]; then export NV=2; j "$(tr_cle a4.comprendre)" "$(tr_cle a4.no_obs)" "$(tr_cle a4.no_verdict)" "ip route"; exit; fi
A=$(ip -4 -o addr show "$F" | awk '{print $4}' | head -1)
WL=""; [ -d /sys/class/net/$F/wireless ] && WL=1
if [ -n "$WL" ]; then K=$(tr_cle a4.type.wifi); XU=$(tr_cle a4.conseil.wifi)
else K=$(tr_cle a4.type.cable); XU=$(tr_cle a4.conseil.cable); fi
X=$(tr_cle a4.suffit xu="$XU")
O=$(tr_cle a4.observations k="$K" f="$F" a="$A")
R=$(tr_cle a4.verdict.ok)
pg(){ o=$(ping -c3 -i0.2 -W1 "$1" 2>/dev/null); L=$(echo "$o" | sed -n 's/.* \([0-9]*\)% packet loss.*/\1/p'); }
pg 1.1.1.1; NI=${L:-100}
if [ "$NI" -ge 100 ]; then NV=2; elif [ "$NI" -gt 0 ]; then NV=1; else NV=0; fi
export NV
export X
j "$(tr_cle a4.comprendre)" "$O" "$R" "ip route, ip addr"
