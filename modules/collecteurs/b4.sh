#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
LG=${DMP_LANG:-fr}
. "$(dirname "$0")/../i18n/langues.sh"
D=""; ND=0
while read -r n s r ty m; do [ "$ty" = disk ] || continue; [[ "$n" == zram* ]] && continue
 G=$(format_nombre "$(awk -v b=$s 'BEGIN{printf "%.1f",b/1e9}')"); RMV=$(cat /sys/block/$n/removable 2>/dev/null); TR=$(lsblk -dno TRAN /dev/$n 2>/dev/null)
 if [[ "$m" =~ SSD|ssd ]]; then KT=ssd; elif [ "$r" = 0 ]; then KT=ssd; elif [ "$RMV" = 1 ] || [ "$TR" = usb ]; then KT=usb; else KT=hdd; fi
 case $KT in usb) K=$(tr_cle b4.type.usb);; ssd) K=$(tr_cle b4.type.ssd);; *) K=$(tr_cle b4.type.hdd);; esac
 ND=$((ND+1))
 D="$D$(tr_cle b4.disque n="$n" modele="${m:-$(tr_cle b4.modele_inconnu)}" g="$G" k="$K")${NL}"
done < <(LC_ALL=C lsblk -dnbo NAME,SIZE,ROTA,TYPE,MODEL)
SA=""; HN=0
for dk in $(LC_ALL=C lsblk -dno NAME,TYPE | awk '$2=="disk" && $1!~/^zram/{print $1}'); do
 T=$(python3 "$(dirname "$0")/sante.py" "$dk" "$LG"); c=$?
 if [ $c -eq 3 ]; then T=$(tr_cle b4.sante.illisible); elif [ $c -gt $HN ]; then HN=$c; fi
 SA="$SA$(tr_cle b4.sante.bloc dk="$dk" t="$T")${NL}"
done
P=""; W=0
while read -r s f t u a p tg; do s=$(fmt_taille "$s"); u=$(fmt_taille "$u"); a=$(fmt_taille "$a"); n=${p%\%}; [ "$n" -gt "$W" ] && W=$n
 case "$f" in
  ext4|ext3) FS=$(tr_cle b4.fs.ext4);;
  vfat) FS=$(tr_cle b4.fs.vfat);;
  ntfs|fuseblk) FS=$(tr_cle b4.fs.ntfs);;
  exfat) FS=$(tr_cle b4.fs.exfat);;
  btrfs) FS=$(tr_cle b4.fs.btrfs);;
  *) FS=$(tr_cle b4.fs.autre f="$f");;
 esac
 case "$tg" in
  /) RO=$(tr_cle b4.role.racine);;
  /boot) RO=$(tr_cle b4.role.boot);;
  /boot/efi) RO=$(tr_cle b4.role.efi);;
  /home) RO=$(tr_cle b4.role.home);;
  /media/*|/run/media/*) RO=$(tr_cle b4.role.amovible);;
  /mnt/*) RO=$(tr_cle b4.role.mnt);;
  *) RO=$(tr_cle b4.role.autre);;
 esac
 P="$P$(tr_cle b4.partition tg="$tg" s="$s" p="$p" u="$u" a="$a" fs="$FS" ro="$RO")${NL}"
done < <(LC_ALL=C df -h --output=source,fstype,size,used,avail,pcent,target -x tmpfs -x devtmpfs -x squashfs -x efivarfs -x overlay | tail -n +2)
TMP_INFO=$(LC_ALL=C df -h --output=fstype,size,used,avail,pcent /tmp 2>/dev/null | tail -n 1)
TMP_FS=$(echo "$TMP_INFO" | awk '{print $1}')
if [ "$TMP_FS" = "tmpfs" ]; then
  TMP_S=$(fmt_taille "$(echo "$TMP_INFO" | awk '{print $2}')")
  TMP_U=$(fmt_taille "$(echo "$TMP_INFO" | awk '{print $3}')")
  TMP_A=$(fmt_taille "$(echo "$TMP_INFO" | awk '{print $4}')")
  TMP_P=$(echo "$TMP_INFO" | awk '{print $5}')
  TMP_N=${TMP_P%\%}
  [ "${TMP_N:-0}" -gt "$W" ] && W=$TMP_N
  O="$O${NL}${NL}$(tr_cle b4.tmpfs s="$TMP_S" u="$TMP_U" a="$TMP_A" p="$TMP_P")"
fi
if [ $W -ge 90 ]; then WL=2; elif [ $W -ge 75 ]; then WL=1; else WL=0; fi
O=$(tr_cle b4.observations nd="$ND" d="$D" sa="$SA" p="$P")
case $WL in
 2) R=$(tr_cle b4.verdict.2); X=$(tr_cle b4.xu.2);;
 1) R=$(tr_cle b4.verdict.1); X=$(tr_cle b4.xu.1);;
 *) R=$(tr_cle b4.verdict.0); X=$(tr_cle b4.xu.0);;
esac
if [ $HN -ge 2 ]; then R=$(tr_cle b4.verdict.sante2); X="$X $(tr_cle b4.xu.sante2)"; fi
if [ $HN -eq 1 ] && [ $WL -lt 2 ]; then R=$(tr_cle b4.verdict.sante1); X="$X $(tr_cle b4.xu.sante1)"; fi
NV=$WL; [ $HN -ge 2 ] && NV=2; [ $HN -eq 1 ] && [ $NV -lt 1 ] && NV=1
export NV X
j "$(tr_cle b4.comp)" "$O" "$R" "lsblk, df, smartctl"
