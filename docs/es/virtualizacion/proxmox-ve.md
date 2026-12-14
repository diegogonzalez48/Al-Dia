# 🟡 Proxmox VE 9.3: formación

!!! abstract "En 1 minuto"
    **Proxmox VE** es un Debian que trae dos formas de virtualizar: **máquinas virtuales** (KVM/QEMU, para
    cualquier sistema) y **contenedores LXC** (solo Linux, mucho más ligeros). Se gestiona desde la web
    `https://IP:8006`, con la orden `qm` (VM) y `pct` (contenedores) o por API. Las **plantillas** de los
    contenedores se descargan con `pveam`; **`pveam update` solo actualiza la lista de plantillas**: los
    contenedores que ya tienes se actualizan por dentro, cada uno con su gestor de paquetes.

!!! info "Antes de empezar"
    - Hardware y problemas con tarjetas antiguas: [Hardware mínimo y controladores antiguos](hardware.md).
    - Repositorios sin suscripción y actualizaciones: [Proxmox VE 8 y 9](../plataformas/proxmox.md).
    - Windows en las VM: [Windows 11 y Server 2025 en Proxmox](windows-proxmox.md).
    - Agente QEMU y VirtIO en Linux, Windows y contenedores: [Guest additions](agente-invitados.md).
    - Un pool ZFS por disco, averías, bloqueos y cambio de disco: [Discos ZFS independientes](zfs-discos.md).

## Qué hay de nuevo en la 9.3 (25/11/2026)

- Base **Debian 13.8**, núcleo **7.0** (7.3 opcional), QEMU 11.1, LXC 7.0 y ZFS 2.4.
- Vista **SAN** para LVM compartido y *multipath* de todo el clúster (iSCSI, Fibre Channel, NVMe over Fabrics).
- Instantáneas como cadenas de volúmenes, ya aptas para producción, sobre **LVM grueso** (también compartido).
- **Identificador único** para cada VM y contenedor, que se mantiene en migraciones y restauraciones.
- **Modo de mantenimiento de HA** desde la web y reglas de afinidad negativa.
- El cortafuegos con **nftables** (`proxmox-firewall`) sale de la fase de pruebas, pero aún hay que activarlo a
  mano; por defecto sigue el de iptables.
- Ceph Tentacle 20.2 por defecto; Ceph Umbrella 21.2 en pruebas.

!!! warning "Cambios que pueden romper cosas al pasar a la 9.3"
    - La validación de las reglas del cortafuegos es **más estricta**: reglas que antes se ignoraban ahora se
      aplican y pueden cortar tráfico. Tras actualizar, busca avisos de reglas saltadas en el registro.
    - Si cambias de iptables a nftables, hay que **reiniciar las VM** en marcha.
    - Ampliar un LUN iSCSI ya existente obliga a volver a escanearlo a mano.
    - No te dejará restaurar la copia de una VM sobre otra VM distinta sin `allow-identity-mismatch`.

## 1. Instalación

1. Descarga la ISO de <https://www.proxmox.com/en/downloads> y **comprueba el SHA-256** con el que publica la
   misma página (`sha256sum proxmox-ve_9.3-1.iso`).
2. Grábala en un USB (`dd`, balenaEtcher o Rufus en modo DD). En la BIOS/UEFI: **VT-x/AMD-V activado**, y
   VT-d/AMD-Vi si quieres pasar tarjetas PCIe a las VM.
3. Durante el instalador:
    - **Disco**: sin RAID por hardware, elige **ZFS (RAID1)** con dos discos; con un solo disco, `ext4` o
      `xfs` (crea `local` y `local-lvm`).
    - **Red**: IP fija, puerta de enlace, DNS y un **FQDN** de verdad (p. ej. `pve01.empresa.lab`). Desde la
      9.3, el instalador ya permite poner la **VLAN de gestión**.
    - **Contraseña de root** larga y un correo que leas: ahí llegarán los avisos.
4. Entra en `https://192.168.150.10:8006` (convención del aula), usuario `root`, dominio **Linux PAM**.
5. Configura los **repositorios sin suscripción** y actualiza con `apt dist-upgrade`
   ([cómo hacerlo](../plataformas/proxmox.md)). El aviso «No valid subscription» es normal.

## 2. Bastionado después de instalar

