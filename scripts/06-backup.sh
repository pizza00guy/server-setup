#!/usr/bin/env bash
# 06-backup.sh - backup script + daily cron
set -euo pipefail

echo "[06] Backup setup"

mkdir -p /opt/backups

cat > /usr/local/bin/backup-server <<'EOF'
#!/bin/bash
# Simple backup: tar /opt/apps and /etc/caddy, keep 7 days
set -euo pipefail
DEST="/opt/backups"
DATE=$(date +%Y%m%d-%H%M)
ARCHIVE="$DEST/backup-$DATE.tar.gz"

tar -czf "$ARCHIVE" /opt/apps /etc/caddy /etc/ssh/sshd_config.d 2>/dev/null || true

# Remove backups older than 7 days
find "$DEST" -name "backup-*.tar.gz" -mtime +7 -delete

echo "Backup created: $ARCHIVE"
EOF
chmod +x /usr/local/bin/backup-server

# Daily cron at 03:00
( crontab -l 2>/dev/null | grep -v backup-server ; echo "0 3 * * * /usr/local/bin/backup-server >> /var/log/backup.log 2>&1" ) | crontab -

echo "[06] Done"
echo "  Daily backup at 03:00 -> /opt/backups"
echo "  Manual: backup-server"
