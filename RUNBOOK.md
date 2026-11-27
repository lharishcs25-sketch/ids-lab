# Runbook: do these in order (about 3 hours, split across four people)
| # | Task | Owner | Evidence for slide |
|---|---|---|---|
| 1 | VirtualBox: Kali VM, Adapter 1 NAT + Adapter 2 Host-only, `ip a` | Member 1 | 3 |
| 2 | `sudo ./scripts/setup_lab.sh`, then snapshot `lab-ready` | Member 1 | 3 (verification output) |
| 3 | `sudo ./scripts/capture.sh eth1 15` on Kali | Member 3 | 4 |
| 4 | `./scripts/gen_traffic.sh` on the client during the capture | Member 2 | 4 |
| 5 | `python3 scripts/analyze_baseline.py captures/baseline.pcapng` | Member 4 | 4 (script output) |
| 6 | Wireshark screenshots: Protocol Hierarchy, Conversations, `http` Follow Stream, `dns`, `tls.handshake.type==1`, `ssh` | Member 4 | 4, 6 |
| 7 | Push the repo to GitHub, screenshot folders and commits (everyone commits at least once) | All | 6 |
| 8 | Fill names, USNs, team name, commit counts in the deck | Member 1 | 1, 6 |

Troubleshooting: no `eth1` IP -> `sudo dhclient eth1`; dnsmasq fails -> setup script prints who holds port 53; no packets -> pick the host-only interface and start the capture before the traffic.
