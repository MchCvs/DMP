#!/bin/bash
if [ -z "$XDG_CURRENT_DESKTOP" ] || [ -z "$XDG_SESSION_TYPE" ]; then
  _E=$(systemctl --user show-environment 2>/dev/null)
  : "${XDG_CURRENT_DESKTOP:=$(echo "$_E" | sed -n 's/^XDG_CURRENT_DESKTOP=//p')}"
  : "${XDG_SESSION_TYPE:=$(echo "$_E" | sed -n 's/^XDG_SESSION_TYPE=//p')}"
  _S=$(loginctl list-sessions --no-legend 2>/dev/null | awk -v u="$(id -un)" '$3==u{print $1; exit}')
  : "${XDG_SESSION_TYPE:=$(loginctl show-session "$_S" -p Type --value 2>/dev/null)}"
fi
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C; . /etc/os-release
. "$(dirname "$0")/../i18n/langues.sh"
NDV=$(tr_cle c4.nd)
d=/sys/class/dmi/id; _V=$(cat $d/sys_vendor 2>/dev/null); _P=$(cat $d/product_name 2>/dev/null)
case "$_P" in "$_V"*) MOD="$_P";; *) MOD="$_V $_P";; esac; MOD=${MOD## }; MOD=${MOD%% }
HOST=$(hostname); KERNEL=$(uname -r); PYV=$(python3 -V | cut -d' ' -f2); BASHV=${BASH_VERSION%%(*}
DESK=${XDG_CURRENT_DESKTOP:-}; SESS=${XDG_SESSION_TYPE:-}
ROOTDEV=$(findmnt -no SOURCE / 2>/dev/null); ROOTFS=$(findmnt -no FSTYPE / 2>/dev/null); ROOTSIZE=$(fmt_taille "$(df -h --output=size / | tail -1 | tr -d " ")"); ROOTUSE=$(df -h --output=pcent / | tail -1 | tr -d " ")
MEMGO=$(format_nombre "$(awk '/MemTotal/{printf "%.1f",$2/1048576}' /proc/meminfo | tr . ,)")
case $(uname -m) in x86_64) AR=$(tr_cle c4.ar64);; i?86) AR=$(tr_cle c4.ar32);; *) AR="$(uname -m)";; esac
CPU=$(lscpu 2>/dev/null | sed -n "s/^Model name: *//p" | head -1); O=$(tr_cle c4.observations cpu="${CPU:-inconnu}" mod="${MOD:-$NDV}" host="$HOST" rootdev="$ROOTDEV" rootfs="$ROOTFS" rootsize="$ROOTSIZE" rootuse="$ROOTUSE" memgo="$MEMGO" systeme="$PRETTY_NAME" kernel="$KERNEL" ar="$AR" py="$PYV" bash="$BASHV" lang="${LANG:-$NDV}" desk="${DESK:-$NDV}" sess="${SESS:-?}")
ME_USER=$(id -un)
if [ "$(id -u)" -eq 0 ] || id -nG "$ME_USER" 2>/dev/null | grep -qw "sudo"; then
  O="$O${NL}${NL}$(tr_cle c4.sudo.ok user="$ME_USER")"
  export X=$(tr_cle c4.x)
  export NV=0
else
  O="$O${NL}${NL}$(tr_cle c4.sudo.manquant user="$ME_USER")"
  export X="$(tr_cle c4.x)${NL}${NL}$(tr_cle c4.sudo.xu user="$ME_USER")"
  export NV=1
fi
j "$(tr_cle c4.comp)" "$O" "$(tr_cle c4.title)" "uname, /etc/os-release, /sys/class/dmi/id"
