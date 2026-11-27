#!/usr/bin/env bash
# Project 8 lab setup for the Kali VM (run once): sudo ./scripts/setup_lab.sh [LAB_IP]
# Installs nginx (HTTP/HTTPS), OpenSSH, dnsmasq (DNS) and analysis tools. Safe to re-run.
set -u
[ "$EUID" -eq 0 ] || { echo "Run with sudo."; exit 1; }
LAB_IP=${1:-$(ip -4 -o addr show | awk '{print $4}' | grep -m1 '^192\.168\.56\.' | cut -d/ -f1)}
if [ -z "$LAB_IP" ]; then
  echo "No 192.168.56.x address found. Enable VirtualBox Adapter 2 (Host-only), then: sudo dhclient eth1"
  echo "Or pass the IP manually: sudo ./scripts/setup_lab.sh 192.168.56.101"; exit 1
fi
echo "[*] Lab IP: $LAB_IP"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y nginx dnsmasq openssh-server openssl tshark dnsutils curl python3-pandas python3-matplotlib
systemctl stop apache2 2>/dev/null || true

echo "[*] Web content + self-signed TLS certificate"
echo "<h1>Project 8 lab web server</h1><p>$LAB_IP</p>" > /var/www/html/index.html
[ -f /etc/ssl/certs/lab.crt ] || openssl req -x509 -nodes -days 90 -newkey rsa:2048 \
  -keyout /etc/ssl/private/lab.key -out /etc/ssl/certs/lab.crt -subj "/CN=lab.local"
cat > /etc/nginx/conf.d/lab-ssl.conf <<CONF
server {
    listen 443 ssl default_server;
    ssl_certificate /etc/ssl/certs/lab.crt;
    ssl_certificate_key /etc/ssl/private/lab.key;
    root /var/www/html;
}
CONF
nginx -t && systemctl enable nginx && systemctl restart nginx

echo "[*] SSH"
systemctl enable --now ssh

echo "[*] DNS (dnsmasq), idempotent config block"
sed -i '/# BEGIN LAB/,/# END LAB/d;/^bind-interfaces$/d;/^listen-address=/d;/^address=\/lab\.local\//d' /etc/dnsmasq.conf
cat >> /etc/dnsmasq.conf <<CONF
# BEGIN LAB
listen-address=$LAB_IP
bind-interfaces
address=/lab.local/$LAB_IP
# END LAB
CONF
if dnsmasq --test && systemctl restart dnsmasq; then echo "[+] dnsmasq running"
else
  echo "[!] dnsmasq failed. Who holds port 53:"; ss -lunp | grep ':53 ' ; ss -ltnp | grep ':53 '
  journalctl -xeu dnsmasq --no-pager | tail -15
  echo "If systemd-resolved is listed: sudo systemctl disable --now systemd-resolved && sudo systemctl restart dnsmasq"
fi

echo; echo "=== Verification (screenshot this for slide 3) ==="
ss -tlnp | grep -E ':(22|80|443) '; ss -ulnp | grep ':53 '
curl -s -o /dev/null -w "HTTP  %{http_code}\n" http://127.0.0.1/
curl -sk -o /dev/null -w "HTTPS %{http_code}\n" https://127.0.0.1/
dig @"$LAB_IP" lab.local +short
echo "[*] Take a VirtualBox snapshot now: 'lab-ready'"
