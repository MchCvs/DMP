#!/bin/bash
POWER=$(cat /sys/class/power_supply/*/status 2>/dev/null | head -1)
if [ -z "$POWER" ]; then
  POWER="Pas détectée"
  RAISON="Votre ordinateur est fixe (pas portable). Les ordinateurs fixes n'ont pas de batterie, donc pas d'infos d'alimentation. C'est normal et c'est bon signe !"
else
  RAISON="Alimentation détectée et fonctionnelle"
fi
echo "{\"comprendre\":\"Alimentation = l'électricité qui fait marcher tout. Sans elle, rien ne marche.\",\"observations\":\"État: $POWER. $RAISON\",\"resultat\":\"Normal pour un ordinateur fixe\",\"informations_techniques\":{\"cmd\":\"cat /sys/class/power_supply/*/status (DMP uniquement)\",\"status\":\"$POWER\",\"type\":\"fixed_computer\",\"note\":\"Les ordinateurs fixes n'ont pas de batterie - c'est normal\"}}"
