# 🟢 Avisos de seguretat abans (i després) d'actualitzar

!!! abstract "En 1 minut"
    Actualitzar és gairebé sempre el més segur, però té **riscos propis**: perdre dades si alguna cosa
    surt malament, quedar-te fora del teu propi equip xifrat, caure en una **actualització falsa** o
    rebre una actualització legítima que ve **compromesa**. Aquesta pàgina reuneix els avisos que no hi
    poden faltar. El del firmware és a [Deu hàbits](habits.md) i a [Firmware](especialistes/firmware.md).

## 1. Abans d'una actualització gran: còpia i claus

| Avís | Per què |
| --- | --- |
| **Còpia de seguretat** abans de canviar de versió (Windows 25H2 → 26H2, macOS 26 → 27, Ubuntu 24.04 → 26.04, Android 16 → 17) | Si falla a mitges, la còpia és l'única cosa que salva les teves dades. **Comprova que es pot restaurar**: una còpia que no has provat mai no és una còpia |
| **Clau de recuperació del xifratge** desada **fora** de l'equip: BitLocker (compte Microsoft, AD, Intune o impresa), FileVault, LUKS | Després d'una actualització de la BIOS, de l'arrencada o del TPM, l'equip la pot demanar. Sense ella, les dades es perden |
| **Espai lliure** (≥ 20–30 GB en un canvi de versió) i **bateria/corrent** | Les actualitzacions grans fallen o es queden a mitges sense espai |
| **Comptes i 2FA**: que puguis entrar al teu compte d'Apple, Google, Microsoft o Samsung | Després de restaurar o canviar de versió te'l demanaran; si el 2FA és al mateix mòbil, tingues els codis de recuperació |
| **No hi ha tornada enrere** als mòbils (anti-rollback), a les versions majors d'iOS i a molts firmwares | El que s'instal·la, s'hi queda: per això la còpia va abans |

## 2. Actualitzacions falses i suport tècnic fals

[![Per on arriben les actualitzacions de veritat i les falses](../assets/images/ca/verdadera-falsa.svg){ width="800" loading=lazy }](../assets/images/ca/verdadera-falsa.svg)

És l'ús de la paraula «actualització» com a **esquer**. Les de veritat arriben des de
**Configuració**, des de la **botiga** o des del **menú del programa**. Desconfia sempre de:

- Un **web** que diu que el teu navegador, reproductor o Flash estan desactualitzats i t'ofereix un botó.
- Un **SMS o correu** amb un enllaç per «actualitzar l'app del banc», de Correus o d'Hisenda.
- Una **trucada** de «Microsoft», «el teu operador» o «el banc» que et demana instal·lar **AnyDesk,
  TeamViewer o QuickSupport** per «actualitzar l'equip». Cap empresa truca per a això: **penja**.
- Un `.apk` a Android, un `.exe`/`.msi`/`.js`/`.vbs` a Windows o un `.dmg`/`.pkg` a Mac que arriba per
  missatgeria o correu.
- Finestres que et **fan córrer** («el teu equip està infectat», «queden 2 minuts»).

!!! tip "Si ja hi has caigut"
    Desconnecta l'equip de la xarxa, **no** hi introdueixis contrasenyes, canvia les contrasenyes des
    d'**un altre** dispositiu, avisa el banc si vas donar dades de pagament i demana ajuda: el telèfon
    **017** d'INCIBE (gratuït i confidencial) o l'Agència de Ciberseguretat de Catalunya.

## 3. Actualitzacions legítimes que surten malament (cadena de subministrament)

Una actualització oficial també pot fer caure equips o venir **compromesa**. Casos reals:

| Cas | Què va passar | Lliçó |
| --- | --- | --- |
| **CrowdStrike** (19/7/2024) | Una actualització de contingut defectuosa de l'antivirus va deixar amb pantalla blava uns 8,5 milions d'equips Windows de tot el món | A les empreses: **desplegament per grups** (anells), també per al programari de seguretat |
| **xz-utils** (2024) | Un col·laborador infiltrat durant anys va posar una porta del darrere en una biblioteca de compressió que fa servir SSH; es va detectar just abans d'arribar a les versions estables | Les versions de desenvolupament i *rolling* reben abans el que és bo... i el que és dolent |
| **3CX** (2023) | L'instal·lador oficial i signat d'un programa de telefonia portava programari maliciós | La signatura prova **qui** l'ha publicat, no que sigui segur |
| **Cuc «Shai-Hulud»** (onades des del set. 2025; «Mini Shai-Hulud» el 2026) | Centenars de paquets de npm (i el 2026 també de PyPI i Packagist) publicats amb codi que robava credencials i es copiava als altres paquets de cada víctima | A les dependències de desenvolupament, **espera uns dies** abans d'adoptar una versió acabada de publicar |

Què cal fer, segons el nivell:

