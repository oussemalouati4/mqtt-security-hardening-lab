#!/bin/sh
# Test de sniffing MQTT - a executer depuis le container attacker
# Usage: sh /scripts/atk_sniff.sh

echo "=== Test 1 : sniffing en clair sur le port 1883 ==="
timeout 5 mosquitto_sub -h broker -p 1883 -t '#' -v
echo "--- fin test 1 ---"
echo ""

echo "=== Test 2 : connexion legitime en TLS sur le port 8883 ==="
timeout 5 mosquitto_sub -h broker -p 8883 -t '#' -v --cafile /certs/ca.crt
echo "--- fin test 2 ---"
