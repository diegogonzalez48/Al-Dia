#!/usr/bin/env bash
# inventario-actualizaciones.sh — Semáforo de TODAS las capas que hay que actualizar en un Linux.
# Ubuntu/Debian (apt) y AlmaLinux/Rocky/RHEL/Fedora (dnf). SOLO LEE: no instala ni cambia nada.
#
# Uso:  ./inventario-actualizaciones.sh               (mejor con sudo: ve más cosas)
#       ./inventario-actualizaciones.sh --sin-red     (no consulta repositorios remotos: rápido y sin conexión)
#
# Leyenda:  [ OK ] al día   [AVISO] revisar   [PEND] hay actualizaciones   [ -- ] no aplica
# Código de salida: 0 todo OK · 1 hay avisos o pendientes · 2 error de uso

set -u
LC_ALL=C.UTF-8   # mensajes de las herramientas en inglés y anchos correctos con tildes
export LC_ALL

RED=1
case "${1:-}" in
  --sin-red) RED=0 ;;
  "") ;;
  -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
  *) echo "Opción desconocida: $1" >&2; exit 2 ;;
esac

AVISOS=0
ok()    { printf '[ OK ]  %-22s %s\n' "$1" "$2"; }
aviso() { printf '[AVISO] %-22s %s\n' "$1" "$2"; AVISOS=$((AVISOS + 1)); }
pend()  { printf '[PEND]  %-22s %s\n' "$1" "$2"; AVISOS=$((AVISOS + 1)); }
na()    { printf '[ -- ]  %-22s %s\n' "$1" "$2"; }
hay()   { command -v "$1" >/dev/null 2>&1; }
titulo(){ printf '\n== %s ==\n' "$1"; }
# Las consultas de red pueden colgarse: límite de 60 s si existe `timeout`.
con_limite() { if hay timeout; then timeout 60 "$@"; else "$@"; fi; }
contar() { grep -c . || true; }

# ---------------------------------------------------------------- 0. Sistema y ciclo de vida
titulo "0 · Sistema y ciclo de vida"
ID="desconocido"; VERSION_ID="?"; PRETTY_NAME="?"
# shellcheck disable=SC1091
[ -r /etc/os-release ] && . /etc/os-release
ok "Sistema" "${PRETTY_NAME} · núcleo $(uname -r)"

# Fin del soporte gratuito. Revisa la tabla cada año (página «Ciclo de vida» del curso).
fin=""
case "${ID}:${VERSION_ID}" in
  ubuntu:22.04) fin="2027-04 (después, solo con Ubuntu Pro/ESM)" ;;
  ubuntu:24.04) fin="2029-05 (después, Ubuntu Pro/ESM hasta 2034)" ;;
  ubuntu:26.04) fin="2031-05 (después, Ubuntu Pro/ESM hasta 2036)" ;;
  ubuntu:25.10|ubuntu:25.04|ubuntu:24.10) fin="CADUCADO" ;;
  ubuntu:20.04|ubuntu:18.04) fin="CADUCADO (solo con Ubuntu Pro/ESM)" ;;
  almalinux:8*|rocky:8*|rhel:8*) fin="2029-05" ;;
  almalinux:9*|rocky:9*|rhel:9*) fin="2032-05" ;;
  almalinux:10*|rocky:10*|rhel:10*) fin="2035-05" ;;
  debian:12) fin="2026-06 seguridad; LTS hasta 2028-06" ;;
  debian:13) fin="2028-08 seguridad; LTS hasta 2030-06" ;;
esac
case "$fin" in
  "") na "Ciclo de vida" "sin fecha para ${ID} ${VERSION_ID}: consúltala en endoflife.date" ;;
  CADUCADO*) aviso "Ciclo de vida" "${ID} ${VERSION_ID}: ${fin}. Hay que subir de versión mayor." ;;
  *) ok "Ciclo de vida" "${ID} ${VERSION_ID}: soporte hasta ${fin}" ;;
esac

# Núcleo en ejecución vs. núcleo más nuevo instalado
nuevo=""
if [ -d /boot ]; then
  nuevo=$(find /boot -maxdepth 1 -name 'vmlinuz-*' ! -name '*rescue*' -printf '%f\n' 2>/dev/null \
          | sed 's/^vmlinuz-//' | sort -V | tail -n 1)
