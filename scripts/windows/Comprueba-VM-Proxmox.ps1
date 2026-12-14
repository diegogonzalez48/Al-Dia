<#
.SYNOPSIS
    Comprueba, DESDE DENTRO de una VM Windows 11 / Windows Server 2025 en Proxmox VE, que tenga lo que
    necesita: controladores VirtIO, agente QEMU, TPM, Secure Boot y certificados 2023, y la versión de Windows.

.DESCRIPTION
    SOLO LEE: no cambia nada. Ejecútalo en una consola de administrador:
        powershell -ExecutionPolicy Bypass -File .\Comprueba-VM-Proxmox.ps1
    Salida: 0 = todo bien · 1 = hay avisos · 2 = error del script.

    Proyecto Al día · https://github.com/diegogonzalez48/Al-Dia · CC BY-SA 4.0
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Continue'
$script:Avisos = 0
function Ok($t)    { Write-Host "  [OK] $t" -ForegroundColor Green }
function Aviso($t) { Write-Host "  [!]  $t" -ForegroundColor Yellow; $script:Avisos++ }
function Malo($t)  { Write-Host "  [X]  $t" -ForegroundColor Red; $script:Avisos++ }
function Info($t)  { Write-Host "   ·   $t" }
function Titulo($t) { Write-Host "`n== $t ==" -ForegroundColor Cyan }

$esAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $esAdmin) { Write-Host "(Sin administrador: TPM y Secure Boot no se podrán leer.)" }

# ----------------------------------------------------------------------------------------------------
Titulo "Windows"
try {
    $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction Stop
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
    Info ("{0} · {1} · compilación {2}.{3} · {4}" -f $os.Caption, $cv.DisplayVersion, $cv.CurrentBuild, $cv.UBR, $os.OSArchitecture)
    if ($os.OSArchitecture -notmatch '64') { Malo "Windows de 32 bits: Windows 11 y Server 2025 solo existen en 64 bits (x64 o Arm64)" }
    if ($os.Caption -match 'Windows 11' -and $cv.DisplayVersion -notin @('25H2', '26H2')) {
        Aviso "Windows 11 $($cv.DisplayVersion): 26H2 es la versión actual (24H2 Home/Pro sin soporte desde el 13/10/2026)"
    }
} catch { Malo "No puedo leer la versión de Windows: $_" }

$cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
$fab = "$($cs.Manufacturer) $($cs.Model)"
if ($fab -match 'QEMU|Proxmox') { Ok "Máquina virtual QEMU/KVM ($fab)" }
else { Info "No parece una VM de Proxmox ($fab): las comprobaciones de VirtIO no aplican" }

# ----------------------------------------------------------------------------------------------------
Titulo "Controladores VirtIO"
$drv = Get-CimInstance Win32_PnPSignedDriver -ErrorAction SilentlyContinue |
       Where-Object { $_.DriverProviderName -match 'Red Hat' -or $_.InfName -match 'vioscsi|viostor|netkvm|balloon|vioser|viorng|pvpanic|fwcfg' }
$esperados = [ordered]@{
    'vioscsi'  = 'Disco VirtIO SCSI'
    'netkvm'   = 'Red VirtIO'
    'balloon'  = 'Balloon (memoria dinámica)'
    'vioser'   = 'Puerto serie VirtIO (lo usa el agente QEMU)'
}
foreach ($k in $esperados.Keys) {
    $d = $drv | Where-Object { $_.InfName -match $k -or $_.DeviceName -match $k } | Select-Object -First 1
    if ($d) { Ok ("{0}: {1} ({2})" -f $esperados[$k], $d.DriverVersion, $d.DeviceName) }
    elseif ($k -eq 'vioscsi' -and ($drv | Where-Object { $_.InfName -match 'viostor' })) { Ok "Disco VirtIO Block (viostor)" }
    elseif ($fab -match 'QEMU|Proxmox') { Aviso "$($esperados[$k]): no instalado. Ejecuta virtio-win-guest-tools.exe desde el CD de VirtIO" }
}

$sinDrv = Get-CimInstance Win32_PnPEntity -ErrorAction SilentlyContinue | Where-Object { $_.ConfigManagerErrorCode -eq 28 }
if ($sinDrv) { foreach ($e in $sinDrv) { Aviso "Dispositivo sin controlador: $($e.Name)" } }
else { Ok "Ningún dispositivo sin controlador" }

