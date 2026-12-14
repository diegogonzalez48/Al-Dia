#!/usr/bin/env bash
# comprueba-zfs.sh — Salud de los pools ZFS de un nodo Proxmox VE / PBS y bloqueos de VM y CT.
#   · Cada pool: estado, errores de lectura/escritura/checksum, ficheros dañados, último scrub, espacio.
#   · Cada disco de los pools: SMART (si está smartctl).
#   · VM y CT bloqueados («lock:») y si hay alguna tarea en marcha que lo explique.
#
# SOLO LEE: no cambia nada. Ejecútalo como root.
# Uso:    sudo ./comprueba-zfs.sh
# Salida: 0 = todo bien · 1 = hay avisos · 2 = error del script
#
# Proyecto Al día · https://github.com/diegogonzalez48/Al-Dia · CC BY-SA 4.0

set -u
LC_ALL=C
export LC_ALL

AVISOS=0
if [ -t 1 ]; then V=$'\e[32m'; A=$'\e[33m'; R=$'\e[31m'; N=$'\e[0m'; else V=''; A=''; R=''; N=''; fi
ok()    { printf '  %s✔%s %s\n' "$V" "$N" "$*"; }
aviso() { printf '  %s⚠%s %s\n' "$A" "$N" "$*"; AVISOS=$((AVISOS + 1)); }
malo()  { printf '  %s✖%s %s\n' "$R" "$N" "$*"; AVISOS=$((AVISOS + 1)); }
info()  { printf '  · %s\n' "$*"; }

command -v zpool >/dev/null 2>&1 || { echo "No encuentro zpool: este equipo no usa ZFS."; exit 2; }
[ "$(id -u)" -eq 0 ] || { echo "Ejecútalo como root."; exit 2; }

AHORA=$(date +%s)
POOLS=$(zpool list -H -o name 2>/dev/null)
[ -n "$POOLS" ] || { echo "No hay pools ZFS importados."; exit 0; }

