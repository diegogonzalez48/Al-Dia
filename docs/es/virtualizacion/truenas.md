# 🟡 TrueNAS 27 (Community Edition)

!!! abstract "En 1 minuto"
    **TrueNAS** es un sistema para NAS basado en Debian y **OpenZFS**: comparte carpetas por **SMB** y **NFS**,
    discos por **iSCSI** y **NVMe/TCP**, y desde la 27 también **S3** (en pruebas). Protege los datos con
    **instantáneas**, **replicación** y **scrubs**. La **27** salió el **8/12/2026** (se probó con el nombre 26)
    y es la primera de **una versión principal al año**. Necesita como mínimo **8 GB de RAM**, un **SSD de
    arranque de 20 GB** y los discos por una **HBA**, nunca por RAID por hardware.

## Qué hay de nuevo en la 27

| Novedad | ¿Edición Community? |
| --- | --- |
| Núcleo **Linux 6.18 LTS** y **OpenZFS 2.4**: cuotas por defecto de usuario, grupo y proyecto; **scrubs en una franja horaria**; deduplicación y cifrado más rápidos (AMD Zen 3+, Intel Ice Lake-SP+) | ✅ |
| **TrueNAS Object Storage**: servicio **S3** propio, cada *bucket* es un dataset ZFS. **Acceso anticipado** | ✅ (el versionado de objetos y Object Lock necesitan Connect Plus) |
| **Contenedores LXC** con soporte completo, límites de memoria, tarjetas con MAC fija y paso de GPU | ✅ |
| *Fusion Pools 2.0*: *special vdev* en RAIDZ1/RAIDZ2; el *tiering* en caliente es de Enterprise | En parte |
| **WebShare** (ficheros desde el navegador) y **TrueSearch** (búsqueda) | Con un plan Connect |
| Servidor **MCP** para que agentes de IA lean ficheros con los permisos del usuario (no puede borrar ni mover). **Acceso anticipado** | ✅ |
| *Failover* transparente de SMB | Solo Enterprise HA |
| Gráficas NVIDIA: solo **Turing (GTX 16/RTX 20) o más nuevas** (controlador abierto, desde la 25.10) | — |

Con la 27 sale también el **conector oficial de TrueNAS para Proxmox VE** (sección 6). Desde el 1/12/2026,
TrueNAS es *Solution Provider* oficial de Proxmox.

## 1. Antes de instalar

- Hardware: [Hardware mínimo y controladores antiguos](hardware.md). Resumen: x86-64, **8 GB** (+1 GB por
  disco a partir del octavo), **ECC** muy recomendable, discos **CMR**, controladora **HBA en modo IT**,
  tarjetas de red **Intel o Chelsio**.
- **Disco de arranque**: SSD de ≥ 20 GB, mejor dos en espejo. **No** un pendrive ni una SATA DOM: se gastan.
- **¿TrueNAS en una VM de Proxmox?** Para aprender, sí, con discos virtuales. Para datos de verdad, TrueNAS
  dice que **no es seguro** si no pasas a la VM la **controladora entera** (PCIe *passthrough*, con VT-d) y le
  dedicas los discos.

## 2. Instalación

1. ISO de <https://www.truenas.com/download-truenas-community-edition/> y comprueba su SHA-256.
2. Instala sobre el SSD de arranque (espejo si tienes dos). El usuario administrador es **`truenas_admin`**
   (el acceso web como `root` está desactivado).
3. Web: `https://IP`. Lo primero:
    - *System → General*: zona horaria, NTP y **certificado** (de la CA interna del curso).
    - *Credentials → Users → truenas_admin*: **2FA** (TOTP) y claves SSH; **SSH apagado** si no lo necesitas.
    - *System → Alert Settings*: correo o Telegram.
    - *System → General Settings → Manage Configuration → Download File*, con ✔ *Export Password Secret Seed*:
      **descarga la configuración con la *secret seed***. Sin ella, las claves de los datasets cifrados no se
      recuperan si reinstalas.

## 3. Pools y datasets