fi
if [ -z "$nuevo" ]; then
  na "Núcleo" "no hay /boot/vmlinuz-* (¿contenedor?): el núcleo es el del anfitrión"
elif [ "$nuevo" = "$(uname -r)" ]; then
  ok "Núcleo" "se ejecuta el más nuevo instalado ($nuevo)"
else
  pend "Núcleo" "en marcha $(uname -r), instalado $nuevo: hay que reiniciar (o Livepatch/kpatch)"
fi

# ---------------------------------------------------------------- 1. Paquetes del sistema
titulo "1 · Paquetes del sistema"
GESTOR=""
if hay apt-get; then GESTOR=apt; elif hay dnf; then GESTOR=dnf; fi

if [ "$GESTOR" = apt ]; then
  # Si los índices son viejos, «no hay nada pendiente» es mentira.
  marca=$(find /var/lib/apt/lists -maxdepth 1 -name '*Packages*' -printf '%T@\n' 2>/dev/null | sort -n | tail -n 1)
  if [ -n "$marca" ]; then
    dias=$(( ( $(date +%s) - ${marca%.*} ) / 86400 ))
    if [ "$dias" -gt 1 ]; then aviso "Índices de apt" "último «apt update» hace ${dias} días"
    else ok "Índices de apt" "actualizados hace ${dias} días"; fi
  else
    aviso "Índices de apt" "no hay índices: ejecuta «sudo apt update»"
  fi
  total=$(apt list --upgradable 2>/dev/null | grep -c '/' || true)
  seg=$(apt list --upgradable 2>/dev/null | grep -c -- '-security' || true)
  if [ "$total" -eq 0 ]; then ok "Paquetes apt" "ninguna actualización pendiente"
  else pend "Paquetes apt" "${total} pendientes (${seg} de seguridad); algunas pueden estar en «phased update»"; fi
  retenidos=$(apt-mark showhold 2>/dev/null | contar)
  if [ "$retenidos" -gt 0 ]; then aviso "Paquetes retenidos" "${retenidos} con «apt-mark hold»: $(apt-mark showhold | tr '\n' ' ')"; fi
  if hay pro; then
    if pro status 2>/dev/null | grep -qE '^esm-(infra|apps) +yes +enabled'; then ok "Ubuntu Pro (ESM)" "activo"
    else na "Ubuntu Pro (ESM)" "inactivo (gratis para 5 equipos personales)"; fi
  fi
elif [ "$GESTOR" = dnf ]; then
  if [ "$RED" -eq 1 ]; then
    salida=$(con_limite dnf -q check-update 2>/dev/null); codigo=$?
    if [ "$codigo" -eq 100 ]; then
      total=$(printf '%s\n' "$salida" | grep -cE '^[[:alnum:]_.+-]+\.(x86_64|aarch64|noarch|i686|ppc64le|s390x) ' || true)
      seg=$(con_limite dnf -q updateinfo list --security 2>/dev/null | contar)
      pend "Paquetes dnf" "${total} pendientes (${seg} avisos de seguridad)"
    elif [ "$codigo" -eq 0 ]; then ok "Paquetes dnf" "ninguna actualización pendiente"
    else aviso "Paquetes dnf" "no se han podido consultar los repositorios (código ${codigo})"; fi
  else
    na "Paquetes dnf" "omitido (--sin-red)"
  fi
  if dnf versionlock --help >/dev/null 2>&1; then
    n=$(dnf -q versionlock list 2>/dev/null | contar)
    if [ "$n" -gt 0 ]; then aviso "Paquetes bloqueados" "${n} con «dnf versionlock»"; fi
  fi
else
  na "Paquetes" "no encuentro apt ni dnf"
fi

# Repositorios de terceros: cada uno es otra cadena de suministro (y otra clave).
if [ "$GESTOR" = apt ]; then
  n=$(find /etc/apt/sources.list.d -maxdepth 1 \( -name '*.list' -o -name '*.sources' \) 2>/dev/null \
      | grep -vcE '/(ubuntu|debian)\.sources$' || true)
  if [ "$n" -gt 0 ]; then aviso "Repos de terceros" "${n} en sources.list.d: revisa su clave y si siguen haciendo falta"; fi
  if [ -s /etc/apt/trusted.gpg ]; then aviso "Claves apt" "/etc/apt/trusted.gpg (clave global antigua): pásala a signed-by"; fi
