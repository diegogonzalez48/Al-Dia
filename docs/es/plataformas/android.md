# 🟡 Android

!!! abstract "En 1 minuto"
    Un Android tiene **cuatro canales** de actualización independientes: el **parche de seguridad** del
    fabricante, la **actualización del sistema de Google Play** (módulos Mainline), los **servicios de
    Google Play** y las **apps** de Google Play. Mira el nivel de parche: si tiene más de tres meses,
    algo falla. Android 17 salió en junio de 2026.

## Los cuatro canales (y alguno más)

| Canal | Quién lo publica | Dónde verlo |
| --- | --- | --- |
| **Parche de seguridad de Android** (nivel AAAA-MM-DD) | El fabricante, a partir del boletín de Google | Ajustes → Seguridad y privacidad → Sistema y actualizaciones → Actualización de seguridad |
| **Parche del fabricante** (*vendor*) | Fabricante y fabricante del chip (Qualcomm, MediaTek, Samsung Exynos) | Ajustes → Acerca del teléfono (o por ADB) |
| **Actualización del sistema de Google Play** (Project Mainline) | **Google**, directamente, para todos | Ajustes → Seguridad y privacidad → Sistema y actualizaciones → Actualización del sistema de Google Play |
| **Servicios de Google Play** y Play Store | Google, en segundo plano | Ajustes → Apps → Servicios de Google Play |
| **Apps** (incluido Chrome y Android System WebView) | Google Play | Play Store → Gestionar apps y dispositivo |
| Tienda del fabricante (Galaxy Store...) | Fabricante | Su propia app |
| Versión mayor (16 → 17) | Fabricante | Actualización de software |

## Cómo publica Google los parches (desde 2025)

Google cambió a un sistema **basado en el riesgo**: cada mes solo publica lo **grave y explotado**, y
el grueso de las correcciones llega **por trimestres**. Por eso hay boletines mensuales casi vacíos y
otros con más de cien fallos. Consecuencias:

- Un móvil con parche de hace **un mes** puede estar bien; uno con parche de hace **más de un trimestre**, no.
- Los fallos en módulos Mainline (multimedia, DNS, Wi-Fi, certificados...) los corrige **Google** para
  todos con la actualización del sistema de Google Play, aunque el fabricante no publique nada.
- El boletín de septiembre de 2026 cubre **Android 14, 15, 16 y 17**: el 13 y anteriores ya no tienen parches.

## Comprobarlo por ADB (nivel 3)

```bash title="scripts/android/comprueba-android.sh"
--8<-- "scripts/android/comprueba-android.sh"
```

## Lo difícil o poco conocido

- **Verificación de desarrolladores** (2026): desde el 30/9/2026, en Brasil, Indonesia, Singapur y
  Tailandia, los Android certificados solo instalan o **actualizan** apps de desarrolladores verificados;
  en 2027 se extiende a todo el mundo. Las no registradas se pueden instalar con ADB o con el «flujo
  avanzado». Afecta a apps de F-Droid o instaladas a mano: **comprueba que siguen recibiendo actualizaciones**.
- **APK instalados a mano** no se actualizan solos. Usa una tienda (F-Droid, Obtainium para releases de
  GitHub) o quítalos.
- **«Instalar apps desconocidas»** es un permiso **por app**: el navegador o el gestor de archivos con
  ese permiso son una puerta. Revísalo en Ajustes → Apps → Acceso especial.
- **Google Play Protect** analiza las apps, pero no sustituye al parche.
- **Empresa (Android Enterprise)**: el MDM puede fijar una política de actualización del sistema
  (automática, ventana, aplazamiento hasta 30 días) y **periodos de congelación**.
- **ROM personalizadas** (GrapheneOS, LineageOS): dependen del código que publica Google, ahora más
  espaciado; verifica qué nivel de parche ofrecen.

## Autoevaluación

??? question "1. El parche de seguridad es de hace cinco meses, pero Google Play system update es del mes pasado. ¿Está protegido?"
    Solo en parte: los módulos Mainline sí, pero el núcleo, los controladores y el resto del sistema no.

??? question "2. ¿Qué versiones de Android cubría el boletín de septiembre de 2026?"
    Android 14, 15, 16 y 17.

??? question "3. ¿Qué cambia la verificación de desarrolladores para una app instalada desde fuera de Play?"
    Que, en los países donde ya se aplica, si el desarrollador no está registrado no podrá instalarse
    ni actualizarse normalmente (solo con ADB o el flujo avanzado).
