# Lab 4 · Mòbils: Android, Samsung i iPhone

| Camp | Valor |
| --- | --- |
| **Nivell** | 🟢 (part A) · 🔴 (part B) |
| **Objectiu** | Llegir totes les capes d'actualització d'un mòbil i decidir si és segur continuar fent-lo servir |
| **Equips** | El teu mòbil, o l'emulador d'Android Studio (Android 17) |
| **Durada** | 1 h |

## Part A · Sense eines (tothom)

=== "Android / Samsung"
    1. **Configuració → Informació del telèfon → Informació del programari**: versió d'Android, **nivell
       de pedaç de seguretat** i (Samsung) versió de One UI.
    2. **Seguretat i privadesa → Sistema i actualitzacions** (o *Actualitzacions*): data de
       l'**actualització del sistema de Google Play**.
    3. Play Store → Gestiona les aplicacions → quantes de pendents? Samsung: Galaxy Store → Actualitzacions.
    4. Busca el teu model a la llista de suport del fabricant. Mensual, trimestral, semestral o fora?
=== "iPhone"
    1. **Configuració → General → Informació**: versió d'iOS.
    2. **Actualització de programari → Actualitzacions automàtiques**: està tot activat, incloses les
       millores de seguretat en segon pla?
    3. App Store → la teva foto → actualitzacions pendents?
    4. El teu model admet iOS 27? (iPhone 11 o posterior).

Omple:

| Dada | Valor | Bé? |
| --- | --- | --- |
| Versió del sistema | | |
| Nivell de pedaç (data) | | < 3 mesos? |
| Google Play system update | | |
| Apps pendents (totes les botigues) | | |
| Suport del model | | |
| **Veredicte**: continuar / actualitzar / substituir | | |

## Part B · Per ADB (especialistes)

1. Activa les **Opcions per a desenvolupadors** (toca 7 vegades «Número de compilació») i la **Depuració USB**.
2. Al PC, amb [platform-tools](https://developer.android.com/tools/releases/platform-tools):

    ```bash
    adb devices
    ./scripts/android/comprueba-android.sh
    ```

3. Compara el resultat amb la part A. Coincideixen els nivells de pedaç d'Android i del fabricant?
4. **Desactiva la depuració USB i les opcions per a desenvolupadors.**

## Comprovació

- [ ] Sé distingir el pedaç de seguretat de l'actualització del sistema de Google Play.
- [ ] Sé si el meu model encara té suport i fins quan, aproximadament.
- [ ] (Samsung) He revisat Galaxy Store i Auto Blocker.

## Reptes

1. Compara dos mòbils de la classe: quin està més exposat i per què?
2. Dissenya la política d'actualització d'un MDM per a 30 mòbils d'empresa (ajornament, finestra,
   versió mínima, què fer amb els que surten de suport).
