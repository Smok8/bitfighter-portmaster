# 🚀 Bitfighter para PortMaster

📸 **Capturas del port (640×480):**

![Portada](screenshots/cover.png)

Shooter espacial 2D *twin-stick*, libre (GPL-2.0), versión 023,
portado a **PortMaster (aarch64)** por **Smok** y probado en
Anbernic RG40XX H con Knulli. Juego oficial:
https://bitfighter.org

![Bitfighter en partida](https://www.linuxlinks.com/wp-content/uploads/2017/12/Screenshot-Bitfighter.jpg)

*Captura de Bitfighter en partida (LinuxLinks). El paquete
PortMaster incluye además su propia portada y captura.*

Piensa en un Asteroids/Geometry Wars por equipos: navecitas de
vectores en arenas con paredes, banderas, zonas y muchos modos.
**Ya es jugable en local contra bots**, con menús en español y
controles twin-stick nativos.

## ✨ Qué trae la v6

- 🤖 **Partida local contra bots** sin internet: CREAR PARTIDA →
  EMPEZAR PARTIDA, bots rellenando hasta 6 jugadores (máx. 10).
- 🗺️ **Rotación aleatoria de 10 mapas**, cada uno un modo:
  Bitmatch, CTF, Core, Hold the Flag, Retrieve, Soccer, Zone
  Control, MazeRacer, Rabbit y Nexus.
- 🎮 **Twin-stick nativo** SDL GameController, sin gptokeyb:
  izquierdo mueve, derecho apunta y a fondo dispara.
- 🇪🇸 **Menús principales en español** (ayuda, chat y editor
  siguen en inglés: upstream no tiene sistema de traducción).
- 🎵 Música sin reinicios al volver al menú y **B para volver**
  en todas las pantallas, editor incluido.
- 🚪 **Select + Start** sale limpio a PortMaster desde menú,
  partida o editor.
- 🌐 Online por buscador (maestro oficial) o conexión directa a
  servidor dedicado por **UDP 28000**; ver
  [SERVIDOR.md](SERVIDOR.md). Ojo: en las pruebas de diciembre
  de 2026 el maestro oficial no respondía; si no responde ya no
  salta ningún aviso y el juego reintenta en segundo plano.

## 📦 Instalación

1. Descarga `bitfighter-portmaster-v6.zip` de la release.
2. Cópialo sin descomprimir a `ports/autoinstall/` de tu
   tarjeta SD.
3. Abre PortMaster para que lo instale.
4. Lanza Bitfighter desde la sección Ports. Necesitas **dos
   sticks analógicos**.

## 🎮 Controles

| Control | En partida | En menús |
|---|---|---|
| Stick izquierdo | Mover la nave | Elegir opción |
| Stick derecho | Apuntar; a fondo, **dispara** | — |
| Cruceta | — | Elegir; ←/→ cambiar valores |
| **A** (este) | Mapa del comandante | Confirmar |
| **B** (sur) | Siguiente arma | Volver |
| **X** (oeste) | Chat rápido | — |
| **Y** (norte) | Menú de equipamiento | — |
| **LT / R1** | Módulo 1 / módulo 2 | — |
| **L1** | Marcador | — |
| **Select** | Menú de partida | Volver |
| **Select + Start** | **Salir** a PortMaster | **Salir** a PortMaster |
| **Start** | — | Confirmar |

Instrucciones completas en castellano, modos, armas y módulos:
[INSTRUCCIONES.md](INSTRUCCIONES.md).

## 🛠️ Cómo se hizo

Compilación cruzada aarch64, **GLES 1.1 nativo** directo a la
Mali-G31 sin gl4es, LuaJIT 2.1 arm64 para los bots y cinco
parches propios. Resumen en [COMO-SE-HIZO.md](COMO-SE-HIZO.md),
detalle técnico completo en [BUILD.md](BUILD.md) y parches en
[`patches/`](patches/).

## 🎯 Hitos / Milestones

Primera versión pública: **v6, jugable en local**. Lo que sigue,
por orden de interés:

- [ ] 🌐 **Online con servidor propio**: dedicado `bitfighterd`
  permanente (Oracle/casa), guía en [SERVIDOR.md](SERVIDOR.md),
  y prueba real entre varias consolas por conexión directa.
  Falta abrir UDP 28000 en el firewall/security list y validar
  la entrada desde fuera.
- [ ] ⌨️ **Teclado Bluetooth / USB**: el juego ya escucha
  teclado nativo por SDL2; falta la prueba en hardware con
  Knulli y, si hace falta, ajustes. Investigación y pasos de
  prueba en [TECLADO.md](TECLADO.md). Serviría para chat,
  apodo, consola y sobre todo el editor de niveles.
- [ ] 🗺️ **Editor usable**: pensado para ratón/teclado; con
  teclado BT/USB y/o cursor con stick derecho podría ser
  usable en la consola para crear mapas propios.
- [ ] 📚 **Más mapas y modos**: ampliar la playlist más allá de
  los 10 mapas incluidos y documentar cómo añadir niveles
  (`.level`) y bots Lua propios.
- [ ] 🇪🇸 **Más traducción**: ayuda, chat y editor siguen en
  inglés; valorar parche de cadenas ampliado o i18n propio.
- [ ] 📱 **¿Android?**: valorar port a consolas Android
  (Retroid/AYANEO) reutilizando el trabajo GLES; sin fecha.

## ⚠️ Limitaciones conocidas

- El maestro oficial puede estar caído: el buscador online
  puede no listar servidores. La partida local y la conexión
  directa a un dedicado no dependen de él.
- Ayuda interna, chat y editor en inglés.
- Editor pensado para ratón/teclado (ver hitos).
- Configuración en `bitfighter/bitfighter.ini`, junto al
  binario; el lanzador repone bots/rotación/maestro en cada
  arranque.

## 📜 Licencia y créditos

Bitfighter es software libre: código y datos **GPL-2.0**.
Proyecto oficial y comunidad Bitfighter:
https://bitfighter.org — Port PortMaster: **Smok**.
Sin afiliación con el proyecto oficial.

Si algo falla, manda el `log.txt` de la carpeta del port.