for P in $POOLS; do
    printf '\n== Pool %s ==\n' "$P"
    SALUD=$(zpool list -H -o health "$P")
    CAP=$(zpool list -H -o capacity "$P" | tr -d '%')
    TAM=$(zpool list -H -o size "$P")
    case "$SALUD" in
        ONLINE)   ok "Estado ONLINE · $TAM · ${CAP}% ocupado" ;;
        DEGRADED) aviso "Estado DEGRADED: un disco del espejo/RAIDZ falla; el pool sigue funcionando. Sustitúyelo (zpool replace)" ;;
        SUSPENDED) malo "Estado SUSPENDED: ZFS ha parado la E/S (disco desaparecido). Las VM de este pool están colgadas" ;;
        *)        malo "Estado $SALUD: el pool no es utilizable. Mira «zpool status -v $P»" ;;
    esac
    [ "${CAP:-0}" -ge 80 ] 2>/dev/null && aviso "Más del 80 % ocupado: ZFS se vuelve lento y las instantáneas pueden fallar"

    # Discos del pool sin redundancia (un único vdev de un solo disco)
    if zpool status "$P" | grep -Eq '^\s+(mirror|raidz|draid)'; then
        info "Con redundancia (espejo/RAIDZ/dRAID)"
    else
        info "SIN redundancia: ZFS detecta los datos dañados, pero no puede repararlos (solo los metadatos, que guarda dos veces). Copia en PBS imprescindible"
    fi

    # Errores por disco: columnas READ WRITE CKSUM distintas de 0
    while read -r disco estado errores; do
        [ -n "$disco" ] || continue
        aviso "$disco ($estado) con errores: $errores — revisa SMART y cables; «zpool clear $P» solo cuando lo hayas arreglado"
    done < <(zpool status -P "$P" | awk '$1 ~ /^\// && ($3!="0" || $4!="0" || $5!="0") {print $1" "$2" R="$3" W="$4" C="$5}')
    if zpool status -v "$P" | grep -q 'Permanent errors'; then
        malo "Hay ficheros/volúmenes con daños PERMANENTES (los lista «zpool status -v $P»): restáuralos desde la copia"
    fi

    # Scrub / resilver
    LINEA=$(zpool status "$P" | sed -n 's/^ *scan: //p')
    case "$LINEA" in
        *"in progress"*) info "En curso: $LINEA" ;;
        "none requested"|"") aviso "Nunca se ha hecho un scrub: zpool scrub $P" ;;
        *)
            info "Último: $LINEA"
            FECHA=$(printf '%s' "$LINEA" | sed -n 's/.* on \(.*\)$/\1/p')
            if [ -n "$FECHA" ] && T=$(date -d "$FECHA" +%s 2>/dev/null); then
                DIAS=$(( (AHORA - T) / 86400 ))
                if [ "$DIAS" -gt 40 ]; then aviso "Último scrub hace $DIAS días (Proxmox lo programa cada mes; ¿está el cron?)"
                else ok "Último scrub hace $DIAS días"; fi
            fi
            ;;
    esac

    # SMART de cada disco del pool
    if command -v smartctl >/dev/null 2>&1; then
        while read -r part; do
            [ -n "$part" ] || continue
            dev=$(lsblk -no pkname "$part" 2>/dev/null | head -1)
            dev=${dev:+/dev/$dev}; dev=${dev:-$part}
            RES=$(smartctl -H "$dev" 2>/dev/null | grep -Ei 'overall-health|SMART Health Status' | sed 's/.*: *//')
            REUB=$(smartctl -A "$dev" 2>/dev/null | awk '$2 ~ /Reallocated_Sector_Ct|Current_Pending_Sector|Offline_Uncorrectable/ && $10+0>0 {printf "%s=%s ", $2, $10}')
            case "$RES" in
                PASSED|OK) if [ -n "$REUB" ]; then aviso "$dev SMART $RES pero con sectores malos: $REUB— prepara el cambio"; else ok "$dev SMART $RES"; fi ;;
                "") info "$dev: SMART no disponible" ;;
                *) malo "$dev SMART $RES — cámbialo ya" ;;
            esac
        done < <(zpool status -LP "$P" | awk '$1 ~ /^\/dev\// {print $1}')
    else
        info "Instala smartmontools para ver el SMART de los discos"
    fi
done

# ---------------------------------------------------------------------------------------------------
if [ -d /etc/pve ]; then
    printf '\n== VM y CT bloqueados ==\n'
    TAREAS=$(ps -eo args 2>/dev/null | grep -E 'vzdump|qmigrate|pct (migrate|move)|qm (migrate|disk move|clone|snapshot|rollback)|task UPID' | grep -v grep)
    HAY=0
    for F in /etc/pve/qemu-server/*.conf /etc/pve/lxc/*.conf; do
        [ -e "$F" ] || continue
        L=$(sed '/^\[/q' "$F" | awk -F': ' '/^lock:/ {print $2}')
        [ -n "$L" ] || continue
        HAY=1
        ID=$(basename "$F" .conf)
        case "$F" in */lxc/*) T=CT; ORD="pct unlock $ID" ;; *) T=VM; ORD="qm unlock $ID" ;; esac
        if printf '%s\n' "$TAREAS" | grep -qw "$ID"; then
            info "$T $ID bloqueada ($L), pero hay una tarea en marcha con ese ID: espera a que termine"
        else
            aviso "$T $ID bloqueada ($L) sin ninguna tarea en marcha: comprueba el registro de tareas y, si nada la usa, $ORD"
        fi
    done
    [ $HAY = 0 ] && ok "Ninguna VM ni CT bloqueado"
fi

printf '\n== Resumen ==\n'
if [ "$AVISOS" -eq 0 ]; then ok "Sin avisos"; exit 0
else printf '  %s%d aviso(s)%s\n' "$A" "$AVISOS" "$N"; exit 1; fi
