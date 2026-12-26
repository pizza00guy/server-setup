#!/usr/bin/env bash
# install.sh - bootstrap a fresh Linux server (low RAM, no AI models)
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Run as root: sudo bash install.sh"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Linux Server Setup (low RAM, no AI) ==="
echo
read -r -p "Server hostname (e.g. myserver): " HOSTNAME
read -r -p "Admin username to create (default: deploy): " ADMIN_USER
ADMIN_USER="${ADMIN_USER:-deploy}"
read -r -p "SSH public key (paste, or leave empty to skip): " SSH_KEY
read -r -p "Install Docker? (y/N): " INSTALL_DOCKER
read -r -p "Install Caddy reverse proxy? (y/N): " INSTALL_CADDY

export HOSTNAME ADMIN_USER SSH_KEY INSTALL_DOCKER INSTALL_CADDY

echo
echo "Hostname: $HOSTNAME"
echo "Admin user: $ADMIN_USER"
echo "Docker: ${INSTALL_DOCKER:-N}"
echo "Caddy: ${INSTALL_CADDY:-N}"
read -r -p "Proceed? (y/N): " CONFIRM
[ "$CONFIRM" = "y" ] || [ "$CONFIRM" = "Y" ] || { echo "Aborted."; exit 0; }

bash "$SCRIPT_DIR/scripts/01-base.sh"
bash "$SCRIPT_DIR/scripts/02-security.sh"
bash "$SCRIPT_DIR/scripts/07-tuning.sh"

if [[ "$INSTALL_DOCKER" =~ ^[Yy]$ ]]; then
  bash "$SCRIPT_DIR/scripts/03-docker.sh"
fi
if [[ "$INSTALL_CADDY" =~ ^[Yy]$ ]]; then
  bash "$SCRIPT_DIR/scripts/04-caddy.sh"
fi

bash "$SCRIPT_DIR/scripts/05-monitoring.sh"
bash "$SCRIPT_DIR/scripts/06-backup.sh"

echo
echo "=== Done ==="
echo "Log out and back in as: ssh $ADMIN_USER@<server-ip>"
echo "Reboot recommended: reboot"
