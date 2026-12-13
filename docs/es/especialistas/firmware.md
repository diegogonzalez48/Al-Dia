# 🔴 Firmware y Secure Boot

!!! abstract "En 1 minuto"
    El firmware es la capa **más olvidada y más difícil de limpiar**: un ataque ahí sobrevive a
    reinstalar el sistema. En 2026 hay una tarea obligatoria: tener en la UEFI los **certificados de
    Secure Boot de 2023**, porque los de 2011 caducaron (KEK y CA UEFI en junio, el de Windows en octubre).

## Qué firmware hay en un equipo

| Componente | Cómo se actualiza |
| --- | --- |
| BIOS/UEFI de la placa | `fwupd` (Linux), Windows Update o herramienta del fabricante, USB desde la propia UEFI |
| Microcódigo de la CPU | Paquetes del sistema (`intel-microcode`, `amd64-microcode`, `microcode_ctl`) y BIOS |
| Base de datos de Secure Boot (`db`, `dbx`, `KEK`) | Windows Update, `fwupd`, BIOS del fabricante |
| SSD / NVMe | `fwupd`, herramienta del fabricante (Samsung Magician, Crucial, WD...), `nvme-cli` (con cuidado) |
| Thunderbolt, docks, monitores, ratones y teclados | `fwupd`, apps del fabricante (Logitech, Dell...) |
| TPM | BIOS o herramienta del fabricante (recuerda el fallo ROCA de 2017 en TPM Infineon) |
| BMC / IPMI / iLO / iDRAC (servidores) | Web de la BMC o Redfish; **red de gestión aislada** siempre |
| GPU | Controlador del sistema (y, rara vez, VBIOS) |
| Red: router, conmutador, AP, cortafuegos | Su web/CLI: ver tabla de abajo |
| Impresoras, cámaras IP, NAS, SAI | Su web o app; muchas tienen «actualización automática» desactivada de fábrica |

## Secure Boot: los certificados de 2023

```text
 PK (fabricante) ─► KEK (Microsoft KEK CA 2011 → KEK 2K CA 2023) ─► db / dbx
                                                                    ├─ Windows Production PCA 2011 → Windows UEFI CA 2023   (arranque de Windows)
                                                                    ├─ Microsoft UEFI CA 2011 → Microsoft UEFI CA 2023        (shim de Linux, terceros)
                                                                    └─ (nuevo) Microsoft Option ROM UEFI CA 2023             (ROM de tarjetas)
```

- La caducidad **no impide arrancar**: la UEFI no comprueba fechas. Lo que se pierde es la capacidad de
  recibir **nuevas correcciones del arranque** (gestor de arranque, revocaciones en `dbx`, como las de
  BlackLotus).
- Los *shim* actuales de AlmaLinux, RHEL, Debian y Ubuntu (x86_64) llevan **doble firma** (2011 y
  2023): arrancan tanto si la UEFI se ha actualizado como si no.
- Algunos equipos nuevos salen de fábrica **solo con los de 2023**: una ISO antigua de Linux con un
  shim firmado solo con 2011 **no arrancará** en ellos.
- **Orden correcto**: primero actualizar las variables UEFI (`db`/`KEK`), después el shim o el gestor
  de arranque. Al revés puede dejar el equipo sin arrancar.

=== "Linux"
    ```bash
    mokutil --sb-state
    mokutil --db  | grep -E 'UEFI CA 2023|Windows UEFI CA 2023'
    mokutil --kek | grep 'KEK 2K CA 2023'
    fwupdmgr refresh; fwupdmgr get-updates         # ofrece «UEFI db» y «UEFI KEK» si el fabricante lo publica
    sudo fwupdmgr update
    ```
=== "Windows (administrador)"
    ```powershell
    Confirm-SecureBootUEFI
    [Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI db).Bytes)  -match 'Windows UEFI CA 2023'
    [Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI KEK).Bytes) -match 'KEK 2K CA 2023'
    Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\Servicing   # UEFICA2023Status
    ```
    La aplicación **Seguridad de Windows** también muestra el estado. Guía oficial: <https://aka.ms/GetSecureBoot>.
=== "Máquinas virtuales"
    Las VM con UEFI (Hyper-V, Proxmox/OVMF, VMware, Azure Trusted Launch) también tienen `db` y `KEK`.
    En Proxmox, una VM creada hace años conserva sus variables antiguas: actualízalas desde el
    invitado o recrea el disco EFI con las claves nuevas.

## Red y otros equipos

| Equipo | Comprobar | Actualizar |
| --- | --- | --- |
| OpenWrt 25.12 | `ubus call system board` | `sysupgrade` (paquetes con `apk upgrade`) |
| MikroTik | `/system package print` | `/system package update install` **y después** `/system routerboard upgrade` + reinicio (dos firmwares distintos) |
| Cisco IOS / IOS-XE | `show version` | Imagen nueva + `boot system` + `reload` (con ventana de mantenimiento) |
| FortiGate | `get system status` | Web o `execute restore image`; sigue la **ruta de actualización** oficial entre versiones |
| OPNsense / pfSense | Panel | `opnsense-update` / interfaz |
| Proxmox VE | `pveversion -v` | `apt update && apt dist-upgrade` |

!!! danger "Antes de tocar firmware"
    Corriente estable (portátil **enchufado**, SAI en servidores), copia de la configuración, BitLocker o
    LUKS con TPM: **ten la clave de recuperación a mano** (un cambio de firmware puede pedirla), y nunca
    firmware de otra región o de una web que no sea la del fabricante.

## Autoevaluación

??? question "1. Un equipo sin los certificados de 2023, ¿deja de arrancar?"
    No. Sigue arrancando, pero deja de poder recibir correcciones del arranque y revocaciones nuevas.

??? question "2. ¿Por qué en MikroTik hay que hacer dos actualizaciones?"
    Porque RouterOS (el sistema) y RouterBOOT (el firmware de la placa) son distintos.

??? question "3. ¿En qué orden se actualizan las variables UEFI y el shim?"
    Primero las variables UEFI (db/KEK), después el shim o el gestor de arranque.
