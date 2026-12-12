#!/usr/bin/env bash
# comprueba-android.sh — Lee por ADB las capas de actualización de un Android (incluido Samsung). SOLO LEE.
#
# Requisitos: platform-tools (adb) en el PC, «Depuración USB» activada y el equipo autorizado.
# Uso:  ./comprueba-android.sh            (un solo dispositivo conectado)
#       ANDROID_SERIAL=XXXX ./comprueba-android.sh
# Al acabar, DESACTIVA la depuración USB: es una puerta de entrada.

set -u
export LC_ALL=C.UTF-8
AVISOS=0
ok()    { printf '[ OK ]  %-26s %s\n' "$1" "$2"; }
aviso() { printf '[AVISO] %-26s %s\n' "$1" "$2"; AVISOS=$((AVISOS + 1)); }
na()    { printf '[ -- ]  %-26s %s\n' "$1" "$2"; }
prop()  { adb shell getprop "$1" 2>/dev/null | tr -d '\r'; }
version_de() { adb shell dumpsys package "$1" 2>/dev/null | tr -d '\r' | grep -m1 'versionName=' | sed 's/.*versionName=//'; }
# Días desde una fecha AAAA-MM-DD (GNU date o BSD date de macOS)
dias_desde() {
  local s
  s=$(date -d "$1" +%s 2>/dev/null || date -j -f '%Y-%m-%d' "$1" +%s 2>/dev/null) || { echo 9999; return; }
  echo $(( ( $(date +%s) - s ) / 86400 ))
}

command -v adb >/dev/null 2>&1 || { echo "No encuentro adb (Android SDK platform-tools)." >&2; exit 2; }
[ "$(adb get-state 2>/dev/null)" = device ] || { echo "No hay ningún dispositivo autorizado (adb devices)." >&2; exit 2; }

printf '== 0 · Dispositivo ==\n'
fab=$(prop ro.product.manufacturer); modelo=$(prop ro.product.model)
ok "Dispositivo" "$fab $modelo · Android $(prop ro.build.version.release) (API $(prop ro.build.version.sdk))"
api=$(prop ro.build.version.sdk)
# Boletín de seguridad de Android (sep. 2026): Android 14, 15, 16 y 17. Revísalo cada año.
if [ "${api:-0}" -lt 34 ]; then aviso "Versión de Android" "anterior a Android 14: Google ya no publica parches para ella"; fi

printf '\n== 1 · Niveles de parche ==\n'
for par in "Parche de Android|ro.build.version.security_patch" "Parche del fabricante|ro.vendor.build.security_patch"; do
  nombre=${par%%|*}; p=$(prop "${par#*|}")
  if [ -z "$p" ]; then na "$nombre" "no informado"; continue; fi
  d=$(dias_desde "$p")
  if [ "$d" -gt 100 ]; then aviso "$nombre" "$p (hace $d días: más de un trimestre)"
  else ok "$nombre" "$p (hace $d días)"; fi
done

printf '\n== 2 · Capas que actualiza Google (no el fabricante) ==\n'
# «Actualización del sistema de Google Play» (Project Mainline): versión del tren de módulos
m=$(version_de com.google.android.modulemetadata)
if [ -n "$m" ]; then ok "Google Play system update" "módulos $m"; else na "Google Play system update" "no disponible (¿sin Google?)"; fi
for app in "Servicios de Google Play|com.google.android.gms" "Google Play Store|com.android.vending" \
           "Android System WebView|com.google.android.webview" "Chrome|com.android.chrome"; do
  v=$(version_de "${app#*|}"); [ -n "$v" ] && ok "${app%%|*}" "$v"
done

if printf '%s' "$fab" | grep -qi samsung; then
  printf '\n== 3 · Samsung ==\n'
  ok "Firmware (PDA)" "$(prop ro.build.PDA) · CSC $(prop ro.csc.sales_code)"
  oneui=$(prop ro.build.version.oneui)
  [ -n "$oneui" ] && ok "One UI" "$((oneui / 10000)).$(( (oneui / 100) % 100 ))"
  v=$(version_de com.sec.android.app.samsungapps); [ -n "$v" ] && aviso "Galaxy Store" "$v: sus apps se actualizan APARTE de Google Play"
  [ "$(adb shell settings get global auto_blocker_enabled 2>/dev/null | tr -d '\r')" = 1 ] && ok "Auto Blocker" "activado"
fi

printf '\n== 4 · Superficie de ataque ==\n'
[ "$(adb shell settings get global development_settings_enabled 2>/dev/null | tr -d '\r')" = 1 ] \
  && aviso "Opciones de desarrollador" "activadas: desactívalas al terminar"
n=$(adb shell cmd appops query-op --user 0 REQUEST_INSTALL_PACKAGES allow 2>/dev/null | tr -d '\r' | grep -c . || true)
if [ "$n" -gt 0 ]; then aviso "Instalar apps desconocidas" "${n} apps pueden instalar otras: revisa si hace falta"
else ok "Instalar apps desconocidas" "ninguna app con permiso"; fi

printf '\n== Resumen ==\n'
echo "${AVISOS} puntos que revisar. Recuerda: Ajustes → Opciones de desarrollador → desactivar."
[ "$AVISOS" -eq 0 ]
