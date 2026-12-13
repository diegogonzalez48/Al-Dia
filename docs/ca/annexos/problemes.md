# Problemes freqüents

| Símptoma | Causa probable | Solució |
| --- | --- | --- |
| `apt`: «S'han retingut els paquets següents» | Actualització per fases o dependència nova | `apt-cache policy paquet`; `sudo apt full-upgrade` |
| `apt`: «Could not get lock /var/lib/dpkg/lock-frontend» | `unattended-upgrades` està treballant | Espera; `ps aux \| grep -i apt`; no esborris mai el bloqueig a la brava |
| `apt`: `NO_PUBKEY` | Clau d'un repositori extern caducada o canviada | Baixa la clau nova del web oficial del repositori i posa-la a `Signed-By` |
| Ubuntu 26.04: un script falla amb `sudo -E` o una altra opció | `sudo-rs` no admet totes les opcions de `sudo.ws` | Ajusta l'script o instal·la `sudo-ws` si de debò cal |
| `pip install`: `externally-managed-environment` | PEP 668 | `python3 -m venv .venv`, `pipx` o `uv` |
| `dnf`: «GPG check FAILED» | Clau nova del repositori | `rpm --import` des del web oficial; mai `--nogpgcheck` de manera permanent |
| `dnf`: conflictes amb EPEL | Paquet d'EPEL que xoca amb AppStream | `dnf upgrade --disablerepo=epel` i revisa |
| Windows Update: error 0x800f0922 / 0x80070643 | Partició de recuperació petita o WinRE | Busca el codi a *Windows release health*; `reagentc /info` |
| Windows Update es queda en un percentatge | Servei encallat | `Get-Service wuauserv,bits`; Solucionador de problemes; `DISM /Online /Cleanup-Image /RestoreHealth` i `sfc /scannow` |
| PowerShell: «la ejecución de scripts está deshabilitada en este sistema» | Directiva d'execució *Restricted* (la de fàbrica a Windows) | Només per a aquella finestra: `Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force`. No la canviïs de manera permanent |
| `winget`: «Failed when searching source» | Font caducada | `winget source reset --force` (administrador) |
| `winget upgrade` mostra sempre el mateix | Versió desconeguda o instal·lació per usuari | `--include-unknown`; actualitzar des de la sessió d'aquell usuari |
| Després d'actualitzar la BIOS demana la clau de BitLocker | El TPM detecta el canvi | Introdueix la clau de recuperació (del compte Microsoft, AD o Intune). **Tingues-la abans** |
| Linux no arrenca amb Secure Boot en un equip nou | ISO antiga amb shim signat només amb el 2011 | Fes servir la ISO actual (shim amb signatura 2023) |
| macOS: «No new software available» i sé que hi ha una versió nova | Mac no compatible o versió ajornada pel MDM | Comprova la compatibilitat del model i els perfils de gestió |
| Android: no apareix l'actualització que ja té un altre amb el mateix model | Desplegament per fases, país o operador | Espera; no instal·lis firmware d'una altra regió |
| `fwupdmgr refresh && fwupdmgr update` no mostra res d'`update` | Amb les metadades al dia, `refresh` diu «Metadata is up to date» i retorna error: el `&&` talla | Separa'ls amb `;` (`fwupdmgr refresh; fwupdmgr update`) o fes servir `fwupdmgr refresh --force` |
| `pip list --outdated` (sense entorn) mostra desenes de paquets vells | Són els paquets **d'apt** del Python del sistema: Ubuntu/Debian congelen la versió i hi apliquen els pedaços de seguretat | Normal. **No** els actualitzis amb pip. Revisa només el teu: `pip list --outdated --user`, `pip list --outdated --path /usr/local/lib/python3*/dist-packages`, `pipx list` |
| Després d'`apt autoremove` (o `dnf autoremove`) una web o aplicació pròpia ha deixat de funcionar | autoremove treu dependències que cap **paquet** no demana, encara que les faci servir el teu codi (p. ex. `php-mysql` després de treure phpMyAdmin); amb `--purge`, també la configuració | Mira què es va treure a `/var/log/apt/history.log` (o `dnf history`), reinstal·la-ho i marca-ho com a teu: `apt-mark manual <paquet>` / `dnf mark user <paquet>`. A partir d'aquí, autoremove només després de revisar la llista |
| Snap no s'actualitza | `refresh.hold` o xarxa amb servidor intermediari | `snap get system refresh.hold`; `snap refresh --unhold` |
| `wsl --update` ha **instal·lat** WSL en un equip que no el tenia | A Windows 11 `wsl.exe` existeix sempre; sense WSL, `--update` l'instal·la i activa *VirtualMachinePlatform* | Com a administrador i **abans de reiniciar**: `wsl --uninstall` i `Disable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform -NoRestart`. Si ja has reiniciat, el mateix i reinicia. Compte: aquesta característica fa que VirtualBox vagi més lent |
| `winget` en actualitzar Windows ADK: es queda a «Iniciando la desinstalación de paquete...» o dona «Error de desinstalación con el código de salida 2148077575» | L'instal·lador de l'ADK desinstal·la la versió vella abans d'instal·lar la nova; aquest pas pot trigar molt, quedar-se esperant una finestra oculta o fallar | `winget list Microsoft.WindowsADK` per veure què ha quedat; si ha desaparegut o està a mitges, baixa'l del web de Microsoft. Si fa més de 15 minuts que està aturat: Ctrl+C. Perquè `--all` no ho torni a intentar: `winget pin add --id Microsoft.WindowsADK` (i actualitza l'ADK i el seu complement WinPE junts, a mà) |
