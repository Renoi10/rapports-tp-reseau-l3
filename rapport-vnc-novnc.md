# Compte rendu de TP — Configuration et utilisation de VNC et noVNC

DGI-ESP 2026-2027
L3 GLSI — Services Réseaux Avancés

COMPTE RENDU DE TP

Configuration et utilisation de VNC et
noVNC
Prise de contrôle distante : TigerVNC, tunnel SSH et accès par navigateur

Étudiant                Abdoulaye Gueye
Classe                  L3 GLSI B — ESP / UCAD
Enseignant              Dr GUEYE
Date                    26 novembre 2026

## 1. Introduction et objectifs

Ce TP a pour objectif de configurer un serveur VNC sur une machine Linux afin de la contrôler
à distance, de sécuriser cette connexion avec un tunnel SSH, puis de donner accès au bureau
distant depuis un simple navigateur web grâce à noVNC.
Ce compte rendu suit le déroulement du sujet : installation et configuration du serveur VNC
(partie 1), connexion depuis un client (partie 2), sécurisation par tunnel SSH (partie 3), puis
mise en place de noVNC, tests et démarrage automatique. Les difficultés rencontrées et les
adaptations nécessaires par rapport au sujet sont signalées à chaque étape et récapitulées
en section 8.

## 2. Environnement de travail

Élément                Détail
Serveur VNC            Machine virtuelle VirtualBox sous Debian GNU/Linux 13 (noyau 6.12),
nom d’hôte vbox, utilisateur vboxuser, adresse IP 192.168.1.12

Client                 PC Windows (machine physique), adresse IP 192.168.1.8, PowerShell
avec client OpenSSH, RealVNC Viewer et navigateur web
Réseau                 VM en mode « Accès par pont », sur le même réseau local que le PC
(192.168.1.0/24)
Logiciels              TigerVNC 1.15.0, XFCE 4.20, OpenSSH, noVNC (dépôt GitHub),
websockify 0.12.0

## 3. Préparation du réseau

La VM était d’abord configurée en mode NAT (adresse 10.0.2.15), ce qui la rend inaccessible
depuis le PC. Elle a été passée en mode « Accès par pont » dans VirtualBox : elle reçoit alors
une adresse du réseau local (192.168.1.12) et répond au ping du PC (TTL=64, valeur typique
d’un système Linux).

*Figure 1 : Adresse initiale de la VM en mode NAT (10.0.2.15), non joignable depuis le PC*


*Figure 2 : Adresse de la VM après passage en accès par pont (192.168.1.12)*


*Figure 3 : Ping du PC vers la VM : 4 paquets reçus, 0 perdu*


## 4. Partie 1 : installation et configuration du serveur VNC


## 4.1 Mise à jour et installation des paquets

Les commandes suivantes ont été exécutées sur la VM avec l’utilisateur vboxuser.
```bash
sudo apt update && sudo apt upgrade -y
sudo apt install tigervnc-standalone-server -y
sudo apt install xfce4 xfce4-goodies -y
sudo apt install openssh-server -y
```

*Figure 4 : Fin de la mise à jour du système*


*Figure 5 : Installation de TigerVNC terminée*


*Figure 6 : Installation de XFCE terminée (xfce4 et xfce4-goodies)*


*Figure 7 : openssh-server est déjà à jour : le serveur SSH est disponible pour les tunnels*


## 4.2 Initialisation du serveur VNC

```bash
vncserver :1
vncserver -kill :1
```

Le premier lancement demande de définir le mot de passe VNC (non affiché à la saisie) ; le
mot de passe « view-only » est refusé. Le serveur annonce le port 5901 pour le display :1
(5900 + 1). La session se ferme toutefois aussitôt, car aucun fichier de démarrage n’est encore
configuré (voir 4.3).

*Figure 8 : Premier lancement de `vncserver :1` : création du mot de passe, puis fermeture immédiate de la*

session

## 4.3 Fichier de démarrage xstartup et difficultés rencontrées

Avec TigerVNC 1.15, le dossier de configuration est ~/.config/tigervnc/ et non ~/.vnc/
comme dans le sujet. Le fichier xstartup du sujet y a donc été créé, puis rendu exécutable.

