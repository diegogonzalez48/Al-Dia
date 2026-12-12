# 🟡 AlmaLinux, RHEL y familia

!!! abstract "En 1 minuto"
    `dnf upgrade` actualiza todo el sistema; `dnf upgrade --security` solo lo que tiene aviso de
    seguridad. `dnf-automatic` lo hace solo. Las versiones menores (10.2 → 10.3) llegan con un simple
    `dnf upgrade`; las mayores (9 → 10) necesitan ELevate o reinstalar. AlmaLinux 10 tiene soporte hasta 2035.

## Las capas en AlmaLinux 10

| Capa | Orden |
| --- | --- |
| Paquetes (BaseOS, AppStream, CRB, extras) | `sudo dnf upgrade --refresh` |
| Solo seguridad | `sudo dnf upgrade --security` · `dnf updateinfo list --security` |
| Un aviso concreto | `dnf updateinfo info ALSA-2026:XXXX` · `dnf upgrade --advisory=ALSA-2026:XXXX` |
| Automático | `dnf-automatic` (ver abajo) |
| ¿Reiniciar? | `dnf needs-restarting -r` (código 1 = sí) · `dnf needs-restarting -s` (servicios) |
| EPEL y COPR | Se actualizan con `dnf`, pero son **otra organización**: `dnf repolist -v` |
| Flatpak (escritorio) | `flatpak update` |
| Firmware | `fwupdmgr update` (⚠️ ver [avisos](../especialistas/firmware.md)) y `linux-firmware` / `microcode_ctl` |
| Deshacer | `dnf history list` · `dnf history undo N` |

!!! info "AlmaLinux 10.3 (16/11/2026)"
    Basada en RHEL 10.3, con núcleo 6.12 y parches de 36 CVE que RHEL 10.3 todavía no traía al salir.
    Recupera ModSecurity y OWASP CRS, y pasa a Podman 6. Hay ISO **x86_64_v2** para CPU antiguas.

## dnf-automatic

```bash
sudo dnf install dnf-automatic
sudo cp scripts/linux/automatic.conf /etc/dnf/automatic.conf
sudo systemctl enable --now dnf-automatic.timer
systemctl list-timers 'dnf-automatic*' ; journalctl -u dnf-automatic
```

```ini title="scripts/linux/automatic.conf"
--8<-- "scripts/linux/automatic.conf"
```

## Lo difícil o poco conocido

- **Bloquear versiones**: `dnf install python3-dnf-plugin-versionlock` y `dnf versionlock add paquete`.
  Ojo: un bloqueo olvidado deja ese paquete **sin parches**.
- **Varios núcleos instalados**: `installonly_limit=3` en `/etc/dnf/dnf.conf`; arranca el nuevo y deja
  el anterior como red de seguridad.
- **Parches del núcleo en caliente**: RHEL tiene `kpatch`; AlmaLinux no lo ofrece de serie (existen
  servicios comerciales de terceros). En la práctica: reinicio planificado.
- **Claves GPG**: `rpm -qa gpg-pubkey*` · cada repositorio añadido trae la suya.
- **Integridad**: `rpm -Va` compara los ficheros instalados con los del paquete (útil tras un incidente).
- **Instantáneas**: AlmaLinux 10 incluye soporte Btrfs; con Btrfs y `snapper` puedes volver atrás
  todo el sistema. En máquinas virtuales, la instantánea del hipervisor antes de actualizar.

## Variantes

| Variante | Diferencias |
| --- | --- |
| **RHEL** | Igual, con suscripción (`subscription-manager`); `kpatch`; Insights |
| **Rocky Linux** | Igual que AlmaLinux (avisos RLSA) |
| **CentOS Stream 10** | Va **por delante** de RHEL; Stream 9 muere hacia mayo de 2027 |
| **Fedora** | Una versión cada ~6 meses, ~13 meses de vida; `dnf5`; cambio de versión con `dnf system-upgrade download --releasever=N` |
| **Oracle Linux** | `ksplice` para parches en caliente |
| **Cambio de versión mayor (9 → 10)** | [ELevate](https://almalinux.org/elevate/) (`leapp`) o reinstalación limpia (recomendada en servidores) |

## Autoevaluación

??? question "1. ¿Qué devuelve `dnf needs-restarting -r` si hay que reiniciar?"
    Código de salida 1 (y lo explica en el texto).

??? question "2. ¿Cómo deshaces la última transacción de dnf?"
    `dnf history list` para ver el número y `dnf history undo N`.

??? question "3. ¿Se pasa de AlmaLinux 9 a 10 con `dnf upgrade`?"
    No: las versiones mayores necesitan ELevate o reinstalar. `dnf upgrade` solo cambia de versión menor.
