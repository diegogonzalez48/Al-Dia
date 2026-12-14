# 🟡 Las «guest additions» de Proxmox: agente QEMU y VirtIO (VM y CT)

!!! abstract "En 1 minuto"
    Lo que en VirtualBox son las *Guest Additions*, en Proxmox son dos piezas: los **controladores VirtIO**
    (disco, red, memoria) y el **agente QEMU** (`qemu-guest-agent`). En **Linux**, los controladores ya vienen
    en el núcleo y solo hay que instalar el agente con `apt` o `dnf`. En **Windows**, hace falta la ISO
    `virtio-win` con `virtio-win-guest-tools.exe`. Los **contenedores LXC no necesitan ninguno**: comparten el
    núcleo del nodo y Proxmox habla directamente con ellos. Además de instalar el agente, hay que **activarlo
    en Proxmox** (*Options → QEMU Guest Agent*) y **apagar y encender** la VM.

## Qué hace cada pieza

| Pieza | Para qué sirve | Sin ella |
| --- | --- | --- |
| **VirtIO SCSI / Block** (disco) | Disco paravirtualizado, mucho más rápido que SATA/IDE emulados; TRIM | Disco lento (o Windows no ve el disco) |
| **VirtIO Net** (red) | Hasta 10 Gbit y más, poca CPU | Tarjeta e1000 emulada: lenta y gasta CPU |
| **Balloon** (memoria) | Proxmox ve la memoria real de la VM y puede recuperarla | Resumen de memoria incorrecto |
| **VirtIO RNG** | Entropía del nodo para el invitado | Arranque más lento en algunos casos; PXE con OVMF no funciona |
| **Agente QEMU** | IP en el resumen, apagado limpio, **congelar los discos durante las copias**, TRIM, cambiar contraseñas, ejecutar órdenes | Copias «como si se hubiera ido la luz», apagado por ACPI, sin IP en el resumen |
| **SPICE vdagent** (opcional) | Portapapeles compartido y resolución automática con pantalla SPICE | Solo para escritorios |

## Qué pide cada tipo de invitado

| | VM Linux | VM Windows | Contenedor LXC |
| --- | --- | --- | --- |
| Controladores VirtIO | **Ya en el núcleo** (cualquier distribución actual) | **ISO `virtio-win`**: `vioscsi` durante la instalación y `virtio-win-guest-tools.exe` después | No hacen falta: usa el núcleo del nodo |
| Agente QEMU | Paquete **`qemu-guest-agent`** | Viene con `virtio-win-guest-tools.exe` (servicio `QEMU-GA`) | **No existe**: `pct` lo hace directamente |
| Opción en Proxmox | *Options → QEMU Guest Agent* | Igual | — |
| Copia coherente | Agente: `fsfreeze` | Agente: **VSS** | Instantánea del almacenamiento (ZFS, LVM-thin, Ceph) o modo *suspend* |

## 1. VM Linux

### Instalar el agente

=== "Debian / Ubuntu"
    ```bash
    sudo apt update && sudo apt install -y qemu-guest-agent
    sudo systemctl start qemu-guest-agent      # el servicio es «static»: lo arranca udev cuando existe el puerto del agente
    systemctl status qemu-guest-agent --no-pager
    ```

=== "AlmaLinux / RHEL"
    ```bash
    sudo dnf install -y qemu-guest-agent
    sudo systemctl enable --now qemu-guest-agent
    systemctl status qemu-guest-agent --no-pager
    ```

=== "Imágenes cloud"
    Las imágenes *cloud* de Ubuntu y AlmaLinux a menudo ya lo traen. Con **cloud-init**, añádelo a la plantilla
    para que todos los clones lo tengan:

    ```yaml
    #cloud-config
    packages: [qemu-guest-agent]
    runcmd:
      - systemctl start qemu-guest-agent
    ```

### Activarlo en Proxmox

