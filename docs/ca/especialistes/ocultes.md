# 🔴 Capes ocultes: pip, npm, snap, flatpak i companyia

!!! abstract "En 1 minut"
    Tot el que s'instal·la **fora del gestor del sistema** és responsabilitat teva: ningú no ho
    actualitzarà. Fes-ne inventari amb els scripts del curs, substitueix el que no té canal i evita
    instal·lar com a root amb `pip` o `npm`.

## Formats universals de Linux

| Format | Veure | Actualitzar | Notes |
| --- | --- | --- | --- |
| **Snap** | `snap list` · `snap refresh --list` | `sudo snap refresh` | S'actualitza sol 4 vegades al dia. `snap refresh --hold=72h` ajorna; `snap refresh --hold` sense termini és perillós. `snap list --all` mostra revisions antigues per a `snap revert` |
| **Flatpak** | `flatpak list` · `flatpak remote-ls --updates` | `flatpak update` | Hi ha instal·lació de **sistema** i d'**usuari** (`--user`): s'actualitzen per separat. `flatpak uninstall --unused` treu els *runtimes* orfes (sovint caducats) |
| **AppImage** | `find ~ -name '*.AppImage'` | Descàrrega manual o `appimageupdatetool` si l'AppImage ho admet | **Mai** s'actualitza sol |

## Gestors de llenguatge

| Eina | Veure | Actualitzar | Bona pràctica |
| --- | --- | --- | --- |
| **pip** | dins de l'entorn: `pip list --outdated` (fora, `--user`). **Mai** no el facis servir per jutjar el Python del sistema: els seus paquets els posa apt amb versions congelades i amb pedaços aplicats | dins d'un entorn virtual: `pip install -U paquet` | Des d'Ubuntu 23.04 i Debian 12, `pip install` fora d'un entorn dona `externally-managed-environment` (PEP 668): és **expressament**. No facis servir `--break-system-packages` |
| **pipx** | `pipx list` | `pipx upgrade-all` | Per a eines de línia d'ordres (cadascuna en el seu entorn) |
| **uv** | `uv tool list` | `uv tool upgrade --all` · `uv self update` | Molt ràpid; també gestiona versions de Python (`uv python upgrade`) |
| **pip-audit** | `pip-audit` | — | Busca vulnerabilitats conegudes en un entorn o un `requirements.txt` |
| **npm** | `npm outdated -g` · `npm audit` | `npm update -g` | Evita `sudo npm -g`: fes servir un prefix d'usuari o `nvm`/`fnm` |
| **Node.js** | `node -v` | `nvm install --lts` | Node 20 va morir el 30/4/2026 |
| **Rust** | `rustup check` · `cargo install --list` | `rustup update` · `cargo install-update -a` (crate `cargo-update`) | |
| **Go** | `ls ~/go/bin` | `go install ruta@latest` de cadascun | No hi ha «actualitza-ho tot» |
| **Ruby** | `gem outdated` | `gem update` | |
| **PHP / Composer** | `composer outdated` | `composer self-update` · `composer update` | PHP 8.2 mor el 31/12/2026 |
| **Conda** | `conda list` | `conda update --all` | |
| **mise / asdf** | `mise outdated` | `mise upgrade` | Gestors de versions de llenguatges |

## El que s'actualitza sol... si el deixes

- **Navegadors** (Chrome, Edge, Firefox): s'actualitzen sols però **no s'aplica fins que reinicies el
  navegador**. `chrome://settings/help`, `about:` a Firefox.
- **Extensions del navegador**: s'actualitzen des de la seva botiga; el risc és que una extensió legítima
  **canviï d'amo** i la versió nova sigui maliciosa. Tingues-ne poques.
- **Editors**: VS Code s'actualitza sol; les extensions amb `code --update-extensions` i
  `code --list-extensions --show-versions` per a l'inventari.
- **Office**, Zoom, Teams, Adobe, Steam...: actualitzadors propis que de vegades es desactiven sense avisar.

## Imatges i plantilles: es reconstrueixen

| Què | Per què es queda vell | Què cal fer |
| --- | --- | --- |
| **Imatges Docker / OCI** | Reiniciar un contenidor no canvia la imatge | `docker compose pull && docker compose up -d`; fixa per *digest* i deixa que Dependabot/Renovate proposi canvis; escaneja amb Trivy o Grype |
| **Boxes de Vagrant** | La box es descarrega un cop | `vagrant box outdated --global` · `vagrant box update` · `vagrant box prune` |
| **Plantilles de VM / imatges de desplegament** | Es van crear fa mesos | Regenerar-les cada mes amb Packer o el procés del centre |
| **ISO d'instal·lació** | La de fa un any instal·la un sistema amb un any de pedaços pendents | Fes servir l'última versió puntual (26.04.1, AlmaLinux 10.3...) |

## L'script d'inventari de Linux

Revisa les capes 0–6 d'un Linux i **només llegeix** (missatges en castellà):

```bash title="scripts/linux/inventario-actualizaciones.sh"
--8<-- "scripts/linux/inventario-actualizaciones.sh"
```

## Autoavaluació

??? question "1. Per què `pip install` falla amb «externally-managed-environment» a Ubuntu 26.04?"
    Per la PEP 668: el Python del sistema el gestiona apt. Cal fer servir un entorn virtual, pipx o uv.

??? question "2. Has reiniciat un contenidor Docker. Ja té els pedaços de la imatge nova?"
    No: cal baixar la imatge nova (`pull`) i **tornar a crear** el contenidor.

??? question "3. Quines dues instal·lacions de Flatpak cal actualitzar per separat?"
    La de sistema i la d'usuari (`flatpak update` i `flatpak update --user`).
