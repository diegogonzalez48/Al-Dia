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
| `winget`: «Failed when searching source» | Fuente caducada | `winget source reset --force` (administrador) |
| `winget upgrade` muestra siempre lo mismo | Versión desconocida o instalación por usuario | `--include-unknown`; actualizar desde la sesión de ese usuario |
| Tras actualizar la BIOS pide la clave de BitLocker | El TPM detecta el cambio | Introduce la clave de recuperación (de la cuenta Microsoft, AD o Intune). **Tenla antes** |
| Linux no arranca con Secure Boot en un equipo nuevo | ISO antigua con shim firmado solo con 2011 | Usa la ISO actual (shim con firma 2023) |
| macOS: «No new software available» y sé que hay una versión nueva | Mac no compatible o versión aplazada por MDM | Comprueba la compatibilidad del modelo y los perfiles de gestión |
| Android: no aparece la actualización que ya tiene otro con el mismo modelo | Despliegue por fases, país u operador | Espera; no instales firmware de otra región |
| Snap no se actualiza | `refresh.hold` o red con proxy | `snap get system refresh.hold`; `snap refresh --unhold` |
