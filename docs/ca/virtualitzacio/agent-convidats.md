# 🟡 Les «guest additions» de Proxmox: agent QEMU i VirtIO (VM i CT)

!!! abstract "En 1 minut"
    El que a VirtualBox són les *Guest Additions*, a Proxmox són dues peces: els **controladors VirtIO**
    (disc, xarxa, memòria) i l'**agent QEMU** (`qemu-guest-agent`). A **Linux**, els controladors ja vénen
    al nucli i només cal instal·lar l'agent amb `apt` o `dnf`. A **Windows**, cal la ISO `virtio-win` amb
    `virtio-win-guest-tools.exe`. Els **contenidors LXC no en necessiten cap**: comparteixen el nucli del node
    i Proxmox hi parla directament. A més d'instal·lar l'agent, cal **activar-lo a Proxmox** (*Options → QEMU
    Guest Agent*) i **apagar i engegar** la VM.

## Què fa cada peça

| Peça | Per a què serveix | Sense ella |
| --- | --- | --- |
| **VirtIO SCSI / Block** (disc) | Disc paravirtualitzat, molt més ràpid que SATA/IDE emulats; TRIM | Disc lent (o Windows no veu el disc) |
| **VirtIO Net** (xarxa) | Fins a 10 Gbit i més, poca CPU | Targeta e1000 emulada: lenta i gasta CPU |
| **Balloon** (memòria) | Proxmox veu la memòria real de la VM i en pot recuperar | Resum de memòria incorrecte |
| **VirtIO RNG** | Entropia del node per al convidat | Arrencada més lenta en alguns casos; PXE amb OVMF no funciona |
| **Agent QEMU** | IP al resum, apagada neta, **congelar els discos durant les còpies**, TRIM, canviar contrasenyes, executar ordres | Còpies només «com si s'hagués tallat la llum», apagada per ACPI, sense IP al resum |
| **SPICE vdagent** (opcional) | Porta-retalls compartit i resolució automàtica amb pantalla SPICE | Només per a escriptoris |

## Què demana cada tipus de convidat

| | VM Linux | VM Windows | Contenidor LXC |
| --- | --- | --- | --- |
| Controladors VirtIO | **Ja al nucli** (qualsevol distribució actual) | **ISO `virtio-win`**: `vioscsi` durant la instal·lació i `virtio-win-guest-tools.exe` després | No calen: fa servir el nucli del node |
| Agent QEMU | Paquet **`qemu-guest-agent`** | Ve amb `virtio-win-guest-tools.exe` (servei `QEMU-GA`) | **No existeix**: `pct` ho fa directament |
| Opció a Proxmox | *Options → QEMU Guest Agent* | Igual | — |
| Còpia coherent | Agent: `fsfreeze` | Agent: **VSS** | Instantània de l'emmagatzematge (ZFS, LVM-thin, Ceph) o mode *suspend* |

## 1. VM Linux

### Instal·lar l'agent

=== "Debian / Ubuntu"
    ```bash
    sudo apt update && sudo apt install -y qemu-guest-agent
    sudo systemctl start qemu-guest-agent      # el servei és «static»: l'engega udev quan hi ha el port de l'agent
    systemctl status qemu-guest-agent --no-pager
    ```

=== "AlmaLinux / RHEL"
    ```bash
    sudo dnf install -y qemu-guest-agent
    sudo systemctl enable --now qemu-guest-agent
    systemctl status qemu-guest-agent --no-pager
    ```

=== "Imatges cloud"
    Les imatges *cloud* d'Ubuntu i AlmaLinux sovint ja el porten. Amb **cloud-init**, afegeix-lo a la
    plantilla perquè tots els clons el tinguin:

    ```yaml
    #cloud-config
    packages: [qemu-guest-agent]
    runcmd:
      - systemctl start qemu-guest-agent
    ```

### Activar-lo a Proxmox

