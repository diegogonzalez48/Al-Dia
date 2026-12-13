# 🟡 Windows 11 y Windows Server

!!! abstract "En 1 minuto"
    Windows Update cubre el sistema, Defender, controladores y (si lo activas) Office. **No** cubre la
    mayoría de programas de terceros (para eso está `winget`) ni las apps de la **Microsoft Store**, que se
    actualizan desde la propia Store o con su orden `store`.
    Revisa la versión (24H2 Home/Pro ya está muerta), los reinicios pendientes y los certificados de
    Secure Boot de 2023.

## Las capas de Windows

| Capa | Canal | Orden |
| --- | --- | --- |
| Sistema (acumulativa mensual, el **segundo martes**: *Patch Tuesday*) | Windows Update | Configuración o `UsoClient` (no documentado) |
| Versión anual (25H2 → 26H2) | Windows Update, **paquete de habilitación** (un reinicio) | Configuración → Windows Update |
| Defender: firmas, motor y plataforma | Windows Update / Defender | `Update-MpSignature` |
| Controladores y firmware | Windows Update (opcionales) o herramienta del fabricante | Configuración → Opciones avanzadas → Actualizaciones opcionales |
| Office (Microsoft 365 Apps) | Click-to-Run, por su cuenta | Archivo → Cuenta → Opciones de actualización |
| **Microsoft Store y sus apps** (Fotos, Calculadora, Bloc de notas, Terminal, **App Installer = winget**...) | Microsoft Store | Store → Biblioteca → **Obtener actualizaciones** · `store updates` (Store CLI, 2026) · winget **no** actualiza la mayoría de apps instaladas desde la Store |
| Programas de terceros | **winget** (o Chocolatey/Scoop) | `winget upgrade --all` |
| WSL (núcleo de Linux) | Microsoft Store / `wsl` | `wsl --update` **solo si WSL ya está instalado** (en un equipo sin WSL, lo instala y activa la Plataforma de máquina virtual); dentro, `apt`/`dnf` |
| Módulos de PowerShell | PowerShell Gallery | `Update-Module` (o `Update-PSResource` en PowerShell 7.4+) |
| Edge, WebView2, .NET, Visual C++ | Windows Update / winget | `winget upgrade --all` |

## Microsoft Store y sus apps

Las apps de la Store (incluida la propia Store y **App Installer, que es el que trae winget**) se actualizan
solas si está activado **Store → tu perfil → Configuración → Actualizaciones de aplicaciones**. Si no, o
para forzarlo:

```powershell
start ms-windows-store://downloadsandupdates   # abre «Descargas y actualizaciones»: pulsa «Obtener actualizaciones»
store                                          # Store CLI (Windows 11, 2026): muestra las órdenes
store updates                                  # busca e instala actualizaciones de las apps de la Store
```

!!! info "Para scripts y equipos gestionados (administrador)"
    Este método de gestión (MDM) pide a la Store que busque e instale actualizaciones sin abrirla. Solo
    funciona si las actualizaciones automáticas de la Store están activadas:
    ```powershell
    Get-CimInstance -Namespace 'root\cimv2\mdm\dmmap' -ClassName 'MDM_EnterpriseModernAppManagement_AppManagement01' |
        Invoke-CimMethod -MethodName UpdateScanMethod
    ```

!!! warning "Si la Store no se actualiza, winget tampoco"
    winget viene dentro de *App Installer*, que es una app de la Store. Con las actualizaciones de la Store
    desactivadas, winget se queda viejo (y con él, sus correcciones de seguridad).

## Windows Server: lo que cambia

| | Windows 11 | Windows Server 2016 · 2019 · 2022 | Windows Server 2025 |
| --- | --- | --- | --- |
| Microsoft Store | Sí | **No** | **No** |
| winget | Sí (App Installer) | **No** (solo experimental, sin soporte; nunca en Server Core) | Sí, con escritorio; llega por Windows Update |
| Windows Update | Configuración | Configuración o `sconfig` → 6 | Configuración o `sconfig` → 6; **hotpatch** con Azure Arc |
| Firmware y controladores | Windows Update o fabricante | **Herramienta del fabricante**: HPE SPP/SUM, Dell DSU/OpenManage, Lenovo XClarity | Ídem |
| Fin de soporte | Según versión | **2016: 12/1/2027** · 2019: 9/1/2029 · 2022: 14/10/2031 | 14/11/2034 |

- En servidores, **siempre en ventana de mantenimiento** y con instantánea o copia previa; en clústeres, un nodo cada vez.
- Si ves «La organización administra algunos valores de configuración», hay **WSUS o GPO**: mira
  `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate` (`WUServer`) antes de forzar nada.
- La gestión fuera de banda (**iLO, iDRAC, XCC, IPMI**) también tiene firmware y suele ser lo más
  expuesto: red de gestión aislada y firmware al día. Los iLO 4 (ProLiant Gen8/Gen9) son de una generación
  que HPE ya no mantiene: no los expongas nunca a la red de usuarios ni a Internet.

## winget, a fondo

