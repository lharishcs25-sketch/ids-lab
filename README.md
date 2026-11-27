# Project 8: Network Traffic Analysis and Intrusion Detection Laboratory
Cybersecurity Skill Lab, Semester III (BMS College of Engineering). Team: [Trojan / HARISH,SOURAV,SUSHMITHA,VARUN]

## Idea
An IDS is only as accurate as its definition of "normal". Networks change, so a baseline that is never revised drifts: attacks blend in and legitimate activity is flagged. This project builds an isolated lab that evolves on a schedule so baseline age and detection accuracy can be measured. Plaintext (HTTP, DNS) and encrypted (HTTPS, SSH) services are mixed on purpose to show what signature tools cannot see.

## Lab (Phase 1)
- VirtualBox + Kali Linux VM (server and capture point), Adapter 1 NAT, Adapter 2 Host-only (`192.168.56.0/24`)
- Services: nginx (80/443, self-signed TLS), OpenSSH (22), dnsmasq (53)
- Client: host laptop generating mixed traffic; Wireshark/tshark capture on the host-only interface
- Isolated network only. Run attacks or scans only inside this lab.

## Quick start
```bash
# on Kali (server + capture)
sudo ./scripts/setup_lab.sh               # installs and configures all services, prints verification
sudo ./scripts/capture.sh eth1 15         # 15-minute capture -> captures/baseline.pcapng
# on the client, while the capture runs
./scripts/gen_traffic.sh 192.168.56.101 15      # or scripts/gen_traffic.ps1 on Windows
# on Kali, afterwards
python3 scripts/analyze_baseline.py captures/baseline.pcapng
```
Results land in `results/` (summary, per-flow features, chart).

## Layout
`/scripts` automation · `/captures` pcaps (not committed) · `/results` analysis output · `/docs` asset inventory, threat model, runbook · `/diagrams` topology

## Roadmap
Sem III lab + baseline + threat model · Sem IV authorized VAPT + signature IDS · Sem V SOC monitoring, anomaly detection and IR · Sem VI hardening, secure Azure, final signature-only vs hybrid comparison