```bash
qm set 120 --agent enabled=1,fstrim_cloned_disks=1
qm shutdown 120 && qm start 120      # o «Reboot» desde Proxmox; reiniciar desde dentro NO añade el puerto
qm guest cmd 120 ping && echo "El agente responde"
```

La opción crea un **puerto serie VirtIO** (`/dev/virtio-ports/org.qemu.guest_agent.0`) por el que hablan
Proxmox y el agente. Si dentro de la VM no está, es que la VM no se ha apagado del todo tras activar la opción.

### Comprobar los controladores VirtIO

```bash
lspci | grep -i virtio                 # dispositivos VirtIO que ve la VM
lsmod | grep -E "virtio_(scsi|blk|net|balloon|rng)"
ls -l /dev/virtio-ports/               # el puerto del agente
cat /sys/block/sda/queue/discard_max_bytes   # > 0: TRIM disponible
```

### TRIM: devolver el espacio libre al almacenamiento

Con discos *thin* (LVM-thin, ZFS, qcow2, Ceph), lo que borras dentro de la VM no se libera hasta que la VM hace
TRIM. Hace falta **`discard=on`** en el disco de Proxmox y:

```bash
sudo systemctl enable --now fstrim.timer     # semanal; o a mano: sudo fstrim -av
```

Desde el nodo: `qm guest cmd 120 fstrim`. Con `fstrim_cloned_disks=1`, Proxmox lo lanza solo después de
clonar o mover un disco.

### Escritorio Linux

Para una VM con escritorio: pantalla **VirtIO-GPU** (resolución automática en la consola noVNC) o **SPICE** con
el paquete `spice-vdagent` (portapapeles compartido con el cliente `virt-viewer`).

## 2. VM Windows

Instalación completa: [Windows 11 y Server 2025 en Proxmox](windows-proxmox.md). Resumen:

1. Durante la instalación: «Cargar controlador» → `vioscsi\w11\amd64` (o `2k25`) y `NetKVM`.
2. Después: **`virtio-win-guest-tools.exe`** del CD de VirtIO. Instala todos los controladores, el **agente
   QEMU** (`QEMU-GA`), el proveedor VSS (`QEMU Guest Agent VSS Provider`), el servicio **Balloon** y SPICE.
3. *Options → QEMU Guest Agent* activado y apagar/encender la VM.

```powershell
Get-Service QEMU-GA, "QEMU Guest Agent VSS Provider", BalloonService | Format-Table Name, Status, StartType
```

