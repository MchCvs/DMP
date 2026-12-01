#!/bin/bash
UPDATES=$(apt list --upgradable 2>/dev/null | tail -n +2 | wc -l || echo 0)
STATUS=$([[ $UPDATES -gt 0 ]] && echo "A mettre a jour" || echo "A jour")
echo "{\"comprendre\":\"Les mises a jour protegent votre ordinateur. Comme des vaccins: plus vous etes a jour, plus vous etes protege.\",\"observations\":\"$UPDATES mises a jour disponibles. Votre systeme est $STATUS.\",\"resultat\":\"$([[ $UPDATES -gt 0 ]] && echo 'A faire rapidement' || echo 'Securise')\",\"informations_techniques\":{\"cmd\":\"apt list --upgradable (DMP uniquement)\",\"count\":$UPDATES,\"status\":\"$STATUS\"}}"