| Disposición | Discos | Aguanta | Para |
| --- | --- | --- | --- |
| **Mirror** | 2 (o más) | Todos menos uno | Rendimiento y VM; el más fácil de ampliar |
| RAIDZ1 | ≥ 3 | 1 disco | Discos pequeños (< 4 TB) |
| **RAIDZ2** | ≥ 4 (mejor 6) | 2 discos | Archivo y ficheros: el más habitual |
| RAIDZ3 | ≥ 5 | 3 discos | Muchos discos grandes |
| dRAID | Muchos | Configurable | Cabinas de decenas de discos |

Dispositivos especiales (solo si hacen falta): **SLOG** (escrituras síncronas: NFS de VM, bases de datos),
**L2ARC** (caché de lectura; gasta RAM), **special vdev** (metadatos y ficheros pequeños; **siempre en
espejo**: si se pierde, se pierde el pool).

!!! tip "Datasets, no carpetas"
    Haz un **dataset por cada uso** (`datos/profesorado`, `datos/alumnado`, `datos/iso-proxmox`...). Cada uno
    tiene sus instantáneas, cuotas, compresión, cifrado y permisos. Los preajustes *SMB*, *Multiprotocol* o
    *Apps* dejan los permisos bien puestos.

## 4. Compartir

| Protocolo | Para | Notas |
| --- | --- | --- |
| **SMB** | Windows, macOS, Linux | Une TrueNAS al dominio (*Credentials → Directory Services → Active Directory*, `empresa.lab`) y da permisos a grupos del dominio. Las instantáneas aparecen como **Versiones anteriores** en Windows |
| **NFS** | Linux y Proxmox VE (ISO, plantillas, copias `vzdump`) | Limita por red (*Networks*) y por host; NFSv4 con Kerberos en C037 |
| **iSCSI** | Discos de VM | Para Proxmox, mejor con el conector oficial (sección 6) |
| **NVMe/TCP** | Discos de VM, menos latencia | Desde TrueNAS 25.10; con Proxmox VE 9 |
| **S3** | Aplicaciones, copias (p. ej. PBS) | **Acceso anticipado** en la 27: pruébalo antes de usarlo para algo importante |

## 5. Proteger los datos

| Tarea | Dónde | Recomendación |
| --- | --- | --- |
| **Instantáneas periódicas** | *Data Protection → Periodic Snapshot Tasks* | Cada hora, retención de 2 semanas; diarias, 2 meses. Son de solo lectura: el ransomware desde un PC **no puede cifrarlas** |
| **Replicación** | *Replication Tasks* | Envía las instantáneas a otro TrueNAS (u otro pool) **fuera del edificio** |
| **Cloud Sync** | *Cloud Sync Tasks* | Copia a S3, Backblaze B2, Google Drive...; cifrada |
| **Scrub** | *Scrub Tasks* | Mensual; con OpenZFS 2.4, dentro de una **franja horaria** (de noche) |
| **Pruebas SMART** | *Storage → Disks* | Corta semanal, larga mensual |

!!! warning "RAID no es una copia"
    Un RAIDZ2 aguanta dos discos rotos, pero no un borrado, un ransomware o un incendio. Instantáneas +
    replicación fuera = 3-2-1.

## 6. TrueNAS y Proxmox VE juntos

| Necesidad | Solución |
| --- | --- |
| ISO y plantillas compartidas por todos los nodos | Dataset `iso-proxmox` por **NFS** → Proxmox: *Storage → Add → NFS* (contenido ISO, Container template) |
| Discos de VM compartidos (migración y HA) | **Conector oficial TrueNAS para Proxmox VE**: crea un *zvol* por cada disco, por iSCSI o NVMe/TCP, con instantáneas y clones desde Proxmox |
| Copias de las VM | **Proxmox Backup Server** aparte ([PBS](pbs.md)). En todo caso, TrueNAS como **destino S3** del PBS (en pruebas) o como lugar de la tercera copia |

