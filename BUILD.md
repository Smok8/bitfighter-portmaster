# 🛠️ Bitfighter a PortMaster — registro de construcción (BUILD)

**Estado actual: v6** (`bitfighter-portmaster-v6.zip`, MD5
`7c679d0a37c767de029950b15d2fe5f6`), jugable en local contra
bots en RG40XX H con Knulli. Menús principales en español
(ayuda/chat/editor en inglés). Online: el maestro oficial no
respondía en las pruebas de diciembre de 2026 (fallo silencioso
desde la v4); la vía fiable es servidor dedicado propio por
UDP 28000 ([SERVIDOR.md](SERVIDOR.md)), probado arrancando en
ARM pero aún sin validar entrada real desde dos consolas.

> Las secciones siguientes son el historial v1→v6 tal como se
> construyó y probó; lo que una sección antigua diga «sin
> probar» o «pendiente» puede estar resuelto en la siguiente.

Versión 023 (build 12571), código oficial de GitHub
(bitfighter/bitfighter), GPL-2.0 código y datos.

## Compilación cruzada aarch64

- CMake con toolchain propia (`toolchain.cmake`): gcc/g++ aarch64,
  sysroot con .deb arm64 extraídos (LuaJIT 2.1, vorbis, ogg, speex,
  modplug, OpenAL, GLES) + sysroot de Hedgewars (SDL2, libpng).
  apt tras el proxy: pasar proxy por línea de comandos, fuentes
  amd64 archive + arm64 ports, `apt-get download` y `dpkg-deb -x`.
- Opciones: `-DUSE_GLES=ON -DUSE_LEGACY_GL=ON` (renderer GLES 1.1
  nativo, sin gl4es), `-DDISCORD=OFF -DMASTER_MINIMAL=ON
  -DLUAJIT_BUILTIN=OFF -DALURE_DISABLE_MP3=ON`.
- LuaJIT incluido es 2.0.5, sin arm64: se usa el del sistema
  (2.1 arm64), incluido en el paquete. Los bots son Lua.
- Quitar las `.a` del sysroot o CMake las prefiere y el enlace
  falla por orden (vorbisfile sin ogg). Forzar rutas `.so` en caché.
- Binarios `bitfighter` y `bitfighterd` (dedicado), ELF aarch64,
  glibc máxima 2.38, stripped.
- Librerías incluidas: luajit, speex, vorbisfile/vorbis/ogg,
  modplug, png16. El firmware pone SDL2, OpenAL, GLESv1_CM, zlib, C++.

## Parche 0001 (`patches/0001-gles-menu-es-controles.patch`)

1. GLES1: `GL_INT` no existe, `glLoadMatrixd`/`glOrtho` pasan a
   versiones float (`glLoadMatrixf`/`glOrthof`).
2. Contexto SDL con perfil ES 1.1 para KMSDRM.
3. Recursos junto al ejecutable: upstream busca en
   `/usr/local/share/bitfighter`; si hay `levels/` junto al binario,
   usa ese directorio.
4. Menú: confirmar con botón este (A en rótulo Nintendo) y volver
   con botón sur (B), al revés que upstream.
5. Traducción: sin i18n upstream, cadenas de menús principales en
   `zap/UIMenus.cpp` traducidas (71 reemplazos). Ayuda/chat/editor
   siguen en inglés.

## Controles (nativos, sin gptokeyb)

SDL GameController: stick izquierdo mueve, derecho apunta y a
fondo dispara (twin-stick real de upstream). B siguiente arma,
A mapa, X chat rápido, Y equipamiento, LT módulo 1, R1 módulo 2,
L1 marcador, Select menú de partida/volver, Start confirmar,
Select+Start salir (v6). Menú con cruceta/A/B.

## Partida local y online

Cliente puede alojar partida local con bots sin red
(CREAR PARTIDA → EMPEZAR PARTIDA); el lanzador siembra
`bitfighter.ini` con `AddRobots=Yes`, `MinBalancedPlayers=6` y
apodo, solo si no existe. HOME dentro del port
(`bitfighter/home/.bitfighter/`).
Online: el cliente trae buscador y maestro en
bitfighter.org:25955, que no respondía en las pruebas; desde la
v4 el fallo es silencioso. `bitfighterd` incluido para servidor
dedicado propio por UDP 28000 (ver SERVIDOR.md).

## Verificación en VM

- Servidor dedicado bajo QEMU aarch64: arranca, copia recursos,
  carga 10 niveles, crea ini. Cliente no probado en QEMU (cadena
  OpenAL/ALSA del sysroot); ventana GLES y mando quedan para hardware.
- Paquete determinista (zipfile: deflate, timestamps 1980, orden
  fijo), testzip limpio, bash -n, JSON/XML válidos, sin nombre
  real en archivos públicos (porter Smok).

