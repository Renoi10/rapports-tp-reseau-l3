#!/bin/bash
# ns2 (192.168.1.11) - etape 5 : serveur secondaire (avant TSIG : transfert par adresse IP)
set -e
B=http://10.0.2.2:8765
curl -fsS $B/dns/ns2/named.conf.options -o /etc/bind/named.conf.options
curl -fsS $B/dns/ns2/named.conf.local | grep -v 'tsig.key' | sed '/^server /,/^};/d' > /etc/bind/named.conf.local
named-checkconf && echo "named-checkconf : OK"
systemctl restart named; sleep 3
ls -l /var/cache/bind/db.*
dig @127.0.0.1 groupe1.lab SOA +short
