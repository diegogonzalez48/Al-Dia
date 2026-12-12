# 🟡 Samsung Galaxy

!!! abstract "En 1 minut"
    A més del que té qualsevol Android, Samsung hi afegeix **la seva botiga** (Galaxy Store) amb apps que
    **només** s'actualitzen des d'allà, el seu butlletí de seguretat (SMR) i plans de suport diferents
    segons el model: **7 anys** des del Galaxy S24; l'S21 es va quedar sense actualitzacions el febrer del 2026.
    One UI 9 (Android 17) es distribueix des del setembre del 2026.

## Les capes d'un Galaxy

| Capa | On |
| --- | --- |
| One UI / Android + pedaç de Samsung | Configuració → Actualització de programari → Baixa i instal·la |
| Actualització del sistema de Google Play | Configuració → Seguretat i privadesa → Actualitzacions |
| Apps de Google | Play Store → Actualitza-ho tot |
| **Apps de Samsung** (Internet, Notes, Good Lock, teclat...) | **Galaxy Store → Menú → Actualitzacions** |
| Apps del sistema de Samsung | De vegades Galaxy Store, de vegades Configuració → Aplicacions → *app* → Informació de l'app a la botiga |
| Galaxy Watch i Buds | App Galaxy Wearable |
| Tauletes, TV, SSD, monitors Samsung | Cadascun pel seu cantó (SmartThings, Samsung Magician...) |

## El que és difícil o poc conegut

- **Pla de suport per model**: consulta la llista oficial de [Samsung Mobile Security](https://security.samsungmobile.com/workScope.smsb).
  Els models passen de mensual a **trimestral** i després a **semestral** abans de desaparèixer. L'S22
  ja és trimestral; l'S21 (excepte l'FE) va sortir de la llista el febrer del 2026.
- **El desplegament és per país i operador**: que un altre amb el teu model ja tingui One UI 9 no vol
  dir que a tu t'arribi avui. No instal·lis firmware d'una altra regió per «avançar-te».
- **Auto Blocker** (Configuració → Seguretat i privadesa): bloqueja la instal·lació d'apps de fonts
  desconegudes, les ordres per USB i les apps malicioses en missatges. Activa'l.
- **Odin i firmware manual**: només amb firmware oficial i sabent què fas. Desbloquejar el carregador
  d'arrencada crema el fusible **Knox** de manera permanent (Samsung Pay, Carpeta segura...).
- **Smart Switch** al PC també actualitza el firmware si el telèfon no pot per OTA.
- **Empresa**: *Knox E-FOTA* permet fixar quina versió de firmware s'instal·la i quan.

## Per ADB

L'[script d'Android](android.md#comprovar-ho-per-adb-nivell-3) detecta un Samsung i mostra a més el
firmware (`ro.build.PDA`), el CSC (regió/operador), la versió de One UI, la de Galaxy Store i si
Auto Blocker està actiu.

## Autoavaluació

??? question "1. Samsung Internet no s'actualitza des de Play Store. On és?"
    A Galaxy Store → Menú → Actualitzacions.

??? question "2. Què vol dir que un model passi a «actualitzacions trimestrals»?"
    Que és a la recta final del seu suport: rep pedaços cada tres mesos i després en deixarà de rebre.