## Probado en hardware (2026-12-13)

Foto en RG40XX H con Knulli: arranca, GLES 1.1 funciona, menú en
español visible (CRÉDITOS/SALIR), pero quedaba pillado en el
diálogo «Connection Failed / Unable to connect to the master
server / error code [31] / Press Esc to continue». Causa doble:
el cliente conecta al master al arrancar (lista por defecto en
`zap/config.cpp`) y la UI de error (`zap/UIErrorMessage.cpp`)
solo escucha `KEY_ESCAPE` de teclado, sin convertir botones de
mando (la conversión A/B/Select/Start solo está en menús).

## v2 (2026-12-13): offline sin diálogo

- Lanzador: siembra `MasterServerAddressList=` vacío y lo fuerza
  también en ini ya existentes de la v1 (sed tras `[Settings]`).
  Verificado en código: `parseString("")` da 0 direcciones y
  `Game::checkConnectionToMaster` retorna si la lista está vacía.
  Para reactivar online: `bitfighter.org:25955` + quitar el bloque.
- `bitfighter.gptk` mínimo vía gptokeyb: solo `back = esc`
  (Select = Esc) para cerrar cualquier aviso con mando. A/B/Start
  ya funcionan en menús por conversión nativa (A este = Enter,
  B sur = Esc, Start = Enter, Select = Esc). No mapear A/B en
  gptk: se duplicaría en partida (B = siguiente arma).
- Parche futuro `patches/0002-error-dialog-gamepad.patch`:
  convertir joystick a teclado en UIErrorMessage; requiere
  recompilar (sin compilador cruzado en la VM actual, el binario
  v2 es el mismo de la v1; el arreglo efectivo es el ini+gptk).
- `port.json` version 4 fijo (esquema PortMaster, no versión del
  paquete; con version > 4 el autoinstall da FAILURE).
- README: «probado en RG40XX H» ya es cierto (arranque/menú);
  pendiente confirmar partida contra bots, twin-stick y audio.

## v3 (2026-12-13): recompilado, bots/mapas/online, prueba Oracle

- Recompilado cliente+dedicado aarch64 en VM (cross gcc/g++ 13.3
  Ubuntu 24.04, toolchain.cmake, sysroots arm64, USE_GLES +
  USE_LEGACY_GL, glibc max 2.38, stripped). Parche 0002 aplicado
  de verdad: UIErrorMessage convierte joystick a teclado
  (A/B/Select/Start cierran diálogos). Defaults en código:
  playWithBots=true, randomLevels=true.
- Causa raíz sin bots / mismo mapa: en modo standalone el ini se
  lee junto al binario (`bitfighter/bitfighter.ini`), pero la
  semilla v1/v2 iba a `home/.bitfighter/bitfighter.ini` y nunca
  se leía. Lanzador v3 siembra y fuerza en el ini correcto:
  AddRobots=Yes, MinBalancedPlayers=6, MaxBots=10,
  RandomLevels=Yes, MasterServerAddressList oficial restaurada.
  Playlist `playlist.txt` con los 10 niveles, `-playlist` al lanzar.
- Prueba en servidor ARM (Ubuntu 22.04 aarch64, glibc
  2.35): el binario cross pide glibc 2.38, se ejecutó el dedicado
  con loader+glibc 2.38 empaquetados solo para la prueba, en
  un directorio de pruebas del servidor, sin root y sin tocar los demás servicios.
  Resultado: servidor arranca, carga los 10 niveles de la
  playlist, escucha UDP 28000, AddRobots/RandomLevels=Yes en ini
  generado. El master oficial (bitfighter.org:25955 y alternos)
  no respondió en 45 s: online por buscador puede fallar si el
  master sigue caído; el diálogo ya se cierra con mando.
- Online propio: dedicado en un servidor ARM escucharía UDP 28000, pero
  para entrar desde fuera hay que abrir UDP 28000 en la
  security list de Oracle (y revisar iptables). Sin eso, conexión
  directa a la IP pública del servidor:28000 no llegará. No quedó servidor
  corriendo tras la prueba.

## v4 (2026-12-13): sin avisos, Select consistente

Feedback hardware v3: bots sí, segunda partida mapa distinto.
Tres fallos, tres causas:

1. Aviso ocasional «no puede conectar al servidor» (master caído,
   error 31): parche `0003` en `UIManager::onConnectionToMasterTerminated`:
   timeout y error genérico de master ya no abren diálogo modal,
   solo log; `checkConnectionToMaster` sigue reintentando en
   segundo plano, el online se recupera solo si el master vuelve.
   Online manual/directo intacto.
