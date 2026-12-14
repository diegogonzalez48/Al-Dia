#!/usr/bin/env bash
# comprueba-nodo.sh — ¿Sirve este equipo para Proxmox VE 9, Proxmox Backup Server 4 o TrueNAS 27?
# ¿Y sus VM Windows están bien configuradas?
#
# SOLO LEE: no cambia nada. Funciona en cualquier Linux (un Debian, un live USB, un nodo Proxmox o PBS);
# en un nodo Proxmox VE revisa además las VM Windows (TPM, certificados de Secure Boot 2023, agente...).
#
# Uso:   sudo ./comprueba-nodo.sh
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
titulo() { printf '\n== %s ==\n' "$*"; }
tiene() { command -v "$1" >/dev/null 2>&1; }

[ "$(uname -s)" = Linux ] || { echo "Este script es para Linux."; exit 2; }
[ "$(id -u)" -eq 0 ] || echo "(Sin root: algunas comprobaciones —dmidecode, smartctl, qm— se saltarán.)"

# ---------------------------------------------------------------------------------------------------
titulo "Procesador"
FLAGS=$(grep -m1 '^flags' /proc/cpuinfo 2>/dev/null | cut -d: -f2-)
MODELO=$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null | cut -d: -f2- | sed 's/^ *//')
NUCLEOS=$(grep -c '^processor' /proc/cpuinfo 2>/dev/null)
info "${MODELO:-desconocido} · ${NUCLEOS:-?} hilos · $(uname -m)"
flag() { case " $FLAGS " in *" $1 "*) return 0 ;; *) return 1 ;; esac; }

if [ "$(uname -m)" != x86_64 ]; then
    aviso "No es x86-64: Proxmox VE en Arm (Armv9-A) existe, pero PBS y TrueNAS solo son x86-64."
fi

if flag vmx || flag svm; then
    ok "Virtualización por hardware (Intel VT-x / AMD-V) disponible"
elif grep -qw hypervisor /proc/cpuinfo 2>/dev/null; then
    aviso "Estás dentro de una VM sin virtualización anidada: Proxmox VE instalará, pero sus VM irán sin KVM."
else
    malo "Sin VT-x/AMD-V (o desactivado en la BIOS/UEFI): Proxmox VE no podrá arrancar VM con KVM."
fi

# Niveles de la arquitectura x86-64 (los usan Windows y RHEL/AlmaLinux para decidir si arrancan).
NIVEL=1
if flag cx16 && flag lahf_lm && flag popcnt && flag sse4_1 && flag sse4_2 && flag ssse3; then NIVEL=2; fi
if [ $NIVEL = 2 ] && flag avx && flag avx2 && flag bmi1 && flag bmi2 && flag f16c && flag fma && flag movbe; then NIVEL=3; fi
if [ $NIVEL = 3 ] && flag avx512f && flag avx512bw && flag avx512cd && flag avx512dq && flag avx512vl; then NIVEL=4; fi
case $NIVEL in
    1) malo "x86-64-v1: Windows 11 24H2+/26H2 y Windows Server 2025 NO arrancan (piden SSE4.2 y POPCNT), ni AlmaLinux/RHEL 10" ;;
    2) ok "x86-64-v2: válido para Windows 11 26H2, Windows Server 2025 y AlmaLinux 10 (ISO x86_64_v2)"
       aviso "Sin AVX2 (x86-64-v3): RHEL 10 y la ISO normal de AlmaLinux 10 no arrancan; usa la variante x86_64_v2" ;;
    3) ok "x86-64-v3 (AVX2): válido para todos los sistemas del curso" ;;
    4) ok "x86-64-v4 (AVX-512): válido para todos los sistemas del curso" ;;
esac
if flag aes; then ok "AES-NI: cifrado rápido (ZFS cifrado, PBS, VPN)"; else aviso "Sin AES-NI: el cifrado de ZFS y de las copias de PBS será lento"; fi

IOMMU=$(find /sys/kernel/iommu_groups -mindepth 1 -maxdepth 1 2>/dev/null | wc -l)
if [ "$IOMMU" -gt 0 ]; then ok "IOMMU activo ($IOMMU grupos): se puede pasar PCIe a las VM (VT-d/AMD-Vi)"
else info "IOMMU no activo: sin paso de PCIe a VM (actívalo en la BIOS si lo necesitas; no es imprescindible)"; fi

