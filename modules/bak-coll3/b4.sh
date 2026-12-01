#!/bin/bash
DISK=$(df / | tail -1 | awk '{printf("%.0f", ($3/$2)*100)}')
echo "{\"comprendre\":\"Disque utilise = combien votre rangement est plein EN CE MOMENT.\",\"observations\":\"Disque: $DISK%\",\"resultat\":\"$([[ $DISK -lt 80 ]] && echo 'OK' || echo 'Bientot plein')\",\"informations_techniques\":{\"cmd\":\"df (DMP uniquement)\",\"usage\":$DISK,\"unit\":\"%\",\"timestamp\":\"$(date -Is)\"}}"