| Medida | Cómo | Por qué |
| --- | --- | --- |
| **2FA** para `root@pam` | *Datacenter → Permissions → Two Factor* (TOTP o WebAuthn/passkey) | La web de gestión es la llave de todas las VM |
| Un usuario por persona | *Datacenter → Permissions → Users* (dominio `pve`) + grupo con el rol mínimo (`PVEVMUser`, `PVEAdmin`...) | Saber quién hizo qué; no compartir `root` |
| **Tokens de API** para scripts | *API Tokens*, con *Privilege Separation* y solo los permisos necesarios | Un token se revoca sin cambiar contraseñas |
| Cortafuegos | *Datacenter → Firewall*: primero una regla que permita **8006 y 22 desde la red de gestión**, después actívalo | Si lo activas sin la regla, te quedas fuera (hay que entrar por consola) |
| SSH | Claves; `PermitRootLogin prohibit-password` en `/etc/ssh/sshd_config` | Contra la fuerza bruta |
| Red de gestión | La web (8006), el SSH y la BMC (IPMI/iLO) en una VLAN que no vean los alumnos ni las VM | Reducir quién puede llegar a la consola |
| Avisos | *Datacenter → Notifications*: correo o webhook (p. ej. Telegram) | Enterarte cuando falla una copia o un disco |

## 3. Red: un puente con VLAN

El puente `vmbr0` hace de conmutador virtual. Con **VLAN aware**, cada VM puede ir a una VLAN distinta con
solo poner la etiqueta en su tarjeta (`tag=10`).

```text title="/etc/network/interfaces (ejemplo del aula)"
auto lo
iface lo inet loopback

iface eno1 inet manual

auto vmbr0
iface vmbr0 inet static
    address 192.168.150.10/24
    gateway 192.168.150.254
    bridge-ports eno1
    bridge-stp off
    bridge-fd 0
    bridge-vlan-aware yes
    bridge-vids 2-4094

# Puente sin tarjeta física: red aislada (despliegue, laboratorios de ataque...)
auto vmbr1
iface vmbr1 inet manual
    bridge-ports none
    bridge-stp off
    bridge-fd 0
```

Aplica los cambios con **`ifreload -a`** (o *Apply Configuration* en la web). Si lo haces por SSH y te
equivocas, pierdes la conexión: ten a mano la consola de la BMC.

!!! tip "SDN"
    *Datacenter → SDN* crea zonas y redes virtuales para todo el clúster (VLAN, VXLAN, EVPN y, desde la 9.3,
    WireGuard con estado en directo). Para un aula con un solo nodo, un puente VLAN-aware es suficiente.

## 4. Almacenamiento

| Nombre | Tipo | Qué va ahí | Instantáneas |
| --- | --- | --- | --- |
| `local` | Directorio (`/var/lib/vz`) | ISO, plantillas de contenedores, copias `vzdump`, *snippets* | Solo con qcow2 |
| `local-lvm` | LVM-thin | Discos de VM y contenedores | Sí |
| `local-zfs` | ZFS | Discos de VM y contenedores | Sí, y muy rápidas |
| NFS / SMB | Compartido (p. ej. TrueNAS) | ISO, copias, discos | qcow2 |
| iSCSI / NVMe-TCP | Bloque compartido (p. ej. TrueNAS con su conector) | Discos | Sí, con el conector de TrueNAS o LVM con cadenas de volúmenes |
| PBS | Proxmox Backup Server | Copias deduplicadas | — |

```bash
pvesm status                       # espacio libre de cada almacenamiento
pvesm list local --content iso     # ISO subidas
zpool status -x                    # con ZFS: "all pools are healthy"
```

!!! warning "ZFS y memoria"
    ZFS usa la RAM como caché (ARC). En un nodo con poca RAM, limítala para que no se la quite a las VM:
    `echo "options zfs zfs_arc_max=4294967296" > /etc/modprobe.d/zfs.conf` (4 GiB), `update-initramfs -u` y
    reinicia.

## 5. Máquinas virtuales (`qm`)

Asistente de la web: **Create VM** → *General* (ID y nombre) → *OS* (ISO y tipo de sistema) → *System*
(máquina `q35`, BIOS **OVMF** si quieres UEFI, disco EFI, TPM y agente QEMU) → *Disks* (**VirtIO SCSI single**,
`discard` e `IO thread`) → *CPU* (`x86-64-v2-AES` o `host`) → *Memory* → *Network* (**VirtIO**, puente y VLAN).

