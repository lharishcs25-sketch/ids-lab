# STRIDE threat model (scoped to detection blind spots)
| STRIDE | Lab example | Asset | Visible to signature IDS? |
|---|---|---|---|
| Spoofing | ARP / DNS spoofing | Gateway, DNS | Partly |
| Tampering | HTTP content altered in transit | Web server | Yes (plaintext) |
| Repudiation | No central logs | All hosts | No |
| Info disclosure | Cleartext HTTP credentials | Web server | Yes (plaintext) |
| Denial of service | SYN flood | Web server | Partly |
| Elevation of privilege | SSH brute force then takeover | SSH host | No (encrypted) |

## Risk (Likelihood x Impact, 1 to 5)
| Threat | Asset | L | I | Score | Rating |
|---|---|---|---|---|---|
| Cleartext credentials | Web server | 4 | 5 | 20 | High |
| SSH brute force | SSH host | 3 | 4 | 12 | Medium |
| SYN flood | Web server | 3 | 3 | 9 | Medium |

Risk is also weighted by detectability: threats invisible to signatures (encrypted) need behavioural analysis and are re-baselined first.

## Initial controls
Preventive: enforce HTTPS, SSH key auth, default-deny firewall (ufw). Detective: Wireshark baseline, IDS alerts (later phases). Corrective: VM snapshot restore, patching.
