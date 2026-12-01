#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"
T=""; for t in timeshift borg restic rsnapshot rsync deja-dup pika-backup; do command -v $t >/dev/null && T="$T $t"; done; command -v flatpak >/dev/null && flatpak list --app 2>/dev/null | grep -qi pika && T="$T pika-backup(flatpak)"
SNSYS=$(ls -d /timeshift/snapshots/*/ 2>/dev/null | sort | tail -1)
SNEXT=$(ls -d /media/*/*/timeshift/snapshots/*/ /mnt/*/timeshift/snapshots/*/ 2>/dev/null | sort | tail -1)
SN=$(printf "%s\n%s\n" "$SNSYS" "$SNEXT" | grep . | while read -r x; do echo "$(basename "${x%/}") $x"; done | sort | tail -1 | cut -d" " -f2-)
SNLIST=""; [ -n "$SN" ] && { SNB=$(basename "${SN%/}"); [[ "${SNB:0:10}" =~ ^([0-9]{4})-([0-9]{2})-([0-9]{2})$ ]] && SNLIST="${BASH_REMATCH[3]}/${BASH_REMATCH[2]}/${BASH_REMATCH[1]}"; }
BK=$(ls -t /var/backups/*.gz 2>/dev/null | head -1); [ -n "$BK" ] && BKD=$(date -r "$BK" +%d/%m/%Y) || BKD="$(tr_cle f2_1.aucune)"
EXT=$(lsblk -dno RM,TYPE 2>/dev/null | awk '$1==1&&$2=="disk"' | wc -l)
TSEXT=$(ls -d /media/*/*/timeshift/snapshots/*/ /run/media/*/*/timeshift/snapshots/*/ 2>/dev/null | sort | tail -1); NMNT=$(lsblk -rno LABEL,MOUNTPOINT 2>/dev/null | awk '$1!="" && $2==""' | wc -l)
NMNT=$(lsblk -rno RM,TYPE,LABEL,MOUNTPOINT 2>/dev/null | awk '$1==1 && $2=="part" && $3!="" && $4==""' | wc -l)
BR=$(find /media /run/media -maxdepth 5 -name "hints.*" 2>/dev/null | head -1); [ -n "$BR" ] && { BRD=$(date -r "$BR" +%d/%m/%Y); BRD_ISO=$(date -r "$BR" +%Y-%m-%d); BAGE=$(( ($(date +%s)-$(stat -c %Y "$BR"))/86400 )); }
MEMOF="$HOME/.local/share/dmp/derniere-sauvegarde.txt"
MEMO=$(cat "$MEMOF" 2>/dev/null)
[[ "$MEMO" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || MEMO=""
d_of(){ basename "${1%/}" | cut -c1-10; }
SDSYS=""; [ -n "$SNSYS" ] && SDSYS=$(d_of "$SNSYS")
SDEXT=""; [ -n "$SNEXT" ] && SDEXT=$(d_of "$SNEXT")
LAST="$MEMO"; LASTSRC=memo
for c in "$SDSYS:sys" "$SDEXT:ext"; do
  d=${c%%:*}; s=${c##*:}
  [[ "$d" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || continue
  if [ -z "$LAST" ] || [[ "$d" > "$LAST" ]]; then LAST="$d"; LASTSRC=$s; fi
done
ENCOURS=""; pgrep -af "timeshift|rsync.*timeshift" 2>/dev/null | grep -qv pgrep && ENCOURS=1
TSD=""; [ -n "$TSEXT" ] && TSD=$(d_of "$TSEXT"); [[ "$TSD" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || TSD=""
if [ -n "$TSD" ]; then if [ -z "$LAST" ] || [[ "$TSD" > "$LAST" ]] || [[ "$TSD" == "$LAST" ]]; then LAST="$TSD"; LASTSRC=ext; fi; fi
if [ -n "$LAST" ] && [ "$LASTSRC" != memo ]; then mkdir -p "$(dirname "$MEMOF")"; echo "$LAST" > "$MEMOF"; fi
if [ -n "$ENCOURS" ]; then ST=encours; elif [ -z "$TSEXT" ] && [ "$NMNT" -gt 0 ]; then ST=nonmonte; elif [ -z "$LAST" ]; then ST=none; elif [ "$LASTSRC" = memo ] && [ -z "$TSEXT" ] && [ -z "$BR" ]; then ST=memo
elif [ -n "$LAST" ]; then LAST_EPOCH=$(date -d "$LAST" +%s 2>/dev/null); BAGE=$(( ($(date +%s)-${LAST_EPOCH:-$(date +%s)})/86400 )); if [ $BAGE -gt 7 ]; then ST=old; else ST=recent; fi
elif [ -z "$T" ] && [ -z "$LAST" ]; then ST=none
elif [ -z "$LAST" ]; then ST=tool
else ST=ok; fi
LAST_DISP="$LAST"; [[ "$LAST" =~ ^([0-9]{4})-([0-9]{2})-([0-9]{2})$ ]] && LAST_DISP="${BASH_REMATCH[3]}/${BASH_REMATCH[2]}/${BASH_REMATCH[1]}"
case "$ST" in
 nonmonte) R=$(tr_cle f2_1.nonmonte.titre); X=$(tr_cle f2_1.nonmonte.texte);;
 encours) R=$(tr_cle f2_1.encours.titre); X=$(tr_cle f2_1.encours.texte);;
 old) R=$(tr_cle f2_1.ancienne.titre date="$BRD"); X=$(tr_cle f2_1.ancienne.texte jours="$BAGE");;
 recent) R=$(tr_cle f2_1.recente.titre date="$LAST_DISP"); X=$(tr_cle f2_1.recente.texte jours="$BAGE");;
 memo) R=$(tr_cle f2_1.memo.titre date="$LAST_DISP"); X=$(tr_cle f2_1.memo.texte);;
 none) R=$(tr_cle f2_1.none.titre); X=$(tr_cle f2_1.none.texte);;
 tool) R=$(tr_cle f2_1.tool.titre); X=$(tr_cle f2_1.tool.texte);;
 *) R=$(tr_cle f2_1.ok.titre); X=$(tr_cle f2_1.ok.texte);;
esac
case "$ST" in ok|recent) NV=0;; nonmonte) NV=1;; encours) NV=0;; old|tool|memo) NV=1;; none) NV=2;; *) NV=3;; esac
O=$(tr_cle f2_1.observations outils="${T:-$(tr_cle f2_1.aucun_outil)}" snap="${SNLIST:-$(tr_cle f2_1.aucun_trouve)}" bkd="$BKD" ext="$EXT" brd="${BRD:-$(tr_cle f2_1.aucune_trouvee)}")
export NV X
j "$(tr_cle f2_1.comp)" "$O" "$R" "$(tr_cle f2_1.cmd)"
