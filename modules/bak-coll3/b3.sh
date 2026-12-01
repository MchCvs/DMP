#!/bin/bash
MEM=$(free | grep "^Mem:" | awk '{printf("%.0f", ($3/$2)*100)}')
echo "{\"comprendre\":\"Memoire utilisee = combien vous utilisez de votre RAM EN CE MOMENT.\",\"observations\":\"RAM: $MEM%\",\"resultat\":\"$([[ $MEM -lt 70 ]] && echo 'Saine' || echo 'A surveiller')\",\"informations_techniques\":{\"cmd\":\"free (DMP uniquement)\",\"usage\":$MEM,\"unit\":\"%\",\"timestamp\":\"$(date -Is)\"}}"
