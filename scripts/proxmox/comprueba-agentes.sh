#!/usr/bin/env bash
# comprueba-agentes.sh — Integración de los invitados en un nodo Proxmox VE 9:
#   · VM (Linux y Windows): ¿agente QEMU activado y respondiendo? ¿qué versión? ¿sistemas de ficheros
#     congelados tras una copia fallida? ¿disco, red y RNG VirtIO? ¿TRIM?
#   · Contenedores LXC: sistema, sin privilegios, nesting, ficheros .pve-ignore.
#
# SOLO LEE: no cambia nada. Ejecútalo como root en un nodo Proxmox VE.
# Uso:    ./comprueba-agentes.sh [VMID|CTID ...]     (sin argumentos, revisa todos)
# Salida: 0 = todo bien · 1 = hay avisos · 2 = error del script
#
# Proyecto Al día · https://github.com/diegogonzalez48/Al-Dia · CC BY-SA 4.0

set -u
LC_ALL=C
export LC_ALL

AVISOS=0
if [ -t 1 ]; then V=$'\e[32m'; A=$'\e[33m'; N=$'\e[0m'; else V=''; A=''; N=''; fi
ok()    { printf '    %s✔%s %s\n' "$V" "$N" "$*"; }
aviso() { printf '    %s⚠%s %s\n' "$A" "$N" "$*"; AVISOS=$((AVISOS + 1)); }
info()  { printf '    · %s\n' "$*"; }

command -v qm >/dev/null 2>&1 && command -v pct >/dev/null 2>&1 || { echo "Esto no es un nodo Proxmox VE (no encuentro qm ni pct)."; exit 2; }
[ "$(id -u)" -eq 0 ] || { echo "Ejecútalo como root."; exit 2; }

