# Linux Server Setup (Low-RAM, No AI)

Optimized bootstrap for a small Linux server (VPS). No AI models, no GPU. Focus: security, low memory footprint, simple ops.

## Target

- OS: Debian 12 (Bookworm) minimal or Ubuntu Server 24.04 LTS minimal
- RAM: 1-4 GB (works on 1 GB with swap)
- Disk: 20+ GB SSD
- Role: host small web apps / APIs behind a reverse proxy

## Quick start

```bash
# On a fresh server (as root):
git clone https://github.com/YOUR_USER/server-setup.git
cd server-setup
sudo bash install.sh
```

The script asks a few questions, then runs all steps. You can also run steps alone:

```bash
sudo bash scripts/01-base.sh
sudo bash scripts/02-security.sh
...
```

## What it does

1. `01-base.sh` - apt update/upgrade, essentials, unattended upgrades, timezone, swap
2. `02-security.sh` - SSH hardening (keys only, no root), UFW firewall, fail2ban
3. `03-docker.sh` - Docker + Compose (optional, for app containers)
4. `04-caddy.sh` - Caddy reverse proxy with automatic HTTPS
5. `05-monitoring.sh` - lightweight monitoring (netdata optional, or just basic)
6. `06-backup.sh` - backup script + cron
7. `07-tuning.sh` - kernel/sysctl tuning for low RAM

## Layout

```
.
├── install.sh
├── scripts/        # numbered setup steps
├── config/         # config files copied into place
├── docs/           # usage notes
└── .env.example
```

## After install

- Log in with your SSH key: `ssh deploy@SERVER_IP`
- Put apps in `/opt/apps/` (docker-compose)
- Edit `/etc/caddy/Caddyfile`, then `systemctl reload caddy`
- Check status: `systemctl status caddy docker fail2ban`

## Safety

- Run on a FRESH server. Scripts change SSH/firewall config.
- Keep a console/VNC access in case you lock yourself out.
- Back up before running on an existing machine.

## License

MIT
