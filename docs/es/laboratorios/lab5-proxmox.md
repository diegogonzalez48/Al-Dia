# Lab 5 · Proxmox, PBS y TrueNAS: de cero a 3-2-1

| Campo | Valor |
| --- | --- |
| **Nivel** | 🟡/🔴 |
| **Objetivo** | Montar un nodo Proxmox VE 9.3 seguro, con un contenedor y una VM Windows bien configurados, copias cifradas en Proxmox Backup Server y un TrueNAS que comparte las ISO y guarda instantáneas |
| **Equipos** | El nodo del aula (`pve01`) o el Proxmox del grupo. PBS y TrueNAS pueden ser VM **en otro nodo** (o en el mismo, solo para aprender) |
| **Scripts** | `scripts/proxmox/comprueba-nodo.sh`, `scripts/proxmox/crea-vm-windows.sh`, `scripts/windows/Comprueba-VM-Proxmox.ps1` |
| **Duración** | 6 h (tres sesiones de 2 h) |

```text
            ┌────────────── vmbr0 (VLAN-aware) ──────────────┐
            │                                                 │
   pve01 192.168.150.10      pbs01 192.168.150.20      nas01 192.168.150.30
   ├─ CT 300 ct-web           └─ datastore «copias»     ├─ pool «datos» (espejo)
   └─ VM 110 dc01 (WS 2025)      (cifrado en cliente)   ├─ NFS iso-proxmox ──► pve01
                                                         └─ instantáneas cada hora
```

## Sesión 1 · El nodo

1. **Hardware.** En el nodo (o en el PC donde lo quieres instalar, con un USB *live*):

    ```bash
    sudo apt install -y pciutils dmidecode
    sudo bash Al-Dia/scripts/proxmox/comprueba-nodo.sh | tee comprueba-$(hostname).txt
    ```

    Anota el **nivel x86-64**, la controladora de disco y las tarjetas de red. ¿Hay alguna de la tabla de
    [problemas conocidos](../virtualizacion/hardware.md)?

2. **Repositorios y actualización**: sigue [Proxmox VE 8 y 9](../plataformas/proxmox.md) hasta que
   `apt policy proxmox-ve` salga de `pve-no-subscription` y `pveversion` diga 9.3.
3. **Bastionado** ([tabla](../virtualizacion/proxmox-ve.md)):
    - [ ] 2FA en `root@pam`.
    - [ ] Usuario `nombre.apellido@pve` con el rol `PVEAdmin` y 2FA.
    - [ ] Regla de cortafuegos para 8006 y 22 desde la red de gestión **y después** cortafuegos activado.
    - [ ] SSH solo con claves.
4. **Red**: `vmbr0` VLAN-aware y `vmbr1` sin tarjeta.

## Sesión 2 · Contenedor y Windows

1. **Contenedor Debian 13** con `pveam`:

    ```bash
    pveam update
    pveam available --section system | grep debian-13
    pveam download local <nombre-de-la-plantilla>
    ```

    Créalo **sin privilegios**, con *nesting*, en la VLAN 10 (orden en [Proxmox VE](../virtualizacion/proxmox-ve.md)).
    Actualízalo por dentro (`pct exec 300 -- apt full-upgrade -y`) y explica por qué `pveam update` no lo había hecho.

2. **VM Windows Server 2025** (o Windows 11 26H2):

    ```bash
    ./crea-vm-windows.sh --tipo ws2025 --vmid 110 --nombre dc01 --vlan 10 --iso WS2025_eval.iso          # mira qué hará
    ./crea-vm-windows.sh --tipo ws2025 --vmid 110 --nombre dc01 --vlan 10 --iso WS2025_eval.iso --aplica
    ```

    Instálala cargando `vioscsi\2k25\amd64` y `NetKVM\2k25\amd64`, y después `virtio-win-guest-tools.exe`
    ([guía](../virtualizacion/windows-proxmox.md)).

3. Comprobaciones:

    ```powershell
    # Dentro de Windows, como administrador
    powershell -ExecutionPolicy Bypass -File .\Comprueba-VM-Proxmox.ps1
    ```

    ```bash
    # En el nodo: la sección «VM Windows» debe salir toda en verde
    sudo bash Al-Dia/scripts/proxmox/comprueba-nodo.sh
    ```

4. Quita las ISO de los CD y haz una **instantánea** `limpia` de la VM.

## Sesión 3 · Copias y NAS

1. **PBS** (`pbs01`): instálalo, repositorios sin suscripción, datastore `copias`, espacio de nombres `aula`,
   usuario `pve-aula@pbs` con `DatastoreBackup` ([guía](../virtualizacion/pbs.md)).
2. En Proxmox VE: añade `pbs01` **con cifrado**. **Descarga la clave y la *paper key*** y guárdalas fuera.
3. Tarea de copia nocturna (modo *snapshot*) de la VM 110 y el CT 300. Lánzala a mano una vez (*Run now*).
4. En el PBS: poda (`keep-daily=7, keep-weekly=4`), *garbage collection* diaria, verificación semanal y
   ✔ *Verify new snapshots*.
5. **Restauración de prueba**: restaura la VM 110 como **VM 910** sin red y comprueba que arranca. Restaura un
   solo fichero del CT 300 con *File Restore*.
6. **TrueNAS** (`nas01`, VM con 1 disco de arranque y 2 de datos): pool `datos` en espejo, dataset
   `iso-proxmox` compartido por **NFS** solo para `192.168.150.10`, e instantáneas cada hora.
7. En Proxmox VE: *Storage → Add → NFS* con el contenido **ISO image**. Sube la ISO de virtio-win.

## Comprobación

- [ ] `comprueba-nodo.sh` sin avisos en la sección de VM Windows (CPU, disco EFI `ms-cert=2023k`, TPM, agente).
- [ ] El resumen de la VM 110 muestra las IP (agente QEMU).
- [ ] El contenedor está actualizado y es **sin privilegios**.
- [ ] Hay una copia cifrada en el PBS y **he restaurado** una VM y un fichero.
- [ ] Tengo la clave de cifrado del PBS fuera del nodo y fuera del PBS.
- [ ] El TrueNAS comparte las ISO por NFS y tiene instantáneas programadas.

## Retos

1. **3-2-1 de verdad**: monta un segundo PBS (otro grupo) y una *sync job* de tipo **pull** hacia él. ¿Por qué
   *pull* y no *push*?
2. **Ransomware**: con el usuario `pve-aula@pbs`, intenta borrar una copia. ¿Qué pasa? ¿Y con `root@pam` del
   Proxmox VE?
3. **Conector de TrueNAS**: instala el conector oficial en el nodo, crea un almacenamiento iSCSI y mueve allí
   el disco de una VM en caliente (*Disk Action → Move Storage*).
4. **Hardware antiguo**: si tenéis un servidor viejo (ProLiant G5–G7, Opteron 6100...), pasa
   `comprueba-nodo.sh` y redacta un informe: ¿puede llevar Proxmox VE 9.3? ¿Y Windows Server 2025 en una VM?
