# 🟡 Proxmox VE 9.3: formació

!!! abstract "En 1 minut"
    **Proxmox VE** és un Debian que porta dues maneres de virtualitzar: **màquines virtuals** (KVM/QEMU, per
    a qualsevol sistema) i **contenidors LXC** (només Linux, molt més lleugers). Es gestiona des del web
    `https://IP:8006`, des de l'ordre `qm` (VM) i `pct` (contenidors) o per API. Les **plantilles** dels
    contenidors es descarreguen amb `pveam`; **`pveam update` només actualitza la llista de plantilles**: els
    contenidors que ja tens s'actualitzen per dins, cadascun amb el seu gestor de paquets.

!!! info "Abans de començar"
    - Maquinari i problemes amb targetes antigues: [Maquinari mínim i controladors antics](maquinari.md).
    - Repositoris sense subscripció i actualitzacions: [Proxmox VE 8 i 9](../plataformes/proxmox.md).
    - Windows a les VM: [Windows 11 i Server 2025 a Proxmox](windows-proxmox.md).
    - Agent QEMU i VirtIO a Linux, Windows i contenidors: [Guest additions](agent-convidats.md).
    - Un pool ZFS per disc, avaries, bloquejos i canvi de disc: [Discos ZFS independents](zfs-discos.md).

## Què hi ha de nou a la 9.3 (25/11/2026)

- Base **Debian 13.8**, nucli **7.0** (7.3 opcional), QEMU 11.1, LXC 7.0 i ZFS 2.4.
- Vista **SAN** per a LVM compartit i *multipath* de tot el clúster (iSCSI, Fibre Channel, NVMe over Fabrics).
- Instantànies com a cadenes de volums, ja aptes per a producció, sobre **LVM gruixut** (també compartit).
- **Identificador únic** per a cada VM i contenidor, que es manté en migracions i restauracions.
- **Mode de manteniment d'HA** des del web i regles d'afinitat negativa.
- El tallafocs amb **nftables** (`proxmox-firewall`) surt de la fase de proves, però encara cal activar-lo
  a mà; per defecte continua el d'iptables.
- Ceph Tentacle 20.2 per defecte; Ceph Umbrella 21.2 en proves.

!!! warning "Canvis que poden trencar coses en passar a la 9.3"
    - La validació de les regles del tallafocs és **més estricta**: regles que abans s'ignoraven ara
      s'apliquen i poden tallar trànsit. Després d'actualitzar, busca avisos de regles saltades al registre.
    - Si canvies d'iptables a nftables, cal **reiniciar les VM** en marxa.
    - Ampliar un LUN iSCSI ja existent demana tornar-lo a escanejar a mà.
    - No et deixarà restaurar la còpia d'una VM sobre una altra VM diferent sense `allow-identity-mismatch`.

## 1. Instal·lació

1. Descarrega la ISO de <https://www.proxmox.com/en/downloads> i **comprova el SHA-256** amb el que publica
   la mateixa pàgina (`sha256sum proxmox-ve_9.3-1.iso`).
2. Grava-la en un USB (`dd`, balenaEtcher o Rufus en mode DD). A la BIOS/UEFI: **VT-x/AMD-V activat**, i
   VT-d/AMD-Vi si vols passar targetes PCIe a les VM.
3. Durant l'instal·lador:
    - **Disc**: sense RAID per maquinari, tria **ZFS (RAID1)** amb dos discos; amb un sol disc, `ext4` o
      `xfs` (crea `local` i `local-lvm`).
    - **Xarxa**: IP fixa, passarel·la, DNS i un **FQDN** de veritat (p. ex. `pve01.empresa.lab`). Des de la
      9.3, l'instal·lador ja permet posar la **VLAN de gestió**.
    - **Contrasenya de root** llarga i un correu que llegeixis: hi arribaran els avisos.
