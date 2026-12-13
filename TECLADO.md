# ⌨️ Teclado Bluetooth / USB en Bitfighter (investigación)

Pregunta: ¿se puede conectar un teclado BT o USB (con cable o
dongle 2.4 GHz) a la consola y que Bitfighter lo reconozca,
para las cosas que piden teclado (chat, apodo, consola, editor
de niveles)?

**Respuesta corta: en el juego no hay que implementar nada;
falta probarlo en hardware.** El soporte de teclado es nativo
de upstream y el port no lo ha tocado. Si Knulli reconoce el
teclado como dispositivo HID, SDL2 debería entregar los
eventos al juego igual que en PC.

## 🔍 Lo que dice el código

Revisado en el fuente del port (`zap/`):

- `main.cpp`: tras crear la ventana se llama a
  `SDL_StartTextInput()`, así que la entrada de texto está
  activa siempre, no solo en campos concretos.
- `Event.cpp`: el bucle de eventos trata `SDL_KEYDOWN`,
  `SDL_KEYUP` y `SDL_TEXTINPUT` y los reparte a la pantalla
  actual (`onKeyDown`/`onTextInput`). Es el camino estándar de
  SDL2: cualquier teclado que el kernel exponga como HID y
  SDL2 lea por evdev entra por aquí, sea USB, dongle 2.4 GHz
  o Bluetooth.
- Las pantallas que más ganan: editor de niveles
  (`UIEditor.cpp`, atajos de teclado completos), chat
  (`UIChat.cpp`), consola de comandos (`Console.cpp`, tecla
  de consola), entrada de texto/nivel, apodo y opciones de
  teclas (`UIKeyDefMenu.cpp`).
- Ojo con un detalle del parche 0003: la comprobación «estás
  usando teclado en modo joystick» quedó desactivada porque
  el stick convertido a cursores disparaba el aviso. Con
  teclado real eso significa que **no saldrá ese aviso** al
  teclear en modo joystick; el juego seguirá en modo mando
  para la nave, y el teclado servirá para texto, chat, editor
  y atajos. Si algún día se quiere jugar con teclado+ratón
  como en PC, habría que reactivar esa lógica con cuidado
  para no reintroducir el aviso falso del stick.

## 🕹️ Lo que dice Knulli

- Knulli (fork de Batocera) declara soporte de controles USB
  y Bluetooth y también de **ratones y teclados**
  (wiki oficial, sección de controles:
  https://knulli.org/es/configure/controls/).
- Emparejamiento BT: Start → *Controller & Bluetooth
  Settings* → activar Bluetooth y emparejar; teclados, ratones
  y audio se gestionan igual que los mandos. Consejo de la
  documentación: desactivar el Wi-Fi durante el emparejamiento
  si el dispositivo no aparece.
- USB: con cable o dongle 2.4 GHz por el puerto USB-C/OTG de
  la RG40XX H se presenta como HID estándar; es la vía más
  fiable y sin batería, a cambio de ocupar el puerto.
- No remapear los controles integrados de la consola en
  Knulli: cada imagen trae su mapeo optimizado y tocarlo
  rompe funciones virtuales.

## 🧪 Pasos de prueba en hardware (pendiente)

1. Emparejar el teclado BT en Knulli (o conectar dongle USB)
   y comprobar que escribe en algún sitio del sistema, p. ej.
   el buscador de EmulationStation.
2. Lanzar Bitfighter y probar, en orden:
   - Menú principal: flechas + Enter + Esc.
   - Chat en partida (X o tecla de chat) escribiendo texto
     con acentos y ñ; comprobar `SDL_TEXTINPUT`.
   - Apodo en opciones: escribir y borrar.
   - Editor de niveles: atajos, nombrar nivel, salir con Esc
     y con B.
   - Consola de comandos: abrir, teclear `/addbots 3`, cerrar.
3. Si algo no llega, mirar `log.txt` del port y, por SSH,
   `dmesg`/`ls /dev/input/` para ver si el kernel creó el
   dispositivo evdev; si Knulli lo ve pero SDL2 no, probar
   variables SDL (`SDL_VIDEODRIVER`, hints de evdev) en el
   lanzador antes de tocar código.
4. Anotar resultado aquí y en el README; si funciona, cerrar
   el hito y documentar el modelo de teclado probado.

## 💡 Si hiciera falta código

Solo si la prueba falla: revisar que el lanzador no filtre
dispositivos (`SDL_GAMECONTROLLERCONFIG` no afecta a
teclados), que `SDL_StartTextInput` siga activo tras los
parches (sí, verificado) y, en último caso, leer evdev
directamente. De momento, **no se ha hecho ningún cambio de
código para teclado**: es un hito de validación en hardware.
