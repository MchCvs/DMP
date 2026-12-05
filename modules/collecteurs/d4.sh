#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"

VER_ID=$(grep -E '^VERSION_ID=' /etc/os-release 2>/dev/null | tr -d '"' | cut -d= -f2)
CODENAME=$(grep -E '^VERSION_CODENAME=' /etc/os-release 2>/dev/null | tr -d '"' | cut -d= -f2)
case "$VER_ID" in
  12) NEXT_VER="Debian 13 (Trixie)";;
  13) NEXT_VER="Debian 14 (Forky)";;
  14) NEXT_VER="Debian 15 (Duke)";;
  *) NEXT_VER="Debian $(( ${VER_ID:-13} + 1 ))";;
esac

# 1. Espace disque libre sur / (en Go) et /boot (en Mo)
AVAIL_GB=$(df -BG --output=avail / 2>/dev/null | tail -1 | tr -dc '0-9')
AVAIL_GB=${AVAIL_GB:-0}
BOOT_MP=$(df --output=target /boot 2>/dev/null | tail -1)
BOOT_MB=$(df -BM --output=avail /boot 2>/dev/null | tail -1 | tr -dc '0-9')
BOOT_MB=${BOOT_MB:-9999}

WARN=0; CRIT=0

if [ "$AVAIL_GB" -ge 10 ]; then
  L_DISK=$(tr_cle d4.disk.ok gb="$AVAIL_GB")
elif [ "$AVAIL_GB" -ge 5 ]; then
  L_DISK=$(tr_cle d4.disk.warn gb="$AVAIL_GB"); WARN=$((WARN+1))
else
  L_DISK=$(tr_cle d4.disk.crit gb="$AVAIL_GB"); CRIT=$((CRIT+1))
fi

L_BOOT=""
if [ "$BOOT_MP" = "/boot" ]; then
  if [ "$BOOT_MB" -ge 300 ]; then
    L_BOOT="${NL}$(tr_cle d4.boot.ok mb="$BOOT_MB")"
  else
    L_BOOT="${NL}$(tr_cle d4.boot.crit mb="$BOOT_MB")"; CRIT=$((CRIT+1))
  fi
fi

# 2. Système à jour + redémarrage en attente
UPG=$(apt list --upgradable 2>/dev/null | grep -c '/')
RBT=0; [ -f /var/run/reboot-required ] && RBT=1
if [ "$UPG" -eq 0 ] && [ "$RBT" -eq 0 ]; then
  L_UP=$(tr_cle d4.up.ok)
else
  L_UP=$(tr_cle d4.up.warn n="$UPG" rbt="$RBT"); WARN=$((WARN+1))
fi

# 3. Paquets cassés ou bloqués (hold)
BROKEN=$(dpkg --audit 2>/dev/null | grep -c .)
HOLDS=$(apt-mark showhold 2>/dev/null | tr '\n' ' ' | sed 's/ $//')
if [ "$BROKEN" -eq 0 ] && [ -z "$HOLDS" ]; then
  L_PKG=$(tr_cle d4.pkg.ok)
elif [ "$BROKEN" -gt 0 ]; then
  L_PKG=$(tr_cle d4.pkg.crit n="$BROKEN"); CRIT=$((CRIT+1))
else
  L_PKG=$(tr_cle d4.pkg.warn holds="$HOLDS"); WARN=$((WARN+1))
fi

# 4. Dépôts externes & paquets hors catalogue (?obsolete)
EXT_SRC=$(grep -E '^deb |^URIs:' /etc/apt/sources.list.d/* 2>/dev/null | grep -cvE 'debian\.org|security\.debian\.org')
OBS_CNT=$(apt-forktracer 2>/dev/null | wc -l || apt list '?obsolete' 2>/dev/null | grep -c '/')
if [ "${EXT_SRC:-0}" -eq 0 ] && [ "${OBS_CNT:-0}" -eq 0 ]; then
  L_EXT=$(tr_cle d4.ext.ok)
else
  L_EXT=$(tr_cle d4.ext.warn src="${EXT_SRC:-0}" obs="${OBS_CNT:-0}"); WARN=$((WARN+1))
fi

# 5. Sauvegarde récente
MEMOF="$HOME/.local/share/dmp/derniere-sauvegarde.txt"
MEMO=$(cat "$MEMOF" 2>/dev/null)
[[ "$MEMO" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || MEMO=""
if [ -n "$MEMO" ]; then
  EP=$(date -d "$MEMO" +%s 2>/dev/null)
  AGE=$(( ($(date +%s) - ${EP:-$(date +%s)}) / 86400 ))
  if [ "$AGE" -le 7 ]; then
    L_BK=$(tr_cle d4.bk.ok date="$MEMO" age="$AGE")
  else
    L_BK=$(tr_cle d4.bk.warn date="$MEMO" age="$AGE"); WARN=$((WARN+1))
  fi
else
  L_BK=$(tr_cle d4.bk.none); CRIT=$((CRIT+1))
fi

O=$(tr_cle d4.observations cur="Debian ${VER_ID:-?} (${CODENAME:-?})" nxt="$NEXT_VER" disk="$L_DISK$L_BOOT" up="$L_UP" pkg="$L_PKG" ext="$L_EXT" bk="$L_BK")

if [ "$CRIT" -gt 0 ]; then
  NV=2; R=$(tr_cle d4.verdict.2 c="$CRIT" w="$WARN")
elif [ "$WARN" -gt 0 ]; then
  NV=1; R=$(tr_cle d4.verdict.1 w="$WARN")
else
  NV=0; R=$(tr_cle d4.verdict.0 nxt="$NEXT_VER")
fi
export NV
export X=$(tr_cle d4.x nxt="$NEXT_VER")
j "$(tr_cle d4.comp)" "$O" "$R" "$(tr_cle d4.cmd)"
