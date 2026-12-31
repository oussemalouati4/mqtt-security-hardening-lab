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
git clone https://github.com/oussemalouati4/mqtt-security-hardening-lab.git
cd mqtt-security-hardening-lab

# 2. Generate the certificates (required before the first start)
bash scripts/gen_certs.sh

# 3. Launch the lab (profile C0 by default)
docker compose up -d --build

# 4. Watch it work
docker compose logs -f dashboard
```

Switch profiles by editing `.env` (`PROFILE`, `PORT`, `MQ_USER`, `MQ_PASS`, `MTLS`) then `docker compose down && docker compose up -d`.

---

## 📁 Repository Structure

```text
.
├── docker-compose.yml     5 containers + isolated network
├── .env                   active profile (C0 by default)
├── profiles/              one Mosquitto configuration per profile
├── scripts/               devices, certificates, attacks, benchmarks
├── attacker/Dockerfile    attacker image
└── results/               measurements (CSV)
```

`certs/` is generated locally by `scripts/gen_certs.sh` and never committed.

---

## 🔬 Attacks vs. Profiles

| Attack | Property | C0 | C1 | C2 | C3 |
|--------|----------|:--:|:--:|:--:|:--:|
| Sniffing | Confidentiality | ❌ | 🔜 | ✅ | 🔜 |
| Wildcard subscription | Authorization | ❌ | 🔜 | 🔜 | 🔜 |
| Brute force | Authentication | n/a | 🔜 | 🔜 | 🔜 |
| MiTM tampering | Integrity | 🔜 | 🔜 | 🔜 | 🔜 |
| DoS (flood / SlowTT) | Availability | 🔜 | 🔜 | 🔜 | 🔜 |

❌ attack succeeds · ✅ blocked · 🔜 not tested yet

C2 currently runs TLS only: passwords and ACLs are not integrated yet. Mutual TLS is tested alone in `profiles/c3-mtls`, where a client without a certificate is refused.

---

## 📊 Confidentiality Results (M1)

| Test | Result |
|------|--------|
| 10 s network capture on C0 | topic readable, 15 matching lines |
| Same capture with TLS (C2) | 0 matching lines |
| Mutual TLS, client without a certificate | refused |
| Mutual TLS, client with a certificate | accepted |
| Fake broker, sensor checks with our CA | refused (`UNKNOWN_CA`) |
| Fake broker, sensor trusts the attacker's CA | message read by the attacker |
| TLS 1.3 handshake, 100 connections | 1.62 ms on average |
| Message latency, 200 messages | 0.75 ms without TLS, 0.86 ms with TLS |

Reproduce with `atk_sniff.sh`, `atk_fake_broker.sh`, `bench_handshake.sh` and `bench_latency.sh`. Raw timings are in `results/`. All tests ran on a single machine.

The complete `c3` profile starts only once the password and ACL files are added.

---

## 👥 Team & Responsibilities

| Member | Axis |
|--------|------|
| M1 (Oussema Louati) | Shared Docker lab. Confidentiality — sniffing attack, TLS/mTLS, certificate management, global benchmarks |
| M2 | Access control — brute force, wildcard abuse, authentication, ACL |
| M3 | Integrity & availability — MiTM tampering, DoS (flood, Last-Will, SlowTT), HMAC, resource limits |

---

## 📚 References

1. Sousa et al., *Security Analysis of a Communication Protocol: MQTT*, arXiv:2605.15804, 2026.
2. Derkach et al., *Testing and assessing the security of the MQTT protocol in IoT environments under simulated cyberattacks*, CEUR-WS Vol-4223, 2026.
3. Husnain et al., *Preventing MQTT Vulnerabilities Using IoT-Enabled Intrusion Detection System*, Sensors, 2022.
4. Hadded et al., *An Assessment Platform of Cybersecurity Attacks against the MQTT Protocol using SIEM*, SoftCOM 2022.
5. IOTSECFOR 2021, MQTT denial-of-service, TLS overhead and MQTTSA: https://st.fbk.eu/complementary/IOTSECFOR2021/

---

## ⚠️ Disclaimer

For educational use only, inside the isolated Docker network. Do not run these attacks against systems you do not own.
