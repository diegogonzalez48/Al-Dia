# 🟡 Ubuntu i Debian (i les seves variants)

!!! abstract "En 1 minut"
    `apt` actualitza els paquets `.deb`, però **no** els snaps, ni els flatpaks, ni el firmware, ni el
    que vas instal·lar amb `pip`. En una LTS activa `unattended-upgrades` per a la seguretat i revisa
    `/var/run/reboot-required`. Ubuntu 26.04 LTS té suport fins al 2031 (2036 amb Ubuntu Pro).

## Les capes a Ubuntu

| Capa | Ordre |
| --- | --- |
| Índexs i paquets `.deb` | `sudo apt update && sudo apt full-upgrade` |
| Només seguretat, automàtica | `unattended-upgrades` |
| Snaps (Firefox, Thunderbird, LXD... a Ubuntu) | `sudo snap refresh` · `snap refresh --list` |
| Flatpak (si l'has afegit) | `flatpak update` |
| Firmware (BIOS, SSD, Thunderbolt, Secure Boot) | `fwupdmgr refresh; fwupdmgr update` — ⚠️ endollat i amb la clau de recuperació: vegeu els [avisos](../especialistes/firmware.md) |
| Microcodi | paquets `intel-microcode` / `amd64-microcode` (arriben amb `apt`) |
| ESM i Livepatch (Ubuntu Pro) | `sudo pro attach` · `pro status` · `canonical-livepatch status` |
| Canvi de versió (24.04 → 26.04) | `sudo do-release-upgrade` (les LTS s'ofereixen després de la primera versió puntual: 26.04.1) |

## Ubuntu 26.04 LTS: què canvia

- **apt 3.1**: sortida més clara i `apt install --update paquet` (actualitza índexs i paquet de cop).
- **sudo-rs** i **coreutils en Rust** per defecte (`sudo.ws` i GNU coreutils continuen a l'arxiu).
  Algunes opcions de `sudo` no existeixen; si un script falla, mira l'[annex de problemes](../annexos/problemes.md).
- Format **deb822** (`/etc/apt/sources.list.d/ubuntu.sources`) i claus amb `Signed-By`.

## Actualitzacions per fases (*phased updates*)

Ubuntu publica algunes actualitzacions **a un percentatge d'equips** i el va pujant si no hi ha errors.
Per això `apt` pot dir que «s'han retingut» sense que tu hagis retingut res.

```bash
apt-cache policy paquet            # hi veuràs «phased 10%»
sudo apt install --update paquet   # per saltar-te la fase si de debò el necessites ja
```

## Seguretat automàtica amb `unattended-upgrades`

```bash
sudo apt install unattended-upgrades apt-listchanges
sudo dpkg-reconfigure -plow unattended-upgrades
sudo unattended-upgrade --dry-run --debug     # provar
journalctl -u unattended-upgrades ; less /var/log/unattended-upgrades/unattended-upgrades.log
```

Personalitza-ho **sense tocar** el fitxer del paquet, amb un de propi que es llegeix després
(els comentaris del fitxer són en castellà):

```text title="scripts/linux/52unattended-upgrades-local"
--8<-- "scripts/linux/52unattended-upgrades-local"
```

## Cal reiniciar?

```bash
cat /var/run/reboot-required.pkgs 2>/dev/null   # quins paquets ho demanen
sudo needrestart -r l                           # quins serveis fan servir biblioteques velles
uname -r ; ls /boot/vmlinuz-*                   # nucli en marxa vs. instal·lats
```

## Repositoris de tercers

Cada PPA o repositori extern és una **cadena de subministrament** més amb poder de root. Revisa:

```bash
ls /etc/apt/sources.list.d/
grep -r Signed-By /etc/apt/sources.list.d/
apt-key list 2>/dev/null   # si surt alguna cosa, són claus globals antigues: mou-les a signed-by
```

## Variants

| Variant | Diferències |
| --- | --- |
| **Kubuntu, Xubuntu, Ubuntu MATE...** | Igual que Ubuntu; canvia l'aplicació gràfica (Discover, a KDE, també gestiona Flatpak i firmware) |
| **Debian 13** | Sense snaps ni fases; seguretat a `trixie-security`; `unattended-upgrades` igual; versió major canviant els *sources* a la nova i `apt full-upgrade` |
| **Linux Mint** | Gestor d'actualitzacions propi, Flatpak per defecte, sense snaps |
| **Kali Linux** | *Rolling*: `sudo apt update && sudo apt full-upgrade` sovint; mai a mitges |
| **Raspberry Pi OS** | Debian + firmware del Pi: `sudo rpi-eeprom-update -a` per a l'EEPROM d'arrencada |
| **Proxmox VE 9** | Debian 13 + repositori de Proxmox: `apt update && apt dist-upgrade` (mai `apt upgrade` sol); PVE 8 va morir l'agost del 2026. Repositoris sense subscripció i pas de 8 a 9: [Proxmox](proxmox.md) |

## Autoavaluació

??? question "1. `apt full-upgrade` no ha actualitzat el Firefox a Ubuntu. Per què?"
    Perquè a Ubuntu el Firefox és un **snap**: `sudo snap refresh firefox`.

??? question "2. `apt` diu que un paquet s'ha retingut i no has fet cap `hold`. Què passa?"
    Probablement és una actualització per fases: `apt-cache policy paquet`.

??? question "3. On es personalitza `unattended-upgrades` sense que es perdi en actualitzar el paquet?"
    En un fitxer propi a `/etc/apt/apt.conf.d/` amb un número més gran que 50.
