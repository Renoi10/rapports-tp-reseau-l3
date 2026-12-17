#!/bin/bash
# srv-web (192.168.1.20) - acces graphique web : TigerVNC (local) + noVNC sur le port 6080
# Le serveur VNC n'ecoute qu'en local (5902) ; seul websockify/noVNC est expose sur le LAN.
pkill -f websockify 2>/dev/null; vncserver -kill :2 >/dev/null 2>&1
command -v xterm >/dev/null || apt-get install -y xterm >/dev/null
vncserver :2 -localhost yes -SecurityTypes None -geometry 1024x768 -xstartup /usr/bin/xterm >/tmp/vnc.log 2>&1
websockify -D --web=/usr/share/novnc 192.168.1.20:6080 localhost:5902 >/tmp/ws.log 2>&1
sleep 2; ss -ltnp | grep -E ':5902|:6080|:22 '
