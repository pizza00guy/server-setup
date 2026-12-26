#!/usr/bin/env bash
# 02-security.sh - SSH hardening, firewall, fail2ban
set -euo pipefail

: "${ADMIN_USER:=deploy}"

echo "[02] Security hardening"

# SSH hardening
cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak 2>/dev/null || true
cat > /etc/ssh/sshd_config.d/99-hardening.conf <<'EOF'
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
AuthenticationMethods publickey
X11Forwarding no
AllowTcpForwarding no
MaxAuthTries 3
ClientAliveInterval 300
ClientAliveCountMax 2
EOF
systemctl restart ssh || systemctl restart sshd

# UFW firewall
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp comment 'SSH'
ufw allow 80/tcp comment 'HTTP'
ufw allow 443/tcp comment 'HTTPS'
ufw --force enable

# fail2ban
cat > /etc/fail2ban/jail.local <<'EOF'
[DEFAULT]
bantime = 1h
findtime = 10m
maxretry = 5

[sshd]
enabled = true
port = ssh
filter = sshd
logpath = /var/log/auth.log
maxretry = 3
EOF
systemctl enable --now fail2ban

echo "[02] Done"
echo "  SSH: key-only, no root login"
echo "  Firewall: only 22/80/443 open"
echo "  fail2ban: active"
