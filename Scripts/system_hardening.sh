#!/bin/bash
# ==============================================================================
# Script Name: system_hardening.sh
# Description: Enforces RSA-only SSH authentication and configures default-deny
#              UFW firewall rules for DDP ehf. (ddp.is) Linux hosts.
# ==============================================================================
set -e

if [[ $EUID -ne 0 ]]; then
  echo "Error: Run with sudo (sudo ./system_hardening.sh [server|client])"
  exit 1
fi

ROLE="${1:-client}"

# 1. Enforce RSA key-only SSH authentication
cat << 'SSHEOF' > /etc/ssh/sshd_config.d/99-ddp-hardening.conf
PubkeyAuthentication yes
PubkeyAcceptedAlgorithms +ssh-rsa
PasswordAuthentication no
KbdInteractiveAuthentication no
ChallengeResponseAuthentication no
PermitRootLogin no
MaxAuthTries 3
X11Forwarding no
SSHEOF

sshd -t && systemctl restart ssh

# 2. Configure default-deny UFW firewall
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp comment 'SSH RSA-only'

if [[ "$ROLE" == "server" ]]; then
  ufw allow 53 comment 'BIND9 DNS'
  ufw allow 67/udp comment 'ISC DHCP Server'
  ufw allow 80/tcp comment 'Apache Roundcube Webmail'
  ufw allow 123/udp comment 'Chrony NTP Master'
  ufw allow 514 comment 'Centralized Rsyslog'
  ufw allow 631/tcp comment 'CUPS Shared Printers'
  ufw allow 25/tcp comment 'Postfix SMTP'
  ufw allow 143/tcp comment 'Dovecot IMAP'
fi

ufw --force enable
ufw status numbered
