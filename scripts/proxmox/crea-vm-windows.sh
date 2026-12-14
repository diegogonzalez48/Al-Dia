#!/usr/bin/env bash
# crea-vm-windows.sh — Crea en Proxmox VE 9 una VM lista para instalar Windows 11 (26H2) o Windows Server 2025
# con lo que piden: UEFI (OVMF) con Secure Boot y certificados 2023, TPM 2.0, VirtIO SCSI, red VirtIO,
# agente QEMU y la ISO de controladores VirtIO montada como segundo CD.
#
# Por defecto SOLO MUESTRA las órdenes (simulación). Para crearla de verdad, añade --aplica.
#
# Ejemplos:
#   ./crea-vm-windows.sh --tipo win11  --vmid 201 --nombre win11-01 --iso Win11_26H2_Spanish_x64.iso
#   ./crea-vm-windows.sh --tipo ws2025 --vmid 110 --nombre dc01 --vlan 10 --ram 6144 --aplica
#
# Proyecto Al día · https://github.com/diegogonzalez48/Al-Dia · CC BY-SA 4.0

set -euo pipefail

TIPO=win11 VMID="" NOMBRE="" ISO="" VIRTIO="virtio-win.iso"
ALMACEN="local-lvm" ALMACEN_ISO="local" PUENTE="vmbr0" VLAN="" RAM="" NUCLEOS=2 DISCO="" CPU="x86-64-v2-AES"
APLICA=0

ayuda() { sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; cat <<'EOF'

Opciones:
  --tipo win11|ws2025   Windows 11 (por defecto) o Windows Server 2025
  --vmid N              Identificador de la VM (obligatorio)
  --nombre TEXTO        Nombre de la VM (por defecto, el tipo)
  --iso FICHERO         ISO de Windows ya subida a ALMACEN_ISO (obligatoria)
  --virtio FICHERO      ISO de controladores VirtIO (por defecto virtio-win.iso)
  --almacen NOMBRE      Almacenamiento de los discos (por defecto local-lvm)
  --almacen-iso NOMBRE  Almacenamiento de las ISO (por defecto local)
  --puente vmbrN        Puente de red (por defecto vmbr0)
  --vlan N              Etiqueta VLAN (si el puente es VLAN-aware)
  --ram MB              Memoria (por defecto 4096 en win11 y 4096 en ws2025)
  --nucleos N           Núcleos (por defecto 2)
  --disco GB            Disco del sistema (por defecto 64 en win11 y 48 en ws2025)
  --cpu TIPO            Tipo de CPU (por defecto x86-64-v2-AES; «host» solo si todos los nodos son iguales)
  --aplica              Crear de verdad (sin esto, solo se muestran las órdenes)
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --tipo) TIPO=$2; shift 2 ;;
        --vmid) VMID=$2; shift 2 ;;
        --nombre) NOMBRE=$2; shift 2 ;;
        --iso) ISO=$2; shift 2 ;;
        --virtio) VIRTIO=$2; shift 2 ;;
        --almacen) ALMACEN=$2; shift 2 ;;
        --almacen-iso) ALMACEN_ISO=$2; shift 2 ;;
        --puente) PUENTE=$2; shift 2 ;;
        --vlan) VLAN=$2; shift 2 ;;
        --ram) RAM=$2; shift 2 ;;
        --nucleos) NUCLEOS=$2; shift 2 ;;
        --disco) DISCO=$2; shift 2 ;;
        --cpu) CPU=$2; shift 2 ;;
        --aplica) APLICA=1; shift ;;
        -h|--help) ayuda; exit 0 ;;
        *) echo "Opción desconocida: $1 (usa --help)"; exit 2 ;;
    esac
done

case "$TIPO" in
    win11)  : "${RAM:=4096}" "${DISCO:=64}" "${NOMBRE:=win11}" ;;
    ws2025) : "${RAM:=4096}" "${DISCO:=48}" "${NOMBRE:=ws2025}" ;;
    *) echo "--tipo debe ser win11 o ws2025"; exit 2 ;;
