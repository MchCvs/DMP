#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"
F=$(ip route | awk '/default/{print $5;exit}')
[ -z "$F" ] && { j "$(tr_cle b5.comp_no)" "$(tr_cle b5.no_o)" "$(tr_cle b5.no_r)" "ip route"; exit; }
GW=$(ip route | awk '/default/{print $3;exit}'); IP=$(ip -4 -o addr show "$F" | awk '{print $4}' | head -1)
DNS=$(awk '/^nameserver/{print $2}' /etc/resolv.conf | head -2 | paste -sd, | sed 's/,/, /g')
KW=0; [ -d /sys/class/net/$F/wireless ] && KW=1
case "$F" in en*) N1=en;; wl*) N1=wl;; *) N1=other;; esac
case "$F" in *o[0-9]*) N2=onboard;; en*p*s*) N2=pci;; *) N2=none;; esac
SP=$(cat /sys/class/net/$F/speed 2>/dev/null); SQ=0
if [ -n "$SP" ] && [ "$SP" -gt 0 ] 2>/dev/null; then
 if [ "$SP" -ge 1000 ]; then SQ=3; elif [ "$SP" -ge 100 ]; then SQ=2; else SQ=1; fi
fi
S=/sys/class/net/$F/statistics
RB=$(cat $S/rx_bytes); TB=$(cat $S/tx_bytes); RP=$(cat $S/rx_packets); TP=$(cat $S/tx_packets)
ER=$(( $(cat $S/rx_errors)+$(cat $S/tx_errors) )); DR=$(( $(cat $S/rx_dropped)+$(cat $S/tx_dropped) ))
fmt_net(){ format_nombre "$(numfmt --to=iec --suffix=$(tr_cle b5.unite) "$1" | sed -E "s/([0-9])([KMGT]?[oB])/\1 \2/")"; }
RH=$(fmt_net $RB); TH=$(fmt_net $TB)
US=$(cut -d. -f1 /proc/uptime); UH=$((US/3600)); [ $UH -lt 1 ] && UH=1; UD=$((US/86400)); UHR=$((US%86400/3600))
MH=$(fmt_net $((RB/UH))); PH=$((RB/1048576))
if [ $RB -gt $((TB*3)) ]; then BL=dl; elif [ $TB -gt $RB ]; then BL=up; else BL=even; fi
pg(){ o=$(ping -c3 -i0.2 -W1 "$1" 2>/dev/null); L=$(echo "$o" | sed -n 's/.* \([0-9]*\)% packet loss.*/\1/p'); A=$(echo "$o" | sed -n 's#.*= [0-9.]*/\([0-9.]*\)/.*#\1#p'); }
pg "$GW"; GL=$L; GA=$A; pg 1.1.1.1; IL=$L; IA=$A
getent hosts debian.org >/dev/null 2>&1 && DN=1 || DN=0
TOT=$((RP+TP)); [ $TOT -lt 1 ] && TOT=1
PCT=$(format_nombre "$(awk -v d=$DR -v t=$TOT 'BEGIN{printf "%.2f",d*100/t}')")
LV=0; if [ "${GL:-0}" -ge 1 ] || [ "${IL:-0}" -ge 1 ] || [ "$ER" -gt 0 ]; then LV=2; elif [ "${GL:-0}" -gt 0 ] || [ "${IL:-0}" -gt 0 ]; then LV=1; fi
PF=/tmp/dmp-b5-drops; SK=first; DD=0; MN=0
if [ -f $PF ]; then read PD PT < $PF; if [ "$DR" -ge "$PD" ]; then MN=$(( ($(date +%s)-PT)/60 )); DD=$((DR-PD)); SK=delta; fi; fi
echo "$DR $(date +%s)" > $PF
if [ -z "$GL" ] || [ "$GL" = 100 ]; then ST=nobox
elif [ -z "$IL" ] || [ "$IL" = 100 ]; then ST=noinet
elif [ "$IL" -gt 0 ]; then ST=unstable
elif [ $DN = 0 ]; then ST=nodns
else ST=ok; fi
T_BYTE_UNUSED=1
qualite(){ a=${1%.*}; if [ "$a" -lt 30 ]; then tr_cle b5.qualite.excellent; elif [ "$a" -lt 100 ]; then tr_cle b5.qualite.correct; else tr_cle b5.qualite.lent; fi; }
test_txt(){
 if [ -z "$1" ] || [ "$1" = 100 ]; then tr_cle b5.test.aucune
 else tr_cle b5.test.reponse ms="$3" pertes="$1" q="$(qualite "$3")"; fi
}
case $N1 in en) NM=$(tr_cle b5.nm.en);; wl) NM=$(tr_cle b5.nm.wl);; *) NM=$(tr_cle b5.nm.autre);; esac
case $N2 in onboard) NM="$NM $(tr_cle b5.nm.onboard)";; pci) NM="$NM $(tr_cle b5.nm.pci)";; esac
case $SQ in 3) SQT=$(tr_cle b5.debit.excellent);; 2) SQT=$(tr_cle b5.debit.correct);; *) SQT=$(tr_cle b5.debit.lent);; esac
if [ $SQ -gt 0 ]; then SPT=$(tr_cle b5.debit.valeur v="$SP" q="$SQT"); else SPT=$(tr_cle b5.debit.nonmesurable); fi
case $LV in
 0) VD=$(tr_cle b5.verdict.zero);;
 1) VD=$(tr_cle b5.verdict.leger);;
 *) if [ "$KW" = 1 ]; then VD=$(tr_cle b5.verdict.fort box=$(tr_cle b5.verdict.box_wifi)); else VD=$(tr_cle b5.verdict.fort box=$(tr_cle b5.verdict.box_cable)); fi;;
