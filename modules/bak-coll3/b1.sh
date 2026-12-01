#!/bin/bash
UPTIME=$(uptime -p 2>/dev/null | sed 's/up //' || echo "?")
LOAD=$(cat /proc/loadavg | awk '{print $1}' | cut -d. -f1)
echo "{\"comprendre\":\"Uptime = depuis combien de temps votre ordinateur tourne sans s'arrêter. Comme une promesse de stabilité.\",\"observations\":\"Votre ordinateur fonctionne depuis: $UPTIME | Charge moyenne: $LOAD (c'est bon si <4)\",\"resultat\":\"Stable et actif\",\"informations_techniques\":{\"cmd\":\"uptime -p (DMP uniquement)\",\"uptime\":\"$UPTIME\",\"load\":$LOAD}}"
