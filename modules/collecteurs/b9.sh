#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C; SC=0
. "$(dirname "$0")/../i18n/langues.sh"
UP=$(apt list --upgradable 2>/dev/null | grep -c upgradable); SU=$(apt list --upgradable 2>/dev/null | grep -ci security)
ST=/var/lib/apt/periodic/update-success-stamp; [ -f $ST ] && AG=$(( ($(date +%s)-$(stat -c %Y $ST))/86400 )) || AG=-1
if [ $SU -gt 0 ]; then MC=sec; SC=2
elif [ $UP -gt 0 ]; then MC=ord; [ $SC -lt 1 ] && SC=1
else MC=ok; fi
AC=none
[ $AG -ge 7 ] && { AC=old; [ $SC -lt 1 ] && SC=1; }
[ $AG -ge 0 ] && [ $AG -lt 7 ] && AC=recent
dpkg -s unattended-upgrades >/dev/null 2>&1 && AUC=1 || AUC=0
if [ -f /var/run/reboot-required ]; then RBC=1; [ $SC -lt 1 ] && SC=1; else RBC=0; fi
FW=""; for s in ufw nftables firewalld; do systemctl is-active --quiet $s 2>/dev/null && FW="$s"; done
grep -qiE "^ENABLED=yes" /etc/ufw/ufw.conf 2>/dev/null && FW=ufw

detect_sb() {
  local sb_file="/sys/firmware/efi/efivars/SecureBoot-8be4df61-93ca-11d2-aa0d-00e098032b8c"
  local setup_file="/sys/firmware/efi/efivars/SetupMode-8be4df61-93ca-11d2-aa0d-00e098032b8c"
  if [ ! -d "/sys/firmware/efi" ]; then echo "bios"; return; fi
  if [ -r "$sb_file" ]; then
    local sb_val setup_val="0"
    sb_val=$(od -An -t u1 -j 4 -N 1 "$sb_file" 2>/dev/null | tr -d ' ')
    [ -r "$setup_file" ] && setup_val=$(od -An -t u1 -j 4 -N 1 "$setup_file" 2>/dev/null | tr -d ' ')
    if [ "$sb_val" = "1" ] && [ "$setup_val" = "0" ]; then echo "oui"; return
    elif [ "$sb_val" = "0" ] || [ "$setup_val" = "1" ]; then echo "non"; return; fi
  fi
  if command -v mokutil >/dev/null 2>&1; then
    local mok_out; mok_out=$(mokutil --sb-state 2>/dev/null)
    echo "$mok_out" | grep -qi "SecureBoot enabled" && { echo "oui"; return; }
    echo "$mok_out" | grep -qi "SecureBoot disabled" && { echo "non"; return; }
  fi
  echo "inc"
}

SB_CODE=$(detect_sb)
SB_TXT=$(tr_cle "b9.sb.$SB_CODE")
if [ -d /sys/kernel/iommu_groups ] && [ -n "$(ls -A /sys/kernel/iommu_groups 2>/dev/null)" ]; then
  IOMMU_TXT=$(tr_cle b9.iommu.oui)
else
  IOMMU_TXT=$(tr_cle b9.iommu.non)
fi

pd(){ case $1 in
 3000) tr_cle b9.port.open_webui;;
 22) tr_cle b9.port.ssh;;
 631) tr_cle b9.port.cups;;
 80|443|8080) tr_cle b9.port.web;;
 8765) tr_cle b9.port.dmp;;
 3306) tr_cle b9.port.mysql;;
 5432) tr_cle b9.port.postgres;;
 25|587) tr_cle b9.port.mail;;
 445|139) tr_cle b9.port.samba;;
 53) tr_cle b9.port.dns;;
 *) tr_cle b9.port.autre;;
esac; }

