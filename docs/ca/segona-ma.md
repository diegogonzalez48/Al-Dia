# 🟢🟡 Comprar un portàtil de segona mà

!!! abstract "En 1 minut"
    Un portàtil usat pot ser una gran compra o un problema: **bloquejat per una empresa**, amb la BIOS amb
    contrasenya, la bateria morta o el firmware sense pedaços. Abans de pagar, mira **tres coses que no
    s'arreglen**: que no estigui bloquejat, que puguis entrar a la BIOS i que encara rebi actualitzacions.
    Després, copia les ordres d'aquesta pàgina: **no canvien res al disc ni a la BIOS**.

## 1. Abans de quedar o de pagar

- [ ] **Model exacte** (no només «ThinkPad i5»): busca'l al web del fabricant i mira la **data de l'última BIOS**.
      Si fa anys que no té actualitzacions, no el compris.
- [ ] **Processador compatible amb Windows 11** (en general, Intel de 8a generació o Ryzen 2000 en endavant, amb TPM 2.0),
      encara que hi vulguis Linux: també dona idea de l'edat.
- [ ] **RAM i SSD**: ampliables o **soldats**? Si la RAM va soldada, es queda per sempre amb la que compris.
- [ ] **Factura o justificant** de la compra original, i nom del venedor.
- [ ] **Preu** comparat amb dos o tres recondicionats **del mateix model amb garantia**.
- [ ] **Carregador** original o de la potència correcta inclòs.

| Compres a... | Què et protegeix a Espanya |
| --- | --- |
| **Botiga o professional** | Garantia legal de 3 anys; en segona mà se'n pot pactar menys, però **mai menys d'1 any** |
| **Particular** | Sense garantia legal: només **6 mesos** per reclamar **vicis ocults** (Codi Civil) |

!!! danger "No continuïs si..."
    - No et deixen **engegar-lo** ni entrar a la BIOS.
    - Demana la **contrasenya o el compte** d'una altra persona o d'una empresa.
    - El número de sèrie de la carcassa **no coincideix** amb el de la BIOS o està ratllat.
    - Et fan córrer, o demanen pagar **fora de la plataforma**.

## 2. Bloquejos: el que no s'arregla

| Bloqueig | Com es veu | Què cal fer |
| --- | --- | --- |
| **Contrasenya de supervisor de la BIOS** | Demana clau en entrar, o deixa entrar però no canviar res | No el compris. Als ThinkPad, la solució oficial és **canviar la placa** |
| **Absolute / Computrace** (antirobatori a la BIOS) | *Security → Absolute Persistence* en `Enabled` o activat | Que el venedor ho resolgui amb l'empresa **abans** de pagar |
| **Windows Autopilot / Intune** | En instal·lar Windows **amb Internet**, apareix el nom d'una empresa | Només ho pot treure aquesta empresa (o Microsoft amb proves). Reinstal·lar **no** ho treu |
| **Bloqueig d'activació o MDM d'Apple** | Demana el compte d'Apple del propietari, o «administració remota» | El propietari ho ha de treure davant teu |

!!! warning "Linux no avisa d'Autopilot"
    Un portàtil bloquejat amb Autopilot funciona amb Linux sense problemes, i ho descobreixes anys després, en
    instal·lar Windows o en revendre'l. Si pots, demana que el **restableixin de fàbrica amb Internet** i mira que
    la configuració inicial no anomeni cap empresa.

## 3. Revisió física (10 minuts)

- [ ] **Pantalla**: fons blanc, negre, vermell, verd i blau a pantalla completa. Busca píxels morts, taques i fuites de llum.
- [ ] **Frontisses** fermes i carcassa sense esquerdes ni **bonys** (tapa o ratolí tàctil aixecats = **bateria inflada**: no el compris).
- [ ] **Teclat**: totes les tecles. **Ratolí tàctil** i botons.
- [ ] **Tots els ports** amb un USB de veritat; càrrega per **cada** USB-C; sortida de vídeo; auriculars.
- [ ] **Càmera, micròfon, altaveus, wifi i Bluetooth.**
- [ ] **Ventilador** sense sorolls estranys. **Suspendre i despertar** dues vegades.
- [ ] **Desendolla'l**: ha de continuar engegat amb la bateria.

## 4. Ordres per copiar i enganxar

Porta un **USB amb Ubuntu 26.04 LTS** en mode «Prova»: funciona sense tocar el disc del venedor. Baixa'l
d'[ubuntu.com](https://ubuntu.com/download/desktop) i **comprova l'empremta SHA-256**. Demana permís abans d'arrencar-lo.

Les pestanyes de disc, calor i RAM instal·len eines d'Ubuntu: des de l'USB queden a la memòria i
desapareixen en apagar. La prova de calor posa el processador al màxim: fes-la amb el carregador endollat.

