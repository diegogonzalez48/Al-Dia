# 🟡 El mapa de les capes

!!! abstract "En 1 minut"
    «Actualitzar el sistema» només cobreix una o dues de les dotze capes que hi ha en un equip. Cada capa
    té **el seu propi canal** d'actualització, i el que no té canal (un AppImage, un `pip install` com a
    root, un binari descarregat) **no s'actualitza mai** si ningú se'n recorda.

## Les dotze capes

[![Les dotze capes, amb les que s'actualitzen soles i les que no](../assets/images/ca/doce-capas.svg){ width="800" loading=lazy }](../assets/images/ca/doce-capas.svg)

| # | Capa | Exemples | S'actualitza sola? |
| --- | --- | --- | --- |
| 1 | **Firmware** | BIOS/UEFI, microcodi de la CPU, SSD, Thunderbolt, BMC/IPMI, mòdem del mòbil | Poques vegades. `fwupd`, Windows Update (alguns fabricants) o l'eina del fabricant |
| 2 | **Claus i certificats d'arrencada** | Secure Boot: `db`, `dbx`, `KEK` (certificats del 2023) | Windows Update / `fwupd`, si el fabricant ho permet |
| 3 | **Nucli** | Linux, Windows, XNU | Sí, però **només actua en reiniciar** (llevat de Livepatch/kpatch/hotpatch) |
| 4 | **Sistema base** | `apt`, `dnf`, Windows Update, `softwareupdate` | Sí, si està configurat |
| 5 | **Components del sistema a banda** | Defender, Google Play system update, XProtect, WebView, Edge | Sí, pel seu canal |
| 6 | **Botigues** | Microsoft Store, App Store, Google Play, **Galaxy Store**, Snap Store, Flathub | Normalment sí, cadascuna a banda |
| 7 | **Gestors de paquets de tercers** | `winget`, Chocolatey, Scoop, Homebrew, `mas` | **No**: cal llançar-los |
| 8 | **Repositoris afegits** | PPA, EPEL, COPR, repositoris de Docker, Microsoft, Google | Sí amb `apt`/`dnf`, però cadascun és una **cadena de subministrament** més |
| 9 | **Gestors de llenguatge** | `pip`, `pipx`, `uv`, `npm -g`, `cargo`, `gem`, `go install`, `composer` | **No** |
| 10 | **Aplicacions que s'autoactualitzen** | Chrome, Firefox, Zoom, apps amb Sparkle (Mac), Office (Click-to-Run) | Sí, *si l'usuari té permisos* i el servei està actiu |
| 11 | **Solts** | AppImage, binaris a `/opt` o `C:\Tools`, extensions del navegador i de l'editor, complements | **No**, o depèn de cadascun |
| 12 | **Imatges i plantilles** | Imatges Docker, *boxes* de Vagrant, plantilles de VM, ISO d'instal·lació, imatge de desplegament | **No**: es **reconstrueixen** |

I fora de l'ordinador: **encaminador, commutadors, punts d'accés, impressores, càmeres, TV, NAS**,
rellotges, auriculars... cadascun amb el seu firmware.

## Les tres preguntes per a cada capa

1. **Què hi ha?** (inventari) — sense llista no hi ha actualització possible.
2. **Per on s'actualitza?** (canal) — i si no té canal, el substitueixo per una cosa que en tingui?
3. **Com sé que ha funcionat?** (verificació) — versió, reinici, registre.

[![Inventari, canal, actualitzar, reiniciar i verificar](../assets/images/ca/cinco-pasos.svg){ width="800" loading=lazy }](../assets/images/ca/cinco-pasos.svg)

## Errors típics

- Pensar que `apt upgrade` actualitza els **snaps** o els **flatpaks** (no).
- Pensar que Windows Update actualitza els programes instal·lats amb un `.exe` d'un web (no; fes servir `winget`).
- `sudo pip install ...` a Linux: barreja paquets amb els del sistema i ningú no els actualitza. Fes
  servir `pipx`, `uv` o un entorn virtual.
- Imatges Docker antigues: reiniciar el contenidor **no** actualitza res; cal baixar la imatge nova i
  tornar-lo a crear.
- Mòbil Samsung: actualitzar Google Play i oblidar-se de **Galaxy Store**.
- Instal·lar el pedaç i **no reiniciar**.

## Autoavaluació

??? question "1. Quines tres capes *no* s'actualitzen mai soles?"
    Gestors de llenguatge (pip, npm...), solts (AppImage, binaris) i imatges/plantilles (es reconstrueixen).

??? question "2. Per què un repositori afegit és un risc encara que s'actualitzi amb apt?"
    Perquè afegeix una altra organització amb capacitat d'instal·lar programari com a root: la seva
    clau, la seva seguretat i la seva continuïtat passen a ser el teu problema.
