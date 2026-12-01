#!/bin/bash
source "$(dirname "$0")/lib.sh"
G=$(LC_ALL=C lspci 2>/dev/null | grep -iE 'vga|3d|display' | cut -d: -f3- | xargs)
if [ -z "$G" ]; then j "La carte graphique fabrique l'image que vous voyez à l'écran." "Aucune carte graphique n'a pu être identifiée. Pourquoi : l'outil de détection est peut-être absent, ou l'ordinateur est une machine virtuelle." "Non identifiée" "lspci"; exit; fi
case "$G" in *NVIDIA*|*Radeon\ RX*|*Radeon\ Pro*) K="C'est probablement une carte dédiée : une pièce séparée, puissante, pensée pour les jeux et le montage vidéo.";; *) K="C'est probablement une puce graphique intégrée : elle est dans le processeur, suffit pour internet, la vidéo et la bureautique, mais est moins adaptée aux jeux récents.";; esac
j "La carte graphique est la peintre de votre ordinateur : elle dessine tout ce qui s'affiche à l'écran (fenêtres, vidéos, jeux)." "Votre ordinateur utilise : « $G ». $K Pourquoi c'est utile de le savoir : cela vous dit si l'ordinateur peut gérer des jeux ou du montage, ou s'il est plutôt fait pour un usage courant." "Détectée" "lspci"