Requisitos del conector: **TrueNAS 25.10 o posterior**, **Proxmox VE 8** (iSCSI) o **9** (también NVMe/TCP,
con `nvme-cli` en cada nodo), una **clave de API** de TrueNAS con permisos para crear datasets y destinos, y
que los nodos lleguen al TrueNAS por los puertos **3260** (iSCSI) y **443** (API). Se instala desde un
repositorio APT firmado en **cada nodo** del clúster. Repositorio e instrucciones:
<https://github.com/truenas/truenas-proxmox-plugin>.

!!! note "Por qué no poner las copias del PBS en un NFS del TrueNAS"
    Funciona, pero PBS hace miles de lecturas pequeñas (verificación, recolección de basura) y por NFS va muy
    lento. El PBS quiere los discos cerca.

## 7. Aplicaciones, contenedores y VM

- **Apps**: catálogo de aplicaciones en Docker (Nextcloud, Jellyfin, MinIO...). Cada una se actualiza desde
  *Apps* cuando aparece *Update*: **no se actualizan solas** con el sistema.
- **Contenedores LXC** (completos en la 27): sistemas Linux ligeros, como los de Proxmox.
- **VM**: las hay, pero si lo que quieres es virtualizar, ese trabajo es de Proxmox. Si tienes alguna en
  TrueNAS, lee las notas de versión antes de actualizar: en cambios anteriores (24.10 → 25.04) algunas VM se
  tuvieron que volver a crear a mano.

## 8. Actualizar a la 27

1. Mira el *Software Status* de TrueNAS: la 27.0 es para quien quiere las novedades (**Early Adopter**). Para
   un NAS de producción, espera a la **27.0.1 o posterior**.
2. Primero, **la última 25.10** (perfil *General*): es el único salto directo a la 27. Desde versiones más
   antiguas, paso a paso.
3. **Guarda la configuración** (con la *secret seed*) y haz instantáneas.
4. *System → Update*: cambia el **perfil de actualización** para que te ofrezca la 27 e instálala; se reinicia
   sola.
5. **No actualices todavía las funciones del pool** (*Upgrade Pool*): es **irreversible** y, una vez hecho, ya
   no podrás volver a arrancar la 25.10 con ese pool. Espera a que todo vaya bien unas semanas.

## Autoevaluación

??? question "1. ¿Por qué TrueNAS no quiere una controladora RAID por hardware?"
    Porque ZFS tiene que ver **cada disco directamente** para detectar y reparar errores (y leer su SMART).
    Una RAID oculta los discos, puede mentir sobre las escrituras y, si la batería de la caché muere, perder
    datos. Se pone la tarjeta en **modo HBA/IT**.

??? question "2. Un ransomware cifra la unidad de red de un profesor. ¿Cómo recuperas los ficheros?"
    Desde las **instantáneas** del dataset (que son de solo lectura): en Windows, *Propiedades → Versiones
    anteriores*, o en TrueNAS, *Rollback* o clonar la instantánea.

??? question "3. Has actualizado a la 27 y te aparece *Upgrade Pool*. ¿Lo haces ya?"
    No. Es **irreversible** e impediría volver a la 25.10 si hubiera problemas. Se espera a que el sistema sea
    estable.

??? question "4. ¿Qué diferencia hay entre usar el conector oficial de TrueNAS y un NFS para los discos de las VM de Proxmox?"
    El conector da **disco de bloque** (zvol por iSCSI o NVMe/TCP) para cada disco de VM, con instantáneas y
    clones de ZFS gestionados desde Proxmox. Por NFS, los discos son ficheros qcow2, más sencillo pero con más
    carga.

??? question "5. ¿Por qué hay que guardar la configuración con la *secret seed*?"
    Porque contiene las **claves de cifrado** de los datasets y las credenciales. Si reinstalas TrueNAS sin
    ese fichero, no podrás desbloquear los datasets cifrados.

Fuentes: [TrueNAS 27](https://www.truenas.com/blog/truenas-27-make-your-storage-do-more/) ·
[guía de hardware](https://www.truenas.com/docs/scale/27/gettingstarted/tnhardwareguide/) ·
[conector para Proxmox VE](https://www.truenas.com/docs/solutions/integrations/proxmox-plugin/).
