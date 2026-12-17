#!/bin/sh
# Filtrage sur ns1 : le port 53 (TCP et UDP) n'est ouvert qu'au LAN
ufw default deny incoming
ufw default allow outgoing
ufw allow from 192.168.1.0/24 to any port 53 proto udp
ufw allow from 192.168.1.0/24 to any port 53 proto tcp
ufw allow in on enp0s8 to any port 67 proto udp      # DHCP Kea
ufw allow from 192.168.1.0/24 to any port 22 proto tcp     # SSH srv-web
ufw allow from 192.168.1.0/24 to any port 6080 proto tcp   # noVNC srv-web
ufw --force enable
ufw status verbose