# ---------------------------------------------------------------------------------------------------
titulo "Memoria"
MEM_GB=$(awk '/MemTotal/ {printf "%d", ($2/1024/1024)+0.5}' /proc/meminfo)
info "${MEM_GB} GB de RAM"
if [ "$MEM_GB" -lt 8 ]; then
    malo "Menos de 8 GB: TrueNAS 27 pide 8 GB; PBS recomienda 4 GB + 1 GB por TB; Proxmox VE, 2 GB + lo de las VM"
elif [ "$MEM_GB" -lt 16 ]; then
    aviso "Entre 8 y 16 GB: suficiente para aprender; justo para Windows Server 2025 + Windows 11 + ZFS a la vez"
else
    ok "16 GB o más"
fi
if compgen -G '/sys/devices/system/edac/mc/mc*' >/dev/null; then
    ok "Memoria con ECC detectada (EDAC): muy recomendable para ZFS y para un servidor de copias"
else
    info "No se detecta ECC (o el controlador EDAC no está cargado): recomendable en TrueNAS y PBS, no obligatoria"
fi

# ---------------------------------------------------------------------------------------------------
titulo "Firmware y arranque"
if [ -d /sys/firmware/efi ]; then
    ok "Arrancado en modo UEFI"
    if tiene mokutil; then
        SB=$(mokutil --sb-state 2>/dev/null | head -1)
        info "Secure Boot del equipo: ${SB:-desconocido}"
    fi
else
    aviso "Arrancado en modo BIOS (legacy): Proxmox VE y PBS funcionan, pero sin Secure Boot en el anfitrión"
fi
if tiene dmidecode && [ "$(id -u)" -eq 0 ]; then
    FECHA=$(dmidecode -s bios-release-date 2>/dev/null | head -1)
    PLACA=$(dmidecode -s baseboard-product-name 2>/dev/null | head -1)
    info "Placa: ${PLACA:-?} · BIOS/UEFI del ${FECHA:-?}"
    ANYO=${FECHA##*/}
    if [ -n "$ANYO" ] && [ "$ANYO" -eq "$ANYO" ] 2>/dev/null && [ "$ANYO" -lt 2016 ]; then
        aviso "Firmware anterior a 2016: comprueba si hay versión nueva y que el fabricante aún dé soporte"
    fi
fi

# ---------------------------------------------------------------------------------------------------
titulo "Controladoras de disco"
if tiene lspci; then
    while IFS= read -r slot; do
        [ -n "$slot" ] || continue
        DESC=$(lspci -s "$slot" 2>/dev/null | cut -d' ' -f2-)
        DRV=$(basename "$(readlink -f "/sys/bus/pci/devices/0000:$slot/driver" 2>/dev/null)" 2>/dev/null)
        case "$DRV" in
            megaraid_sas)
                malo "$DESC [$DRV] — RAID por hardware: ZFS, Ceph y TrueNAS no lo admiten; hay regresiones con núcleos 6.17/7.0 y firmware antiguo (H330, SAS3008/3508). Pásala a modo HBA/IT si puede; si no, fija el núcleo que funcione" ;;
            hpsa|smartpqi|aacraid)
                aviso "$DESC [$DRV] — controladora RAID: ponla en modo HBA (passthrough) para ZFS/TrueNAS" ;;
            mpt3sas|mpt2sas)
                ok "$DESC [$DRV] — HBA en modo IT: la opción recomendada para ZFS, PBS y TrueNAS" ;;
            ahci|nvme)
                ok "$DESC [$DRV]" ;;
            "")
                info "$DESC [sin controlador cargado]" ;;
            *)
                info "$DESC [$DRV]" ;;
        esac
    done < <(lspci -D 2>/dev/null | awk '/SATA|SAS|RAID|Non-Volatile|SCSI storage/ {sub(/^0000:/, "", $1); print $1}')
else
    info "Sin lspci (instala pciutils) para revisar las controladoras"
fi