elif [ "$GESTOR" = dnf ]; then
  n=$(dnf -q repolist --enabled 2>/dev/null | awk 'NR>1 {print $1}' \
      | grep -viE '^(baseos|appstream|crb|extras|highavailability|resilientstorage|fedora|updates)$' | contar)
  if [ "$n" -gt 0 ]; then aviso "Repos de terceros" "${n} activos (EPEL, COPR...): revísalos con «dnf repolist -v»"; fi
fi

# ---------------------------------------------------------------- 2. Automatismo y reinicios
titulo "2 · Actualizaciones automáticas y reinicios"
if [ "$GESTOR" = apt ]; then
  if dpkg -s unattended-upgrades >/dev/null 2>&1 \
     && apt-config dump 2>/dev/null | grep -q 'APT::Periodic::Unattended-Upgrade "1"'; then
    ok "unattended-upgrades" "activo"
  else
    aviso "unattended-upgrades" "inactivo: las de seguridad no se instalan solas"
  fi
  if [ -f /var/run/reboot-required ]; then
    pend "Reinicio" "pendiente por: $(tr '\n' ' ' < /var/run/reboot-required.pkgs 2>/dev/null)"
  else ok "Reinicio" "no hace falta"; fi
elif [ "$GESTOR" = dnf ]; then
  if systemctl is-enabled dnf-automatic.timer >/dev/null 2>&1 \
     || systemctl is-enabled dnf5-automatic.timer >/dev/null 2>&1 \
     || systemctl is-enabled dnf-automatic-install.timer >/dev/null 2>&1; then
    ok "dnf-automatic" "temporizador activo"
  else
    aviso "dnf-automatic" "ningún temporizador activo"
  fi
  if dnf needs-restarting -r >/dev/null 2>&1; then ok "Reinicio" "no hace falta"
  else pend "Reinicio" "«dnf needs-restarting -r» indica que hay que reiniciar"; fi
fi
if hay needrestart && [ "$(id -u)" -eq 0 ]; then
  n=$(needrestart -b 2>/dev/null | grep -c '^NEEDRESTART-SVC' || true)
  if [ "$n" -gt 0 ]; then pend "Servicios" "${n} servicios usan bibliotecas viejas (needrestart)"; fi
fi

# ---------------------------------------------------------------- 3. Firmware y arranque
titulo "3 · Firmware, microcódigo y Secure Boot"
if hay mokutil; then
  estado=$(mokutil --sb-state 2>/dev/null | head -n 1)
  case "$estado" in
    *enabled*)
      ok "Secure Boot" "activado"
      # Certificados de 2023 (los de 2011 caducaron en junio y octubre de 2026)
      if mokutil --db 2>/dev/null | grep -q 'UEFI CA 2023'; then ok "Certificado db 2023" "presente"
      else aviso "Certificado db 2023" "falta: «fwupdmgr update» o BIOS nueva del fabricante"; fi
      if mokutil --kek 2>/dev/null | grep -q 'KEK 2K CA 2023'; then ok "Certificado KEK 2023" "presente"
      else aviso "Certificado KEK 2023" "falta: sin él no llegarán nuevas revocaciones (dbx)"; fi ;;
    *disabled*) aviso "Secure Boot" "desactivado" ;;
    *) na "Secure Boot" "sin UEFI o sin acceso (${estado:-vacío})" ;;
  esac
else
  na "Secure Boot" "mokutil no instalado"
fi
virtual=0
grep -qw hypervisor /proc/cpuinfo 2>/dev/null && virtual=1
if [ "$virtual" -eq 1 ]; then
  na "Microcódigo CPU" "máquina virtual: el microcódigo es del anfitrión"
elif [ "$GESTOR" = apt ]; then
  if dpkg -s intel-microcode >/dev/null 2>&1 || dpkg -s amd64-microcode >/dev/null 2>&1; then ok "Microcódigo CPU" "paquete instalado"
  else aviso "Microcódigo CPU" "ni intel-microcode ni amd64-microcode"; fi
