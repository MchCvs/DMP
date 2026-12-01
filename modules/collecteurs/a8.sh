#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
O=""; N=0
vitesse_txt(){
 case "$1" in
  1.5) tr_cle a8.vitesse.1_5;; 12) tr_cle a8.vitesse.12;; 480) tr_cle a8.vitesse.480;;
  5000) tr_cle a8.vitesse.5000;; 10000|20000) tr_cle a8.vitesse.10000;; *) tr_cle a8.vitesse.generique;;
 esac
}
for d in /sys/bus/usb/devices/*; do
 [[ "$(basename $d)" == *:* ]] && continue
 [ -f "$d/idVendor" ] || continue
 v=$(cat $d/idVendor); [ "$v" = 1d6b ] && continue
 p=$(cat $d/product 2>/dev/null); m=$(cat $d/manufacturer 2>/dev/null)
 [ -z "$p" ] && p=$(LC_ALL=C lsusb -d $v:$(cat $d/idProduct) 2>/dev/null | cut -d' ' -f7-)
 nom=$(echo "$m $p" | xargs | tr -d '"\\'); [ -n "$m" ] && [ "$m" = "$p" ] && nom="$p"
 c=$(cat $d/bDeviceClass); [ "$c" = 00 ] && c=$(cat $d/*:1.0/bInterfaceClass 2>/dev/null | head -1)
 sp=$(cat $d/speed 2>/dev/null)
 case "$nom" in
  *[Kk]eyboard*) type_device="keyboard";;
  *[Mm]ouse*) type_device="mouse";;
  *[Gg]amepad*|*[Jj]oystick*) type_device="gamepad";;
  *) type_device="generic";;
 esac
 V=$(vitesse_txt "$sp")
 case "$c" in
  03) case $type_device in
       keyboard) T=$(tr_cle a8.type.clavier); E=$(tr_cle a8.role.clavier);;
       mouse) T=$(tr_cle a8.type.souris); E=$(tr_cle a8.role.souris);;
       gamepad) T=$(tr_cle a8.type.manette); E=$(tr_cle a8.role.manette);;
       *) T=$(tr_cle a8.type.hid_generique); E=$(tr_cle a8.role.hid_generique);;
      esac;;
  08) T=$(tr_cle a8.type.stockage); E=$(tr_cle a8.role.stockage);;
  0e) T=$(tr_cle a8.type.webcam); E=$(tr_cle a8.role.webcam);;
  01) T=$(tr_cle a8.type.audio); E=$(tr_cle a8.role.audio);;
  07) T=$(tr_cle a8.type.imprimante); E=$(tr_cle a8.role.imprimante);;
  e0) T=$(tr_cle a8.type.bluetooth); E=$(tr_cle a8.role.bluetooth);;
  09) T=$(tr_cle a8.type.hub); E=$(tr_cle a8.role.hub);;
  02|0a) T=$(tr_cle a8.type.reseau); E=$(tr_cle a8.role.reseau);;
  ff) T=$(tr_cle a8.type.specifique); E=$(tr_cle a8.role.specifique);;
  *) T=$(tr_cle a8.type.generique); E=$(tr_cle a8.role.generique);;
 esac
 N=$((N+1))
 O="$O${NL}${NL}$(tr_cle a8.appareil n="$N" nom="$nom" type="$T" role="$E" vitesse="$V")"
done
if [ "$N" -eq 0 ]; then j "$(tr_cle a8.comp_no)" "$(tr_cle a8.no_o)" "$(tr_cle a8.no_r)" "/sys/bus/usb/devices"; exit; fi
X=$(tr_cle a8.liste.texte)
O=$(tr_cle a8.observations n="$N" o="$O")
R=$(tr_cle a8.reconnus.titre n="$N")
export NV=0 X
j "$(tr_cle a8.comp)" "$O" "$R" "/sys/bus/usb/devices"
