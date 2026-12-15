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

## 🔁 Reproducirlo paso a paso

Base exacta usada: `bitfighter/bitfighter` 023 (build 12571),
commit `4573f79`. Host: Ubuntu 24.04 x86_64 con gcc/g++ cruzados
aarch64 13.3. En este repo van parches, lanzador, playlist y
toolchain; **no** van binarios ni datos (zip de la release).

```bash
git clone https://github.com/bitfighter/bitfighter.git src
cd src && git checkout 4573f79 && cd ..
for p in patches/*.patch; do git -C src apply "../$p"; done
```

1. **Sysroots arm64**: descargar los `.deb` arm64 y extraerlos
   con `dpkg-deb -x` a `sysroot-arm64/` (LuaJIT 2.1, vorbis/ogg,
   speex, modplug, OpenAL, GLES/EGL) reutilizando un segundo
   sysroot con SDL2 y libpng arm64. Quita las `.a` del sysroot o
   CMake las prefiere y el enlace falla por orden; fuerza rutas
   `.so` en caché si hace falta. Exporta `BITFIGHTER_ROOT` /
   `HEDGEWARS_SYSROOT` si tus rutas difieren de
   [`toolchain.cmake`](toolchain.cmake).
2. **Configurar y compilar**:

   ```bash
   mkdir build && cd build
   cmake ../src -DCMAKE_TOOLCHAIN_FILE=$PWD/../toolchain.cmake \
     -DCMAKE_BUILD_TYPE=Release -DUSE_GLES=ON -DUSE_LEGACY_GL=ON \
     -DDISCORD=OFF -DMASTER_MINIMAL=ON -DLUAJIT_BUILTIN=OFF \
     -DALURE_DISABLE_MP3=ON
   make -j4
   ```

   Resultado esperado: `bitfighter` y `bitfighterd` ELF ARM
   aarch64, stripped, glibc máxima 2.38. El LuaJIT 2.1 arm64 del
   sysroot va **dentro del paquete** (el 2.0.5 upstream no tiene
   arm64 y los bots son Lua).
3. **Paquete**: `Bitfighter.sh`, `port.json` (`version: 4`
   fijo), `gameinfo.xml`, portada y carpeta `bitfighter/`
   (binarios, `levels/`, `robots/`, `scripts/`, `music/`, `sfx/`,
   `fonts/`, `shaders/`, `playlist.txt`, `libs.aarch64/` con
   LuaJIT/speex/vorbis/ogg/modplug/png16; el firmware pone SDL2,
   OpenAL, GLESv1_CM y zlib). Zip determinista (deflate,
   timestamps y orden fijos), `bash -n`, JSON/XML válidos y
   validador de autoinstall antes de entregar.

## 🧪 Pruebas (qué se verificó y dónde)

| Versión | Dónde | Resultado |
|---|---|---|
| v1 | VM/QEMU + RG40XX H | GLES 1.1 y menú en español OK; diálogo de maestro pillado |
| v2 | RG40XX H | Offline sin diálogo (ini + gptokeyb mínimo) |
| v3 | Hardware + servidor ARM | Bots/mapas arreglados (ini junto al binario); dedicado escucha UDP 28000; maestro caído |
| v4 | RG40XX H | Sin avisos de maestro/joystick; Select consistente, sin gptokeyb |
| v5 | Hardware + servidor ARM | Música sin reinicios; B vuelve en todas las pantallas |
| v6 | Servidor ARM + hardware | Select+Start sale limpio; primera versión pública jugable en local |

Sin probar aún: entrada real desde dos consolas a un dedicado
propio (falta abrir UDP 28000), teclado Bluetooth/USB en
hardware ([TECLADO.md](TECLADO.md)) y editor con mando.
Detalle por versión en [BUILD.md](BUILD.md).
