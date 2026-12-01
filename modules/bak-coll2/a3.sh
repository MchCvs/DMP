#!/bin/bash
source "$(dirname "$0")/lib.sh"
read S U A P <<< $(LC_ALL=C df -h --output=size,used,avail,pcent / | tail -1)
N=${P%\%}
R="Espace suffisant"; [ "$N" -ge 90 ] && R="Disque presque plein : à libérer rapidement"; [ "$N" -ge 75 ] && [ "$N" -lt 90 ] && R="Espace à surveiller"
j "Le disque est l'armoire de votre ordinateur : c'est là que sont rangés pour de bon vos documents, photos, programmes et le système. Contrairement à la mémoire, il garde tout quand on éteint." "Votre disque principal a une capacité de $S. Il est occupé à $P ($U utilisés) et il reste $A libres. Pourquoi c'est important : un disque trop plein ralentit l'ordinateur, empêche d'installer des mises à jour et de sauvegarder de nouveaux fichiers. En dessous de 75 % d'occupation, on est tranquille." "$R" "df -h /"
