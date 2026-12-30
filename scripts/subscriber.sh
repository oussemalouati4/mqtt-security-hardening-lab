#!/bin/sh
: "${PORT:=1883}"
AUTH=""; [ -n "$MQ_USER" ] && AUTH="-u $MQ_USER -P $MQ_PASS"
TLS="";  [ "$PORT" = "8883" ] && TLS="--cafile /certs/ca.crt"
CRT="";  [ "$MTLS" = "1" ] && CRT="--cert /certs/client.crt --key /certs/client.key"
sleep 4
mosquitto_sub -h broker -p "$PORT" $AUTH $TLS $CRT -t "maison/#" -v
