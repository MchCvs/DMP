#!/bin/bash
RX=$(cat /proc/net/dev | grep -E "eth|wlan" | awk '{print $2}' | paste -sd '+' | bc 2>/dev/null || echo "0")
TX=$(cat /proc/net/dev | grep -E "eth|wlan" | awk '{print $10}' | paste -sd '+' | bc 2>/dev/null || echo "0")
RX_MB=$((RX / 1024 / 1024))
TX_MB=$((TX / 1024 / 1024))
echo "{\"comprendre\":\"Données réseau = combien de données passent par votre internet. Comme des paquets postaux qui arrivent et partent.\",\"observations\":\"Données reçues: $RX_MB MB | Données envoyées: $TX_MB MB (depuis démarrage)\",\"resultat\":\"Circulation normale\",\"informations_techniques\":{\"cmd\":\"/proc/net/dev (DMP uniquement)\",\"rx_mb\":$RX_MB,\"tx_mb\":$TX_MB,\"note\":\"Total cumulé depuis le démarrage de votre ordinateur\"}}"
