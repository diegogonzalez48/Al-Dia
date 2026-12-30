# 🔴 Proxmox Backup Server 4.2

!!! abstract "En 1 minuto"
    **Proxmox Backup Server** (PBS) guarda las copias de las VM y los contenedores de Proxmox VE (y de
    servidores Linux) en trozos **deduplicados**: tras la primera, cada copia solo envía lo que ha cambiado.
    Puede **cifrar en el cliente** (el PBS no ve los datos), **verificar** que las copias se pueden leer,
    **sincronizarlas** con otro PBS o con un almacenamiento **S3** y restaurar una VM entera o un solo fichero.
    Va en **una máquina distinta** de los nodos que copia, idealmente con **SSD**.

## Qué hay de nuevo

| Versión | Fecha | Novedades destacadas |
| --- | --- | --- |
| 4.0 | 6/8/2025 | Debian 13, almacenamiento de copias en **S3** (en pruebas), ampliación de RAIDZ en caliente |
| 4.1 | 26/11/2025 | Límite de ancho de banda por usuario y para S3, verificación con más hilos |
| **4.2** | 29/4/2026 | Núcleo 7.0, ZFS 2.4; **cifrar o descifrar en el servidor al sincronizar** (enviar copias cifradas a un PBS de menos confianza); mover grupos y espacios de nombres; sincronización más rápida; S3 con estadísticas |

PBS 3 (Debian 12) **ya no tiene soporte** desde agosto de 2026. Un PBS 4 acepta copias de Proxmox VE 8 y 9.

## Dónde lo instalas

| Opción | Valoración |
| --- | --- |
| **Máquina física propia** con SSD | ✅ La recomendada: si cae el Proxmox, las copias siguen vivas |
| VM en **otro** nodo o en otro clúster | ✅ Correcto para un laboratorio |
| VM o contenedor **en el mismo nodo** que copia | ⚠️ Solo para aprender: si el nodo se pierde, pierdes también las copias |
| Instalado junto a Proxmox VE en el mismo sistema | ⚠️ Posible, pero Proxmox **no lo recomienda** |
| Datastore sobre NFS/SMB (p. ej. un NAS) | ⚠️ Funciona, pero lento: PBS hace muchas lecturas pequeñas. Mejor disco local o S3 |

Requisitos: ver [Hardware mínimo](hardware.md) (4 GB + 1 GB por TB, SSD de empresa o HDD con *special device*).

## 1. Instalación y repositorios

1. ISO de <https://www.proxmox.com/en/downloads> (comprueba el SHA-256), disco del sistema en **ZFS RAID1** si
   no hay RAID por hardware, IP fija (convención: `pbs01` = `192.168.150.20`).
2. Web: `https://192.168.150.20:8007`, usuario `root`, dominio *Linux PAM*.
3. Repositorios sin suscripción (formato deb822 de Debian 13, igual que Proxmox VE 9):

    ```text title="/etc/apt/sources.list.d/pbs-enterprise.sources"
    --8<-- "scripts/proxmox/pbs4/pbs-enterprise.sources"
    ```

    ```text title="/etc/apt/sources.list.d/proxmox.sources"
    --8<-- "scripts/proxmox/pbs4/proxmox.sources"
    ```

4. `apt update && apt dist-upgrade` (nunca `apt upgrade` a secas) y reinicia si hay núcleo nuevo.

GitHub prueba estos ficheros en un Debian 13 limpio cada mes: `apt update` sin errores y
`proxmox-backup-server` desde `pbs-no-subscription`.

## 2. Datastore

1. *Administration → Storage / Disks*: inicializa los discos con GPT y crea un **ZFS** (espejo o RAIDZ). Si son
   HDD, añade dos SSD en espejo como **special device** (ahí van los metadatos).
2. Marca **Add as Datastore** (o *Datastore → Add Datastore* sobre un directorio ya montado). Nombre: `copias`.
3. Dentro del datastore, si varios clústeres o grupos copian en él, crea **espacios de nombres** (*namespaces*),
   p. ej. `aula`, `grupo-a4`, `grupo-a5`.

