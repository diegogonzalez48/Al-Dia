# Chuleta de órdenes

## «Actualízalo todo» por plataforma

!!! warning "Las líneas de `fwupdmgr update` tocan el firmware"
    Portátil enchufado, clave de recuperación de BitLocker/LUKS a mano y nada de apagar a mitad.
    Si no es el momento, sáltate esa línea. Ver [Firmware y Secure Boot](../especialistas/firmware.md).

=== "Ubuntu / Debian"
    ```bash
    sudo apt update && sudo apt full-upgrade -y
    # Cada herramienta solo si está instalada («command -v»): si no, Ubuntu sugiere instalarla
    command -v snap    >/dev/null && sudo snap refresh
    command -v flatpak >/dev/null && flatpak update -y && flatpak update --user -y
    # Firmware: enchufado y con la clave de recuperación a mano (ver aviso de arriba)
    command -v fwupdmgr >/dev/null && { fwupdmgr refresh; fwupdmgr update; }
    command -v pipx    >/dev/null && pipx upgrade-all
    command -v uv      >/dev/null && uv tool upgrade --all
    command -v rustup  >/dev/null && rustup update
    [ -f /var/run/reboot-required ] && echo "⚠️  Hay que reiniciar: guarda el trabajo y ejecuta «sudo reboot»"
    ```
=== "AlmaLinux / RHEL"
    ```bash
    sudo dnf upgrade --refresh -y
    command -v flatpak >/dev/null && flatpak update -y
    # Firmware: enchufado y con la clave de recuperación a mano (ver aviso de arriba)
    command -v fwupdmgr >/dev/null && { fwupdmgr refresh; fwupdmgr update; }
    dnf needs-restarting -r >/dev/null || echo "⚠️  Hay que reiniciar: guarda el trabajo y ejecuta «sudo reboot»"
    ```
=== "Windows"
    ```powershell
    # Consola de PowerShell como ADMINISTRADOR. Guarda tu trabajo antes.
    # 1. Windows Update: abre Configuración y empieza a buscar (sin módulos de terceros)
    Start-Process 'ms-settings:windowsupdate-action'
    # 2. Firmas de Defender
    Update-MpSignature
    # 3a. Microsoft Store y sus apps (incluido App Installer, que es el que trae winget)
    start ms-windows-store://downloadsandupdates   # pulsa «Obtener actualizaciones»
    #     o, en Windows 11 con la Store CLI:  store updates
    # 3b. Programas de terceros con winget
    #    Si un paquete se queda colgado (p. ej. Windows ADK): Ctrl+C y «winget pin add --id <Id>»
    winget upgrade --all --accept-package-agreements --accept-source-agreements
    # 4. WSL, SOLO si ya está instalado: «wsl --update» a secas lo INSTALA en un equipo sin WSL
    if (Test-Path "$env:ProgramFiles\WSL\wsl.exe") { wsl --update }
    # 5. Módulos de la PowerShell Gallery, SOLO si has instalado alguno con Install-Module
    #    (si no, Windows PowerShell 5.1 pregunta por el «proveedor de NuGet» sin necesidad)
    $galeria = Get-ChildItem "$env:ProgramFiles\WindowsPowerShell\Modules", "$([Environment]::GetFolderPath('MyDocuments'))\WindowsPowerShell\Modules" -Recurse -Filter PSGetModuleInfo.xml -ErrorAction SilentlyContinue
    if ($galeria) { Update-Module }
    # 6. Reinicia cuando te vaya bien
    Restart-Computer -Confirm
    ```
=== "Windows Server"
    ```powershell
    # Consola como ADMINISTRADOR y en VENTANA DE MANTENIMIENTO: actualizar reinicia servicios.
    # 0. Qué versión es (Server 2016 muere el 12/1/2027) y si hay WSUS/GPO mandando
    (Get-CimInstance Win32_OperatingSystem).Caption
    Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' -ErrorAction SilentlyContinue | Select-Object WUServer, TargetReleaseVersionInfo
    # 1. Windows Update: Configuración (con escritorio), «sconfig» → opción 6 (Server Core)
    #    o desde la terminal: pestaña «Windows Update en terminal», que en servidores es lo más práctico
    Start-Process 'ms-settings:windowsupdate-action'
    # 2. Firmas de Defender
    Update-MpSignature
    # 3. Programas: winget solo viene en Server 2025 con escritorio (en 2016–2022 no está soportado).
    #    En Windows Server NO hay Microsoft Store.
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        winget upgrade --all --accept-package-agreements --accept-source-agreements
    } else { 'winget no está: actualiza cada programa desde su web o con la herramienta del fabricante' }
    # 4. Firmware y controladores del servidor: herramienta del fabricante (HPE SPP/SUM, Dell DSU,
    #    Lenovo XClarity), con el iLO/iDRAC/XCC en una red de gestión aislada. Ver «Firmware».
    # 5. Reinicio controlado
    Restart-Computer -Confirm
    ```
