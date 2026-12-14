# 🔴 Discos ZFS independents: avaries, bloquejos i migració

!!! abstract "En 1 minut"
    Molts nodes d'aula o reaprofitats tenen discos de mides diferents i cap controladora RAID. Una opció
    senzilla és fer **un pool ZFS per disc** (`disc1`, `disc2`...) i repartir-hi les VM. Hi guanyes
    instantànies, compressió i la detecció d'errors de ZFS, però **sense redundància**: si un disc mor, les
    seves VM només tornen **des de la còpia** (PBS). Aquest apartat explica com muntar-ho; com vigilar els
    discos (`zpool status`, scrub, SMART); com treure el **bloqueig** (*lock*) de les VM i els contenidors que
    s'han apagat malament; i com **passar-ho tot** d'un disc que falla a un de nou.

## Discos independents o RAID ZFS?

| | Un pool per disc (aquest apartat) | Mirall o RAIDZ |
| --- | --- | --- |
| Discos de mides diferents | ✅ Cadascun fa el seu pool | ❌ Es perd la diferència (mana el més petit) |
| Si mor un disc | ❌ Les VM d'aquell disc s'aturen i cal **restaurar-les des de PBS** | ✅ Tot continua funcionant; es canvia el disc en calent |
| Errors de lectura | ZFS els **detecta** però **no els pot reparar** (només les metadades, que guarda dues vegades) | ZFS els **detecta i els repara** amb la còpia bona |
| Espai útil | 100 % | 50 % (mirall), n−1 o n−2 discos (RAIDZ) |
| Per a | Laboratoris, VM que es poden refer, node amb **PBS** al costat | Dades que no poden parar |

!!! danger "Sense redundància, la còpia és obligatòria"
    Amb discos independents, el **PBS** ([guia](pbs.md)) no és opcional: és l'únic que tens si un disc es mor.
    Programa còpies cada nit i prova de tant en tant que se'n pot restaurar alguna.

## 1. Preparar els discos

1. Identifica els discos per un nom **que no canviï** (`/dev/disk/by-id/...`), no per `sdb`/`sdc`, que poden
   canviar d'ordre en reiniciar:

    ```bash
    lsblk -o NAME,SIZE,MODEL,SERIAL,ROTA
    ls -l /dev/disk/by-id/ | grep -v part      # ata-..., nvme-..., wwn-...
    ```

2. Esborra el que hi hagi (⚠️ **destrueix les dades del disc**; comprova dues vegades que és el bo):

    ```bash
    DISC=/dev/disk/by-id/ata-WDC_WD10EZEX-00BN5A0_WD-WCC3F0000001
    wipefs -a "$DISC" && sgdisk --zap-all "$DISC"
    ```

3. Crea un pool per disc i afegeix-lo a Proxmox com a emmagatzematge:

    ```bash
    zpool create -o ashift=12 -O compression=lz4 -O atime=off disc1 "$DISC"
    pvesm add zfspool disc1 --pool disc1 --content images,rootdir --sparse 1
    zpool status disc1
    ```

    Des del web és el mateix: *Node → Disks → ZFS → Create: ZFS*, nivell **Single Disk**, amb *Add Storage*
    marcat.

| Opció | Per què |
| --- | --- |
| `ashift=12` | Sectors de 4 KiB, els de tots els discos actuals (també els que diuen 512 per compatibilitat) |
| `compression=lz4` | Comprimeix sense gairebé gastar CPU; sol estalviar espai i fins i tot accelerar |
| `atime=off` | No escriu a cada lectura |
| `--sparse 1` | Discos *thin*: només ocupen el que fan servir (cal **TRIM** a les VM: [guest additions](agent-convidats.md)) |
| Mateix nom de pool i d'emmagatzematge | Si un dia canvies el disc i fas un pool nou **amb el mateix nom**, les configuracions de les VM continuen servint |

!!! tip "Repartir la feina"
    Posa les VM importants en discos diferents i **mai les dues còpies d'un servei** (p. ex. dos controladors
    de domini) al mateix disc. Mira que cap pool passi del **80 %**: a partir d'aquí, ZFS va lent.

## 2. Vigilar els discos