esac
[ -n "$VMID" ] || { echo "Falta --vmid"; exit 2; }
[ -n "$ISO" ]  || { echo "Falta --iso (sube antes la ISO a $ALMACEN_ISO)"; exit 2; }
[[ "$VMID" =~ ^[0-9]+$ ]] || { echo "--vmid debe ser un número"; exit 2; }
[[ "$NOMBRE" =~ ^[A-Za-z0-9.-]+$ ]] || { echo "--nombre solo admite letras, números, punto y guion"; exit 2; }
case "$CPU" in kvm64|qemu64|x86-64-v1) echo "CPU $CPU: sin SSE4.2/POPCNT, Windows 11 24H2+ y Server 2025 no arrancan"; exit 2 ;; esac
[ "$TIPO" = win11 ] && [ "$RAM" -lt 4096 ] && echo "Aviso: Windows 11 pide al menos 4 GB (4096 MB)."
[ "$TIPO" = win11 ] && [ "$DISCO" -lt 64 ] && echo "Aviso: Windows 11 pide al menos 64 GB de disco."

RED="virtio,bridge=$PUENTE${VLAN:+,tag=$VLAN}"

# ostype win11 = «Windows 11/2022/2025» en Proxmox VE: activa los ajustes de Hyper-V (enlightenments) adecuados.
ORDENES=(
  "qm create $VMID --name $NOMBRE --ostype win11 --machine q35 --bios ovmf \
--cpu $CPU --sockets 1 --cores $NUCLEOS --memory $RAM --balloon 0 \
--scsihw virtio-scsi-single --agent enabled=1 --tablet 1 --net0 $RED"
  # Disco EFI nuevo: Proxmox VE 9.1.5+ lo crea con los certificados Microsoft 2023 (marca ms-cert=2023k).
  "qm set $VMID --efidisk0 $ALMACEN:1,efitype=4m,pre-enrolled-keys=1"
  "qm set $VMID --tpmstate0 $ALMACEN:1,version=v2.0"
  "qm set $VMID --scsi0 $ALMACEN:$DISCO,iothread=1,discard=on,ssd=1"
  "qm set $VMID --ide2 $ALMACEN_ISO:iso/$ISO,media=cdrom --ide0 $ALMACEN_ISO:iso/$VIRTIO,media=cdrom"
  "qm set $VMID --boot 'order=scsi0;ide2'"
)

echo "== VM $VMID ($TIPO) · $NOMBRE · ${RAM} MB · $NUCLEOS núcleos · ${DISCO} GB · CPU $CPU · red $RED"
if [ $APLICA = 0 ]; then
    echo "Simulación: estas son las órdenes. Añade --aplica para ejecutarlas en este nodo."
    for o in "${ORDENES[@]}"; do echo "  $o"; done
    exit 0
fi

command -v qm >/dev/null || { echo "No encuentro «qm»: ejecútalo en un nodo Proxmox VE."; exit 2; }
[ "$(id -u)" -eq 0 ] || { echo "Ejecútalo como root."; exit 2; }
if qm status "$VMID" >/dev/null 2>&1; then echo "Ya existe la VM $VMID."; exit 2; fi
for f in "$ISO" "$VIRTIO"; do
    pvesm list "$ALMACEN_ISO" --content iso 2>/dev/null | grep -q "iso/$f" || { echo "No encuentro iso/$f en $ALMACEN_ISO."; exit 2; }
done

for o in "${ORDENES[@]}"; do echo "+ $o"; eval "$o"; done
echo
qm config "$VMID" | grep -E '^(bios|cpu|efidisk0|tpmstate0|scsi0|net0|agent|machine|ostype):'
cat <<EOF

Siguiente paso: arranca la VM (qm start $VMID), abre la consola y, en «¿Dónde quieres instalar Windows?»,
pulsa «Cargar controlador» → CD de VirtIO → vioscsi\\$( [ "$TIPO" = win11 ] && echo w11 || echo 2k25 )\\amd64.
EOF
