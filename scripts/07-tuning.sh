#!/usr/bin/env bash
# 07-tuning.sh - kernel/sysctl tuning for low RAM
set -euo pipefail

echo "[07] Tuning for low RAM"

cat > /etc/sysctl.d/99-server-tuning.conf <<'EOF'
# Swappiness: prefer RAM, swap only when needed
vm.swappiness = 10
# Reduce cache pressure
vm.vfs_cache_pressure = 50
# Network buffers (modest)
net.core.somaxconn = 1024
net.ipv4.tcp_max_syn_backlog = 2048
# Security
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
net.ipv4.tcp_syncookies = 1
net.ipv4.ip_forward = 0
EOF
sysctl --system

# Disable unnecessary services
systemctl disable --now bluetooth 2>/dev/null || true
systemctl disable --now cups 2>/dev/null || true

echo "[07] Done"
echo "  Swappiness=10, cache pressure=50"
