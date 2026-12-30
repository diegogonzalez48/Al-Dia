# 🟢 Ciclo de vida: vivos, por morir y muertos

!!! abstract "En 1 minuto"
    Todo sistema tiene **fecha de caducidad**. Después de esa fecha sigue funcionando, pero **no recibe
    parches**: cada fallo nuevo queda abierto para siempre. Esta página es el aviso: qué tiene soporte,
    qué lo pierde pronto y qué ya está muerto. **Estado a 12/12/2026**; revísala cada año.

!!! info "Cómo leer las fechas"
    - **Soporte principal / estándar**: parches y mejoras.
    - **Soporte extendido / ESM / ESU / ELS**: solo parches de seguridad; a menudo **de pago** o con
      condiciones.
    - **Muerto (EOL)**: ningún parche. Un equipo así se aísla de la red o se sustituye.
    - Apple **no publica fechas**: en la práctica parchea la versión actual y las dos anteriores.

## 🟢 Con soporte

[![Año de fin de soporte de los sistemas principales](../assets/images/es/linea-soporte.svg){ width="800" loading=lazy }](../assets/images/es/linea-soporte.svg)

| Sistema | Fin del soporte | Notas |
| --- | --- | --- |
| Windows 11 **26H2** | ~oct. 2028 (Home/Pro) · ~oct. 2029 (Enterprise/Education) | Versión actual desde el 29/9/2026, llega como paquete de habilitación desde 24H2/25H2 |
| Windows 11 **25H2** | 12/10/2027 (Home/Pro) · 10/10/2028 (Enterprise/Education) | |
| Windows 11 **26H1** | — | Solo equipos nuevos con Snapdragon X2; no pasa a 26H2 |
| Windows 11 **Enterprise LTSC 2024** | 9/10/2029 (IoT: 2034) | |
| Windows **Server 2025** | 13/11/2029 principal · 14/11/2034 extendido | Hotpatch con Azure Arc |
| Windows **Server 2022** | 14/10/2031 extendido | El principal acabó el 13/10/2026 |
| Windows **Server 2019** | 9/1/2029 extendido | |
| **Microsoft 365 Apps** · **Office LTSC 2024** | sin fecha · 9/10/2029 | |
| **Ubuntu 26.04 LTS** | 2031 estándar · 2036 con Ubuntu Pro | Gratis para 5 equipos personales |
| **Ubuntu 24.04 LTS** | 2029 estándar · 2034 con Ubuntu Pro | |
| **Debian 13** «trixie» | ~ago. 2028 · LTS hasta jun. 2030 | |
| **AlmaLinux / Rocky / RHEL 10** | mayo 2035 | 10.3 publicada el 16/11/2026 |
| **AlmaLinux / Rocky / RHEL 9** | mayo 2032 | |
| **AlmaLinux / Rocky / RHEL 8** | mayo 2029 | |
| **macOS 27** Golden Gate · **26** Tahoe · **15** Sequoia | sin fecha (Apple) | 26 es el último para Intel; 15 solo recibe seguridad |
| **iOS / iPadOS 27** | sin fecha | iPhone 11 y posteriores |
| **Android 17 · 16 · 15 · 14** | según fabricante | Las versiones que cubre el boletín de Google (sep. 2026) |
| **Samsung Galaxy S24 y posteriores** · **Pixel 8 y posteriores** | 7 años desde el lanzamiento | |
| **Proxmox VE 9** | por anunciar | |

## 🟡 Por morir (próximos 18 meses)

| Sistema | Muere | Qué hacer |
| --- | --- | --- |
| **Windows Server 2016** | 12/1/2027 | Migrar a 2025 (ya se puede desde Windows Update en 2019/2022) |
| **Windows 10 Enterprise LTSC 2021** | 12/1/2027 | LTSC 2024 |
| **Galaxy S22** y **S21 FE** | ~feb. 2027 (ya en actualizaciones trimestrales) | Planificar el cambio |
| **Node.js 22** | 30/4/2027 | Node 24 LTS |
| **Ubuntu 22.04 LTS** | soporte estándar: 2027 | Pasar a 24.04/26.04 o activar Ubuntu Pro |
| **CentOS Stream 9** | ~mayo 2027 | Stream 10 o AlmaLinux/Rocky |
| **Windows 10** con **ESU** para particulares | 12/10/2027 | Windows 11 o Linux; en el EEE exige iniciar sesión con cuenta Microsoft |
| **Windows 11 25H2** Home/Pro | 12/10/2027 | Aceptar 26H2 |
| **Python 3.11** | oct. 2027 | 3.13 o 3.14 |
| **macOS 14** Sonoma | en su fase final (Apple no avisa) | Subir de versión si el Mac lo permite |

## 🔴 Muertos (histórico)