EXP=0; LOC=0; PT=""
while read -r scope p; do
  [ -z "$p" ] && continue
  if [ "$scope" = "ext" ]; then
    EXP=$((EXP+1))
    PT="$PT${NL}$(tr_cle b9.porte.reseau p="$p" role="$(pd $p)")${NL}"
  else
    LOC=$((LOC+1))
    PT="$PT${NL}$(tr_cle b9.porte.interne p="$p" role="$(pd $p)")${NL}"
  fi
done < <(ss -tlnH 2>/dev/null | awk '{print $4}' | awk -F: '{
  p=$NF; sub(":"p"$","",$0); h=$0;
  scope=(h ~ /^127\./ || h == "[::1]" || h == "::1") ? "loc" : "ext";
  if (scope == "ext") ext[p]=1; else loc[p]=1;
  ports[p]=1;
} END {
  for (p in ports) print (p in ext ? "ext" : "loc"), p
}' | sort -k2,2n)

[ $EXP -gt 3 ] && SC=2; [ $EXP -gt 0 ] && [ $SC -lt 1 ] && SC=1
SSHC=stopped; if systemctl is-active --quiet ssh 2>/dev/null || systemctl is-active --quiet sshd 2>/dev/null; then PR=$(grep -hiE '^\s*PermitRootLogin' /etc/ssh/sshd_config /etc/ssh/sshd_config.d/* 2>/dev/null | tail -1 | awk '{print $2}'); case "$PR" in yes) SSHC=danger; SC=2;; *) SSHC=active;; esac; fi
AA=$(cat /sys/module/apparmor/parameters/enabled 2>/dev/null); [ "$AA" = Y ] && AAC=1 || AAC=0
LG=$(last -n 60 -w 2>/dev/null | grep -v -e '^$' -e wtmp -e reboot | head -5 | sed 's/^/   • /')
if [ $AUC = 1 ]; then AU=$(tr_cle b9.auto.oui); else AU=$(tr_cle b9.auto.non); fi
if [ $RBC = 1 ]; then RB=$(tr_cle b9.reboot.oui); else RB=$(tr_cle b9.reboot.non); fi
if [ -n "$FW" ]; then PF=$(tr_cle b9.fw.oui fw="$FW"); else PF=$(tr_cle b9.fw.non); fi
case $SSHC in danger) SSH=$(tr_cle b9.ssh.danger);; active) SSH=$(tr_cle b9.ssh.actif);; *) SSH=$(tr_cle b9.ssh.arrete);; esac
if [ $AAC = 1 ]; then AP=$(tr_cle b9.apparmor.oui); else AP=$(tr_cle b9.apparmor.non); fi
case $MC in
 sec) MJ=$(tr_cle b9.maj.secu su="$SU" up="$UP");;
 ord) MJ=$(tr_cle b9.maj.ordinaire up="$UP");;
 *) MJ=$(tr_cle b9.maj.ok);;
esac
case $AC in
 old) MJ="$MJ${NL}$(tr_cle b9.maj.vieille ag="$AG")";;
 recent) MJ="$MJ${NL}$(tr_cle b9.maj.recente ag="$AG")";;
esac
MAT=$(tr_cle b9.materiel sb="$SB_TXT" iommu="$IOMMU_TXT")
O=$(tr_cle b9.intro mat="$MAT" ma="$MJ" auto="$AU" reboot="$RB" fw="$PF" exp="$EXP" loc="$LOC" ports="$PT" ssh="$SSH" app="$AP" hist="${LG:-$(tr_cle b9.nohist)}")
case $SC in
 0) R=$(tr_cle b9.verdict.0); X=$(tr_cle b9.xu.0);;
 1) R=$(tr_cle b9.verdict.1); X=$(tr_cle b9.xu.1);;
 *) R=$(tr_cle b9.verdict.2); X=$(tr_cle b9.xu.2);;
esac
export NV=$SC X
j "$(tr_cle b9.comp)" "$O" "$R" "$(tr_cle b9.cmd)"