| Què | Ordre | Quan |
| --- | --- | --- |
| Estat ràpid | `zpool status -x` (ha de dir *all pools are healthy*) | Cada dia (ho fa l'script de sota) |
| Detall i fitxers danyats | `zpool status -v disc1` | Quan hi ha errors |
| **Scrub**: llegir-ho tot i comprovar els checksums | `zpool scrub disc1` · aturar-lo: `zpool scrub -s disc1` | Proxmox ja en programa un cada mes (`/etc/cron.d/zfsutils-linux`) |
| SMART | `smartctl -a /dev/sdb` · prova llarga: `smartctl -t long /dev/sdb` | Mensual; i sempre que surtin errors |
| Avisos | ZED (*ZFS Event Daemon*) envia els errors pel sistema de **notificacions** de Proxmox (*Datacenter → Notifications*) | Sempre actiu |

### Com es llegeix `zpool status`

```text
  pool: disc1
 state: ONLINE
status: One or more devices has experienced an error resulting in data corruption.
  scan: scrub repaired 0B in 01:02:03 with 2 errors on Sun Dec 13 01:26:04 2026
config:
        NAME                                     STATE     READ WRITE CKSUM
        disc1                                    ONLINE       0     0     0
          ata-WDC_WD10EZEX-..._WD-WCC3F0000001   ONLINE       3     0    12

errors: Permanent errors have been detected in the following files:
        disc1/vm-110-disk-0:<0x1>
```

| Camp | Què vol dir | Què fer |
| --- | --- | --- |
| `READ` / `WRITE` | El disc no ha pogut llegir o escriure | Mira **SMART** i el **cable**/port SATA. Si es repeteix, canvia el disc |
| `CKSUM` | El disc ha retornat dades **diferents** de les que s'hi van escriure | Cable, controladora, RAM (sense ECC) o disc. Sense redundància, **no es repara** |
| `Permanent errors ... disc1/vm-110-disk-0` | Aquell disc de VM té blocs malmesos | Restaura **aquella** VM des de PBS i torna a fer el scrub |
| `state: SUSPENDED` | ZFS ha **aturat** tota l'E/S del pool (el disc ha desaparegut) | Les VM es pengen. Vegeu la secció 4 |
| `zpool clear disc1` | Posa els comptadors a zero | **Només** després d'arreglar la causa i de passar un scrub net |

## 3. Bloqueigs (*locks*) de VM i contenidors

Proxmox posa una línia `lock:` a la configuració mentre fa una feina perquè ningú toqui la VM a mitges. Si la
feina es talla (apagada del node, disc que falla, una còpia que es penja), el bloqueig es queda i la VM no
arrenca ni es pot modificar: *«VM is locked (backup)»*.

| Bloqueig | Ve de | Abans de treure'l |
| --- | --- | --- |
| `backup` | `vzdump` / PBS | Que no hi hagi cap còpia en marxa (`pgrep -a vzdump`, *Tasks*) |
| `snapshot`, `snapshot-delete` | Instantània a mitges | Mira `qm listsnapshot ID`: si n'ha quedat una de mig feta, esborra-la amb `--force` |
| `migrate` | Migració entre nodes | Que la VM no estigui en marxa a **l'altre** node |
| `clone`, `create`, `disk` | Clonar, crear o moure un disc | Que la tasca hagi acabat (o fallat) a *Tasks* |
| `rollback` | Tornar a una instantània | Torna a fer el *rollback* o comprova els discos |
| `suspended` | VM hibernada | `qm resume ID`, no treure el bloqueig |

```bash
grep -H "^lock:" /etc/pve/qemu-server/*.conf /etc/pve/lxc/*.conf    # què està bloquejat
qm unlock 110                       # VM
pct unlock 300                      # contenidor
qm delsnapshot 110 nom --force      # instantània que s'ha quedat a mitges
```

!!! warning "Abans de treure un bloqueig"
    Un bloqueig **protegeix**: si el treus mentre una còpia o una migració encara treballa, pots acabar amb
    dues còpies de la VM en marxa o un disc corrupte. Mira sempre primer el **registre de tasques** (a baix del
    web) i els processos.

### Una VM o un contenidor que no s'atura

```bash
qm stop 110                         # atura «a la força» (sense ACPI ni agent)
qm stop 110 --skiplock 1            # si a més té un bloqueig (només root)
cat /var/run/qemu-server/110.pid    # PID del procés QEMU, si encara no mor
pct stop 300 --skiplock 1           # contenidor
lxc-stop -n 300 -k                  # contenidor que no respon (el mata)
```

Si una VM tenia el sistema de fitxers **congelat** per una còpia que s'ha tallat, primer
`qm guest cmd 110 fsfreeze-thaw` ([guest additions](agent-convidats.md)).

!!! danger "Processos en estat «D» amb un pool SUSPENDED"
    Si el disc ha desaparegut, els processos de les VM queden en estat **D** (esperant el disc) i **ni
    `kill -9` els atura**. No perdis el temps: atura les altres VM netament i **reinicia el node**.

## 4. El disc falla: passar-ho tot a un disc nou

Primer, **quin cas és**:

| Situació | Senyals | Camí |
| --- | --- | --- |
| **A.** El disc encara funciona però avisa | SMART amb sectors reassignats o pendents, alguns `READ`/`CKSUM` | Moure les VM en calent (A1) o copiar el pool sencer (A2) |
| **B.** El disc gairebé no respon | Pool `SUSPENDED`/`FAULTED`, errors constants | Importar només de lectura i salvar el que es pugui |
| **C.** El disc ha mort | No apareix a `lsblk` | Restaurar des de PBS |

Abans de res: **una còpia a PBS de les VM d'aquell disc**, si encara es pot fer, i el disc nou connectat i
preparat (secció 1).

### A1. Moure disc a disc, en calent (el més senzill)

Proxmox copia el disc d'una VM **mentre funciona** i, en acabar, l'esborra de l'origen:

```bash
qm disk move 110 scsi0 disc2 --delete 1        # cada disc de cada VM que hi hagi a disc1
pct stop 300
pct move-volume 300 rootfs disc2 --delete 1    # contenidors: aturats
pct start 300
```

Al web: *VM → Hardware → disc → Disk Action → Move Storage* (marca *Delete source*). Si la còpia troba un bloc
que no es pot llegir, s'atura: aquella VM s'ha de restaurar des de PBS (cas C).

### A2. Copiar el pool sencer al disc nou (sense tocar res de Proxmox)

ZFS pot convertir un pool d'un disc en un **mirall temporal**: copia (*resilver*) tot al disc nou mentre les
VM funcionen. Després es treu el vell. El pool **es diu igual**, i per això Proxmox no se n'adona:

```bash
zpool attach disc1 /dev/disk/by-id/ata-VELL... /dev/disk/by-id/ata-NOU...
zpool status disc1        # «resilver in progress»: espera que acabi (pot trigar hores)
zpool detach disc1 /dev/disk/by-id/ata-VELL...
zpool status disc1        # només hi queda el nou
```

`zpool replace disc1 VELL NOU` fa el mateix en una sola ordre. El disc nou ha de ser **igual o més gran**. Si
el *resilver* acaba amb *Permanent errors*, els volums que surten a la llista s'han de restaurar des de PBS;
la resta són bons.

### B. Disc que gairebé no respon: importar-lo només de lectura

Un pool importat **només de lectura** no escriu res al disc malalt i sovint permet salvar els volums:

```bash
zpool export -f disc1                      # si encara hi era (pot fallar si està SUSPENDED: reinicia)
zpool import -o readonly=on disc1
zfs list -t volume -r disc1                # discos de VM: disc1/vm-110-disk-0 ...

# Per a cada disc que vulguis salvar: crea'n un d'igual a disc2 i copia'l bloc a bloc
pvesm alloc disc2 110 vm-110-disk-0 32G    # mateixa mida que el VOLSIZE de zfs list
qemu-img convert -p -O raw /dev/zvol/disc1/vm-110-disk-0 /dev/zvol/disc2/vm-110-disk-0
sed -i 's#disc1:vm-110-disk-0#disc2:vm-110-disk-0#' /etc/pve/qemu-server/110.conf
```

!!! note "Si `zpool import` falla"
    `zpool import -F disc1` torna a un estat de fa uns segons (descarta les últimes escriptures). És l'últim
    recurs abans de restaurar: llegeix l'avís que mostra abans de confirmar-lo.

### C. Disc mort: restaurar des de PBS al disc nou

```bash
pvesm remove disc1                         # treu l'emmagatzematge mort de la configuració (no esborra res)
# ...canvia el disc físic i fes el pool nou (secció 1). Si li poses el mateix nom («disc1»), fes pvesm add igual.

# Restaurar amb el mateix ID, sobre l'emmagatzematge nou:
qmrestore pbs01:backup/vm/110/2026-12-13T01:00:00Z 110 --storage disc1 --force 1
pct restore 300 pbs01:backup/ct/300/2026-12-13T01:05:00Z --storage disc1 --force 1
```

El nom exacte de cada còpia surt a `pvesm list pbs01` o al web: *pbs01 → Backups → Restore*. Amb `--force`, la
VM antiga (que apuntava al disc mort) se substitueix.

### Al final, sempre

- [ ] `zpool status -x` net i un **scrub** del pool nou.
- [ ] Engegar cada VM i comprovar que funciona.
- [ ] Còpia a PBS de les VM restaurades.
- [ ] Treure el disc vell **amb l'etiqueta** «avariat» i esborrar-lo de manera segura abans de llençar-lo.

## 5. Revisa-ho tot d'un cop

L'script **només llegeix**. Per cada pool, mostra l'estat, els errors per disc, els fitxers danyats, quan es va
fer l'últim scrub, l'espai i l'estat SMART. A més, llista les VM i els contenidors **bloquejats** i diu si hi
ha alguna tasca en marxa que ho expliqui.

```bash
sudo apt install -y smartmontools
sudo bash Al-Dia/scripts/proxmox/comprueba-zfs.sh
```

??? note "Codi complet: `scripts/proxmox/comprueba-zfs.sh`"
    ```bash
    --8<-- "scripts/proxmox/comprueba-zfs.sh"
    ```

## Autoavaluació

??? question "1. Un pool d'un sol disc mostra `CKSUM 12` i un *Permanent error* a `disc1/vm-110-disk-0`. Per què ZFS no ho ha reparat?"
    Perquè **no té una altra còpia** de les dades: sense mirall ni RAIDZ, ZFS detecta el dany però no el pot
    corregir. Cal restaurar la VM 110 des de PBS.

??? question "2. La VM 110 diu «VM is locked (backup)» al matí. Què comproves abans de fer `qm unlock 110`?"
    Que **no hi hagi cap còpia en marxa** (registre de tasques, `pgrep -a vzdump`). Si la còpia s'ha
    tallat, també que el sistema de fitxers no hagi quedat congelat (`fsfreeze-status`).

??? question "3. Un disc té sectors pendents a SMART però encara funciona. Com passes les VM a un disc nou sense aturar-les?"
    `qm disk move ID scsi0 disc2 --delete 1` per a cada disc, o bé `zpool attach` del disc nou al pool,
    esperar el *resilver* i `zpool detach` del vell.

??? question "4. Per què és útil donar al pool nou el mateix nom que tenia el que s'ha mort?"
    Perquè les configuracions de les VM (`disc1:vm-110-disk-0`) i l'emmagatzematge de Proxmox continuen sent
    vàlids: només cal restaurar les dades.

??? question "5. El pool està SUSPENDED i `kill -9` no atura el procés de la VM. Què fas?"
    Res més amb aquell procés: està en estat **D** esperant un disc que no hi és. Atura netament la resta de VM
    i **reinicia el node**. Després, segons l'estat del disc, el cas B o el C.

Fonts: [ZFS on Linux a Proxmox VE](https://pve.proxmox.com/wiki/ZFS_on_Linux) ·
[manual de `zpool`](https://openzfs.github.io/openzfs-docs/man/master/8/zpool.8.html) ·
[`qm`](https://pve.proxmox.com/pve-docs/qm.1.html) · [`pct`](https://pve.proxmox.com/pve-docs/pct.1.html).
