# Chuleta de órdenes

## «Actualízalo todo» por plataforma

!!! warning "Las líneas de `fwupdmgr update` tocan el firmware"
    Portátil enchufado, clave de recuperación de BitLocker/LUKS a mano y nada de apagar a mitad.
    Si no es el momento, sáltate esa línea. Ver [Firmware y Secure Boot](../especialistas/firmware.md).

=== "Ubuntu / Debian"
    ```bash
    sudo apt update && sudo apt full-upgrade -y && sudo apt autoremove --purge -y
    sudo snap refresh
    flatpak update -y && flatpak update --user -y && flatpak uninstall --unused -y
    fwupdmgr refresh && fwupdmgr update
    pipx upgrade-all ; uv tool upgrade --all ; rustup update
    cat /var/run/reboot-required 2>/dev/null && sudo reboot
    ```
=== "AlmaLinux / RHEL"
    ```bash
    sudo dnf upgrade --refresh -y && sudo dnf autoremove -y
    flatpak update -y
    fwupdmgr refresh && fwupdmgr update
    dnf needs-restarting -r || sudo reboot
    ```
=== "Windows"
    ```powershell
    Update-MpSignature
    winget upgrade --all --accept-package-agreements --accept-source-agreements
    wsl --update
    Update-PSResource
    # Windows Update: Configuración, o PSWindowsUpdate:
    Install-WindowsUpdate -AcceptAll -AutoReboot
    ```
=== "macOS"
    ```bash
    sudo softwareupdate --install --all --restart
    mas upgrade
    brew update && brew upgrade && brew upgrade --cask --greedy && brew cleanup
    "/Library/Application Support/Microsoft/MAU2.0/Microsoft AutoUpdate.app/Contents/MacOS/msupdate" --install
    ```
=== "Android por ADB"
    ```bash
    adb shell getprop ro.build.version.security_patch
    adb shell getprop ro.vendor.build.security_patch
    adb shell dumpsys package com.google.android.modulemetadata | grep versionName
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
| Python / Node | `pip list --outdated` · `npm outdated -g` · `pip-audit` |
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
