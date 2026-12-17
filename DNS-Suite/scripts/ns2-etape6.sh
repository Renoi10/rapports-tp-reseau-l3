#!/bin/bash
# ns2 - etape 6 : recuperation de la cle TSIG et transferts signes
set -e
curl -fsS http://192.168.1.10:8053/tsig.key -o /etc/bind/tsig.key
chown root:bind /etc/bind/tsig.key; chmod 640 /etc/bind/tsig.key
curl -fsS http://10.0.2.2:8765/dns/ns2/named.conf.local -o /etc/bind/named.conf.local
named-checkconf && echo "named-checkconf : OK"
systemctl restart named; sleep 2; rndc retransfer groupe1.lab; sleep 3
journalctl -u named --since "-2min" | grep -E "Transfer status|TSIG" | cut -c17- | tail -3