## 3. Usuarios y permisos (mínimo privilegio)

```bash
proxmox-backup-manager user create pve-aula@pbs --password '¡Cámbiala-Ya!2026'
proxmox-backup-manager acl update /datastore/copias DatastoreBackup --auth-id pve-aula@pbs
proxmox-backup-manager cert info | grep Fingerprint     # huella para Proxmox VE
```

| Rol | Puede | Para quién |
| --- | --- | --- |
| `DatastoreBackup` | Hacer copias y leer, verificar y restaurar las **suyas**; **no** puede podar ni borrar | El usuario que usa Proxmox VE |
| `DatastoreReader` | Leer y restaurar | Quien solo debe restaurar |
| `DatastorePowerUser` | Además, podar sus **propias** copias | Quien gestiona la retención desde el cliente |
| `Admin` | Todo | Solo `root@pam` y con **2FA** |

!!! danger "Ransomware: que Proxmox no pueda borrar las copias"
    Si un atacante controla el Proxmox VE, tiene el usuario y la contraseña del PBS. Con `DatastoreBackup`, no
    puede borrar ni podar ninguna copia, ni siquiera las suyas. Además: **2FA** en `root@pam` del PBS, el PBS
    **fuera del dominio** y en una red a la que solo lleguen los nodos, marca como **protegidas** las copias
    importantes y ten una **segunda copia** en otro sitio (sección 6).

## 4. Conectar Proxmox VE

*Datacenter → Storage → Add → Proxmox Backup Server*:

| Campo | Valor |
| --- | --- |
| ID | `pbs01` |
| Server | `192.168.150.20` |
| Username | `pve-aula@pbs` (o un token de API: `pve-aula@pbs!pve01`) |
| Datastore / Namespace | `copias` / `aula` |
| Fingerprint | La de `cert info` |
| **Encryption** | **Generate a client encryption key** |

!!! danger "La clave de cifrado"
    Si cifras en el cliente (recomendado), **sin la clave no se puede restaurar nada**. Proxmox la guarda en
    `/etc/pve/priv/storage/pbs01.enc`; si pierdes el nodo, la pierdes. **Descárgala e imprime la «paper key»**
    en el momento de crearla y guárdala fuera del Proxmox y fuera del PBS.

Desde la línea de órdenes:

```bash
pvesm add pbs pbs01 --server 192.168.150.20 --datastore copias --namespace aula \
  --username pve-aula@pbs --password '¡Cámbiala-Ya!2026' --fingerprint AA:BB:...:FF
pvesm set pbs01 --encryption-key autogen
pvesm status | grep pbs01
```

Después, *Datacenter → Backup → Add*: almacenamiento `pbs01`, modo **snapshot**, cada noche. Con PBS no hace
falta retención en Proxmox VE: la poda la hace el PBS.

## 5. Mantener el datastore sano

| Tarea | Qué hace | Cuándo |
| --- | --- | --- |
| **Prune** (poda) | Marca como borrables las copias que salen de la retención | Diaria. Ejemplo: `keep-last=3, keep-daily=7, keep-weekly=4, keep-monthly=6` |
| **Garbage collection** | Borra de verdad los trozos que ya no usa ninguna copia (siempre deja pasar 24 h y 5 min) | Diaria, después de la poda |
| **Verify** | Lee y comprueba el checksum de cada trozo | Semanal; y ✔ *Verify new snapshots* en el datastore |
| Notificaciones | Correo o webhook cuando una tarea falla | Siempre |

!!! tip "Una copia que nunca se ha restaurado no es una copia"
    Una vez al mes, restaura una VM con un ID nuevo (*Restore* → *Unique* ✔, red desconectada) y comprueba que
    arranca. Para un solo fichero: en Proxmox VE, *pbs01 → copia → File Restore*.

## 6. La regla 3-2-1 con PBS

[![Proxmox VE, PBS principal y PBS remoto con pull](../../assets/images/es/copia-321.svg){ width="800" loading=lazy }](../../assets/images/es/copia-321.svg)