esac
if [ "$SK" = delta ]; then SUIV=$(tr_cle b5.suivi.delta dd="$DD" mn="$MN"); else SUIV=$(tr_cle b5.suivi.premier); fi
QL="   • $(tr_cle b5.qualite.erreurs er=$ER)${NL}      $(tr_cle b5.qualite.erreurs_pourquoi)${NL}   • $(tr_cle b5.qualite.trames dr=$DR tot=$TOT pct=$PCT)${NL}      $(tr_cle b5.qualite.trames_quoi)${NL}      $(tr_cle b5.qualite.reelles gl=$GL il=$IL)${NL}      $(tr_cle b5.qualite.verdict verdict="$VD")${NL}      $SUIV"
if [ $KW = 1 ]; then K=$(tr_cle b5.type.wifi); else K=$(tr_cle b5.type.cable); fi
UT="$UD j $UHR h"
case $BL in dl) BAL=$(tr_cle b5.trafic.dl);; up) BAL=$(tr_cle b5.trafic.up);; *) BAL=$(tr_cle b5.trafic.equilibre);; esac
DNSTXT="${DNS:-$(tr_cle b5.dns.inconnu)}"
if [ $DN = 1 ]; then DNSOK=$(tr_cle b5.dns.ok); else DNSOK=$(tr_cle b5.dns.ko); fi
O="$(tr_cle b5.connexion f="$F" nm="$NM" k="$K" ip="$IP" gw="$GW" dns="$DNSTXT" spt="$SPT")${NL}${NL}$(tr_cle b5.trafic ut="$UT" rh="$RH" ph="$PH" rp="$RP" th="$TH" tp="$TP" mh="$MH" bal="$BAL")${NL}${NL}$(tr_cle b5.qualite.titre)${NL}${QL}${NL}${NL}$(tr_cle b5.tests box="$(test_txt "$GL" "$GL" "$GA")" internet="$(test_txt "$IL" "$IL" "$IA")" annuaire="$DNSOK")"
case $ST in
 nobox) R=$(tr_cle b5.nobox.titre); X=$(tr_cle b5.nobox.texte);;
 noinet) R=$(tr_cle b5.noinet.titre); X=$(tr_cle b5.noinet.texte);;
 unstable) R=$(tr_cle b5.instable.titre); X=$(tr_cle b5.instable.texte);;
 nodns) R=$(tr_cle b5.nodns.titre); X=$(tr_cle b5.nodns.texte);;
 *) R=$(tr_cle b5.saine.titre); X=$(tr_cle b5.saine.texte);;
esac
[ $LV -eq 1 ] && { R=$(tr_cle b5.surveiller.titre); X=$(tr_cle b5.surveiller.texte dr=$DR tot=$TOT pct=$PCT); }
[ $LV -eq 2 ] && { R=$(tr_cle b5.mauvaise.titre); X=$(tr_cle b5.mauvaise.texte dr=$DR pct=$PCT er=$ER); if [ "$KW" = 1 ]; then X="$X $(tr_cle b5.mauvaise.wifi)"; else X="$X $(tr_cle b5.mauvaise.cable)"; fi; }
export NV=$LV X
j "$(tr_cle b5.comp)" "$O" "$R" "ip route, ping, /sys/class/net"
