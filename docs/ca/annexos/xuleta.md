# Xuleta d'ordres

## «Actualitza-ho tot» per plataforma

!!! warning "Les línies de `fwupdmgr update` toquen el firmware"
    Portàtil endollat, clau de recuperació de BitLocker/LUKS a mà i res d'apagar a mitges.
    Si no és el moment, salta't aquesta línia. Vegeu [Firmware i Secure Boot](../especialistes/firmware.md).

=== "Ubuntu / Debian"
    ```bash
    sudo apt update && sudo apt full-upgrade -y
    # Cada eina només si està instal·lada («command -v»): si no, Ubuntu suggereix instal·lar-la
    command -v snap    >/dev/null && sudo snap refresh
    command -v flatpak >/dev/null && flatpak update -y && flatpak update --user -y
    # Firmware: endollat i amb la clau de recuperació a mà (vegeu l'avís de dalt)
    command -v fwupdmgr >/dev/null && { fwupdmgr refresh; fwupdmgr update; }
    command -v pipx    >/dev/null && pipx upgrade-all
    command -v uv      >/dev/null && uv tool upgrade --all
    command -v rustup  >/dev/null && rustup update
    [ -f /var/run/reboot-required ] && echo "⚠️  Cal reiniciar: desa la feina i executa «sudo reboot»"
    ```
=== "AlmaLinux / RHEL"
    ```bash
    sudo dnf upgrade --refresh -y
    command -v flatpak >/dev/null && flatpak update -y
    # Firmware: endollat i amb la clau de recuperació a mà (vegeu l'avís de dalt)
    command -v fwupdmgr >/dev/null && { fwupdmgr refresh; fwupdmgr update; }
    dnf needs-restarting -r >/dev/null || echo "⚠️  Cal reiniciar: desa la feina i executa «sudo reboot»"
    ```
=== "Windows"
    ```powershell
    # Consola de PowerShell com a ADMINISTRADOR. Desa la feina abans.
    # 1. Windows Update: obre Configuració i comença a cercar (sense mòduls de tercers)
    Start-Process 'ms-settings:windowsupdate-action'
    # 2. Signatures de Defender
    Update-MpSignature
    # 3a. Microsoft Store i les seves apps (inclòs App Installer, que és el que porta winget)
    start ms-windows-store://downloadsandupdates   # prem «Obtén actualitzacions»
    #     o, a Windows 11 amb la Store CLI:  store updates
    # 3b. Programes de tercers amb winget
    #    Si un paquet es queda penjat (p. ex. Windows ADK): Ctrl+C i «winget pin add --id <Id>»
    winget upgrade --all --accept-package-agreements --accept-source-agreements
    # 4. WSL, NOMÉS si ja està instal·lat: «wsl --update» sol l'INSTAL·LA en un equip sense WSL
    if (Test-Path "$env:ProgramFiles\WSL\wsl.exe") { wsl --update }
    # 5. Mòduls de la PowerShell Gallery, NOMÉS si n'has instal·lat algun amb Install-Module
    #    (si no, Windows PowerShell 5.1 pregunta pel «proveedor de NuGet» sense necessitat)
    $galeria = Get-ChildItem "$env:ProgramFiles\WindowsPowerShell\Modules", "$([Environment]::GetFolderPath('MyDocuments'))\WindowsPowerShell\Modules" -Recurse -Filter PSGetModuleInfo.xml -ErrorAction SilentlyContinue
    if ($galeria) { Update-Module }
    # 6. Reinicia quan et vagi bé
    Restart-Computer -Confirm
    ```
=== "Windows Server"
    ```powershell
    # Consola com a ADMINISTRADOR i en FINESTRA DE MANTENIMENT: actualitzar reinicia serveis.
    # 0. Quina versió és (Server 2016 mor el 12/1/2027) i si hi ha WSUS/GPO manant
    (Get-CimInstance Win32_OperatingSystem).Caption
    Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' -ErrorAction SilentlyContinue | Select-Object WUServer, TargetReleaseVersionInfo
    # 1. Windows Update: Configuració (amb escriptori), «sconfig» → opció 6 (Server Core)
    #    o des del terminal: pestanya «Windows Update al terminal», que als servidors és el més pràctic
    Start-Process 'ms-settings:windowsupdate-action'
    # 2. Signatures de Defender
    Update-MpSignature
    # 3. Programes: winget només ve a Server 2025 amb escriptori (a 2016–2022 no té suport).
    #    A Windows Server NO hi ha Microsoft Store.
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        winget upgrade --all --accept-package-agreements --accept-source-agreements
    } else { 'winget no hi és: actualitza cada programa des del seu web o amb l''eina del fabricant' }
    # 4. Firmware i controladors del servidor: eina del fabricant (HPE SPP/SUM, Dell DSU,
    #    Lenovo XClarity), amb l'iLO/iDRAC/XCC en una xarxa de gestió aïllada. Vegeu «Firmware».
    # 5. Reinici controlat
    Restart-Computer -Confirm
    ```
