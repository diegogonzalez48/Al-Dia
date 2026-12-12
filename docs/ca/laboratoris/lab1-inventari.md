# Lab 1 · Inventari: què està sense actualitzar?

| Camp | Valor |
| --- | --- |
| **Nivell** | 🟡/🔴 |
| **Objectiu** | Trobar *tot* el que està sense actualitzar en un Linux, incloses les capes ocultes, i classificar-ho |
| **Equips** | Una VM Ubuntu 26.04 i una altra AlmaLinux 10 (o el teu Linux) |
| **Scripts** | [`scripts/linux/`](https://github.com/diegogonzalez48/Al-Dia/tree/main/scripts/linux) (missatges en castellà) |
| **Durada** | 1 h 30 min |

## 1. Prepara una víctima «desordenada»

A la VM d'Ubuntu, simula el que es troba en un equip real (només en una VM de proves):

```bash
sudo apt update
sudo apt install -y flatpak python3-pip pipx
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
pipx install httpie                      # eina fora del gestor del sistema
sudo apt-mark hold openssl               # un «hold» oblidat
sudo snap refresh --hold=24h             # snaps ajornats
```

## 2. Primer inventari

```bash
git clone https://github.com/diegogonzalez48/Al-Dia.git
cd Al-Dia/scripts/linux
./inventario-actualizaciones.sh          # com a usuari
sudo ./inventario-actualizaciones.sh     # com a root: veu Secure Boot, needrestart...
```

Omple la taula amb el que surt:

| Capa | Estat | Per què? | Com s'arregla? |
| --- | --- | --- | --- |
| Paquets apt | | | |
| Paquets retinguts | | | |
| unattended-upgrades | | | |
| Reinici | | | |
| Secure Boot / certificats 2023 | | | |
| Snap / Flatpak | | | |
| pip / pipx | | | |

## 3. El mateix a AlmaLinux

```bash
sudo dnf install -y git
git clone https://github.com/diegogonzalez48/Al-Dia.git && cd Al-Dia/scripts/linux
./inventario-actualizaciones.sh
dnf updateinfo list --security | head
```

Compara: quines capes existeixen en una distribució i no en l'altra?

## 4. Posa-ho tot al dia (primer, simulació)

```bash
./actualiza-todo.sh                       # només mostra les ordres
sudo apt-mark unhold openssl ; sudo snap refresh --unhold
sudo ./actualiza-todo.sh --aplica         # ara sí, amb registre a /var/log/actualiza-todo/
./inventario-actualizaciones.sh           # quants avisos queden?
```

```bash title="scripts/linux/actualiza-todo.sh"
--8<-- "scripts/linux/actualiza-todo.sh"
```

## Comprovació

- [ ] Sé explicar cada línia `[AVISO]` i `[PEND]` del primer inventari.
- [ ] El segon inventari només té avisos que **he decidit** mantenir (i sé per què).
- [ ] He trobat almenys una capa que `apt`/`dnf` no actualitza.

## Reptes

1. Afegeix a l'script la comprovació de les **extensions de VS Code** (`code --list-extensions --show-versions`).
2. Fes que l'script generi també un informe en JSON per enviar-lo a un servidor d'inventari.
3. Executa l'inventari en un contenidor `ubuntu:26.04` i explica per què el nucli surt com a «no aplica».
