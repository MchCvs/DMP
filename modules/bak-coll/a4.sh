#!/bin/bash
IP=$(ip route get 1 2>/dev/null | awk '{print $NF;exit}')
echo "{\"comprendre\":\"C'est comment votre ordinateur parle à internet et aux autres ordinateurs. Comme une adresse postale.\",\"observations\":\"Votre adresse internet (IP) est : $IP\",\"resultat\":\"Connecté\",\"informations_techniques\":{\"ip\":\"$IP\",\"status\":\"connected\"}}"
