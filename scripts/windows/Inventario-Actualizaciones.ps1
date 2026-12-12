<#
.SYNOPSIS
  Semáforo de TODAS las capas que hay que actualizar en Windows 11 / Windows Server 2025.
  SOLO LEE: no instala ni cambia nada.

.DESCRIPTION
  Revisa: versión y ciclo de vida, Windows Update (pendientes, reinicio), Defender, Secure Boot (certificados
  de 2023), firmware, winget (incluida la Microsoft Store), Office, WSL, módulos de PowerShell y directivas
  de actualización (WSUS, aplazamientos).
  Leyenda: [ OK ] al día · [AVISO] revisar · [PEND] hay actualizaciones · [ -- ] no aplica

.PARAMETER SenseWU
  No consulta Windows Update (la búsqueda puede tardar minutos).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\Inventario-Actualizaciones.ps1
  (mejor desde una consola de administrador: ve Secure Boot y Defender)
#>
[CmdletBinding()]
param([switch]$SinWU)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Continue'
$script:Avisos = 0

function Escriu([string]$Marca, [string]$Capa, [string]$Text) {
    '{0} {1,-24} {2}' -f $Marca, $Capa, $Text
    if ($Marca -in '[AVISO]', '[PEND]') { $script:Avisos++ }
}
function Ok($c, $t)   { Escriu '[ OK ]' $c $t }
function Aviso($c, $t) { Escriu '[AVISO]' $c $t }
function Pend($c, $t) { Escriu '[PEND]' $c $t }
function Na($c, $t)   { Escriu '[ -- ]' $c $t }
function Titulo($t)    { ''; "== $t ==" }
function Hay($orden)   { [bool](Get-Command $orden -ErrorAction SilentlyContinue) }

$esAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
           ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

# --------------------------------------------------------------- 0. Versió i cicle de vida
Titulo '0 · Versión y ciclo de vida'
$cv  = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$os  = Get-CimInstance Win32_OperatingSystem
$ver = if ($cv.PSObject.Properties['DisplayVersion']) { $cv.DisplayVersion } else { $cv.ReleaseId }
$ubr = if ($cv.PSObject.Properties['UBR']) { $cv.UBR } else { 0 }
Ok 'Sistema' ("{0} {1} (compilación {2}.{3})" -f $os.Caption, $ver, $cv.CurrentBuild, $ubr)

$edicio = [string]$cv.EditionID
$empresa = $edicio -match 'Enterprise|Education'
$servidor = $os.ProductType -ne 1
# Fin de soporte (Microsoft Lifecycle). Revisa la tabla cada año.
$fi = $null
if (-not $servidor) {
    switch ($ver) {
        '26H2' { $fi = if ($empresa) { '~oct. 2029' } else { '~oct. 2028' } }
        '25H2' { $fi = if ($empresa) { '10/10/2028' } else { '12/10/2027' } }
        '24H2' { $fi = if ($empresa) { '12/10/2027' } else { 'CADUCADO (13/10/2026)' } }
        '22H2' { $fi = if ([int]$cv.CurrentBuild -lt 22000) { 'Windows 10: solo con ESU (hasta el 12/10/2027)' } else { 'CADUCADO' } }
        default { $fi = 'CADUCADO o desconocido' }
    }
} else {
    switch -Wildcard ($os.Caption) {
        '*2025*' { $fi = 'principal hasta el 13/11/2029, extendido hasta el 14/11/2034' }
        '*2022*' { $fi = 'principal acabado el 13/10/2026, extendido hasta el 14/10/2031' }
        '*2019*' { $fi = 'extendido hasta el 9/1/2029' }
        '*2016*' { $fi = 'extendido hasta el 12/1/2027' }
        default  { $fi = 'consulta learn.microsoft.com/lifecycle' }
    }
}
if ($fi -match 'CADUCADO|ESU') { Aviso 'Ciclo de vida' $fi } else { Ok 'Ciclo de vida' "soporte hasta: $fi" }

# --------------------------------------------------------------- 1. Windows Update
Titulo '1 · Windows Update'
$ultima = Get-HotFix -ErrorAction SilentlyContinue | Where-Object InstalledOn |
          Sort-Object InstalledOn -Descending | Select-Object -First 1
if ($ultima) {
    $dies = [int]((Get-Date) - $ultima.InstalledOn).TotalDays
    $text = "$($ultima.HotFixID) hace $dies días"
    if ($dies -gt 35) { Aviso 'Última actualización' "$text (más de un Patch Tuesday)" } else { Ok 'Última actualización' $text }
}
if (-not $SinWU) {
    try {
        $buscador = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher()
        $r = $buscador.Search("IsInstalled=0 and IsHidden=0")
        $n = $r.Updates.Count
        if ($n -eq 0) { Ok 'Pendientes (WU)' 'ninguna' }
        else {
            $noms = ($r.Updates | Select-Object -First 5 | ForEach-Object { $_.Title }) -join ' | '
            Pend 'Pendientes (WU)' "${n}: $noms"
        }
    } catch { Aviso 'Pendientes (WU)' "no se ha podido consultar: $($_.Exception.Message)" }
} else { Na 'Pendientes (WU)' 'omitido (-SinWU)' }

