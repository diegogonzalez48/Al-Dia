# Lab 1 · Inventario: ¿qué está sin actualizar?

| Campo | Valor |
| --- | --- |
| **Nivel** | 🟡/🔴 |
| **Objetivo** | Encontrar *todo* lo que está sin actualizar en un Linux, incluidas las capas ocultas, y clasificarlo |
| **Equipos** | Una VM Ubuntu 26.04 y otra AlmaLinux 10 (o tu propio Linux) |
| **Scripts** | [`scripts/linux/`](https://github.com/diegogonzalez48/Al-Dia/tree/main/scripts/linux) |
| **Duración** | 1 h 30 min |

## 1. Prepara una víctima «desordenada»

En la VM de Ubuntu, simula lo que se encuentra en un equipo real (solo en una VM de pruebas):

```bash
sudo apt update
sudo apt install -y flatpak python3-pip pipx
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
pipx install httpie                      # herramienta fuera del gestor del sistema
sudo apt-mark hold openssl               # un «hold» olvidado
sudo snap refresh --hold=24h             # snaps aplazados
```

## 2. Primer inventario

```bash
git clone https://github.com/diegogonzalez48/Al-Dia.git
cd Al-Dia/scripts/linux
./inventario-actualizaciones.sh          # como usuario
sudo ./inventario-actualizaciones.sh     # como root: ve Secure Boot, needrestart...
```

Rellena la tabla con lo que sale:

| Capa | Estado | ¿Por qué? | ¿Cómo se arregla? |
| --- | --- | --- | --- |
| Paquetes apt | | | |
| Paquetes retenidos | | | |
| unattended-upgrades | | | |
| Reinicio | | | |
| Secure Boot / certificados 2023 | | | |
| Snap / Flatpak | | | |
| pip / pipx | | | |

## 3. Lo mismo en AlmaLinux

```bash
sudo dnf install -y git
git clone https://github.com/diegogonzalez48/Al-Dia.git && cd Al-Dia/scripts/linux
./inventario-actualizaciones.sh
dnf updateinfo list --security | head
```

Compara: ¿qué capas existen en una distribución y no en la otra?

## 4. Ponlo todo al día (simulación primero)

```bash
./actualiza-todo.sh                       # solo muestra las órdenes
sudo apt-mark unhold openssl ; sudo snap refresh --unhold
sudo ./actualiza-todo.sh --aplica         # ahora sí, con registro en /var/log/actualiza-todo/
./inventario-actualizaciones.sh           # ¿cuántos avisos quedan?
```

```bash title="scripts/linux/actualiza-todo.sh"
--8<-- "scripts/linux/actualiza-todo.sh"
```

## Comprobación

- [ ] Sé explicar cada línea `[AVISO]` y `[PEND]` del primer inventario.
- [ ] El segundo inventario solo tiene avisos que **he decidido** mantener (y sé por qué).
- [ ] He encontrado al menos una capa que `apt`/`dnf` no actualiza.

## Retos

1. Añade al script la comprobación de **extensiones de VS Code** (`code --list-extensions --show-versions`).
2. Haz que el script genere también un informe en JSON para enviarlo a un servidor de inventario.
3. Ejecuta el inventario en un contenedor `ubuntu:26.04` y explica por qué el núcleo sale como «no aplica».
