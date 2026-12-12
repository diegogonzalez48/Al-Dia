# 🟡 macOS

!!! abstract "En 1 minut"
    En un Mac, el firmware ve **dins** de les actualitzacions de macOS. Activa les **respostes de
    seguretat i fitxers del sistema** (XProtect i les millores en segon pla), revisa l'App Store i no
    t'oblidis de les apps que s'actualitzen pel seu compte (Homebrew, Microsoft AutoUpdate, apps amb
    Sparkle). macOS 27 Golden Gate va sortir el 14/9/2026 i **macOS 26 Tahoe és l'últim per a Intel**.

## Les capes d'un Mac

| Capa | Canal | Ordre |
| --- | --- | --- |
| macOS + firmware (Apple silicon i xip T2) | Actualització de programari | `softwareupdate --list` · `sudo softwareupdate --install --all --restart` |
| **Millores de seguretat en segon pla** (des de macOS 26.1) | Automàtic; versions tipus «26.3.1 (a)» | Configuració → General → Actualització de programari → ⓘ |
| XProtect, llistes de bloqueig, MRT (*fitxers del sistema*) | Automàtic en segon pla | `softwareupdate --background` |
| Eines de línia d'ordres de Xcode | Actualització de programari | `softwareupdate --list` (surten com a *Command Line Tools*) |
| Apps de l'App Store | App Store | `mas outdated` · `mas upgrade` (amb [mas](https://github.com/mas-cli/mas)) |
| Homebrew | `brew` | `brew update && brew upgrade && brew upgrade --cask --greedy` |
| Microsoft Office | Microsoft AutoUpdate | `msupdate --list` · `msupdate --install` |
| Apps amb actualitzador propi (Sparkle, Chrome, Zoom...) | Cada app | Menú de l'app → Cerca actualitzacions |
| Accessoris: AirPods, teclats, Studio Display | Automàtic amb el Mac/iPhone a prop | Informació del sistema |

## Des del terminal

```bash
softwareupdate --list                        # què hi ha
sudo softwareupdate --install --all --restart
softwareupdate --list-full-installers        # instal·ladors complets disponibles
softwareupdate --fetch-full-installer --full-installer-version 27.2   # per a un USB d'instal·lació
sw_vers                                      # versió i compilació
```

## Script d'inventari

Els missatges de l'script són en castellà:

```bash title="scripts/macos/inventario-macos.sh"
--8<-- "scripts/macos/inventario-macos.sh"
```

## El que és difícil o poc conegut

- **Apple no publica dates de fi de suport.** A la pràctica aplica pedaços a la versió actual i a les
  dues anteriors (avui: 27, 26 i 15); Sonoma (14) és a la seva fase final.
- **No tots els pedaços arriben a les versions anteriors**: Apple diu que només la versió més recent té
  *totes* les correccions. Quedar-se en una d'anterior és assumir una mica de risc.
- **Mac Intel**: Golden Gate ja no els admet. Quan Tahoe deixi de rebre actualitzacions (previsiblement cap al
  2028), quedaran sense suport: planifica'n la renovació o instal·la-hi Linux.
- **Homebrew `--greedy`**: sense aquesta opció, `brew upgrade --cask` se salta les apps que diuen
  «ja m'actualitzo jo»; si el seu actualitzador està trencat, es queden velles.
- **Gestió (MDM)**: amb un MDM i *Declarative Device Management* es pot **exigir** una versió amb data límit.
- **Còpia abans de canviar de versió major**: Time Machine.

## Autoavaluació

??? question "1. On s'actualitza el firmware d'un Mac amb Apple silicon?"
    Dins de les actualitzacions de macOS; no hi ha cap eina a banda.

??? question "2. Quin ajust no has de desactivar mai a Actualització de programari?"
    «Instal·lar respostes de seguretat i fitxers del sistema».

??? question "3. Què fa `--greedy` a Homebrew?"
    Inclou els *casks* que s'autoactualitzen, perquè Homebrew també els actualitzi.
