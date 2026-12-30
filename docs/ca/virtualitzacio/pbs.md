# 🔴 Proxmox Backup Server 4.2

!!! abstract "En 1 minut"
    **Proxmox Backup Server** (PBS) guarda les còpies de les VM i els contenidors de Proxmox VE (i de
    servidors Linux) en trossos **deduplicats**: després de la primera, cada còpia només envia el que ha
    canviat. Pot **xifrar al client** (el PBS no veu les dades), **verificar** que les còpies es poden llegir,
    **sincronitzar-les** amb un altre PBS o amb un emmagatzematge **S3** i restaurar una VM sencera o un sol
    fitxer. Va en **una màquina diferent** dels nodes que copia, idealment amb **SSD**.

## Què hi ha de nou

| Versió | Data | Novetats destacades |
| --- | --- | --- |
| 4.0 | 6/8/2025 | Debian 13, emmagatzematge de còpies en **S3** (en proves), ampliació de RAIDZ en calent |
| 4.1 | 26/11/2025 | Límit d'ample de banda per usuari i per a S3, verificació amb més fils |
| **4.2** | 29/4/2026 | Nucli 7.0, ZFS 2.4; **xifrar o desxifrar al servidor en sincronitzar** (enviar còpies xifrades a un PBS de menys confiança); moure grups i espais de noms; sincronització més ràpida; S3 amb estadístiques |

PBS 3 (Debian 12) **ja no té suport** des de l'agost del 2026. Un PBS 4 accepta còpies de Proxmox VE 8 i 9.

## On l'instal·les

| Opció | Valoració |
| --- | --- |
| **Màquina física pròpia** amb SSD | ✅ La recomanada: si cau el Proxmox, les còpies continuen vives |
| VM en **un altre** node o en un altre clúster | ✅ Correcte per a un laboratori |
| VM o contenidor **al mateix node** que copia | ⚠️ Només per aprendre: si el node es perd, perds també les còpies |
| Instal·lat al costat de Proxmox VE al mateix sistema | ⚠️ Possible, però Proxmox **no ho recomana** |
| Datastore sobre NFS/SMB (p. ex. un NAS) | ⚠️ Funciona, però lent: PBS fa moltes lectures petites. Millor disc local o S3 |

Requisits: vegeu [Maquinari mínim](maquinari.md) (4 GB + 1 GB per TB, SSD d'empresa o HDD amb *special
device*).

## 1. Instal·lació i repositoris

1. ISO de <https://www.proxmox.com/en/downloads> (comprova el SHA-256), disc del sistema en **ZFS RAID1** si
   no hi ha RAID per maquinari, IP fixa (convenció: `pbs01` = `192.168.150.20`).
2. Web: `https://192.168.150.20:8007`, usuari `root`, domini *Linux PAM*.
3. Repositoris sense subscripció (format deb822 de Debian 13, igual que Proxmox VE 9):

    ```text title="/etc/apt/sources.list.d/pbs-enterprise.sources"
    --8<-- "scripts/proxmox/pbs4/pbs-enterprise.sources"
    ```

    ```text title="/etc/apt/sources.list.d/proxmox.sources"
    --8<-- "scripts/proxmox/pbs4/proxmox.sources"
    ```

4. `apt update && apt dist-upgrade` (mai `apt upgrade` sol) i reinicia si hi ha nucli nou.

GitHub prova aquests fitxers en un Debian 13 net cada mes: `apt update` sense errors i
`proxmox-backup-server` des de `pbs-no-subscription`.

## 2. Datastore

1. *Administration → Storage / Disks*: inicialitza els discos amb GPT i crea un **ZFS** (mirall o RAIDZ).
   Si són HDD, afegeix-hi dos SSD en mirall com a **special device** (hi van les metadades).
2. Marca **Add as Datastore** (o *Datastore → Add Datastore* sobre un directori ja muntat). Nom: `copies`.
3. Dins del datastore, si diversos clústers o grups hi copien, crea **espais de noms** (*namespaces*), p. ex.
   `aula`, `grup-a4`, `grup-a5`.

