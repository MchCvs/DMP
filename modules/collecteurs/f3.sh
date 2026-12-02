#!/bin/bash
source "$(dirname "$0")/lib.sh"; NL=$'\n'; export LC_ALL=C
. "$(dirname "$0")/../i18n/langues.sh"
mbs(){ awk '/copied/{v=$(NF-1);u=$NF;if(u=="GB/s")v*=1000;if(u=="kB/s")v/=1000;printf "%d",v}'; }
S=$(date +%s.%N); python3 -c 'x=0
for i in range(5000000): x+=i*i'; E=$(date +%s.%N); CT=$(format_nombre "$(awk -v a=$S -v b=$E 'BEGIN{printf "%.2f",b-a}')"); CI=$(awk -v t=$CT 'BEGIN{printf "%d",t*100}')
MM=$(dd if=/dev/zero of=/dev/null bs=1M count=3000 2>&1 | mbs); MM=${MM:-0}
F=$HOME/.dmp-bench; DW=$(dd if=/dev/zero of=$F bs=1M count=64 conv=fdatasync 2>&1 | mbs); rm -f $F; DW=${DW:-0}
dev=$(lsblk -no PKNAME "$(findmnt -no SOURCE /)" 2>/dev/null | head -1); DK=$(tr_cle f3.dku)
[ -r /sys/block/$dev/queue/rotational ] && { [ "$(cat /sys/block/$dev/queue/rotational)" = 0 ] && DK=$(tr_cle f3.ssd) || DK=$(tr_cle f3.hdd); }
lv(){ [ $1 -lt $2 ] && echo 0 || { [ $1 -lt $3 ] && echo 1 || echo 2; }; }
LC=$(lv $CI 80 160); LM=$([ $MM -ge 4000 ] && echo 0 || { [ $MM -ge 1500 ] && echo 1 || echo 2; }); LD=$([ $DW -ge 300 ] && echo 0 || { [ $DW -ge 100 ] && echo 1 || echo 2; })
W=$LC; [ $LM -gt $W ] && W=$LM; [ $LD -gt $W ] && W=$LD
vd(){ case $1 in 0) tr_cle f3.v0;; 1) tr_cle f3.v1;; *) tr_cle f3.v2;; esac; }
O=$(tr_cle f3.observations ct="$CT" mm="$MM" dk="$DK" dw="$DW" vc="$(vd $LC)" vm="$(vd $LM)" vd="$(vd $LD)")
DETAIL=""; for pair in "$LC:f3.nom.calcul" "$LM:f3.nom.memoire" "$LD:f3.nom.disque"; do n=${pair%%:*}; c=${pair##*:}; [ "$n" = 1 ] && DETAIL="$DETAIL$(tr_cle f3.det.correct nom="$(tr_cle $c)")"; [ "$n" = 2 ] && DETAIL="$DETAIL$(tr_cle f3.det.faible nom="$(tr_cle $c)")"; done
case $W in 0) R=$(tr_cle f3.r0.titre); X=$(tr_cle f3.r0.texte);; 1) R=$(tr_cle f3.r1.titre); X=$(tr_cle f3.r1.texte);; *) R=$(tr_cle f3.r2.titre); X=$(tr_cle f3.r2.texte);; esac
NV=$W
X="$X${DETAIL:+ $DETAIL}"
export NV X
j "$(tr_cle f3.comp)" "$O" "$R" "$(tr_cle f3.cmd)"
