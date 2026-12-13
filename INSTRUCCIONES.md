# 🚀 Bitfighter — instrucciones en castellano

Shooter espacial 2D *twin-stick*, libre (GPL-2.0), versión 023.
Port para PortMaster de **Smok**, probado en RG40XX H con Knulli.
Juego oficial: https://bitfighter.org

Piensa en un Asteroids/Geometry Wars por equipos: navecitas de
vectores en arenas con paredes, banderas, zonas y muchos modos.
Se juega solo contra bots o en red contra gente.

---

## 🎮 Controles (RG40XX H)

| Control | En partida | En menús |
|---|---|---|
| Stick izquierdo | Mover la nave | Elegir opción |
| Stick derecho | Apuntar; a fondo, **dispara** | — |
| Cruceta | — | Elegir; ←/→ cambiar valores |
| **A** (este) | Mapa del comandante | Confirmar |
| **B** (sur) | Siguiente arma | Volver |
| **X** (oeste) | Chat rápido | — |
| **Y** (norte) | Menú de equipamiento | — |
| **LT** | Módulo 1 (turbo/escudo…) | — |
| **R1** | Módulo 2 | — |
| **L1** | Marcador | — |
| **Select** | **Menú de partida** | Volver (Select o B) |
| **Select + Start** | **Salir del juego** a PortMaster | **Salir del juego** a PortMaster |
| **Start** | — | Confirmar |

El truco del twin-stick: el stick derecho apunta en la dirección
que lo empujas y solo dispara cuando lo llevas a fondo. Apuntar
sin disparar = empujar suave; disparar = a tope. Lleva unos
minutos pillarle el punto, es normal.

Llevas **3 armas** a la vez y **2 módulos**. Se cambian en el
menú de equipamiento (**Y**), incluso en mitad de la partida:
el cambio tarda unos segundos en aplicarse, así que hazlo a
cubierto.

## 🏠 Crear partida: ¿es en local?

**Sí. Cuando pulsas CREAR PARTIDA → EMPEZAR PARTIDA, el servidor
vive dentro de tu consola.** No hay internet de por medio:

- Tu consola hace de servidor y de cliente a la vez.
- Los bots (robots Lua) entran a rellenar hasta el mínimo de
  jugadores configurado (6, máximo 10 bots).
- Los mapas rotan al azar entre los 10 de la playlist.
- Nadie de fuera puede entrar en esa partida: es solo tuya.

En **ROBOTS** (antes de empezar) ajustas cuántos bots y de qué
tipo. Los hay de varios estilos: unos atacan, otros defienden,
otros van a por banderas…

### 🌐 ¿Y el online?

Hay dos vías, distintas de la partida local:

1. **Buscador con servidor maestro** (bitfighter.org:25955):
   lista servidores públicos y entras. Ojo: en las pruebas de
   diciembre de 2026 el maestro oficial no respondía, puede
   estar caído. Si no responde ya no sale ningún aviso: el juego
   reintenta en segundo plano y se recupera solo si vuelve.
2. **Conexión directa** a un servidor dedicado por IP, puerto
   **UDP 28000**. Es la vía fiable si montas tu propio servidor
   (el paquete incluye `bitfighterd`; probado en un servidor ARM:
   carga los 10 mapas y escucha en UDP 28000). Hay que abrir ese
   puerto UDP en el firewall/security list del servidor.

## 🗺️ Modos de juego (los 10 mapas de la playlist)

Cada mapa es un modo distinto. Al terminar una partida, rota a
otro al azar:

- **Bitmatch** (`bm`): combate simple, todos contra todos (o por
  equipos). Gana quien más puntos haga derribando naves.
- **Capture the Flag / CTF** (`ctf`): captura la bandera enemiga
  y tócala contra la tuya para puntuar. Si te roban la tuya,
  recupérala volando sobre ella cuando caiga.
- **Core** (`core`): destruye todos los núcleos enemigos antes
  de que destruyan los tuyos. Los núcleos se defienden solos
  con torretas, no vayas de frente sin escudo.
- **Hold the Flag / HTF** (`htf`): lleva banderas enemigas a tus
  zonas y aguántalas allí; cuanto más tiempo, más puntos.
- **Retrieve** (`retrieve`): trae las banderas enemigas a tu zona
  de captura; cuando todas tus zonas están llenas, los puntos
  quedan asegurados.
- **Soccer** (`soccer`): fútbol espacial. Empuja o dispara la
  pelota a la zona de gol enemiga.
- **Zone Control / ZC** (`zc`, `mazeracer`): controla zonas
  volando a través de ellas con la bandera. Captura todas para
  asegurar los puntos. MazeRacer genera un laberinto nuevo cada
  vez.
- **Rabbit** (`rabbit`): coge la bandera y aguántala el máximo
  tiempo posible; todos los demás van a por ti. Se la quitas al
  portador derribándolo y recogiendo la bandera.
