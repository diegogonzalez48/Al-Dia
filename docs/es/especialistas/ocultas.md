# 🔴 Capas ocultas: pip, npm, snap, flatpak y compañía

!!! abstract "En 1 minuto"
    Todo lo que se instala **fuera del gestor del sistema** es responsabilidad tuya: nadie lo
    actualizará. Inventaría con los scripts del curso, sustituye lo que no tiene canal y evita
    instalar como root con `pip` o `npm`.

## Formatos universales de Linux

| Formato | Ver | Actualizar | Notas |
| --- | --- | --- | --- |
| **Snap** | `snap list` · `snap refresh --list` | `sudo snap refresh` | Se actualiza solo 4 veces al día. `snap refresh --hold=72h` aplaza; `snap refresh --hold` sin plazo es peligroso. `snap list --all` muestra revisiones antiguas para `snap revert` |
| **Flatpak** | `flatpak list` · `flatpak remote-ls --updates` | `flatpak update` | Hay instalación de **sistema** y de **usuario** (`--user`): se actualizan por separado. `flatpak uninstall --unused` quita runtimes huérfanos (a menudo caducados) |
| **AppImage** | `find ~ -name '*.AppImage'` | Descarga manual o `appimageupdatetool` si el AppImage lo admite | **Nunca** se actualiza solo |

## Gestores de lenguaje

| Herramienta | Ver | Actualizar | Buena práctica |
| --- | --- | --- | --- |
| **pip** | dentro del entorno: `pip list --outdated` (fuera, `--user`). **Nunca** lo uses para juzgar el Python del sistema: sus paquetes los pone apt con versiones congeladas y parcheadas | dentro de un entorno virtual: `pip install -U paquete` | Desde Ubuntu 23.04 y Debian 12, `pip install` fuera de un entorno da `externally-managed-environment` (PEP 668): es **a propósito**. No uses `--break-system-packages` |
| **pipx** | `pipx list` | `pipx upgrade-all` | Para herramientas de línea de órdenes (cada una en su entorno) |
| **uv** | `uv tool list` | `uv tool upgrade --all` · `uv self update` | Muy rápido; también gestiona versiones de Python (`uv python upgrade`) |
| **pip-audit** | `pip-audit` | — | Busca vulnerabilidades conocidas en un entorno o `requirements.txt` |
| **npm** | `npm outdated -g` · `npm audit` | `npm update -g` | Evita `sudo npm -g`: usa un prefijo de usuario o `nvm`/`fnm` |
| **Node.js** | `node -v` | `nvm install --lts` | Node 20 murió el 30/4/2026 |
| **Rust** | `rustup check` · `cargo install --list` | `rustup update` · `cargo install-update -a` (crate `cargo-update`) | |
| **Go** | `ls ~/go/bin` | `go install ruta@latest` de cada uno | No hay «actualizar todo» |
| **Ruby** | `gem outdated` | `gem update` | |
| **PHP / Composer** | `composer outdated` | `composer self-update` · `composer update` | PHP 8.2 muere el 31/12/2026 |
| **Conda** | `conda list` | `conda update --all` | |
| **mise / asdf** | `mise outdated` | `mise upgrade` | Gestores de versiones de lenguajes |

## Lo que se actualiza solo... si le dejas

- **Navegadores** (Chrome, Edge, Firefox): se actualizan solos pero **no se aplica hasta reiniciar el
  navegador**. `chrome://settings/help`, `about:` en Firefox.
- **Extensiones del navegador**: se actualizan desde su tienda; el riesgo es que una extensión
  legítima **cambie de dueño** y la versión nueva sea maliciosa. Mantén pocas.
- **Editores**: VS Code se actualiza solo; extensiones con `code --update-extensions` y
  `code --list-extensions --show-versions` para inventario.
- **Office**, Zoom, Teams, Adobe, Steam...: actualizadores propios que a veces se desactivan sin avisar.

## Imágenes y plantillas: se reconstruyen

| Qué | Por qué se queda viejo | Qué hacer |
| --- | --- | --- |
| **Imágenes Docker / OCI** | Reiniciar un contenedor no cambia la imagen | `docker compose pull && docker compose up -d`; fija por *digest* y deja que Dependabot/Renovate proponga cambios; escanea con Trivy o Grype |
| **Boxes de Vagrant** | La box se descarga una vez | `vagrant box outdated --global` · `vagrant box update` · `vagrant box prune` |
| **Plantillas de VM / imágenes de despliegue** | Se crearon hace meses | Regenerarlas cada mes con Packer o el proceso del centro |
| **ISO de instalación** | La de hace un año instala un sistema con un año de parches pendientes | Usa la última versión puntual (26.04.1, AlmaLinux 10.3...) |

## El script de inventario de Linux

Revisa las capas 0–6 de un Linux y **solo lee**:

```bash title="scripts/linux/inventario-actualizaciones.sh"
--8<-- "scripts/linux/inventario-actualizaciones.sh"
```

## Autoevaluación

??? question "1. ¿Por qué `pip install` falla con «externally-managed-environment» en Ubuntu 26.04?"
    Por la PEP 668: el Python del sistema lo gestiona apt. Hay que usar un entorno virtual, pipx o uv.

??? question "2. Has reiniciado un contenedor Docker. ¿Tiene ya los parches de la imagen nueva?"
    No: hay que bajar la imagen nueva (`pull`) y **recrear** el contenedor.

??? question "3. ¿Qué dos instalaciones de Flatpak hay que actualizar por separado?"
    La de sistema y la de usuario (`flatpak update` y `flatpak update --user`).
