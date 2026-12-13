#!/bin/bash
# Bitfighter para PortMaster (port de aprendizaje de Smok)
# Twin-stick nativo SDL GameController; GLES 1.1 nativo, sin gl4es.

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then controlfolder="$XDG_DATA_HOME/PortMaster"
else controlfolder="/roms/ports/PortMaster"; fi
if [ -f "$controlfolder/control.txt" ]; then
  source "$controlfolder/control.txt"
  [ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
  type get_controls >/dev/null 2>&1 && get_controls
fi
DEVICE_ARCH=${DEVICE_ARCH:-aarch64}
BINARY="bitfighter.${DEVICE_ARCH}"
SCRIPTDIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"
CANDIDATES=""
[ -n "$directory" ] && CANDIDATES="$CANDIDATES /${directory#/}/ports/bitfighter"
[ -n "$SCRIPTDIR" ] && CANDIDATES="$CANDIDATES $SCRIPTDIR/bitfighter $SCRIPTDIR"
CANDIDATES="$CANDIDATES /userdata/roms/ports/bitfighter /roms/ports/bitfighter /storage/roms/ports/bitfighter"
GAMEDIR=""
for d in $CANDIDATES; do
  if [ -f "$d/$BINARY" ]; then GAMEDIR="$d"; break; fi
  if [ -f "$d/bitfighter/$BINARY" ]; then GAMEDIR="$d/bitfighter"; break; fi
done
if [ -n "$GAMEDIR" ]; then LOGFILE="$GAMEDIR/log.txt"; else LOGFILE="/tmp/bitfighter-log.txt"; fi
: > "$LOGFILE" 2>/dev/null || LOGFILE="/tmp/bitfighter-log.txt"
exec > >(tee "$LOGFILE") 2>&1
echo "=== Bitfighter PortMaster launcher ==="
echo "date: $(date)"
echo "script: $0"
echo "directory var: ${directory:-<unset>} DEVICE_ARCH: $DEVICE_ARCH CFW: ${CFW_NAME:-<unset>}"
echo "candidates:$CANDIDATES"
echo "GAMEDIR: ${GAMEDIR:-<not found>}"
if [ -z "$GAMEDIR" ]; then echo "ERROR: $BINARY not found"; exit 1; fi
cd "$GAMEDIR" || exit 1
chmod +x "./$BINARY" ./bitfighterd.${DEVICE_ARCH} 2>/dev/null

# HOME dentro del port. OJO (diagnostico v3 en Oracle): en modo
# standalone el juego lee bitfighter.ini JUNTO AL BINARIO
# ($GAMEDIR/bitfighter.ini), no en $HOME/.bitfighter. La semilla
# v1/v2 iba a home/.bitfighter y nunca se leia: por eso no salian
# bots (AddRobots=No por defecto) y siempre el mismo mapa.
export HOME="$GAMEDIR/home"
mkdir -p "$HOME/.bitfighter"
INI="$GAMEDIR/bitfighter.ini"
if [ ! -f "$INI" ]; then
  cat > "$INI" <<'EOF'
[Settings]
LastName=Smok
WindowMode=Fullscreen
MasterServerAddressList=bitfighter.org:25955,IP:107.172.71.173:25955,bitfighter.net:25955

[Host]
ServerName=Smok
AddRobots=Yes
MinBalancedPlayers=6
MaxBots=10
RandomLevels=Yes
EOF
  echo "ini sembrado: $INI"
fi
# Migracion v3/v4: forzar bots + rotacion + master online tambien en
# ini existentes de v1/v2. El dialogo de conexion ya se cierra con
# mando (parche 0002: A/B/Select/Start). Edita estos valores en
# bitfighter.ini si quieres otra cosa; el lanzador los repone.
set_ini() {
  if grep -q "^$1=" "$INI"; then sed -i "s|^$1=.*|$1=$2|" "$INI";
  else printf '\n[Host]\n%s=%s\n' "$1" "$2" >> "$INI"; fi
}
set_ini AddRobots Yes
set_ini MinBalancedPlayers 6
set_ini MaxBots 10
set_ini RandomLevels Yes
set_ini MasterServerAddressList "bitfighter.org:25955,IP:107.172.71.173:25955,bitfighter.net:25955"
echo "ini v6: bots+rotacion+master forzados en $INI (aviso master suprimido en codigo)"
grep -E '^(AddRobots|MinBalancedPlayers|RandomLevels|MasterServerAddressList)=' "$INI"

export LD_LIBRARY_PATH="$GAMEDIR/libs.${DEVICE_ARCH}:$LD_LIBRARY_PATH"
[ -n "$sdl_controllerconfig" ] && export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
echo "SDL_VIDEODRIVER: ${SDL_VIDEODRIVER:-<unset>}"
echo "LD_LIBRARY_PATH: $LD_LIBRARY_PATH"
echo "--- ldd $BINARY ---"
ldd "./$BINARY" 2>&1
echo "--- launching ---"
for gov in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
  [ -w "$gov" ] && echo performance > "$gov" 2>/dev/null
done
# v4: SIN gptokeyb. Select (BUTTON_BACK) ya es nativo: en partida abre
# el menu (UIGame: BUTTON_BACK) y en menus vuelve (convertJoystickToKeyboard
# BUTTON_BACK -> Esc). El gptk de v2/v3 (back=esc) generaba un SEGUNDO Esc
# de teclado por cada Select: el primero abria el menu y el segundo lo
# cerraba, por eso el menu con Select era inconsistente. Los dialogos de
# error ya se cierran con mando por el parche 0002, sin gptokeyb.
echo "mando nativo SDL, sin gptokeyb (Select=menu partida/volver, Select+Start=salir)"
"./$BINARY" -fullscreen -playlist playlist.txt "$@"
echo "Bitfighter exited with code $?"
