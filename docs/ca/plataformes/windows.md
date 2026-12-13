# 🟡 Windows 11 i Windows Server

!!! abstract "En 1 minut"
    Windows Update cobreix el sistema, Defender, controladors i (si ho actives) Office. **No** cobreix la
    majoria de programes de tercers (per a això hi ha `winget`) ni les apps de la **Microsoft Store**, que
    s'actualitzen des de la mateixa Store o amb la seva ordre `store`.
    Revisa la versió (24H2 Home/Pro ja és morta), els reinicis pendents i els certificats de Secure Boot
    del 2023.

## Les capes de Windows

| Capa | Canal | Ordre |
| --- | --- | --- |
| Sistema (acumulativa mensual, el **segon dimarts**: *Patch Tuesday*) | Windows Update | Configuració o `UsoClient` (no documentat) |
| Versió anual (25H2 → 26H2) | Windows Update, **paquet d'habilitació** (un reinici) | Configuració → Windows Update |
| Defender: signatures, motor i plataforma | Windows Update / Defender | `Update-MpSignature` |
| Controladors i firmware | Windows Update (opcionals) o eina del fabricant | Configuració → Opcions avançades → Actualitzacions opcionals |
| Office (Microsoft 365 Apps) | Click-to-Run, pel seu compte | Fitxer → Compte → Opcions d'actualització |
| **Microsoft Store i les seves apps** (Fotos, Calculadora, Bloc de notes, Terminal, **App Installer = winget**...) | Microsoft Store | Store → Biblioteca → **Obtén actualitzacions** · `store updates` (Store CLI, 2026) · winget **no** actualitza la majoria d'apps instal·lades des de la Store |
| Programes de tercers | **winget** (o Chocolatey/Scoop) | `winget upgrade --all` |
| WSL (nucli de Linux) | Microsoft Store / `wsl` | `wsl --update` **només si WSL ja està instal·lat** (en un equip sense WSL, l'instal·la i activa la Plataforma de màquina virtual); a dins, `apt`/`dnf` |
| Mòduls de PowerShell | PowerShell Gallery | `Update-Module` (o `Update-PSResource` a PowerShell 7.4+) |
| Edge, WebView2, .NET, Visual C++ | Windows Update / winget | `winget upgrade --all` |

## Microsoft Store i les seves apps

Les apps de la Store (inclosa la Store mateixa i **App Installer, que és el que porta winget**) s'actualitzen
soles si està activat **Store → el teu perfil → Configuració → Actualitzacions d'aplicacions**. Si no, o
per forçar-ho:

```powershell
start ms-windows-store://downloadsandupdates   # obre «Baixades i actualitzacions»: prem «Obtén actualitzacions»
store                                          # Store CLI (Windows 11, 2026): mostra les ordres
store updates                                  # cerca i instal·la actualitzacions de les apps de la Store
```

!!! info "Per a scripts i equips gestionats (administrador)"
    Aquest mètode de gestió (MDM) demana a la Store que cerqui i instal·li actualitzacions sense obrir-la.
    Només funciona si les actualitzacions automàtiques de la Store estan activades:
    ```powershell
    Get-CimInstance -Namespace 'root\cimv2\mdm\dmmap' -ClassName 'MDM_EnterpriseModernAppManagement_AppManagement01' |
        Invoke-CimMethod -MethodName UpdateScanMethod
    ```

!!! warning "Si la Store no s'actualitza, winget tampoc"
    winget ve dins d'*App Installer*, que és una app de la Store. Amb les actualitzacions de la Store
    desactivades, winget es queda vell (i amb ell, les seves correccions de seguretat).

## Windows Server: què canvia

| | Windows 11 | Windows Server 2016 · 2019 · 2022 | Windows Server 2025 |
| --- | --- | --- | --- |
| Microsoft Store | Sí | **No** | **No** |
| winget | Sí (App Installer) | **No** (només experimental, sense suport; mai a Server Core) | Sí, amb escriptori; arriba per Windows Update |
| Windows Update | Configuració | Configuració o `sconfig` → 6 | Configuració o `sconfig` → 6; **hotpatch** amb Azure Arc |
| Firmware i controladors | Windows Update o fabricant | **Eina del fabricant**: HPE SPP/SUM, Dell DSU/OpenManage, Lenovo XClarity | Ídem |
| Fi del suport | Segons la versió | **2016: 12/1/2027** · 2019: 9/1/2029 · 2022: 14/10/2031 | 14/11/2034 |

- Als servidors, **sempre en finestra de manteniment** i amb instantània o còpia prèvia; als clústers, un node cada vegada.
- Si veus «L'organització administra alguns valors de configuració», hi ha **WSUS o GPO**: mira
  `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate` (`WUServer`) abans de forçar res.
- La gestió fora de banda (**iLO, iDRAC, XCC, IPMI**) també té firmware i sol ser el més exposat: xarxa
  de gestió aïllada i firmware al dia. Els iLO 4 (ProLiant Gen8/Gen9) són d'una generació que HPE ja no
  manté: no els exposis mai a la xarxa d'usuaris ni a Internet.

## winget, a fons

`winget` ve amb *App Installer* (des de la 1.28, la versió de winget i la d'App Installer coincideixen).

```powershell
winget upgrade                                 # què hi ha pendent
winget upgrade --all --include-unknown         # tot, també el que winget no sap quina versió té
winget upgrade --id Mozilla.Firefox --exact    # un de concret
winget pin add --id Oracle.JavaRuntimeEnvironment   # no tocar aquest (cal una versió concreta)
winget pin list
winget export -o apps.json ; winget import -i apps.json   # inventari i reinstal·lació
winget source update                           # si diu que falla la font
```

!!! warning "El que winget no fa"
    - Les apps instal·lades **només per a l'usuari** s'actualitzen des de la sessió d'aquell usuari.
    - Si el programa té un actualitzador propi actiu, de vegades winget i ell competeixen: deixa'n un.
    - `--include-unknown` pot **reinstal·lar** versions iguals: prova-ho primer sense l'opció.

## Windows Update des del terminal

```powershell
# Només llegir (sense mòduls externs): què falta
$s = (New-Object -ComObject Microsoft.Update.Session).CreateUpdateSearcher()
$s.Search("IsInstalled=0 and IsHidden=0").Updates | Select-Object Title

# Amb el mòdul de la comunitat PSWindowsUpdate (PowerShell Gallery), com a administrador
Install-Module PSWindowsUpdate -Scope AllUsers        # la primera vegada
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned -Force   # només aquesta finestra
Get-WindowsUpdate -MicrosoftUpdate                     # què falta (inclou Office i altres productes)
Install-WindowsUpdate -MicrosoftUpdate -NotCategory 'Drivers' -AcceptAll -IgnoreReboot
# -NotCategory 'Drivers': controladors i firmware, a banda i amb els avisos de firmware
# -IgnoreReboot: no reinicia sol; reinicia tu quan hagis desat la feina

# A Server Core: sconfig → opció 6 (Instal·lar actualitzacions)
```

## El que és difícil o poc conegut

- **Reinici pendent**: mentre no reinicies, l'actualització no protegeix. L'[script d'inventari](../laboratoris/lab3-windows.md)
  mira les claus `RebootPending` i `RebootRequired`.
- **Secure Boot 2023**: els certificats del 2011 van caducar (KEK i CA UEFI el juny del 2026, el de
  Windows l'octubre). Comprova-ho (consola d'administrador):

    ```powershell
    [Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI db).Bytes) -match 'Windows UEFI CA 2023'
    [Text.Encoding]::ASCII.GetString((Get-SecureBootUEFI KEK).Bytes) -match 'KEK 2K CA 2023'
    ```

    Si surt `False`, mira [Firmware i Secure Boot](../especialistes/firmware.md).
- **Hotpatch**: pedaços de seguretat sense reiniciar a Windows 11 Enterprise (amb Autopatch, activat
  per defecte des del maig del 2026) i a Windows Server 2025 amb Azure Arc. Continua havent-hi un
  reinici trimestral de «línia de base».
- **WSUS està en desús** (anunciat el setembre del 2024): continua funcionant a Server 2025, però
  Microsoft empeny cap a Intune/Autopatch per als clients i Azure Update Manager per als servidors.
- **Server 2019/2022 → 2025** ja es pot fer des de Windows Update (opció des del maig del 2026).
- **Eines del fabricant** per a BIOS i controladors: Dell Command | Update (`dcu-cli /applyUpdates`),
  Lenovo System Update / Thin Installer, HP Image Assistant. Moltes BIOS arriben també per
  *Actualitzacions opcionals*.
- **Office**: si `UpdatesEnabled=False` a `HKLM\SOFTWARE\Microsoft\Office\ClickToRun\Configuration`,
  Office no s'actualitza mai.
- **Windows 10**: només rep pedaços amb **ESU** (particulars fins al 12/10/2027; a l'EEE cal iniciar
  sessió amb compte Microsoft).

## Directives (empresa o aula)

| Què | On |
| --- | --- |
| Ajornar qualitat/característica, terminis, hores actives | GPO *Windows Update → Administra les actualitzacions que s'ofereixen des de Windows Update* o Intune |
| Excloure controladors | `ExcludeWUDriversInQualityUpdate` (aleshores te n'encarregues tu) |
| Servidor WSUS | `WUServer` / `WUStatusServer` |
| Fixar la versió de destinació | `TargetReleaseVersionInfo` = `25H2` (no et quedis en una de morta) |

## Autoavaluació

??? question "1. Amb `winget upgrade --all` queden al dia les apps de la Microsoft Store?"
    No del tot: winget actualitza els programes de tercers, però la majoria d'apps instal·lades des de la
    Store s'actualitzen des de la Store («Obtén actualitzacions») o amb `store updates`.

??? question "2. Com saps si un Windows té el certificat *Windows UEFI CA 2023*?"
    Amb `Get-SecureBootUEFI db` en una consola d'administrador, buscant el text del certificat.

??? question "3. Per què és mala idea fixar `TargetReleaseVersionInfo` a 24H2 en un equip Pro?"
    Perquè 24H2 Home/Pro no té suport des del 13/10/2026: l'equip deixaria de rebre actualitzacions de seguretat.
