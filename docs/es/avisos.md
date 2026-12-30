# 🟢 Avisos de seguridad antes (y después) de actualizar

!!! abstract "En 1 minuto"
    Actualizar es casi siempre lo más seguro, pero tiene **riesgos propios**: perder datos si algo
    sale mal, quedarte fuera de tu propio equipo cifrado, caer en una **actualización falsa** o recibir
    una actualización legítima que viene **comprometida**. Esta página reúne los avisos que no deben
    faltar. El del firmware está en [Diez hábitos](habitos.md) y en [Firmware](especialistas/firmware.md).

## 1. Antes de una actualización grande: copia y claves

| Aviso | Por qué |
| --- | --- |
| **Copia de seguridad** antes de cambiar de versión (Windows 25H2 → 26H2, macOS 26 → 27, Ubuntu 24.04 → 26.04, Android 16 → 17) | Si falla a mitad, la copia es lo único que salva tus datos. **Comprueba que se puede restaurar**: una copia que nunca has probado no es una copia |
| **Clave de recuperación del cifrado** guardada **fuera** del equipo: BitLocker (cuenta Microsoft, AD, Intune o impresa), FileVault, LUKS | Tras una actualización de BIOS, de arranque o del TPM, el equipo puede pedirla. Sin ella, los datos se pierden |
| **Espacio libre** (≥ 20–30 GB en un cambio de versión) y **batería/corriente** | Las actualizaciones grandes fallan o se quedan a medias sin espacio |
| **Cuentas y 2FA**: que puedas entrar en tu cuenta de Apple, Google, Microsoft o Samsung | Tras restaurar o cambiar de versión te la pedirán; si el 2FA está en ese mismo móvil, ten los códigos de respaldo |
| **No hay vuelta atrás** en móviles (anti-rollback), en versiones mayores de iOS y en muchos firmwares | Lo que se instala, se queda: por eso la copia va antes |

## 2. Actualizaciones falsas y soporte técnico falso

[![Por dónde llegan las actualizaciones de verdad y las falsas](../assets/images/es/verdadera-falsa.svg){ width="800" loading=lazy }](../assets/images/es/verdadera-falsa.svg)

Es el uso de la palabra «actualización» como **cebo**. Las de verdad llegan desde **Ajustes**, desde
la **tienda** o desde el **menú del propio programa**. Desconfía siempre de:

- Una **web** que dice que tu navegador, reproductor o Flash están desactualizados y te ofrece un botón.
- Un **SMS o correo** con un enlace para «actualizar la app del banco», de Correos o de Hacienda.
- Una **llamada** de «Microsoft», «tu operador» o «el banco» que te pide instalar **AnyDesk, TeamViewer o
  QuickSupport** para «actualizar el equipo». Ninguna empresa llama para eso: **cuelga**.
- Un `.apk` en Android, un `.exe`/`.msi`/`.js`/`.vbs` en Windows o un `.dmg`/`.pkg` en Mac que llega por
  mensajería o correo.
- Ventanas que **meten prisa** («tu equipo está infectado», «quedan 2 minutos»).

!!! tip "Si ya has caído"
    Desconecta el equipo de la red, **no** introduzcas contraseñas en él, cambia las contraseñas desde
    **otro** dispositivo, avisa al banco si diste datos de pago y pide ayuda: en España, la línea **017**
    de INCIBE (gratuita y confidencial).

## 3. Actualizaciones legítimas que salen mal (cadena de suministro)

Una actualización oficial también puede romper equipos o venir **comprometida**. Casos reales:

| Caso | Qué pasó | Lección |
| --- | --- | --- |
| **CrowdStrike** (19/7/2024) | Una actualización de contenido defectuosa del antivirus dejó en pantalla azul unos 8,5 millones de equipos Windows en todo el mundo | En empresas: **despliegue por grupos** (anillos), también para el software de seguridad |
| **xz-utils** (2024) | Un colaborador infiltrado durante años metió una puerta trasera en una biblioteca de compresión usada por SSH; se detectó justo antes de llegar a las versiones estables | Las versiones de desarrollo y *rolling* reciben antes lo bueno... y lo malo |
| **3CX** (2023) | El instalador oficial y firmado de un programa de telefonía venía con malware | La firma prueba **quién** lo publicó, no que sea seguro |
| **Gusano «Shai-Hulud»** (oleadas desde sep. 2025; «Mini Shai-Hulud» en 2026) | Cientos de paquetes de npm (y en 2026 también de PyPI y Packagist) publicados con código que robaba credenciales y se copiaba en los demás paquetes de cada víctima | En dependencias de desarrollo, **espera unos días** antes de adoptar una versión recién publicada |

Qué hacer, según el nivel:

