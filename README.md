# 🔐 MQTT Security Hardening Lab

A fully Dockerized lab that demonstrates **progressive security hardening** of an MQTT (IoT) broker. We build a toy smart-home network, attack it while it is wide open, then harden it across **four cumulative security profiles (C0 → C3)** and re-run every attack at each stage — proving with measurements that each defense works, and at what cost (latency, CPU/RAM, TLS handshake time).

> Course project — IoT Security, ENSI   (National School of Computer Sciences of Tunisia).

---

## 🎯 Objective

By default an MQTT broker is **completely open**: no encryption, no password, anyone can read or write any topic. This lab quantifies that risk and the effectiveness of each countermeasure through a reproducible attack/defense methodology.

---

## 🏗️ Architecture

A simulated connected home running entirely in an isolated Docker network (`172.30.0.0/24`):

| Container | Role |
|-----------|------|
| `broker` | Mosquitto MQTT broker (ports 1883 / 8883) — the component under test |
| `publisher` | Virtual temperature sensor (publishes `maison/salon/temperature`) |
| `dashboard` | Subscriber that displays all readings |
| `climatiseur` | Actuator — turns ON when temperature > 24 °C (makes tampering visible) |
| `attacker` | Debian box with `tshark`, `ettercap`, `scapy`, `paho-mqtt` |

No physical hardware required — the "sensor" is a script generating random values.

---

## 🛡️ Security Profiles

| Defense mechanism | C0 | C1 | C2 | C3 |
|-------------------|:--:|:--:|:--:|:--:|
| Password authentication | ✗ | ✓ | ✓ | ✓ |
| ACL (per-topic authorization) | ✗ | ✗ | ✓ | ✓ |
| TLS encryption (port 8883) | ✗ | ✗ | ✓ | ✓ |
| mTLS (client certificate required) | ✗ | ✗ | ✗ | ✓ |
| Anti-DoS limits + HMAC integrity | ✗ | ✗ | ✗ | ✓ |

**C0** = nothing → **C3** = fully hardened.

---

## 🚀 Quick Start

```bash
# 1. Clone
git clone https://github.com/<account>/mqtt-security-hardening-lab.git
cd mqtt-security-hardening-lab

# 2. Generate certificates & password files
./scripts/gen_certs.sh
./scripts/gen_passwd.sh

# 3. Launch the lab (profile C0 by default)
chmod +x scripts/*.sh
docker compose up -d --build

# 4. Watch it work
docker compose logs -f dashboard
```

Switch profiles by editing `.env` (`PROFILE`, `PORT`, `MQ_USER`, `MQ_PASS`, `MTLS`) then `docker compose down && docker compose up -d`.

---

## 📁 Repository Structure
.
├── docker-compose.yml # 5 containers + isolated network

├── .env # selects the active profile

├── profiles/c0..c3/ # Mosquitto configs (passwd, acl, mosquitto.conf)

├── certs/ # CA + broker + client certs (git-ignored)

├── scripts/ # device scripts + attack/defense/benchmark scripts

├── attacker/Dockerfile # attacker image

├── results/ # measurements (CSV, pcap)

└── report/ # final report

---

## 🔬 Attacks vs. Profiles

| Attack | Property | C0 | C1 | C2 | C3 |
|--------|----------|:--:|:--:|:--:|:--:|
| Sniffing | Confidentiality | ❌ | ❌ | ✅ | ✅ |
| Brute force | Authentication | n/a | ❌ | ❌ | ✅ |
| Unauthorized / wildcard | Authorization | ❌ | ❌ | ✅ | ✅ |
| MiTM tampering | Integrity | ❌ | ❌ | ✅ | ✅ |
| DoS (flood / SlowTT) | Availability | ❌ | ⚠️ | ⚠️ | ✅ |

❌ attack succeeds · ⚠️ partial · ✅ blocked *(filled with real measurements)*

---

## 👥 Team & Responsibilities

| Member | Axis |
|--------|------|
| M1 | Confidentiality — sniffing attack, TLS/mTLS, certificate management, global benchmarks |
| M2 | Access control — brute force, wildcard abuse, authentication, ACL |
| M3 | Integrity & availability — MiTM tampering, DoS (flood, Last-Will, SlowTT), HMAC, resource limits |

---

## 📚 References

1. Sousa et al., *MQTT attacks in a simulated smart home*, arXiv 2026.
2. Derkach et al., *Security evaluation of MQTT configurations*, CEUR 2026.
3. Husnain et al., *MQTT vulnerability analysis & Suricata parsing*, MDPI Sensors 2022.
4. Hadded et al., *DoS taxonomy for MQTT (SlowTT)*, SOFTCOM 2022.
5. IOTSECFOR 2021 — *MQTTSA broker auditing tool*.

---

## ⚠️ Disclaimer

For educational use only, inside the isolated Docker network. Do not run these attacks against systems you do not own.
EOF