2. Aviso rojo constante «You are in joystick mode»: causa raíz
   `convertJoystickToKeyboard()` convierte stick/cruceta en
   KEY_UP/DOWN/LEFT/RIGHT, que coinciden con los bindings de
   teclado, y `checkForKeyboardMovementKeysInJoystickMode`
   disparaba el banner con cada movimiento del stick. Parche
   0003: esa función es no-op en el port (sin teclado en consola).
3. Menú con Select inconsistente: doble Esc. Select nativo
   (BUTTON_BACK) abre el menú de partida y en menús vuelve
   (conversión a Esc), pero el gptokeyb v2/v3 (`back=esc`)
   generaba un segundo Esc de teclado que cerraba lo abierto.
   v4: lanzador sin gptokeyb y sin bitfighter.gptk; Select abre
   menú en partida, Select/B vuelve, Start/A confirma.

Recompilado cliente aarch64 (dedicado sin cambios de código,
re-empaquetado stripped). Prueba en servidor ARM: dedicado v4 con loader
glibc 2.38 en un directorio de pruebas del servidor, `-rootdatadir $PWD`:
carga los niveles y escucha UDP 28000. Nota: dedicado con
`-playlist` no encuentra niveles en ese entorno (preexistente,
también en v3); en consola el cliente con playlist rota bien
(confirmado en hardware). Sin servidor corriendo tras la prueba.

## v5 (2026-12-13): música sin reinicios, B vuelve en todas partes

Feedback hardware v4: casi; al salir al menú la música empezaba
y se reiniciaba, y en sitios como el editor no se podía salir
con B. Parche `0004-musica-y-b-volver.patch`:

1. Música (`SoundSystem::processMusic`): la ubicación reportada
   puede oscilar Game<->Menus al salir (pila de UIs) y cada cambio
   emitía FadeOut/Play, reiniciando la pista; además upstream solo
   emitía Play en el cambio de ubicación, que el fade-out consumía.
   Ahora: se recuerda la ubicación de la pista cargada y si se
   vuelve a ella se cancela el fade sin reiniciar; tras parar en
   una ubicación nueva se emite un único Play; Play se ignora si
   ya suena; los buffers de streaming se rellenan también durante
   FadingIn/FadingOut (antes solo en Playing: underrun/tartamudeo)
   y un underrun se recupera en el sitio sin reiniciar la pista.
2. B volver en todas partes: editor, ayuda, ayuda del editor,
   diagnósticos, chat, entrada de texto/nivel, equipos, selector
   de color y keydef no convertían botones a teclado, así que
   B (sur) no hacía nada (el editor solo escuchaba Esc de teclado
   para abrir su menú). Ahora convierten con
   `convertJoystickToKeyboard`: B/Select=Esc (volver; en el editor
   abre su menú y desde ahí B vuelve), A/Start=Enter (confirmar),
   cruceta=flechas. Keydef solo fuera de captura de binding, para
   poder seguir asignando B. Créditos/puntuaciones/mensajes ya
   salían con cualquier tecla; menús/buscador/errores ya convertían
   (parches 0001/0002); en partida B sigue siendo siguiente arma.

Recompilado cliente+dedicado aarch64, stripped, glibc max 2.38.
Prueba en servidor ARM: dedicado v5 en un directorio de pruebas del servidor con loader
glibc 2.38, `-rootdatadir $PWD`: standalone, carga los 10 niveles,
escucha UDP 28000, sin tocar los demás servicios y sin servidor
corriendo tras la prueba. Música y B quedan para confirmar en
hardware (no hay cliente gráfico en el servidor).

## v6 (2026-12-13): salir con Select + Start

Feedback hardware v5: Select + Start no salía, quedaba pillado.
Causa: al quitar gptokeyb en v4 (doble Esc que hacía
inconsistente el menú con Select) se perdió también el combo de
salida de PortMaster, que dependía de gptokeyb. Parche
`0005-salir-select-start.patch`: en el bucle principal
(`zap/main.cpp`, idle) se siguen los botones crudos SDL
Select (SDL_CONTROLLER_BUTTON_BACK) y Start
(SDL_CONTROLLER_BUTTON_START) antes de pasar el evento a la
interfaz; si ambos están pulsados a la vez se llama a
`shutdownBitfighter()`, salida limpia (guarda ajustes, vuelve a
PortMaster) desde menú, partida o editor, sin doble Esc porque
la segunda pulsación no llega a la UI. La opción SALIR del menú
principal sigue funcionando con A (confirmar).

Recompilado cliente+dedicado aarch64, stripped, glibc max 2.38.
Prueba en servidor ARM: dedicado v6 en un directorio de pruebas del servidor con
loader glibc 2.38, `-rootdatadir $PWD`: standalone, carga los
10 niveles, sin tocar los demás servicios y sin servidor corriendo
tras la prueba. El combo queda para confirmar en hardware (no
hay mando en el servidor).
