#!/bin/bash
source "$(dirname "$0")/lib.sh"
F=$(ip route | awk '/default/{print $5;exit}')
if [ -z "$F" ]; then j "Le réseau est la porte de votre ordinateur vers le reste du monde : internet, imprimante, autres appareils." "Aucune connexion active n'est détectée : l'ordinateur n'a pas de chemin vers internet. Pourquoi : le câble est peut-être débranché ou le Wi-Fi désactivé. Sans connexion, impossible de naviguer ou de faire les mises à jour." "Non connecté" "ip route"; exit; fi
A=$(ip -4 -o addr show "$F" | awk '{print $4}' | head -1)
[ -d /sys/class/net/$F/wireless ] && K="en Wi-Fi (sans fil)" || K="par câble"
j "Le réseau est la porte de votre ordinateur vers le reste du monde : internet, imprimante, autres appareils." "Votre ordinateur est connecté $K, via l'interface « $F ». Son adresse sur le réseau est $A : c'est comme son numéro de maison, qui permet aux autres appareils de le trouver. Pourquoi c'est important : sans cette adresse, aucune page web ni mise à jour ne pourrait arriver jusqu'à vous." "Connecté" "ip route, ip addr"