# ----------------------------------------------------------------------------------------------------
Titulo "Agente QEMU (qemu-ga)"
$ga = Get-Service -Name 'QEMU-GA' -ErrorAction SilentlyContinue
if ($ga -and $ga.Status -eq 'Running') {
    $exe = (Get-CimInstance Win32_Service -Filter "Name='QEMU-GA'" -ErrorAction SilentlyContinue).PathName -replace '^"([^"]+)".*$', '$1' -replace '\s+-.*$', ''
    $ver = if ($exe -and (Test-Path $exe)) { (Get-Item $exe).VersionInfo.ProductVersion } else { '?' }
    Ok "En marcha (versión $ver): Proxmox ve la IP, apaga limpio y congela el disco en las copias"
    Info "Con virtio-win 0.1.302, los programas de copia que usan VSS dentro de Windows (p. ej. Veeam) pueden fallar: en ese caso, instala el agente de la ISO 0.1.271"
} elseif ($ga) { Aviso "Instalado pero parado: Start-Service QEMU-GA (y activa «QEMU Guest Agent» en Proxmox)" }
elseif ($fab -match 'QEMU|Proxmox') { Aviso "No instalado: CD de VirtIO → guest-agent\qemu-ga-x86_64.msi (o virtio-win-guest-tools.exe)" }

# ----------------------------------------------------------------------------------------------------
Titulo "TPM y Secure Boot"
if ($esAdmin) {
    try {
        $tpm = Get-Tpm -ErrorAction Stop
        if ($tpm.TpmPresent -and $tpm.TpmReady) { Ok "TPM presente y listo" }
        elseif ($tpm.TpmPresent) { Aviso "TPM presente pero no listo" }
        else { Malo "Sin TPM: Windows 11 lo exige y BitLocker no funciona (en Proxmox: Hardware → Add → TPM State, v2.0)" }
    } catch { Aviso "No puedo leer el TPM: $_" }

    try {
        if (Confirm-SecureBootUEFI -ErrorAction Stop) {
            Ok "Secure Boot activado"
            $db = [System.Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI db).Bytes)
            if ($db -match 'Windows UEFI CA 2023') { Ok "Certificado «Windows UEFI CA 2023» en la base db" }
            else { Aviso "Falta «Windows UEFI CA 2023» en db: en Proxmox, apaga la VM y ejecuta «qm enroll-efi-keys VMID»; luego, en Windows, la tarea \Microsoft\Windows\PI\Secure-Boot-Update" }
            $kek = [System.Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI KEK).Bytes)
            if ($kek -match 'KEK 2K CA 2023') { Ok "Certificado «Microsoft Corporation KEK 2K CA 2023» en KEK" }
            else { Aviso "Falta la KEK 2023: mismo remedio (qm enroll-efi-keys con Proxmox VE 9.1.5 o posterior)" }
            $st = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\SecureBoot\Servicing' -ErrorAction SilentlyContinue).UEFICA2023Status
            if ($st) { Info "Estado de la actualización de Microsoft (UEFICA2023Status): $st" }
        } else { Aviso "Secure Boot desactivado (Windows 11 lo pide; en Proxmox: disco EFI con claves pre-cargadas)" }
    } catch { Aviso "Sin UEFI o sin permiso para leer Secure Boot: $($_.Exception.Message)" }
}

# ----------------------------------------------------------------------------------------------------
Titulo "Procesador visto por Windows"
$cpu = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
Info "$($cpu.Name) · $($cpu.NumberOfLogicalProcessors) procesadores lógicos"
try {
    Add-Type -Namespace AlDia -Name K32 -MemberDefinition '[DllImport("kernel32.dll")] public static extern bool IsProcessorFeaturePresent(uint f);' -ErrorAction Stop
    # 38 = SSE4.2 · 40 = AVX2 (constantes PF_* de Windows)
    if ([AlDia.K32]::IsProcessorFeaturePresent(38)) { Ok "SSE4.2 disponible (lo exigen Windows 11 24H2+ y Server 2025)" }
    else { Malo "Sin SSE4.2: tipo de CPU demasiado antiguo (kvm64/qemu64). En Proxmox usa x86-64-v2-AES o host" }
    if ([AlDia.K32]::IsProcessorFeaturePresent(40)) { Info "AVX2 disponible (nivel x86-64-v3 o superior)" }
} catch { Aviso "No puedo consultar las instrucciones del procesador: $_" }

# ----------------------------------------------------------------------------------------------------
Titulo "Resumen"
if ($script:Avisos -eq 0) { Ok "Sin avisos"; exit 0 }
Write-Host "  $($script:Avisos) aviso(s)" -ForegroundColor Yellow
exit 1
