FROM debian:12-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
      mosquitto-clients tshark ettercap-text-only \
      python3 python3-pip iproute2 iputils-ping ca-certificates \
 && pip3 install --break-system-packages "paho-mqtt<2" scapy \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /scripts
