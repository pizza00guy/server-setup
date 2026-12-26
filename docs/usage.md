# Usage

## Deploy an app

Put your app in `/opt/apps/myapp/` with a `docker-compose.yml`, then:

```bash
cd /opt/apps/myapp
docker compose up -d
```

Add a site to `/etc/caddy/Caddyfile`:

```
myapp.example.com {
    reverse_proxy localhost:3000
}
```

Reload Caddy:

```bash
systemctl reload caddy
```

## Useful commands

- `server-status` - quick overview
- `backup-server` - manual backup
- `docker ps` - running containers
- `journalctl -u caddy -f` - Caddy logs
- `ufw status` - firewall rules

## Updates

```bash
apt-get update && apt-get upgrade -y
```

Unattended upgrades handle security patches automatically.