`winget` viene con *App Installer* (desde la 1.28, la versión de winget y la de App Installer coinciden).

```powershell
winget upgrade                                 # qué hay pendiente
winget upgrade --all --include-unknown         # todo, también lo que winget no sabe qué versión tiene
winget upgrade --id Mozilla.Firefox --exact    # uno concreto
winget pin add --id Oracle.JavaRuntimeEnvironment   # no tocar este (hace falta una versión concreta)
winget pin list
winget export -o apps.json ; winget import -i apps.json   # inventario y reinstalación
winget source update                           # si dice que falla la fuente
```

!!! warning "Lo que winget no hace"
    - Apps que se instalaron **solo para el usuario** se actualizan desde la sesión de ese usuario.
    - Si el programa tiene un actualizador propio activo, a veces winget y él compiten: deja uno.
    - `--include-unknown` puede **reinstalar** versiones iguales: pruébalo primero sin la opción.

## Windows Update desde la terminal

```powershell
# Solo leer (sin módulos externos): qué falta
$s = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher()
$s.Search("IsInstalled=0 and IsHidden=0").Updates | Select-Object Title

# Con el módulo de la comunidad PSWindowsUpdate (PowerShell Gallery), como administrador
Install-Module PSWindowsUpdate -Scope AllUsers        # la primera vez
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force   # solo esta ventana
Get-WindowsUpdate -MicrosoftUpdate                     # qué falta (incluye Office y otros productos)
Install-WindowsUpdate -MicrosoftUpdate -NotCategory 'Drivers' -AcceptAll -IgnoreReboot
# -NotCategory 'Drivers': controladores y firmware, aparte y con los avisos de firmware
# -IgnoreReboot: no reinicia solo; reinicia tú cuando hayas guardado el trabajo

# En Server Core: sconfig → opción 6 (Instalar actualizaciones)
```

## Lo difícil o poco conocido

- **Reinicio pendiente**: mientras no reinicias, el parche no protege. El [script de inventario](../laboratorios/lab3-windows.md)
  mira las claves `RebootPending` y `RebootRequired`.
- **Secure Boot 2023**: los certificados de 2011 caducaron (KEK y CA UEFI en junio de 2026, el de
  Windows en octubre). Compruébalo (consola de administrador):

    ```powershell
    [Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI db).Bytes) -match 'Windows UEFI CA 2023'
    [Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI KEK).Bytes) -match 'KEK 2K CA 2023'
    ```

    Si sale `False`, mira [Firmware y Secure Boot](../especialistas/firmware.md).
- **Hotpatch**: parches de seguridad sin reiniciar en Windows 11 Enterprise (con Autopatch, activado
  por defecto desde mayo de 2026) y Windows Server 2025 con Azure Arc. Sigue habiendo un reinicio
  trimestral de «línea base».
- **WSUS está en desuso** (anunciado en septiembre de 2024): sigue funcionando en Server 2025, pero
  Microsoft empuja a Intune/Autopatch para clientes y Azure Update Manager para servidores.
- **Server 2019/2022 → 2025** ya puede hacerse desde Windows Update (opción desde mayo de 2026).
- **Herramientas del fabricante** para BIOS y controladores: Dell Command | Update (`dcu-cli /applyUpdates`),
  Lenovo System Update / Thin Installer, HP Image Assistant. Muchas BIOS llegan también por
  *Actualizaciones opcionales*.
- **Office**: si `UpdatesEnabled=False` en `HKLM\SOFTWARE\Microsoft\Office\ClickToRun\Configuration`,
  Office no se actualiza nunca.
- **Windows 10**: solo recibe parches con **ESU** (particulares hasta el 12/10/2027; en el EEE requiere
  iniciar sesión con cuenta Microsoft).

## Directivas (empresa o aula)

| Qué | Dónde |
| --- | --- |
| Aplazar calidad/característica, días límite, horas activas | GPO *Windows Update → Administrar las actualizaciones ofrecidas desde Windows Update* o Intune |
| Excluir controladores | `ExcludeWUDriversInQualityUpdate` (entonces tú te encargas de ellos) |
| Servidor WSUS | `WUServer` / `WUStatusServer` |
| Fijar versión de destino | `TargetReleaseVersionInfo` = `25H2` (no te quedes en una muerta) |

## Autoevaluación

??? question "1. ¿Con `winget upgrade --all` quedan al día las apps de la Microsoft Store?"
    No del todo: winget actualiza los programas de terceros, pero la mayoría de apps instaladas desde la
    Store se actualizan desde la Store («Obtener actualizaciones») o con `store updates`.

??? question "2. ¿Cómo sabes si un Windows tiene el certificado *Windows UEFI CA 2023*?"
    Con `Get-SecureBootUEFI db` en una consola de administrador, buscando el texto del certificado.

??? question "3. ¿Por qué es mala idea fijar `TargetReleaseVersionInfo` en 24H2 en un equipo Pro?"
    Porque 24H2 Home/Pro no tiene soporte desde el 13/10/2026: el equipo dejaría de recibir parches.
