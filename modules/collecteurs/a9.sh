#!/bin/bash
source "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/../i18n/langues.sh"
b=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -1)
if [ -z "$b" ]; then j "$(tr_cle a9.comp_no)" "$(tr_cle a9.no_o)" "$(tr_cle a9.no_r)" "/sys/class/power_supply"; exit; fi
P=$(cat $b/capacity); S=$(cat $b/status)
full=$(cat $b/energy_full 2>/dev/null || cat $b/charge_full 2>/dev/null); des=$(cat $b/energy_full_design 2>/dev/null || cat $b/charge_full_design 2>/dev/null)
WL=none; W=""
if [ -n "$full" ] && [ -n "$des" ] && [ "$des" -gt 0 ]; then W=$((full*100/des)); if [ $W -ge 80 ]; then WL=good; elif [ $W -ge 60 ]; then WL=mid; else WL=bad; fi; fi
case "$WL" in good) XU=$(tr_cle a9.usure.good w="$W");; mid) XU=$(tr_cle a9.usure.mid w="$W");; bad) XU=$(tr_cle a9.usure.bad w="$W");; *) XU=$(tr_cle a9.usure.inconnue);; esac
X=$(tr_cle a9.suffit xu="$XU" pourquoi="$(tr_cle a9.usure.pourquoi)")
case "$S" in
 Charging) ET=$(tr_cle a9.etat.charging);;
 Discharging) ET=$(tr_cle a9.etat.discharging);;
 Full) ET=$(tr_cle a9.etat.full);;
 *) ET=$(tr_cle a9.etat.inconnu);;
esac
O=$(tr_cle a9.observations p="$P" s="$ET")
R=$(tr_cle a9.verdict)
case "$WL" in good) NV=0;; mid) NV=1;; bad) NV=2;; *) NV=3;; esac
export NV X
j "$(tr_cle a9.comp)" "$O" "$R" "/sys/class/power_supply"
