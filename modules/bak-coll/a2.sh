#!/bin/bash
RAM=$(free -h | grep "^Mem:" | awk '{print $2}')
echo "{\"comprendre\":\"C'est la mémoire de travail. Comme votre bureau : plus il est grand, plus vous pouvez travailler sans ranger.\",\"observations\":\"Vous avez $RAM de mémoire. C'est l'espace de travail de votre ordinateur.\",\"resultat\":\"Bonne mémoire\",\"informations_techniques\":{\"total\":\"$RAM\",\"status\":\"ok\"}}"