Le & final du sujet a été remplacé par exec, pour que le script reste actif tant que le bureau
tourne.
```bash
nano ~/.config/tigervnc/xstartup
chmod +x ~/.config/tigervnc/xstartup
```

*Figure 9 : Fichier xstartup (version initiale)*


*Figure 10 : Droits d’exécution du fichier xstartup (`-rwxrwxr-x`)*


Deux problèmes successifs ont ensuite été résolus :
- `startxfce4` introuvable (code 127) : XFCE n’était pas disponible au moment du
lancement. Il a été installé avec sudo apt install xfce4 xfce4-goodies -y
(figure 6).

*Figure 11 : Erreur « startxfce4: not found », la session se termine avec le statut 127*


- « Another session manager is already running » : la VM exécutait déjà une session
GNOME pour le même utilisateur, et XFCE refusait de démarrer dans le même
environnement de session. Solution : installer dbus-x11 et isoler XFCE dans sa propre
session.

*Figure 12 : Erreur « Another session manager is already running » (conflit avec la session GNOME)*


Le fichier xstartup final est le suivant :
```bash
#!/bin/bash
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
xrdb $HOME/.Xresources
exec dbus-launch --exit-with-session startxfce4
```

*Figure 13 : Fichier xstartup final*


## 4.4 Vérification du serveur

```bash
vncserver :1
vncserver -list
ss -tlnp | grep 5901
```

Le display :1 est actif (processus Xtigervnc) et le port 5901 est en écoute. Par défaut,
TigerVNC n’écoute que sur 127.0.0.1 : les connexions venant d’une autre machine sont
refusées.

*Figure 14 : Session VNC :1 active, port 5901 en écoute sur 127.0.0.1 uniquement*


## 5. Partie 2 : connexion depuis la machine cliente

Pour la connexion directe demandée par le sujet, le serveur a été relancé avec l’option qui
autorise les connexions externes. Aucun pare-feu n’est actif sur la VM (la commande ufw
n’existe pas) : il n’y a donc aucun port à ouvrir.
```bash
vncserver -kill :1
vncserver -localhost no :1
ss -tlnp | grep 5901
```

*Figure 15 : Le port 5901 écoute désormais sur 0.0.0.0 (toutes les interfaces)*


Sur le PC, RealVNC Viewer s’est connecté à 192.168.1.12:1 (display :1 du serveur) avec le
mot de passe VNC. Comme VNC ne chiffre pas le trafic par lui-même, RealVNC peut afficher
un avertissement « Unencrypted connection » qu’il faut accepter. Le bureau XFCE de la VM
s’affiche, et un terminal ouvert dans ce bureau affiche l’adresse 192.168.1.12 : on est bien sur
la VM.

*Figure 16 : Bureau XFCE de la VM dans RealVNC Viewer (192.168.1.12:1), terminal exécutant `ip a`*


## 6. Partie 3 : sécurisation par tunnel SSH

VNC ne chiffre pas le contenu de la session. Un tunnel SSH transporte tout le trafic dans une
connexion chiffrée : le port 5901 du PC est redirigé vers le port 5901 du serveur, puis le client
VNC se connecte à localhost:5901 au lieu de l’adresse IP du serveur. La commande
suivante est exécutée sur le PC (PowerShell) et la fenêtre doit rester ouverte :
```bash
ssh -L 5901:localhost:5901 vboxuser@192.168.1.12
```

Pour vérifier que la connexion passe bien par SSH, on consulte le journal SSH du serveur.
Sur cette version de Debian, le fichier /var/log/auth.log n’existe pas : les journaux sont
gérés par journald.
```bash
sudo journalctl -u ssh -n 10 --no-pager
```

*Figure 17 : Journal SSH : « Accepted password for vboxuser from 192.168.1.8 », connexion établie depuis*

le PC

Les lignes « Failed password » correspondent à des mots de passe mal saisis avant la
connexion réussie. Les lignes provenant de 192.168.1.12 sont des connexions SSH faites
depuis la VM elle-même.

## 7. TP noVNC : accès au bureau depuis un navigateur


## 7.1 Installation de noVNC et de websockify

```bash
sudo apt install git -y
cd /opt
sudo git clone https://github.com/novnc/noVNC.git
sudo apt install websockify -y
```