- **Nexus** (`nexus`): derriba jugadores, recoge sus banderas y
  llévalas al Nexus cuando se abra. Los puntos crecen de forma
  geométrica: entregar muchas de golpe vale muchísimo más que
  entregarlas de una en una. Aguanta y arriesga.

## 🔫 Armas

Gastan **energía** (la barra de tu nave), que se regenera sola.
Si te quedas sin energía no disparas ni usas módulos: dosifica.

- **Phaser**: el disparo básico, rápido y barato. Tu pan de
  cada día.
- **Bouncer**: rebota en las paredes. Ideal para disparar a la
  vuelta de la esquina sin exponerte. Cuidado: también te puede
  dar a ti.
- **Triple**: tres proyectiles en abanico. A corta distancia es
  una escopeta; de lejos se dispersa.
- **Burst**: granada que explota con daño en área. Cara y lenta,
  pero limpia zonas y castiga a quien se agrupa.
- **Seeker**: misil que persigue al enemigo más cercano. Se puede
  esquivar con turbo y paredes.
- **Mine**: mina que se queda esperando. Muy cara de energía;
  siémbrala en pasillos y zonas de bandera.
- **SpyBug**: no daña: es un espía que revela la posición de
  enemigos en el mapa. Para partidas por equipos.
- **Railgun**: rayo instantáneo de daño enorme y recarga muy
  larga. Si aciertas, casi seguro derribo; si fallas, a esperar.

(Turret no la llevas tú: es el arma de las torretas defensivas.)

## 🛡️ Módulos (equipamiento, tecla Y)

Dos huecos, LT y R1. Casi todos gastan energía mientras están
activos:

- **Shield (escudo)**: te hace invulnerable mientras lo aguantas,
  a cambio de energía. Para entrar a por la bandera o salir vivo.
- **Turbo**: velocidad extra. Para huir, perseguir y llegar
  antes a la bandera.
- **Sensor**: ves enemigos y objetos a más distancia, también
  naves camufladas. Pasivo/híbrido, no gasta casi nada.
- **Repair**: repara tu nave y también torretas, núcleos y
  objetos de tu equipo.
- **Engineer**: construyes torretas y campos de fuerza con
  recursos que recoges. Solo en mapas que lo permiten.
- **Cloak**: invisibilidad mientras lo mantienes. Con Sensor
  enemigo, te ven igual.
- **Armor**: pasivo, aguantas más daño pero la nave se controla
  peor, más pesada.

Combinaciones clásicas: **Turbo + Shield** para banderas,
**Sensor + Cloak** para emboscadas, **Repair + Armor** para
defender núcleos.

## 🧭 Menú principal, paso a paso

- **CREAR PARTIDA**: partida local contra bots (ver arriba).
  Dentro puedes tocar opciones de la partida y **ROBOTS**.
- **BUSCAR PARTIDA / unirse**: servidores online vía maestro o
  conexión directa por IP.
- **OPCIONES**: volumen, controles, apodo, gráficos. Tu apodo y
  ajustes viven en `bitfighter/bitfighter.ini`, junto al
  binario, editable a mano si quieres.
- **CRÉDITOS** y **SALIR**: lo que dicen.
- En partida, **Select** abre el menú: cambiar equipo, opciones,
  salir de la partida. **L1** enseña el marcador cuando quieras.

La ayuda interna, el chat y el editor de niveles siguen en
inglés: el juego no tiene sistema de traducción y los menús
principales están traducidos por parche de cadenas.

## 💡 Consejos para empezar

1. Empieza en Bitmatch y CTF contra bots; son los modos que
   mejor enseñan a moverse y disparar.
2. No dispares sin parar: sin energía eres un blanco quieto.
   Phaser para hostigar, Triple/Burst para rematar.
3. El escudo no es para pelear, es para **atravesar**: entrar,
   coger y salir.
4. Usa el mapa del comandante (**A**) en mapas grandes; saber
   dónde está la bandera vale más que puntería.
5. En Nexus, no entregues de una en una: acumula banderas y
   entrega el lote cuando abra el Nexus.
6. Si un bot te tiene manía, cambia de arma: Seeker contra los
   que huyen, Bouncer contra los que se esconden tras paredes.

---

# 🛠️ Cómo se hizo el port

Versión 023 oficial (bitfighter/bitfighter, GPL-2.0 código y
datos), compilada para **aarch64** y empaquetada para PortMaster.
Porter: **Smok**.

## Compilación cruzada

- CMake con toolchain propia: gcc/g++ aarch64 y sysroot con
  paquetes arm64 extraídos (SDL2, libpng, vorbis/ogg, speex,
  modplug, OpenAL, GLES). Binarios `bitfighter` y `bitfighterd`
  (dedicado), glibc máxima 2.38, stripped.
- **GLES 1.1 nativo** (`USE_GLES` + `USE_LEGACY_GL`): sin gl4es,
  directo a la Mali-G31 de la H700. Era el riesgo grande del
  port y funcionó a la primera en hardware.