$claus = @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending',
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
)
$reinicio = $claus | Where-Object { Test-Path $_ }
$pfro = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -ErrorAction SilentlyContinue).PSObject.Properties['PendingFileRenameOperations']
if ($reinicio -or $pfro) { Pend 'Reinicio' 'pendiente: las actualizaciones no protegen hasta que reinicias' }
else { Ok 'Reinicio' 'no hace falta' }

# Directivas: quién decide qué se instala y cuándo
$pol = Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' -ErrorAction SilentlyContinue
if ($pol -and $pol.PSObject.Properties['WUServer']) { Aviso 'Origen' "WSUS: $($pol.WUServer) (WSUS está en desuso desde 2024)" }
else { Ok 'Origen' 'Windows Update (Microsoft)' }
if ($pol -and $pol.PSObject.Properties['DeferQualityUpdatesPeriodInDays']) {
    Aviso 'Aplazamiento calidad' "$($pol.DeferQualityUpdatesPeriodInDays) días"
}
if ($pol -and $pol.PSObject.Properties['ExcludeWUDriversInQualityUpdate'] -and $pol.ExcludeWUDriversInQualityUpdate -eq 1) {
    Aviso 'Controladores' 'excluidos de Windows Update: hace falta otra vía (herramienta del fabricante)'
}

# --------------------------------------------------------------- 2. Defender
Titulo '2 · Microsoft Defender'
if (Hay Get-MpComputerStatus) {
    try {
        $mp = Get-MpComputerStatus -ErrorAction Stop
        if ($mp.AntivirusSignatureAge -gt 1) { Pend 'Firmas' "de hace $($mp.AntivirusSignatureAge) días: Update-MpSignature" }
        else { Ok 'Firmas' "versión $($mp.AntivirusSignatureVersion)" }
        Ok 'Plataforma' "cliente $($mp.AMProductVersion) · motor $($mp.AMEngineVersion)"
    } catch { Na 'Defender' "no disponible (otro antivirus o servicio detenido)" }
} else { Na 'Defender' 'módulo no disponible' }

# --------------------------------------------------------------- 3. Firmware i Secure Boot
Titulo '3 · Firmware i Secure Boot'
$bios = Get-CimInstance Win32_BIOS
$anios = [math]::Round(((Get-Date) - $bios.ReleaseDate).TotalDays / 365, 1)
$text = "$($bios.Manufacturer) $($bios.SMBIOSBIOSVersion) ($('{0:dd/MM/yyyy}' -f $bios.ReleaseDate))"
if ($anios -gt 2) { Aviso 'BIOS/UEFI' "$text, de hace $anios años: mira la web del fabricante" } else { Ok 'BIOS/UEFI' $text }
if ($esAdmin) {
    try {
        if (Confirm-SecureBootUEFI -ErrorAction Stop) {
            Ok 'Secure Boot' 'activado'
            $db  = [Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI -Name db).Bytes)
            $kek = [Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI -Name KEK).Bytes)
            if ($db -match 'Windows UEFI CA 2023') { Ok 'db: Windows UEFI CA 2023' 'presente' }
            else { Aviso 'db: Windows UEFI CA 2023' 'falta: el gestor de arranque no recibirá correcciones' }
            if ($kek -match 'KEK 2K CA 2023') { Ok 'KEK 2023' 'presente' }
            else { Aviso 'KEK 2023' 'falta: revisa aka.ms/GetSecureBoot y el firmware del fabricante' }
            $srv = Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\Servicing' -ErrorAction SilentlyContinue
            if ($srv -and $srv.PSObject.Properties['UEFICA2023Status']) { Na 'Estado del despliegue' "UEFICA2023Status = $($srv.UEFICA2023Status)" }
        } else { Aviso 'Secure Boot' 'desactivado' }
    } catch { Na 'Secure Boot' 'sin UEFI o no admitido en esta máquina' }
} else { Na 'Secure Boot' 'requiere consola de administrador' }

