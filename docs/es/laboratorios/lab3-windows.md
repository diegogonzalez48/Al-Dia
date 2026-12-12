# Lab 3 · Windows a fondo

| Campo | Valor |
| --- | --- |
| **Nivel** | 🟡/🔴 |
| **Objetivo** | Inventariar y actualizar todas las capas de un Windows 11 o Windows Server 2025 |
| **Equipos** | VM Windows 11 Pro/Enterprise (evaluación) o Windows Server 2025 (evaluación) |
| **Script** | [`scripts/windows/Inventario-Actualizaciones.ps1`](https://github.com/diegogonzalez48/Al-Dia/tree/main/scripts/windows) |
| **Duración** | 1 h 30 min |

## 1. Inventario

En una consola de **administrador**:

```powershell
cd $HOME\Downloads\Al-Dia\scripts\windows
powershell -ExecutionPolicy Bypass -File .\Inventario-Actualizaciones.ps1
```

```powershell title="scripts/windows/Inventario-Actualizaciones.ps1"
--8<-- "scripts/windows/Inventario-Actualizaciones.ps1"
```

## 2. Actualizar capa por capa

```powershell
# Defender
Update-MpSignature

# Microsoft Store y sus apps (winget no actualiza la mayoría)
start ms-windows-store://downloadsandupdates   # «Obtener actualizaciones»; o: store updates

# Programas de terceros
winget source update
winget upgrade
winget upgrade --all --accept-package-agreements --accept-source-agreements

# WSL, solo si ya está instalado (si no, «wsl --update» lo instala)
if (Test-Path "$env:ProgramFiles\WSL\wsl.exe") { wsl --update }

# Módulos de PowerShell (solo si hay alguno de la Galería; si no, pregunta por NuGet sin necesidad)
$galeria = Get-ChildItem "$env:ProgramFiles\WindowsPowerShell\Modules", "$([Environment]::GetFolderPath('MyDocuments'))\WindowsPowerShell\Modules" -Recurse -Filter PSGetModuleInfo.xml -ErrorAction SilentlyContinue
if ($galeria) { Update-Module }

# Windows Update (con el módulo de la comunidad)
Install-Module PSWindowsUpdate -Scope AllUsers
# Permitir scripts SOLO en esta ventana (Windows los bloquea por defecto)
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force
Get-WindowsUpdate -MicrosoftUpdate
Install-WindowsUpdate -MicrosoftUpdate -NotCategory 'Drivers' -AcceptAll -IgnoreReboot
```

Reinicia y vuelve a ejecutar el inventario.

## 3. Secure Boot 2023

1. Mira qué dice el inventario sobre `db` y `KEK`.
2. Abre **Seguridad de Windows → Seguridad del dispositivo → Arranque seguro** y compara.
3. Si falta, revisa la guía <https://aka.ms/GetSecureBoot> y si el fabricante (o el hipervisor) ofrece
   una actualización de firmware. **No** fuerces claves de registro sin leer la guía.

## 4. Directivas

Con `gpedit.msc` (o en un dominio con GPO) configura: aplazamiento de calidad 3 días, plazo de
instalación 5 días, reinicio fuera de horas activas. Comprueba que el inventario lo detecta.

## Comprobación

- [ ] Inventario sin `[PEND]` tras actualizar y reiniciar.
- [ ] Sé dónde mirar el estado de los certificados de Secure Boot.
- [ ] He visto un programa que **solo** se actualiza con `winget`.

## Retos

1. Programa el inventario como tarea semanal y guarda la salida en una carpeta compartida.
2. Crea un `winget export` del equipo de referencia y úsalo para dejar otro igual con `winget import`.