# Valor de una clave JSON sencilla ("clave":"valor") sin depender de jq.
json() { grep -o "\"$1\" *: *\"[^\"]*\"" | head -1 | sed 's/.*: *"\(.*\)"/\1/'; }
# Configuración actual (sin las instantáneas) de una VM o CT.
conf() { sed '/^\[/q' "$1"; }
quiero() { [ ${#ELEGIDOS[@]} -eq 0 ] && return 0; local x; for x in "${ELEGIDOS[@]}"; do [ "$x" = "$1" ] && return 0; done; return 1; }
ELEGIDOS=("$@")

# ---------------------------------------------------------------------------------------------------
echo "== Máquinas virtuales =="
for F in /etc/pve/qemu-server/*.conf; do
    [ -e "$F" ] || continue
    ID=$(basename "$F" .conf)
    quiero "$ID" || continue
    C=$(conf "$F")
    NOMBRE=$(printf '%s\n' "$C" | awk -F': ' '/^name:/ {print $2}')
    OST=$(printf '%s\n' "$C" | awk -F': ' '/^ostype:/ {print $2}')
    ESTADO=$(qm status "$ID" 2>/dev/null | awk '{print $2}')
    printf '\n  -- VM %s %s (%s, %s)\n' "$ID" "${NOMBRE:-}" "${OST:-?}" "${ESTADO:-?}"

    AG=$(printf '%s\n' "$C" | awk -F': ' '/^agent:/ {print $2}')
    case "$AG" in
        1|enabled=1*|1,*) ok "Agente QEMU activado en Proxmox ($AG)" ;;
        *) aviso "Agente QEMU desactivado: qm set $ID --agent enabled=1,fstrim_cloned_disks=1 (y apaga/enciende la VM)"; AG="" ;;
    esac

    # Hardware VirtIO
    SCSI=$(printf '%s\n' "$C" | awk -F': ' '/^scsihw:/ {print $2}')
    case "$SCSI" in virtio-scsi*) ok "Controladora $SCSI" ;; "") info "Sin controladora SCSI declarada" ;; *) aviso "Controladora $SCSI: mejor virtio-scsi-single" ;; esac
    if printf '%s\n' "$C" | grep -Eq '^(ide|sata)[0-9]+: [^,]*(vm|base)-[0-9]+-disk'; then
        aviso "Disco en IDE/SATA: lento. Instala antes el controlador VirtIO en el invitado y pásalo a SCSI"
    fi
    if printf '%s\n' "$C" | grep -Eq '^net[0-9]+: (e1000|e1000e|rtl8139|vmxnet3)'; then
        aviso "Red emulada (e1000/rtl8139): usa VirtIO (en Windows, con el controlador NetKVM instalado)"
    fi
    printf '%s\n' "$C" | grep -Eq '^scsi[0-9]+: [^,]*-disk-[^,]*.*discard=on' && ok "Discos con discard=on (TRIM libera espacio en el almacenamiento)"
    printf '%s\n' "$C" | grep -q '^rng0:' || info "Sin VirtIO RNG (opcional; necesario para arrancar por PXE con OVMF): qm set $ID --rng0 source=/dev/urandom"
    if printf '%s\n' "$C" | grep -q '^balloon: 0'; then info "Memoria fija (balloon: 0)"; fi

    [ "$ESTADO" = running ] || { info "Parada: no se puede preguntar al agente"; continue; }
    [ -n "$AG" ] || continue

    if ! timeout 10 qm guest cmd "$ID" ping >/dev/null 2>&1; then
        case "$OST" in
            win*) aviso "El agente no responde: instala virtio-win-guest-tools.exe y comprueba el servicio QEMU-GA" ;;
            *)    aviso "El agente no responde: apt/dnf install qemu-guest-agent y systemctl start qemu-guest-agent" ;;
        esac
        continue
    fi
    VER=$(timeout 10 qm guest cmd "$ID" info 2>/dev/null | json version)
    SO=$(timeout 10 qm guest cmd "$ID" get-osinfo 2>/dev/null | json pretty-name)
    ok "Agente respondiendo (qemu-ga ${VER:-?}) · ${SO:-sistema desconocido}"
    FS=$(timeout 10 qm guest cmd "$ID" fsfreeze-status 2>/dev/null | tr -d '"[:space:]')
    case "$FS" in
        thawed) ok "Sistemas de ficheros descongelados" ;;
        frozen) aviso "¡Sistemas de ficheros CONGELADOS! (copia interrumpida). Descongela: qm guest cmd $ID fsfreeze-thaw" ;;
        *) info "Estado de congelación: ${FS:-no disponible}" ;;
    esac
    IPS=$(timeout 10 qm guest cmd "$ID" network-get-interfaces 2>/dev/null | grep -o '"ip-address" *: *"[0-9.]*"' | sed 's/.*"\([0-9.]*\)"/\1/' | grep -v '^127\.' | tr '\n' ' ')
    [ -n "$IPS" ] && info "IPv4 según el agente: $IPS"
done

# ---------------------------------------------------------------------------------------------------
printf '\n== Contenedores LXC (no llevan agente: Proxmox habla directamente con ellos) ==\n'
for F in /etc/pve/lxc/*.conf; do
    [ -e "$F" ] || continue
    ID=$(basename "$F" .conf)
    quiero "$ID" || continue
    C=$(conf "$F")
    NOMBRE=$(printf '%s\n' "$C" | awk -F': ' '/^hostname:/ {print $2}')
    ESTADO=$(pct status "$ID" 2>/dev/null | awk '{print $2}')
    printf '\n  -- CT %s %s (%s)\n' "$ID" "${NOMBRE:-}" "${ESTADO:-?}"

    if printf '%s\n' "$C" | grep -q '^unprivileged: 1'; then ok "Sin privilegios"
    else aviso "Privilegiado: el root del contenedor es el root del nodo. Mejor recrearlo sin privilegios (copia y restauración con --unprivileged 1)"; fi
    if printf '%s\n' "$C" | grep -Eq '^features:.*nesting=1'; then ok "nesting=1 (systemd moderno funciona bien)"
    else info "Sin nesting: las distribuciones nuevas con systemd pueden dar avisos (pct set $ID --features nesting=1)"; fi

    [ "$ESTADO" = running ] || { info "Parado"; continue; }
    SO=$(timeout 10 pct exec "$ID" -- sh -c '. /etc/os-release 2>/dev/null; echo "$PRETTY_NAME"' 2>/dev/null)
    info "Sistema: ${SO:-desconocido}"
    IGN=$(timeout 10 pct exec "$ID" -- sh -c 'ls -a /etc 2>/dev/null | grep "^\.pve-ignore\." | tr "\n" " "' 2>/dev/null)
    [ -n "$IGN" ] && info "Ficheros que Proxmox no sobrescribe al arrancar: $IGN"
    if timeout 10 pct exec "$ID" -- sh -c 'command -v chronyd || command -v ntpd || systemctl is-active -q systemd-timesyncd' >/dev/null 2>&1; then
        info "Hay un servicio de hora dentro: innecesario en un contenedor (usa el reloj del nodo)"
    fi
done

# ---------------------------------------------------------------------------------------------------
printf '\n== Resumen ==\n'
if [ "$AVISOS" -eq 0 ]; then ok "Sin avisos"; exit 0
else printf '    %s%d aviso(s)%s\n' "$A" "$AVISOS" "$N"; exit 1; fi
