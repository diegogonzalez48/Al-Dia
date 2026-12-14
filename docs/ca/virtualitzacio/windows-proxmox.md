# 🟡 Windows 11 26H2 i Windows Server 2025 a Proxmox

!!! abstract "En 1 minut"
    Windows no porta controladors per al maquinari virtual ràpid de Proxmox (**VirtIO**). Cal la ISO
    **`virtio-win`** muntada com a segon CD: durant la instal·lació, **«Carrega el controlador»** del disc
    (`vioscsi`) i, en acabar, **`virtio-win-guest-tools.exe`**, que instal·la la resta de controladors i
    l'**agent QEMU**. La VM necessita **UEFI (OVMF) amb Secure Boot**, **TPM 2.0**, una CPU com a mínim
    **`x86-64-v2-AES`** i, si és d'abans del 2026, els **certificats de Secure Boot del 2023**.

## Què et cal

| Fitxer | On | Nota |
| --- | --- | --- |
| ISO de **Windows 11** (x64) | [microsoft.com/software-download/windows11](https://www.microsoft.com/software-download/windows11) | La 26H2 arriba als equips amb 24H2/25H2 com a **paquet d'habilitació** (una actualització petita i un reinici) |
| ISO de **Windows Server 2025** | Centre d'avaluació de Microsoft (180 dies) o el teu VLSC/Azure Dev Tools | «Standard» o «Datacenter», amb o sense escriptori |
| ISO **virtio-win** | La que recomana la wiki de Proxmox *Windows VirtIO Drivers* | **0.1.302** recomanada des del 2/12/2026 (vegeu els avisos) |

Puja les ISO a *local → ISO Images → Upload* (o *Download from URL*) i comprova'n el SHA-256.

!!! warning "Versions de virtio-win amb problemes coneguts"
    | Versió | Problema | Què fer |
    | --- | --- | --- |
    | **0.1.302** (recomanada) | Les instantànies VSS que demanen programes de còpia **de dins de Windows** (p. ex. Veeam amb *application-aware*) reben un identificador buit i fallen. Les còpies de Proxmox/PBS amb l'agent **no** queden afectades | Si fas servir aquests programes, instal·la l'**agent QEMU de la ISO 0.1.271** |
    | 0.1.285 | Errors de lectura i lentitud en **Windows Server 2025** amb molta E/S (SQL Server) | Passa a la 0.1.302 |
    | 0.1.271 | El disc pot deixar de respondre si l'emmagatzematge va molt lent | Passa a la 0.1.302 |
    | 0.1.215–0.1.262 | Avisos «Reset to device» (esdeveniment 129) i E/S bloquejada | Passa a la 0.1.302 |

    Prova sempre una versió nova en una VM de proves abans de posar-la a les de producció.

## 1. Crear la VM

### Des del web

| Pestanya | Windows 11 26H2 | Windows Server 2025 |
| --- | --- | --- |
| **OS** | ISO de Windows · *Guest OS*: **Microsoft Windows 11/2022/2025** · ✔ *Add additional drive for VirtIO drivers* (tria `virtio-win.iso`) | Igual |
| **System** | Màquina **q35** · BIOS **OVMF (UEFI)** · *Add EFI Disk* amb **Pre-Enroll keys** · *Add TPM* **v2.0** · ✔ *Qemu Agent* · SCSI **VirtIO SCSI single** | Igual |
| **Disks** | SCSI · **64 GB** o més · ✔ *Discard* · ✔ *IO thread* · ✔ *SSD emulation* (si és SSD) | **48 GB** o més |
| **CPU** | 2 nuclis o més · tipus **`x86-64-v2-AES`** (o `host` si tots els nodes són iguals) | 2 nuclis o més |
| **Memory** | **4096 MB** o més | 2048 MB (Core) · **4096 MB** amb escriptori |
| **Network** | **VirtIO (paravirtualized)** · pont `vmbr0` · VLAN si cal | Igual (p. ex. VLAN 10 per a `dc01`) |

### Des de la línia d'ordres

L'script `crea-vm-windows.sh` fa el mateix amb `qm`. Per defecte **només mostra les ordres**; amb `--aplica`
les executa.

```bash
cd Al-Dia/scripts/proxmox
./crea-vm-windows.sh --tipo win11  --vmid 201 --nombre win11-01 --iso Win11_26H2_x64.iso
./crea-vm-windows.sh --tipo ws2025 --vmid 110 --nombre dc01 --vlan 10 --iso WS2025_eval.iso --aplica
```

??? note "Codi complet: `scripts/proxmox/crea-vm-windows.sh`"
    ```bash
    --8<-- "scripts/proxmox/crea-vm-windows.sh"
    ```

!!! info "Per què aquestes opcions"
    - **`--ostype win11`** és el tipus «Windows 11/2022/2025»: activa les optimitzacions de Hyper-V que
      Windows aprofita dins de KVM.
    - **`pre-enrolled-keys=1`**: el disc EFI neix amb les claus de Microsoft i, a Proxmox VE 9.1.5 o
      posterior, amb **tots els certificats del 2023** (la marca `ms-cert=2023k`).
    - **`--balloon 0`**: memòria fixa. El *ballooning* funciona amb Windows si hi ha el servei Balloon, però
      per a un controlador de domini o un servidor és més previsible amb memòria fixa.
    - **VirtIO SCSI single + `iothread=1`**: un fil d'E/S per disc, el que recomana Proxmox.

## 2. Instal·lar Windows amb els controladors VirtIO

1. Engega la VM i obre la **consola** (*Console → noVNC*). Prem una tecla per arrencar des del CD.
2. A **«On vols instal·lar Windows?»** no surt cap disc: és normal. Prem **«Carrega el controlador»**
   → **Navega** → CD de VirtIO → `vioscsi` →

    | Sistema | Carpeta |
    | --- | --- |
    | Windows 11 | `vioscsi\w11\amd64` |
    | Windows Server 2025 | `vioscsi\2k25\amd64` |

3. Torna a carregar un controlador, ara de **xarxa**: `NetKVM\w11\amd64` (o `NetKVM\2k25\amd64`). Així
   Windows ja té xarxa durant la configuració inicial.
4. Tria el disc i continua com sempre. A Windows Server, «Experiència d'escriptori» si vols entorn gràfic.

!!! tip "Windows 11 Pro sense compte Microsoft"
    Amb xarxa, Windows 11 Home i Pro demanen un compte Microsoft. En un laboratori, el més net és fer servir
    les edicions **Enterprise d'avaluació** o **Education**, o un **fitxer de resposta** (`autounattend.xml`)
    que creï un usuari local.

## 3. Després d'instal·lar

1. Al CD de VirtIO, executa **`virtio-win-guest-tools.exe`** com a administrador. Instal·la tots els
   controladors (Balloon, serie, RNG, pantalla...) i l'**agent QEMU**. Reinicia.
2. A Proxmox, el resum de la VM ha de mostrar les **IP** de Windows: vol dir que l'agent funciona.
3. **Treu les ISO** dels CD (*Hardware → CD/DVD → Do not use any media*). Una ISO muntada impedeix migrar la
   VM a un altre node si la ISO no hi és.
4. **Windows Update** fins que no en quedin. A Windows 11 24H2/25H2, la 26H2 arriba com a paquet d'habilitació.
5. Comprova-ho tot des de dins de Windows:

    ```powershell
    powershell -ExecutionPolicy Bypass -File .\Al-Dia\scripts\windows\Comprueba-VM-Proxmox.ps1
    ```

??? note "Codi complet: `scripts/windows/Comprueba-VM-Proxmox.ps1`"
    ```powershell
    --8<-- "scripts/windows/Comprueba-VM-Proxmox.ps1"
    ```

## 4. Certificats de Secure Boot del 2023 a les VM

Els certificats de Microsoft del 2011 van caducar el **juny i l'octubre del 2026**. Una VM creada abans
conserva les variables EFI antigues ([Firmware i Secure Boot](../especialistes/firmware.md)). Proxmox avisa en
engegar-la: *«EFI disk without 'ms-cert=2023k' option»*.

1. Si la VM fa servir **BitLocker**, primer **suspèn-lo** (`Suspend-BitLocker -MountPoint C: -RebootCount 2`):
   si no, en canviar les claus et demanarà la clau de recuperació.
2. **Apaga** la VM (apagada completa, no reinici).
3. Al node (Proxmox VE 9.1.5 o posterior, amb el paquet `python3-virt-firmware`):

    ```bash
    qm enroll-efi-keys 201
    qm config 201 | grep efidisk0      # ha de dir ms-cert=2023k
    ```

    També es pot fer des del web: *Hardware → EFI Disk → Disk Action → Enroll Updated Certificates*.

4. Engega la VM. A Windows, com a administrador, demana l'actualització i executa la tasca programada
   (potser cal fer-ho dues vegades, amb un reinici entre mig):

    ```powershell
    reg add HKLM\SYSTEM\CurrentControlSet\Control\SecureBoot /v AvailableUpdates /t REG_DWORD /d 0x5944 /f
    Start-ScheduledTask -TaskName "\Microsoft\Windows\PI\Secure-Boot-Update"
    # Quan acabi: UEFICA2023Status = Updated
    Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\Servicing | Select UEFICA2023Status
    ```

!!! note "Marques `ms-cert`"
    `2023k` = els tres certificats del 2023 (Microsoft UEFI CA, Windows UEFI CA i KEK). Les marques `2023`
    i `2023w` d'algunes versions de Proxmox volen dir que la inscripció pot ser **parcial**: torna a executar
    `qm enroll-efi-keys`.

## 5. Problemes freqüents

| Símptoma | Causa | Solució |
| --- | --- | --- |
| «Aquest PC no compleix els requisits de Windows 11» | Falta TPM, UEFI o Secure Boot | Afegeix *TPM State v2.0* i un *EFI Disk* amb *Pre-Enroll keys* (BIOS OVMF) |
| Pantalla negra o reinicis en arrencar Windows 11 24H2+ | CPU `kvm64`/`qemu64`, sense SSE4.2 ni POPCNT | Tipus de CPU `x86-64-v2-AES` |
| Windows Server 2025 o Windows 11 amb VBS es **congelen** de tant en tant (CPU `host`, Intel) | Error amb la màquina `11.0` / `11.0+pve1` | Amb la VM apagada, canvia la màquina a **`11.0+pve2`** (les VM noves ja la tenen) |
| L'instal·lador no troba cap disc | Falta el controlador VirtIO SCSI | «Carrega el controlador» → `vioscsi\...\amd64` |
| Proxmox no mostra la IP ni pot apagar la VM | Agent QEMU no instal·lat o opció no activada | `virtio-win-guest-tools.exe` + *Options → QEMU Guest Agent* activat |
| Veeam (o un altre programa de còpia dins de Windows) falla amb VSS | Agent de virtio-win 0.1.302 | Agent de la ISO 0.1.271 |
| Disc lent a Windows Server 2025 | virtio-win 0.1.285 | Actualitza a 0.1.302 |
| La VM no migra a un altre node | ISO muntada que no existeix a l'altre node, o CPU `host` | Treu les ISO; tipus de CPU comú |

## Autoavaluació

??? question "1. Per què cal la ISO `virtio-win` si Windows ja porta controladors de disc?"
    Windows porta controladors per a discos SATA/IDE emulats, que són lents. El disc **VirtIO SCSI** de
    Proxmox és paravirtualitzat i molt més ràpid, però Windows no en porta el controlador.

??? question "2. Una VM de Windows Server 2022 del 2024 dona l'avís «EFI disk without 'ms-cert=2023k'». Quins passos segueixes?"
    Suspendre BitLocker si n'hi ha, **apagar** la VM, `qm enroll-efi-keys ID`, engegar-la i executar la
    tasca **Secure-Boot-Update** de Windows fins que `UEFICA2023Status` sigui `Updated`.

??? question "3. Quina carpeta del CD de VirtIO tries per al disc de Windows Server 2025?"
    `vioscsi\2k25\amd64`.

??? question "4. Fas còpies amb Veeam dins de Windows i, després d'instal·lar virtio-win 0.1.302, fallen. Per què i què fas?"
    L'agent QEMU d'aquesta versió retorna un identificador d'instantània VSS buit. Desinstal·la l'agent i
    instal·la el de la ISO **0.1.271** (`guest-agent\qemu-ga-x86_64.msi`).

??? question "5. Què vol dir que la 26H2 sigui un «paquet d'habilitació»?"
    Que 24H2, 25H2 i 26H2 comparteixen el mateix codi i les mateixes actualitzacions; passar a 26H2 només
    activa funcions que ja hi eren i demana un reinici.

Fonts: [Windows VirtIO Drivers (wiki de Proxmox)](https://pve.proxmox.com/wiki/Windows_VirtIO_Drivers) ·
[Windows 11 26H2](https://support.microsoft.com/help/5130367) ·
[requisits de Windows Server](https://learn.microsoft.com/windows-server/get-started/hardware-requirements) ·
fil del fòrum de Proxmox *Secure Boot – Microsoft UEFI CA 2023 Certificate Not Included in EFI Disk*.
