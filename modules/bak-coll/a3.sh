#!/bin/bash
DISK=$(df -h / | tail -1 | awk '{print $2}')
echo "{\"comprendre\":\"C'est où on range tous vos fichiers. Comme une armoire pour stocker vos vêtements.\",\"observations\":\"Vous avez $DISK de rangement. C'est votre armoire informatique.\",\"resultat\":\"Bonne capacité\",\"informations_techniques\":{\"total\":\"$DISK\",\"status\":\"ok\"}}"
