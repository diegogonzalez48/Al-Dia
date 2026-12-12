# 🟢 Deu hàbits i recepta per dispositiu

!!! abstract "En 1 minut"
    Activa les actualitzacions automàtiques a **tot**, reinicia quan t'ho demanin, instal·la només des
    de botigues o webs oficials i, un cop al mes, dedica deu minuts a revisar el que no s'actualitza
    sol. Si un aparell ja no té suport, planteja't substituir-lo.

## Els deu hàbits

1. **Automàtic sempre**: sistema, aplicacions i botigues. El que és manual s'oblida.
2. **Reinicia** quan t'ho demanin. Una actualització descarregada però sense reiniciar **no protegeix**.
3. **Només fonts oficials**: la botiga del sistema, el web del fabricant o el menú del programa.
   Mai un avís dins d'un web, un correu o un SMS.
4. **El mòbil, el primer**: tan bon punt arribi una actualització, instal·la-la (amb bateria i Wi-Fi).
5. **Revisa l'encaminador** dues vegades l'any: entra al seu web d'administració o a l'app de l'operador.
6. **Desinstal·la el que no facis servir**: cada programa és una cosa més per actualitzar.
7. **Extensions del navegador al mínim** i només de la botiga oficial del navegador.
8. **Còpia de seguretat abans d'una actualització gran** (canvi de versió del sistema).
9. **Coneix la data de caducitat** dels teus aparells: consulta [Cicle de vida](cicle-de-vida.md).
10. **Un dia al mes**, deu minuts de revisió amb la llista de sota.

## Recepta ràpida per dispositiu

=== "Windows 11"
    1. **Configuració → Windows Update → Cerca actualitzacions**. Activa *«Obtén les actualitzacions més
       recents tan bon punt estiguin disponibles»* si vols anar més de pressa.
    2. **Opcions avançades → Rep actualitzacions d'altres productes de Microsoft** (Office, etc.).
    3. **Microsoft Store → Biblioteca → Obtén actualitzacions**.
    4. Programes instal·lats des de webs: obre un terminal i escriu `winget upgrade --all`.
    5. Reinicia.

=== "macOS"
    1. **Configuració del Sistema → General → Actualització de programari**.
    2. Prem **ⓘ** a «Actualitzacions automàtiques» i activa-ho tot, sobretot
       **«Instal·lar respostes de seguretat i fitxers del sistema»**.
    3. **App Store → Actualitzacions**. Les apps descarregades de webs s'actualitzen des del seu menú.

=== "iPhone / iPad"
    1. **Configuració → General → Actualització de programari → Actualitzacions automàtiques**: activa-ho
       tot, incloses les **millores de seguretat en segon pla**.
    2. **Configuració → App Store → Actualitzacions d'apps**: activat.
    3. Si et deixa triar entre continuar a la versió anterior o passar a la nova, totes dues reben
       actualitzacions de seguretat durant un temps; no et quedis a l'anterior indefinidament.

=== "Android (Pixel i altres)"
    1. **Configuració → Sistema → Actualització de programari** (el nom canvia segons la marca).
    2. **Configuració → Seguretat i privadesa → Sistema i actualitzacions**: hi veuràs dues coses
       diferents: l'**actualització de seguretat** i l'**actualització del sistema de Google Play**. Revisa-les totes dues.
    3. **Play Store → la teva foto → Gestiona les aplicacions i el dispositiu → Actualitza-ho tot**.

=== "Samsung Galaxy"
    1. **Configuració → Actualització de programari → Baixa i instal·la**.
    2. **Configuració → Seguretat i privadesa → Actualitzacions**: pedaç de Samsung i de Google Play.
    3. **Play Store → Actualitza-ho tot** i **Galaxy Store → Menú → Actualitzacions** (són botigues diferents).
    4. Activa **Configuració → Seguretat i privadesa → Auto Blocker** (bloqueja apps de fonts desconegudes).

=== "Linux (escriptori)"
    1. Ubuntu: **Actualització de programari** o `sudo apt update && sudo apt full-upgrade`.
    2. Snap i Flatpak s'actualitzen a banda: `sudo snap refresh` i `flatpak update`.
    3. Firmware: **Configuració → Firmware** (GNOME) o `fwupdmgr update` (llegeix abans l'avís de firmware de més avall).

=== "Encaminador, TV, consoles"
    - **Encaminador**: web d'administració (normalment `192.168.1.1`) → Firmware / Actualització. Si és
      de l'operador, sol actualitzar-se sol; si és teu, fes-ho tu. Canvia la contrasenya de fàbrica.
    - **Smart TV**: Configuració → Assistència → Actualització de programari → Automàtica.
    - **Consoles, impressores, càmeres, endolls intel·ligents**: busca «actualització automàtica» a la seva app.

!!! danger "Firmware i encaminador: l'única actualització que pot deixar l'aparell inservible"
    Si es talla el corrent o la bateria a mitja actualització de la **BIOS/UEFI**, de l'**encaminador**
    o del **mòbil**, l'aparell pot no tornar a engegar. Per això:

    - **Portàtil endollat** i bateria per sobre del 50 %; mòbil per sobre del 50 % (millor carregant).
    - **No l'apaguis ni el desendollis** encara que sembli penjat: algunes triguen 10–20 minuts i reinicien diverses vegades.
    - **Tingues a mà la clau de recuperació de BitLocker** (o de LUKS): després de canviar la BIOS sol demanar-la.
    - Només firmware del **fabricant i per al teu model exacte** (i de la teva regió, als mòbils).
    - Encaminador: fes-ho **per cable**, no per Wi-Fi, i desa abans la configuració.
    - A la feina, **no ho facis pel teu compte**: avisa el suport tècnic.

    Més detall a [Firmware i Secure Boot](especialistes/firmware.md). La resta d'avisos (còpies,
    actualitzacions falses, trucades de «suport tècnic», retirar un aparell) són a [Avisos](avisos.md).

## Revisió mensual (10 minuts)

- [ ] Tots els equips han reiniciat aquest mes?
- [ ] El mòbil té un **pedaç de seguretat** de fa menys de tres mesos? (Configuració → Informació del telèfon)
- [ ] Les botigues (Play, Galaxy Store, App Store, Microsoft Store) no tenen res pendent?
- [ ] El navegador és a l'última versió? (Menú → Ajuda → Quant a)
- [ ] Alguna extensió o programa que ja no faig servir? → fora.
- [ ] Algun aparell a prop de la [fi del suport](cicle-de-vida.md)?
- [ ] Un cop per semestre: encaminador i firmware de l'ordinador.

!!! warning "Senyals d'una actualització falsa"
    Te l'ofereix un **web** o un **correu**; et fa córrer («el teu equip està infectat»); descarrega un
    `.exe`, `.apk`, `.dmg` o `.js` des del navegador; et demana permisos d'accessibilitat o instal·lar
    «apps desconegudes». Les de veritat arriben des de **Configuració** o des de la **botiga**.

## Autoavaluació

??? question "1. Has instal·lat l'actualització però no has reiniciat. Estàs protegit?"
    No del tot: molts pedaços (nucli, controladors, navegador) només s'apliquen en reiniciar.

??? question "2. En un Android, quines dues actualitzacions diferents veus a Seguretat?"
    L'actualització de seguretat (del fabricant) i l'actualització del sistema de Google Play.

??? question "3. Per què s'ha de revisar Galaxy Store si ja actualitzes a Play Store?"
    Perquè les apps de Samsung que vénen de Galaxy Store només s'actualitzen des d'aquesta botiga.
