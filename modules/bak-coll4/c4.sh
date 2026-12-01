#!/bin/bash
KERNEL=$(uname -r | cut -d- -f1)
ARCH=$(uname -m)
echo "{\"comprendre\":\"Les infos techniques c'est comme les papiers d'identité de votre ordinateur. Ça dit quel 'modèle' de système vous avez. Utile juste pour savoir si tout est à jour.\",\"observations\":\"Modèle du système: $KERNEL | Votre ordinateur est en 64 bits (c'est bien)\",\"resultat\":\"Vous avez un système moderne et à jour\",\"informations_techniques\":{\"cmd\":\"uname (DMP uniquement)\",\"kernel\":\"$KERNEL\",\"arch\":\"$ARCH\"}}"