| Copia | Dónde | Cómo |
| --- | --- | --- |
| 1 | Disco de las VM (Proxmox VE) | Los datos en uso |
| 2 | PBS principal (`pbs01`) | Copia nocturna desde Proxmox VE |
| 3, **fuera** | Otro PBS en otro edificio, o un **S3** | **Sync job** |

- **Pull** (el PBS remoto va a buscar las copias): el PBS principal no tiene credenciales para borrar nada en
  el remoto. Es la forma más segura. No marques ***Remove vanished***: si alguien borra las copias del
  principal, la siguiente sincronización también las quitaría del remoto.
- **Push** (el principal envía): desde la 4.2, puede **cifrar mientras envía**, útil para un PBS de un
  proveedor del que no te fías.
- **S3** como datastore (AWS, Wasabi, MinIO, Ceph RGW, el S3 de TrueNAS 27...): con caché local; en la 4.2,
  con límites de ancho de banda y contadores de peticiones.
- **Cinta** (LTO): *Tape Backup*, para quien la tenga.

## 7. Copiar un servidor Linux físico

```text title="/etc/apt/sources.list.d/pbs-client.sources (Debian 13 que no es PBS)"
--8<-- "scripts/proxmox/pbs4/pbs-client.sources"
```

```bash
apt update && apt install proxmox-backup-client
export PBS_REPOSITORY='pve-aula@pbs@192.168.150.20:copias'
export PBS_FINGERPRINT='AA:BB:...:FF'
proxmox-backup-client key create --kdf scrypt     # clave del cliente (¡guárdala!)
proxmox-backup-client backup etc.pxar:/etc home.pxar:/home --ns aula
proxmox-backup-client snapshot list --ns aula
```

Para distribuciones que no son Debian existe el cliente estático (`proxmox-backup-client-static`).

## 8. Actualizar

Igual que Proxmox VE: `apt update && apt dist-upgrade`, mejor fuera de la hora de las copias. Antes de cambiar
de versión principal, la herramienta de comprobación (`pbs3to4` para pasar de la 3 a la 4) y la guía oficial.

## Autoevaluación

??? question "1. ¿Por qué la segunda copia (la de fuera) se hace mejor con *pull* que con *push*?"
    Con *pull*, es el PBS remoto quien tiene credenciales para **leer** el principal. Si alguien toma el
    control del principal, no tiene ninguna clave para borrar el remoto.

??? question "2. Has perdido el nodo Proxmox VE y las copias del PBS estaban cifradas. ¿Qué necesitas para restaurarlas en un nodo nuevo?"
    El **fichero de la clave** (o la *paper key*) y su contraseña, si la tenía. Sin ellos, las copias son
    ilegibles. Por eso se guardan fuera del Proxmox y del PBS.

??? question "3. La poda ha borrado 200 copias, pero el disco del PBS no tiene más espacio libre. ¿Por qué?"
    La poda solo **marca**; los trozos se borran con el **garbage collection**, que además respeta un margen de
    24 horas.

??? question "4. ¿Qué rol das al usuario con el que Proxmox VE copia en el PBS y por qué?"
    `DatastoreBackup` sobre el datastore (o el espacio de nombres): puede hacer copias y restaurar las suyas,
    pero no puede podar ni borrar nada. La poda la hace el PBS con una tarea programada.

??? question "5. Tienes un PBS con ocho HDD de 8 TB y las verificaciones duran dos días. ¿Qué mejorarías?"
    Añadir dos **SSD en espejo como special device** de ZFS (metadatos) o pasar a SSD. PBS hace muchas lecturas
    aleatorias pequeñas, y los HDD van muy lentos con ellas.

Fuentes: [documentación de PBS](https://pbs.proxmox.com/docs/) ·
[PBS 4.2](https://proxmox.com/en/about/company-details/press-releases/proxmox-backup-server-4-2) ·
[notas de versión](https://pbs.proxmox.com/wiki/Roadmap).
