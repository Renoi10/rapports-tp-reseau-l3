#!/bin/bash
# dhcp (192.168.1.5) - etape 4 : Kea distribue les serveurs DNS et le domaine
set -e
mkdir -p /root/sauvegarde-partie1 /var/log/kea
cp -n /etc/kea/kea-dhcp4.conf /root/sauvegarde-partie1/ 2>/dev/null || true
curl -fsS http://10.0.2.2:8765/kea/kea-dhcp4.conf -o /etc/kea/kea-dhcp4.conf
chown _kea:_kea /var/log/kea 2>/dev/null || true
kea-dhcp4 -t /etc/kea/kea-dhcp4.conf | tail -1
systemctl restart kea-dhcp4-server
systemctl is-active kea-dhcp4-server
