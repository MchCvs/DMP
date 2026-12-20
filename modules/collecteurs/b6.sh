#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"
RUN=$(systemctl list-units --type=service --state=running --no-legend --plain 2>/dev/null | wc -l)
ENA=$(systemctl list-unit-files --type=service --state=enabled --no-legend 2>/dev/null | wc -l)
FL=$(systemctl --failed --type=service --no-legend --plain 2>/dev/null | awk '{print $1}')
UFL=$(systemctl --user --failed --type=service --no-legend --plain 2>/dev/null | awk '{print $1}')
fiche(){ local u=$1 sc=$2 D RS EX SI CA RO LOG
 D=$(systemctl $sc show -p Description --value "$u" 2>/dev/null); RS=$(systemctl $sc show -p Result --value "$u" 2>/dev/null)
 EX=$(systemctl $sc show -p ExecMainStatus --value "$u" 2>/dev/null); SI=$(systemctl $sc show -p StateChangeTimestamp --value "$u" 2>/dev/null)
 LOG=$(journalctl $sc -u "$u" -n 3 --no-pager -o cat 2>/dev/null | cut -c1-150 | sed 's/^/         /')
 case $RS in
  exit-code) CA=$(tr_cle b6.cause.code ex="$EX");;
  signal|core-dump) CA=$(tr_cle b6.cause.plante);;
  timeout) CA=$(tr_cle b6.cause.pas_repondu);;
  start-limit-hit) CA=$(tr_cle b6.cause.renonce);;
  dependency) CA=$(tr_cle b6.cause.dependance);;
  resources) CA=$(tr_cle b6.cause.ressources);;
  *) CA=$(tr_cle b6.cause.inconnue rs="${RS:-?}");;
 esac
 case $u in
  NetworkManager-wait-online*) RO=$(tr_cle b6.role.reseau_attente);;
  bluetooth*) RO=$(tr_cle b6.role.bluetooth);;
  cups*) RO=$(tr_cle b6.role.cups);;
  ModemManager*) RO=$(tr_cle b6.role.modem);;
  ssh*) RO=$(tr_cle b6.role.ssh);;
  apache2*|nginx*) RO=$(tr_cle b6.role.web);;
  smartmontools*|smartd*) RO=$(tr_cle b6.role.disques);;
  cron*) RO=$(tr_cle b6.role.cron);;
  casper-md5check*) RO=$(tr_cle b6.role.casper);;
  *) RO=$(tr_cle b6.role.autre d="${D:-?}");;
 esac
 local PRE="sudo "; [ -n "$sc" ] && PRE=""
 [ -z "$LOG" ] && LOG=$(tr_cle b6.journal.illisible u="$u")
 tr_cle b6.fiche u="$u" role="$RO" cause="$CA" depuis="${SI:-?}" journal="$LOG" sc="$sc" pre="$PRE"
}
NF=$(echo "$FL" | grep -c .); NUF=$(echo "$UFL" | grep -c .); FI=""
for u in $FL; do FI="$FI$(fiche $u)${NL}"; done
for u in $UFL; do FI="$FI$(fiche $u --user)${NL}"; done
IM=""
svc(){ systemctl cat "$1" >/dev/null 2>&1 || return; a=$(systemctl is-active "$1"); case $a in active) SK=active;; failed) SK=failed;; *) SK=other;; esac
 case $SK in active) e=$(tr_cle b6.etat.actif);; failed) e=$(tr_cle b6.etat.erreur);; *) e=$(tr_cle b6.etat.arrete);; esac
 IM="$IM${NL}$(tr_cle b6.svc.ligne nom="$2" unite="$1" etat="$e" pourquoi="$3")"
}
ls /sys/class/bluetooth/* >/dev/null 2>&1 && BT=1 || BT=0
ls -d /sys/class/net/*/wireless >/dev/null 2>&1 && WF=1 || WF=0
svc NetworkManager.service "$(tr_cle b6.svc.reseau.titre)" "$(tr_cle b6.svc.reseau.pourquoi)"
svc systemd-timesyncd.service "$(tr_cle b6.svc.heure.titre)" "$(tr_cle b6.svc.heure.pourquoi)"
svc cron.service "$(tr_cle b6.svc.cron.titre)" "$(tr_cle b6.svc.cron.pourquoi)"
svc ssh.service "$(tr_cle b6.svc.ssh.titre)" "$(tr_cle b6.svc.ssh.pourquoi)"
svc cups.service "$(tr_cle b6.svc.impression.titre)" "$(tr_cle b6.svc.impression.pourquoi)"
if [ $BT = 1 ]; then svc bluetooth.service "$(tr_cle b6.svc.bluetooth.titre)" "$(tr_cle b6.svc.bluetooth.pourquoi)"; else IM="$IM${NL}$(tr_cle b6.nondispo.bluetooth_titre)${NL}$(tr_cle b6.nondispo.bluetooth)"; fi
if [ $WF = 1 ]; then svc wpa_supplicant.service "$(tr_cle b6.svc.wifi.titre)" "$(tr_cle b6.svc.wifi.pourquoi)"; else IM="$IM${NL}$(tr_cle b6.nondispo.wifi_titre)${NL}$(tr_cle b6.nondispo.wifi)"; fi
T=$((NF+NUF))
if [ $T -eq 0 ]; then TL=0; elif [ $T -le 2 ]; then TL=1; else TL=2; fi
O=$(tr_cle b6.intro run="$RUN" ena="$ENA" t="$T" im="$IM")
[ $T -gt 0 ] && O="$O${NL}${NL}🚨 $(tr_cle b6.detail_titre)${NL}$FI"
JERR_RAW=$(journalctl -p 3 -b --no-pager -o cat 2>/dev/null | grep -Ev '^Failed to start app-gnome-.*\.scope' | grep .)
JERR_CNT=$(printf '%s
' "$JERR_RAW" | grep -c .)
JERR_TOP=$(printf '%s
' "$JERR_RAW" | tail -n 5 | cut -c1-130 | sed 's/^/   • /')
if [ "${JERR_CNT:-0}" -eq 0 ]; then
 JBLOC=$(tr_cle b6.jerr.ok)
else
 JBLOC=$(tr_cle b6.jerr.ko n="$JERR_CNT" lignes="$JERR_TOP")
fi
O="$O${NL}${NL}$JBLOC"
case $TL in
 0) R=$(tr_cle b6.verdict.0); X=$(tr_cle b6.xu.0);;
 1) R=$(tr_cle b6.un.titre_t t="$T"); X=$(tr_cle b6.un.texte);;
 *) R=$(tr_cle b6.plusieurs.titre_t t="$T"); X=$(tr_cle b6.plusieurs.texte);;
esac
export NV=$TL X
j "$(tr_cle b6.comp)" "$O" "$R" "$(tr_cle b6.cmd)"
