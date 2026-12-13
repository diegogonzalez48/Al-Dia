# Problemas frecuentes

| Síntoma | Causa probable | Solución |
| --- | --- | --- |
| `apt`: «Los siguientes paquetes se han retenido» | Actualización por fases o dependencia nueva | `apt-cache policy paquete`; `sudo apt full-upgrade` |
| `apt`: «Could not get lock /var/lib/dpkg/lock-frontend» | `unattended-upgrades` está trabajando | Espera; `ps aux \| grep -i apt`; nunca borres el bloqueo a lo bruto |
| `apt`: `NO_PUBKEY` | Clave de un repositorio externo caducada o cambiada | Descarga la clave nueva de la web oficial del repositorio y ponla en `Signed-By` |
| Ubuntu 26.04: un script falla con `sudo -E` u otra opción | `sudo-rs` no admite todas las opciones de `sudo.ws` | Ajusta el script o instala `sudo-ws` si de verdad hace falta |
| `pip install`: `externally-managed-environment` | PEP 668 | `python3 -m venv .venv`, `pipx` o `uv` |
| `dnf`: «GPG check FAILED» | Clave nueva del repositorio | `rpm --import` desde la web oficial; nunca `--nogpgcheck` de forma permanente |
| `dnf`: conflictos con EPEL | Paquete de EPEL que choca con AppStream | `dnf upgrade --disablerepo=epel` y revisa |
| Windows Update: error 0x800f0922 / 0x80070643 | Partición de recuperación pequeña o WinRE | Busca el código en *Windows release health*; `reagentc /info` |
| Windows Update se queda en un porcentaje | Servicio atascado | `Get-Service wuauserv,bits`; Solucionador de problemas; `DISM /Online /Cleanup-Image /RestoreHealth` y `sfc /scannow` |
| PowerShell: «la ejecución de scripts está deshabilitada en este sistema» | Directiva de ejecución *Restricted* (la de fábrica en Windows) | Solo para esa ventana: `Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force`. No la cambies de forma permanente |
| `winget`: «Failed when searching source» | Fuente caducada | `winget source reset --force` (administrador) |
| `winget upgrade` muestra siempre lo mismo | Versión desconocida o instalación por usuario | `--include-unknown`; actualizar desde la sesión de ese usuario |
| Tras actualizar la BIOS pide la clave de BitLocker | El TPM detecta el cambio | Introduce la clave de recuperación (de la cuenta Microsoft, AD o Intune). **Tenla antes** |
| Linux no arranca con Secure Boot en un equipo nuevo | ISO antigua con shim firmado solo con 2011 | Usa la ISO actual (shim con firma 2023) |
| macOS: «No new software available» y sé que hay una versión nueva | Mac no compatible o versión aplazada por MDM | Comprueba la compatibilidad del modelo y los perfiles de gestión |
| Android: no aparece la actualización que ya tiene otro con el mismo modelo | Despliegue por fases, país u operador | Espera; no instales firmware de otra región |
| `fwupdmgr refresh && fwupdmgr update` no muestra nada de `update` | Con los metadatos al día, `refresh` dice «Metadata is up to date» y devuelve error: el `&&` corta | Sepáralos con `;` (`fwupdmgr refresh; fwupdmgr update`) o usa `fwupdmgr refresh --force` |
| `pip list --outdated` (sin entorno) muestra decenas de paquetes viejos | Son los paquetes **de apt** del Python del sistema: Ubuntu/Debian congelan la versión y aplican los parches de seguridad encima | Normal. **No** los actualices con pip. Revisa solo lo tuyo: `pip list --outdated --user`, `pip list --outdated --path /usr/local/lib/python3*/dist-packages`, `pipx list` |
| Tras `apt autoremove` (o `dnf autoremove`) una web o aplicación propia ha dejado de funcionar | autoremove quita dependencias que ningún **paquete** pide, aunque las use tu código (p. ej. `php-mysql` tras quitar phpMyAdmin); con `--purge`, también su configuración | Mira qué se quitó en `/var/log/apt/history.log` (o `dnf history`), reinstálalo y márcalo como tuyo: `apt-mark manual <paquete>` / `dnf mark user <paquete>`. A partir de ahí, autoremove solo después de revisar la lista |
| Snap no se actualiza | `refresh.hold` o red con proxy | `snap get system refresh.hold`; `snap refresh --unhold` |
| `wsl --update` ha **instalado** WSL en un equipo que no lo tenía | En Windows 11 `wsl.exe` existe siempre; sin WSL, `--update` lo instala y activa *VirtualMachinePlatform* | Como administrador y **antes de reiniciar**: `wsl --uninstall` y `Disable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform -NoRestart`. Si ya reiniciaste, lo mismo y reinicia. Ojo: esa característica hace que VirtualBox vaya más lento |
| `winget` al actualizar Windows ADK: se queda en «Iniciando la desinstalación de paquete...» o da «Error de desinstalación con el código de salida 2148077575» | El instalador del ADK desinstala la versión vieja antes de instalar la nueva; ese paso puede tardar mucho, quedarse esperando una ventana oculta o fallar | `winget list Microsoft.WindowsADK` para ver qué ha quedado; si ha desaparecido o está a medias, descárgalo de la web de Microsoft. Si lleva más de 15 minutos parado: Ctrl+C. Para que `--all` no lo vuelva a intentar: `winget pin add --id Microsoft.WindowsADK` (y actualiza el ADK y su complemento WinPE juntos, a mano) |
