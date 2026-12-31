#!/bin/sh
# Mesure du handshake TLS - a lancer depuis le container attacker (profil C2)
python3 - << 'PY'
import socket, ssl, time, statistics
N = 100
ctx = ssl.create_default_context(cafile="/certs/ca.crt")
ctx.hostname_checks_common_name = True  # nos certificats utilisent le CN
tcp, tls = [], []
for i in range(N):
    t0 = time.perf_counter()
    s = socket.create_connection(("broker", 8883), timeout=5)
    t1 = time.perf_counter()
    c = ctx.wrap_socket(s, server_hostname="broker")
    t2 = time.perf_counter()
    version = c.version()
    c.close()
    tcp.append((t1 - t0) * 1000)
    tls.append((t2 - t1) * 1000)
with open("/results/handshake_c2.csv", "w") as f:
    f.write("essai,tcp_ms,tls_ms\n")
    for i, (a, b) in enumerate(zip(tcp, tls), 1):
        f.write(f"{i},{a:.3f},{b:.3f}\n")
print(f"{N} connexions, version {version}")
for nom, v in (("TCP", tcp), ("TLS", tls)):
    print(f"{nom} : moyenne {statistics.mean(v):.2f} ms | mediane {statistics.median(v):.2f} ms | min {min(v):.2f} | max {max(v):.2f}")
PY
