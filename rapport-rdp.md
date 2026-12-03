# Compte rendu de TP — Configuration et utilisation de RDP

DGI-ESP

L3 GLSI — Services Réseaux Avancés

Année universitaire 2026-2027

Compte rendu de TP

Configuration et utilisation de Remote Desktop
Protocol (RDP)

Réalisé par : Abdoulaye Gueye

Enseignant : Dr. GUEYE

Date : 25 novembre 2026

## Objectif et environnement de travail

Objectif : configurer et utiliser RDP pour accéder à un ordinateur à distance de manière sécurisée, depuis
un client Windows et depuis un client Linux, puis activer le serveur RDP intégré à VirtualBox pour accéder
à une machine virtuelle.

- Serveur RDP Windows : PC « FallouBook », Windows 11 Professionnel 26H2 (build 26300), adresse IP
172.20.10.7.
- Machine virtuelle : « FallouBook » sous VirtualBox 7.2.22, Ubuntu 20.04.6 LTS, carte réseau en mode
pont (Wi-Fi), adresse IP 172.20.10.12.
- Client Windows : Connexion Bureau à distance (mstsc). Client Linux : Remmina 1.4 avec le plugin RDP,
dans la VM Ubuntu.
- Réseau : partage de connexion Wi-Fi, sous-réseau 172.20.10.0/28.

Remarque : le port 3389 étant déjà utilisé par le serveur RDP de Windows, le serveur RDP de VirtualBox
(Partie 4) a été placé sur le port 3390.

## Partie 1 : Activer le Bureau à distance sur le serveur

Windows
## 1. Vérification de la version de Windows

La version Home ne peut pas servir de serveur RDP. Dans Paramètres > Système > Informations système,
l'édition affichée est Windows 11 Professionnel : la machine peut donc être serveur RDP.

*Figure 1 — Spécifications de Windows : édition Windows 11 Professionnel*


Vérification équivalente en ligne de commande (PowerShell) :
```bash
Get-CimInstance Win32_OperatingSystem | Format-List Caption, Version, BuildNumber, CSName,
```
OSArchitecture

*Figure 2 — Édition et build de Windows en PowerShell*


## 2. Activation du Bureau à distance

Dans Paramètres > Système > Bureau à distance, l'option Bureau à distance a été activée puis confirmée.
Le nom du PC (FallouBook) est indiqué sur la même page.

*Figure 3 — Bureau à distance activé, nom du PC FallouBook*


Vérification : la valeur de registre fDenyTSConnections vaut 0 (connexions autorisées), le service «
Services Bureau à distance » (TermService) est démarré et le port TCP 3389 est en écoute.
```bash
Get-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server' | Select-Object
```
fDenyTSConnections
```bash
Get-Service TermService
Get-NetTCPConnection -LocalPort 3389 -State Listen
```

*Figure 4 — RDP actif : registre, service TermService et port 3389 en écoute*


## 3. Configuration de l'accès des utilisateurs

Par défaut, les membres du groupe Administrateurs peuvent se connecter en RDP. L'onglet Utilisation à
distance des Propriétés système montre que les connexions à distance sont autorisées, avec
l'authentification au niveau du réseau (NLA). Le bouton « Sélectionnez des utilisateurs… » permet
d'ajouter d'autres comptes.

*Figure 5 — Propriétés système, onglet Utilisation à distance*


```bash
whoami
net localgroup Administrateurs
net localgroup 'Utilisateurs du Bureau à distance'
```

*Figure 6 — Le compte Fallou est administrateur, donc autorisé à se connecter en RDP*


## 4. Vérification du pare-feu

Les règles « Bureau à distance » (TCP entrant et UDP entrant) sont activées et autorisent le trafic entrant.
```bash
Get-NetFirewallRule -Group '@FirewallAPI.dll,-28752' | Format-Table DisplayName, Enabled,
```
Direction, Profile, Action

*Figure 7 — Règles de pare-feu Bureau à distance activées*


*Figure 8 — Pare-feu Windows Defender : Bureau à distance autorisé (Privé et Public)*


