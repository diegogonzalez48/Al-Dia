# 🔴 Discos ZFS independientes: averías, bloqueos y migración

!!! abstract "En 1 minuto"
    Muchos nodos de aula o reaprovechados tienen discos de tamaños distintos y ninguna controladora RAID. Una
    opción sencilla es hacer **un pool ZFS por disco** (`disco1`, `disco2`...) y repartir en ellos las VM.
    Ganas instantáneas, compresión y la detección de errores de ZFS, pero **sin redundancia**: si un disco
    muere, sus VM solo vuelven **desde la copia** (PBS). Este apartado explica cómo montarlo; cómo vigilar los
    discos (`zpool status`, scrub, SMART); cómo quitar el **bloqueo** (*lock*) de las VM y los contenedores que
    se han apagado mal; y cómo **pasarlo todo** de un disco que falla a uno nuevo.

## ¿Discos independientes o RAID ZFS?

| | Un pool por disco (este apartado) | Espejo o RAIDZ |
| --- | --- | --- |
| Discos de tamaños distintos | ✅ Cada uno hace su pool | ❌ Se pierde la diferencia (manda el más pequeño) |
| Si muere un disco | ❌ Las VM de ese disco se paran y hay que **restaurarlas desde PBS** | ✅ Todo sigue funcionando; el disco se cambia en caliente |
| Errores de lectura | ZFS los **detecta** pero **no puede repararlos** (solo los metadatos, que guarda dos veces) | ZFS los **detecta y los repara** con la copia buena |
| Espacio útil | 100 % | 50 % (espejo), n−1 o n−2 discos (RAIDZ) |
| Para | Laboratorios, VM que se pueden rehacer, nodo con **PBS** al lado | Datos que no pueden parar |

!!! danger "Sin redundancia, la copia es obligatoria"
    Con discos independientes, el **PBS** ([guía](pbs.md)) no es opcional: es lo único que tienes si un disco
    muere. Programa copias cada noche y prueba de vez en cuando que se puede restaurar alguna.

## 1. Preparar los discos

1. Identifica los discos por un nombre **que no cambie** (`/dev/disk/by-id/...`), no por `sdb`/`sdc`, que
   pueden cambiar de orden al reiniciar:

    ```bash
    lsblk -o NAME,SIZE,MODEL,SERIAL,ROTA
    ls -l /dev/disk/by-id/ | grep -v part      # ata-..., nvme-..., wwn-...
    ```

2. Borra lo que haya (⚠️ **destruye los datos del disco**; comprueba dos veces que es el bueno):

    ```bash
    DISCO=/dev/disk/by-id/ata-WDC_WD10EZEX-00BN5A0_WD-WCC3F0000001
    wipefs -a "$DISCO" && sgdisk --zap-all "$DISCO"
    ```

3. Crea un pool por disco y añádelo a Proxmox como almacenamiento:

    ```bash
    zpool create -o ashift=12 -O compression=lz4 -O atime=off disco1 "$DISCO"
    pvesm add zfspool disco1 --pool disco1 --content images,rootdir --sparse 1
    zpool status disco1
    ```

    Desde la web es lo mismo: *Node → Disks → ZFS → Create: ZFS*, nivel **Single Disk**, con *Add Storage*
    marcado.

| Opción | Por qué |
| --- | --- |
| `ashift=12` | Sectores de 4 KiB, los de todos los discos actuales (también los que dicen 512 por compatibilidad) |
| `compression=lz4` | Comprime casi sin gastar CPU; suele ahorrar espacio e incluso acelerar |
| `atime=off` | No escribe en cada lectura |
| `--sparse 1` | Discos *thin*: solo ocupan lo que usan (hace falta **TRIM** en las VM: [guest additions](agente-invitados.md)) |
| Mismo nombre de pool y de almacenamiento | Si un día cambias el disco y haces un pool nuevo **con el mismo nombre**, las configuraciones de las VM siguen sirviendo |

!!! tip "Repartir el trabajo"
    Pon las VM importantes en discos distintos y **nunca las dos copias de un servicio** (p. ej. dos
    controladores de dominio) en el mismo disco. Vigila que ningún pool pase del **80 %**: a partir de ahí, ZFS
    va lento.

