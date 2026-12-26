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

# CPU governor: ondemand for server use (saves power/heat on FX CPUs)
if command -v cpufreq-set >/dev/null 2>&1; then
  cpufreq-set -g ondemand 2>/dev/null || true
fi
# Also set via sysfs for all cores
echo 'ondemand' > /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor 2>/dev/null || true

# Make governor persistent across reboots
cat > /etc/systemd/system/cpu-governor.service <<'EOF'
[Unit]
Description=Set CPU governor to ondemand
After=multi-user.target

[Service]
Type=oneshot
ExecStart=/bin/bash -c "echo ondemand > /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor"
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable cpu-governor.service 2>/dev/null || true

# GPU power management (only if AMD GPU present)
if lspci | grep -qi 'radeon\|amdgpu'; then
  echo "[07] AMD GPU detected - applying power management"
  # Find the card
  for card in /sys/class/drm/card*/device; do
    if [ -f "$card/power_dpm_state" ]; then
      echo 'balanced' > "$card/power_dpm_state" 2>/dev/null || true
    fi
    if [ -f "$card/power_dpm_force_performance_level" ]; then
      echo 'auto' > "$card/power_dpm_force_performance_level" 2>/dev/null || true
    fi
  done
  echo "  GPU: power_dpm_state=balanced, performance_level=auto"
  echo "  Tip: remove GPU entirely if not needed for compute (saves ~275W)"
fi

echo "[07] Done"
echo "  Swappiness=10, cache pressure=50"
echo "  CPU governor: ondemand"
echo "  GPU power management: applied (if AMD GPU present)"
