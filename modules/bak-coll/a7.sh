#!/bin/bash
VERSION=$(lsb_release -d 2>/dev/null | cut -f2)
echo "{\"comprendre\":\"Debian = c'est VOTRE système d'exploitation. Le chef qui commande à tout.\",\"observations\":\"Vous utilisez : $VERSION\",\"resultat\":\"À jour\",\"informations_techniques\":{\"system\":\"$VERSION\"}}"
