# 🛠️ Bitfighter a PortMaster — cómo se hizo

Resumen técnico del port. Detalle completo, versión a versión,
en [BUILD.md](BUILD.md); parches en [`patches/`](patches/).
Porter: **Smok**. Base: Bitfighter 023 oficial
(bitfighter/bitfighter, GPL-2.0 código y datos).

## Compilación cruzada aarch64

- CMake con toolchain propia: gcc/g++ aarch64 y sysroot con
  paquetes arm64 extraídos (SDL2, libpng, vorbis/ogg, speex,
  modplug, OpenAL, GLES). Binarios `bitfighter` (cliente) y
  `bitfighterd` (dedicado), glibc máxima 2.38, stripped.
- Opciones: `-DUSE_GLES=ON -DUSE_LEGACY_GL=ON`,
  `-DDISCORD=OFF -DMASTER_MINIMAL=ON -DLUAJIT_BUILTIN=OFF
  -DALURE_DISABLE_MP3=ON`.
- **GLES 1.1 nativo**, sin gl4es, directo a la Mali-G31 de la
  H700. Era el riesgo grande del port y funcionó a la primera
  en hardware (RG40XX H, Knulli).
- **LuaJIT 2.1 arm64** del sistema incluido en el paquete: el
  LuaJIT que trae el juego es 2.0.5, sin soporte arm64, y los
  bots son scripts Lua. Sin esto no hay robots.
- Librerías incluidas: LuaJIT, speex, vorbis/ogg, modplug,
  png16. El firmware pone SDL2, OpenAL, GLESv1_CM y zlib.

## Los cinco parches

1. **`0001-gles-menu-es-controles`**: GLES1 con versiones float
   (`glOrthof`/`glLoadMatrixf`, fuera `GL_INT`); contexto SDL
   ES 1.1 para KMSDRM; recursos junto al ejecutable (upstream
   busca en `/usr/local/share/bitfighter`, imprescindible
   cambiarlo en PortMaster); **A confirma y B vuelve** (rótulos
   Nintendo, al revés que upstream); **71 cadenas de menús
   traducidas** por parche, porque upstream no tiene i18n.
2. **`0002-error-dialog-gamepad`**: el aviso «Connection
   Failed… Press Esc» solo escuchaba teclado y dejaba el juego
   pillado en consola. Ahora A, B, Select y Start cierran los
   diálogos de error.
3. **`0003-sin-avisos-master-joystick`**: maestro caído en
   silencio (sin diálogo modal, reintento en segundo plano);
   fuera el aviso rojo «joystick mode» que disparaba el propio
   stick al convertirse a teclas de cursor para los menús; y
   fuera gptokeyb, cuyo segundo Esc hacía inconsistente el
   menú con Select. Controles 100 % nativos desde la v4.
4. **`0004-musica-y-b-volver`**: la música ya no se reinicia
   al salir al menú (la ubicación musical oscilaba entre
   partida y menús y cada cambio reiniciaba la pista; buffers
   rellenados también durante los fundidos) y **B/Select
   vuelve, A/Start confirma** en editor, ayuda, chat, equipos,
   color y opciones de teclas, que no escuchaban el mando.
5. **`0005-salir-select-start`**: al quitar gptokeyb se perdió
   el combo de salida de PortMaster. Ahora es nativo: el bucle
   principal sigue Select+Start crudos de SDL y llama a la
   salida limpia del juego desde cualquier pantalla.

## La causa raíz de «sin bots y siempre el mismo mapa»

De libro: en modo standalone el juego lee `bitfighter.ini`
**junto al binario**, pero la configuración se sembraba en
`home/.bitfighter/` y nunca se leía. El lanzador ahora siembra
y fuerza en el ini correcto, también en instalaciones
anteriores: `AddRobots=Yes`, `MinBalancedPlayers=6`,
`MaxBots=10`, `RandomLevels=Yes`, y lanza con `-playlist` con
los 10 mapas ([playlist.txt](playlist.txt)).

## Pruebas

- Hardware: RG40XX H con Knulli, iterando v1→v6 con feedback
  real: arranque GLES, bots, rotación de mapas, avisos,
  música, B en editor y combo de salida.
- Servidor ARM: el dedicado `bitfighterd` se probó en un
  servidor aarch64 (Ubuntu 22.04): arranca en modo standalone,
  carga los 10 niveles y escucha en **UDP 28000**. El maestro
  oficial no respondió en las pruebas; ver
  [SERVIDOR.md](SERVIDOR.md) para montar uno propio.
- Empaquetado determinista (deflate, timestamps y orden
  fijos), `port.json` con `version: 4` fijo — es la versión
  del esquema de PortMaster, no la del paquete; con más de 4
  el autoinstall da FAILURE — y validador local de autoinstall
  pasado antes de entregar cada versión.

## Hitos siguientes

Online con servidor propio permanente, teclado Bluetooth/USB
para chat y editor, más mapas y más traducción. Lista viva en
el [README](README.md#-hitos--milestones); investigación de
teclado en [TECLADO.md](TECLADO.md).