```bash
qm list                                   # VM y estado
qm start 110 ; qm shutdown 110            # apagado limpio (con agente o ACPI)
qm config 110                             # configuración
qm set 110 --memory 8192 --cores 4        # cambiar recursos (algunos, con la VM apagada)
qm snapshot 110 antes-de-gpo --description "Antes de probar las GPO"
qm listsnapshot 110 ; qm rollback 110 antes-de-gpo
qm template 900                           # convierte una VM preparada en plantilla
qm clone 900 121 --name ubu-alumno01 --full   # copia completa a partir de la plantilla
qm terminal 110                           # consola serie (si la VM la tiene)
```

!!! note "Instantánea ≠ copia de seguridad"
    Una instantánea vive **en el mismo disco** que la VM: si el disco se rompe, la pierdes. Sirve para volver
    atrás en una prueba; la copia de verdad va a otro sitio ([PBS](pbs.md)).

**Cloud-init** (para Linux): una plantilla con una imagen *cloud* de Ubuntu o AlmaLinux y un disco cloud-init
permite clonar VM que ya arrancan con usuario, clave SSH e IP: `qm set 121 --ciuser alumno --sshkeys clave.pub
--ipconfig0 ip=10.10.10.31/24,gw=10.10.10.1`.

## 6. Contenedores LXC (`pct` y `pveam`)

Un contenedor comparte el núcleo del nodo: arranca en segundos y gasta pocos MB, pero **solo puede ser Linux**
y está menos aislado que una VM.

### Plantillas con `pveam`

```bash
pveam update                                     # descarga la LISTA de plantillas (no actualiza contenedores)
pveam available --section system | grep -E "debian-13|ubuntu-26|almalinux-10"
pveam download local debian-13-standard_13.2-1_amd64.tar.zst   # pon el nombre exacto que salga en la lista
pveam list local                                 # plantillas descargadas
pveam remove local:vztmpl/NOMBRE_ANTIGUO.tar.zst # quita plantillas viejas
```

!!! warning "Qué actualiza `pveam update` y qué no"
    | Orden | Qué actualiza |
    | --- | --- |
    | `pveam update` | Solo el **índice** de plantillas disponibles (no toca nada de lo que ya tienes) |
    | `pveam download` | Descarga una plantilla nueva: los contenedores **nuevos** nacerán actualizados |
    | `pct exec 300 -- apt update && pct exec 300 -- apt full-upgrade -y` | El **sistema de un contenedor** ya creado (en AlmaLinux, `dnf upgrade`) |
    | `apt dist-upgrade` en el nodo | Proxmox VE, el núcleo y LXC, que comparten todos los contenedores |

    Un contenedor creado hace un año a partir de una plantilla vieja **no se actualiza solo**. Además, Proxmox
    ofrece la plantilla de cada versión durante un tiempo: si una plantilla ya no sale en la lista, esa versión
    del sistema probablemente ha perdido el soporte ([Ciclo de vida](../ciclo-de-vida.md)).

### Crear y gestionar un contenedor

```bash
PLANTILLA=$(pveam list local | awk '/debian-13-standard/ {print $1; exit}')
pct create 300 "$PLANTILLA" --hostname ct-web --unprivileged 1 \
  --cores 1 --memory 512 --swap 512 --rootfs local-lvm:8 \
  --net0 name=eth0,bridge=vmbr0,tag=10,ip=dhcp \
  --features nesting=1 --ssh-public-keys ~/.ssh/id_ed25519.pub --start 1

pct list                       # contenedores y estado
pct enter 300                  # shell de root dentro del contenedor
pct exec 300 -- apt update     # una orden sin entrar
pct snapshot 300 limpio
pct set 300 --memory 1024
pct stop 300 ; pct destroy 300 --purge
```

| Opción | Significado |
| --- | --- |
| `--unprivileged 1` | El root del contenedor es un usuario normal en el nodo (*idmap*). **Siempre**, salvo un motivo concreto |
| `--features nesting=1` | Necesario para que `systemd` funcione bien en las distribuciones nuevas |
| `keyctl=1` | Solo si hace falta (algunas aplicaciones dentro de contenedores sin privilegios) |
| Docker dentro de LXC | Proxmox recomienda **poner Docker en una VM**: en un contenedor depende de *nesting* y puede romperse al actualizar |

