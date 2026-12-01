#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"
L=$(apt list --upgradable 2>/dev/null | tail -n +2); UP=$(echo "$L" | grep -c .); SU=$(echo "$L" | grep -ci security)
ST=/var/lib/apt/periodic/update-success-stamp; [ -f $ST ] && AG=$(( ($(date +%s)-$(stat -c %Y $ST))/86400 )) || AG=-1
SECL=$(tr_cle c1.type.secu); ORDL=$(tr_cle c1.type.ord)
LST=$( (echo "$L" | grep -i security; echo "$L" | grep -vi security) | grep . | head -15 | awk -v sec="$SECL" -v ord="$ORDL" -v f="$(tr_cle c1.ligne nom=%s ancien=%s nouveau=%s type=%s)" '{split($1,a,"/");o=$NF;sub(/\]/,"",o);s=($0~/[Ss]ecurity/)?sec:ord;printf f"\n",a[1],o,$2,s}')
if [ "$UP" -eq 0 ]; then
  O=$(tr_cle c1.ok)
else
  O=$(tr_cle c1.liste n="$UP" secu="$SU" liste="$LST")
fi
[ $AG -ge 0 ] && O="$O${NL}${NL}$(tr_cle c1.verif jours="$AG")"
[ $AG -ge 7 ] && O="$O $(tr_cle c1.verif.alerte)"
O="$O${NL}${NL}$(tr_cle c1.mode_emploi)"
if [ "$SU" -gt 0 ]; then NV=2; R=$(tr_cle c1.verdict.secu); X=$(tr_cle c1.xu.secu u="$SU")
elif [ "$UP" -gt 0 ]; then NV=1; R=$(tr_cle c1.verdict.ord); X=$(tr_cle c1.xu.ord)
else NV=0; R=$(tr_cle c1.verdict.ok); X=$(tr_cle c1.xu.ok); fi
export NV X
j "$(tr_cle c1.comp)" "$O" "$R" "$(tr_cle c1.cmd)"
