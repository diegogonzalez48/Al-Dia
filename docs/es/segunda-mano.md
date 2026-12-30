# 🟢🟡 Comprar un portátil de segunda mano

!!! abstract "En 1 minuto"
    Un portátil usado puede ser una gran compra o un problema: **bloqueado por una empresa**, con la BIOS
    con contraseña, la batería muerta o el firmware sin parches. Antes de pagar, mira **tres cosas que no
    se arreglan**: que no esté bloqueado, que puedas entrar en la BIOS y que todavía reciba actualizaciones.
    Después, copia las órdenes de esta página: **no cambian nada en el disco ni en la BIOS**.

## 1. Antes de quedar o de pagar

- [ ] **Modelo exacto** (no solo «ThinkPad i5»): búscalo en la web del fabricante y mira la **fecha de la última BIOS**.
      Si lleva años sin actualizaciones, no lo compres.
- [ ] **Procesador compatible con Windows 11** (en general, Intel de 8.ª generación o Ryzen 2000 en adelante, con TPM 2.0),
      aunque vayas a usar Linux: también da idea de la edad.
- [ ] **RAM y SSD**: ¿ampliables o **soldados**? Si la RAM va soldada, se queda para siempre con la que compres.
- [ ] **Factura o justificante** de la compra original, y nombre del vendedor.
- [ ] **Precio** comparado con dos o tres reacondicionados **del mismo modelo con garantía**.
- [ ] **Cargador** original o de la potencia correcta incluido.

| Compras a... | Qué te protege en España |
| --- | --- |
| **Tienda o profesional** | Garantía legal de 3 años; en segunda mano se puede pactar menos, pero **nunca menos de 1 año** |
| **Particular** | Sin garantía legal: solo **6 meses** para reclamar **vicios ocultos** (Código Civil) |

!!! danger "No sigas si..."
    - No te dejan **encenderlo** ni entrar en la BIOS.
    - Pide la **contraseña o la cuenta** de otra persona o de una empresa.
    - El número de serie de la carcasa **no coincide** con el de la BIOS o está raspado.
    - Te meten prisa, o piden pagar **fuera de la plataforma**.

## 2. Bloqueos: lo que no se arregla

| Bloqueo | Cómo se ve | Qué hacer |
| --- | --- | --- |
| **Contraseña de supervisor de la BIOS** | Pide clave al entrar, o deja entrar pero no cambiar nada | No lo compres. En ThinkPad, la solución oficial es **cambiar la placa** |
| **Absolute / Computrace** (antirrobo en la BIOS) | *Security → Absolute Persistence* en `Enabled` o activado | Que el vendedor lo resuelva con la empresa **antes** de pagar |
| **Windows Autopilot / Intune** | Al instalar Windows **con Internet**, aparece el nombre de una empresa | Solo puede quitarlo esa empresa (o Microsoft con pruebas). Reinstalar **no** lo quita |
| **Bloqueo de activación o MDM de Apple** | Pide la cuenta de Apple del dueño, o «administración remota» | El dueño debe quitarlo delante de ti |

!!! warning "Linux no avisa de Autopilot"
    Un portátil bloqueado con Autopilot funciona con Linux sin problemas, y lo descubres años después, al
    instalar Windows o al revenderlo. Si puedes, pide que lo **restablezcan de fábrica con Internet** y mira que
    la configuración inicial no nombre a ninguna empresa.

## 3. Revisión física (10 minutos)

- [ ] **Pantalla**: fondo blanco, negro, rojo, verde y azul a pantalla completa. Busca píxeles muertos, manchas y fugas de luz.
- [ ] **Bisagras** firmes y carcasa sin grietas ni **bultos** (tapa o ratón táctil levantados = **batería hinchada**: no lo compres).
- [ ] **Teclado**: todas las teclas. **Ratón táctil** y botones.
- [ ] **Todos los puertos** con un USB de verdad; carga por **cada** USB-C; salida de vídeo; auriculares.
- [ ] **Cámara, micrófono, altavoces, wifi y Bluetooth.**
- [ ] **Ventilador** sin ruidos raros. **Suspender y despertar** dos veces.
- [ ] **Desenchúfalo**: debe seguir encendido con la batería.

## 4. Órdenes para copiar y pegar