| Sistema | Murió | Comentario |
| --- | --- | --- |
| Windows XP | 8/4/2014 | WannaCry (2017) obligó a publicar un parche excepcional |
| Windows Vista | 11/4/2017 | |
| Windows 7 | 14/1/2020 | ESU de pago hasta ene. 2023 |
| Windows 8.1 | 10/1/2023 | |
| **Windows 10** (22H2) | **14/10/2025** | Solo con ESU o en ediciones LTSC |
| Windows 11 21H2 · 22H2 · 23H2 (Home/Pro) | 2023 · 2024 · 11/11/2025 | |
| **Windows 11 24H2** Home/Pro | **13/10/2026** | Enterprise/Education hasta el 12/10/2027 |
| **Windows 11 SE** | **oct. 2026** | El sistema de portátiles escolares |
| Windows Server 2003 · 2008/R2 | 14/7/2015 · 14/1/2020 | |
| Windows Server 2012/R2 | 10/10/2023 | El último año de ESU acabó el 13/10/2026 |
| Office 2013 · 2016 · 2019 | 11/4/2023 · 14/10/2025 · 14/10/2025 | Exchange 2016/2019 también el 14/10/2025 |
| **Office 2021** / LTSC 2021 | **13/10/2026** | Sin ESU |
| Internet Explorer 11 · Adobe Flash | 15/6/2022 · 31/12/2020 | Siguen apareciendo en equipos industriales |
| Ubuntu 18.04 · 20.04 | 2023 · 2025 (estándar) | Solo con Ubuntu Pro |
| Ubuntu 24.10 · 25.04 · 25.10 | 2025 · 2026 · jul. 2026 | Las intermedias duran 9 meses |
| CentOS 8 · CentOS 7 · CentOS Stream 8 | 31/12/2021 · 30/6/2024 · 31/5/2024 | Origen de AlmaLinux y Rocky |
| RHEL 7 | 30/6/2024 | ELS de pago hasta 2028 |
| Debian 10 · Debian 11 (LTS) | 30/6/2024 · 31/8/2026 | Debian 12 acabó la seguridad normal en jun. 2026 (LTS hasta 2028) |
| **Proxmox VE 8** | **ago. 2026** | Proxmox VE 7: jul. 2024 |
| macOS 12 Monterey · 13 Ventura | 2024 · 2025 | Apple publicó en 2026 algún parche excepcional para versiones muy antiguas |
| Android 13 y anteriores | — | Fuera del boletín de seguridad de Google |
| Galaxy S21 / S21+ / S21 Ultra | feb. 2026 | Último parche: enero de 2026 |
| Python 3.9 · 3.10 | oct. 2025 · oct. 2026 | |
| Node.js 18 · 20 | abr. 2025 · 30/4/2026 | |
| PHP 8.1 · **8.2** | 31/12/2025 · **31/12/2026** | Pasar a 8.4 o 8.5 |
| **.NET 8** (LTS) · **.NET 9** | **10/11/2026** | Windows Update instala aún el último parche (8.0.34); pasar a **.NET 10 LTS** (hasta nov. 2028) |
| Visual C++ 2005 · 2008 · 2010 Redistributable | 2016 · 2018 · 2020 | Los dejan instalados programas antiguos; si nada los usa, desinstálalos |

!!! warning "Un equipo muerto no se «arregla» actualizando"
    Por muchas veces que pulses *Buscar actualizaciones*, no llegará nada. Opciones, de mejor a peor:
    **sustituirlo**, **cambiar de sistema** (p. ej. un Linux con soporte), **pagar soporte extendido**
    si existe, o **aislarlo** (sin Internet, en una red separada) y documentar el riesgo.

## Dónde comprobar una fecha

- [endoflife.date](https://endoflife.date/) — base de datos abierta con cientos de productos.
- [Microsoft Lifecycle](https://learn.microsoft.com/es-es/lifecycle/) y
  [Windows release health](https://learn.microsoft.com/es-es/windows/release-health/).
- [Ubuntu release cycle](https://ubuntu.com/about/release-cycle) · [AlmaLinux](https://wiki.almalinux.org/release-notes/) · [Debian](https://wiki.debian.org/LTS).
- [Samsung Security Updates](https://security.samsungmobile.com/workScope.smsb) (lista de modelos con soporte).
- [Android Security Bulletins](https://source.android.com/docs/security/bulletin) (versiones cubiertas).
- [Apple security releases](https://support.apple.com/es-es/100100).

Los scripts de inventario del curso **avisan** si el sistema está caducado:
[Linux](laboratorios/lab1-inventario.md), [Windows](laboratorios/lab3-windows.md) y [macOS](plataformas/macos.md).

## Autoevaluación

??? question "1. Un portátil con Windows 11 23H2 Home dice «Tu dispositivo está actualizado». ¿Lo está?"
    No: 23H2 Home/Pro murió el 11/11/2025 (y 24H2 el 13/10/2026). Hay que pasar a 25H2 o 26H2.

??? question "2. ¿Qué diferencia hay entre soporte estándar y ESM/ESU?"
    El extendido solo da parches de seguridad y suele ser de pago o con condiciones.

??? question "3. ¿Qué haces con un equipo industrial que solo funciona con Windows 7?"
    Aislarlo de la red (o en una red segmentada sin Internet), documentar el riesgo y planificar su sustitución.
