# DDP ehf. (`ddp.is`) Configuration & Operations Guide

## 1. Network & Name Resolution
- **Subnet:** `192.168.100.0/24` (`ddp-private` LAN segment)
- **DNS Forward Zone:** `/etc/bind/zones/db.ddp.is`
- **DNS Reverse Zone:** `/etc/bind/zones/db.192.168.100`
- **DHCP Scope:** `192.168.100.50` – `192.168.100.150` (`/etc/dhcp/dhcpd.conf`)

## 2. User Provisioning & Weekly Backups
- Run `sudo ./Scripts/create_users.sh Users.txt` to provision all 30 employees and 4 department groups (`IT`, `Management`, `Sales`, `HR`).
- Weekly `/home` backups execute automatically via root crontab (`0 0 * * 5 /usr/local/bin/backup_home.sh`) into `/var/backups/home_backups/`.

## 3. Security Hardening & Firewall Policy
- **SSH:** Only 4096-bit RSA keys in `~/.ssh/authorized_keys` are accepted (`PasswordAuthentication no`, `PermitRootLogin no`).
- **Server Firewall (`server1`):** Default deny incoming; allows `22/tcp`, `25/tcp`, `53`, `67/udp`, `80/tcp`, `123/udp`, `143/tcp`, `514`, `631/tcp`.
- **Client Firewalls (`client1`, `client2`):** Default deny incoming; allows `22/tcp` only.
