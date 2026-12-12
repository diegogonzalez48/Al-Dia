# 🟡 macOS

!!! abstract "En 1 minuto"
    En un Mac, el firmware viene **dentro** de las actualizaciones de macOS. Activa las
    **respuestas de seguridad y archivos del sistema** (XProtect y las mejoras en segundo plano), revisa
    la App Store y no olvides las apps que se actualizan por su cuenta (Homebrew, Microsoft AutoUpdate,
    apps con Sparkle). macOS 27 Golden Gate salió el 14/9/2026 y **macOS 26 Tahoe es el último para Intel**.

## Las capas de un Mac

| Capa | Canal | Orden |
| --- | --- | --- |
| macOS + firmware (Apple silicon y chip T2) | Actualización de software | `softwareupdate --list` · `sudo softwareupdate --install --all --restart` |
| **Mejoras de seguridad en segundo plano** (desde macOS 26.1) | Automático; versiones tipo «26.3.1 (a)» | Ajustes → General → Actualización de software → ⓘ |
| XProtect, listas de bloqueo, MRT (*archivos del sistema*) | Automático en segundo plano | `softwareupdate --background` |
| Herramientas de línea de órdenes de Xcode | Actualización de software | `softwareupdate --list` (aparecen como *Command Line Tools*) |
| Apps de la App Store | App Store | `mas outdated` · `mas upgrade` (con [mas](https://github.com/mas-cli/mas)) |
| Homebrew | `brew` | `brew update && brew upgrade && brew upgrade --cask --greedy` |
| Microsoft Office | Microsoft AutoUpdate | `msupdate --list` · `msupdate --install` |
| Apps con su propio actualizador (Sparkle, Chrome, Zoom...) | Cada app | Menú de la app → Buscar actualizaciones |
| Accesorios: AirPods, teclados, Studio Display | Automático con el Mac/iPhone cerca | Información del sistema |

## Desde la terminal

```bash
softwareupdate --list                        # qué hay
sudo softwareupdate --install --all --restart
softwareupdate --list-full-installers        # instaladores completos disponibles
softwareupdate --fetch-full-installer --full-installer-version 27.2   # para una USB de instalación
sw_vers                                      # versión y compilación
```

## Script de inventario

```bash title="scripts/macos/inventario-macos.sh"
--8<-- "scripts/macos/inventario-macos.sh"
```

## Lo difícil o poco conocido

- **Apple no publica fechas de fin de soporte.** En la práctica parchea la versión actual y las dos
  anteriores (hoy: 27, 26 y 15); Sonoma (14) está en su fase final.
- **No todos los parches llegan a las versiones anteriores**: Apple dice que solo la versión más reciente
  tiene *todas* las correcciones. Quedarse en una anterior es asumir algo de riesgo.
- **Mac Intel**: Golden Gate ya no los admite. Cuando Tahoe deje de recibir parches (previsiblemente
  hacia 2028), quedan sin soporte: planifica la renovación o instala Linux.
- **Homebrew `--greedy`**: sin esta opción, `brew upgrade --cask` se salta las apps que dicen
  «me actualizo yo»; si su actualizador está roto, se quedan viejas.
- **Gestión (MDM)**: con un MDM y *Declarative Device Management* se puede **exigir** una versión con
  fecha límite.
- **Copia antes de cambiar de versión mayor**: Time Machine.

## Autoevaluación

??? question "1. ¿Dónde se actualiza el firmware de un Mac con Apple silicon?"
    Dentro de las actualizaciones de macOS; no hay una herramienta aparte.

??? question "2. ¿Qué ajuste no debes desactivar nunca en Actualización de software?"
    «Instalar respuestas de seguridad y archivos del sistema».

??? question "3. ¿Qué hace `--greedy` en Homebrew?"
    Incluye los *casks* que se autoactualizan, para que Homebrew también los actualice.
