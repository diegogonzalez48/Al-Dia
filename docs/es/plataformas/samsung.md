# 🟡 Samsung Galaxy

!!! abstract "En 1 minuto"
    Además de lo que tiene cualquier Android, Samsung añade **su propia tienda** (Galaxy Store) con apps
    que **solo** se actualizan desde ahí, su propio boletín de seguridad (SMR) y planes de soporte
    distintos según el modelo: **7 años** desde el Galaxy S24; el S21 se quedó sin parches en febrero
    de 2026. One UI 9 (Android 17) se distribuye desde septiembre de 2026.

## Las capas de un Galaxy

| Capa | Dónde |
| --- | --- |
| One UI / Android + parche Samsung | Ajustes → Actualización de software → Descargar e instalar |
| Actualización del sistema de Google Play | Ajustes → Seguridad y privacidad → Actualizaciones |
| Apps de Google | Play Store → Actualizar todo |
| **Apps de Samsung** (Internet, Notes, Good Lock, teclado...) | **Galaxy Store → Menú → Actualizaciones** |
| Apps del sistema de Samsung | A veces Galaxy Store, a veces Ajustes → Apps → *app* → Información de la app en la tienda |
| Galaxy Watch y Buds | App Galaxy Wearable |
| Tablets, TV, SSD, monitores Samsung | Cada uno por su lado (SmartThings, Samsung Magician...) |

## Lo difícil o poco conocido

- **Plan de soporte por modelo**: consulta la lista oficial de [Samsung Mobile Security](https://security.samsungmobile.com/workScope.smsb).
  Los modelos pasan de mensual a **trimestral** y luego a **semestral** antes de desaparecer. El S22 ya
  está en trimestral; el S21 (excepto el FE) salió de la lista en febrero de 2026.
- **El despliegue es por país y operador**: que otro con tu modelo ya tenga One UI 9 no significa que a
  ti te vaya a llegar hoy. No instales firmware de otra región para «adelantar».
- **Auto Blocker** (Ajustes → Seguridad y privacidad): bloquea instalar apps de fuentes desconocidas,
  comandos por USB y apps maliciosas en mensajes. Actívalo.
- **Odin y firmware manual**: solo con firmware oficial y sabiendo lo que haces. Desbloquear el
  cargador de arranque quema el fusible **Knox** de forma permanente (Samsung Pay, Carpeta segura...).
- **Smart Switch** en el PC también actualiza el firmware si el teléfono no puede por OTA.
- **Empresa**: *Knox E-FOTA* permite fijar qué versión de firmware se instala y cuándo.

## Por ADB

El [script de Android](android.md#comprobarlo-por-adb-nivel-3) detecta un Samsung y muestra además el
firmware (`ro.build.PDA`), el CSC (región/operador), la versión de One UI, la de Galaxy Store y si
Auto Blocker está activo.

## Autoevaluación

??? question "1. Samsung Internet no se actualiza desde Play Store. ¿Dónde está?"
    En Galaxy Store → Menú → Actualizaciones.

??? question "2. ¿Qué significa que un modelo pase a «actualizaciones trimestrales»?"
    Que está en la recta final de su soporte: recibe parches cada tres meses y después dejará de recibirlos.