- 🟢 **A casa**: deixa les automàtiques activades. El risc de no actualitzar és molt més gran.
- 🟡 **Oficina petita**: actualitza primer **un** equip, espera un dia i després la resta.
- 🔴 **Empresa / desenvolupament**: anells de desplegament ([Procés](especialistes/proces.md)), període
  d'espera per a les dependències (`cooldown` de Dependabot, `minimumReleaseAge` de pnpm,
  `--exclude-newer` d'uv), versions fixades amb *hash* o *digest*, i alertes de cadena de subministrament.

## 4. Scripts i instruccions d'Internet (inclosos els d'aquest curs)

- **No executis `curl ... | sudo bash`** ni ordres que no entens copiades de fòrums o vídeos.
- **Llegeix l'script abans**: els d'aquest curs són curts i comentats per a això. Els d'**inventari
  només llegeixen**; `actualiza-todo.sh` **simula** si no hi poses `--aplica`.
- Descarrega'ls només del repositori oficial ([github.com/diegogonzalez48/Al-Dia](https://github.com/diegogonzalez48/Al-Dia)).
- **Mai** desactivis la comprovació de signatures (`--nogpgcheck`, `--allow-unauthenticated`,
  `[trusted=yes]`) per «fer que funcioni».
- **Repositoris i PPA** només de fonts oficials: cadascun pot instal·lar el que vulgui com a root.
- `Set-ExecutionPolicy Bypass` només per a **aquell** script i aquella sessió (`-ExecutionPolicy Bypass -File`), mai de manera permanent.

## 5. Equips de la feina o d'un centre

- **No et saltis** la gestió de l'organització (WSUS/Intune, MDM, `unattended-upgrades` del centre): ni
  ajornar indefinidament, ni instal·lar pel teu compte firmware o versions majors.
- Servidors: **finestra de manteniment** anunciada, mai en hores crítiques (producció, exàmens, tancament
  de mes); als clústers, **un node cada vegada**; **còpia de la base de dades** abans.
- Laboratoris d'aquest curs: només a les **teves** màquines virtuals, mai en equips aliens ni en producció.

## 6. Després d'actualitzar

- **Reinicia** (i comprova amb l'inventari que no queda cap reinici pendent).
- **Comprova que funciona** el que és important: xarxa, impressora, VPN, l'aplicació de la feina.
- **Revisa que la seguretat continua igual**: antivirus actiu, tallafocs, xifratge, Secure Boot. Algunes
  actualitzacions grans canvien opcions de privadesa o tornen a activar opcions.
- **Esborra les instantànies** de VM que vas fer abans (no són còpies i degraden el rendiment).

## 7. Quan un aparell mor: retirar-lo bé

Si substitueixes un equip o un mòbil sense suport ([Cicle de vida](cicle-de-vida.md)), **abans de
vendre'l, regalar-lo o llençar-lo**:

- **Copia** les teves dades i comprova que són a l'equip nou.
- **Tanca la sessió i treu el bloqueig d'activació**: *Cerca el meu iPhone/Mac*, compte de Google
  (protecció FRP), compte Samsung, compte Microsoft.
- **Restableix-lo de fàbrica** amb el xifratge activat (als mòbils i Mac moderns, l'esborrat és
  criptogràfic i segur). Als discos de PC, fes servir l'esborrat segur del fabricant o destrueix el disc.
- **Desvincula'l** dels teus comptes (llista de dispositius de Google, Apple, Microsoft, el banc i WhatsApp).
- Porta'l a una **deixalleria** o al programa de recollida del fabricant.

Ets tu qui compra? Mira [què cal comprovar en un portàtil de segona mà](segona-ma.md).

## 8. El que et deixa sense actualitzacions

- **Root, jailbreak o ROM no oficial**: sovint bloquegen les actualitzacions automàtiques (i a Samsung, el
  fusible Knox no té tornada enrere).
- **Saltar-se els requisits** de Windows 11 (TPM, CPU): Microsoft avisa que aquests equips poden no rebre actualitzacions.
- **Desactivar serveis** d'actualització amb «optimitzadors» o *debloaters*.
- **Bloquejar versions** (`apt-mark hold`, `dnf versionlock`, `winget pin`, `snap refresh --hold`) i oblidar-se'n.

## Autoavaluació

??? question "1. Et truquen de «Microsoft» perquè el teu equip necessita una actualització urgent i et demanen instal·lar AnyDesk. Què fas?"
    Penjar. Microsoft no truca per a això; les actualitzacions arriben per Windows Update.

??? question "2. Què has de tenir desat fora del portàtil abans d'actualitzar la BIOS?"
    La clau de recuperació de BitLocker (o del xifratge que facis servir).

??? question "3. Per què una empresa no instal·la el mateix dia a tots els equips una actualització, encara que sigui oficial?"
    Perquè una actualització legítima també pot fallar o venir compromesa (CrowdStrike, 3CX): es prova
    abans en un grup petit.

??? question "4. Vendràs el teu iPhone vell. Què és el primer després de copiar les dades?"
    Desactivar *Cerca el meu iPhone* (bloqueig d'activació) i tancar la sessió, i després restablir-lo de fàbrica.
