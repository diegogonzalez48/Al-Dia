#!/usr/bin/env bash
# actualiza-todo.sh — Actualiza TODAS las capas de un Linux, en orden y con registro.
# Por defecto SOLO MUESTRA lo que haría (simulación). Con --aplica lo ejecuta.
#
# Uso:  ./actualiza-todo.sh                 simulación: lista las órdenes
#       sudo ./actualiza-todo.sh --aplica   las ejecuta y guarda el registro en /var/log/actualiza-todo/
#       sudo ./actualiza-todo.sh --aplica --con-firmware   incluye fwupd (puede reiniciar para aplicarlo)
#       sudo ./actualiza-todo.sh --aplica --con-limpieza   además LIMPIA (autoremove, flatpak --unused):
#                                                          bajo tu responsabilidad, puede romper webs o apps propias
#
# Orden: índices → paquetes del sistema → snap/flatpak → firmware → herramientas del usuario
# Antes de aplicarlo en un servidor: haz una instantánea (snapshot) o una copia.

set -u
APLICA=0
FIRMWARE=0
LIMPIEZA=0
for a in "$@"; do
  case "$a" in
    --aplica) APLICA=1 ;;
    --con-firmware) FIRMWARE=1 ;;
    --con-limpieza) LIMPIEZA=1 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "Opción desconocida: $a" >&2; exit 2 ;;
  esac
done

hay() { command -v "$1" >/dev/null 2>&1; }
ERRORS=0
REGISTRE=/dev/null
if [ "$APLICA" -eq 1 ]; then
  [ "$(id -u)" -eq 0 ] || { echo "Con --aplica hay que ejecutarlo con sudo." >&2; exit 2; }
  mkdir -p /var/log/actualiza-todo
  REGISTRE="/var/log/actualiza-todo/$(date +%Y%m%d-%H%M%S).log"
  echo "Registro: $REGISTRE"
fi

# Ejecuta (o muestra) una orden. Un fallo no detiene las demás capas, pero se cuenta.
pas() {
  local capa="$1"; shift
  printf '\n### %s\n$ %s\n' "$capa" "$*" | tee -a "$REGISTRE"
  [ "$APLICA" -eq 1 ] || return 0
  if "$@" 2>&1 | tee -a "$REGISTRE"; then :; else
    echo "!!! Ha fallado: $capa" | tee -a "$REGISTRE"; ERRORS=$((ERRORS + 1))
  fi
}

[ "$APLICA" -eq 1 ] || echo "SIMULACIÓN (no se ejecuta nada). Añade --aplica para hacerlo de verdad."

# 1. Paquetes del sistema
if hay apt-get; then
  export DEBIAN_FRONTEND=noninteractive
  pas "apt: índices" apt-get update
  # full-upgrade instala dependencias nuevas (núcleo nuevo, etc.); «upgrade» a secas no.
  pas "apt: paquetes" apt-get -y -o Dpkg::Options::=--force-confold full-upgrade
  # Limpieza: por defecto solo se muestra; autoremove no sabe qué usa una web o aplicación propia.
  if [ "$LIMPIEZA" -eq 1 ]; then pas "apt: limpieza (bajo tu responsabilidad)" apt-get -y autoremove
  else pas "apt: qué limpiaría (no se borra nada; --con-limpieza para hacerlo)" apt-get -s autoremove; fi
elif hay dnf; then
  pas "dnf: paquetes" dnf -y upgrade --refresh
  # --assumeno termina con código 1 («operación cancelada»): no es un error.
  if [ "$LIMPIEZA" -eq 1 ]; then pas "dnf: limpieza (bajo tu responsabilidad)" dnf -y autoremove
  else pas "dnf: qué limpiaría (no se borra nada; --con-limpieza para hacerlo)" sh -c 'dnf autoremove --assumeno || true'; fi
else
  echo "No encuentro apt ni dnf." >&2
fi

# 2. Formatos universales
hay snap && pas "snap" snap refresh
if hay flatpak; then
  pas "flatpak: sistema" flatpak update -y --noninteractive
  [ "$LIMPIEZA" -eq 1 ] && pas "flatpak: runtimes huérfanos (limpieza)" flatpak uninstall -y --noninteractive --unused
fi

# 3. Firmware (solo si se pide: algunos equipos reinician para aplicarlo)
if [ "$FIRMWARE" -eq 1 ] && hay fwupdmgr; then
  cat <<'AVISO' | tee -a "$REGISTRE"

!!! FIRMWARE: no apagues ni desenchufes el equipo hasta que acabe (puede reiniciar varias veces).
!!! Portátil enchufado. Ten a mano la clave de recuperación de BitLocker/LUKS: tras la BIOS puede pedirla.
AVISO
  if [ -r /sys/class/power_supply/AC/online ] && [ "$(cat /sys/class/power_supply/AC/online)" = 0 ]; then
    echo "!!! El equipo va con batería: se omite el firmware. Enchúfalo y vuelve a ejecutarlo." | tee -a "$REGISTRE"
    FIRMWARE=0
  fi
fi
if [ "$FIRMWARE" -eq 1 ] && hay fwupdmgr; then
  pas "fwupd: metadatos" fwupdmgr refresh --force
  pas "fwupd: firmware" fwupdmgr update -y --no-reboot-check
fi

# 4. Herramientas del usuario: se actualizan como el usuario que las instaló, NUNCA como root.
USUARI="${SUDO_USER:-$(id -un)}"
como_usuario() {
  if [ "$USUARI" = root ] || [ "$(id -un)" = "$USUARI" ]; then "$@"; else sudo -H -u "$USUARI" "$@"; fi
}
if [ "$USUARI" != root ]; then
  como_usuario sh -c 'command -v pipx' >/dev/null 2>&1 && pas "pipx ($USUARI)" como_usuario pipx upgrade-all
  como_usuario sh -c 'command -v uv'   >/dev/null 2>&1 && pas "uv tool ($USUARI)" como_usuario uv tool upgrade --all
  como_usuario sh -c 'command -v rustup' >/dev/null 2>&1 && pas "rustup ($USUARI)" como_usuario rustup update
fi

# 5. Qué queda pendiente
echo
if [ -f /var/run/reboot-required ]; then
  echo ">>> Hay que reiniciar: $(tr '\n' ' ' < /var/run/reboot-required.pkgs 2>/dev/null)"
elif hay dnf && ! dnf needs-restarting -r >/dev/null 2>&1; then
  echo ">>> Hay que reiniciar (dnf needs-restarting -r)."
fi
echo "Errores: $ERRORS. Compruébalo con ./inventario-actualizaciones.sh"
[ "$ERRORS" -eq 0 ]
