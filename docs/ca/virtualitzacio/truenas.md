# 🟡 TrueNAS 27 (Community Edition)

!!! abstract "En 1 minut"
    **TrueNAS** és un sistema per a NAS basat en Debian i **OpenZFS**: comparteix carpetes per **SMB** i
    **NFS**, discos per **iSCSI** i **NVMe/TCP**, i des de la 27 també **S3** (en proves). Protegeix les dades
    amb **instantànies**, **replicació** i **scrubs**. La **27** va sortir el **8/12/2026** (s'havia provat amb
    el nom 26) i és la primera d'**una versió principal l'any**. Necessita com a mínim **8 GB de RAM**, un **SSD
    d'arrencada de 20 GB** i els discos per una **HBA**, mai per RAID per maquinari.

## Què hi ha de nou a la 27

| Novetat | Edició Community? |
| --- | --- |
| Nucli **Linux 6.18 LTS** i **OpenZFS 2.4**: quotes per defecte d'usuari, grup i projecte; **scrubs en una franja horària**; deduplicació i xifratge més ràpids (AMD Zen 3+, Intel Ice Lake-SP+) | ✅ |
| **TrueNAS Object Storage**: servei **S3** propi, cada *bucket* és un dataset ZFS. **Accés anticipat** | ✅ (el versionat d'objectes i l'Object Lock necessiten Connect Plus) |
| **Contenidors LXC** amb suport complet, límits de memòria, targetes amb MAC fixa i pas de GPU | ✅ |
| *Fusion Pools 2.0*: *special vdev* en RAIDZ1/RAIDZ2; el *tiering* en calent és d'Enterprise | Part |
| **WebShare** (fitxers des del navegador) i **TrueSearch** (cerca) | Amb un pla Connect |
| Servidor **MCP** perquè agents d'IA llegeixin fitxers amb els permisos de l'usuari (no pot esborrar ni moure). **Accés anticipat** | ✅ |
| *Failover* transparent d'SMB | Només Enterprise HA |
| Gràfiques NVIDIA: només **Turing (GTX 16/RTX 20) o més noves** (controlador obert, des de la 25.10) | — |

Amb la 27 també surt el **connector oficial de TrueNAS per a Proxmox VE** (secció 6). Des de l'1/12/2026,
TrueNAS és *Solution Provider* oficial de Proxmox.

## 1. Abans d'instal·lar

- Maquinari: [Maquinari mínim i controladors antics](maquinari.md). Resum: x86-64, **8 GB** (+1 GB per disc a
  partir del vuitè), **ECC** molt recomanable, discos **CMR**, controladora **HBA en mode IT**, targetes de
  xarxa **Intel o Chelsio**.
- **Disc d'arrencada**: SSD de ≥ 20 GB, millor dos en mirall. **No** un llapis USB ni una SATA DOM: es gasten.
- **TrueNAS en una VM de Proxmox?** Per aprendre, sí, amb discos virtuals. Per a dades de veritat, TrueNAS
  diu que **no és segur** si no passes a la VM la **controladora sencera** (PCIe *passthrough*, amb VT-d) i hi
  dediques els discos.

## 2. Instal·lació

