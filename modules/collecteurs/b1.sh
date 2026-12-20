#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
S=$(cut -d. -f1 /proc/uptime); J=$((S/86400)); H=$((S%86400/3600)); M=$((S%3600/60))
L=$(cut -d' ' -f1 /proc/loadavg); C=$(nproc); DEP=$(uptime -s); if [ "${DMP_LANG:-fr}" = "fr" ] || [ "${DMP_LANG:-fr}" = "de" ] || [ "${DMP_LANG:-fr}" = "es" ]; then DEP=$(echo "$DEP" | sed -E "s|^([0-9]{4})-([0-9]{2})-([0-9]{2})|\3/\2/\1|"); fi
if [ $J -ge 30 ]; then UL=long; elif [ $J -ge 7 ]; then UL=mid; else UL=new; fi
RB=""; [ -f /var/run/reboot-required ] && RB=1
if [ $J -gt 0 ]; then T=$(tr_cle b1.duree.jours j="$J" h="$H" m="$M"); else T=$(tr_cle b1.duree.heures h="$H" m="$M"); fi
O=$(tr_cle b1.observations t="$T" dep="$DEP" l="$L" c="$C")
if [ -n "$RB" ]; then
  NV=2
  R=$(tr_cle b1.verdict.reboot)
  X=$(tr_cle b1.xu.reboot)
else
  NV=0
  R=$(tr_cle b1.verdict.$UL)
  X=$(tr_cle b1.xu.$UL)
fi
export NV X
j "$(tr_cle b1.comp)" "$O" "$R" "uptime, /proc/uptime, /proc/loadavg"