## 2. Vigilar los discos

| Qué | Orden | Cuándo |
| --- | --- | --- |
| Estado rápido | `zpool status -x` (debe decir *all pools are healthy*) | Cada día (lo hace el script de abajo) |
| Detalle y ficheros dañados | `zpool status -v disco1` | Cuando hay errores |
| **Scrub**: leerlo todo y comprobar los checksums | `zpool scrub disco1` · pararlo: `zpool scrub -s disco1` | Proxmox ya programa uno cada mes (`/etc/cron.d/zfsutils-linux`) |
| SMART | `smartctl -a /dev/sdb` · prueba larga: `smartctl -t long /dev/sdb` | Mensual; y siempre que salgan errores |
| Avisos | ZED (*ZFS Event Daemon*) envía los errores por el sistema de **notificaciones** de Proxmox (*Datacenter → Notifications*) | Siempre activo |

### Cómo se lee `zpool status`

```text
  pool: disco1
 state: ONLINE
status: One or more devices has experienced an error resulting in data corruption.
  scan: scrub repaired 0B in 01:02:03 with 2 errors on Sun Dec 13 01:26:04 2026
config:
        NAME                                     STATE     READ WRITE CKSUM
        disco1                                   ONLINE       0     0     0
          ata-WDC_WD10EZEX-..._WD-WCC3F0000001   ONLINE       3     0    12

errors: Permanent errors have been detected in the following files:
        disco1/vm-110-disk-0:<0x1>
```

| Campo | Qué significa | Qué hacer |
| --- | --- | --- |
| `READ` / `WRITE` | El disco no ha podido leer o escribir | Mira **SMART** y el **cable**/puerto SATA. Si se repite, cambia el disco |
| `CKSUM` | El disco ha devuelto datos **distintos** de los que se escribieron | Cable, controladora, RAM (sin ECC) o disco. Sin redundancia, **no se repara** |
| `Permanent errors ... disco1/vm-110-disk-0` | Ese disco de VM tiene bloques dañados | Restaura **esa** VM desde PBS y repite el scrub |
| `state: SUSPENDED` | ZFS ha **parado** toda la E/S del pool (el disco ha desaparecido) | Las VM se cuelgan. Ver la sección 4 |
| `zpool clear disco1` | Pone los contadores a cero | **Solo** después de arreglar la causa y de pasar un scrub limpio |

## 3. Bloqueos (*locks*) de VM y contenedores

Proxmox pone una línea `lock:` en la configuración mientras hace un trabajo, para que nadie toque la VM a
medias. Si el trabajo se corta (apagado del nodo, disco que falla, una copia que se cuelga), el bloqueo se
queda y la VM no arranca ni se puede modificar: *«VM is locked (backup)»*.

| Bloqueo | Viene de | Antes de quitarlo |
| --- | --- | --- |
| `backup` | `vzdump` / PBS | Que no haya ninguna copia en marcha (`pgrep -a vzdump`, *Tasks*) |
| `snapshot`, `snapshot-delete` | Instantánea a medias | Mira `qm listsnapshot ID`: si ha quedado una a medias, bórrala con `--force` |
| `migrate` | Migración entre nodos | Que la VM no esté en marcha en **el otro** nodo |
| `clone`, `create`, `disk` | Clonar, crear o mover un disco | Que la tarea haya terminado (o fallado) en *Tasks* |
| `rollback` | Volver a una instantánea | Repite el *rollback* o comprueba los discos |
| `suspended` | VM hibernada | `qm resume ID`, no quitar el bloqueo |

```bash
grep -H "^lock:" /etc/pve/qemu-server/*.conf /etc/pve/lxc/*.conf    # qué está bloqueado
qm unlock 110                       # VM
pct unlock 300                      # contenedor
qm delsnapshot 110 nombre --force   # instantánea que ha quedado a medias
```

!!! warning "Antes de quitar un bloqueo"
    Un bloqueo **protege**: si lo quitas mientras una copia o una migración todavía trabaja, puedes acabar con
    dos copias de la VM en marcha o un disco corrupto. Mira siempre antes el **registro de tareas** (abajo en
    la web) y los procesos.