```bash
qm set 120 --agent enabled=1,fstrim_cloned_disks=1
qm shutdown 120 && qm start 120      # o «Reboot» des de Proxmox; un reinici des de dins NO afegeix el port
qm guest cmd 120 ping && echo "L'agent respon"
```

L'opció crea un **port sèrie VirtIO** (`/dev/virtio-ports/org.qemu.guest_agent.0`) per on parlen Proxmox i
l'agent. Si dins de la VM no hi és, és que la VM no s'ha apagat del tot després d'activar l'opció.

### Comprovar els controladors VirtIO

```bash
lspci | grep -i virtio                 # dispositius VirtIO que veu la VM
lsmod | grep -E "virtio_(scsi|blk|net|balloon|rng)"
ls -l /dev/virtio-ports/               # el port de l'agent
cat /sys/block/sda/queue/discard_max_bytes   # > 0: TRIM disponible
```

### TRIM: tornar l'espai lliure a l'emmagatzematge

Amb discos *thin* (LVM-thin, ZFS, qcow2, Ceph), el que esborres dins de la VM no s'allibera fins que la VM fa
TRIM. Cal **`discard=on`** al disc de Proxmox i:

```bash
sudo systemctl enable --now fstrim.timer     # setmanal; o a mà: sudo fstrim -av
```

Des del node: `qm guest cmd 120 fstrim`. Amb `fstrim_cloned_disks=1`, Proxmox el llança sol després de
clonar o moure un disc.

### Escriptori Linux

Per a una VM amb escriptori: pantalla **VirtIO-GPU** (resolució automàtica a la consola noVNC) o **SPICE**
amb el paquet `spice-vdagent` (porta-retalls compartit amb el client `virt-viewer`).

## 2. VM Windows

Instal·lació completa: [Windows 11 i Server 2025 a Proxmox](windows-proxmox.md). Resum:

1. Durant la instal·lació: «Carrega el controlador» → `vioscsi\w11\amd64` (o `2k25`) i `NetKVM`.
2. Després: **`virtio-win-guest-tools.exe`** del CD de VirtIO. Instal·la tots els controladors, l'**agent QEMU**
   (`QEMU-GA`), el proveïdor VSS (`QEMU Guest Agent VSS Provider`), el servei **Balloon** i SPICE.
3. *Options → QEMU Guest Agent* activat i apagar/engegar la VM.

```powershell
Get-Service QEMU-GA, "QEMU Guest Agent VSS Provider", BalloonService | Format-Table Name, Status, StartType
```