elif [ "$GESTOR" = dnf ]; then
  if rpm -q microcode_ctl >/dev/null 2>&1 || rpm -q linux-firmware >/dev/null 2>&1; then ok "Microcódigo CPU" "microcode_ctl / linux-firmware"
  else aviso "Microcódigo CPU" "no encuentro microcode_ctl"; fi
fi
if hay fwupdmgr; then
  if [ "$RED" -eq 1 ]; then
    con_limite fwupdmgr get-updates --no-unreported-check --no-metadata-check >/dev/null 2>&1; codigo=$?
    case "$codigo" in
      0) pend "Firmware (fwupd)" "hay actualizaciones: «fwupdmgr get-updates»" ;;
      2) ok "Firmware (fwupd)" "nada que actualizar (o ningún dispositivo compatible)" ;;
      *) aviso "Firmware (fwupd)" "no se ha podido consultar (código ${codigo}); prueba «fwupdmgr refresh»" ;;
    esac
  else na "Firmware (fwupd)" "omitido (--sin-red)"; fi
else
  na "Firmware (fwupd)" "fwupd no instalado (BIOS, SSD, dock: web del fabricante)"
fi

# ---------------------------------------------------------------- 4. Formatos universales
titulo "4 · Snap, Flatpak y AppImage"
if hay snap; then
  n=$(snap refresh --list 2>/dev/null | awk 'NR>1' | contar)
  if [ "$n" -gt 0 ]; then pend "Snap" "${n} pendientes («snap refresh --list»)"; else ok "Snap" "al día"; fi
  retencion=$(snap get system refresh.hold 2>/dev/null || true)
  if [ -n "$retencion" ]; then aviso "Snap (retención)" "refresh.hold=${retencion}"; fi
else na "Snap" "no instalado"; fi
if hay flatpak; then
  if [ "$RED" -eq 1 ]; then
    n=$(con_limite flatpak remote-ls --updates --columns=application 2>/dev/null | contar)
    if [ "$n" -gt 0 ]; then pend "Flatpak" "${n} pendientes («flatpak update»)"; else ok "Flatpak" "al día"; fi
  fi
  n=$(flatpak list --unused 2>/dev/null | contar)
  if [ "$n" -gt 0 ]; then aviso "Flatpak (huérfanos)" "${n} runtimes sin uso: «flatpak uninstall --unused»"; fi
else na "Flatpak" "no instalado"; fi
n=$(find "${HOME}" /opt -maxdepth 3 -iname '*.AppImage' 2>/dev/null | contar)
if [ "$n" -gt 0 ]; then aviso "AppImage" "${n} ficheros: NO se actualizan solos (revísalos a mano)"; fi

# ---------------------------------------------------------------- 5. Gestores de lenguaje
titulo "5 · Gestores de lenguaje (fuera del gestor del sistema)"
# /usr/local/lib/pythonX.Y/*-packages puede ser dos cosas muy distintas:
#  · un Python PROPIO instalado en /usr/local (compilado, python.org, imagen Docker «python»):
#    esos paquetes son normales; lo que importa es cuántos están DESACTUALIZADOS.
#  · el Python del sistema + «sudo pip install»: paquetes fuera de apt/dnf que nadie actualiza.
for d in /usr/local/lib/python3*/site-packages /usr/local/lib/python3*/dist-packages; do
  [ -d "$d" ] || continue
  py=$(basename "$(dirname "$d")")                 # p. ej. python3.13
  n=$(find "$d" -maxdepth 1 -name '*.dist-info' 2>/dev/null | contar)
  [ "$n" -gt 0 ] || continue
  if [ -x "/usr/local/bin/$py" ] && [ "$(basename "$d")" = site-packages ]; then
    if [ "$RED" -eq 1 ]; then
      viejos=$(con_limite "/usr/local/bin/$py" -m pip list --outdated --path "$d" --disable-pip-version-check 2>/dev/null | awk 'NR>2' | contar)
      if [ "$viejos" -gt 0 ]; then pend "pip ($py propio)" "${viejos} de ${n} paquetes desactualizados en $d"
      else ok "pip ($py propio)" "${n} paquetes, ninguno desactualizado"; fi
    else
      na "pip ($py propio)" "${n} paquetes en $d (Python instalado fuera del gestor del sistema)"
    fi
  else
    viejos="?"
    if [ "$RED" -eq 1 ] && [ -x "/usr/bin/$py" ]; then
      viejos=$(con_limite "/usr/bin/$py" -m pip list --outdated --path "$d" --disable-pip-version-check 2>/dev/null | awk 'NR>2' | contar)
    fi
    aviso "pip como root" "${n} paquetes en $d instalados con «sudo pip» (${viejos} desactualizados): nadie los actualiza"
  fi