### Una VM o un contenedor que no se para

```bash
qm stop 110                         # para «a la fuerza» (sin ACPI ni agente)
qm stop 110 --skiplock 1            # si además tiene un bloqueo (solo root)
cat /var/run/qemu-server/110.pid    # PID del proceso QEMU, si aún no muere
pct stop 300 --skiplock 1           # contenedor
lxc-stop -n 300 -k                  # contenedor que no responde (lo mata)
```

Si una VM tenía el sistema de ficheros **congelado** por una copia que se cortó, primero
`qm guest cmd 110 fsfreeze-thaw` ([guest additions](agente-invitados.md)).

!!! danger "Procesos en estado «D» con un pool SUSPENDED"
    Si el disco ha desaparecido, los procesos de las VM quedan en estado **D** (esperando el disco) y **ni
    `kill -9` los para**. No pierdas el tiempo: para limpiamente las demás VM y **reinicia el nodo**.

## 4. El disco falla: pasarlo todo a un disco nuevo

Primero, **qué caso es**:

| Situación | Señales | Camino |
| --- | --- | --- |
| **A.** El disco aún funciona pero avisa | SMART con sectores reasignados o pendientes, algunos `READ`/`CKSUM` | Mover las VM en caliente (A1) o copiar el pool entero (A2) |
| **B.** El disco casi no responde | Pool `SUSPENDED`/`FAULTED`, errores constantes | Importar solo en lectura y salvar lo que se pueda |
| **C.** El disco ha muerto | No aparece en `lsblk` | Restaurar desde PBS |

Antes de nada: **una copia en PBS de las VM de ese disco**, si aún se puede hacer, y el disco nuevo conectado y
preparado (sección 1).

### A1. Mover disco a disco, en caliente (lo más sencillo)

Proxmox copia el disco de una VM **mientras funciona** y, al terminar, lo borra del origen:

```bash
qm disk move 110 scsi0 disco2 --delete 1        # cada disco de cada VM que haya en disco1
pct stop 300
pct move-volume 300 rootfs disco2 --delete 1    # contenedores: parados
pct start 300
```

En la web: *VM → Hardware → disco → Disk Action → Move Storage* (marca *Delete source*). Si la copia encuentra
un bloque que no se puede leer, se para: esa VM se restaura desde PBS (caso C).

### A2. Copiar el pool entero al disco nuevo (sin tocar nada de Proxmox)

ZFS puede convertir un pool de un disco en un **espejo temporal**: copia (*resilver*) todo al disco nuevo
mientras las VM funcionan. Después se quita el viejo. El pool **se llama igual**, y por eso Proxmox ni se
entera:

```bash
zpool attach disco1 /dev/disk/by-id/ata-VIEJO... /dev/disk/by-id/ata-NUEVO...
zpool status disco1        # «resilver in progress»: espera a que acabe (puede tardar horas)
zpool detach disco1 /dev/disk/by-id/ata-VIEJO...
zpool status disco1        # solo queda el nuevo
```

`zpool replace disco1 VIEJO NUEVO` hace lo mismo en una sola orden. El disco nuevo debe ser **igual o más
grande**. Si el *resilver* termina con *Permanent errors*, los volúmenes de la lista se restauran desde PBS; el
resto son buenos.

### B. Disco que casi no responde: importarlo solo en lectura

Un pool importado **solo en lectura** no escribe nada en el disco enfermo y a menudo permite salvar los volúmenes:

```bash
zpool export -f disco1                      # si aún estaba (puede fallar si está SUSPENDED: reinicia)
zpool import -o readonly=on disco1
zfs list -t volume -r disco1                # discos de VM: disco1/vm-110-disk-0 ...

# Para cada disco que quieras salvar: crea uno igual en disco2 y cópialo bloque a bloque
pvesm alloc disco2 110 vm-110-disk-0 32G    # mismo tamaño que el VOLSIZE de zfs list
qemu-img convert -p -O raw /dev/zvol/disco1/vm-110-disk-0 /dev/zvol/disco2/vm-110-disk-0
sed -i 's#disco1:vm-110-disk-0#disco2:vm-110-disk-0#' /etc/pve/qemu-server/110.conf
```

