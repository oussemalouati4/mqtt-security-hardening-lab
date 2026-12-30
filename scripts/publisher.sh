#!/bin/sh
: "${PORT:=1883}"; : "${TOPIC:=maison/salon/temperature}"
AUTH=""; [ -n "$MQ_USER" ] && AUTH="-u $MQ_USER -P $MQ_PASS"
TLS="";  [ "$PORT" = "8883" ] && TLS="--cafile /certs/ca.crt"
CRT="";  [ "$MTLS" = "1" ] && CRT="--cert /certs/client.crt --key /certs/client.key"
sleep 4
while true; do
  T=$(awk 'BEGIN{srand(); printf "%.1f", 18+rand()*10}')
  mosquitto_pub -h broker -p "$PORT" $AUTH $TLS $CRT -t "$TOPIC" -m "{\"temp\":$T}"
  echo "[capteur] envoye temp=$T"
  sleep 2
done
