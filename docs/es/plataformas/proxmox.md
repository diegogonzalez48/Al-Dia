# 🟡 Proxmox VE 8 y 9 (repositorios sin suscripción)

!!! abstract "En 1 minuto"
    Proxmox VE es Debian con un repositorio propio. Sin suscripción, hay que **desactivar el repositorio
    *enterprise*** (si no, `apt update` da error 401) y **activar `pve-no-subscription`**. Se actualiza
    **siempre** con `apt dist-upgrade` (nunca `apt upgrade` a secas). **Proxmox VE 8 murió en agosto de
    2026**: si aún tienes alguno, pásalo a 9.

!!! tip "¿Quieres aprender Proxmox desde el principio?"
    Esta página solo trata las **actualizaciones**. La formación completa (máquinas virtuales, contenedores y
    `pveam`, Windows con VirtIO, Proxmox Backup Server, TrueNAS y el hardware mínimo) está en
    [Virtualización y almacenamiento](../virtualizacion/proxmox-ve.md).

!!! warning "Sin suscripción = sin la capa extra de pruebas"
    Proxmox **no recomienda** `pve-no-subscription` en servidores de producción: sus paquetes llegan antes
    y no siempre están tan probados como los de *enterprise*. Para un aula, un laboratorio o casa es lo
    normal; en producción, suscripción o, como mínimo, **anillos** (un nodo de pruebas primero).

| | Proxmox VE 9 | Proxmox VE 8 |
| --- | --- | --- |
| Base | Debian 13 «trixie» | Debian 12 «bookworm» |
| Estado (12/2026) | Con soporte | **Muerto** (ago. 2026) |
| Formato de repositorios | deb822 (`.sources`) | Una línea (`.list`) |
| Ceph sin suscripción | `ceph-tentacle` (v20.2, recomendado) · `ceph-squid` (v19.2, muere en sep. 2026) | `ceph-squid` (necesario para pasar a 9) |

## Proxmox VE 9: repositorios sin suscripción

1. **Desactiva el *enterprise*** añadiendo `Enabled: no` (no hace falta borrar el fichero):

    ```text title="/etc/apt/sources.list.d/pve-enterprise.sources"
    --8<-- "scripts/proxmox/pve9/pve-enterprise.sources"
    ```

2. **Activa `pve-no-subscription`**:

    ```text title="/etc/apt/sources.list.d/proxmox.sources"
    --8<-- "scripts/proxmox/pve9/proxmox.sources"
    ```

3. **Solo si usas Ceph** (hiperconvergente), cambia `/etc/apt/sources.list.d/ceph.sources` por:

    ```text title="/etc/apt/sources.list.d/ceph.sources"
    --8<-- "scripts/proxmox/pve9/ceph.sources"
    ```

    Si tu clúster sigue en Squid, deja `ceph-squid` hasta seguir la guía oficial de Squid → Tentacle.

    !!! danger "Nunca `ceph-squid` y `ceph-tentacle` activos a la vez"
        apt elige siempre la versión más nueva: cualquier `apt dist-upgrade` saltaría de Squid a Tentacle
        sin seguir la guía de Ceph. Deja **uno**: sin clúster Ceph (`pveceph status` dice que no está
        configurado), solo `ceph-tentacle`; con clúster en Squid, solo `ceph-squid` hasta migrarlo.
        En la web: **Nodo → Updates → Repositories**, selecciona la línea y pulsa **Disable**.

4. Comprueba:

    ```bash
    apt update                       # sin errores 401
    apt policy proxmox-ve            # el «Candidate» viene de download.proxmox.com ... pve-no-subscription
    ```

También se puede hacer desde la web: **Nodo → Updates → Repositories** → *Add* → *No-Subscription*, y
*Disable* en el de *enterprise*.

## Proxmox VE 8 (solo para dejarlo listo para pasar a 9)

```text title="/etc/apt/sources.list.d/pve-enterprise.list (comentado)"
--8<-- "scripts/proxmox/pve8/pve-enterprise.list"
```

```text title="/etc/apt/sources.list.d/pve-no-subscription.list"
--8<-- "scripts/proxmox/pve8/pve-no-subscription.list"
```

```text title="/etc/apt/sources.list.d/ceph.list (solo con Ceph)"
--8<-- "scripts/proxmox/pve8/ceph.list"
```

## Actualizar (8 o 9)

```bash
apt update
apt dist-upgrade          # NUNCA «apt upgrade» a secas: deja Proxmox a medias
pveversion -v | head -3
[ -f /var/run/reboot-required ] && echo "⚠️  Nuevo núcleo: migra las VM y reinicia en la ventana de mantenimiento"
```

- **Antes**: copia de seguridad probada de las VM/CT (Proxmox Backup Server o `vzdump`).
- **En un clúster**: **un nodo cada vez**; migra las VM fuera antes de reiniciar y espera a que el clúster
  esté sano (`pvecm status`) antes del siguiente.
- Por SSH, dentro de `tmux` o `screen`: si se corta la conexión, la actualización sigue.
- El aviso de «No valid subscription» al entrar en la web es normal sin suscripción.

## Pasar de 8 a 9 (resumen de la guía oficial)

1. Actualiza a la última **8.4** (`pveversion` ≥ 8.4.1). Con Ceph, primero a **Squid 19.2**.
2. Copia probada de todas las VM/CT, acceso de **consola** (IPMI/iLO/iDRAC o físico) y ≥ 10 GB libres en `/`.
3. `pve8to9 --full` y corrige todo lo que marque (no cambia nada, solo informa). Repítelo hasta que esté limpio.
4. Migra las VM fuera del nodo.
5. Cambia `bookworm` por `trixie` en los repositorios de Debian y pon los de Proxmox 9 de arriba
   (formato `.sources`); quita los `.list` viejos de Proxmox y Ceph.
6. `apt update` sin errores → `apt dist-upgrade`. En las preguntas de configuración, en caso de duda,
   **mantén la versión actual**.
7. `pve8to9` otra vez, **reinicia** y pasa al siguiente nodo.

Guía completa: [Upgrade from 8 to 9](https://pve.proxmox.com/wiki/Upgrade_from_8_to_9).

## Lo que también hay que actualizar en un Proxmox

| Capa | Cómo |
| --- | --- |
| Firmware del servidor y de la BMC (iLO, iDRAC, IPMI) | Herramienta del fabricante; BMC en red de gestión aislada ([Firmware](../especialistas/firmware.md)) |
| Microcódigo | `apt install intel-microcode` o `amd64-microcode` (componente `non-free-firmware` de Debian) |
| Contenedores LXC | Cada uno por dentro (`apt`, `dnf`, `apk`...) y las **plantillas**: `pveam update` |
| Máquinas virtuales | Cada una con su sistema; y su **firmware UEFI** (OVMF) y certificados de Secure Boot |
| Proxmox Backup Server | Mismo esquema de repositorios (`pbs-no-subscription`) |

## Autoevaluación

??? question "1. `apt update` da «401 Unauthorized» en enterprise.proxmox.com. ¿Por qué?"
    Porque el repositorio *enterprise* está activo y no hay suscripción: añade `Enabled: no` y activa `pve-no-subscription`.

??? question "2. ¿Por qué nunca `apt upgrade` a secas en Proxmox?"
    Porque no instala paquetes nuevos ni quita los que sobran, y Proxmox los necesita al actualizar: queda a medias. Se usa `apt dist-upgrade`.

??? question "3. ¿Qué orden revisa si un nodo está listo para pasar de 8 a 9?"
    `pve8to9 --full`.
