# 🟡 AlmaLinux, RHEL i família

!!! abstract "En 1 minut"
    `dnf upgrade` actualitza tot el sistema; `dnf upgrade --security`, només el que té avís de seguretat.
    `dnf-automatic` ho fa sol. Les versions menors (10.2 → 10.3) arriben amb un simple `dnf upgrade`;
    les majors (9 → 10) necessiten ELevate o reinstal·lar. AlmaLinux 10 té suport fins al 2035.

## Les capes a AlmaLinux 10

| Capa | Ordre |
| --- | --- |
| Paquets (BaseOS, AppStream, CRB, extras) | `sudo dnf upgrade --refresh` |
| Només seguretat | `sudo dnf upgrade --security` · `dnf updateinfo list --security` |
| Un avís concret | `dnf updateinfo info ALSA-2026:XXXX` · `dnf upgrade --advisory=ALSA-2026:XXXX` |
| Automàtic | `dnf-automatic` (vegeu més avall) |
| Cal reiniciar? | `dnf needs-restarting -r` (codi 1 = sí) · `dnf needs-restarting -s` (serveis) |
| EPEL i COPR | S'actualitzen amb `dnf`, però són **una altra organització**: `dnf repolist -v` |
| Flatpak (escriptori) | `flatpak update` |
| Firmware | `fwupdmgr update` (⚠️ vegeu els [avisos](../especialistes/firmware.md)) i `linux-firmware` / `microcode_ctl` |
| Desfer | `dnf history list` · `dnf history undo N` |

!!! info "AlmaLinux 10.3 (16/11/2026)"
    Basada en RHEL 10.3, amb nucli 6.12 i pedaços de 36 CVE que RHEL 10.3 encara no portava en sortir.
    Recupera ModSecurity i OWASP CRS, i passa a Podman 6. Hi ha ISO **x86_64_v2** per a CPU antigues.

## dnf-automatic

```bash
sudo dnf install dnf-automatic
sudo cp scripts/linux/automatic.conf /etc/dnf/automatic.conf
sudo systemctl enable --now dnf-automatic.timer
systemctl list-timers 'dnf-automatic*' ; journalctl -u dnf-automatic
```

```ini title="scripts/linux/automatic.conf"
--8<-- "scripts/linux/automatic.conf"
```

## El que és difícil o poc conegut

- **Bloquejar versions**: `dnf install python3-dnf-plugin-versionlock` i `dnf versionlock add paquet`.
  Compte: un bloqueig oblidat deixa aquest paquet **sense pedaços**.
- **Diversos nuclis instal·lats**: `installonly_limit=3` a `/etc/dnf/dnf.conf`; arrenca el nou i deixa
  l'anterior com a xarxa de seguretat.
- **Pedaços del nucli en calent**: RHEL té `kpatch`; AlmaLinux no l'ofereix de sèrie (hi ha serveis
  comercials de tercers). A la pràctica: reinici planificat.
- **Claus GPG**: `rpm -qa gpg-pubkey*` · cada repositori afegit porta la seva.
- **Integritat**: `rpm -Va` compara els fitxers instal·lats amb els del paquet (útil després d'un incident).
- **Instantànies**: AlmaLinux 10 inclou suport per a Btrfs; amb Btrfs i `snapper` pots tornar enrere tot
  el sistema. En màquines virtuals, la instantània de l'hipervisor abans d'actualitzar.

## Variants

| Variant | Diferències |
| --- | --- |
| **RHEL** | Igual, amb subscripció (`subscription-manager`); `kpatch`; Insights |
| **Rocky Linux** | Igual que AlmaLinux (avisos RLSA) |
| **CentOS Stream 10** | Va **per davant** de RHEL; Stream 9 mor cap al maig del 2027 |
| **Fedora** | Una versió cada ~6 mesos, ~13 mesos de vida; `dnf5`; canvi de versió amb `dnf system-upgrade download --releasever=N` |
| **Oracle Linux** | `ksplice` per a pedaços en calent |
| **Canvi de versió major (9 → 10)** | [ELevate](https://almalinux.org/elevate/) (`leapp`) o reinstal·lació neta (recomanada en servidors) |

## Autoavaluació

??? question "1. Què retorna `dnf needs-restarting -r` si cal reiniciar?"
    Codi de sortida 1 (i ho explica en el text).

??? question "2. Com desfàs l'última transacció de dnf?"
    `dnf history list` per veure el número i `dnf history undo N`.

??? question "3. Es passa d'AlmaLinux 9 a 10 amb `dnf upgrade`?"
    No: les versions majors necessiten ELevate o reinstal·lar. `dnf upgrade` només canvia de versió menor.