titulo "Discos"
if tiene lsblk; then
    while read -r nombre rota tam modelo; do
        [ -n "$nombre" ] || continue
        case "$nombre" in loop*|sr*|zd*|ram*|zram*) continue ;; esac
        if [ "$rota" = 1 ]; then tipo="HDD"; else tipo="SSD/NVMe"; fi
        info "$nombre · $tam · $tipo · ${modelo:-?}"
    done < <(lsblk -dn -o NAME,ROTA,SIZE,MODEL 2>/dev/null)
    if lsblk -dn -o ROTA,TYPE 2>/dev/null | awk '$2=="disk"' | grep -q '^ *1'; then
        aviso "Hay discos mecánicos: en PBS, la verificación y la recolección de basura serán lentas (usa SSD o un «special device» ZFS en espejo); en TrueNAS evita los SMR"
    fi
fi

# ---------------------------------------------------------------------------------------------------
titulo "Tarjetas de red"
for dev in /sys/class/net/*; do
    IF=${dev##*/}
    [ -e "$dev/device" ] || continue        # salta lo, puentes, tap, veth...
    DRV=$(basename "$(readlink -f "$dev/device/driver" 2>/dev/null)" 2>/dev/null)
    case "$DRV" in
        e1000e)
            aviso "$IF [$DRV] Intel I217/I219/82579 integrada: conocida por «Detected Hardware Unit Hang». Si pasa: desactiva EEE (ethtool --set-eee $IF eee off) y los offloads TSO/GSO, o usa una tarjeta PCIe" ;;
        igc)
            aviso "$IF [$DRV] Intel I225/I226: fallos con algunos núcleos (puertos que desaparecen, PCIe passthrough). Actualiza el firmware NVM y prueba el núcleo antes de fijarlo" ;;
        r8169|r8168)
            aviso "$IF [$DRV] Realtek: funciona, pero con cortes bajo carga en algunos modelos. Para un servidor, mejor Intel o Broadcom" ;;
        netxen_nic|qlcnic)
            aviso "$IF [$DRV] QLogic/NetXen (p. ej. HP NC375T): en Proxmox VE 9 el paquete firmware-netxen choca con pve-firmware. Pruébala antes de migrar o cámbiala" ;;
        bnx2|tg3|bnx2x|bnxt_en|ixgbe|i40e|ice|igb|e1000|mlx4_core|mlx5_core|virtio_net)
            ok "$IF [$DRV]" ;;
        *)
            info "$IF [${DRV:-?}]" ;;
    esac
done

# ---------------------------------------------------------------------------------------------------
titulo "Gráficas"
if tiene lspci; then
    lspci 2>/dev/null | grep -Ei 'VGA|3D controller|Display' | while IFS= read -r l; do
        info "${l#* }"
        case "$l" in
            *NVIDIA*) aviso "NVIDIA: TrueNAS 25.10+ y 27 solo traen el controlador abierto (Turing, serie GTX 16/RTX 20, o más nueva). Pascal, Maxwell y Volta ya no funcionan" ;;
            *Matrox*|*ASPEED*) ok "Gráfica de la BMC (servidor): suficiente para la consola" ;;
        esac
    done
fi

# ---------------------------------------------------------------------------------------------------
titulo "Sistema"
info "Núcleo: $(uname -r)"
if [ -r /etc/os-release ]; then . /etc/os-release; info "Sistema: ${PRETTY_NAME:-?}"; fi

if tiene pveversion; then
    ok "Nodo Proxmox VE: $(pveversion 2>/dev/null)"
    if tiene proxmox-boot-tool; then
        FIJO=$(proxmox-boot-tool kernel list 2>/dev/null | sed -n '/[Pp]inned/,$p' | sed -n '2p')
        [ -n "$FIJO" ] && aviso "Núcleo fijado (pin): $FIJO — recuerda quitarlo (proxmox-boot-tool kernel unpin) cuando el problema se arregle"
    fi
fi
if tiene proxmox-backup-manager; then
    ok "Proxmox Backup Server: $(proxmox-backup-manager versions 2>/dev/null | head -1)"
fi

