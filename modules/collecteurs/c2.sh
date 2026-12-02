#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"
. "$(dirname "$0")/../i18n/verdict.sh"
TBL=$(dpkg-query -Wf '${db:Status-Abbrev}\t${Installed-Size}\t${Package}\t${binary:Summary}\n' 2>/dev/null | awk -F'\t' '$1~/^ii/')
NI=$(echo "$TBL" | grep -c .); TOT=$(format_nombre "$(echo "$TBL" | awk -F'\t' '{s+=$2}END{printf "%.1f",s/1048576}')")
MAN=$(apt-mark showmanual | wc -l); HOLD=$(apt-mark showhold | wc -l); BRK=$(dpkg --audit 2>/dev/null | grep -c .); RC=$(dpkg -l | grep -c '^rc')
AUTO=$((NI-MAN))
BIG=$(echo "$TBL" | sort -t$'\t' -k2 -nr | head -10 | awk -F'\t' '{printf "%d\t%s\t%.0f\t%s\n",NR,$3,$2/1024,$4}')
BIG2=""
while IFS=$'\t' read -r i nom mo sum; do
  [ -z "$nom" ] && continue
  role=$(vrole "$nom" "$sum")
  U=$(tr_cle "c2.pkg.$nom"); [ "$U" = "c2.pkg.$nom" ] && U=$(tr_cle c2.conduite.inconnu) && K=c2.conduite.inconnu || K=""
  if dpkg --audit 2>/dev/null | grep -q "$nom"; then K=c2.conduite.casse; elif apt-mark showmanual | grep -qx "$nom"; then K=c2.conduite.volontaire; elif apt-mark showauto | grep -qx "$nom"; then K=c2.conduite.auto; else K=c2.conduite.mal_installe; fi
  [ "$U" = "$(tr_cle c2.conduite.inconnu)" ] && U=$(tr_cle c2.conduite.inconnu)
  VL=$(vline pkg "$nom"); [ -n "$VL" ] && VL="${NL}   $VL" || VL=""
  BIG2="$BIG2${NL}$(tr_cle c2.big.ligne i="$i" nom="$nom" mo="$mo" role="$role")${NL}   $U${NL}   $(tr_cle $K | sed "s/NOM/$nom/g")${VL}${NL}"
done <<< "$BIG"
BIG2="${NL}$(tr_cle c2.lourds.pourquoi)${NL}   $V_LEG${NL}${BIG2%$NL}"
O=$(tr_cle c2.observations ni="$NI" tot="$TOT" man="$MAN" auto="$AUTO" hold="$HOLD" brk="$BRK" rc="$RC" big="$BIG2")
if [ $BRK -gt 0 ]; then HL=brk; elif [ $HOLD -gt 0 ]; then HL=hold; else HL=ok; fi
case $HL in
 brk) R=$(tr_cle c2.verdict.brk); X=$(tr_cle c2.xu.brk);;
 hold) R=$(tr_cle c2.verdict.hold); X=$(tr_cle c2.xu.hold hold="$HOLD");;
 *) R=$(tr_cle c2.verdict.ok); X=$(tr_cle c2.xu.ok);;
esac
case $HL in brk) NV=2;; hold) NV=1;; *) NV=0;; esac
export NV X
j "$(tr_cle c2.comp)" "$O" "$R" "$(tr_cle c2.cmd)"
