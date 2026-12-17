#!/bin/bash
# ns1 - etape 6 : cle TSIG pour les transferts (la cle n'est jamais affichee ni versionnee)
set -e
cd /etc/bind
[ -f tsig.key ] || tsig-keygen -a hmac-sha256 transfert-key > tsig.key
chown root:bind tsig.key; chmod 640 tsig.key
curl -fsS http://10.0.2.2:8765/dns/ns1/named.conf.local -o named.conf.local
curl -fsS http://10.0.2.2:8765/dns/zones/db.groupe1.lab -o zones/db.groupe1.lab
named-checkconf && echo "named-checkconf : OK"
systemctl restart named; systemctl is-active named
# Partage temporaire de la cle vers ns2 (60 s, interface interne uniquement)
rm -rf /root/partage; install -d -m 700 /root/partage; cp tsig.key /root/partage/
(cd /root/partage && timeout 60 python3 -m http.server 8053 --bind 192.168.1.10 >/dev/null 2>&1; rm -rf /root/partage) &
echo "Cle prete pour ns2 (60 s)"
