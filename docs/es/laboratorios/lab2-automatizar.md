# Lab 2 · Automatizar y saber volver atrás (Linux)

| Campo | Valor |
| --- | --- |
| **Nivel** | 🔴 |
| **Objetivo** | Dejar las actualizaciones de seguridad automáticas con reinicio en ventana, comprobarlo y practicar la vuelta atrás |
| **Equipos** | VM Ubuntu 26.04 y VM AlmaLinux 10 con instantánea previa |
| **Duración** | 2 h |

## 1. Instantánea

Antes de nada, haz una instantánea de las dos VM (Proxmox, VirtualBox, `vagrant snapshot save antes`...).

## 2. Ubuntu: `unattended-upgrades` con ventana

```bash
sudo apt install -y unattended-upgrades apt-listchanges needrestart
sudo cp scripts/linux/52unattended-upgrades-local /etc/apt/apt.conf.d/
sudo unattended-upgrade --dry-run --debug 2>&1 | grep -E 'Allowed origins|Packages that will be upgraded'
systemctl list-timers 'apt-daily*'
```

Cambia la hora de ejecución para que coincida con tu ventana:

```bash
sudo systemctl edit apt-daily-upgrade.timer
# [Timer]
# OnCalendar=
# OnCalendar=*-*-* 03:00
# RandomizedDelaySec=15m
```

## 3. AlmaLinux: `dnf-automatic` solo seguridad

```bash
sudo dnf install -y dnf-automatic
sudo cp scripts/linux/automatic.conf /etc/dnf/automatic.conf
sudo systemctl enable --now dnf-automatic.timer
sudo systemctl start dnf-automatic.service && journalctl -u dnf-automatic -n 30
```

## 4. Provocar y deshacer

=== "AlmaLinux"
    ```bash
    sudo dnf install -y tree            # transacción de prueba
    dnf history list | head -5
    sudo dnf history undo last -y       # deshacer
    ```
=== "Ubuntu"
    ```bash
    apt-cache policy openssl            # versiones disponibles
    sudo apt install openssl=VERSIÓN_ANTERIOR   # bajar de versión (si el repositorio la tiene)
    sudo apt-mark hold openssl ; sudo apt-mark unhold openssl
    sudo snap revert firefox            # snaps: volver a la revisión anterior
    ```
=== "Núcleo"
    Reinicia, en GRUB elige **Opciones avanzadas** → núcleo anterior. Comprueba con `uname -r`. Así se
    recupera un equipo cuando un núcleo nuevo da problemas.

## 5. Verificar

```bash
./scripts/linux/inventario-actualizaciones.sh
```

Debe salir `[ OK ] unattended-upgrades` / `[ OK ] dnf-automatic`.

## Comprobación

- [ ] Las dos VM instalan seguridad solas y lo veo en el registro.
- [ ] El reinicio solo ocurre en la ventana y si hace falta.
- [ ] He deshecho una transacción y he arrancado con el núcleo anterior.
- [ ] He borrado las instantáneas al terminar.

## Retos

1. Envía el informe de `unattended-upgrades` por correo a un buzón de pruebas.
2. Escribe un *playbook* de Ansible que aplique esta configuración a 10 equipos en dos anillos.
