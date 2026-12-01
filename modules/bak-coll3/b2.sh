#!/bin/bash
CPU=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print int(100 - $1)}')
echo "{\"comprendre\":\"Charge CPU = combien votre processeur travaille EN CE MOMENT (0-100%).\",\"observations\":\"Utilisation: $CPU%\",\"resultat\":\"$([[ $CPU -lt 50 ]] && echo 'Faible' || echo 'Modere')\",\"informations_techniques\":{\"cmd\":\"top -bn1 (DMP uniquement)\",\"usage\":$CPU,\"unit\":\"%\",\"timestamp\":\"$(date -Is)\"}}"
