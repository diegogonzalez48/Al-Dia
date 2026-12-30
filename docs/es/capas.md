# 🟡 El mapa de las capas

!!! abstract "En 1 minuto"
    «Actualizar el sistema» solo cubre una o dos capas de las doce que hay en un equipo. Cada capa
    tiene **su propio canal** de actualización, y lo que no tiene canal (un AppImage, un `pip install`
    como root, un binario descargado) **no se actualiza nunca** si nadie se acuerda.

## Las doce capas

[![Las doce capas, con las que se actualizan solas y las que no](../assets/images/es/doce-capas.svg){ width="800" loading=lazy }](../assets/images/es/doce-capas.svg)

| # | Capa | Ejemplos | ¿Se actualiza sola? |
| --- | --- | --- | --- |
| 1 | **Firmware** | BIOS/UEFI, microcódigo de la CPU, SSD, Thunderbolt, BMC/IPMI, módem del móvil | Rara vez. `fwupd`, Windows Update (algunos fabricantes) o la herramienta del fabricante |
| 2 | **Claves y certificados de arranque** | Secure Boot: `db`, `dbx`, `KEK` (certificados de 2023) | Windows Update / `fwupd`, si el fabricante lo permite |
| 3 | **Núcleo** | Linux, Windows, XNU | Sí, pero **solo actúa al reiniciar** (salvo Livepatch/kpatch/hotpatch) |
| 4 | **Sistema base** | `apt`, `dnf`, Windows Update, `softwareupdate` | Sí, si está configurado |
| 5 | **Componentes del sistema por separado** | Defender, Google Play system update, XProtect, WebView, Edge | Sí, por su canal propio |
| 6 | **Tiendas** | Microsoft Store, App Store, Google Play, **Galaxy Store**, Snap Store, Flathub | Normalmente sí, cada una por separado |
| 7 | **Gestores de paquetes de terceros** | `winget`, Chocolatey, Scoop, Homebrew, `mas` | **No**: hay que lanzarlos |
| 8 | **Repositorios añadidos** | PPA, EPEL, COPR, repos de Docker, Microsoft, Google | Sí con `apt`/`dnf`, pero cada uno es una **cadena de suministro** más |
| 9 | **Gestores de lenguaje** | `pip`, `pipx`, `uv`, `npm -g`, `cargo`, `gem`, `go install`, `composer` | **No** |
| 10 | **Aplicaciones autoactualizables** | Chrome, Firefox, Zoom, apps con Sparkle (Mac), Office (Click-to-Run) | Sí, *si el usuario tiene permisos* y el servicio está activo |
| 11 | **Sueltos** | AppImage, binarios en `/opt` o `C:\Tools`, extensiones del navegador y del editor, plugins | **No**, o depende de cada uno |
| 12 | **Imágenes y plantillas** | Imágenes Docker, *boxes* de Vagrant, plantillas de VM, ISO de instalación, imagen de despliegue | **No**: se **reconstruyen** |

Y fuera del ordenador: **router, conmutadores, puntos de acceso, impresoras, cámaras, TV, NAS**,
relojes, auriculares... cada uno con su firmware.

## Las tres preguntas para cada capa

1. **¿Qué hay?** (inventario) — sin lista no hay parche.
2. **¿Por dónde se actualiza?** (canal) — y si no tiene canal, ¿lo sustituyo por algo que sí lo tenga?
3. **¿Cómo sé que ha funcionado?** (verificación) — versión, reinicio, registro.

[![Inventario, canal, actualizar, reiniciar y verificar](../assets/images/es/cinco-pasos.svg){ width="800" loading=lazy }](../assets/images/es/cinco-pasos.svg)

## Errores típicos

- Pensar que `apt upgrade` actualiza los **snaps** o los **flatpaks** (no).
- Pensar que Windows Update actualiza los programas instalados con un `.exe` de una web (no; usa `winget`).
- `sudo pip install ...` en Linux: mezcla paquetes con los del sistema y nadie los actualiza. Usa
  `pipx`, `uv` o un entorno virtual.
- Imágenes Docker antiguas: reiniciar el contenedor **no** actualiza nada; hay que bajar la imagen
  nueva y recrearlo.
- Móvil Samsung: actualizar Google Play y olvidarse de **Galaxy Store**.
- Instalar el parche y **no reiniciar**.

## Autoevaluación

??? question "1. ¿Qué tres capas *no* se actualizan nunca solas?"
    Gestores de lenguaje (pip, npm...), sueltos (AppImage, binarios) e imágenes/plantillas (se reconstruyen).

??? question "2. ¿Por qué un repositorio añadido es un riesgo aunque se actualice con apt?"
    Porque añade otra organización con capacidad de instalar software como root: su clave, su
    seguridad y su continuidad pasan a ser tu problema.
