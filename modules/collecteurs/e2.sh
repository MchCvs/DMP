#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'
. "$(dirname "$0")/../i18n/langues.sh"
CPU_USAGE=$(a=$(awk '/^cpu /{print $2+$3+$4+$5+$6+$7+$8,$5+$6}' /proc/stat); sleep 1; b=$(awk '/^cpu /{print $2+$3+$4+$5+$6+$7+$8,$5+$6}' /proc/stat); echo "$a $b" | awk '{dt=$3-$1; di=$4-$2; print (dt>0)?int(100*(dt-di)/dt):0}')
MEM_USAGE=$(free | grep "^Mem:" | awk '{print int(($3/$2)*100)}')
DISK_USAGE=$(df / | tail -1 | awk '{print int(($3/$2)*100)}')
SCORE=$((100 - (CPU_USAGE + MEM_USAGE + DISK_USAGE) / 3))
SCORE=$([[ $SCORE -lt 0 ]] && echo 0 || echo $SCORE)
if [[ $SCORE -gt 80 ]]; then RES=$(tr_cle e2.exc); elif [[ $SCORE -gt 60 ]]; then RES=$(tr_cle e2.bon); else RES=$(tr_cle e2.imp); fi
export NV=3
j "$(tr_cle e2.comp)" "$(tr_cle e2.observations cpu="$CPU_USAGE" mem="$MEM_USAGE" disk="$DISK_USAGE" score="$SCORE")" "$RES" "$(tr_cle e2.cmd)"
