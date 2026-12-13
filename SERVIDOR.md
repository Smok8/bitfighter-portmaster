# 🌐 Servidor propio de Bitfighter con varias consolas

Guía para montar un servidor dedicado `bitfighterd` y jugar
entre varias consolas (y PC) por conexión directa, sin
depender del maestro oficial. El paquete PortMaster ya incluye
el dedicado aarch64; el mismo binario sirve en un servidor ARM
(Oracle free tier, Raspberry, casa) y en x86 con el build
oficial.

## 🧩 Cómo encaja todo

- **Partida local** (CREAR PARTIDA): servidor dentro de la
  consola, solo bots, nadie entra de fuera.
- **Buscador online**: lista servidores públicos vía maestro
  oficial (bitfighter.org:25955). En diciembre de 2026 no
  respondía en las pruebas; el fallo ya es silencioso.
- **Servidor propio**: `bitfighterd` escuchando en
  **UDP 28000**; cada consola se conecta directa por IP.
  Es la vía fiable para jugar entre amigos.

## 🖥️ Montar el dedicado

1. Copia la carpeta del port (o descomprime el zip de la
   release) en el servidor, p. ej. `~/bitfighter-server/`,
   con `bitfighterd.aarch64`, `levels/`, `robots/`,
   `scripts/`, `playlist.txt` y las librerías
   `libs.aarch64/` si el sistema no las tiene.
2. Configura `bitfighter.ini` junto al binario (en modo
   standalone se lee ahí, no en `~/.bitfighter`):

   ```ini
   [Settings]
   LastName=Smok

   [Host]
   ServerName=Servidor de Smok
   AddRobots=Yes
   MinBalancedPlayers=6
   MaxBots=10
   RandomLevels=Yes
   ```

   `AddRobots` + `MinBalancedPlayers` rellenan con bots Lua
   hasta ese mínimo y los retiran cuando entra gente;
   `RandomLevels` rota los mapas. En partida, un admin puede
   usar `/addbots N`, `/kickbots` en la consola/chat.
3. Arranca el dedicado:

   ```bash
   cd ~/bitfighter-server
   LD_LIBRARY_PATH="$PWD/libs.aarch64:$LD_LIBRARY_PATH" \
     ./bitfighterd.aarch64 -dedicated -rootdatadir "$PWD" \
     -playlist playlist.txt
   ```

   Opciones útiles (ver `-help`): `-hostaddr IP:Any:28000`
   para fijar dirección/puerto, `-ownerpassword`,
   `-adminpassword` y `-levelchangepassword` para administrar
   desde el cliente. Sin `-playlist` usa los niveles de
   `levels/`.
4. Comprueba en el log que carga los niveles y escucha en
   UDP 28000. Probado así en un servidor ARM Ubuntu 22.04
   aarch64: cargó los 10 niveles de la playlist y escuchó en
   UDP 28000. Nota: el binario del port pide glibc 2.38; en
   sistemas con glibc anterior (p. ej. Ubuntu 22.04, 2.35)
   compila el dedicado en el propio servidor o usa el build
   oficial para esa plataforma.

## 🔓 Abrir el puerto

Bitfighter usa **UDP 28000** (no TCP). Hay que abrirlo en
todas las capas que apliquen:

- **Oracle Cloud**: consola web → VCN → Security List (o NSG)
  de la instancia → regla de entrada: origen `0.0.0.0/0`,
  protocolo UDP, puerto destino 28000. Y en la instancia,
  revisar `iptables`/`nftables` (las imágenes de Oracle traen
  reglas propias): permitir UDP 28000 de entrada.
- **Casa**: redirección de puertos UDP 28000 en el router
  hacia la IP local del servidor, y firewall del sistema
  (`ufw allow 28000/udp` o equivalente). Con CGNAT del
  operador no llegará desde fuera: tocaría VPN (WireGuard/
  Tailscale) y conectar por la IP de la VPN.
- **LAN**: sin tocar nada, las consolas de la misma red
  pueden conectar por la IP local; el cliente además pinga
  broadcast LAN en el puerto 28000 por defecto
  (`AlwaysPingList=IP:Broadcast:28000`).

## 🎮 Conectar desde las consolas

En cada consola, menú de unirse/buscar partida → conexión
directa e introducir la IP del servidor (puerto 28000 por
defecto). Todas deben llevar la **misma versión** del juego
(023) y, a ser posible, el mismo paquete del port. Los bots
del servidor rellenan hasta el mínimo configurado, así que
con dos consolas ya hay partida completa.

Consejos: apodo distinto en cada consola (opciones o
`LastName` en el ini), Wi-Fi estable (es UDP, un corte se nota
como tirón), y si el servidor está en casa y jugáis en la
misma LAN, conectar por IP local en vez de la pública.

## 🛠️ Servicio systemd (ejemplo)

Para dejarlo permanente en un servidor Linux:

```ini
[Unit]
Description=Bitfighter dedicated server
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=ubuntu
WorkingDirectory=/home/ubuntu/bitfighter-server
Environment=LD_LIBRARY_PATH=/home/ubuntu/bitfighter-server/libs.aarch64
ExecStart=/home/ubuntu/bitfighter-server/bitfighterd.aarch64 -dedicated -rootdatadir /home/ubuntu/bitfighter-server -playlist playlist.txt
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
```

```bash
sudo cp bitfighter.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now bitfighter
journalctl -u bitfighter -f
```

Ajusta usuario y rutas a tu instalación. En free tier, vigila
consumo y límites: el dedicado es ligero, pero déjalo con
`Restart=on-failure` y revisa el log de vez en cuando.

## 🎯 Estado e hito

Probado: dedicado arrancando en ARM, niveles cargados y UDP
28000 escuchando. **Pendiente para cerrar el hito**: abrir
UDP 28000 en el firewall/security list del servidor elegido
y validar la entrada real desde dos consolas a la vez.