## 3. Usuaris i permisos (mínim privilegi)

```bash
proxmox-backup-manager user create pve-aula@pbs --password 'Canvia-la-Ara!2026'
proxmox-backup-manager acl update /datastore/copies DatastoreBackup --auth-id pve-aula@pbs
proxmox-backup-manager cert info | grep Fingerprint     # empremta per a Proxmox VE
```

| Rol | Pot | Per a qui |
| --- | --- | --- |
| `DatastoreBackup` | Fer còpies i llegir, verificar i restaurar les **seves**; **no** pot podar ni esborrar | L'usuari que fa servir Proxmox VE |
| `DatastoreReader` | Llegir i restaurar | Qui només ha de restaurar |
| `DatastorePowerUser` | A més, podar les **seves** còpies | Qui gestiona la retenció des del client |
| `Admin` | Tot | Només `root@pam` i amb **2FA** |

!!! danger "Ransomware: que Proxmox no pugui esborrar les còpies"
    Si un atacant controla el Proxmox VE, té l'usuari i la contrasenya del PBS. Amb `DatastoreBackup`, no
    pot esborrar ni podar cap còpia, ni tan sols les seves. A més: **2FA** a `root@pam` del PBS, el
    PBS **fora del domini** i en una xarxa on només arribin els nodes, marca com a **protegides** les còpies
    importants i tingues una **segona còpia** en un altre lloc (secció 6).

## 4. Connectar Proxmox VE

*Datacenter → Storage → Add → Proxmox Backup Server*:

| Camp | Valor |
| --- | --- |
| ID | `pbs01` |
| Server | `192.168.150.20` |
| Username | `pve-aula@pbs` (o un token d'API: `pve-aula@pbs!pve01`) |
| Datastore / Namespace | `copies` / `aula` |
| Fingerprint | La de `cert info` |
| **Encryption** | **Generate a client encryption key** |

!!! danger "La clau de xifratge"
    Si xifres al client (recomanat), **sense la clau no es pot restaurar res**. Proxmox la desa a
    `/etc/pve/priv/storage/pbs01.enc`; si perds el node, la perds. **Descarrega-la i imprimeix la «paper
    key»** en el moment de crear-la i guarda-la fora del Proxmox i fora del PBS.

Des de la línia d'ordres:

```bash
pvesm add pbs pbs01 --server 192.168.150.20 --datastore copies --namespace aula \
  --username pve-aula@pbs --password 'Canvia-la-Ara!2026' --fingerprint AA:BB:...:FF
pvesm set pbs01 --encryption-key autogen
pvesm status | grep pbs01
```

Després, *Datacenter → Backup → Add*: emmagatzematge `pbs01`, mode **snapshot**, cada nit. Amb PBS no cal
retenció a Proxmox VE: la poda la fa el PBS.

## 5. Mantenir el datastore sa

| Tasca | Què fa | Quan |
| --- | --- | --- |
| **Prune** (poda) | Marca com a esborrables les còpies que surten de la retenció | Diària. Exemple: `keep-last=3, keep-daily=7, keep-weekly=4, keep-monthly=6` |
| **Garbage collection** | Esborra de veritat els trossos que ja no fa servir cap còpia (sempre deixa passar 24 h i 5 min) | Diària, després de la poda |
| **Verify** | Llegeix i comprova el checksum de cada tros | Setmanal; i ✔ *Verify new snapshots* al datastore |
| Notificacions | Correu o webhook quan una tasca falla | Sempre |

!!! tip "Una còpia que no s'ha restaurat mai no és una còpia"
    Un cop al mes, restaura una VM amb un ID nou (*Restore* → *Unique* ✔, xarxa desconnectada) i comprova que
    arrenca. Per a un sol fitxer: a Proxmox VE, *pbs01 → còpia → File Restore*.

## 6. La regla 3-2-1 amb PBS

[![Proxmox VE, PBS principal i PBS remot amb pull](../../assets/images/ca/copia-321.svg){ width="800" loading=lazy }](../../assets/images/ca/copia-321.svg)

| Còpia | On | Com |
| --- | --- | --- |
| 1 | Disc de les VM (Proxmox VE) | Les dades en ús |
| 2 | PBS principal (`pbs01`) | Còpia nocturna des de Proxmox VE |
| 3, **fora** | Un altre PBS en un altre edifici, o un **S3** | **Sync job** |

- **Pull** (el PBS remot va a buscar les còpies): el PBS principal no té credencials per esborrar res al
  remot. És la manera més segura. No hi marquis ***Remove vanished***: si algú esborra les còpies del
  principal, la sincronització següent també les trauria del remot.
- **Push** (el principal envia): des de la 4.2, pot **xifrar mentre envia**, útil per a un PBS d'un
  proveïdor del qual no et refies.
- **S3** com a datastore (AWS, Wasabi, MinIO, Ceph RGW, l'S3 de TrueNAS 27...): amb memòria cau local; a la
  4.2, amb límits d'ample de banda i comptadors de peticions.
- **Cinta** (LTO): *Tape Backup*, per a qui en tingui.

## 7. Copiar un servidor Linux físic

```text title="/etc/apt/sources.list.d/pbs-client.sources (Debian 13 que no és PBS)"
--8<-- "scripts/proxmox/pbs4/pbs-client.sources"
```

```bash
apt update && apt install proxmox-backup-client
export PBS_REPOSITORY='pve-aula@pbs@192.168.150.20:copies'
export PBS_FINGERPRINT='AA:BB:...:FF'
proxmox-backup-client key create --kdf scrypt     # clau del client (guarda-la!)
proxmox-backup-client backup etc.pxar:/etc home.pxar:/home --ns aula
proxmox-backup-client snapshot list --ns aula
```

Per a distribucions que no són Debian hi ha el client estàtic (`proxmox-backup-client-static`).

## 8. Actualitzar

Igual que Proxmox VE: `apt update && apt dist-upgrade`, millor fora de l'hora de les còpies. Abans de canviar
de versió principal, l'eina de comprovació (`pbs3to4` per passar de la 3 a la 4) i la guia oficial.

## Autoavaluació

??? question "1. Per què la segona còpia (la de fora) es fa millor amb *pull* que amb *push*?"
    Amb *pull*, és el PBS remot qui té credencials per **llegir** el principal. Si algú pren el control del
    principal, no té cap clau per esborrar el remot.

??? question "2. Has perdut el node Proxmox VE i les còpies del PBS estaven xifrades. Què necessites per restaurar-les en un node nou?"
    El **fitxer de la clau** (o la *paper key*) i la seva contrasenya, si en tenia. Sense, les còpies són
    il·legibles. Per això es guarden fora del Proxmox i del PBS.

??? question "3. La poda ha esborrat 200 còpies, però el disc del PBS no té més espai lliure. Per què?"
    La poda només **marca**; els trossos s'esborren amb el **garbage collection**, que a més respecta un marge
    de 24 hores.

??? question "4. Quin rol dones a l'usuari que fa servir Proxmox VE per copiar al PBS i per què?"
    `DatastoreBackup` sobre el datastore (o l'espai de noms): pot fer còpies i restaurar les seves, però no pot
    podar ni esborrar res. La poda la fa el PBS amb una tasca programada.

??? question "5. Tens un PBS amb vuit HDD de 8 TB i les verificacions duren dos dies. Què milloraries?"
    Afegir dos **SSD en mirall com a special device** de ZFS (metadades) o passar a SSD. PBS fa moltes
    lectures aleatòries petites, i els HDD hi van molt lents.

Fonts: [documentació de PBS](https://pbs.proxmox.com/docs/) ·
[PBS 4.2](https://proxmox.com/en/about/company-details/press-releases/proxmox-backup-server-4-2) ·
[notes de versió](https://pbs.proxmox.com/wiki/Roadmap).