4. Entra a `https://192.168.150.10:8006` (convenció de l'aula), usuari `root`, domini **Linux PAM**.
5. Configura els **repositoris sense subscripció** i actualitza amb `apt dist-upgrade`
   ([com fer-ho](../plataformes/proxmox.md)). L'avís de «No valid subscription» és normal.

## 2. Bastionatge després d'instal·lar

| Mesura | Com | Per què |
| --- | --- | --- |
| **2FA** per a `root@pam` | *Datacenter → Permissions → Two Factor* (TOTP o WebAuthn/passkey) | El web de gestió és la clau de totes les VM |
| Un usuari per persona | *Datacenter → Permissions → Users* (domini `pve`) + grup amb el rol mínim (`PVEVMUser`, `PVEAdmin`...) | Saber qui ha fet què; no compartir `root` |
| **Tokens d'API** per a scripts | *API Tokens*, amb *Privilege Separation* i només els permisos necessaris | Un token es revoca sense canviar contrasenyes |
| Tallafocs | *Datacenter → Firewall*: primer una regla que permeti **8006 i 22 des de la xarxa de gestió**, després activa'l | Si l'actives sense la regla, et quedes fora (cal entrar per consola) |
| SSH | Claus; `PermitRootLogin prohibit-password` a `/etc/ssh/sshd_config` | Contra la força bruta |
| Xarxa de gestió | El web (8006), l'SSH i la BMC (IPMI/iLO) en una VLAN que no vegin els alumnes ni les VM | Reduir qui pot arribar a la consola |
| Avisos | *Datacenter → Notifications*: correu o webhook (p. ex. Telegram) | Saber quan falla una còpia o un disc |

## 3. Xarxa: un pont amb VLAN

El pont `vmbr0` fa de commutador virtual. Amb **VLAN aware**, cada VM pot anar a una VLAN diferent només
posant l'etiqueta a la targeta de la VM (`tag=10`).

```text title="/etc/network/interfaces (exemple de l'aula)"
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

# Pont sense targeta física: xarxa aïllada (desplegament, laboratoris d'atac...)
auto vmbr1
iface vmbr1 inet manual
    bridge-ports none
    bridge-stp off
    bridge-fd 0
```

Aplica els canvis amb **`ifreload -a`** (o *Apply Configuration* al web). Si ho fas per SSH i t'equivoques,
perds la connexió: tingues a mà la consola de la BMC.

!!! tip "SDN"
    *Datacenter → SDN* crea zones i xarxes virtuals per a tot el clúster (VLAN, VXLAN, EVPN i, des de la 9.3,
    WireGuard amb estat en directe). Per a una aula amb un sol node, un pont VLAN-aware és suficient.

## 4. Emmagatzematge

| Nom | Tipus | Què hi va | Instantànies |
| --- | --- | --- | --- |
| `local` | Directori (`/var/lib/vz`) | ISO, plantilles de contenidors, còpies `vzdump`, *snippets* | Només amb qcow2 |
| `local-lvm` | LVM-thin | Discos de VM i contenidors | Sí |
| `local-zfs` | ZFS | Discos de VM i contenidors | Sí, i molt ràpides |
| NFS / SMB | Compartit (p. ex. TrueNAS) | ISO, còpies, discos | qcow2 |
| iSCSI / NVMe-TCP | Bloc compartit (p. ex. TrueNAS amb el seu connector) | Discos | Sí, amb el connector de TrueNAS o LVM amb cadenes de volums |
| PBS | Proxmox Backup Server | Còpies deduplicades | — |

```bash
pvesm status                       # espai lliure de cada emmagatzematge
pvesm list local --content iso     # ISO pujades
zpool status -x                    # amb ZFS: "all pools are healthy"
```

!!! warning "ZFS i memòria"
    ZFS fa servir la RAM com a memòria cau (ARC). En un node amb poca RAM, limita-la perquè no la tregui a les
    VM: `echo "options zfs zfs_arc_max=4294967296" > /etc/modprobe.d/zfs.conf` (4 GiB),
    `update-initramfs -u` i reinicia.

## 5. Màquines virtuals (`qm`)

Assistent del web: **Create VM** → *General* (ID i nom) → *OS* (ISO i tipus de sistema) → *System*
(màquina `q35`, BIOS **OVMF** si vols UEFI, disc EFI, TPM i agent QEMU) → *Disks* (**VirtIO SCSI single**,
`discard` i `IO thread`) → *CPU* (`x86-64-v2-AES` o `host`) → *Memory* → *Network* (**VirtIO**, pont i VLAN).

```bash
qm list                                   # VM i estat
qm start 110 ; qm shutdown 110            # apagat net (amb agent o ACPI)
qm config 110                             # configuració
qm set 110 --memory 8192 --cores 4        # canviar recursos (alguns, amb la VM apagada)
qm snapshot 110 abans-de-gpo --description "Abans de provar les GPO"
qm listsnapshot 110 ; qm rollback 110 abans-de-gpo
qm template 900                           # converteix una VM preparada en plantilla
qm clone 900 121 --name ubu-alumne01 --full   # còpia completa a partir de la plantilla
qm terminal 110                           # consola sèrie (si la VM en té)
```

!!! note "Instantània ≠ còpia de seguretat"
    Una instantània viu **al mateix disc** que la VM: si el disc es trenca, la perds. Serveix per tornar
    enrere en una prova; la còpia de veritat va a un altre lloc ([PBS](pbs.md)).

**Cloud-init** (per a Linux): una plantilla amb una imatge *cloud* d'Ubuntu o AlmaLinux i un disc cloud-init
permet clonar VM que ja arrenquen amb usuari, clau SSH i IP: `qm set 121 --ciuser alumne --sshkeys clau.pub
--ipconfig0 ip=10.10.10.31/24,gw=10.10.10.1`.

## 6. Contenidors LXC (`pct` i `pveam`)

Un contenidor comparteix el nucli del node: arrenca en segons i gasta pocs MB, però **només pot ser Linux** i
és menys aïllat que una VM.

### Plantilles amb `pveam`

```bash
pveam update                                     # baixa la LLISTA de plantilles (no actualitza contenidors)
pveam available --section system | grep -E "debian-13|ubuntu-26|almalinux-10"
pveam download local debian-13-standard_13.2-1_amd64.tar.zst   # posa el nom exacte que surti a la llista
pveam list local                                 # plantilles descarregades
pveam remove local:vztmpl/NOM_ANTIC.tar.zst      # treu plantilles velles
```

!!! warning "Què actualitza `pveam update` i què no"
    | Ordre | Què actualitza |
    | --- | --- |
    | `pveam update` | Només l'**índex** de plantilles disponibles (no toca res del que ja tens) |
    | `pveam download` | Descarrega una plantilla nova: els contenidors **nous** naixeran actualitzats |
    | `pct exec 300 -- apt update && pct exec 300 -- apt full-upgrade -y` | El **sistema d'un contenidor** ja creat (en AlmaLinux, `dnf upgrade`) |
    | `apt dist-upgrade` al node | Proxmox VE, el nucli i LXC, que comparteixen tots els contenidors |

    Un contenidor creat fa un any a partir d'una plantilla vella **no s'actualitza sol**. A més, Proxmox
    ofereix una plantilla de cada versió durant un temps: si una plantilla ja no surt a la llista, la versió
    del sistema probablement ha deixat de tenir suport ([Cicle de vida](../cicle-de-vida.md)).

### Crear i gestionar un contenidor

```bash
PLANTILLA=$(pveam list local | awk '/debian-13-standard/ {print $1; exit}')
pct create 300 "$PLANTILLA" --hostname ct-web --unprivileged 1 \
  --cores 1 --memory 512 --swap 512 --rootfs local-lvm:8 \
  --net0 name=eth0,bridge=vmbr0,tag=10,ip=dhcp \
  --features nesting=1 --ssh-public-keys ~/.ssh/id_ed25519.pub --start 1

pct list                       # contenidors i estat
pct enter 300                  # shell de root dins del contenidor
pct exec 300 -- apt update     # una ordre sense entrar-hi
pct snapshot 300 net
pct set 300 --memory 1024
pct stop 300 ; pct destroy 300 --purge
```

| Opció | Significat |
| --- | --- |
| `--unprivileged 1` | El root del contenidor és un usuari normal al node (*idmap*). **Sempre**, si no hi ha un motiu concret |
| `--features nesting=1` | Necessari perquè `systemd` funcioni bé a les distribucions noves |
| `keyctl=1` | Només si cal (algunes aplicacions dins de contenidors sense privilegis) |
| Docker dins d'LXC | Proxmox recomana **posar Docker en una VM**: en un contenidor depèn de *nesting* i es pot trencar en actualitzar |

!!! tip "Imatges OCI (Docker Hub) com a contenidors"
    Des de la 9.1, *local → CT Templates → Pull from OCI Registry* baixa una imatge d'un registre
    (`docker.io/library/nginx:...`) i en fa un contenidor LXC. És una funció en **fase de proves**; la 9.3
    hi afegeix correccions de seguretat contra imatges malicioses. Només imatges oficials o verificades.

## 7. Còpies amb `vzdump`

| Mode | Què fa | Aturada |
| --- | --- | --- |
| **snapshot** | Copia amb la VM en marxa; amb l'agent QEMU, congela el sistema de fitxers perquè la còpia sigui coherent | Cap |
| suspend | Suspèn la VM mentre en fa una instantània | Breu |
| stop | Apaga, copia i engega | Tota la còpia |

```bash
vzdump 110 --mode snapshot --storage local --compress zstd   # còpia puntual
```

Les còpies programades es fan a *Datacenter → Backup → Add*: horari, VM, mode, emmagatzematge i **retenció**
(p. ex. `keep-daily=7, keep-weekly=4, keep-monthly=6`). Si l'emmagatzematge és un PBS, les còpies seran
incrementals i deduplicades: [Proxmox Backup Server](pbs.md).

## 8. Clúster i alta disponibilitat (resum)

- `pvecm create aula` al primer node i `pvecm add IP_DEL_PRIMER` als altres. Cal la **mateixa versió** i
  hora sincronitzada.
- El clúster necessita **quòrum** (majoria): amb **3 nodes** en pot caure un; amb 2, afegeix un **QDevice**.
- HA reinicia les VM d'un node caigut en un altre, **si els discos són compartits** (Ceph, NFS, iSCSI) o
  replicats amb ZFS.
- Abans d'aturar un node per manteniment: *Node → HA → Maintenance mode* (des de la 9.3, al web), que en
  treu les VM.

El clúster de 3 nodes niuats per a HA és a l'activitat d'alta disponibilitat de 0378.

## Xuleta

| Vull... | Ordre |
| --- | --- |
| Versions de tot | `pveversion -v` |
| Estat del clúster | `pvecm status` |
| Registre d'una tasca que ha fallat | Web: *Tasks* (a baix) → doble clic |
| Desbloquejar una VM «locked» després d'una còpia interrompuda | `qm unlock 110` |
| Veure en quin nucli estic | `uname -r` |
| Revisar maquinari i VM Windows | `bash scripts/proxmox/comprueba-nodo.sh` ([Maquinari](maquinari.md)) |

## Autoavaluació

??? question "1. Has fet `pveam update` i un contenidor creat l'any passat encara té paquets vells. Per què?"
    `pveam update` només baixa la **llista de plantilles**. El contenidor ja creat s'actualitza per dins:
    `pct exec ID -- apt full-upgrade` (o `dnf upgrade` a AlmaLinux).

??? question "2. Vols que 40 alumnes tinguin una VM Ubuntu idèntica. Com ho fas amb menys feina?"
    Prepares una VM, la converteixes en **plantilla** (`qm template`) i en fas **clons** (`qm clone`); amb
    cloud-init, cada clon arrenca amb el seu usuari, clau i IP.

??? question "3. Actives el tallafocs del Datacenter i et quedes sense web. Què ha passat i com ho arregles?"
    La política per defecte bloqueja l'entrada i no hi havia cap regla per al port 8006. Entra per la
    **consola** (BMC o pantalla), `pve-firewall stop`, afegeix la regla per a la xarxa de gestió i torna'l a
    activar.

??? question "4. Per què és millor `x86-64-v2-AES` que `host` en un clúster amb un node Opteron i un de Xeon nou?"
    Amb `host`, la VM veu instruccions que només té el Xeon (AVX2...) i la **migració en calent** al node
    Opteron falla. `x86-64-v2-AES` és comú a tots dos.

??? question "5. Quina diferència hi ha entre una instantània i una còpia `vzdump`?"
    La instantània és al mateix disc i serveix per tornar enrere ràpid; la còpia és un fitxer (o un PBS) en
    **un altre lloc**, que sobreviu si el disc o el node es perden.

Fonts: [Proxmox VE 9.3](https://www.proxmox.com/en/about/company-details/press-releases/proxmox-virtual-environment-9-3) ·
[notes de versió](https://pve.proxmox.com/wiki/Roadmap) · [manual d'administració](https://pve.proxmox.com/pve-docs/).
