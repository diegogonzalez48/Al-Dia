# Al día · Al dia

**🌐 Web: <https://diegogonzalez48.github.io/Al-Dia/>**

Curso de concienciación y práctica sobre **actualizaciones**, en **castellano** y **catalán**, con tres
niveles: para todos, usuario avanzado y especialista. Cubre Windows 11/Server, Ubuntu/Debian,
AlmaLinux/RHEL, macOS, iPhone/iPad, Android y Samsung, más el firmware (Secure Boot 2023), las capas
ocultas (snap, flatpak, pip, npm, winget, Homebrew, imágenes Docker...) y un aviso de **ciclo de vida**:
sistemas con soporte, a punto de morir y muertos.

*Curs de conscienciació i pràctica sobre actualitzacions, en castellà i català, amb tres nivells.*

| Parte | Contenido |
| --- | --- |
| 🟢 Nivel 1 | Por qué actualizar, diez hábitos y receta por dispositivo, avisos de seguridad (copias, cifrado, actualizaciones falsas, cadena de suministro, retirar aparatos), ciclo de vida, qué comprobar al comprar un portátil de segunda mano |
| 🟡 Nivel 2 | Mapa de las 12 capas y una página por plataforma |
| 🟡 Virtualización | Hardware mínimo y controladores antiguos, Proxmox VE 9.3 (VM, contenedores, `pveam`), Windows 11 26H2 y Server 2025 con VirtIO, agente QEMU en VM Linux/Windows y contenedores, discos ZFS independientes (averías, bloqueos y migración), Proxmox Backup Server 4.2, TrueNAS 27 |
| 🔴 Nivel 3 | Firmware y Secure Boot, capas ocultas, proceso profesional de parcheo |
| Laboratorios | Inventario Linux, automatizar y volver atrás, Windows a fondo, móviles, Proxmox + PBS + TrueNAS |
| Anexos | Chuleta, problemas frecuentes, calendario y fuentes de avisos |

## Scripts

Todo está en [`scripts/`](scripts/) y la web lo incluye tal cual (`pymdownx.snippets`). Los de
**inventario solo leen**; `actualiza-todo.sh` simula por defecto y solo aplica con `--aplica`.

| Script | Plataforma | Qué hace |
| --- | --- | --- |
| `linux/inventario-actualizaciones.sh` | Ubuntu, Debian, AlmaLinux, RHEL, Fedora | Semáforo de todas las capas (ciclo de vida, paquetes, reinicio, Secure Boot 2023, firmware, snap, flatpak, pip, npm, Docker...) |
| `linux/actualiza-todo.sh` | Ídem | Actualiza todas las capas en orden, con registro |
| `linux/52unattended-upgrades-local` · `linux/automatic.conf` | Ubuntu · AlmaLinux | Seguridad automática con reinicio en ventana |
| `windows/Inventario-Actualizaciones.ps1` | Windows 11, Server 2016–2025 | Ciclo de vida, Windows Update, reinicio, Defender, Secure Boot 2023, BIOS, winget/Store, Office, WSL |
| `macos/inventario-macos.sh` | macOS | softwareupdate, XProtect, ajustes automáticos, App Store, Homebrew, Microsoft AutoUpdate, Sparkle |
| `proxmox/comprueba-nodo.sh` | Cualquier Linux, Proxmox VE, PBS | ¿Sirve el hardware para Proxmox VE 9, PBS 4 y TrueNAS 27? Nivel x86-64, RAID, tarjetas problemáticas; y las VM Windows (TPM, certificados 2023, agente) |
| `proxmox/comprueba-agentes.sh` | Proxmox VE 9 | Agente QEMU de cada VM (responde, versión, discos congelados, IP), hardware VirtIO y contenedores (privilegios, nesting, `.pve-ignore`) |
| `proxmox/comprueba-zfs.sh` | Proxmox VE, PBS | Salud de los pools ZFS (errores, ficheros dañados, último scrub, SMART) y VM/CT bloqueados |
| `proxmox/crea-vm-windows.sh` | Proxmox VE 9 | Crea una VM Windows 11 / Server 2025 bien configurada (simula por defecto) |
| `windows/Comprueba-VM-Proxmox.ps1` | Windows en Proxmox | VirtIO, agente QEMU, TPM, Secure Boot 2023, SSE4.2 |
| `android/comprueba-android.sh` | Android y Samsung (por ADB) | Niveles de parche, Google Play system update, servicios de Google, Galaxy Store, Auto Blocker |

```bash
git clone https://github.com/diegogonzalez48/Al-Dia.git
cd Al-Dia/scripts/linux && ./inventario-actualizaciones.sh
```

El workflow `scripts.yml` pasa ShellCheck y ejecuta los scripts en Ubuntu 26.04, AlmaLinux 10 y
Windows Server 2025 a cada cambio y el día 1 de cada mes.

## Web

Se genera con [Zensical](https://zensical.org/) a partir de `mkdocs.yml` y se publica en GitHub Pages
con cada `push` a `main`. La primera vez: **Settings → Pages → Source: GitHub Actions**.

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install --require-hashes -r requirements.txt
zensical serve          # http://127.0.0.1:8000
```

## Dibujos

Están en `docs/assets/images/es` y `docs/assets/images/ca`, y se generan con
`python3 eines/dibuixos/genera.py` (solo biblioteca estándar): cada texto se escribe una vez en cada
idioma. No se retocan a mano. La web no carga ningún script ni CDN.

## Mantenimiento

| Componente | Versión fijada | Fin de soporte |
| --- | --- | --- |
| Zensical | 0.1.8 (beta, MIT) | — |
| Python (CI) | 3.14 | 31/10/2030 |
| Runner | `ubuntu-26.04` | 29/05/2031 |
| Actions | fijadas por SHA | Node 24: 30/04/2028 |

Dependabot propone las actualizaciones de Zensical, de la herramienta de auditoría y de las actions;
`auditoria.yml` pasa `pip-audit` y revisa los enlaces (lychee).

**Contenido que caduca** (revisar cada septiembre y en cada Patch Tuesday importante): la página
*Ciclo de vida* (`docs/es/ciclo-de-vida.md` y `docs/ca/cicle-de-vida.md`), las tablas de fechas de los
scripts (`inventario-actualizaciones.sh` e `Inventario-Actualizaciones.ps1`) y la lista `SUPORT` de `eines/dibuixos/genera.py`.

Contenido: CC BY-SA 4.0 · Scripts: MIT.