- **LuaJIT 2.1 arm64** del sistema incluido en el paquete: el
  LuaJIT que trae el juego es 2.0.5, sin soporte arm64, y los
  bots son scripts Lua, así que sin esto no hay robots.
- Librerías incluidas: LuaJIT, speex, vorbis/ogg, modplug,
  png16. El firmware pone SDL2, OpenAL, GLES y zlib.

## Parche 0001: GLES, menús en español y controles

1. GLES1: `glOrtho`/`glLoadMatrixd` pasan a versiones float
   (`glOrthof`/`glLoadMatrixf`), fuera `GL_INT`.
2. Contexto SDL con perfil ES 1.1 para KMSDRM.
3. Recursos junto al ejecutable: upstream busca en
   `/usr/local/share/bitfighter`; si hay `levels/` junto al
   binario, usa ese directorio (imprescindible en PortMaster).
4. A confirma y B vuelve, al revés que upstream (rótulos
   Nintendo: A este, B sur).
5. Traducción por parche de cadenas: sin i18n upstream, 71
   reemplazos en los menús principales (`zap/UIMenus.cpp`).

## Parche 0002: diálogos cerrables con mando

El aviso «Connection Failed… Press Esc» solo escuchaba teclado
y dejaba el juego pillado en consola. Ahora A, B, Select y Start
cierran los diálogos de error.

## Parche 0003: sin avisos, Select consistente

1. **Master caído en silencio**: si el servidor maestro no
   responde, ya no salta diálogo; solo log y reintento en
   segundo plano. El online se recupera solo si vuelve.
2. **Aviso rojo «joystick mode»**: el stick se convierte a
   teclas de cursor para los menús y eso disparaba el aviso de
   «estás usando teclado» con cada movimiento. Comprobación
   desactivada en el port: en consola no hay teclado.
3. **Select sin doble Esc**: el gptokeyb de versiones anteriores
   generaba un segundo Esc que cerraba el menú que Select
   acababa de abrir. Fuera gptokeyb: controles 100 % nativos.

## Parche 0004 (v5): música sin reinicios, B vuelve en todas partes

1. **Música al salir al menú**: la ubicación musical podía oscilar
   entre partida y menús al salir, y cada cambio reiniciaba la
   pista. Ahora si se vuelve a la ubicación de la pista cargada se
   cancela el fundido sin reiniciar, los buffers se rellenan
   también durante los fundidos y la música del menú arranca una
   sola vez tras parar la de partida.
2. **B vuelve en todas partes**: editor, ayuda, chat, equipos,
   color y opciones de teclas no escuchaban el botón B. Ahora
   **B/Select = volver** y **A/Start = confirmar** en todas las
   pantallas. En el editor, B/Select abre su menú y desde ahí
   B vuelve al menú principal. En partida B sigue siendo
   siguiente arma.

## Bots, mapas y el ini que no se leía

La causa raíz de «sin bots y siempre el mismo mapa» fue de
libro: en modo standalone el juego lee `bitfighter.ini` **junto
al binario**, pero la configuración se sembraba en
`home/.bitfighter/` y nunca se leía. El lanzador ahora siembra
y fuerza en el ini correcto, también en instalaciones
anteriores: `AddRobots=Yes`, `MinBalancedPlayers=6`,
`MaxBots=10`, `RandomLevels=Yes`, y lanza con `-playlist` con
los 10 mapas.

## Prueba en servidor ARM (Oracle)

El dedicado `bitfighterd` se probó en un servidor ARM
(Ubuntu 22.04 aarch64): arranca, carga los 10 niveles de la
playlist y escucha en **UDP 28000**. Como el binario pide
glibc 2.38 y el servidor tiene 2.35, la prueba se hizo con
loader y glibc empaquetados solo para probar, sin root y sin
tocar los servicios del servidor. El maestro oficial no
respondió en la prueba; para servidor propio hay que abrir
UDP 28000 en el firewall/security list.

## Empaquetado

Zip determinista (deflate, timestamps fijos, orden fijo),
`port.json` con `version: 4` fijo — es la versión del esquema
de PortMaster, no la del paquete; con más de 4 el autoinstall
da FAILURE — y validador local de autoinstall pasado antes de
entregar cada versión.

*Bitfighter es software libre (GPL-2.0). Sin afiliación con el
proyecto oficial: https://bitfighter.org — Port: Smok.*

## Parche 0005: salir con Select + Start (v6)

Al quitar gptokeyb en la v4 (por el doble Esc que hacía
inconsistente el menú con Select) se perdió también el combo de
salida de PortMaster, y Select + Start no hacía nada. Ahora el
combo es nativo: el bucle principal sigue los botones crudos SDL
Select (BACK) y Start antes de pasar el evento a la interfaz, y
si están pulsados a la vez llama a `shutdownBitfighter()`, la
salida limpia del juego (guarda ajustes y vuelve a PortMaster),
desde menú, partida o editor, sin doble Esc. La opción SALIR
del menú principal sigue funcionando con A.
