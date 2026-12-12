# 🟢 Diez hábitos y receta por dispositivo

!!! abstract "En 1 minuto"
    Activa las actualizaciones automáticas en **todo**, reinicia cuando te lo pidan, instala solo
    desde tiendas o webs oficiales y, una vez al mes, dedica diez minutos a revisar lo que no se
    actualiza solo. Si un aparato ya no tiene soporte, plantéate sustituirlo.

## Los diez hábitos

1. **Automático siempre**: sistema, apps y tiendas. Lo manual se olvida.
2. **Reinicia** cuando te lo pidan. Un parche descargado pero sin reiniciar **no protege**.
3. **Solo fuentes oficiales**: la tienda del sistema, la web del fabricante o el propio menú del
   programa. Nunca un aviso dentro de una web, un correo o un SMS.
4. **El móvil, el primero**: en cuanto llegue una actualización, instálala (con batería y Wi-Fi).
5. **Revisa el router** dos veces al año: entra en su web de administración o en la app del operador.
6. **Desinstala lo que no uses**: cada programa es algo más que actualizar.
7. **Extensiones del navegador al mínimo** y solo de la tienda oficial del navegador.
8. **Copia de seguridad antes de una actualización grande** (cambio de versión del sistema).
9. **Conoce la fecha de caducidad** de tus aparatos: consulta [Ciclo de vida](ciclo-de-vida.md).
10. **Un día al mes**, diez minutos de revisión con la lista de abajo.

## Receta rápida por dispositivo

=== "Windows 11"
    1. **Configuración → Windows Update → Buscar actualizaciones**. Activa *«Obtener las actualizaciones
       más recientes en cuanto estén disponibles»* si quieres ir más rápido.
    2. **Opciones avanzadas → Recibir actualizaciones de otros productos de Microsoft** (Office, etc.).
    3. **Microsoft Store → Biblioteca → Obtener actualizaciones**.
    4. Programas instalados desde webs: abre una terminal y escribe `winget upgrade --all`.
    5. Reinicia.

=== "macOS"
    1. **Ajustes del Sistema → General → Actualización de software**.
    2. Pulsa **ⓘ** en «Actualizaciones automáticas» y activa todo, sobre todo
       **«Instalar respuestas de seguridad y archivos del sistema»**.
    3. **App Store → Actualizaciones**. Las apps descargadas de webs se actualizan desde su propio menú.

=== "iPhone / iPad"
    1. **Ajustes → General → Actualización de software → Actualizaciones automáticas**: activa todo,
       incluidas las **mejoras de seguridad en segundo plano**.
    2. **Ajustes → App Store → Actualizaciones de apps**: activado.
    3. Si te ofrece elegir entre seguir en la versión anterior o pasar a la nueva, las dos tienen
       parches durante un tiempo; no te quedes en la anterior indefinidamente.

=== "Android (Pixel y otros)"
    1. **Ajustes → Sistema → Actualización de software** (el nombre cambia según la marca).
    2. **Ajustes → Seguridad y privacidad → Sistema y actualizaciones**: ahí verás dos cosas distintas:
       la **actualización de seguridad** y la **actualización del sistema de Google Play**. Revisa las dos.
    3. **Play Store → tu foto → Gestionar apps y dispositivo → Actualizar todo**.

=== "Samsung Galaxy"
    1. **Ajustes → Actualización de software → Descargar e instalar**.
    2. **Ajustes → Seguridad y privacidad → Actualizaciones**: parche de Samsung y de Google Play.
    3. **Play Store → Actualizar todo** y **Galaxy Store → Menú → Actualizaciones** (son tiendas distintas).
    4. Activa **Ajustes → Seguridad y privacidad → Auto Blocker** (bloquea apps de fuentes desconocidas).

=== "Linux (escritorio)"
    1. Ubuntu: **Actualización de software** o `sudo apt update && sudo apt full-upgrade`.
    2. Snap y Flatpak se actualizan aparte: `sudo snap refresh` y `flatpak update`.
    3. Firmware: **Ajustes → Firmware** (GNOME) o `fwupdmgr update` (lee antes el aviso de firmware de abajo).

=== "Router, TV, consolas"
    - **Router**: web de administración (normalmente `192.168.1.1`) → Firmware / Actualización. Si es
      del operador, suele actualizarse solo; si es tuyo, hazlo tú. Cambia la contraseña de fábrica.
    - **Smart TV**: Ajustes → Soporte → Actualización de software → Automática.
    - **Consolas, impresoras, cámaras, enchufes inteligentes**: busca «actualización automática» en su app.

!!! danger "Firmware y router: la única actualización que puede dejar el aparato inservible"
    Si se corta la luz o la batería a mitad de una actualización de **BIOS/UEFI**, **router** o
    **móvil**, el aparato puede no volver a encender. Por eso:

    - **Portátil enchufado** y batería por encima del 50 %; móvil por encima del 50 % (mejor cargando).
    - **No apagues ni desenchufes** aunque parezca colgado: algunas tardan 10–20 minutos y reinician varias veces.
    - **Ten a mano la clave de recuperación de BitLocker** (o de LUKS): tras cambiar la BIOS suele pedirla.
    - Solo firmware del **fabricante y para tu modelo exacto** (y de tu región en los móviles).
    - Router: hazlo **por cable**, no por Wi-Fi, y guarda antes la configuración.
    - En el trabajo, **no lo hagas por tu cuenta**: avisa a soporte técnico.

    Más detalle en [Firmware y Secure Boot](especialistas/firmware.md). El resto de avisos (copias,
    actualizaciones falsas, llamadas de «soporte técnico», retirar un aparato) está en [Avisos](avisos.md).

## Revisión mensual (10 minutos)

- [ ] ¿Todos los equipos han reiniciado este mes?
- [ ] ¿El móvil tiene un **parche de seguridad** de hace menos de tres meses? (Ajustes → Acerca del teléfono)
- [ ] ¿Las tiendas (Play, Galaxy Store, App Store, Microsoft Store) no tienen nada pendiente?
- [ ] ¿El navegador está en su última versión? (Menú → Ayuda → Acerca de)
- [ ] ¿Alguna extensión o programa que ya no uso? → fuera.
- [ ] ¿Algún aparato cerca de su [fin de soporte](ciclo-de-vida.md)?
- [ ] Una vez al semestre: router y firmware del ordenador.

!!! warning "Señales de una actualización falsa"
    Te la ofrece una **web** o un **correo**; te mete prisa («tu equipo está infectado»); descarga un
    `.exe`, `.apk`, `.dmg` o `.js` desde el navegador; te pide permisos de accesibilidad o instalar
    «apps desconocidas». Las de verdad llegan desde **Ajustes** o desde la **tienda**.

## Autoevaluación

??? question "1. Has instalado la actualización pero no has reiniciado. ¿Estás protegido?"
    No del todo: muchos parches (núcleo, controladores, navegador) solo se aplican al reiniciar.

??? question "2. En un Android, ¿qué dos actualizaciones distintas ves en Seguridad?"
    La actualización de seguridad (del fabricante) y la actualización del sistema de Google Play.

??? question "3. ¿Por qué hay que revisar Galaxy Store si ya actualizas en Play Store?"
    Porque las apps de Samsung que vienen de Galaxy Store solo se actualizan desde esa tienda.
