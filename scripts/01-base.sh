#!/usr/bin/env bash
# 01-base.sh - base system, updates, swap, essentials
set -euo pipefail

: "${HOSTNAME:=server}"
: "${ADMIN_USER:=deploy}"

echo "[01] Base system setup"

# Hostname
hostnamectl set-hostname "$HOSTNAME"
sed -i "s/^127.0.1.1.*/127.0.1.1 $HOSTNAME/" /etc/hosts

# Non-interactive apt
export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends \
  ca-certificates curl wget gnupg lsb-release \
  vim nano htop tmux git unzip rsync \
  ufw fail2ban unattended-upgrades \
  apt-transport-https software-properties-common

# Create admin user
if ! id "$ADMIN_USER" >/dev/null 2>&1; then
  useradd -m -s /bin/bash "$ADMIN_USER"
  usermod -aG sudo "$ADMIN_USER"
  echo "$ADMIN_USER ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/$ADMIN_USER"
  chmod 440 "/etc/sudoers.d/$ADMIN_USER"
fi

# SSH key for admin user
if [ -n "${SSH_KEY:-}" ]; then
  USER_HOME=$(getent passwd "$ADMIN_USER" | cut -d: -f6)
  mkdir -p "$USER_HOME/.ssh"
  echo "$SSH_KEY" >> "$USER_HOME/.ssh/authorized_keys"
  chown -R "$ADMIN_USER:$ADMIN_USER" "$USER_HOME/.ssh"
  chmod 700 "$USER_HOME/.ssh"
  chmod 600 "$USER_HOME/.ssh/authorized_keys"
fi

# Swap (important for low RAM)
if [ ! -f /swapfile ]; then
  fallocate -l 2G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

# Timezone
timedatectl set-timezone UTC

# Unattended upgrades
cat > /etc/apt/apt.conf.d/51unattended-upgrades-custom <<'EOF'
Unattended-Upgrade::Automatic-Reboot "false";
Unattended-Upgrade::Remove-Unused-Dependencies "true";
EOF
dpkg-reconfigure -f noninteractive unattended-upgrades

echo "[01] Done"
