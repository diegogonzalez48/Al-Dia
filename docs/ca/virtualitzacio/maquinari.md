# 🟡 Maquinari mínim i controladors antics

!!! abstract "En 1 minut"
    Abans d'instal·lar **Proxmox VE 9.3**, **Proxmox Backup Server 4.2** o **TrueNAS 27**, i abans de
    posar-hi **Windows 11 26H2** o **Windows Server 2025**, mira tres coses: que la CPU tingui
    **virtualització** i, com a mínim, el nivell **x86-64-v2** (SSE4.2 + POPCNT); que hi hagi **prou RAM**;
    i que els discos vagin per una **HBA** (no per RAID per maquinari). Els nuclis nous (7.0 a Proxmox, 6.18
    a TrueNAS) fallen sobretot amb **controladores RAID antigues**, **targetes de xarxa integrades d'Intel i
    Realtek** i **gràfiques NVIDIA velles**. L'script `comprueba-nodo.sh` ho revisa tot sense canviar res.

## Versions de referència (desembre del 2026)

| Producte | Versió | Base | Nucli |
| --- | --- | --- | --- |
| Proxmox VE | **9.3** (25/11/2026) | Debian 13.8 | 7.0 (7.3 opcional) |
| Proxmox Backup Server | **4.2** (29/4/2026) | Debian 13.4 | 7.0 |
| TrueNAS Community Edition | **27.0** (8/12/2026) | Debian | 6.18 LTS, OpenZFS 2.4 |
| Windows 11 | **26H2** (29/9/2026) | Mateixa branca que 24H2 i 25H2 | — |
| Windows Server | **2025** | — | — |

## Requisits mínims i recomanats

| | Proxmox VE 9.3 | Proxmox Backup Server 4.2 | TrueNAS 27 |
| --- | --- | --- | --- |
| **CPU** | x86-64 (o Arm64 Armv9-A) amb **Intel VT-x / AMD-V**; VT-d/AMD-Vi per passar PCIe | x86-64, mínim 2 nuclis; recomanat 4 o més | Qualsevol x86-64 d'Intel o AMD |
| **RAM mínima** | 1 GB (només per provar) | 2 GB (només per provar) | **8 GB** |
| **RAM recomanada** | 2 GB per al sistema + la de les VM; amb ZFS o Ceph, **~1 GB per TB** | 4 GB + **1 GB per TB** de dades | 8 GB fins a 8 discos + 1 GB per disc més; 16–32 GB per servir discos de VM per iSCSI |
| **Disc del sistema** | Qualsevol; recomanat SSD redundant | ≥ 32 GB, redundant | **SSD de ≥ 20 GB** (no un llapis USB) |
| **Discos de dades** | SSD; ZFS sense RAID per maquinari | **SSD d'empresa**; si són HDD, un *special device* ZFS en mirall | ≥ 2 discos iguals, **CMR** (no SMR), per HBA |
| **Xarxa** | 1 Gbit redundant; 10 Gbit per a Ceph o emmagatzematge compartit | Diversos Gbit redundants | Intel o Chelsio, les més ben suportades |
| **ECC** | Recomanable | Recomanable | Molt recomanable |