- 🟢 **En casa**: deja las automáticas activadas. El riesgo de no actualizar es mucho mayor.
- 🟡 **Pequeña oficina**: actualiza primero **un** equipo, espera un día y después el resto.
- 🔴 **Empresa / desarrollo**: anillos de despliegue ([Proceso](especialistas/proceso.md)), periodo de
  espera para dependencias (`cooldown` de Dependabot, `minimumReleaseAge` de pnpm, `--exclude-newer` de
  uv), versiones fijadas con *hash* o *digest*, y alertas de cadena de suministro.

## 4. Scripts e instrucciones de Internet (incluidos los de este curso)

- **No ejecutes `curl ... | sudo bash`** ni comandos que no entiendes copiados de foros o vídeos.
- **Lee el script antes**: los de este curso son cortos y comentados para eso. Los de **inventario
  solo leen**; `actualiza-todo.sh` **simula** si no le pones `--aplica`.
- Descárgalos solo del repositorio oficial ([github.com/diegogonzalez48/Al-Dia](https://github.com/diegogonzalez48/Al-Dia)).
- **Nunca** desactives la comprobación de firmas (`--nogpgcheck`, `--allow-unauthenticated`,
  `[trusted=yes]`) para «hacer que funcione».
- **Repositorios y PPA** solo de fuentes oficiales: cada uno puede instalar lo que quiera como root.
- `Set-ExecutionPolicy Bypass` solo para **ese** script y esa sesión (`-ExecutionPolicy Bypass -File`), nunca de forma permanente.

## 5. Equipos de trabajo o de un centro

- **No te saltes** la gestión de la organización (WSUS/Intune, MDM, `unattended-upgrades` del centro):
  ni aplazar indefinidamente, ni instalar por tu cuenta firmware o versiones mayores.
- Servidores: **ventana de mantenimiento** anunciada, nunca en horas críticas (producción, exámenes,
  cierre de mes); en clústeres, **un nodo cada vez**; **copia de la base de datos** antes.
- Laboratorios de este curso: solo en **tus** máquinas virtuales, nunca en equipos ajenos ni en producción.

## 6. Después de actualizar

- **Reinicia** (y comprueba con el inventario que no queda reinicio pendiente).
- **Comprueba que funciona** lo importante: red, impresora, VPN, la aplicación del trabajo.
- **Revisa que la seguridad sigue igual**: antivirus activo, cortafuegos, cifrado, Secure Boot. Algunas
  actualizaciones grandes cambian ajustes de privacidad o vuelven a activar opciones.
- **Borra las instantáneas** de VM que hiciste antes (no son copias y degradan el rendimiento).

## 7. Cuando un aparato muere: retirarlo bien

Si sustituyes un equipo o un móvil sin soporte ([Ciclo de vida](ciclo-de-vida.md)), **antes de
venderlo, regalarlo o tirarlo**:

- **Copia** tus datos y comprueba que están en el equipo nuevo.
- **Cierra sesión y quita el bloqueo de activación**: *Buscar mi iPhone/Mac*, cuenta de Google
  (protección FRP), cuenta Samsung, cuenta Microsoft.
- **Restablece de fábrica** con el cifrado activado (en móviles y Mac modernos, el borrado es
  criptográfico y seguro). En discos de PC, usa el borrado seguro del fabricante o destruye el disco.
- **Desvincúlalo** de tus cuentas (lista de dispositivos de Google, Apple, Microsoft, el banco y WhatsApp).
- Llévalo a un **punto limpio** o al programa de recogida del fabricante.

¿Eres tú quien compra? Mira [qué comprobar en un portátil de segunda mano](segunda-mano.md).

## 8. Lo que te deja sin actualizaciones

- **Root, jailbreak o ROM no oficial**: a menudo bloquean las actualizaciones automáticas (y en Samsung,
  el fusible Knox no tiene vuelta atrás).
- **Saltarse los requisitos** de Windows 11 (TPM, CPU): Microsoft avisa de que esos equipos pueden no
  recibir actualizaciones.
- **Desactivar servicios** de actualización con «optimizadores» o *debloaters*.
- **Bloquear versiones** (`apt-mark hold`, `dnf versionlock`, `winget pin`, `snap refresh --hold`) y olvidarse.

## Autoevaluación

??? question "1. Te llaman de «Microsoft» porque tu equipo necesita una actualización urgente y te piden instalar AnyDesk. ¿Qué haces?"
    Colgar. Microsoft no llama para eso; las actualizaciones llegan por Windows Update.

??? question "2. ¿Qué debes tener guardado fuera del portátil antes de actualizar la BIOS?"
    La clave de recuperación de BitLocker (o del cifrado que uses).

??? question "3. ¿Por qué una empresa no instala el mismo día en todos los equipos una actualización, aunque sea oficial?"
    Porque una actualización legítima también puede fallar o venir comprometida (CrowdStrike, 3CX):
    se prueba en un grupo pequeño antes.

??? question "4. Vas a vender tu iPhone viejo. ¿Qué es lo primero tras copiar tus datos?"
    Desactivar *Buscar mi iPhone* (bloqueo de activación) y cerrar sesión, y después restablecer de fábrica.