1. ISO de <https://www.truenas.com/download-truenas-community-edition/> i comprova'n el SHA-256.
2. Instal·la sobre el SSD d'arrencada (mirall si en tens dos). L'usuari administrador és **`truenas_admin`**
   (l'accés web com a `root` està desactivat).
3. Web: `https://IP`. El primer:
    - *System → General*: zona horària, NTP i **certificat** (de la CA interna del curs).
    - *Credentials → Users → truenas_admin*: **2FA** (TOTP) i claus SSH; **SSH apagat** si no el necessites.
    - *System → Alert Settings*: correu o Telegram.
    - *System → General Settings → Manage Configuration → Download File*, amb ✔ *Export Password Secret Seed*:
      **descarrega la configuració amb la *secret seed***. Sense ella, les claus dels datasets xifrats no es
      recuperen si reinstal·les.

## 3. Pools i datasets

| Disposició | Discos | Aguanta | Per a |
| --- | --- | --- | --- |
| **Mirror** | 2 (o més) | Tots menys un | Rendiment i VM; el més fàcil d'ampliar |
| RAIDZ1 | ≥ 3 | 1 disc | Discos petits (< 4 TB) |
| **RAIDZ2** | ≥ 4 (millor 6) | 2 discos | Arxiu i fitxers: el més habitual |
| RAIDZ3 | ≥ 5 | 3 discos | Molts discos grans |
| dRAID | Molts | Configurable | Cabines de desenes de discos |

Dispositius especials (només si cal): **SLOG** (escriptures síncrones: NFS de VM, bases de dades), **L2ARC**
(memòria cau de lectura; gasta RAM), **special vdev** (metadades i fitxers petits; **sempre en mirall**: si
es perd, es perd el pool).

!!! tip "Datasets, no carpetes"
    Fes un **dataset per cada ús** (`dades/professorat`, `dades/alumnes`, `dades/iso-proxmox`...). Cada un té
    les seves instantànies, quotes, compressió, xifratge i permisos. Els preajustaments *SMB*, *Multiprotocol*
    o *Apps* deixen els permisos ben posats.

## 4. Compartir

| Protocol | Per a | Notes |
| --- | --- | --- |
| **SMB** | Windows, macOS, Linux | Uneix TrueNAS al domini (*Credentials → Directory Services → Active Directory*, `empresa.lab`) i dona permisos a grups del domini. Les instantànies surten com a **Versions anteriors** a Windows |
| **NFS** | Linux i Proxmox VE (ISO, plantilles, còpies `vzdump`) | Limita per xarxa (*Networks*) i per host; NFSv4 amb Kerberos a C037 |
| **iSCSI** | Discos de VM | Per a Proxmox, millor amb el connector oficial (secció 6) |
| **NVMe/TCP** | Discos de VM, menys latència | Des de TrueNAS 25.10; amb Proxmox VE 9 |
| **S3** | Aplicacions, còpies (p. ex. PBS) | **Accés anticipat** a la 27: prova-ho abans de fer-hi res important |

## 5. Protegir les dades

| Tasca | On | Recomanació |
| --- | --- | --- |
| **Instantànies periòdiques** | *Data Protection → Periodic Snapshot Tasks* | Cada hora, retenció de 2 setmanes; diàries, 2 mesos. Són només de lectura: el ransomware des d'un PC **no les pot xifrar** |
| **Replicació** | *Replication Tasks* | Envia les instantànies a un altre TrueNAS (o un altre pool) **fora de l'edifici** |
| **Cloud Sync** | *Cloud Sync Tasks* | Còpia a S3, Backblaze B2, Google Drive...; xifrada |
| **Scrub** | *Scrub Tasks* | Mensual; amb OpenZFS 2.4, dins d'una **franja horària** (de nit) |
| **Proves SMART** | *Storage → Disks* | Curta setmanal, llarga mensual |

!!! warning "RAID no és una còpia"
    Un RAIDZ2 aguanta dos discos trencats, però no un esborrat, un ransomware o un incendi. Instantànies +
    replicació fora = 3-2-1.

## 6. TrueNAS i Proxmox VE junts

| Necessitat | Solució |
| --- | --- |
| ISO i plantilles compartides per tots els nodes | Dataset `iso-proxmox` per **NFS** → Proxmox: *Storage → Add → NFS* (contingut ISO, Container template) |
| Discos de VM compartits (migració i HA) | **Connector oficial TrueNAS per a Proxmox VE**: crea un *zvol* per cada disc, per iSCSI o NVMe/TCP, amb instantànies i clons des de Proxmox |
| Còpies de les VM | **Proxmox Backup Server** apart ([PBS](pbs.md)). Si de cas, TrueNAS com a **destinació S3** del PBS (en proves) o com a lloc de la tercera còpia |

Requisits del connector: **TrueNAS 25.10 o posterior**, **Proxmox VE 8** (iSCSI) o **9** (també NVMe/TCP, amb
`nvme-cli` a cada node), una **clau d'API** de TrueNAS amb permisos per crear datasets i destinacions, i que els
nodes arribin al TrueNAS pels ports **3260** (iSCSI) i **443** (API). S'instal·la des d'un repositori APT
signat a **cada node** del clúster. Repositori i instruccions:
<https://github.com/truenas/truenas-proxmox-plugin>.

!!! note "Per què no posar les còpies del PBS en un NFS del TrueNAS"
    Funciona, però PBS fa milers de lectures petites (verificació, recollida d'escombraries) i per NFS va
    molt lent. El PBS vol els discos a prop.

## 7. Aplicacions, contenidors i VM

- **Apps**: catàleg d'aplicacions en Docker (Nextcloud, Jellyfin, MinIO...). Cada una s'actualitza des de
  *Apps* quan hi surt *Update*: **no s'actualitzen soles** amb el sistema.
- **Contenidors LXC** (complets a la 27): sistemes Linux lleugers, com els de Proxmox.
- **VM**: n'hi ha, però si el que vols és virtualitzar, la feina és de Proxmox. Si en tens a TrueNAS, llegeix
  les notes de versió abans d'actualitzar: en canvis anteriors (24.10 → 25.04) algunes VM es van haver de
  tornar a crear a mà.

## 8. Actualitzar a la 27

1. Mira el *Software Status* de TrueNAS: la 27.0 és per a qui vol les novetats (**Early Adopter**). Per a un
   NAS de producció, espera el **27.0.1 o posterior**.
2. Primer, **l'última 25.10** (perfil *General*): és l'únic salt directe a la 27. Des de versions més antigues,
   pas a pas.
3. **Desa la configuració** (amb la *secret seed*) i fes instantànies.
4. *System → Update*: canvia el **perfil d'actualització** perquè t'ofereixi la 27 i instal·la-la; reinicia sola.
5. **No actualitzis encara les funcions del pool** (*Upgrade Pool*): és **irreversible** i, un cop fet, ja no
   podràs tornar a arrencar la 25.10 amb aquell pool. Espera que tot vagi bé unes setmanes.

## Autoavaluació

??? question "1. Per què TrueNAS no vol una controladora RAID per maquinari?"
    Perquè ZFS ha de veure **cada disc directament** per detectar i reparar errors (i llegir-ne el SMART). Una
    RAID amaga els discos, pot mentir sobre les escriptures i, si la bateria de la memòria cau mor, perdre
    dades. Es posa la targeta en **mode HBA/IT**.

??? question "2. Un ransomware xifra la unitat de xarxa d'un professor. Com recuperes els fitxers?"
    Des de les **instantànies** del dataset (que són de només lectura): a Windows, *Propietats → Versions
    anteriors*, o a TrueNAS, *Rollback* o clonar la instantània.

??? question "3. Has actualitzat a la 27 i et surt *Upgrade Pool*. Ho fas ja?"
    No. És **irreversible** i impediria tornar a la 25.10 si hi hagués problemes. S'espera que el sistema sigui
    estable.

??? question "4. Quina diferència hi ha entre fer servir el connector oficial de TrueNAS i un NFS per als discos de les VM de Proxmox?"
    El connector dona **disc de bloc** (zvol per iSCSI o NVMe/TCP) per a cada disc de VM, amb instantànies i
    clons de ZFS gestionats des de Proxmox. Per NFS, els discos són fitxers qcow2, més senzill però amb més
    càrrega.

??? question "5. Per què s'ha de desar la configuració amb la *secret seed*?"
    Perquè conté les **claus de xifratge** dels datasets i les credencials. Si reinstal·les TrueNAS sense
    aquest fitxer, no podràs desbloquejar els datasets xifrats.

Fonts: [TrueNAS 27](https://www.truenas.com/blog/truenas-27-make-your-storage-do-more/) ·
[guia de maquinari](https://www.truenas.com/docs/scale/27/gettingstarted/tnhardwareguide/) ·
[connector per a Proxmox VE](https://www.truenas.com/docs/solutions/integrations/proxmox-plugin/).