## 5. Adresse IP du serveur

```bash
ipconfig
hostname
```

*Figure 9 — Adresse IP du serveur Windows : 172.20.10.7*


## Partie 4 : Activation du service RDP de VirtualBox

Le serveur RDP de VirtualBox (VRDE) est fourni par l'Extension Pack Oracle, qui a été installé (version
7.2.22). Il a été activé sur la VM FallouBook, avec le port 3390 et la méthode d'authentification « Null »
comme dans l'énoncé. Le flux est chiffré en TLS. Pour se connecter, il suffit de l'adresse IP de la machine
physique (172.20.10.7) et du port 3390.
```bash
VBoxManage controlvm FallouBook vrdeport 3390
VBoxManage controlvm FallouBook vrde on
VBoxManage showvminfo FallouBook
```

*Figure 10 — VRDE activé sur la VM : port 3390, authentification null*


*Figure 11 — Gestionnaire VirtualBox : « Port serveur bureau distant : 3390 »*


## Partie 2 : Connexion depuis un client Windows

## 1. Outil Connexion Bureau à distance

Le client se lance avec la commande mstsc (touche Windows + R, puis mstsc). L'adresse saisie dans le
champ Ordinateur est 172.20.10.7:3390, c'est-à-dire la VM via le serveur RDP de VirtualBox.
```bash
mstsc /v:172.20.10.7:3390
```

*Figure 12 — Client RDP Windows, onglet Général*


## 2. Options de connexion

Affichage : résolution et profondeur de couleur. Ressources locales : son, clavier, imprimantes et presse-
papiers (utile pour transférer des fichiers). Expérience : qualité de connexion selon la bande passante.

*Figure 13 — Onglet Affichage*


*Figure 14 — Onglet Ressources locales*


*Figure 15 — Onglet Expérience*


## 3. Prise de contrôle à distance

La connexion s'établit : le bureau Ubuntu de la VM s'affiche dans la fenêtre « 172.20.10.7:3390 -
Connexion Bureau à distance », et le clavier et la souris pilotent la machine distante comme si on était
devant.

*Figure 16 — Session RDP ouverte depuis Windows sur la VM Ubuntu*


## Partie 3 : Connexion depuis un client Linux (Remmina)

## 1. Installation du client

```bash
sudo apt update
sudo apt install remmina remmina-plugin-rdp
```

Remmina et son plugin RDP étaient déjà installés sur la VM Ubuntu (paquets remmina et remmina-
plugin-rdp à l'état « install ok installed »).

## 2. Configuration de la connexion

Dans Remmina, une nouvelle connexion a été créée : protocole RDP - Remote Desktop Protocol, serveur
172.20.10.7 (le serveur Windows de la Partie 1).

*Figure 17 — Remmina : nouvelle connexion RDP vers le serveur Windows 172.20.10.7*


## 3. Test de la connexion

Au clic sur « Save and Connect », Remmina affiche les détails du certificat du serveur Windows et
demande de l'accepter, puis demande le nom d'utilisateur et le mot de passe d'un compte autorisé. Une
fois authentifié, Windows indique qu'un utilisateur est déjà connecté sur la console : une seule session
interactive est possible sur Windows 11 Professionnel.

## Conclusion

Ce TP a permis de configurer un serveur RDP sous Windows 11 Professionnel (activation, utilisateurs
autorisés, pare-feu), de s'y connecter depuis un client Linux (Remmina), puis d'activer le serveur RDP
intégré à VirtualBox pour piloter une machine virtuelle depuis le client Windows (mstsc).

Sur le plan de la sécurité, on retiendra : garder l'authentification au niveau du réseau (NLA) activée,
limiter les utilisateurs autorisés, ne pas exposer le port 3389 directement sur Internet (passer par un
VPN), et ne jamais laisser le serveur RDP de VirtualBox en authentification « Null » en dehors d'un TP. À la
fin du TP, le Bureau à distance et le serveur RDP de la VM ont vocation à être désactivés.
