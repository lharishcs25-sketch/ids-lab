# Asset inventory and IP plan
Lab subnet: 192.168.56.0/24 (VirtualBox host-only). Kali VM: 192.168.56.101. Client: [laptop host-only IP]. Gateway: virtual host-only switch.

| Asset | Role | Services | Traffic | C | I | A |
|---|---|---|---|---|---|---|
| Web server (nginx) | Hosts site | 80, 443 | Plaintext + TLS | H | H | H |
| DNS (dnsmasq) | Name resolution | 53 | Plaintext | M | M | H |
| SSH host | Remote admin | 22 | Encrypted | H | H | M |
| Gateway / switch | Connectivity | n/a | All flows | L | M | H |
| Client | Traffic source | ephemeral | Mixed | M | L | L |
| Analyst (Kali, Wireshark) | Passive capture | n/a | Observes | M | M | L |

Communication paths: Client to Kali over HTTP 80, HTTPS 443, DNS 53/udp, SSH 22.
