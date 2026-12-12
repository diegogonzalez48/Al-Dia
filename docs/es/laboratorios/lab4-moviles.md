# Lab 4 · Móviles: Android, Samsung e iPhone

| Campo | Valor |
| --- | --- |
| **Nivel** | 🟢 (parte A) · 🔴 (parte B) |
| **Objetivo** | Leer todas las capas de actualización de un móvil y decidir si es seguro seguir usándolo |
| **Equipos** | Tu móvil, o el emulador de Android Studio (Android 17) |
| **Duración** | 1 h |

## Parte A · Sin herramientas (todo el mundo)

=== "Android / Samsung"
    1. **Ajustes → Acerca del teléfono → Información de software**: versión de Android, **nivel de
       parche de seguridad** y (Samsung) versión de One UI.
    2. **Seguridad y privacidad → Sistema y actualizaciones** (o *Actualizaciones*): fecha de la
       **actualización del sistema de Google Play**.
    3. Play Store → Gestionar apps → ¿cuántas pendientes? Samsung: Galaxy Store → Actualizaciones.
    4. Busca tu modelo en la lista de soporte del fabricante. ¿Mensual, trimestral, semestral o fuera?
=== "iPhone"
    1. **Ajustes → General → Información**: versión de iOS.
    2. **Actualización de software → Actualizaciones automáticas**: ¿está todo activado, incluidas las
       mejoras de seguridad en segundo plano?
    3. App Store → tu foto → ¿actualizaciones pendientes?
    4. ¿Tu modelo admite iOS 27? (iPhone 11 o posterior).

Rellena:

| Dato | Valor | ¿Bien? |
| --- | --- | --- |
| Versión del sistema | | |
| Nivel de parche (fecha) | | ¿< 3 meses? |
| Google Play system update | | |
| Apps pendientes (todas las tiendas) | | |
| Soporte del modelo | | |
| **Veredicto**: seguir / actualizar / sustituir | | |

## Parte B · Por ADB (especialistas)

1. Activa **Opciones de desarrollador** (toca 7 veces «Número de compilación») y **Depuración USB**.
2. En el PC, con [platform-tools](https://developer.android.com/tools/releases/platform-tools):

    ```bash
    adb devices
    ./scripts/android/comprueba-android.sh
    ```

3. Compara el resultado con la parte A. ¿Coinciden los niveles de parche de Android y del fabricante?
4. **Desactiva la depuración USB y las opciones de desarrollador.**

## Comprobación

- [ ] Sé distinguir el parche de seguridad de la actualización del sistema de Google Play.
- [ ] Sé si mi modelo sigue teniendo soporte y hasta cuándo, aproximadamente.
- [ ] (Samsung) He revisado Galaxy Store y Auto Blocker.

## Retos

1. Compara dos móviles de la clase: ¿cuál está más expuesto y por qué?
2. Diseña la política de actualización de un MDM para 30 móviles de empresa (aplazamiento, ventana,
   versión mínima, qué hacer con los que salen de soporte).