| | Windows 11 26H2 | Windows Server 2025 |
| --- | --- | --- |
| **CPU** | 64 bits, 2 nuclis a ≥ 1 GHz, **SSE4.2 i POPCNT** (des de la 24H2) | 1,4 GHz, 64 bits, **SSE4.2, POPCNT**, CMPXCHG16b, LAHF/SAHF, PrefetchW, NX/DEP i **SLAT** (EPT/NPT) |
| **RAM** | 4 GB | 512 MB (Core) · 2 GB (Experiència d'escriptori) |
| **Disc** | 64 GB | 32 GB |
| **Firmware** | **UEFI amb Secure Boot** | UEFI 2.3.1c amb Secure Boot (necessari per a algunes funcions) |
| **TPM** | **2.0, obligatori** | 2.0, per a BitLocker i *Secured-core* |

!!! warning "No hi ha Windows 11 de 32 bits"
    Quan diem «x86» parlem de **x86-64** (també dit x64 o amd64). Windows 11 i Windows Server 2025 només
    existeixen en **x64** i en **Arm64**. Proxmox VE en Arm és una altra instal·lació (amb Windows Arm64);
    aquest curs fa servir x64.

## El nivell de la CPU: x86-64-v1, v2, v3 i v4

Els sistemes nous exigeixen instruccions que les CPU antigues no tenen. És el primer que cal mirar en un
servidor reaprofitat:

| Nivell | Afegeix | Exemples de CPU | Què **no** hi arrenca |
| --- | --- | --- | --- |
| v1 | x86-64 bàsic | Core 2 antics, Opteron 6100 (Magny-Cours), Athlon 64 | Windows 11 24H2+/26H2, Windows Server 2025, AlmaLinux/RHEL 10 |
| **v2** | SSE4.2, POPCNT, SSSE3, CMPXCHG16b | Nehalem (2008) o posterior, Opteron 6200/6300 (Bulldozer/Piledriver) | RHEL 10 i la ISO normal d'AlmaLinux 10 (cal la variant `x86_64_v2`) |
| **v3** | AVX2, BMI1/2, FMA, MOVBE | Haswell (2013) o posterior, Ryzen/EPYC | — |
| v4 | AVX-512 | Xeon Scalable, Zen 4 | — |

!!! example "El SuperMicro de l'aula (Opteron 6200/6300)"
    És **x86-64-v2**: hi funcionen Proxmox VE 9.3, Windows Server 2025, Windows 11 26H2 i AlmaLinux 10.3
    amb la ISO `x86_64_v2`. **No** hi funciona RHEL 10 ni la ISO normal d'AlmaLinux 10 (v3). Si les CPU
    fossin Opteron 6100, serien v1 i no hi arrencaria ni Windows Server 2025.

A les VM, el **tipus de CPU** que tria Proxmox decideix què veu el convidat:

| Tipus de CPU a Proxmox | Nivell que veu la VM | Quan |
| --- | --- | --- |
| `kvm64`, `qemu64` | v1 | **Mai** per a Windows 11 24H2+ ni Server 2025: no arrenquen |
| **`x86-64-v2-AES`** | v2 + AES | **Per defecte** a les VM noves; migra entre nodes diferents |
| `x86-64-v3` | v3 | Tots els nodes del clúster amb AVX2 |
| `host` | Tot el que tingui el node | Més rendiment, però només si **tots els nodes són iguals** (si no, la migració en calent falla) |

## Problemes coneguts amb maquinari antic (2025–2026)

Els nuclis nous treuen suport, canvien controladors i destapen errors de firmware vell. Aquests són els casos
que més es repeteixen als fòrums de Proxmox i TrueNAS:

| Maquinari | Controlador | Què passa | Què fer |
| --- | --- | --- | --- |
| **RAID LSI/Broadcom MegaRAID**: Dell PERC H330/H730, SAS3008/3508 en mode RAID, Huawei, SuperMicro amb 9540 | `megaraid_sas` | Amb els nuclis 6.17 i 7.0, alguns fallen en arrencar («Could not get controller info») o el firmware es reinicia sota càrrega; un cas va corrompre les particions EFI en actualitzar | Passa la targeta a **mode HBA/IT** (`mpt3sas`). Si no pot ser, **fixa** l'últim nucli que funcioni i actualitza el firmware de la targeta |
| **Intel I217/I219/82579 integrada** (molts PC de sobretaula i NUC) | `e1000e` | «Detected Hardware Unit Hang»: la xarxa es penja, sobretot amb VLAN i molt trànsit. Proxmox va afegir un pedaç al nucli 7.0.14-28 | Actualitza el nucli; si torna a passar, desactiva **EEE** i els *offloads* TSO/GSO (vegeu sota) o posa una targeta PCIe |
| **Intel I225-V/I226-V** (2,5 Gbit) | `igc` | Ports que desapareixen després d'actualitzar de PVE 8 a 9; el pas de la targeta a una VM (p. ex. OPNsense) pot fallar amb el nucli 7.3 | Actualitza el firmware NVM de la placa; prova el nucli nou abans de deixar-lo per defecte |
| **Realtek** RTL8111/8125 | `r8169` | Talls sota càrrega en alguns models | Desactiva els *offloads* de checksum; en un servidor, millor Intel o Broadcom |
| **QLogic/NetXen** (HP NC375T) | `netxen_nic` | A PVE 9, el paquet `firmware-netxen` vol treure `pve-firmware` i el nucli | Prova-la abans de migrar; si cal, canvia-la |
| **Broadcom NetXtreme-E** amb controladors DKMS del fabricant | `bnxt_en` | Desapareix després de passar a PVE 9 | Fes servir el controlador del nucli, **no** els DKMS |
| **NVIDIA** Pascal (GTX 10), Maxwell, Volta | `nvidia` | **TrueNAS 25.10 i 27** només porten el controlador obert: cal **Turing (GTX 16/RTX 20) o més nova** | Fes servir la gràfica integrada o una targeta més nova |
| **Controladores RAID** en general | — | ZFS, Ceph, TrueNAS i PBS amb ZFS **no són compatibles** amb RAID per maquinari | HBA en mode IT (LSI 9211, 9300, 9400, 9500, Dell H200 flashejada) |
| **Discos SMR** (molts HDD «NAS» barats) | — | Escriptures molt lentes i risc durant la reconstrucció (*resilver*) de ZFS | Compra **CMR** (WD Red Plus/Pro, Ultrastar...) |
| **Llapis USB o SATA DOM** com a disc d'arrencada | — | Es gasten: TrueNAS escriu contínuament al *boot-pool* | SSD (o dos en mirall) |
| **Servidors sense UEFI** (HP ProLiant G5–G7, Dell 11G) | — | Proxmox i PBS funcionen en mode BIOS, però sense Secure Boot a l'amfitrió; sovint **sense VT-d** | Per aprendre, valen; per a producció, no. Les VM sí que poden tenir UEFI i TPM virtuals |
| **BMC antigues** (iLO 2, IPMI sense Redfish) | — | Consola Java que els navegadors actuals no obren; protocols insegurs | Només en una **xarxa de gestió aïllada** ([Firmware](../especialistes/firmware.md)) |

!!! tip "Fixar un nucli que funciona (Proxmox VE i PBS)"
    Si un nucli nou trenca una targeta, arrenca l'anterior des del menú i deixa'l fixat mentre esperes el
    pedaç. **Recorda treure la fixació**: un nucli fixat no rep correccions de seguretat.

    ```bash
    proxmox-boot-tool kernel list                 # nuclis instal·lats
    proxmox-boot-tool kernel pin 6.17.13-12-pve   # exemple: fixa el que funciona
    proxmox-boot-tool kernel unpin                # quan surti el nucli corregit
    ```

!!! tip "Penjades de la xarxa amb `e1000e` o Realtek"
    A `/etc/network/interfaces`, a la interfície física (no al pont):

    ```text
    iface eno1 inet manual
        post-up /usr/sbin/ethtool --set-eee eno1 eee off || true
        post-up /usr/sbin/ethtool -K eno1 tso off gso off gro off || true
    ```

    Aplica-ho amb `ifreload -a` i mira `journalctl -k -g "Hardware Unit Hang"` els dies següents.

## Comprova un equip abans d'instal·lar-hi res

L'script **només llegeix**. Funciona en qualsevol Linux: un Debian ja instal·lat, un USB *live* o el mateix
node Proxmox o PBS. En un node Proxmox VE, revisa també les **VM Windows** (TPM, certificats de Secure Boot del
2023, agent, tipus de CPU i de màquina).

```bash
git clone https://github.com/diegogonzalez48/Al-Dia.git
sudo apt install -y pciutils dmidecode     # perquè vegi les targetes i el firmware
sudo bash Al-Dia/scripts/proxmox/comprueba-nodo.sh
```

??? note "Codi complet: `scripts/proxmox/comprueba-nodo.sh`"
    ```bash
    --8<-- "scripts/proxmox/comprueba-nodo.sh"
    ```

## Autoavaluació

??? question "1. Un company vol instal·lar Windows Server 2025 en un servidor amb Opteron 6176. Funcionarà?"
    No. L'Opteron 6100 (Magny-Cours) és **x86-64-v1**: no té SSE4.2, i Windows Server 2025 l'exigeix. Ni
    tan sols en una VM, perquè la VM no pot tenir instruccions que la CPU física no té.

??? question "2. Una VM de Windows 11 deixa d'arrencar després de passar a 24H2. A Proxmox té `cpu: kvm64`. Per què?"
    `kvm64` presenta una CPU **x86-64-v1**, sense SSE4.2 ni POPCNT. Des de la 24H2, Windows 11 les exigeix.
    Canvia el tipus a `x86-64-v2-AES` (o `host` si tots els nodes són iguals).

??? question "3. Tens una PERC H330 en mode RAID i vols fer servir ZFS. Què fas?"
    Passar-la a **mode HBA** (la H330 ho permet) perquè ZFS vegi cada disc directament. A més, el
    controlador `megaraid_sas` ha donat problemes amb els nuclis 6.17 i 7.0; en mode HBA, aquest risc
    desapareix.

??? question "4. Per què no pots fer servir la GTX 1060 del taller per a la transcodificació a TrueNAS 27?"
    TrueNAS 25.10 i 27 només porten el **controlador obert** de NVIDIA, que funciona a partir de **Turing**
    (GTX 16, RTX 20). La GTX 1060 és Pascal.

??? question "5. Has fixat un nucli fa tres mesos per un problema de xarxa. Quin risc tens ara?"
    Que el node **no fa servir els nuclis nous**, ni els seus pedaços de seguretat. Prova el nucli actual i,
    si funciona, `proxmox-boot-tool kernel unpin`.

Fonts: [requisits de Proxmox VE](https://www.proxmox.com/en/products/proxmox-virtual-environment/requirements) ·
[requisits de PBS](https://pbs.proxmox.com/docs/installation.html) ·
[guia de maquinari de TrueNAS 27](https://www.truenas.com/docs/scale/27/gettingstarted/tnhardwareguide/) ·
[requisits de Windows Server](https://learn.microsoft.com/windows-server/get-started/hardware-requirements) ·
fòrum de Proxmox (fils de `megaraid_sas`, `e1000e`, `igc` i `netxen`, 2025–2026).