!!! tip "SQL Server, Exchange i les còpies"
    En fer una còpia, l'agent avisa **VSS** i les aplicacions es preparen. Per defecte és una còpia
    «completa» i SQL Server pot **truncar els registres** de transaccions com si l'hagués fet el seu propi
    programa de còpia. Si SQL Server té les seves còpies, demana a l'agent una còpia de tipus *COPY*:

    ```powershell
    New-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\QEMU Guest Agent VSS Provider" `
      -Name VssOption -PropertyType DWord -Value 5 -Force
    Restart-Service QEMU-GA
    ```

!!! warning "virtio-win 0.1.302 i els programes de còpia dins de Windows"
    L'agent d'aquesta versió fa fallar programes com Veeam amb *application-aware*. Les còpies de Proxmox i
    PBS funcionen. Si fas servir aquests programes, instal·la l'agent de la ISO 0.1.271.

## 3. Contenidors LXC: per què no cal agent

Un contenidor és un grup de processos del mateix nucli del node, així que Proxmox ja hi pot entrar:

| Feina | VM (amb agent) | Contenidor (sense agent) |
| --- | --- | --- |
| Executar una ordre | `qm guest exec 120 -- uname -a` | `pct exec 300 -- uname -a` |
| Entrar-hi | Consola o SSH | `pct enter 300` |
| Copiar fitxers | API de l'agent (`file-read`/`file-write`) | `pct push 300 local.txt /root/` · `pct pull 300 /etc/os-release .` |
| Apagar | Agent o ACPI | `pct shutdown 300`: Proxmox ho demana a l'*init* del contenidor |
| Còpia coherent | `fsfreeze` de l'agent | Instantània de l'emmagatzematge; si no n'admet, mode *suspend* |
| TRIM | `qm guest cmd 120 fstrim` | `pct fstrim 300` |
| Canviar una contrasenya | `qm guest passwd 120 alumne` | `pct exec 300 -- passwd alumne` |
| Hora | Cal NTP dins de la VM | Fa servir el **rellotge del node**: no cal NTP dins |
| Xarxa i nom | cloud-init o a mà | **Proxmox l'escriu** a cada arrencada |

!!! note "Fitxers que Proxmox reescriu als contenidors"
    En engegar un contenidor, Proxmox escriu la configuració de xarxa (`/etc/network/interfaces`, netplan o
    systemd-networkd, segons la distribució), `/etc/hostname`, `/etc/hosts` i `/etc/resolv.conf`. Si en
    canvies un a mà i vols que es quedi, crea el fitxer **`/etc/.pve-ignore.NOM`** dins del contenidor:

    ```bash
    pct exec 300 -- touch /etc/.pve-ignore.hosts     # Proxmox deixarà de tocar /etc/hosts
    ```

!!! warning "I les actualitzacions del contenidor?"
    Com que no hi ha «additions», l'únic que cal mantenir dins d'un contenidor és el **seu sistema**:
    `pct exec 300 -- apt full-upgrade -y` (o `dnf upgrade -y`). El nucli és el del node i s'actualitza amb
    `apt dist-upgrade` **al node**. Vegeu `pveam` a [Proxmox VE](proxmox-ve.md).

## 4. Seguretat de l'agent

L'agent és molt potent: amb `guest-exec` executa ordres **com a root o SYSTEM** dins de la VM, i amb
`file-read`/`file-write` llegeix i escriu fitxers.

| Privilegi (Proxmox VE 9) | Permet | Per a qui |
| --- | --- | --- |
| `VM.GuestAgent.Audit` | Ordres informatives (IP, sistema, estat) | Alumnes, monitoratge |
| `VM.GuestAgent.FileSystemMgmt` | Congelar, descongelar i fer TRIM | Operadors de còpies |
| `VM.GuestAgent.FileRead` / `FileWrite` | Llegir o escriure fitxers dins de la VM | Gairebé ningú |
| `VM.GuestAgent.Unrestricted` | **Tot**, també executar ordres | Només administradors |

Proxmox VE 9 va substituir l'antic privilegi `VM.Monitor` per aquests. Revisa els rols personalitzats que
tinguis.

Dins de la VM també es pot limitar què accepta l'agent:

- **AlmaLinux/RHEL 10** ja ve amb una **llista del que es permet** a `/etc/sysconfig/qemu-ga`: `guest-exec` i
  els fitxers queden **bloquejats** per defecte. Per això `qm guest exec` hi falla, i és el comportament més
  segur.
- **Debian/Ubuntu** ho permeten tot. Per bloquejar-ho, a `/etc/qemu/qemu-ga.conf`:

    ```ini
    [general]
    block-rpcs=guest-exec;guest-exec-status;guest-file-open;guest-file-read;guest-file-write;guest-file-close
    ```

    (al fitxer, la llista va separada per **punts i comes**) i `sudo systemctl restart qemu-guest-agent`.

## 5. Ordres de l'agent des del node

```bash
qm guest cmd 120 ping                       # respon?
qm guest cmd 120 info                       # versió i ordres disponibles
qm guest cmd 120 get-osinfo                 # sistema operatiu
qm guest cmd 120 network-get-interfaces     # IP de totes les targetes
qm guest cmd 120 fsfreeze-status            # thawed / frozen
qm guest exec 120 -- cat /etc/os-release    # executar (si l'agent ho permet)
qm guest passwd 120 alumne                  # canviar una contrasenya
```

!!! danger "Una VM «congelada» després d'una còpia"
    Si una còpia es talla a mitges, el sistema de fitxers del convidat pot quedar **congelat** i les
    aplicacions s'aturen esperant escriure. `fsfreeze-status` diu `frozen`. Solució immediata:
    `qm guest cmd 120 fsfreeze-thaw`. Si passa sovint amb una aplicació concreta, desactiva la congelació
    per a aquella VM (*Options → QEMU Guest Agent → Freeze/thaw guest filesystems*; a la configuració,
    `guest-fsfreeze=0`, que substitueix l'antic `freeze-fs-on-backup=0`). La còpia serà menys coherent.

## 6. Revisa-ho tot d'un cop

L'script **només llegeix**. Al node, revisa de cada VM l'agent (activat, si respon, versió, sistema, estat de
congelació, IP) i el maquinari VirtIO; i de cada contenidor, els privilegis, el *nesting*, el sistema i els
fitxers `.pve-ignore`.

```bash
sudo bash Al-Dia/scripts/proxmox/comprueba-agentes.sh          # tot
sudo bash Al-Dia/scripts/proxmox/comprueba-agentes.sh 110 300  # només aquests
```

??? note "Codi complet: `scripts/proxmox/comprueba-agentes.sh`"
    ```bash
    --8<-- "scripts/proxmox/comprueba-agentes.sh"
    ```

## Autoavaluació

??? question "1. Has instal·lat `qemu-guest-agent` a una VM Ubuntu i has activat l'opció a Proxmox, però el resum no mostra la IP. Has reiniciat des de dins. Què falta?"
    **Apagar i engegar** la VM (o *Reboot* des de Proxmox). El port sèrie de l'agent només s'afegeix quan
    QEMU torna a arrencar; un reinici des de dins no el crea.

??? question "2. Per què un contenidor LXC no necessita agent?"
    Perquè comparteix el **nucli del node**: Proxmox pot executar-hi ordres (`pct exec`), copiar-hi fitxers,
    apagar-lo i fer-ne instantànies sense cap programa a dins.

??? question "3. Has canviat `/etc/hosts` dins d'un contenidor i, en reiniciar-lo, els canvis han desaparegut. Per què i com ho evites?"
    Proxmox reescriu `/etc/hosts` a cada arrencada. Crea `/etc/.pve-ignore.hosts` dins del contenidor.

??? question "4. Un alumne ha de poder veure la IP de les seves VM però no executar-hi ordres. Quin privilegi li dones?"
    `VM.GuestAgent.Audit` (les ordres informatives). **No** `VM.GuestAgent.Unrestricted`, que permet
    `guest-exec` com a root.

??? question "5. Una VM AlmaLinux 10 respon al `ping` de l'agent, però `qm guest exec` falla. És un error?"
    No: AlmaLinux/RHEL 10 només permeten una llista d'ordres de l'agent i `guest-exec` no hi és. És més segur
    així; només s'obre si cal, a `/etc/sysconfig/qemu-ga`.

??? question "6. L'espai del `local-lvm` no baixa encara que has esborrat 50 GB dins d'una VM. Què revises?"
    Que el disc tingui **`discard=on`** a Proxmox i que la VM faci **TRIM** (`fstrim.timer` actiu o
    `qm guest cmd ID fstrim`).

Fonts: [manual de Proxmox VE: QEMU Guest Agent](https://pve.proxmox.com/wiki/Qemu-guest-agent) ·
[VM Backup Consistency](https://pve.proxmox.com/wiki/VM_Backup_Consistency) ·
[qemu-ga](https://www.qemu.org/docs/master/interop/qemu-ga.html) ·
[Windows VirtIO Drivers](https://pve.proxmox.com/wiki/Windows_VirtIO_Drivers).