=== "Windows Update al terminal (11 i Server)"
    Amb **PSWindowsUpdate**, un mòdul de la comunitat (no de Microsoft) de la PowerShell Gallery. Funciona
    igual a **Windows 11 i a Windows Server 2016–2025**, també a Server Core. Si hi ha **WSUS**, instal·la el
    que el WSUS hagi aprovat; `-MicrosoftUpdate` va directe a Microsoft i es pot saltar aquesta aprovació:
    en un servidor gestionat, treu-lo.
    Consola d'**administrador**; el bloc instal·la el mòdul només si falta.
    ```powershell
    if (-not (Get-Module -ListAvailable PSWindowsUpdate)) {
        Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force | Out-Null
        Install-Module PSWindowsUpdate -Scope AllUsers -Force
    }
    # Permetre scripts NOMÉS en aquesta finestra (Windows els bloqueja per defecte)
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force
    Import-Module PSWindowsUpdate
    Get-WindowsUpdate -MicrosoftUpdate                       # què falta
    # Sense controladors ni firmware i sense reiniciar sol:
    Install-WindowsUpdate -MicrosoftUpdate -NotCategory 'Drivers' -AcceptAll -IgnoreReboot
    ```
=== "macOS"
    ```bash
    sudo softwareupdate --install --all --restart
    mas upgrade
    brew update && brew upgrade && brew upgrade --cask --greedy
    "/Library/Application Support/Microsoft/MAU2.0/Microsoft AutoUpdate.app/Contents/MacOS/msupdate" --install
    ```
=== "Android per ADB"
    ```bash
    adb shell getprop ro.build.version.security_patch
    adb shell getprop ro.vendor.build.security_patch
    adb shell dumpsys package com.google.android.modulemetadata | grep versionName
    ```

!!! danger "Neteja: sota la teva responsabilitat"
    Aquestes ordres **no són de seguretat**: un paquet instal·lat que no fas servir continua rebent
    actualitzacions. Serveixen per recuperar espai (sobretot a `/boot`), però **poden trencar webs o
    aplicacions pròpies**: el gestor de paquets només sap què demanen *altres paquets*, no què fa servir el teu
    codi (p. ex. treu `php-mysql` en desinstal·lar phpMyAdmin). **Mira sempre abans la llista** (primera línia
    de cada bloc) i marca com a teu el que necessitis. Mai `--purge` sense revisar: esborra també la
    configuració d'`/etc`.

    === "Ubuntu / Debian"
        ```bash
        apt-get -s autoremove | grep '^Remv' || echo "Res a netejar"   # 1. què trauria
        sudo apt-mark manual <paquet>                                  # 2. el que sigui teu, marca'l
        sudo apt autoremove                                            # 3. netejar (sense --purge)
        ```
    === "AlmaLinux / RHEL"
        ```bash
        sudo dnf autoremove --assumeno        # 1. què trauria (respon «N»)
        sudo dnf mark user <paquet>           # 2. el que sigui teu, marca'l
        sudo dnf autoremove                   # 3. netejar
        ```
    === "Flatpak"
        ```bash
        flatpak uninstall --unused            # runtimes que cap app Flatpak no fa servir (no toca el sistema)
        ```
    === "macOS (Homebrew)"
        ```bash
        brew cleanup -n                       # què esborraria
        brew cleanup && brew autoremove       # versions velles i dependències òrfenes
        ```
    === "Docker"
        ```bash
        docker image prune                    # només imatges sense etiqueta («dangling»)
        # docker system prune -a  → esborra TOT el que no estigui en marxa: imatges, xarxes i memòria cau
        ```

## Només mirar (sense canviar res)

| Què | Ordre |
| --- | --- |
| Pendents apt / dnf | `apt list --upgradable` · `dnf check-update` |
| Només seguretat | `apt list --upgradable \| grep security` · `dnf updateinfo list --security` |
| Cal reiniciar? | `cat /var/run/reboot-required` · `dnf needs-restarting -r` |
| Snap / Flatpak | `snap refresh --list` · `flatpak remote-ls --updates` |
| Firmware | `fwupdmgr get-updates` · `fwupdmgr get-devices` |
| Secure Boot | `mokutil --sb-state` · `mokutil --db \| grep 2023` |
| winget | `winget upgrade` · `winget pin list` |
| Windows: últim pedaç | `Get-HotFix \| Sort-Object InstalledOn -Desc \| Select -First 3` |
| Defender | `Get-MpComputerStatus \| Select AntivirusSignatureAge, AMProductVersion` |
| macOS | `softwareupdate --list` · `brew outdated --greedy` · `mas outdated` |
| Python (el teu, no el d'apt) | `pip list --outdated --user` · `pipx list` · dins de cada entorn: `pip list --outdated` i `pip-audit` |
| Node | `npm outdated -g` |
| Docker | `docker image ls` · `docker compose pull --dry-run` |
| Vagrant | `vagrant box outdated --global` |

## Tornar enrere

| Plataforma | Ordre |
| --- | --- |
| dnf | `dnf history undo last` |
| apt | `apt install paquet=versió` |
| snap | `snap revert paquet` |
| Windows | `wusa /uninstall /kb:NÚMERO` |
| winget | `winget install --id X --version V --force` |
| Homebrew | `brew pin fórmula` (evita que canviï) |
