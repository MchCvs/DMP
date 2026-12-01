#!/bin/bash
PKGS=$(dpkg -l 2>/dev/null | grep "^ii" | wc -l)
echo "{\"comprendre\":\"Les paquets sont des boîtes avec des programmes. Debian en a beaucoup pour tout faire. C'est normal d'en avoir 200-500.\",\"observations\":\"Vous avez $PKGS boîtes installées. C'est un inventaire complet de tous vos programmes.\",\"resultat\":\"Vous connaissez tout ce que vous avez\",\"informations_techniques\":{\"cmd\":\"dpkg -l (DMP uniquement)\",\"count\":$PKGS,\"note\":\"C'est un nombre normal pour Debian\"}}"