=== "Windows Update en terminal (11 y Server)"
    Con **PSWindowsUpdate**, un módulo de la comunidad (no de Microsoft) de la PowerShell Gallery. Funciona
    igual en **Windows 11 y en Windows Server 2016–2025**, también en Server Core. Si hay **WSUS**, instala lo
    que el WSUS haya aprobado; `-MicrosoftUpdate` va directo a Microsoft y puede saltarse esa aprobación:
    en un servidor gestionado, quítalo.
    Consola de **administrador**; el bloque instala el módulo solo si falta.
    ```powershell
    if (-not (Get-Module -ListAvailable PSWindowsUpdate)) {
        Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force | Out-Null
        Install-Module PSWindowsUpdate -Scope AllUsers -Force
    }
    # Permitir scripts SOLO en esta ventana (Windows los bloquea por defecto)
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force
    Import-Module PSWindowsUpdate
    Get-WindowsUpdate -MicrosoftUpdate                       # qué falta
    # Sin controladores ni firmware y sin reiniciar solo:
    Install-WindowsUpdate -MicrosoftUpdate -NotCategory 'Drivers' -AcceptAll -IgnoreReboot
    ```
=== "macOS"
    ```bash
    sudo softwareupdate --install --all --restart
    mas upgrade
    brew update && brew upgrade && brew upgrade --cask --greedy
    "/Library/Application Support/Microsoft/MAU2.0/Microsoft AutoUpdate.app/Contents/MacOS/msupdate" --install
    ```
=== "Android por ADB"
    ```bash
    adb shell getprop ro.build.version.security_patch
    adb shell getprop ro.vendor.build.security_patch
    adb shell dumpsys package com.google.android.modulemetadata | grep versionName
    ```

!!! danger "Limpieza: bajo tu responsabilidad"
    Estas órdenes **no son de seguridad**: un paquete instalado que no usas sigue recibiendo actualizaciones.
    Sirven para recuperar espacio (sobre todo en `/boot`), pero **pueden romper webs o aplicaciones propias**:
    el gestor de paquetes solo sabe qué piden *otros paquetes*, no qué usa tu código (p. ej. quita `php-mysql`
    al desinstalar phpMyAdmin). **Mira siempre antes la lista** (primera línea de cada bloque) y marca como tuyo
    lo que necesites. Nunca `--purge` sin revisar: borra también la configuración de `/etc`.

    === "Ubuntu / Debian"
        ```bash
        apt-get -s autoremove | grep '^Remv' || echo "Nada que limpiar"   # 1. qué quitaría
        sudo apt-mark manual <paquete>                                    # 2. lo que sea tuyo, márcalo
        sudo apt autoremove                                               # 3. limpiar (sin --purge)
        ```
    === "AlmaLinux / RHEL"
        ```bash
        sudo dnf autoremove --assumeno        # 1. qué quitaría (responde «N»)
        sudo dnf mark user <paquete>          # 2. lo que sea tuyo, márcalo
        sudo dnf autoremove                   # 3. limpiar
        ```
    === "Flatpak"
        ```bash
        flatpak uninstall --unused            # runtimes que ninguna app Flatpak usa (no toca el sistema)
        ```
    === "macOS (Homebrew)"
        ```bash
        brew cleanup -n                       # qué borraría
        brew cleanup && brew autoremove       # versiones viejas y dependencias huérfanas
        ```
    === "Docker"
        ```bash
        docker image prune                    # solo imágenes sin etiqueta («dangling»)
        # docker system prune -a  → borra TODO lo que no esté en marcha: imágenes, redes y caché
        ```

## Solo mirar (sin cambiar nada)

| Qué | Orden |
| --- | --- |
| Pendientes apt / dnf | `apt list --upgradable` · `dnf check-update` |
| Solo seguridad | `apt list --upgradable \| grep security` · `dnf updateinfo list --security` |
| ¿Reiniciar? | `cat /var/run/reboot-required` · `dnf needs-restarting -r` |
| Snap / Flatpak | `snap refresh --list` · `flatpak remote-ls --updates` |
| Firmware | `fwupdmgr get-updates` · `fwupdmgr get-devices` |
| Secure Boot | `mokutil --sb-state` · `mokutil --db \| grep 2023` |
| winget | `winget upgrade` · `winget pin list` |
| Windows: último parche | `Get-HotFix \| Sort-Object InstalledOn -Desc \| Select -First 3` |
| Defender | `Get-MpComputerStatus \| Select AntivirusSignatureAge, AMProductVersion` |
| macOS | `softwareupdate --list` · `brew outdated --greedy` · `mas outdated` |
| Python (lo tuyo, no lo de apt) | `pip list --outdated --user` · `pipx list` · dentro de cada entorno: `pip list --outdated` y `pip-audit` |
| Node | `npm outdated -g` |
| Docker | `docker image ls` · `docker compose pull --dry-run` |
| Vagrant | `vagrant box outdated --global` |

## Volver atrás

| Plataforma | Orden |
| --- | --- |
| dnf | `dnf history undo last` |
| apt | `apt install paquete=versión` |
| snap | `snap revert paquete` |
| Windows | `wusa /uninstall /kb:NÚMERO` |
| winget | `winget install --id X --version V --force` |
| Homebrew | `brew pin fórmula` (evita que cambie) |