!!! note "Si `zpool import` falla"
    `zpool import -F disco1` vuelve a un estado de hace unos segundos (descarta las últimas escrituras). Es el
    último recurso antes de restaurar: lee el aviso que muestra antes de confirmarlo.

### C. Disco muerto: restaurar desde PBS en el disco nuevo

```bash
pvesm remove disco1                         # quita el almacenamiento muerto de la configuración (no borra nada)
# ...cambia el disco físico y haz el pool nuevo (sección 1). Si le pones el mismo nombre («disco1»), repite pvesm add.

# Restaurar con el mismo ID, sobre el almacenamiento nuevo:
qmrestore pbs01:backup/vm/110/2026-12-13T01:00:00Z 110 --storage disco1 --force 1
pct restore 300 pbs01:backup/ct/300/2026-12-13T01:05:00Z --storage disco1 --force 1
```

El nombre exacto de cada copia sale en `pvesm list pbs01` o en la web: *pbs01 → Backups → Restore*. Con
`--force`, la VM antigua (que apuntaba al disco muerto) se sustituye.

### Al final, siempre

- [ ] `zpool status -x` limpio y un **scrub** del pool nuevo.
- [ ] Arrancar cada VM y comprobar que funciona.
- [ ] Copia en PBS de las VM restauradas.
- [ ] Retirar el disco viejo **con la etiqueta** «averiado» y borrarlo de forma segura antes de tirarlo.

## 5. Revísalo todo de una vez

El script **solo lee**. Por cada pool, muestra el estado, los errores por disco, los ficheros dañados, cuándo
se hizo el último scrub, el espacio y el estado SMART. Además, lista las VM y los contenedores **bloqueados** y
dice si hay alguna tarea en marcha que lo explique.

```bash
sudo apt install -y smartmontools
sudo bash Al-Dia/scripts/proxmox/comprueba-zfs.sh
```

??? note "Código completo: `scripts/proxmox/comprueba-zfs.sh`"
    ```bash
    --8<-- "scripts/proxmox/comprueba-zfs.sh"
    ```

## Autoevaluación

??? question "1. Un pool de un solo disco muestra `CKSUM 12` y un *Permanent error* en `disco1/vm-110-disk-0`. ¿Por qué ZFS no lo ha reparado?"
    Porque **no tiene otra copia** de los datos: sin espejo ni RAIDZ, ZFS detecta el daño pero no puede
    corregirlo. Hay que restaurar la VM 110 desde PBS.

??? question "2. La VM 110 dice «VM is locked (backup)» por la mañana. ¿Qué compruebas antes de hacer `qm unlock 110`?"
    Que **no haya ninguna copia en marcha** (registro de tareas, `pgrep -a vzdump`). Si la copia se cortó,
    también que el sistema de ficheros no haya quedado congelado (`fsfreeze-status`).

??? question "3. Un disco tiene sectores pendientes en SMART pero aún funciona. ¿Cómo pasas las VM a un disco nuevo sin pararlas?"
    `qm disk move ID scsi0 disco2 --delete 1` para cada disco, o bien `zpool attach` del disco nuevo al pool,
    esperar el *resilver* y `zpool detach` del viejo.

??? question "4. ¿Por qué es útil dar al pool nuevo el mismo nombre que tenía el que ha muerto?"
    Porque las configuraciones de las VM (`disco1:vm-110-disk-0`) y el almacenamiento de Proxmox siguen siendo
    válidos: solo hay que restaurar los datos.

??? question "5. El pool está SUSPENDED y `kill -9` no para el proceso de la VM. ¿Qué haces?"
    Nada más con ese proceso: está en estado **D** esperando un disco que no está. Para limpiamente el resto de
    VM y **reinicia el nodo**. Después, según el estado del disco, el caso B o el C.

Fuentes: [ZFS on Linux en Proxmox VE](https://pve.proxmox.com/wiki/ZFS_on_Linux) ·
[manual de `zpool`](https://openzfs.github.io/openzfs-docs/man/master/8/zpool.8.html) ·
[`qm`](https://pve.proxmox.com/pve-docs/qm.1.html) · [`pct`](https://pve.proxmox.com/pve-docs/pct.1.html).
