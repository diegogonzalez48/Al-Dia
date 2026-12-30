# Al día: curso de actualizaciones

Casi todos los ataques que salen en las noticias entran por algo que **ya tenía parche**. Este curso
enseña a mantener al día *todo* lo que hay en un equipo, no solo «el sistema»: el firmware, las tiendas
de aplicaciones, los paquetes de Python, las extensiones del navegador, el router, el móvil...

!!! abstract "En una frase"
    Actualizar es **cerrar puertas que otros ya saben abrir**. Lo que no se actualiza solo, alguien
    tiene que saber que existe, y lo que ya no tiene soporte hay que sustituirlo.

## Tres niveles, un mismo curso

| Nivel | Para quién | Qué consigues | Tiempo |
| --- | --- | --- | --- |
| 🟢 **1 · Para todos** | Cualquier persona con un móvil o un ordenador | Entender el riesgo, crear diez hábitos y saber dónde está el botón de actualizar en cada aparato | 1 h |
| 🟡 **2 · Usuario avanzado** | Quien ayuda a familia o compañeros, soporte técnico | Conocer todas las capas de cada plataforma y las órdenes para revisarlas | 4–6 h |
| 🔴 **3 · Especialista** | Administradores de sistemas y ciberseguridad | Firmware y Secure Boot, capas ocultas, proceso de parcheo profesional, laboratorios y scripts | 8–12 h |

```text
 🟢 Por qué ─► Hábitos ─► Avisos ─► Ciclo de vida ─► Segunda mano
                              │
 🟡 Mapa de capas ─► Windows · Ubuntu · AlmaLinux · macOS · iPhone · Android · Samsung
                              │
 🟡 Virtualización ─► Hardware · Proxmox VE · Windows en Proxmox · PBS · TrueNAS
                              │
 🔴 Firmware ─► Capas ocultas ─► Proceso ─► Laboratorios 1–5
```

!!! tip "Cómo usar la web"
    - Cada página empieza con un recuadro **«En 1 minuto»** y acaba con una **autoevaluación**.
    - Las órdenes de cada sistema van en **pestañas**. Copia con el botón de la esquina.
    - Los scripts están en la carpeta [`scripts/`](https://github.com/diegogonzalez48/Al-Dia/tree/main/scripts)
      del repositorio, y la web los muestra **tal cual**: lo que ves es lo que ejecutas.
    - Los scripts de **inventario solo leen**: no cambian nada. Puedes ejecutarlos sin miedo.

## Qué ha cambiado en 2026 (y por qué este curso no es de 2020)

- Los **certificados de Secure Boot de 2011 caducaron** en junio y octubre de 2026. El equipo sigue
  arrancando, pero sin los de 2023 deja de recibir correcciones del arranque. → [Firmware](especialistas/firmware.md)
- **Windows 10** sin soporte desde octubre de 2025 (ESU gratuito para particulares hasta el 12/10/2027) y
  **Windows 11 24H2 Home/Pro** sin soporte desde el 13/10/2026. → [Ciclo de vida](ciclo-de-vida.md)
- **Android** publica casi todos los parches por trimestres y, desde el 30/9/2026, empieza a exigir
  desarrolladores verificados también fuera de Google Play. → [Android](plataformas/android.md)
- **Apple** sustituyó las «respuestas rápidas de seguridad» por las **mejoras de seguridad en segundo
  plano** y macOS 26 Tahoe es el último para Mac con Intel. → [macOS](plataformas/macos.md)
- **Ubuntu 26.04 LTS** trae `sudo-rs` y coreutils en Rust, y **AlmaLinux 10.3** salió el 16/11/2026.

*Autor: Diego González · Licencia del contenido: CC BY-SA 4.0 · Estado revisado el 14/12/2026.*
