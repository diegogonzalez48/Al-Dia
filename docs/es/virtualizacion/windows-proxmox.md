# 🟡 Windows 11 26H2 y Windows Server 2025 en Proxmox

!!! abstract "En 1 minuto"
    Windows no trae controladores para el hardware virtual rápido de Proxmox (**VirtIO**). Hace falta la ISO
    **`virtio-win`** montada como segundo CD: durante la instalación, **«Cargar controlador»** del disco
    (`vioscsi`) y, al terminar, **`virtio-win-guest-tools.exe`**, que instala el resto de controladores y el
    **agente QEMU**. La VM necesita **UEFI (OVMF) con Secure Boot**, **TPM 2.0**, una CPU como mínimo
    **`x86-64-v2-AES`** y, si es anterior a 2026, los **certificados de Secure Boot de 2023**.

## Qué necesitas

| Fichero | Dónde | Nota |
| --- | --- | --- |
| ISO de **Windows 11** (x64) | [microsoft.com/software-download/windows11](https://www.microsoft.com/software-download/windows11) | La 26H2 llega a los equipos con 24H2/25H2 como **paquete de habilitación** (una actualización pequeña y un reinicio) |
| ISO de **Windows Server 2025** | Centro de evaluación de Microsoft (180 días) o tu VLSC/Azure Dev Tools | «Standard» o «Datacenter», con o sin escritorio |
| ISO **virtio-win** | La que recomienda la wiki de Proxmox *Windows VirtIO Drivers* | **0.1.302** recomendada desde el 2/12/2026 (ver avisos) |

Sube las ISO en *local → ISO Images → Upload* (o *Download from URL*) y comprueba su SHA-256.

!!! warning "Versiones de virtio-win con problemas conocidos"
    | Versión | Problema | Qué hacer |
    | --- | --- | --- |
    | **0.1.302** (recomendada) | Las instantáneas VSS que piden los programas de copia **de dentro de Windows** (p. ej. Veeam con *application-aware*) reciben un identificador vacío y fallan. Las copias de Proxmox/PBS con el agente **no** se ven afectadas | Si usas esos programas, instala el **agente QEMU de la ISO 0.1.271** |
    | 0.1.285 | Errores de lectura y lentitud en **Windows Server 2025** con mucha E/S (SQL Server) | Pasa a la 0.1.302 |
    | 0.1.271 | El disco puede dejar de responder si el almacenamiento va muy lento | Pasa a la 0.1.302 |
    | 0.1.215–0.1.262 | Avisos «Reset to device» (evento 129) y E/S bloqueada | Pasa a la 0.1.302 |

    Prueba siempre una versión nueva en una VM de pruebas antes de ponerla en las de producción.

## 1. Crear la VM

### Desde la web

| Pestaña | Windows 11 26H2 | Windows Server 2025 |
| --- | --- | --- |
| **OS** | ISO de Windows · *Guest OS*: **Microsoft Windows 11/2022/2025** · ✔ *Add additional drive for VirtIO drivers* (elige `virtio-win.iso`) | Igual |
| **System** | Máquina **q35** · BIOS **OVMF (UEFI)** · *Add EFI Disk* con **Pre-Enroll keys** · *Add TPM* **v2.0** · ✔ *Qemu Agent* · SCSI **VirtIO SCSI single** | Igual |
| **Disks** | SCSI · **64 GB** o más · ✔ *Discard* · ✔ *IO thread* · ✔ *SSD emulation* (si es SSD) | **48 GB** o más |
| **CPU** | 2 núcleos o más · tipo **`x86-64-v2-AES`** (o `host` si todos los nodos son iguales) | 2 núcleos o más |
| **Memory** | **4096 MB** o más | 2048 MB (Core) · **4096 MB** con escritorio |
| **Network** | **VirtIO (paravirtualized)** · puente `vmbr0` · VLAN si hace falta | Igual (p. ej. VLAN 10 para `dc01`) |

### Desde la línea de órdenes

El script `crea-vm-windows.sh` hace lo mismo con `qm`. Por defecto **solo muestra las órdenes**; con
`--aplica` las ejecuta.

```bash
cd Al-Dia/scripts/proxmox
./crea-vm-windows.sh --tipo win11  --vmid 201 --nombre win11-01 --iso Win11_26H2_x64.iso
./crea-vm-windows.sh --tipo ws2025 --vmid 110 --nombre dc01 --vlan 10 --iso WS2025_eval.iso --aplica
```

??? note "Código completo: `scripts/proxmox/crea-vm-windows.sh`"
    ```bash
    --8<-- "scripts/proxmox/crea-vm-windows.sh"
    ```

!!! info "Por qué estas opciones"
    - **`--ostype win11`** es el tipo «Windows 11/2022/2025»: activa las optimizaciones de Hyper-V que Windows
      aprovecha dentro de KVM.
    - **`pre-enrolled-keys=1`**: el disco EFI nace con las claves de Microsoft y, en Proxmox VE 9.1.5 o
      posterior, con **todos los certificados de 2023** (la marca `ms-cert=2023k`).
    - **`--balloon 0`**: memoria fija. El *ballooning* funciona con Windows si está el servicio Balloon, pero
      para un controlador de dominio o un servidor es más previsible con memoria fija.
    - **VirtIO SCSI single + `iothread=1`**: un hilo de E/S por disco, lo que recomienda Proxmox.

## 2. Instalar Windows con los controladores VirtIO

1. Arranca la VM y abre la **consola** (*Console → noVNC*). Pulsa una tecla para arrancar desde el CD.
2. En **«¿Dónde quieres instalar Windows?»** no aparece ningún disco: es normal. Pulsa **«Cargar
   controlador»** → **Examinar** → CD de VirtIO → `vioscsi` →

    | Sistema | Carpeta |
    | --- | --- |
    | Windows 11 | `vioscsi\w11\amd64` |
    | Windows Server 2025 | `vioscsi\2k25\amd64` |

3. Vuelve a cargar un controlador, ahora de **red**: `NetKVM\w11\amd64` (o `NetKVM\2k25\amd64`). Así Windows
   ya tiene red durante la configuración inicial.
4. Elige el disco y sigue como siempre. En Windows Server, «Experiencia de escritorio» si quieres entorno gráfico.

!!! tip "Windows 11 Pro sin cuenta Microsoft"
    Con red, Windows 11 Home y Pro piden una cuenta Microsoft. En un laboratorio, lo más limpio es usar las
    ediciones **Enterprise de evaluación** o **Education**, o un **fichero de respuesta** (`autounattend.xml`)
    que cree un usuario local.

## 3. Después de instalar

1. En el CD de VirtIO, ejecuta **`virtio-win-guest-tools.exe`** como administrador. Instala todos los
   controladores (Balloon, serie, RNG, pantalla...) y el **agente QEMU**. Reinicia.
2. En Proxmox, el resumen de la VM debe mostrar las **IP** de Windows: significa que el agente funciona.
3. **Quita las ISO** de los CD (*Hardware → CD/DVD → Do not use any media*). Una ISO montada impide migrar la VM
   a otro nodo si la ISO no está en él.
4. **Windows Update** hasta que no queden. En Windows 11 24H2/25H2, la 26H2 llega como paquete de habilitación.
5. Compruébalo todo desde dentro de Windows:

    ```powershell
    powershell -ExecutionPolicy Bypass -File .\Al-Dia\scripts\windows\Comprueba-VM-Proxmox.ps1
    ```

??? note "Código completo: `scripts/windows/Comprueba-VM-Proxmox.ps1`"
    ```powershell
    --8<-- "scripts/windows/Comprueba-VM-Proxmox.ps1"
    ```

## 4. Certificados de Secure Boot de 2023 en las VM

Los certificados de Microsoft de 2011 caducaron en **junio y octubre de 2026**. Una VM creada antes conserva
las variables EFI antiguas ([Firmware y Secure Boot](../especialistas/firmware.md)). Proxmox avisa al
arrancarla: *«EFI disk without 'ms-cert=2023k' option»*.

1. Si la VM usa **BitLocker**, primero **suspéndelo** (`Suspend-BitLocker -MountPoint C: -RebootCount 2`): si
   no, al cambiar las claves te pedirá la clave de recuperación.
2. **Apaga** la VM (apagado completo, no reinicio).
3. En el nodo (Proxmox VE 9.1.5 o posterior, con el paquete `python3-virt-firmware`):

    ```bash
    qm enroll-efi-keys 201
    qm config 201 | grep efidisk0      # debe decir ms-cert=2023k
    ```

    También desde la web: *Hardware → EFI Disk → Disk Action → Enroll Updated Certificates*.

4. Arranca la VM. En Windows, como administrador, pide la actualización y ejecuta la tarea programada (puede
   que haya que hacerlo dos veces, con un reinicio en medio):

    ```powershell
    reg add HKLM\SYSTEM\CurrentControlSet\Control\SecureBoot /v AvailableUpdates /t REG_DWORD /d 0x5944 /f
    Start-ScheduledTask -TaskName "\Microsoft\Windows\PI\Secure-Boot-Update"
    # Cuando termine: UEFICA2023Status = Updated
    Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\Servicing | Select UEFICA2023Status
    ```

!!! note "Marcas `ms-cert`"
    `2023k` = los tres certificados de 2023 (Microsoft UEFI CA, Windows UEFI CA y KEK). Las marcas `2023` y
    `2023w` de algunas versiones de Proxmox indican que la inscripción puede ser **parcial**: vuelve a
    ejecutar `qm enroll-efi-keys`.

## 5. Problemas frecuentes

| Síntoma | Causa | Solución |
| --- | --- | --- |
| «Este PC no cumple los requisitos de Windows 11» | Falta TPM, UEFI o Secure Boot | Añade *TPM State v2.0* y un *EFI Disk* con *Pre-Enroll keys* (BIOS OVMF) |
| Pantalla negra o reinicios al arrancar Windows 11 24H2+ | CPU `kvm64`/`qemu64`, sin SSE4.2 ni POPCNT | Tipo de CPU `x86-64-v2-AES` |
| Windows Server 2025 o Windows 11 con VBS se **congelan** de vez en cuando (CPU `host`, Intel) | Fallo con la máquina `11.0` / `11.0+pve1` | Con la VM apagada, cambia la máquina a **`11.0+pve2`** (las VM nuevas ya la tienen) |
| El instalador no encuentra ningún disco | Falta el controlador VirtIO SCSI | «Cargar controlador» → `vioscsi\...\amd64` |
| Proxmox no muestra la IP ni puede apagar la VM | Agente QEMU sin instalar u opción sin activar | `virtio-win-guest-tools.exe` + *Options → QEMU Guest Agent* activado |
| Veeam (u otro programa de copia dentro de Windows) falla con VSS | Agente de virtio-win 0.1.302 | Agente de la ISO 0.1.271 |
| Disco lento en Windows Server 2025 | virtio-win 0.1.285 | Actualiza a 0.1.302 |
| La VM no migra a otro nodo | ISO montada que no existe en el otro nodo, o CPU `host` | Quita las ISO; tipo de CPU común |

## Autoevaluación

??? question "1. ¿Por qué hace falta la ISO `virtio-win` si Windows ya trae controladores de disco?"
    Windows trae controladores para discos SATA/IDE emulados, que son lentos. El disco **VirtIO SCSI** de
    Proxmox es paravirtualizado y mucho más rápido, pero Windows no trae su controlador.

??? question "2. Una VM con Windows Server 2022 de 2024 muestra el aviso «EFI disk without 'ms-cert=2023k'». ¿Qué pasos sigues?"
    Suspender BitLocker si lo hay, **apagar** la VM, `qm enroll-efi-keys ID`, arrancarla y ejecutar la tarea
    **Secure-Boot-Update** de Windows hasta que `UEFICA2023Status` sea `Updated`.

??? question "3. ¿Qué carpeta del CD de VirtIO eliges para el disco de Windows Server 2025?"
    `vioscsi\2k25\amd64`.

??? question "4. Haces copias con Veeam dentro de Windows y, tras instalar virtio-win 0.1.302, fallan. ¿Por qué y qué haces?"
    El agente QEMU de esa versión devuelve un identificador de instantánea VSS vacío. Desinstala el agente e
    instala el de la ISO **0.1.271** (`guest-agent\qemu-ga-x86_64.msi`).

??? question "5. ¿Qué significa que la 26H2 sea un «paquete de habilitación»?"
    Que 24H2, 25H2 y 26H2 comparten el mismo código y las mismas actualizaciones; pasar a 26H2 solo activa
    funciones que ya estaban y pide un reinicio.

Fuentes: [Windows VirtIO Drivers (wiki de Proxmox)](https://pve.proxmox.com/wiki/Windows_VirtIO_Drivers) ·
[Windows 11 26H2](https://support.microsoft.com/help/5130367) ·
[requisitos de Windows Server](https://learn.microsoft.com/windows-server/get-started/hardware-requirements) ·
hilo del foro de Proxmox *Secure Boot – Microsoft UEFI CA 2023 Certificate Not Included in EFI Disk*.
