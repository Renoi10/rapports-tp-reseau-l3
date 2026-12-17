#!/bin/bash
# ns1 (192.168.1.10) - etapes 1 a 3 : cache recursif, zone directe, zone inverse
# Les fichiers viennent du depot (servi par l'hote sur 10.0.2.2:8765 via le NAT VirtualBox)
set -e
B=http://10.0.2.2:8765
apt-get install -y bind9 bind9utils dnsutils >/dev/null
mkdir -p /etc/bind/zones /var/log/named /root/sauvegarde-partie1
chown bind:bind /var/log/named
cp -n /etc/bind/named.conf.options /etc/bind/named.conf.local /root/sauvegarde-partie1/ || true
curl -fsS $B/dns/ns1/named.conf.options -o /etc/bind/named.conf.options
curl -fsS $B/dns/zones/db.groupe1.lab    -o /etc/bind/zones/db.groupe1.lab
curl -fsS $B/dns/zones/db.192.168.1      -o /etc/bind/zones/db.192.168.1
# Etape 5 avant TSIG : transfert autorise par adresse IP (la cle arrive a l'etape 6)
curl -fsS $B/dns/ns1/named.conf.local | grep -v 'tsig.key' \
  | sed 's/allow-transfer { key transfert-key; };.*/allow-transfer { 192.168.1.11; };/' > /etc/bind/named.conf.local
named-checkconf && echo "named-checkconf : OK"
named-checkzone groupe1.lab /etc/bind/zones/db.groupe1.lab
named-checkzone 1.168.192.in-addr.arpa /etc/bind/zones/db.192.168.1
systemctl restart named
systemctl is-active named
