#!/bin/sh
# Latence de livraison MQTT - usage : sh /scripts/bench_latency.sh c0|c2
python3 - "$1" << 'PY'
import csv, ssl, statistics, sys, threading, time
import paho.mqtt.client as mqtt
profil = sys.argv[1]
if profil not in ("c0", "c2"):
    sys.exit("usage : bench_latency.sh c0|c2")
N, SUJET = 200, "bench/latence"
port = 1883 if profil == "c0" else 8883
recu, pret, mesures = threading.Event(), threading.Event(), []

def client():
    c = mqtt.Client()
    if port == 8883:
        ctx = ssl.create_default_context(cafile="/certs/ca.crt")
        ctx.hostname_checks_common_name = True
        ctx.verify_flags &= ~ssl.VERIFY_X509_STRICT
        c.tls_set_context(ctx)
    return c

def message(c, u, m):
    mesures.append((time.perf_counter() - float(m.payload)) * 1000)
    recu.set()

sub, pub = client(), client()
sub.on_message = message
sub.on_subscribe = lambda *a: pret.set()
for c in (sub, pub):
    c.connect("broker", port)
    c.loop_start()
sub.subscribe(SUJET)
if not pret.wait(5):
    sys.exit("abonnement impossible")
time.sleep(0.5)
for i in range(N):
    recu.clear()
    pub.publish(SUJET, repr(time.perf_counter()))
    if not recu.wait(5):
        sys.exit(f"message {i + 1} perdu")
    time.sleep(0.1)
for c in (sub, pub):
    c.disconnect()
    c.loop_stop()
with open(f"/results/latence_{profil}.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["essai", "latence_ms"])
    w.writerows((i, f"{v:.3f}") for i, v in enumerate(mesures, 1))
p95 = sorted(mesures)[int(0.95 * N) - 1]
print(f"{profil} : {N} messages, port {port}")
print(f"moyenne {statistics.mean(mesures):.2f} ms | mediane {statistics.median(mesures):.2f} ms | p95 {p95:.2f} | max {max(mesures):.2f}")
PY