!!! tip "SQL Server, Exchange y las copias"
    Al hacer una copia, el agente avisa a **VSS** y las aplicaciones se preparan. Por defecto es una copia
    «completa» y SQL Server puede **truncar los registros** de transacciones como si la hubiera hecho su propio
    programa de copia. Si SQL Server tiene sus propias copias, pide al agente una copia de tipo *COPY*:

    ```powershell
    New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\QEMU Guest Agent VSS Provider" `
      -Name VssOption -PropertyType DWord -Value 5 -Force
    Restart-Service QEMU-GA
    ```

!!! warning "virtio-win 0.1.302 y los programas de copia dentro de Windows"
    El agente de esta versión hace fallar programas como Veeam con *application-aware*. Las copias de Proxmox y
    PBS funcionan. Si usas esos programas, instala el agente de la ISO 0.1.271.

## 3. Contenedores LXC: por qué no hace falta agente

Un contenedor es un grupo de procesos del mismo núcleo del nodo, así que Proxmox ya puede entrar en él:

| Tarea | VM (con agente) | Contenedor (sin agente) |
| --- | --- | --- |
| Ejecutar una orden | `qm guest exec 120 -- uname -a` | `pct exec 300 -- uname -a` |
| Entrar | Consola o SSH | `pct enter 300` |
| Copiar ficheros | API del agente (`file-read`/`file-write`) | `pct push 300 local.txt /root/` · `pct pull 300 /etc/os-release .` |
| Apagar | Agente o ACPI | `pct shutdown 300`: Proxmox se lo pide al *init* del contenedor |
| Copia coherente | `fsfreeze` del agente | Instantánea del almacenamiento; si no la admite, modo *suspend* |
| TRIM | `qm guest cmd 120 fstrim` | `pct fstrim 300` |
| Cambiar una contraseña | `qm guest passwd 120 alumno` | `pct exec 300 -- passwd alumno` |
| Hora | Hace falta NTP dentro de la VM | Usa el **reloj del nodo**: no hace falta NTP dentro |
| Red y nombre | cloud-init o a mano | **Proxmox los escribe** en cada arranque |

!!! note "Ficheros que Proxmox reescribe en los contenedores"
    Al arrancar un contenedor, Proxmox escribe la configuración de red (`/etc/network/interfaces`, netplan o
    systemd-networkd, según la distribución), `/etc/hostname`, `/etc/hosts` y `/etc/resolv.conf`. Si cambias
    uno a mano y quieres conservarlo, crea el fichero **`/etc/.pve-ignore.NOMBRE`** dentro del contenedor:

    ```bash
    pct exec 300 -- touch /etc/.pve-ignore.hosts     # Proxmox dejará de tocar /etc/hosts
    ```

!!! warning "¿Y las actualizaciones del contenedor?"
    Como no hay «additions», lo único que hay que mantener dentro de un contenedor es **su sistema**:
    `pct exec 300 -- apt full-upgrade -y` (o `dnf upgrade -y`). El núcleo es el del nodo y se actualiza con
    `apt dist-upgrade` **en el nodo**. Ver `pveam` en [Proxmox VE](proxmox-ve.md).

## 4. Seguridad del agente

El agente es muy potente: con `guest-exec` ejecuta órdenes **como root o SYSTEM** dentro de la VM, y con
`file-read`/`file-write` lee y escribe ficheros.

| Privilegio (Proxmox VE 9) | Permite | Para quién |
| --- | --- | --- |
| `VM.GuestAgent.Audit` | Órdenes informativas (IP, sistema, estado) | Alumnos, monitorización |
| `VM.GuestAgent.FileSystemMgmt` | Congelar, descongelar y hacer TRIM | Operadores de copias |
| `VM.GuestAgent.FileRead` / `FileWrite` | Leer o escribir ficheros dentro de la VM | Casi nadie |
| `VM.GuestAgent.Unrestricted` | **Todo**, también ejecutar órdenes | Solo administradores |

Proxmox VE 9 sustituyó el antiguo privilegio `VM.Monitor` por estos. Revisa los roles personalizados que tengas.

Dentro de la VM también se puede limitar qué acepta el agente:

- **AlmaLinux/RHEL 10** ya viene con una **lista de lo permitido** en `/etc/sysconfig/qemu-ga`: `guest-exec` y
  los ficheros quedan **bloqueados** por defecto. Por eso `qm guest exec` falla en ellas, y es lo más seguro.
- **Debian/Ubuntu** lo permiten todo. Para bloquearlo, en `/etc/qemu/qemu-ga.conf`:

    ```ini
    [general]
    block-rpcs=guest-exec;guest-exec-status;guest-file-open;guest-file-read;guest-file-write;guest-file-close
    ```

    (en el fichero, la lista va separada por **puntos y comas**) y `sudo systemctl restart qemu-guest-agent`.

## 5. Órdenes del agente desde el nodo

```bash
qm guest cmd 120 ping                       # ¿responde?
qm guest cmd 120 info                       # versión y órdenes disponibles
qm guest cmd 120 get-osinfo                 # sistema operativo
qm guest cmd 120 network-get-interfaces     # IP de todas las tarjetas
qm guest cmd 120 fsfreeze-status            # thawed / frozen
qm guest exec 120 -- cat /etc/os-release    # ejecutar (si el agente lo permite)
qm guest passwd 120 alumno                  # cambiar una contraseña
```

!!! danger "Una VM «congelada» después de una copia"
    Si una copia se corta a medias, el sistema de ficheros del invitado puede quedar **congelado** y las
    aplicaciones se paran esperando escribir. `fsfreeze-status` dice `frozen`. Solución inmediata:
    `qm guest cmd 120 fsfreeze-thaw`. Si pasa a menudo con una aplicación concreta, desactiva la congelación
    para esa VM (*Options → QEMU Guest Agent → Freeze/thaw guest filesystems*; en la configuración,
    `guest-fsfreeze=0`, que sustituye al antiguo `freeze-fs-on-backup=0`). La copia será menos coherente.

## 6. Revísalo todo de una vez

El script **solo lee**. En el nodo, revisa de cada VM el agente (activado, si responde, versión, sistema,
estado de congelación, IP) y el hardware VirtIO; y de cada contenedor, los privilegios, el *nesting*, el
sistema y los ficheros `.pve-ignore`.

```bash
sudo bash Al-Dia/scripts/proxmox/comprueba-agentes.sh          # todo
sudo bash Al-Dia/scripts/proxmox/comprueba-agentes.sh 110 300  # solo estos
```

??? note "Código completo: `scripts/proxmox/comprueba-agentes.sh`"
    ```bash
    --8<-- "scripts/proxmox/comprueba-agentes.sh"
    ```

## Autoevaluación

??? question "1. Has instalado `qemu-guest-agent` en una VM Ubuntu y has activado la opción en Proxmox, pero el resumen no muestra la IP. Has reiniciado desde dentro. ¿Qué falta?"
    **Apagar y encender** la VM (o *Reboot* desde Proxmox). El puerto serie del agente solo se añade cuando QEMU
    vuelve a arrancar; un reinicio desde dentro no lo crea.

??? question "2. ¿Por qué un contenedor LXC no necesita agente?"
    Porque comparte el **núcleo del nodo**: Proxmox puede ejecutar órdenes en él (`pct exec`), copiar ficheros,
    apagarlo y hacerle instantáneas sin ningún programa dentro.

??? question "3. Has cambiado `/etc/hosts` dentro de un contenedor y, al reiniciarlo, los cambios han desaparecido. ¿Por qué y cómo lo evitas?"
    Proxmox reescribe `/etc/hosts` en cada arranque. Crea `/etc/.pve-ignore.hosts` dentro del contenedor.

??? question "4. Un alumno debe poder ver la IP de sus VM pero no ejecutar órdenes en ellas. ¿Qué privilegio le das?"
    `VM.GuestAgent.Audit` (las órdenes informativas). **No** `VM.GuestAgent.Unrestricted`, que permite
    `guest-exec` como root.

??? question "5. Una VM AlmaLinux 10 responde al `ping` del agente, pero `qm guest exec` falla. ¿Es un error?"
    No: AlmaLinux/RHEL 10 solo permiten una lista de órdenes del agente y `guest-exec` no está en ella. Es más
    seguro así; solo se abre si hace falta, en `/etc/sysconfig/qemu-ga`.

??? question "6. El espacio de `local-lvm` no baja aunque has borrado 50 GB dentro de una VM. ¿Qué revisas?"
    Que el disco tenga **`discard=on`** en Proxmox y que la VM haga **TRIM** (`fstrim.timer` activo o
    `qm guest cmd ID fstrim`).

Fuentes: [manual de Proxmox VE: QEMU Guest Agent](https://pve.proxmox.com/wiki/Qemu-guest-agent) ·
[VM Backup Consistency](https://pve.proxmox.com/wiki/VM_Backup_Consistency) ·
[qemu-ga](https://www.qemu.org/docs/master/interop/qemu-ga.html) ·
[Windows VirtIO Drivers](https://pve.proxmox.com/wiki/Windows_VirtIO_Drivers).
