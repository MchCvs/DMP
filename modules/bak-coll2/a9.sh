#!/bin/bash
source "$(dirname "$0")/lib.sh"
b=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -1)
if [ -z "$b" ]; then j "L'alimentation est ce qui donne l'énergie à l'ordinateur : le courant du mur, parfois une batterie." "Aucune batterie détectée : c'est un ordinateur fixe, branché en permanence sur le secteur. Pourquoi : un ordinateur fixe n'a pas de batterie, c'est tout à fait normal." "Ordinateur fixe (normal)" "/sys/class/power_supply"; exit; fi
P=$(cat $b/capacity); S=$(cat $b/status)
j "L'alimentation est ce qui donne l'énergie à l'ordinateur : le courant du mur, ou la batterie quand on débranche." "Votre batterie est chargée à $P % (état : $S). Pourquoi c'est utile : cela indique combien de temps vous pouvez travailler sans prise. Une batterie qui ne tient plus longtemps est usée avec les années." "Batterie détectée" "/sys/class/power_supply"