done
if hay python3 && python3 -m pip --version >/dev/null 2>&1 && [ "$RED" -eq 1 ]; then
  n=$(con_limite python3 -m pip list --user --outdated --disable-pip-version-check 2>/dev/null | awk 'NR>2' | contar)
  if [ "$n" -gt 0 ]; then pend "pip --user" "${n} paquetes desactualizados en ~/.local"; else ok "pip --user" "al día (o vacío)"; fi
fi
if hay pipx; then n=$(pipx list --short 2>/dev/null | contar); [ "$n" -gt 0 ] && aviso "pipx" "${n} herramientas: «pipx upgrade-all»"; fi
if hay uv; then n=$(uv tool list 2>/dev/null | grep -c '^[^- ]' || true); [ "$n" -gt 0 ] && aviso "uv tool" "${n} herramientas: «uv tool upgrade --all»"; fi
if hay npm && [ "$RED" -eq 1 ]; then
  n=$(con_limite npm outdated -g --parseable 2>/dev/null | contar)
  if [ "$n" -gt 0 ]; then pend "npm -g" "${n} paquetes globales desactualizados"; else ok "npm -g" "al día"; fi
fi
if hay rustup && [ "$RED" -eq 1 ]; then
  salida=$(con_limite rustup check 2>/dev/null)
  if printf '%s' "$salida" | grep -q 'Update available'; then pend "rustup" "hay toolchain nueva"
  elif printf '%s' "$salida" | grep -q 'Up to date'; then ok "rustup" "al día"
  else aviso "rustup" "no se ha podido consultar (¿sin red?)"; fi
fi
if hay cargo; then n=$(cargo install --list 2>/dev/null | grep -c '^[^ ]' || true); [ "$n" -gt 0 ] && aviso "cargo install" "${n} binarios: no se actualizan solos (cargo-update)"; fi
if hay gem && [ "$RED" -eq 1 ]; then n=$(con_limite gem outdated 2>/dev/null | contar); [ "$n" -gt 0 ] && pend "gem" "${n} gemas desactualizadas"; fi
if [ -d "${HOME}/go/bin" ]; then aviso "go install" "$(find "${HOME}/go/bin" -type f | contar) binarios en ~/go/bin: reinstálalos con @latest"; fi

# ---------------------------------------------------------------- 6. Contenedores y laboratorios
titulo "6 · Imágenes de contenedores y de laboratorio"
if hay docker && docker info >/dev/null 2>&1; then
  viejas=$(docker image ls --format '{{.Repository}}:{{.Tag}} {{.CreatedSince}}' 2>/dev/null | grep -cE 'months|years' || true)
  if [ "$viejas" -gt 0 ]; then aviso "Imágenes Docker" "${viejas} de hace meses: «docker compose pull» y reconstruye"
  else ok "Imágenes Docker" "ninguna de hace meses"; fi
else na "Imágenes Docker" "Docker no disponible para este usuario"; fi
if hay vagrant && [ "$RED" -eq 1 ]; then
  if con_limite vagrant box outdated --global 2>/dev/null | grep -q 'is outdated'; then pend "Boxes de Vagrant" "hay desactualizadas"
  else ok "Boxes de Vagrant" "al día"; fi
fi

# ---------------------------------------------------------------- Resumen
printf '\n== Resumen ==\n'
if [ "$AVISOS" -eq 0 ]; then echo "Todo al día."; exit 0
else echo "${AVISOS} puntos que revisar. Usa actualiza-todo.sh o la chuleta del curso."; exit 1; fi
