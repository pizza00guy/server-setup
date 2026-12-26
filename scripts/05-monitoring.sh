#!/usr/bin/env bash
# 05-monitoring.sh - lightweight monitoring
set -euo pipefail

echo "[05] Monitoring setup"

# Basic tools already installed (htop). Add a simple status script.
cat > /usr/local/bin/server-status <<'EOF'
#!/bin/bash
echo "=== $(hostname) ==="
echo "Uptime: $(uptime -p)"
echo "Load:   $(cat /proc/loadavg)"
echo "RAM:    $(free -h | awk '/^Mem:/ {print $3"/"$2}')"
echo "Disk:   $(df -h / | awk 'NR==2 {print $3"/"$2" ("$5")"}')"
echo "Docker: $(docker ps -q 2>/dev/null | wc -l) containers running"
EOF
chmod +x /usr/local/bin/server-status

# Optional: netdata (commented, heavy). Uncomment if wanted.
# bash <(curl -Ss https://my-netdata.io/kickstart.sh) --dont-wait

echo "[05] Done"
echo "  Run 'server-status' anytime for a quick overview"
