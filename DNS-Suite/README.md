# TP DNS BIND9 - Suite (groupe1.lab) - Abdoulaye Gueye, L3 GLSI

Domaine `groupe1.lab`, reseau `192.168.1.0/24` (reseau interne VirtualBox `dhcp-lab`).

| Machine | IP | Role | Hebergee sur |
|---|---|---|---|
| dhcp | 192.168.1.5 | Kea DHCPv4 | UbuntuVM (alias enp0s8) |
| ns1 | 192.168.1.10 | BIND9 primaire + cache | UbuntuVM |
| ns2 | 192.168.1.11 | BIND9 secondaire | VIRTUAL (Debian) enp0s3 |
| srv-web | 192.168.1.20 | SSH + noVNC | UbuntuVM (alias enp0s8) |
| client1 | DHCP (reserve .50) | client | VIRTUAL enp0s8 |

## Contenu
- `dns/ns1/`, `dns/ns2/` : named.conf.options et named.conf.local
- `dns/zones/` : zone directe et zone inverse
- `dns/tsig.key.example` : modele de cle TSIG (la vraie cle n'est pas versionnee)
- `kea/kea-dhcp4.conf` : distribution des DNS et du domain-name
- `ufw/regles-ufw.sh` : filtrage du port 53 TCP/UDP
- `scripts/` : scripts appliques sur les VM, etape par etape (cache et zones, Kea, noVNC, ns2, TSIG)
- `Rapport_TP_DNS_Suite_Abdoulaye_Gueye.pdf` : compte rendu avec les captures

Aucun mot de passe ni secret n'est versionne.
