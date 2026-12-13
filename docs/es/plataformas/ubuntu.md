# 🟡 Ubuntu y Debian (y sus variantes)

!!! abstract "En 1 minuto"
    `apt` actualiza los paquetes `.deb`, pero **no** los snaps, ni los flatpaks, ni el firmware, ni lo
    que instalaste con `pip`. En una LTS activa `unattended-upgrades` para la seguridad y revisa
    `/var/run/reboot-required`. Ubuntu 26.04 LTS tiene soporte hasta 2031 (2036 con Ubuntu Pro).

## Las capas en Ubuntu

| Capa | Orden |
| --- | --- |
| Índices y paquetes `.deb` | `sudo apt update && sudo apt full-upgrade` |
| Solo seguridad, automática | `unattended-upgrades` |
| Snaps (Firefox, Thunderbird, LXD... en Ubuntu) | `sudo snap refresh` · `snap refresh --list` |
| Flatpak (si lo has añadido) | `flatpak update` |
| Firmware (BIOS, SSD, Thunderbolt, Secure Boot) | `fwupdmgr refresh; fwupdmgr update` — ⚠️ enchufado y con la clave de recuperación: ver [avisos](../especialistas/firmware.md) |
| Microcódigo | paquetes `intel-microcode` / `amd64-microcode` (llegan con `apt`) |
| ESM y Livepatch (Ubuntu Pro) | `sudo pro attach` · `pro status` · `canonical-livepatch status` |
| Cambio de versión (24.04 → 26.04) | `sudo do-release-upgrade` (las LTS se ofrecen tras la primera versión puntual: 26.04.1) |

## Ubuntu 26.04 LTS: lo que cambia

- **apt 3.1**: salida más clara y `apt install --update paquete` (actualiza índices y paquete de una vez).
- **sudo-rs** y **coreutils en Rust** por defecto (`sudo.ws` y GNU coreutils siguen en el archivo).
  Algunas opciones de `sudo` no existen; si un script falla, mira el [anexo de problemas](../anexos/problemas.md).
- Formato **deb822** (`/etc/apt/sources.list.d/ubuntu.sources`) y claves con `Signed-By`.

## Actualizaciones por fases (*phased updates*)

Ubuntu publica algunas actualizaciones **a un porcentaje de equipos** y lo va subiendo si no hay
errores. Por eso `apt` puede decir «se han retenido» sin que tú hayas retenido nada.

```bash
apt-cache policy paquete           # verás «phased 10%»
sudo apt install --update paquete  # para saltarte la fase si de verdad lo necesitas ya
```

## Seguridad automática con `unattended-upgrades`

```bash
sudo apt install unattended-upgrades apt-listchanges
sudo dpkg-reconfigure -plow unattended-upgrades
sudo unattended-upgrade --dry-run --debug     # probar
journalctl -u unattended-upgrades ; less /var/log/unattended-upgrades/unattended-upgrades.log
```

Personalízalo **sin tocar** el fichero del paquete, con uno propio que se lee después:

```text title="scripts/linux/52unattended-upgrades-local"
--8<-- "scripts/linux/52unattended-upgrades-local"
```

## ¿Hace falta reiniciar?

```bash
cat /var/run/reboot-required.pkgs 2>/dev/null   # qué paquetes lo piden
sudo needrestart -r l                           # qué servicios usan bibliotecas viejas
uname -r ; ls /boot/vmlinuz-*                   # núcleo en marcha vs. instalados
```

## Repositorios de terceros

Cada PPA o repositorio externo es una **cadena de suministro** más con poder de root. Revisa:

```bash
ls /etc/apt/sources.list.d/
grep -r Signed-By /etc/apt/sources.list.d/
apt-key list 2>/dev/null   # si sale algo, son claves globales antiguas: muévelas a signed-by
```

## Variantes

| Variante | Diferencias |
| --- | --- |
| **Kubuntu, Xubuntu, Ubuntu MATE...** | Igual que Ubuntu; la aplicación gráfica cambia (Discover en KDE también gestiona Flatpak y firmware) |
| **Debian 13** | Sin snaps ni fases; seguridad en `trixie-security`; `unattended-upgrades` igual; versión mayor editando *sources* a la nueva y `apt full-upgrade` |
| **Linux Mint** | Gestor de actualizaciones propio, Flatpak por defecto, sin snaps |
| **Kali Linux** | *Rolling*: `sudo apt update && sudo apt full-upgrade` a menudo; nunca a medias |
| **Raspberry Pi OS** | Debian + firmware del Pi: `sudo rpi-eeprom-update -a` para el EEPROM de arranque |
| **Proxmox VE 9** | Debian 13 + repositorio de Proxmox: `apt update && apt dist-upgrade` (nunca `apt upgrade` a secas); PVE 8 murió en agosto de 2026. Repositorios sin suscripción y paso de 8 a 9: [Proxmox](proxmox.md) |

## Autoevaluación

??? question "1. `apt full-upgrade` no ha actualizado Firefox en Ubuntu. ¿Por qué?"
    Porque en Ubuntu Firefox es un **snap**: `sudo snap refresh firefox`.

??? question "2. `apt` dice que un paquete se ha retenido y no has hecho ningún `hold`. ¿Qué pasa?"
    Probablemente es una actualización por fases: `apt-cache policy paquete`.

??? question "3. ¿Dónde se personaliza `unattended-upgrades` sin que se pierda al actualizar el paquete?"
    En un fichero propio en `/etc/apt/apt.conf.d/` con un número mayor que 50.
