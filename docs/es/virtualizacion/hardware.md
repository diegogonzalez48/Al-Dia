# 🟡 Hardware mínimo y controladores antiguos

!!! abstract "En 1 minuto"
    Antes de instalar **Proxmox VE 9.3**, **Proxmox Backup Server 4.2** o **TrueNAS 27**, y antes de poner en
    ellos **Windows 11 26H2** o **Windows Server 2025**, mira tres cosas: que la CPU tenga
    **virtualización** y, como mínimo, el nivel **x86-64-v2** (SSE4.2 + POPCNT); que haya **suficiente RAM**;
    y que los discos vayan por una **HBA** (no por RAID por hardware). Los núcleos nuevos (7.0 en Proxmox,
    6.18 en TrueNAS) fallan sobre todo con **controladoras RAID antiguas**, **tarjetas de red integradas de
    Intel y Realtek** y **gráficas NVIDIA viejas**. El script `comprueba-nodo.sh` lo revisa todo sin cambiar nada.

## Versiones de referencia (diciembre de 2026)

| Producto | Versión | Base | Núcleo |
| --- | --- | --- | --- |
| Proxmox VE | **9.3** (25/11/2026) | Debian 13.8 | 7.0 (7.3 opcional) |
| Proxmox Backup Server | **4.2** (29/4/2026) | Debian 13.4 | 7.0 |
| TrueNAS Community Edition | **27.0** (8/12/2026) | Debian | 6.18 LTS, OpenZFS 2.4 |
| Windows 11 | **26H2** (29/9/2026) | Misma rama que 24H2 y 25H2 | — |
| Windows Server | **2025** | — | — |

## Requisitos mínimos y recomendados

| | Proxmox VE 9.3 | Proxmox Backup Server 4.2 | TrueNAS 27 |
| --- | --- | --- | --- |
| **CPU** | x86-64 (o Arm64 Armv9-A) con **Intel VT-x / AMD-V**; VT-d/AMD-Vi para pasar PCIe | x86-64, mínimo 2 núcleos; recomendado 4 o más | Cualquier x86-64 de Intel o AMD |
| **RAM mínima** | 1 GB (solo para probar) | 2 GB (solo para probar) | **8 GB** |
| **RAM recomendada** | 2 GB para el sistema + la de las VM; con ZFS o Ceph, **~1 GB por TB** | 4 GB + **1 GB por TB** de datos | 8 GB hasta 8 discos + 1 GB por disco más; 16–32 GB para servir discos de VM por iSCSI |
| **Disco del sistema** | Cualquiera; recomendado SSD redundante | ≥ 32 GB, redundante | **SSD de ≥ 20 GB** (no un pendrive) |
| **Discos de datos** | SSD; ZFS sin RAID por hardware | **SSD de empresa**; si son HDD, un *special device* ZFS en espejo | ≥ 2 discos iguales, **CMR** (no SMR), por HBA |
| **Red** | 1 Gbit redundante; 10 Gbit para Ceph o almacenamiento compartido | Varios Gbit redundantes | Intel o Chelsio, las mejor soportadas |
| **ECC** | Recomendable | Recomendable | Muy recomendable |

| | Windows 11 26H2 | Windows Server 2025 |
| --- | --- | --- |
| **CPU** | 64 bits, 2 núcleos a ≥ 1 GHz, **SSE4.2 y POPCNT** (desde la 24H2) | 1,4 GHz, 64 bits, **SSE4.2, POPCNT**, CMPXCHG16b, LAHF/SAHF, PrefetchW, NX/DEP y **SLAT** (EPT/NPT) |
| **RAM** | 4 GB | 512 MB (Core) · 2 GB (Experiencia de escritorio) |
| **Disco** | 64 GB | 32 GB |
| **Firmware** | **UEFI con Secure Boot** | UEFI 2.3.1c con Secure Boot (necesario para algunas funciones) |
| **TPM** | **2.0, obligatorio** | 2.0, para BitLocker y *Secured-core* |

!!! warning "No existe Windows 11 de 32 bits"
    Cuando decimos «x86» hablamos de **x86-64** (también llamado x64 o amd64). Windows 11 y Windows Server
    2025 solo existen en **x64** y en **Arm64**. Proxmox VE en Arm es otra instalación (con Windows Arm64);
    este curso usa x64.

## El nivel de la CPU: x86-64-v1, v2, v3 y v4

Los sistemas nuevos exigen instrucciones que las CPU antiguas no tienen. Es lo primero que hay que mirar en
un servidor reaprovechado:

| Nivel | Añade | Ejemplos de CPU | Qué **no** arranca |
| --- | --- | --- | --- |
| v1 | x86-64 básico | Core 2 antiguos, Opteron 6100 (Magny-Cours), Athlon 64 | Windows 11 24H2+/26H2, Windows Server 2025, AlmaLinux/RHEL 10 |
| **v2** | SSE4.2, POPCNT, SSSE3, CMPXCHG16b | Nehalem (2008) o posterior, Opteron 6200/6300 (Bulldozer/Piledriver) | RHEL 10 y la ISO normal de AlmaLinux 10 (hace falta la variante `x86_64_v2`) |
| **v3** | AVX2, BMI1/2, FMA, MOVBE | Haswell (2013) o posterior, Ryzen/EPYC | — |
| v4 | AVX-512 | Xeon Scalable, Zen 4 | — |

!!! example "El SuperMicro del aula (Opteron 6200/6300)"
    Es **x86-64-v2**: funcionan Proxmox VE 9.3, Windows Server 2025, Windows 11 26H2 y AlmaLinux 10.3 con la
    ISO `x86_64_v2`. **No** funciona RHEL 10 ni la ISO normal de AlmaLinux 10 (v3). Si las CPU fueran Opteron
    6100, serían v1 y no arrancaría ni Windows Server 2025.

En las VM, el **tipo de CPU** que elige Proxmox decide qué ve el invitado:

| Tipo de CPU en Proxmox | Nivel que ve la VM | Cuándo |
| --- | --- | --- |
| `kvm64`, `qemu64` | v1 | **Nunca** para Windows 11 24H2+ ni Server 2025: no arrancan |
| **`x86-64-v2-AES`** | v2 + AES | **Por defecto** en las VM nuevas; migra entre nodos distintos |
| `x86-64-v3` | v3 | Todos los nodos del clúster con AVX2 |
| `host` | Todo lo que tenga el nodo | Más rendimiento, pero solo si **todos los nodos son iguales** (si no, la migración en caliente falla) |

## Problemas conocidos con hardware antiguo (2025–2026)

Los núcleos nuevos quitan soporte, cambian controladores y destapan errores de firmware viejo. Estos son los
casos que más se repiten en los foros de Proxmox y TrueNAS:

| Hardware | Controlador | Qué pasa | Qué hacer |
| --- | --- | --- | --- |
| **RAID LSI/Broadcom MegaRAID**: Dell PERC H330/H730, SAS3008/3508 en modo RAID, Huawei, SuperMicro con 9540 | `megaraid_sas` | Con los núcleos 6.17 y 7.0, algunas fallan al arrancar («Could not get controller info») o el firmware se reinicia bajo carga; en un caso corrompió las particiones EFI al actualizar | Pasa la tarjeta a **modo HBA/IT** (`mpt3sas`). Si no se puede, **fija** el último núcleo que funcione y actualiza el firmware de la tarjeta |
| **Intel I217/I219/82579 integrada** (muchos PC de sobremesa y NUC) | `e1000e` | «Detected Hardware Unit Hang»: la red se cuelga, sobre todo con VLAN y mucho tráfico. Proxmox añadió un parche en el núcleo 7.0.14-28 | Actualiza el núcleo; si vuelve a pasar, desactiva **EEE** y los *offloads* TSO/GSO (ver abajo) o pon una tarjeta PCIe |
| **Intel I225-V/I226-V** (2,5 Gbit) | `igc` | Puertos que desaparecen tras pasar de PVE 8 a 9; el paso de la tarjeta a una VM (p. ej. OPNsense) puede fallar con el núcleo 7.3 | Actualiza el firmware NVM de la placa; prueba el núcleo nuevo antes de dejarlo por defecto |
| **Realtek** RTL8111/8125 | `r8169` | Cortes bajo carga en algunos modelos | Desactiva los *offloads* de checksum; en un servidor, mejor Intel o Broadcom |
| **QLogic/NetXen** (HP NC375T) | `netxen_nic` | En PVE 9, el paquete `firmware-netxen` quiere quitar `pve-firmware` y el núcleo | Pruébala antes de migrar; si hace falta, cámbiala |
| **Broadcom NetXtreme-E** con controladores DKMS del fabricante | `bnxt_en` | Desaparece tras pasar a PVE 9 | Usa el controlador del núcleo, **no** los DKMS |
| **NVIDIA** Pascal (GTX 10), Maxwell, Volta | `nvidia` | **TrueNAS 25.10 y 27** solo traen el controlador abierto: hace falta **Turing (GTX 16/RTX 20) o más nueva** | Usa la gráfica integrada o una tarjeta más nueva |
| **Controladoras RAID** en general | — | ZFS, Ceph, TrueNAS y PBS con ZFS **no son compatibles** con RAID por hardware | HBA en modo IT (LSI 9211, 9300, 9400, 9500, Dell H200 flasheada) |
| **Discos SMR** (muchos HDD «NAS» baratos) | — | Escrituras muy lentas y riesgo durante la reconstrucción (*resilver*) de ZFS | Compra **CMR** (WD Red Plus/Pro, Ultrastar...) |
| **Pendrive o SATA DOM** como disco de arranque | — | Se gastan: TrueNAS escribe continuamente en el *boot-pool* | SSD (o dos en espejo) |
| **Servidores sin UEFI** (HP ProLiant G5–G7, Dell 11G) | — | Proxmox y PBS funcionan en modo BIOS, pero sin Secure Boot en el anfitrión; a menudo **sin VT-d** | Para aprender, valen; para producción, no. Las VM sí pueden tener UEFI y TPM virtuales |
| **BMC antiguas** (iLO 2, IPMI sin Redfish) | — | Consola Java que los navegadores actuales no abren; protocolos inseguros | Solo en una **red de gestión aislada** ([Firmware](../especialistas/firmware.md)) |

