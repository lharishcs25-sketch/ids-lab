#!/usr/bin/env bash
# Run from the CLIENT (laptop / WSL / second VM): ./gen_traffic.sh [TARGET_IP] [MINUTES]
# Mixes plaintext (HTTP, DNS) and encrypted (HTTPS, SSH) traffic for the baseline.
T=${1:-192.168.56.101}; M=${2:-15}; END=$(( $(date +%s) + M*60 ))
echo "[*] Generating traffic to $T for $M min (Ctrl+C to stop)"
while [ "$(date +%s)" -lt "$END" ]; do
  curl -s  -o /dev/null "http://$T/"
  curl -sk -o /dev/null "https://$T/"
  curl -s  -o /dev/null -u student:password123 "http://$T/"      # cleartext credentials (lab only)
  dig @"$T" lab.local +short >/dev/null 2>&1 || nslookup lab.local "$T" >/dev/null 2>&1
  ssh -o BatchMode=yes -o StrictHostKeyChecking=no -o ConnectTimeout=3 "kali@$T" true 2>/dev/null  # SSH handshake
  sleep $((RANDOM % 4 + 2))
done
echo "[+] Done"