# --------------------------------------------------------------- 4. Aplicacions: winget i Store
Titulo '4 · Aplicaciones (winget y Microsoft Store)'
if (Get-Module -ListAvailable Microsoft.WinGet.Client) {
    Import-Module Microsoft.WinGet.Client
    $pend = @(Get-WinGetPackage | Where-Object IsUpdateAvailable)
    if ($pend.Count -gt 0) { Pend 'winget' "$($pend.Count): $(($pend | Select-Object -First 6 | ForEach-Object Id) -join ', ')" }
    else { Ok 'winget' 'todo al día' }
} elseif (Hay winget) {
    $salida = winget upgrade --include-unknown --accept-source-agreements --disable-interactivity 2>$null
    $linea = ($salida | Select-String -Pattern '^-{10,}' | Select-Object -First 1)
    $n = if ($linea) { @($salida | Select-Object -Skip ($linea.LineNumber) | Where-Object { $_ -match '\S' -and $_ -notmatch 'upgrades? available|actualizaci|actualitzaci' }).Count } else { 0 }
    if ($n -gt 0) { Pend 'winget' "$n paquetes: winget upgrade --all" } else { Ok 'winget' 'todo al día' }
} else { Aviso 'winget' 'no instalado (App Installer de la Microsoft Store)' }

# Microsoft Store: la mayoría de sus apps (y App Installer, que trae winget) NO las actualiza winget.
# AutoDownload: 2 = desactivado, 4 = activado (directiva de empresa o ajuste del usuario)
$pol = Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore' -ErrorAction SilentlyContinue
$aj  = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsStore\WindowsUpdate' -ErrorAction SilentlyContinue
$auto = if ($pol -and $pol.PSObject.Properties['AutoDownload']) { $pol.AutoDownload } elseif ($aj -and $aj.PSObject.Properties['AutoDownload']) { $aj.AutoDownload } else { 4 }
if ($auto -eq 2) { Aviso 'Microsoft Store' 'actualizaciones automáticas DESACTIVADAS: Store → Biblioteca → Obtener actualizaciones (o «store updates»)' }
else { Ok 'Microsoft Store' 'actualización automática de apps activada' }
$ai = Get-AppxPackage Microsoft.DesktopAppInstaller -ErrorAction SilentlyContinue
if ($ai) { Ok 'App Installer (winget)' "versión $($ai.Version) (se actualiza desde la Store)" }

$c2r = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration' -ErrorAction SilentlyContinue
if ($c2r) {
    $actiu = if ($c2r.PSObject.Properties['UpdatesEnabled']) { $c2r.UpdatesEnabled } else { 'True' }
    if ($actiu -eq 'False') { Aviso 'Microsoft 365 Apps' "versión $($c2r.VersionToReport), actualizaciones DESACTIVADAS" }
    else { Ok 'Microsoft 365 Apps' "versión $($c2r.VersionToReport) (se actualiza sola)" }
}
# wsl.exe existe en todo Windows 11 aunque WSL no esté instalado, y «wsl --update» lo INSTALARÍA.
# Solo se mira el WSL de verdad (paquete en Program Files\WSL).
if (Test-Path "$env:ProgramFiles\WSL\wsl.exe") {
    $wslVer = (& "$env:ProgramFiles\WSL\wsl.exe" --version 2>$null | Select-Object -First 1) -replace "`0", ''
    Aviso 'WSL' "$wslVer · núcleo: wsl --update · distribuciones: apt/dnf dentro"
} else { Na 'WSL' 'no instalado (no ejecutes «wsl --update»: lo instalaría)' }

# --------------------------------------------------------------- 5. Eines de l'administrador
Titulo '5 · PowerShell y herramientas'
Ok 'PowerShell' "$($PSVersionTable.PSVersion) (5.1 viene con Windows; la 7 se actualiza con winget)"
# Sin Get-InstalledModule: en Windows PowerShell 5.1 puede pedir instalar el proveedor de NuGet.
# Install-Module deja un PSGetModuleInfo.xml en cada módulo que instala: se cuentan esos.
$rutas = "$env:ProgramFiles\WindowsPowerShell\Modules", "$([Environment]::GetFolderPath('MyDocuments'))\WindowsPowerShell\Modules",
         "$env:ProgramFiles\PowerShell\Modules", "$([Environment]::GetFolderPath('MyDocuments'))\PowerShell\Modules"
$mods = @(Get-ChildItem $rutas -Recurse -Filter PSGetModuleInfo.xml -ErrorAction SilentlyContinue)
if ($mods.Count -gt 0) { Aviso 'Módulos de la Galería' "$($mods.Count) instalados: Update-Module (o Update-PSResource en PowerShell 7.4+)" }
foreach ($g in 'choco', 'scoop') { if (Hay $g) { Aviso $g "presente: se actualiza aparte (choco upgrade all / scoop update *)" } }

''
'== Resumen =='
if ($script:Avisos -eq 0) { 'Todo al día.'; exit 0 } else { "$($script:Avisos) puntos que revisar."; exit 1 }