!!! tip "Fijar un núcleo que funciona (Proxmox VE y PBS)"
    Si un núcleo nuevo rompe una tarjeta, arranca el anterior desde el menú y déjalo fijado mientras esperas el
    parche. **Recuerda quitar la fijación**: un núcleo fijado no recibe correcciones de seguridad.

    ```bash
    proxmox-boot-tool kernel list                 # núcleos instalados
    proxmox-boot-tool kernel pin 6.17.13-12-pve   # ejemplo: fija el que funciona
    proxmox-boot-tool kernel unpin                # cuando salga el núcleo corregido
    ```

!!! tip "Cuelgues de red con `e1000e` o Realtek"
    En `/etc/network/interfaces`, en la interfaz física (no en el puente):

    ```text
    iface eno1 inet manual
        post-up /usr/sbin/ethtool --set-eee eno1 eee off || true
        post-up /usr/sbin/ethtool -K eno1 tso off gso off gro off || true
    ```

    Aplícalo con `ifreload -a` y mira `journalctl -k -g "Hardware Unit Hang"` los días siguientes.

## Comprueba un equipo antes de instalar nada

El script **solo lee**. Funciona en cualquier Linux: un Debian ya instalado, un USB *live* o el propio nodo
Proxmox o PBS. En un nodo Proxmox VE, revisa también las **VM Windows** (TPM, certificados de Secure Boot de
2023, agente, tipo de CPU y de máquina).

```bash
git clone https://github.com/diegogonzalez48/Al-Dia.git
sudo apt install -y pciutils dmidecode     # para que vea las tarjetas y el firmware
sudo bash Al-Dia/scripts/proxmox/comprueba-nodo.sh
```

??? note "Código completo: `scripts/proxmox/comprueba-nodo.sh`"
    ```bash
    --8<-- "scripts/proxmox/comprueba-nodo.sh"
    ```

## Autoevaluación

??? question "1. Un compañero quiere instalar Windows Server 2025 en un servidor con Opteron 6176. ¿Funcionará?"
    No. El Opteron 6100 (Magny-Cours) es **x86-64-v1**: no tiene SSE4.2, y Windows Server 2025 lo exige. Ni
    siquiera en una VM, porque la VM no puede tener instrucciones que la CPU física no tiene.

??? question "2. Una VM con Windows 11 deja de arrancar tras pasar a 24H2. En Proxmox tiene `cpu: kvm64`. ¿Por qué?"
    `kvm64` presenta una CPU **x86-64-v1**, sin SSE4.2 ni POPCNT. Desde la 24H2, Windows 11 las exige.
    Cambia el tipo a `x86-64-v2-AES` (o `host` si todos los nodos son iguales).

??? question "3. Tienes una PERC H330 en modo RAID y quieres usar ZFS. ¿Qué haces?"
    Pasarla a **modo HBA** (la H330 lo permite) para que ZFS vea cada disco directamente. Además, el
    controlador `megaraid_sas` ha dado problemas con los núcleos 6.17 y 7.0; en modo HBA ese riesgo desaparece.

??? question "4. ¿Por qué no puedes usar la GTX 1060 del taller para transcodificar en TrueNAS 27?"
    TrueNAS 25.10 y 27 solo traen el **controlador abierto** de NVIDIA, que funciona a partir de **Turing**
    (GTX 16, RTX 20). La GTX 1060 es Pascal.

??? question "5. Fijaste un núcleo hace tres meses por un problema de red. ¿Qué riesgo tienes ahora?"
    Que el nodo **no usa los núcleos nuevos** ni sus parches de seguridad. Prueba el núcleo actual y, si
    funciona, `proxmox-boot-tool kernel unpin`.

Fuentes: [requisitos de Proxmox VE](https://www.proxmox.com/en/products/proxmox-virtual-environment/requirements) ·
[requisitos de PBS](https://pbs.proxmox.com/docs/installation.html) ·
[guía de hardware de TrueNAS 27](https://www.truenas.com/docs/scale/27/gettingstarted/tnhardwareguide/) ·
[requisitos de Windows Server](https://learn.microsoft.com/windows-server/get-started/hardware-requirements) ·
foro de Proxmox (hilos de `megaraid_sas`, `e1000e`, `igc` y `netxen`, 2025–2026).
