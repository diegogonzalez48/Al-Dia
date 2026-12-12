#!/bin/bash
# inventario-macos.sh — Semáforo de las capas que hay que actualizar en un Mac. SOLO LEE.
# Compatible con el bash 3.2 que trae macOS (sin arrays asociativos ni ${var,,}).
#
# Uso:  bash inventario-macos.sh            (algunas comprobaciones necesitan red)
#       bash inventario-macos.sh --sin-red
#
# Leyenda:  [ OK ] al día   [AVISO] revisar   [PEND] hay actualizaciones   [ -- ] no aplica

set -u
RED=1
[ "${1:-}" = "--sin-red" ] && RED=0
AVISOS=0
ok()    { printf '[ OK ]  %-24s %s\n' "$1" "$2"; }
aviso() { printf '[AVISO] %-24s %s\n' "$1" "$2"; AVISOS=$((AVISOS + 1)); }
pend()  { printf '[PEND]  %-24s %s\n' "$1" "$2"; AVISOS=$((AVISOS + 1)); }
na()    { printf '[ -- ]  %-24s %s\n' "$1" "$2"; }
hay()   { command -v "$1" >/dev/null 2>&1; }
pref()  { defaults read "$1" "$2" 2>/dev/null; }

if [ "$(uname -s)" != Darwin ]; then echo "Este script es para macOS." >&2; exit 2; fi

printf '== 0 · Sistema y ciclo de vida ==\n'
ver=$(sw_vers -productVersion); mayor=${ver%%.*}
ok "macOS" "$ver ($(sw_vers -buildVersion)) · $(uname -m)"
# Apple no publica fechas: en la práctica actualiza la versión actual y las dos anteriores.
case "$mayor" in
  27|26) ok "Ciclo de vida" "versión con actualizaciones" ;;
  15) aviso "Ciclo de vida" "solo parches de seguridad; planifica subir de versión" ;;
  14) aviso "Ciclo de vida" "Sonoma: en el final de su vida; sube de versión si el Mac lo permite" ;;
  *) aviso "Ciclo de vida" "macOS $mayor ya no recibe parches: actualiza o cambia de equipo" ;;
esac
[ "$(uname -m)" = x86_64 ] && aviso "Mac Intel" "macOS 26 Tahoe es la última versión para Intel"

printf '\n== 1 · Actualizaciones del sistema ==\n'
if [ "$RED" -eq 1 ]; then
  lista=$(softwareupdate --list 2>&1)
  if printf '%s' "$lista" | grep -q 'No new software available'; then ok "softwareupdate" "nada pendiente"
  else
    n=$(printf '%s\n' "$lista" | grep -c '^\* Label:' || true)
    pend "softwareupdate" "${n} pendientes: «softwareupdate --list»"
  fi
else na "softwareupdate" "omitido (--sin-red)"; fi
P=/Library/Preferences/com.apple.SoftwareUpdate
[ "$(pref $P AutomaticCheckEnabled)" = 0 ] && aviso "Buscar automáticamente" "desactivado"
[ "$(pref $P CriticalUpdateInstall)" = 0 ] && aviso "Respuestas de seguridad" "desactivadas (XProtect y mejoras en segundo plano)"
[ "$(pref $P ConfigDataInstall)" = 0 ] && aviso "Ficheros del sistema" "desactivados (XProtect, MRT, listas de bloqueo)"
[ "$(pref $P AutomaticallyInstallMacOSUpdates)" = 1 ] && ok "Instalación automática" "activada"
xp=$(pref /Library/Apple/System/Library/CoreServices/XProtect.bundle/Contents/Info CFBundleShortVersionString)
[ -n "$xp" ] && ok "XProtect" "versión $xp"

printf '\n== 2 · Aplicaciones ==\n'
if hay mas && [ "$RED" -eq 1 ]; then
  n=$(mas outdated 2>/dev/null | grep -c . || true)
  if [ "$n" -gt 0 ]; then pend "Mac App Store" "${n} apps: «mas upgrade»"; else ok "Mac App Store" "al día"; fi
else na "Mac App Store" "instala «mas» (brew install mas) o abre App Store → Actualizaciones"; fi
if hay brew; then
  if [ "$RED" -eq 1 ]; then brew update --quiet >/dev/null 2>&1; fi
  n=$(brew outdated --formula 2>/dev/null | grep -c . || true)
  c=$(brew outdated --cask --greedy 2>/dev/null | grep -c . || true)
  if [ $((n + c)) -gt 0 ]; then pend "Homebrew" "${n} fórmulas y ${c} casks (--greedy incluye las que se autoactualizan)"
  else ok "Homebrew" "al día"; fi
else na "Homebrew" "no instalado"; fi
MAU="/Library/Application Support/Microsoft/MAU2.0/Microsoft AutoUpdate.app/Contents/MacOS/msupdate"
[ -x "$MAU" ] && aviso "Microsoft AutoUpdate" "presente: «msupdate --list» y «msupdate --install»"
n=$(find /Applications -maxdepth 3 -path '*Contents/Frameworks/Sparkle.framework' 2>/dev/null | grep -c . || true)
[ "$n" -gt 0 ] && aviso "Apps con Sparkle" "${n} apps se actualizan desde su propio menú (no desde la App Store)"

printf '\n== 3 · Herramientas del desarrollador ==\n'
if xcode-select -p >/dev/null 2>&1; then ok "Command Line Tools" "instaladas (se actualizan con softwareupdate)"; fi
if hay python3 && python3 -m pip --version >/dev/null 2>&1 && [ "$RED" -eq 1 ]; then
  n=$(python3 -m pip list --user --outdated --disable-pip-version-check 2>/dev/null | awk 'NR>2' | grep -c . || true)
  [ "$n" -gt 0 ] && pend "pip --user" "${n} paquetes desactualizados"
fi
if hay npm && [ "$RED" -eq 1 ]; then
  n=$(npm outdated -g --parseable 2>/dev/null | grep -c . || true)
  [ "$n" -gt 0 ] && pend "npm -g" "${n} paquetes globales"
fi

printf '\n== Resumen ==\n'
if [ "$AVISOS" -eq 0 ]; then echo "Todo al día."; exit 0; else echo "${AVISOS} puntos que revisar."; exit 1; fi
