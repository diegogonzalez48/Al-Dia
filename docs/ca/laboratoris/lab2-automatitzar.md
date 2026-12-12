# Lab 2 · Automatitzar i saber tornar enrere (Linux)

| Camp | Valor |
| --- | --- |
| **Nivell** | 🔴 |
| **Objectiu** | Deixar les actualitzacions de seguretat automàtiques amb reinici en finestra, comprovar-ho i practicar la tornada enrere |
| **Equips** | VM Ubuntu 26.04 i VM AlmaLinux 10 amb instantània prèvia |
| **Durada** | 2 h |

## 1. Instantània

Abans de res, fes una instantània de les dues VM (Proxmox, VirtualBox, `vagrant snapshot save abans`...).

## 2. Ubuntu: `unattended-upgrades` amb finestra

```bash
sudo apt install -y unattended-upgrades apt-listchanges needrestart
sudo cp scripts/linux/52unattended-upgrades-local /etc/apt/apt.conf.d/
sudo unattended-upgrade --dry-run --debug 2>&1 | grep -E 'Allowed origins|Packages that will be upgraded'
systemctl list-timers 'apt-daily*'
```

Canvia l'hora d'execució perquè coincideixi amb la teva finestra:

```bash
sudo systemctl edit apt-daily-upgrade.timer
# [Timer]
# OnCalendar=
# OnCalendar=*-*-* 03:00
# RandomizedDelaySec=15m
```

## 3. AlmaLinux: `dnf-automatic` només seguretat

```bash
sudo dnf install -y dnf-automatic
sudo cp scripts/linux/automatic.conf /etc/dnf/automatic.conf
sudo systemctl enable --now dnf-automatic.timer
sudo systemctl start dnf-automatic.service && journalctl -u dnf-automatic -n 30
```

## 4. Provocar i desfer

=== "AlmaLinux"
    ```bash
    sudo dnf install -y tree            # transacció de prova
    dnf history list | head -5
    sudo dnf history undo last -y       # desfer
    ```
=== "Ubuntu"
    ```bash
    apt-cache policy openssl            # versions disponibles
    sudo apt install openssl=VERSIÓ_ANTERIOR   # baixar de versió (si el repositori la té)
    sudo apt-mark hold openssl ; sudo apt-mark unhold openssl
    sudo snap revert firefox            # snaps: tornar a la revisió anterior
    ```
=== "Nucli"
    Reinicia, al GRUB tria **Opcions avançades** → nucli anterior. Comprova-ho amb `uname -r`. Així es
    recupera un equip quan un nucli nou dona problemes.

## 5. Verificar

```bash
./scripts/linux/inventario-actualizaciones.sh
```

Ha de sortir `[ OK ] unattended-upgrades` / `[ OK ] dnf-automatic`.

## Comprovació

- [ ] Les dues VM instal·len la seguretat soles i ho veig al registre.
- [ ] El reinici només passa dins de la finestra i si cal.
- [ ] He desfet una transacció i he arrencat amb el nucli anterior.
- [ ] He esborrat les instantànies en acabar.

## Reptes

1. Envia l'informe d'`unattended-upgrades` per correu a una bústia de proves.
2. Escriu un *playbook* d'Ansible que apliqui aquesta configuració a 10 equips en dos anells.