=== "Linux: resum"
    **Model, BIOS, processador i RAM** (quants mòduls hi ha i si queda una ranura lliure):

    ```bash
    echo "Model:   $(cat /sys/class/dmi/id/sys_vendor /sys/class/dmi/id/product_version /sys/class/dmi/id/product_name 2>/dev/null | xargs)"
    echo "BIOS:    $(cat /sys/class/dmi/id/bios_version /sys/class/dmi/id/bios_date 2>/dev/null | xargs)"
    lscpu | grep -E 'Model name|^CPU\(s\):'
    free -h | grep Mem
    sudo dmidecode -t memory | grep -E '^[[:space:]]+(Size|Locator|Type|Speed|Maximum Capacity|Number Of Devices):'
    ```

    Si apareixen dos mòduls, no queda cap ranura lliure: per ampliar cal **canviar-ne** un, no afegir-lo.

    **Bateria** (capacitat actual respecte a la de fàbrica):

    ```bash
    for b in /sys/class/power_supply/BAT*; do
      for t in energy charge; do
        [ -r "$b/${t}_full_design" ] || continue
        awk -v a="$(cat "$b/${t}_full")" -v d="$(cat "$b/${t}_full_design")" -v c="$(cat "$b/cycle_count" 2>/dev/null)" \
          -v n="${b##*/}" 'BEGIN { if (d > 0) printf "%s: %d %%  (%s: %s)\n", n, 100*a/d, "cicles", c }'
      done
    done
    ```
=== "Linux: disc"
    ```bash
    sudo apt install -y smartmontools          # a l'USB en viu no hi ve; necessita xarxa
    for d in $(sudo smartctl --scan | awk '{print $1}'); do
      echo "== $d"
      sudo smartctl -a "$d" | grep -E 'Model|SMART overall|Critical Warning|Available Spare:|Percentage Used|Data Units Written|Power.On.Hours|Media and Data|Reallocated_Sector|Pending_Sector'
    done
    ```

    En instal·lar, l'avís `drivedb.h ... (NOT VERIFIED)` és normal: el paquet ve signat per Ubuntu. En un equip
    propi queda un servei que vigila el disc; es treu amb `sudo apt remove smartmontools`.
=== "Linux: firmware"
    ```bash
    mokutil --sb-state
    mokutil --kek | grep -c 'KEK 2K CA 2023'                # 1 o més = bé; 0 = falta
    mokutil --db  | grep -c 'Microsoft UEFI CA 2023'        # 1 o més = bé; 0 = falta
    cat /sys/class/mei/mei0/fw_ver 2>/dev/null              # Intel ME (només Intel): compta la 1a línia
    fwupdmgr refresh
    fwupdmgr get-updates --no-unreported-check              # només mira; no pregunta per enviar informes
    ```
