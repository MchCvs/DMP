#!/bin/bash
source "$(dirname "$0")/lib.sh"
T=$(awk '/MemTotal/{printf "%.1f",$2/1048576}' /proc/meminfo)
D=$(awk '/MemAvailable/{printf "%.1f",$2/1048576}' /proc/meminfo)
P=$(awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{printf "%d",(t-a)*100/t}' /proc/meminfo)
I=${T%.*}
if [ "$I" -ge 16 ]; then Q="une très grande quantité : vous pouvez ouvrir beaucoup de choses en même temps sans souci"; elif [ "$I" -ge 8 ]; then Q="une quantité confortable pour internet, la bureautique, les vidéos et un peu de création"; elif [ "$I" -ge 4 ]; then Q="une quantité correcte mais juste si vous ouvrez beaucoup de choses"; else Q="une quantité faible : l'ordinateur peut vite ralentir"; fi
R="Mémoire en bonne forme"; [ "$P" -ge 85 ] && R="Mémoire presque pleine : l'ordinateur risque de ralentir"
j "La mémoire (RAM) est le bureau de travail de votre ordinateur : tout ce que vous ouvrez y est posé pour être utilisé très vite. Quand vous éteignez, le bureau est vidé." "Votre ordinateur a $T Go de mémoire, $Q. En ce moment $P % est occupé et il reste $D Go libres. Pourquoi c'est important : quand le bureau est plein, l'ordinateur doit ranger des choses sur le disque, qui est bien plus lent, et tout ralentit. Tant qu'il reste de la place libre, tout reste fluide." "$R" "/proc/meminfo"
