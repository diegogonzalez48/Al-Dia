# 🟡 Android

!!! abstract "En 1 minut"
    Un Android té **quatre canals** d'actualització independents: el **pedaç de seguretat** del
    fabricant, l'**actualització del sistema de Google Play** (mòduls Mainline), els **serveis de Google
    Play** i les **aplicacions** de Google Play. Mira el nivell de pedaç: si té més de tres mesos, alguna
    cosa falla. Android 17 va sortir el juny del 2026.

## Els quatre canals (i algun més)

| Canal | Qui el publica | On veure'l |
| --- | --- | --- |
| **Pedaç de seguretat d'Android** (nivell AAAA-MM-DD) | El fabricant, a partir del butlletí de Google | Configuració → Seguretat i privadesa → Sistema i actualitzacions → Actualització de seguretat |
| **Pedaç del fabricant** (*vendor*) | Fabricant i fabricant del xip (Qualcomm, MediaTek, Samsung Exynos) | Configuració → Informació del telèfon (o per ADB) |
| **Actualització del sistema de Google Play** (Project Mainline) | **Google**, directament, per a tothom | Configuració → Seguretat i privadesa → Sistema i actualitzacions → Actualització del sistema de Google Play |
| **Serveis de Google Play** i Play Store | Google, en segon pla | Configuració → Aplicacions → Serveis de Google Play |
| **Aplicacions** (inclosos Chrome i Android System WebView) | Google Play | Play Store → Gestiona les aplicacions i el dispositiu |
| Botiga del fabricant (Galaxy Store...) | Fabricant | La seva app |
| Versió major (16 → 17) | Fabricant | Actualització de programari |

## Com publica Google els pedaços (des del 2025)

Google va canviar a un sistema **basat en el risc**: cada mes només publica el que és **greu i
explotat**, i el gruix de les correccions arriba **per trimestres**. Per això hi ha butlletins mensuals
gairebé buits i d'altres amb més de cent errors. Conseqüències:

- Un mòbil amb pedaç de fa **un mes** pot estar bé; un amb pedaç de fa **més d'un trimestre**, no.
- Els errors en mòduls Mainline (multimèdia, DNS, Wi-Fi, certificats...) els corregeix **Google** per a
  tothom amb l'actualització del sistema de Google Play, encara que el fabricant no publiqui res.
- El butlletí de setembre del 2026 cobreix **Android 14, 15, 16 i 17**: el 13 i anteriors ja no tenen pedaços.

## Comprovar-ho per ADB (nivell 3)

Els missatges de l'script són en castellà:

```bash title="scripts/android/comprueba-android.sh"
--8<-- "scripts/android/comprueba-android.sh"
```

## El que és difícil o poc conegut

- **Verificació de desenvolupadors** (2026): des del 30/9/2026, al Brasil, Indonèsia, Singapur i
  Tailàndia, els Android certificats només instal·len o **actualitzen** apps de desenvolupadors
  verificats; el 2027 s'estén a tot el món. Les no registrades es poden instal·lar amb ADB o amb el
  «flux avançat». Afecta apps de F-Droid o instal·lades a mà: **comprova que continuen rebent actualitzacions**.
- **APK instal·lats a mà** no s'actualitzen sols. Fes servir una botiga (F-Droid, Obtainium per a
  versions de GitHub) o treu-los.
- **«Instal·lar aplicacions desconegudes»** és un permís **per aplicació**: el navegador o el gestor de
  fitxers amb aquest permís són una porta. Revisa'l a Configuració → Aplicacions → Accés especial.
- **Google Play Protect** analitza les apps, però no substitueix el pedaç.
- **Empresa (Android Enterprise)**: el MDM pot fixar una política d'actualització del sistema
  (automàtica, finestra, ajornament fins a 30 dies) i **períodes de congelació**.
- **ROM personalitzades** (GrapheneOS, LineageOS): depenen del codi que publica Google, ara més espaiat;
  comprova quin nivell de pedaç ofereixen.

## Autoavaluació

??? question "1. El pedaç de seguretat és de fa cinc mesos, però Google Play system update és del mes passat. Està protegit?"
    Només en part: els mòduls Mainline sí, però el nucli, els controladors i la resta del sistema no.

??? question "2. Quines versions d'Android cobria el butlletí de setembre del 2026?"
    Android 14, 15, 16 i 17.

??? question "3. Què canvia la verificació de desenvolupadors per a una app instal·lada des de fora de Play?"
    Que, als països on ja s'aplica, si el desenvolupador no està registrat no es podrà instal·lar ni
    actualitzar normalment (només amb ADB o el flux avançat).
