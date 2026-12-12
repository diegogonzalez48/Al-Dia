# Lab 3 · Windows a fons

| Camp | Valor |
| --- | --- |
| **Nivell** | 🟡/🔴 |
| **Objectiu** | Fer l'inventari i actualitzar totes les capes d'un Windows 11 o Windows Server 2025 |
| **Equips** | VM Windows 11 Pro/Enterprise (avaluació) o Windows Server 2025 (avaluació) |
| **Script** | [`scripts/windows/Inventario-Actualizaciones.ps1`](https://github.com/diegogonzalez48/Al-Dia/tree/main/scripts/windows) (missatges en castellà) |
| **Durada** | 1 h 30 min |

## 1. Inventari

En una consola d'**administrador**:

```powershell
cd $HOME\Downloads\Al-Dia\scripts\windows
powershell -ExecutionPolicy Bypass -File .\Inventario-Actualizaciones.ps1
```

```powershell title="scripts/windows/Inventario-Actualizaciones.ps1"
--8<-- "scripts/windows/Inventario-Actualizaciones.ps1"
```

## 2. Actualitzar capa per capa

```powershell
# Defender
Update-MpSignature

# Microsoft Store i les seves apps (winget no actualitza la majoria)
start ms-windows-store://downloadsandupdates   # «Obtén actualitzacions»; o: store updates

# Programes de tercers
winget source update
winget upgrade
winget upgrade --all --accept-package-agreements --accept-source-agreements

# WSL, només si ja està instal·lat (si no, «wsl --update» l'instal·la)
if (Test-Path "$env:ProgramFiles\WSL\wsl.exe") { wsl --update }

# Mòduls de PowerShell (només si n'hi ha algun de la Galeria; si no, pregunta per NuGet sense necessitat)
$galeria = Get-ChildItem "$env:ProgramFiles\WindowsPowerShell\Modules", "$([Environment]::GetFolderPath('MyDocuments'))\WindowsPowerShell\Modules" -Recurse -Filter PSGetModuleInfo.xml -ErrorAction SilentlyContinue
if ($galeria) { Update-Module }

# Windows Update (amb el mòdul de la comunitat)
Install-Module PSWindowsUpdate -Scope AllUsers
# Permetre scripts NOMÉS en aquesta finestra (Windows els bloqueja per defecte)
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force
Get-WindowsUpdate -MicrosoftUpdate
Install-WindowsUpdate -MicrosoftUpdate -NotCategory 'Drivers' -AcceptAll -IgnoreReboot
```

Reinicia i torna a executar l'inventari.

## 3. Secure Boot 2023

1. Mira què diu l'inventari sobre `db` i `KEK`.
2. Obre **Seguretat del Windows → Seguretat del dispositiu → Arrencada segura** i compara.
3. Si en falta algun, revisa la guia <https://aka.ms/GetSecureBoot> i si el fabricant (o l'hipervisor)
   ofereix una actualització de firmware. **No** forcis claus de registre sense llegir la guia.

## 4. Directives

Amb `gpedit.msc` (o en un domini amb GPO) configura: ajornament de qualitat de 3 dies, termini
d'instal·lació de 5 dies, reinici fora de les hores actives. Comprova que l'inventari ho detecta.

## Comprovació

- [ ] Inventari sense `[PEND]` després d'actualitzar i reiniciar.
- [ ] Sé on mirar l'estat dels certificats de Secure Boot.
- [ ] He vist un programa que **només** s'actualitza amb `winget`.

## Reptes

1. Programa l'inventari com a tasca setmanal i desa'n la sortida en una carpeta compartida.
2. Fes un `winget export` de l'equip de referència i fes-lo servir per deixar-ne un altre igual amb `winget import`.
