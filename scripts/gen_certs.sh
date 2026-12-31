#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.." && mkdir -p certs && cd certs

echo "=== 1) Autorite de certification (CA maison) ==="
openssl req -new -x509 -days 365 -nodes -keyout ca.key -out ca.crt \
  -subj "/C=TN/O=ENSI-IoTLab/CN=IoT-Lab-CA"

echo "=== 2) Certificat du broker (CN=broker = nom du service docker) ==="
openssl req -new -nodes -keyout server.key -out server.csr \
  -subj "/C=TN/O=ENSI-IoTLab/CN=broker"
openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out server.crt -days 365

echo "=== 3) Certificat client (pour le mTLS de C3) ==="
openssl req -new -nodes -keyout client.key -out client.csr \
  -subj "/C=TN/O=ENSI-IoTLab/CN=capteur"
openssl x509 -req -in client.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out client.crt -days 365

echo "Certificats generes avec succes"
ls -la .
chmod 644 ./*.key
