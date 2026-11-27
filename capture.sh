#!/usr/bin/env bash
# On Kali: sudo ./scripts/capture.sh [IFACE] [MINUTES]   (start BEFORE gen_traffic on the client)
IF=${1:-eth1}; M=${2:-15}; mkdir -p captures
echo "[*] Capturing on $IF for $M min -> captures/baseline.pcapng"
tshark -i "$IF" -a duration:$((M*60)) -w captures/baseline.pcapng
echo "[+] Saved. Next: python3 scripts/analyze_baseline.py captures/baseline.pcapng"
