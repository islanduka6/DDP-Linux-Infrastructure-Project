# DDP ehf. Linux Enterprise Infrastructure Project (`ddp.is`)

**Course:** Linux Level 7 — Final Group Assignment (20%)  
**Group Members:** Laurynas Varskevicius, Khusrav Vokhidov,Aleksei Jónsson  
**Domain:** `ddp.is` (`192.168.100.0/24`)  

## Executive Summary
This repository contains the complete architecture, automation scripts, hardened service configurations, Nmap security scans, and deployment documentation for **DDP ehf.** (`ddp.is`), built across three Ubuntu Server/Desktop virtual machines (`server1.ddp.is`, `client1.ddp.is`, and `client2.ddp.is`).

## Infrastructure Overview

| Hostname | Role | Private IP (`ddp-private`) | External IP | Key Services |
| :--- | :--- | :--- | :--- | :--- |
| `server1.ddp.is` | Core Infrastructure Server | `192.168.100.10/24` (`ens37`) | DHCP NAT (`ens33`) | ISC DHCP, BIND9 DNS, Chrony NTP Master, Rsyslog Server, Postfix + Dovecot + Roundcube, CUPS, UFW |
| `client1.ddp.is` | Employee Workstation 1 | `192.168.100.50/24` (`ens33`) | Via `server1` | Chrony Client, Rsyslog Forwarding, SSH RSA-Only, UFW |
| `client2.ddp.is` | Employee Workstation 2 | `192.168.100.51/24` (`ens33`) | Via `server1` | Chrony Client, Rsyslog Forwarding, SSH RSA-Only, UFW |

## Implemented Components (Parts 1–12)
1. **Virtualization & Domain Identity:** Cloned VMs configured with FQDNs under `ddp.is`.
2. **Dual-NIC Segmentation:** `server1` bridged between external NAT (`ens33`) and isolated LAN segment `ddp-private` (`ens37`).
3. **DHCP Server (`isc-dhcp-server`):** Dynamic address allocation (`192.168.100.50–150`), gateway, and DNS distribution.
4. **DNS Server (`BIND9`):** Forward (`ddp.is`) and reverse (`100.168.192.in-addr.arpa`) zones with `A`, `CNAME`, `MX`, and `PTR` records.
5. **Automated User & Group Provisioning:** `create_users.sh` provisions 30 employee accounts across `IT`, `Management`, `Sales`, and `HR`.
6. **Automated Weekly Backups:** `backup_home.sh` scheduled every Friday at midnight (`0 0 * * 5`) with 30-day retention.
7. **Time Synchronization (`Chrony`):** Stratum-validated NTP master on `server1` synchronizing `client1` and `client2`.
8. **Centralized Logging (`Rsyslog`):** TCP/UDP port 514 log aggregation into `/var/log/remote/<hostname>/`.
9. **Enterprise Email (`Postfix` + `Dovecot` + `Roundcube`):** Local `Maildir/` delivery and webmail interface at `http://192.168.100`.
10. **Shared Printing (`CUPS`):** Group-based printer access control (`IT` & `Management` print + manage; department groups print only).
11. **SSH Hardening:** 4096-bit RSA key-based authentication enforced; root and password logins disabled across all hosts.
12. **Firewall & Port Verification (`UFW` + `Nmap`):** Default-deny incoming policies verified with full TCP port scans.
