# 🔴 Firmware i Secure Boot

!!! abstract "En 1 minut"
    El firmware és la capa **més oblidada i més difícil de netejar**: un atac aquí sobreviu a la
    reinstal·lació del sistema. El 2026 hi ha una tasca obligatòria: tenir a la UEFI els **certificats
    de Secure Boot del 2023**, perquè els del 2011 van caducar (KEK i CA UEFI el juny, el de Windows l'octubre).

## Quin firmware hi ha en un equip

| Component | Com s'actualitza |
| --- | --- |
| BIOS/UEFI de la placa | `fwupd` (Linux), Windows Update o eina del fabricant, USB des de la UEFI mateixa |
| Microcodi de la CPU | Paquets del sistema (`intel-microcode`, `amd64-microcode`, `microcode_ctl`) i BIOS |
| Base de dades de Secure Boot (`db`, `dbx`, `KEK`) | Windows Update, `fwupd`, BIOS del fabricant |
| SSD / NVMe | `fwupd`, eina del fabricant (Samsung Magician, Crucial, WD...), `nvme-cli` (amb compte) |
| Thunderbolt, docks, monitors, ratolins i teclats | `fwupd`, apps del fabricant (Logitech, Dell...) |
| TPM | BIOS o eina del fabricant (recorda l'error ROCA del 2017 en TPM Infineon) |
| BMC / IPMI / iLO / iDRAC (servidors) | Web de la BMC o Redfish; **xarxa de gestió aïllada** sempre |
| GPU | Controlador del sistema (i, rarament, VBIOS) |
| Xarxa: encaminador, commutador, AP, tallafocs | El seu web/CLI: vegeu la taula de sota |
| Impressores, càmeres IP, NAS, SAI | El seu web o app; moltes tenen l'«actualització automàtica» desactivada de fàbrica |

## Secure Boot: els certificats del 2023

```text
 PK (fabricant) ─► KEK (Microsoft KEK CA 2011 → KEK 2K CA 2023) ─► db / dbx
                                                                    ├─ Windows Production PCA 2011 → Windows UEFI CA 2023   (arrencada de Windows)
                                                                    ├─ Microsoft UEFI CA 2011 → Microsoft UEFI CA 2023        (shim de Linux, tercers)
                                                                    └─ (nou) Microsoft Option ROM UEFI CA 2023              (ROM de targetes)
```

- La caducitat **no impedeix arrencar**: la UEFI no comprova dates. El que es perd és la capacitat de
  rebre **noves correccions de l'arrencada** (gestor d'arrencada, revocacions a `dbx`, com les de BlackLotus).
- Els *shim* actuals d'AlmaLinux, RHEL, Debian i Ubuntu (x86_64) porten **doble signatura** (2011 i
  2023): arrenquen tant si la UEFI s'ha actualitzat com si no.
- Alguns equips nous surten de fàbrica **només amb els del 2023**: una ISO antiga de Linux amb un shim
  signat només amb el 2011 **no hi arrencarà**.
- **Ordre correcte**: primer actualitzar les variables UEFI (`db`/`KEK`), després el shim o el gestor
  d'arrencada. A l'inrevés pot deixar l'equip sense arrencar.

=== "Linux"
    ```bash
    mokutil --sb-state
    mokutil --db  | grep -E 'UEFI CA 2023|Windows UEFI CA 2023'
    mokutil --kek | grep 'KEK 2K CA 2023'
    fwupdmgr refresh; fwupdmgr get-updates         # ofereix «UEFI db» i «UEFI KEK» si el fabricant ho publica
    sudo fwupdmgr update
    ```
=== "Windows (administrador)"
    ```powershell
    Confirm-SecureBootUEFI
    [Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI db).Bytes)  -match 'Windows UEFI CA 2023'
    [Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI KEK).Bytes) -match 'KEK 2K CA 2023'
    Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\Servicing   # UEFICA2023Status
    ```
    L'aplicació **Seguretat del Windows** també en mostra l'estat. Guia oficial: <https://aka.ms/GetSecureBoot>.
=== "Màquines virtuals"
    Les VM amb UEFI (Hyper-V, Proxmox/OVMF, VMware, Azure Trusted Launch) també tenen `db` i `KEK`. A
    Proxmox, una VM creada fa anys conserva les variables antigues: actualitza-les des del convidat o
    torna a crear el disc EFI amb les claus noves.

## Xarxa i altres equips

| Equip | Comprovar | Actualitzar |
| --- | --- | --- |
| OpenWrt 25.12 | `ubus call system board` | `sysupgrade` (paquets amb `apk upgrade`) |
| MikroTik | `/system package print` | `/system package update install` **i després** `/system routerboard upgrade` + reinici (dos firmwares diferents) |
| Cisco IOS / IOS-XE | `show version` | Imatge nova + `boot system` + `reload` (amb finestra de manteniment) |
| FortiGate | `get system status` | Web o `execute restore image`; segueix la **ruta d'actualització** oficial entre versions |
| OPNsense / pfSense | Tauler | `opnsense-update` / interfície |
| Proxmox VE | `pveversion -v` | `apt update && apt dist-upgrade` |

!!! danger "Abans de tocar el firmware"
    Corrent estable (portàtil **endollat**, SAI als servidors), còpia de la configuració, BitLocker o
    LUKS amb TPM: **tingues la clau de recuperació a mà** (un canvi de firmware la pot demanar), i mai
    firmware d'una altra regió o d'un web que no sigui el del fabricant.

## Autoavaluació

??? question "1. Un equip sense els certificats del 2023, deixa d'arrencar?"
    No. Continua arrencant, però deixa de poder rebre correccions de l'arrencada i revocacions noves.

??? question "2. Per què a MikroTik cal fer dues actualitzacions?"
    Perquè RouterOS (el sistema) i RouterBOOT (el firmware de la placa) són diferents.

??? question "3. En quin ordre s'actualitzen les variables UEFI i el shim?"
    Primer les variables UEFI (db/KEK), després el shim o el gestor d'arrencada.