=== "Linux: calor i errors"
    ```bash
    journalctl -k -b -p err --no-pager | tail -20             # errors de maquinari de l'arrencada actual
    sudo apt install -y stress-ng lm-sensors
    stress-ng --cpu 0 --timeout 300s &                       # 5 minuts al màxim; s'atura sol
    watch -n 2 "grep MHz /proc/cpuinfo | sort -k4 -n | tail -1; sensors"   # sortir amb Ctrl+C
    ```

    És normal que pugi a 85–95 °C els primers segons i baixi després: **mira la dada a partir del minut 2**. Si està
    fred però la velocitat (MHz) és molt baixa, no està ben refrigerat: està **frenat** (mode d'energia o carregador fluix).
=== "Linux: xifratge i RAM"
    ```bash
    lsblk -e7 -o NAME,TYPE,FSTYPE,SIZE,MOUNTPOINTS           # surt crypto_LUKS? = xifrat
    cat /sys/class/tpm/tpm0/tpm_version_major                # 2 = TPM 2.0
    systemctl --failed --no-pager                            # 0 = cap servei ha fallat
    sudo apt install -y stress-ng
    stress-ng --vm 2 --vm-bytes 60% --verify --timeout 300s --metrics-brief   # escriu i rellegeix la RAM 5 minuts
    ```

    La RAM està bé si acaba amb `failed: 0` i `successful run completed`. Tanca abans els teus programes. És una prova
    ràpida i parcial (només revisa part de la RAM lliure): si l'equip es penja de tant en tant, passa **Memtest86+** una nit. El xifratge importa quan el portàtil ja és teu.
=== "Windows (administrador)"
    ```powershell
    # Consola de PowerShell com a ADMINISTRADOR. Només crea un informe de bateria a la carpeta temporal
    Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer, Model, @{n='RAM_GB';e={[math]::Round($_.TotalPhysicalMemory/1GB)}}
    Get-CimInstance Win32_PhysicalMemory | Select-Object DeviceLocator, @{n='GB';e={$_.Capacity/1GB}}, Speed
    Get-CimInstance Win32_BIOS | Select-Object SMBIOSBIOSVersion, ReleaseDate
    Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus, @{n='GB';e={[math]::Round($_.Size/1GB)}}
    Get-PhysicalDisk | Get-StorageReliabilityCounter | Select-Object DeviceId, Wear, PowerOnHours, ReadErrorsTotal, Temperature
    powercfg /batteryreport /output "$env:TEMP\bateria.html"; Invoke-Item "$env:TEMP\bateria.html"
    Confirm-SecureBootUEFI
    Get-Tpm | Select-Object TpmPresent, TpmReady
    dsregcmd /status | Select-String 'AzureAdJoined|DomainJoined|TenantName'   # pertany a una empresa?
    cscript //nologo "$env:windir\System32\slmgr.vbs" /xpr                     # el Windows està activat?
    ```
=== "macOS"
    ```bash
    system_profiler SPHardwareDataType | grep -E 'Model|Chip|Processor|Memory|Activation Lock'
    system_profiler SPPowerDataType    | grep -E 'Cycle Count|Condition|Maximum Capacity'
    profiles status -type enrollment                         # les dues línies han de dir «No»
    diskutil info disk0 | grep SMART
    fdesetup status ; csrutil status
    softwareupdate --list
    ```

!!! tip "Abans d'enviar fotos o captures"
    Tapa el **número de sèrie**, l'**UUID** i la **MAC**. La pantalla de la BIOS els mostra, i l'informe de
    bateria del Windows inclou el número de sèrie de la bateria.

## 5. Com llegir els resultats

Els límits de bateria, disc i temperatura són **orientatius**, per negociar o descartar.

| Què | 🟢 Bé | 🟡 Negocia el preu | 🔴 Descarta o compta que l'hauràs de canviar |
| --- | --- | --- | --- |
| **Bateria** (capacitat respecte a la de fàbrica) | 80 % o més | 60–80 % | Menys del 60 % o inflada |
| **SSD**, `Percentage Used` / `Wear` | Fins al 30 % | 30–80 % | Més del 80 % |
| **SSD**, errors (`Media and Data`, sectors reassignats o pendents) | 0 | — | Qualsevol altre valor |
| **SSD**, `SMART overall` / `Critical Warning` | `PASSED` / `0x00` | — | `FAILED` o un altre valor |
| **Temperatura** a plena càrrega, passats 2 minuts | Menys de 90 °C | 90–100 °C (neteja i pasta tèrmica) | S'apaga sol |
| **BIOS** | Última del fabricant, de fa menys d'un any | N'hi ha una de nova sense instal·lar | El fabricant ja no en publica |
| **Secure Boot** | Activat, amb els certificats del 2023 | Desactivat (s'activa) | No es pot canviar: BIOS bloquejada |
| **Empresa** (`AzureAdJoined`, `DomainJoined`, MDM) | `NO` / `No` | — | `YES` / `Yes` sense explicació |

!!! note "Què no proven aquestes ordres"
    Que surti `NO` a `dsregcmd` **no descarta Autopilot**: el registre és als servidors de Microsoft, no al
    portàtil. I unes hores d'ús molt baixes en un equip vell solen indicar un **SSD canviat**, que no és dolent,
    però convé preguntar-ho.

## 6. Ja és teu: en aquest ordre

1. **Actualitza el firmware abans d'esborrar Windows.** Amb l'eina del fabricant (Lenovo Vantage, Dell Command
   Update, HP Support Assistant): BIOS, SSD, Thunderbolt i **Intel ME**. Alguns fabricants publiquen aquests paquets
   només per a Windows, i la **BIOS i l'Intel ME solen anar per separat**.
2. **Activa Secure Boot abans de reinstal·lar.** Entra a la BIOS en engegar (F1 a Lenovo, F2 a Dell, F10 a HP),
   *Security → Secure Boot → On*, i desa. No esborris claus ni facis servir «Setup Mode». Si no has de reinstal·lar i el
   disc ja està xifrat, tingues abans a mà la **clau de recuperació**.
3. **Reinstal·la des de zero** amb una imatge oficial, esborrant tot el disc. No et refiïs mai del sistema que porta.
   A Linux, tria una **LTS** i marca el **xifratge del disc**: després és molt més difícil afegir-lo.
4. **Comprova les dues coses** a Linux: `mokutil --sb-state` ha de dir `SecureBoot enabled`, i a `lsblk -f` hi ha
   d'aparèixer `crypto_LUKS`. Si vas triar **ZFS xifrat**, mira-ho amb `zfs get encryption,keystatus rpool`: ha de dir
   `aes-256-gcm` (no `off`) i `available`.
5. **Actualitza el sistema** i reinicia.
6. **Firmware una altra vegada** amb `fwupdmgr get-updates`. Si diu que la teva versió és **més nova** que la
   disponible, està bé: LVFS pot anar per darrere del fabricant. No instal·lis l'antiga.
7. Posa **contrasenya de supervisor** a la BIOS. Desa-la al gestor de contrasenyes: si la perds, et pot costar la placa.
8. **Desa fora del portàtil** la clau de recuperació del xifratge i la factura.
9. Passa l'[inventari](laboratoris/lab1-inventari.md) i apunta't la revisió mensual.

!!! warning "No l'emboliquis amb les claus de Secure Boot"
    A la BIOS hi ha botons amb noms que enganyen:

    | Botó | Què fa | El premo? |
    | --- | --- | --- |
    | **Secure Boot: On / Off** | Engega o apaga la protecció, sense esborrar res | Sí |
    | **Restore Factory Keys** | Torna a posar les claus del fabricant | Només per reparar |
    | **Reset to Setup Mode** | **Esborra la clau principal**: encara que digui «On», ja no protegeix | No |
    | **Clear All Secure Boot Keys** | **Esborra totes les claus** | No |

    - **Memtest86+ no arrenca?** Posa Secure Boot en **Off**, passa la prova i torna a **On**. No toquis les claus.
    - **`mokutil --sb-state` diu `Platform is in Setup Mode`?** Entra a la BIOS, **Restore Factory Keys**, comprova que el
      mode passa a **User Mode**, deixa Secure Boot en **On** i desa.
    - **Després de restaurar**, passa `fwupdmgr refresh` i `fwupdmgr update`: torna una llista de bloqueig (**dbx**) antiga i
      cal actualitzar-la.
    - Si el disc es desbloqueja sol amb el **TPM** o fas servir BitLocker, tingues abans la **clau de recuperació**: te la pot demanar.

!!! tip "Ja has esborrat Windows i falta un firmware que només surt per a Windows?"
    No cal reinstal·lar-lo al portàtil: arrenca un **Windows instal·lat en un SSD extern**, instal·la el paquet del
    fabricant per al **teu model exacte**, reinicia i desconnecta l'SSD. Provat amb l'Intel ME d'un ThinkPad L14 Gen 2.

    - Si el Windows ofereix **formatar o inicialitzar** el disc intern, digues que **no**: no entén el xifratge de Linux i l'esborraries.
    - Tingues a mà la clau del xifratge i el carregador endollat.
    - No desis res privat en aquest SSD si no està xifrat.
    - De tornada a Linux, comprova la versió amb les ordres de la pestanya de firmware.

!!! danger "Firmware: només el del teu model exacte"
    No instal·lis mai el paquet d'un model «gairebé igual», encara que tingui el mateix número de versió. Portàtil
    **endollat** i sense apagar-lo a mitges. Més a [Firmware i Secure Boot](especialistes/firmware.md).

## Fonts oficials

- Garantia: [Consum de la Comunitat de Madrid](https://www.comunidad.madrid/consumo/garantia-proteccion-compras)
  i [fullet de segona mà del Centre Europeu del Consumidor (nov. 2026)](https://portal-cec.consumo.gob.es/sites/default/files/documentos/FOLLETO_COMPRAS_SEGUNDA_MANO_NOV_2026.pdf).
- BIOS bloquejada: [Lenovo, contrasenya de supervisor oblidada](https://download.lenovo.com/manual/thinkpad_t14g5_t16g3_p14sg5/ug/html_en/en/What_to_do_if_you_forget_your_supervisor_password.html).
- Autopilot: [Microsoft, registre de dispositius](https://learn.microsoft.com/en-us/autopilot/registration-overview).
- Mac: [Apple, bloqueig d'activació](https://support.apple.com/es-lamr/102541).

*Revisat el 30/12/2026.*

## Autoavaluació

??? question "1. El portàtil funciona perfecte amb Linux. Pot estar bloquejat per una empresa?"
    Sí. Autopilot només apareix en instal·lar Windows amb Internet, i reinstal·lar no ho treu.

??? question "2. Entres a la BIOS, però totes les opcions surten en gris. Què vol dir?"
    Que probablement hi ha una contrasenya de supervisor. No el compris si el venedor no la treu davant teu.

??? question "3. Per què convé actualitzar el firmware abans d'esborrar Windows?"
    Perquè alguns fabricants publiquen certs paquets, com l'Intel ME, només per a Windows.

??? question "4. Compres a un particular i al cap de dues setmanes falla. Tens garantia?"
    Garantia legal, no. Pots reclamar per vicis ocults durant 6 mesos des del lliurament.
