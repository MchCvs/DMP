#!/bin/bash
source "$(dirname "$0")/lib.sh"
L=$(LC_ALL=C lsusb 2>/dev/null | grep -v 'root hub' | cut -d' ' -f7- | head -8 | paste -sd, | sed 's/,/, /g')
C=$(LC_ALL=C lsusb 2>/dev/null | grep -vc 'root hub')
if [ "$C" -eq 0 ]; then O="Aucun appareil USB n'est branché pour l'instant (clavier et souris sans fil, ou non USB, ne comptent pas). Pourquoi : rien à signaler, c'est normal."; else O="$C appareil(s) USB branché(s) : $L. Pourquoi c'est utile : chaque appareil listé est reconnu par le système, donc prêt à fonctionner. S'il manque quelque chose que vous avez branché, vérifiez le câble."; fi
j "Les périphériques sont tout ce que vous branchez à l'ordinateur : clavier, souris, clé USB, webcam, imprimante." "$O" "Périphériques vérifiés" "lsusb"
