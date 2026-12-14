# 🟡 Proxmox VE 8 i 9 (repositoris sense subscripció)

!!! abstract "En 1 minut"
    Proxmox VE és Debian amb un repositori propi. Sense subscripció, cal **desactivar el repositori
    *enterprise*** (si no, `apt update` dona error 401) i **activar `pve-no-subscription`**. S'actualitza
    **sempre** amb `apt dist-upgrade` (mai `apt upgrade` sol). **Proxmox VE 8 va morir l'agost del 2026**:
    si encara en tens algun, passa'l a 9.

!!! tip "Vols aprendre Proxmox des del principi?"
    Aquesta pàgina només tracta les **actualitzacions**. La formació completa (màquines virtuals, contenidors i
    `pveam`, Windows amb VirtIO, Proxmox Backup Server, TrueNAS i el maquinari mínim) és a
    [Virtualització i emmagatzematge](../virtualitzacio/proxmox-ve.md).

!!! warning "Sense subscripció = sense la capa extra de proves"
    Proxmox **no recomana** `pve-no-subscription` en servidors de producció: els seus paquets arriben abans
    i no sempre estan tan provats com els d'*enterprise*. Per a una aula, un laboratori o casa és el normal;
    en producció, subscripció o, com a mínim, **anells** (primer un node de proves).

| | Proxmox VE 9 | Proxmox VE 8 |
| --- | --- | --- |
| Base | Debian 13 «trixie» | Debian 12 «bookworm» |
| Estat (12/2026) | Amb suport | **Mort** (ag. 2026) |
| Format dels repositoris | deb822 (`.sources`) | Una línia (`.list`) |
| Ceph sense subscripció | `ceph-tentacle` (v20.2, recomanat) · `ceph-squid` (v19.2, mor el set. 2026) | `ceph-squid` (necessari per passar a 9) |

## Proxmox VE 9: repositoris sense subscripció

1. **Desactiva l'*enterprise*** afegint-hi `Enabled: no` (no cal esborrar el fitxer):

    ```text title="/etc/apt/sources.list.d/pve-enterprise.sources"
    --8<-- "scripts/proxmox/pve9/pve-enterprise.sources"
    ```

2. **Activa `pve-no-subscription`**:

    ```text title="/etc/apt/sources.list.d/proxmox.sources"
    --8<-- "scripts/proxmox/pve9/proxmox.sources"
    ```

3. **Només si fas servir Ceph** (hiperconvergent), canvia `/etc/apt/sources.list.d/ceph.sources` per:

    ```text title="/etc/apt/sources.list.d/ceph.sources"
    --8<-- "scripts/proxmox/pve9/ceph.sources"
    ```

    Si el clúster encara és a Squid, deixa `ceph-squid` fins que segueixis la guia oficial de Squid → Tentacle.

    !!! danger "Mai `ceph-squid` i `ceph-tentacle` actius alhora"
        apt tria sempre la versió més nova: qualsevol `apt dist-upgrade` saltaria de Squid a Tentacle sense
        seguir la guia de Ceph. Deixa'n **un**: sense clúster Ceph (`pveceph status` diu que no està
        configurat), només `ceph-tentacle`; amb clúster a Squid, només `ceph-squid` fins que el migris.
        Al web: **Node → Updates → Repositories**, selecciona la línia i prem **Disable**.

4. Comprova-ho:

    ```bash
    apt update                       # sense errors 401
    apt policy proxmox-ve            # el «Candidate» ve de download.proxmox.com ... pve-no-subscription
    ```

També es pot fer des del web: **Node → Updates → Repositories** → *Add* → *No-Subscription*, i *Disable*
a l'*enterprise*.

## Proxmox VE 8 (només per deixar-lo a punt per passar a 9)

```text title="/etc/apt/sources.list.d/pve-enterprise.list (comentat)"
--8<-- "scripts/proxmox/pve8/pve-enterprise.list"
```

```text title="/etc/apt/sources.list.d/pve-no-subscription.list"
--8<-- "scripts/proxmox/pve8/pve-no-subscription.list"
```

```text title="/etc/apt/sources.list.d/ceph.list (només amb Ceph)"
--8<-- "scripts/proxmox/pve8/ceph.list"
```

## Actualitzar (8 o 9)

```bash
apt update
apt dist-upgrade          # MAI «apt upgrade» sol: deixa Proxmox a mitges
pveversion -v | head -3
[ -f /var/run/reboot-required ] && echo "⚠️  Nucli nou: migra les VM i reinicia dins la finestra de manteniment"
```

- **Abans**: còpia de seguretat provada de les VM/CT (Proxmox Backup Server o `vzdump`).
- **En un clúster**: **un node cada vegada**; migra les VM fora abans de reiniciar i espera que el clúster
  estigui sa (`pvecm status`) abans del següent.
- Per SSH, dins de `tmux` o `screen`: si es talla la connexió, l'actualització continua.
- L'avís de «No valid subscription» en entrar al web és normal sense subscripció.

## Passar de 8 a 9 (resum de la guia oficial)

1. Actualitza a l'última **8.4** (`pveversion` ≥ 8.4.1). Amb Ceph, primer a **Squid 19.2**.
2. Còpia provada de totes les VM/CT, accés de **consola** (IPMI/iLO/iDRAC o físic) i ≥ 10 GB lliures a `/`.
3. `pve8to9 --full` i corregeix tot el que marqui (no canvia res, només informa). Repeteix-ho fins que estigui net.
4. Migra les VM fora del node.
5. Canvia `bookworm` per `trixie` als repositoris de Debian i posa els de Proxmox 9 de dalt (format
   `.sources`); treu els `.list` vells de Proxmox i Ceph.
6. `apt update` sense errors → `apt dist-upgrade`. A les preguntes de configuració, en cas de dubte,
   **mantén la versió actual**.
7. `pve8to9` un altre cop, **reinicia** i passa al node següent.

Guia completa: [Upgrade from 8 to 9](https://pve.proxmox.com/wiki/Upgrade_from_8_to_9).

## El que també cal actualitzar en un Proxmox

| Capa | Com |
| --- | --- |
| Firmware del servidor i de la BMC (iLO, iDRAC, IPMI) | Eina del fabricant; BMC en xarxa de gestió aïllada ([Firmware](../especialistes/firmware.md)) |
| Microcodi | `apt install intel-microcode` o `amd64-microcode` (component `non-free-firmware` de Debian) |
| Contenidors LXC | Cadascun per dins (`apt`, `dnf`, `apk`...) i les **plantilles**: `pveam update` |
| Màquines virtuals | Cadascuna amb el seu sistema; i el seu **firmware UEFI** (OVMF) i certificats de Secure Boot |
| Proxmox Backup Server | Mateix esquema de repositoris (`pbs-no-subscription`) |

## Autoavaluació

??? question "1. `apt update` dona «401 Unauthorized» a enterprise.proxmox.com. Per què?"
    Perquè el repositori *enterprise* està actiu i no hi ha subscripció: afegeix-hi `Enabled: no` i activa `pve-no-subscription`.

??? question "2. Per què mai `apt upgrade` sol a Proxmox?"
    Perquè no instal·la paquets nous ni treu els que sobren, i Proxmox els necessita en actualitzar: queda a mitges. Es fa servir `apt dist-upgrade`.

??? question "3. Quina ordre revisa si un node està a punt per passar de 8 a 9?"
    `pve8to9 --full`.