Lleva un **USB con Ubuntu 26.04 LTS** en modo «Probar»: funciona sin tocar el disco del vendedor. Descárgalo de
[ubuntu.com](https://ubuntu.com/download/desktop) y **comprueba la huella SHA-256**. Pide permiso antes de arrancarlo.

Las pestañas de disco, calor y RAM instalan herramientas de Ubuntu: desde el USB quedan en la memoria y
desaparecen al apagar. La prueba de calor pone el procesador al máximo: hazla con el cargador enchufado.

=== "Linux: resumen"
    **Modelo, BIOS, procesador y RAM** (cuántos módulos hay y si queda una ranura libre):

    ```bash
    echo "Modelo:  $(cat /sys/class/dmi/id/sys_vendor /sys/class/dmi/id/product_version /sys/class/dmi/id/product_name 2>/dev/null | xargs)"
    echo "BIOS:    $(cat /sys/class/dmi/id/bios_version /sys/class/dmi/id/bios_date 2>/dev/null | xargs)"
    lscpu | grep -E 'Model name|^CPU\(s\):'
    free -h | grep Mem
    sudo dmidecode -t memory | grep -E '^[[:space:]]+(Size|Locator|Type|Speed|Maximum Capacity|Number Of Devices):'
    ```

    Si aparecen dos módulos, no queda ranura libre: para ampliar hay que **cambiar** uno, no añadirlo.

    **Batería** (capacidad actual frente a la de fábrica):

    ```bash
    for b in /sys/class/power_supply/BAT*; do
      for t in energy charge; do
        [ -r "$b/${t}_full_design" ] || continue
        awk -v a="$(cat "$b/${t}_full")" -v d="$(cat "$b/${t}_full_design")" -v c="$(cat "$b/cycle_count" 2>/dev/null)" \
          -v n="${b##*/}" 'BEGIN { if (d > 0) printf "%s: %d %%  (%s: %s)\n", n, 100*a/d, "ciclos", c }'
      done
    done
    ```
=== "Linux: disco"
    ```bash
    sudo apt install -y smartmontools          # en el USB en vivo no viene; necesita red
    for d in $(sudo smartctl --scan | awk '{print $1}'); do
      echo "== $d"
      sudo smartctl -a "$d" | grep -E 'Model|SMART overall|Critical Warning|Available Spare:|Percentage Used|Data Units Written|Power.On.Hours|Media and Data|Reallocated_Sector|Pending_Sector'
    done
    ```

    Al instalar, el aviso `drivedb.h ... (NOT VERIFIED)` es normal: el paquete viene firmado por Ubuntu. En un equipo
    propio queda un servicio que vigila el disco; se quita con `sudo apt remove smartmontools`.
=== "Linux: firmware"
    ```bash
    mokutil --sb-state
    mokutil --kek | grep -c 'KEK 2K CA 2023'                # 1 o más = bien; 0 = falta
    mokutil --db  | grep -c 'Microsoft UEFI CA 2023'        # 1 o más = bien; 0 = falta
    cat /sys/class/mei/mei0/fw_ver 2>/dev/null              # Intel ME (solo Intel): cuenta la 1.ª línea
    fwupdmgr refresh
    fwupdmgr get-updates --no-unreported-check              # solo mira; no pregunta por enviar informes
    ```
=== "Linux: calor y errores"
    ```bash
    journalctl -k -b -p err --no-pager | tail -20             # errores de hardware del arranque actual
    sudo apt install -y stress-ng lm-sensors
    stress-ng --cpu 0 --timeout 300s &                       # 5 minutos al máximo; se para solo
    watch -n 2 "grep MHz /proc/cpuinfo | sort -k4 -n | tail -1; sensors"   # salir con Ctrl+C
    ```

    Es normal que suba a 85–95 °C los primeros segundos y baje después: **mira el dato a partir del minuto 2**. Si está
    frío pero la velocidad (MHz) es muy baja, no está bien refrigerado: está **frenado** (modo de energía o cargador flojo).
=== "Linux: cifrado y RAM"
    ```bash
    lsblk -e7 -o NAME,TYPE,FSTYPE,SIZE,MOUNTPOINTS           # ¿sale crypto_LUKS? = cifrado
    cat /sys/class/tpm/tpm0/tpm_version_major                # 2 = TPM 2.0
    systemctl --failed --no-pager                            # 0 = ningún servicio ha fallado
    sudo apt install -y stress-ng
    stress-ng --vm 2 --vm-bytes 60% --verify --timeout 300s --metrics-brief   # escribe y relee la RAM 5 minutos
    ```

    La RAM está bien si termina con `failed: 0` y `successful run completed`. Cierra antes tus programas. Es una prueba
    rápida y parcial (solo revisa parte de la RAM libre): si el equipo se cuelga a veces, pasa **Memtest86+** una noche. El cifrado importa cuando el portátil ya es tuyo.
=== "Windows (administrador)"
    ```powershell
    # Consola de PowerShell como ADMINISTRADOR. Solo crea un informe de batería en la carpeta temporal
    Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer, Model, @{n='RAM_GB';e={[math]::Round($_.TotalPhysicalMemory/1GB)}}
    Get-CimInstance Win32_PhysicalMemory | Select-Object DeviceLocator, @{n='GB';e={$_.Capacity/1GB}}, Speed
    Get-CimInstance Win32_BIOS | Select-Object SMBIOSBIOSVersion, ReleaseDate
    Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus, @{n='GB';e={[math]::Round($_.Size/1GB)}}
    Get-PhysicalDisk | Get-StorageReliabilityCounter | Select-Object DeviceId, Wear, PowerOnHours, ReadErrorsTotal, Temperature
    powercfg /batteryreport /output "$env:TEMP\bateria.html"; Invoke-Item "$env:TEMP\bateria.html"
    Confirm-SecureBootUEFI
    Get-Tpm | Select-Object TpmPresent, TpmReady
    dsregcmd /status | Select-String 'AzureAdJoined|DomainJoined|TenantName'   # ¿pertenece a una empresa?
    cscript //nologo "$env:windir\System32\slmgr.vbs" /xpr                     # ¿Windows está activado?
    ```
=== "macOS"
    ```bash
    system_profiler SPHardwareDataType | grep -E 'Model|Chip|Processor|Memory|Activation Lock'
    system_profiler SPPowerDataType    | grep -E 'Cycle Count|Condition|Maximum Capacity'
    profiles status -type enrollment                         # las dos líneas deben decir «No»
    diskutil info disk0 | grep SMART
    fdesetup status ; csrutil status
    softwareupdate --list
    ```

!!! tip "Antes de enviar fotos o capturas"
    Tapa el **número de serie**, el **UUID** y la **MAC**. La pantalla de la BIOS los muestra, y el informe de
    batería de Windows incluye el número de serie de la batería.

## 5. Cómo leer los resultados

Los límites de batería, disco y temperatura son **orientativos**, para negociar o descartar.

| Qué | 🟢 Bien | 🟡 Negocia el precio | 🔴 Descarta o cuenta con cambiarlo |
| --- | --- | --- | --- |
| **Batería** (capacidad frente a la de fábrica) | 80 % o más | 60–80 % | Menos del 60 % o hinchada |
| **SSD**, `Percentage Used` / `Wear` | Hasta 30 % | 30–80 % | Más del 80 % |
| **SSD**, errores (`Media and Data`, sectores reasignados o pendientes) | 0 | — | Cualquier otro valor |
| **SSD**, `SMART overall` / `Critical Warning` | `PASSED` / `0x00` | — | `FAILED` u otro valor |
| **Temperatura** a plena carga, tras 2 minutos | Menos de 90 °C | 90–100 °C (limpieza y pasta térmica) | Se apaga solo |
| **BIOS** | Última del fabricante, de hace menos de un año | Hay una nueva sin instalar | El fabricante ya no publica |
| **Secure Boot** | Activado, con los certificados de 2023 | Desactivado (se activa) | No se puede cambiar: BIOS bloqueada |
| **Empresa** (`AzureAdJoined`, `DomainJoined`, MDM) | `NO` / `No` | — | `YES` / `Yes` sin explicación |

!!! note "Qué no prueban estas órdenes"
    Que salga `NO` en `dsregcmd` **no descarta Autopilot**: el registro está en los servidores de Microsoft, no
    en el portátil. Y unas horas de uso muy bajas en un equipo viejo suelen indicar un **SSD cambiado**, que no
    es malo, pero conviene preguntarlo.

## 6. Ya es tuyo: en este orden

1. **Actualiza el firmware antes de borrar Windows.** Con la herramienta del fabricante (Lenovo Vantage, Dell
   Command Update, HP Support Assistant): BIOS, SSD, Thunderbolt e **Intel ME**. Algunos fabricantes publican esos
   paquetes solo para Windows, y la **BIOS y el Intel ME suelen ir por separado**.
2. **Activa Secure Boot antes de reinstalar.** Entra en la BIOS al encender (F1 en Lenovo, F2 en Dell, F10 en HP),
   *Security → Secure Boot → On*, y guarda. No borres claves ni uses «Setup Mode». Si no vas a reinstalar y el disco ya
   está cifrado, ten antes a mano la **clave de recuperación**.
3. **Reinstala desde cero** con una imagen oficial, borrando el disco entero. Nunca te fíes del sistema que trae.
   En Linux, elige una **LTS** y marca el **cifrado del disco**: después es mucho más difícil añadirlo.
4. **Comprueba las dos cosas** en Linux: `mokutil --sb-state` debe decir `SecureBoot enabled`, y en `lsblk -f` debe
   aparecer `crypto_LUKS`. Si elegiste **ZFS cifrado**, míralo con `zfs get encryption,keystatus rpool`: debe decir
   `aes-256-gcm` (no `off`) y `available`.
5. **Actualiza el sistema** y reinicia.
6. **Firmware otra vez** con `fwupdmgr get-updates`. Si dice que tu versión es **más nueva** que la disponible, está
   bien: LVFS puede ir por detrás del fabricante. No instales la antigua.
7. Pon **contraseña de supervisor** en la BIOS. Guárdala en tu gestor de contraseñas: si la pierdes, puede costarte la placa.
8. **Guarda fuera del portátil** la clave de recuperación del cifrado y la factura.
9. Pasa el [inventario](laboratorios/lab1-inventario.md) y apunta la revisión mensual.

!!! warning "No la líes con las claves de Secure Boot"
    En la BIOS hay botones con nombres que engañan:

    | Botón | Qué hace | ¿Pulsarlo? |
    | --- | --- | --- |
    | **Secure Boot: On / Off** | Enciende o apaga la protección, sin borrar nada | Sí |
    | **Restore Factory Keys** | Vuelve a poner las claves del fabricante | Solo para reparar |
    | **Reset to Setup Mode** | **Borra la clave principal**: aunque ponga «On», ya no protege | No |
    | **Clear All Secure Boot Keys** | **Borra todas las claves** | No |

    - **¿Memtest86+ no arranca?** Pon Secure Boot en **Off**, pasa la prueba y vuelve a **On**. No toques las claves.
    - **¿`mokutil --sb-state` dice `Platform is in Setup Mode`?** Entra en la BIOS, **Restore Factory Keys**, comprueba que
      el modo pasa a **User Mode**, deja Secure Boot en **On** y guarda.
    - **Después de restaurar**, pasa `fwupdmgr refresh` y `fwupdmgr update`: vuelve una lista de bloqueo (**dbx**) antigua y
      hay que actualizarla.
    - Si el disco se desbloquea solo con el **TPM** o usas BitLocker, ten antes la **clave de recuperación**: te la puede pedir.

!!! tip "¿Ya has borrado Windows y falta un firmware que solo sale para Windows?"
    No hace falta reinstalarlo en el portátil: arranca un **Windows instalado en un SSD externo**, instala el paquete del
    fabricante para **tu modelo exacto**, reinicia y desconecta el SSD. Probado con el Intel ME de un ThinkPad L14 Gen 2.

    - Si Windows ofrece **formatear o inicializar** el disco interno, di que **no**: no entiende el cifrado de Linux y lo borrarías.
    - Ten a mano la clave del cifrado y el cargador enchufado.
    - No guardes nada privado en ese SSD si no está cifrado.
    - De vuelta en Linux, comprueba la versión con las órdenes de la pestaña de firmware.

!!! danger "Firmware: solo el de tu modelo exacto"
    Nunca instales el paquete de un modelo «casi igual», aunque tenga el mismo número de versión. Portátil
    **enchufado** y sin apagarlo a mitad. Más en [Firmware y Secure Boot](especialistas/firmware.md).

## Fuentes oficiales

- Garantía: [Consumo de la Comunidad de Madrid](https://www.comunidad.madrid/consumo/garantia-proteccion-compras)
  y [folleto de segunda mano del Centro Europeo del Consumidor (nov. 2026)](https://portal-cec.consumo.gob.es/sites/default/files/documentos/FOLLETO_COMPRAS_SEGUNDA_MANO_NOV_2026.pdf).
- BIOS bloqueada: [Lenovo, contraseña de supervisor olvidada](https://download.lenovo.com/manual/thinkpad_t14g5_t16g3_p14sg5/ug/html_en/en/What_to_do_if_you_forget_your_supervisor_password.html).
- Autopilot: [Microsoft, registro de dispositivos](https://learn.microsoft.com/en-us/autopilot/registration-overview).
- Mac: [Apple, bloqueo de activación](https://support.apple.com/es-lamr/102541).

*Revisado el 30/12/2026.*

## Autoevaluación

??? question "1. El portátil funciona perfecto con Linux. ¿Puede estar bloqueado por una empresa?"
    Sí. Autopilot solo aparece al instalar Windows con Internet, y reinstalar no lo quita.

??? question "2. Entras en la BIOS, pero todas las opciones salen en gris. ¿Qué significa?"
    Que probablemente hay una contraseña de supervisor. No lo compres si el vendedor no la quita delante de ti.

??? question "3. ¿Por qué conviene actualizar el firmware antes de borrar Windows?"
    Porque algunos fabricantes publican ciertos paquetes, como el Intel ME, solo para Windows.

??? question "4. Compras a un particular y a las dos semanas falla. ¿Tienes garantía?"
    Garantía legal, no. Puedes reclamar por vicios ocultos durante 6 meses desde la entrega.
