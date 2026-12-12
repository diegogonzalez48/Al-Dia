# Xuleta d'ordres

## «Actualitza-ho tot» per plataforma

!!! warning "Les línies de `fwupdmgr update` toquen el firmware"
    Portàtil endollat, clau de recuperació de BitLocker/LUKS a mà i res d'apagar a mitges.
    Si no és el moment, salta't aquesta línia. Vegeu [Firmware i Secure Boot](../especialistes/firmware.md).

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
    # Windows Update: Configuració, o PSWindowsUpdate:
    Install-WindowsUpdate -AcceptAll -AutoReboot
    ```
=== "macOS"
    ```bash
    sudo softwareupdate --install --all --restart
    mas upgrade
    brew update && brew upgrade && brew upgrade --cask --greedy && brew cleanup
    "/Library/Application Support/Microsoft/MAU2.0/Microsoft AutoUpdate.app/Contents/MacOS/msupdate" --install
    ```
=== "Android per ADB"
    ```bash
    adb shell getprop ro.build.version.security_patch
    adb shell getprop ro.vendor.build.security_patch
    adb shell dumpsys package com.google.android.modulemetadata | grep versionName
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
| Python / Node | `pip list --outdated` · `npm outdated -g` · `pip-audit` |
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