# ---------------------------------------------------------------------------------------------------
# VM Windows en un nodo Proxmox VE
if tiene qm && [ "$(id -u)" -eq 0 ]; then
    titulo "VM Windows en este nodo"
    HAY=0
    for CONF in /etc/pve/qemu-server/*.conf; do
        [ -e "$CONF" ] || continue
        VMID=$(basename "$CONF" .conf)
        # Solo la configuración actual (lo que hay antes de la primera instantánea [nombre]).
        C=$(sed '/^\[/q' "$CONF")
        OST=$(printf '%s\n' "$C" | awk -F': ' '/^ostype:/ {print $2}')
        case "$OST" in win*) ;; *) continue ;; esac
        HAY=1
        NOMBRE=$(printf '%s\n' "$C" | awk -F': ' '/^name:/ {print $2}')
        echo "  -- VM $VMID ${NOMBRE:-} ($OST)"
        CPU=$(printf '%s\n' "$C" | awk -F': ' '/^cpu:/ {print $2}' | cut -d, -f1)
        case "${CPU:-x86-64-v2-AES}" in
            kvm64|qemu64|kvm32|qemu32|x86-64-v1)
                malo "    CPU «$CPU»: sin SSE4.2/POPCNT; Windows 11 24H2+ y Server 2025 no arrancan. Usa x86-64-v2-AES o host" ;;
            *) ok "    CPU ${CPU:-x86-64-v2-AES (por defecto)}" ;;
        esac
        if printf '%s\n' "$C" | grep -q '^bios: ovmf'; then
            EFI=$(printf '%s\n' "$C" | awk -F': ' '/^efidisk0:/ {print $2}')
            if [ -z "$EFI" ]; then malo "    UEFI sin disco EFI: los ajustes (Secure Boot) no se guardan"
            elif printf '%s' "$EFI" | grep -q 'ms-cert=2023k'; then ok "    Disco EFI con los certificados Microsoft 2023 completos (ms-cert=2023k)"
            elif printf '%s' "$EFI" | grep -q 'pre-enrolled-keys=1'; then
                aviso "    Disco EFI sin ms-cert=2023k: faltan certificados de Secure Boot 2023. Apaga la VM (si usa BitLocker, suspéndelo antes) y ejecuta: qm enroll-efi-keys $VMID"
            else aviso "    Disco EFI sin claves pre-cargadas: Secure Boot no está activo"; fi
        else
            [ "$OST" = win11 ] && malo "    BIOS SeaBIOS: Windows 11/Server 2025 necesitan UEFI (OVMF) + TPM"
        fi
        if printf '%s\n' "$C" | grep -q '^tpmstate0:.*version=v2.0'; then ok "    TPM 2.0 virtual"
        elif [ "$OST" = win11 ]; then malo "    Sin TPM 2.0: Windows 11 no se instala y BitLocker no funciona"; fi
        if printf '%s\n' "$C" | grep -Eq '^agent: (1|enabled=1)'; then ok "    Agente QEMU activado (apagado limpio, IP en el resumen, copias coherentes)"
        else aviso "    Agente QEMU desactivado: qm set $VMID --agent enabled=1 (e instala qemu-ga en Windows)"; fi
        if printf '%s\n' "$C" | grep -Eq '^(ide|sata)[0-9]+: [^,]*vm-[0-9]+-disk'; then
            aviso "    Disco en IDE/SATA: lento. Pasa a VirtIO SCSI (instala antes el controlador vioscsi en Windows)"
        fi
        MAQ=$(printf '%s\n' "$C" | awk -F': ' '/^machine:/ {print $2}')
        case "$MAQ" in
            *11.0|*11.0+pve1) aviso "    Máquina $MAQ: congelaciones con VBS y CPU host en Intel; cambia a 11.0+pve2 (con la VM apagada)" ;;
            "") info "    Tipo de máquina sin fijar" ;;
            *) info "    Máquina $MAQ" ;;
        esac
    done
    [ $HAY = 0 ] && info "No hay VM con ostype Windows en este nodo"
fi

# ---------------------------------------------------------------------------------------------------
titulo "Resumen"
if [ "$AVISOS" -eq 0 ]; then ok "Sin avisos"; exit 0
else printf '  %s%d aviso(s)%s: revísalos antes de instalar o de actualizar el núcleo\n' "$A" "$AVISOS" "$N"; exit 1; fi
