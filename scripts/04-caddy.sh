#!/usr/bin/env bash
# 04-caddy.sh - Caddy reverse proxy with auto HTTPS
set -euo pipefail

echo "[04] Caddy install"

apt-get install -y debian-keyring debian-archive-keyring apt-transport-https
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | tee /etc/apt/sources.list.d/caddy-stable.list
apt-get update
apt-get install -y caddy

# Install example Caddyfile
mkdir -p /etc/caddy
cp "$(dirname "$0")/../config/caddy/Caddyfile" /etc/caddy/Caddyfile 2>/dev/null || true

systemctl enable --now caddy
systemctl reload caddy

echo "[04] Done"
echo "  Caddy running on :80/:443"
echo "  Edit /etc/caddy/Caddyfile then: systemctl reload caddy"