noVNC est un client VNC écrit en HTML5/JavaScript. Websockify a été installé avec apt plutôt
qu’avec pip, car Debian refuse l’installation directe de paquets pip dans l’environnement
système.

*Figure 18 : Installation de websockify terminée*


## 7.2 Lancement de noVNC

```bash
cd /opt/noVNC
./utils/novnc_proxy --vnc localhost:5901
```

Le proxy écoute sur le port 6080 et redirige le trafic vers le serveur VNC ( localhost:5901).
L’avertissement « could not find self.pem » est normal : aucun certificat TLS n’est utilisé à ce
stade.

*Figure 19 : noVNC lancé : proxy du port 6080 vers localhost:5901*


## 7.3 Accès depuis le navigateur

Depuis le PC, la page http://192.168.1.12:6080/vnc.html donne accès à noVNC. Le
script affiche le nom d’hôte vbox, que le PC ne sait pas résoudre : on utilise donc l’adresse
IP. Après un clic sur « Connecter » et la saisie du mot de passe VNC, le bureau XFCE s’affiche
dans le navigateur.

*Figure 20 : Page d’accueil de noVNC (le navigateur signale l’absence de HTTPS)*


*Figure 21 : Bureau XFCE dans le navigateur, avec un terminal dans /opt/noVNC*


## 7.4 Sécurisation par tunnel SSH

Comme pour VNC, un tunnel SSH est créé depuis le PC, cette fois pour le port 6080 de
noVNC. Le navigateur accède ensuite à http://localhost:6080/vnc.html : tout le trafic
passe dans le tunnel chiffré.
```bash
ssh -L 6080:localhost:6080 vboxuser@192.168.1.12
```

*Figure 22 : Tunnel SSH pour le port 6080 ouvert depuis PowerShell*


*Figure 23 : Bureau XFCE affiché via `http://localhost:6080/vnc.html`*


## 7.5 Démarrage automatique des services

Par défaut, ni la session VNC ni noVNC ne redémarrent avec la machine. Deux services
systemd ont donc été créés : vncserver@.service (session VNC de l’utilisateur vboxuser)
et novnc.service (proxy noVNC, qui dépend du premier).
# /etc/systemd/system/vncserver@.service

```bash
[Unit]
Description=TigerVNC sur display :%i
After=network.target
[Service]
Type=forking
User=vboxuser
Group=vboxuser
WorkingDirectory=/home/vboxuser
ExecStartPre=-/usr/bin/vncserver -kill :%i
ExecStart=/usr/bin/vncserver :%i -localhost yes
ExecStop=/usr/bin/vncserver -kill :%i
[Install]
WantedBy=multi-user.target
```
# /etc/systemd/system/novnc.service
```bash
[Unit]
Description=noVNC (websockify)
After=network.target vncserver@1.service
Requires=vncserver@1.service
[Service]
Type=simple
User=vboxuser
ExecStart=/opt/noVNC/utils/novnc_proxy --vnc localhost:5901
```
Restart=on-failure
```bash
[Install]
WantedBy=multi-user.target
```

*Figure 24 : Contenu des deux fichiers de service*


L’option -localhost yes limite VNC aux connexions locales : l’accès distant passe
désormais par noVNC ou par un tunnel SSH, ce qui est plus sûr. La connexion directe de la
partie 2 n’est donc plus possible une fois le service activé, ce qui est voulu.
```bash
sudo systemctl daemon-reload
sudo systemctl enable --now vncserver@1 novnc
systemctl status vncserver@1 novnc --no-pager
```

*Figure 25 : Service noVNC actif (`active (running)`) et activé au démarrage juste après `enable --now`*


La VM a ensuite été redémarrée sans lancer aucune commande manuelle. Après le
redémarrage, le service noVNC est actif depuis le démarrage de la machine, et les journaux
de la session XFCE visibles au-dessus montrent que la session VNC a été lancée
automatiquement.
```bash
sudo reboot
systemctl status vncserver@1 novnc --no-pager
```

*Figure 26 : État des services après redémarrage : noVNC actif et activé*


*Figure 27 : Bureau XFCE accessible dans le navigateur après le redémarrage*


## 8. Difficultés rencontrées et solutions

