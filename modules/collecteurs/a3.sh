#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"
read S U A P <<< $(df -h --output=size,used,avail,pcent / | tail -1); NP=${P%\%}; SG=$(df -BG --output=size / | tail -1 | tr -dc 0-9)
D=""; N=0
while read -r n s r ty m; do [ "$ty" = disk ] || continue; [[ "$n" == zram* ]] && continue; N=$((N+1))
 G=$(format_nombre "$(awk -v b=$s 'BEGIN{printf "%.1f",b/1e9}')"); RMV=$(cat /sys/block/$n/removable 2>/dev/null); TR=$(lsblk -dno TRAN /dev/$n 2>/dev/null)
 if [[ "$m" =~ SSD|ssd ]]; then KT=ssd; elif [ "$r" = 0 ]; then KT=ssd; elif [ "$RMV" = 1 ] || [ "$TR" = usb ]; then KT=usb; else KT=hdd; fi
 case $KT in usb) K=$(tr_cle a3.type.usb);; ssd) K=$(tr_cle a3.type.ssd);; *) K=$(tr_cle a3.type.mecanique);; esac
 if [ "${DMP_LANG:-fr}" = fr ]; then UM=Mo; UG=Go; else UM=MB; UG=GB; fi
PT=""; while read -r pn ps pf pm; do [ -z "$pm" ] && continue; u=$(df -h --output=used,pcent "$pm" 2>/dev/null | tail -1 | awk '{print $1" ("$2")"}' | sed -E "s/([0-9.])M/\1 $UM/;s/([0-9.])G/\1 $UG/"); [ "$pm" = "[SWAP]" ] && u="swap"; PT="$PT${NL}   • $(tr_cle $([ "$pm" = "[SWAP]" ] && echo a3.partition_swap || echo a3.partition) pn="$pn" ps="$(format_nombre "$(echo "$ps" | sed -E "s/([0-9.])M$/\1 $UM/;s/([0-9.])G$/\1 $UG/")")" pf="$pf" pm="$pm" u="$(format_nombre "$u")")"; done < <(lsblk -nrpo NAME,SIZE,FSTYPE,MOUNTPOINT /dev/$n | tail -n +2)
 D="$D${NL}${NL}$(tr_cle a3.disque n="$N" nom="$n" modele="${m:-modèle inconnu}")${NL}   • $(tr_cle a3.capacite g="$G")${NL}   • $(tr_cle a3.type_disque k="$K")$PT"
done < <(lsblk -dnbo NAME,SIZE,ROTA,TYPE,MODEL)
if [ $SG -ge 500 ]; then SL=3; elif [ $SG -ge 200 ]; then SL=2; else SL=1; fi
case $SL in 3) SU=$(tr_cle a3.capacite.3);; 2) SU=$(tr_cle a3.capacite.2);; *) SU=$(tr_cle a3.capacite.0);; esac
O=$(tr_cle a3.observations n="$N" d="$D" s="$(fmt_taille "$S")" p="$P" u="$(fmt_taille "$U")" a="$(fmt_taille "$A")")
ADV_ST=""
lsblk -rno TYPE,FSTYPE 2>/dev/null | grep -qiE "crypt|crypto_LUKS" && ADV_ST="${ADV_ST:+$ADV_ST, }LUKS (chiffrement)"
lsblk -rno TYPE,FSTYPE 2>/dev/null | grep -qiE "lvm|LVM2_member" && ADV_ST="${ADV_ST:+$ADV_ST, }LVM"
lsblk -rno TYPE,FSTYPE 2>/dev/null | grep -qiE "raid|linux_raid_member" && ADV_ST="${ADV_ST:+$ADV_ST, }RAID (mdadm)"
lsblk -rno FSTYPE 2>/dev/null | grep -qi "btrfs" && ADV_ST="${ADV_ST:+$ADV_ST, }Btrfs"
[ -n "$ADV_ST" ] && O="$O${NL}${NL}$(tr_cle a3.avance cfg="$ADV_ST")"
R=$(tr_cle a3.verdict.0); [ $NP -ge 75 ] && R=$(tr_cle a3.verdict.1); [ $NP -ge 90 ] && R=$(tr_cle a3.verdict.2)
if [ "$NP" -lt 50 ]; then DL=0; elif [ "$NP" -lt 85 ]; then DL=1; else DL=2; fi
export NV=$DL
export X="$SU"; j "$(tr_cle a3.comprendre)" "$O" "$R" "lsblk, df -h"