!!! tip "Imágenes OCI (Docker Hub) como contenedores"
    Desde la 9.1, *local → CT Templates → Pull from OCI Registry* descarga una imagen de un registro
    (`docker.io/library/nginx:...`) y la convierte en un contenedor LXC. Es una función en **fase de pruebas**;
    la 9.3 añade correcciones de seguridad contra imágenes maliciosas. Solo imágenes oficiales o verificadas.

## 7. Copias con `vzdump`

| Modo | Qué hace | Parada |
| --- | --- | --- |
| **snapshot** | Copia con la VM en marcha; con el agente QEMU, congela el sistema de ficheros para que la copia sea coherente | Ninguna |
| suspend | Suspende la VM mientras hace una instantánea | Breve |
| stop | Apaga, copia y enciende | Toda la copia |

```bash
vzdump 110 --mode snapshot --storage local --compress zstd   # copia puntual
```

Las copias programadas se hacen en *Datacenter → Backup → Add*: horario, VM, modo, almacenamiento y
**retención** (p. ej. `keep-daily=7, keep-weekly=4, keep-monthly=6`). Si el almacenamiento es un PBS, las
copias serán incrementales y deduplicadas: [Proxmox Backup Server](pbs.md).

## 8. Clúster y alta disponibilidad (resumen)

- `pvecm create aula` en el primer nodo y `pvecm add IP_DEL_PRIMERO` en los demás. Hace falta la **misma
  versión** y la hora sincronizada.
- El clúster necesita **quórum** (mayoría): con **3 nodos** puede caer uno; con 2, añade un **QDevice**.
- HA reinicia las VM de un nodo caído en otro, **si los discos son compartidos** (Ceph, NFS, iSCSI) o están
  replicados con ZFS.
- Antes de parar un nodo por mantenimiento: *Node → HA → Maintenance mode* (desde la 9.3, en la web), que saca
  sus VM.

El clúster de 3 nodos anidados para HA está en la actividad de alta disponibilidad de 0378.

## Chuleta

| Quiero... | Orden |
| --- | --- |
| Versiones de todo | `pveversion -v` |
| Estado del clúster | `pvecm status` |
| Registro de una tarea que ha fallado | Web: *Tasks* (abajo) → doble clic |
| Desbloquear una VM «locked» tras una copia interrumpida | `qm unlock 110` |
| Ver en qué núcleo estoy | `uname -r` |
| Revisar hardware y VM Windows | `bash scripts/proxmox/comprueba-nodo.sh` ([Hardware](hardware.md)) |

## Autoevaluación

??? question "1. Has hecho `pveam update` y un contenedor creado el año pasado sigue con paquetes viejos. ¿Por qué?"
    `pveam update` solo descarga la **lista de plantillas**. El contenedor ya creado se actualiza por dentro:
    `pct exec ID -- apt full-upgrade` (o `dnf upgrade` en AlmaLinux).

??? question "2. Quieres que 40 alumnos tengan una VM Ubuntu idéntica. ¿Cómo lo haces con menos trabajo?"
    Preparas una VM, la conviertes en **plantilla** (`qm template`) y haces **clones** (`qm clone`); con
    cloud-init, cada clon arranca con su usuario, clave e IP.

??? question "3. Activas el cortafuegos del Datacenter y te quedas sin web. ¿Qué ha pasado y cómo lo arreglas?"
    La política por defecto bloquea la entrada y no había ninguna regla para el puerto 8006. Entra por la
    **consola** (BMC o pantalla), `pve-firewall stop`, añade la regla para la red de gestión y vuelve a
    activarlo.

??? question "4. ¿Por qué es mejor `x86-64-v2-AES` que `host` en un clúster con un nodo Opteron y uno Xeon nuevo?"
    Con `host`, la VM ve instrucciones que solo tiene el Xeon (AVX2...) y la **migración en caliente** al nodo
    Opteron falla. `x86-64-v2-AES` es común a ambos.

??? question "5. ¿Qué diferencia hay entre una instantánea y una copia `vzdump`?"
    La instantánea está en el mismo disco y sirve para volver atrás rápido; la copia es un fichero (o un PBS)
    en **otro sitio**, que sobrevive si el disco o el nodo se pierden.

Fuentes: [Proxmox VE 9.3](https://www.proxmox.com/en/about/company-details/press-releases/proxmox-virtual-environment-9-3) ·
[notas de versión](https://pve.proxmox.com/wiki/Roadmap) · [manual de administración](https://pve.proxmox.com/pve-docs/).