Problème                   Cause                                   Solution
La VM n’est pas            Mode réseau NAT de VirtualBox           Passage en mode « Accès par
joignable depuis le PC                                             pont » : IP 192.168.1.12, ping
(IP 10.0.2.15)                                                     réussi
La session VNC se          TigerVNC 1.15 lit                       Création de xstartup dans
ferme aussitôt (« exited   ~/.config/tigervnc/xstartup,            ~/.config/tigervnc/,
too early »)               pas ~/.vnc/xstartup                     rendu exécutable
startxfce4: not            XFCE non disponible au premier          sudo apt install xfce4
found (code 127)           lancement                               xfce4-goodies -y

« Another session          Session GNOME déjà ouverte pour         Paquet dbus-x11, unset des
manager is already         le même utilisateur                     variables de session et exec
running »                                                          dbus-launch --exit-with-
session startxfce4

Connexion directe          TigerVNC n’écoute que sur               vncserver -localhost
depuis le PC impossible    127.0.0.1 par défaut                    no :1 (port 5901 sur 0.0.0.0)
ufw: command not           Pas de pare-feu UFW installé            Aucune action : aucun port n’est
found                                                              filtré
/var/log/auth.log          Journaux gérés par journald sur         sudo journalctl -u ssh -
introuvable                cette version de Debian                 n 10 --no-pager

pip3 install               Environnement Python du système         sudo apt install
websockify refusé          géré par apt (Debian)                   websockify -y

« Port 6080 in use » au    noVNC tournait déjà dans un autre       Vérification avec ss -tlnp |
second lancement de        terminal                                grep 6080, pas de second
noVNC                                                              lancement

Problème                 Cause                                Solution
VNC et noVNC ne          Lancement manuel uniquement          Services systemd
redémarrent pas seuls                                         vncserver@.service et
novnc.service, activés avec
enable

## 9. Questions de réflexion


## 9.1 Quelle est l’utilité de websockify dans l’architecture de noVNC ?

Un navigateur ne sait parler qu’en HTTP et en WebSocket : il ne peut pas ouvrir de connexion
TCP brute. Or un serveur VNC parle le protocole RFB sur TCP (port 5901). Websockify joue
le rôle de passerelle : il reçoit les WebSockets du navigateur (port 6080) et les convertit en
TCP vers le serveur VNC, et inversement. Dans ce TP, il sert aussi de serveur web qui
distribue les fichiers de noVNC ( vnc.html).

## 9.2 Quelles sont les différences entre noVNC et les clients VNC standards ?

- Nature : noVNC est un client HTML5/JavaScript qui s’exécute dans le navigateur ;
RealVNC Viewer ou TigerVNC Viewer sont des applications natives.
- Protocole : noVNC passe par des WebSockets et nécessite websockify ; un client
standard se connecte directement en RFB sur le port 5901.
- Installation : aucune pour noVNC (un navigateur suffit), contre une installation sur
chaque poste pour un client standard.

## 9.3 Avantages et inconvénients de noVNC par rapport à une application

native
- Avantages : aucun logiciel à installer, fonctionne sur tout système doté d’un
navigateur (Windows, Linux, macOS, tablette), accès simple depuis n’importe quel
poste, facile à placer derrière un proxy HTTPS.
- Inconvénients : performances un peu inférieures (latence, compression),
fonctionnalités plus limitées (transfert de fichiers, presse-papiers, raccourcis clavier),
composant supplémentaire à maintenir (websockify), et trafic en clair en HTTP simple
(le navigateur affiche « Non sécurisé »), d’où l’intérêt du tunnel SSH ou d’un certificat
TLS.

## 10. Conclusion

Ce TP a permis de mettre en place un accès distant au bureau d’une VM Linux de trois façons :
avec un client VNC natif, avec un tunnel SSH qui chiffre le trafic, et avec noVNC depuis un
simple navigateur. Les difficultés rencontrées (version récente de TigerVNC, conflit avec une
session GNOME existante, réseau de la VM) montrent que le sujet doit être adapté à
l’environnement réel. Les services systemd garantissent la disponibilité de l’accès après un
redémarrage. En pratique, noVNC ne doit pas être exposé en HTTP simple : on le place
derrière un tunnel SSH ou une connexion HTTPS.
