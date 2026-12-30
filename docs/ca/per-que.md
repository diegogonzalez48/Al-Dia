# 🟢 Per què actualitzar

!!! abstract "En 1 minut"
    Quan un fabricant publica un pedaç (en anglès, *patch*: la correcció d'un error), publica també **la pista** d'on era l'error. Des d'aquell
    moment comença una cursa: els atacants automatitzen l'atac i busquen equips sense actualitzar.
    Actualitzar aviat és sortir d'aquesta cursa. No actualitzar no et deixa «com estaves»: et deixa
    **pitjor**, perquè ara l'error és públic.

## La cursa que comença amb cada pedaç

[![El pedaç, l'anàlisi, l'atac automàtic i els equips oblidats](../assets/images/ca/carrera-parche.svg){ width="800" loading=lazy }](../assets/images/ca/carrera-parche.svg)

Alguns casos reals que s'estudien a qualsevol curs de seguretat:

| Cas | Què va passar | La lliçó |
| --- | --- | --- |
| **WannaCry** (2017) | Un ransomware es va propagar sol per la xarxa amb un error de l'SMB de Windows. El pedaç (MS17-010) feia **dos mesos que s'havia publicat**. Va paralitzar hospitals i empreses. | El pedaç existia; faltava aplicar-lo. I els equips amb Windows XP sense suport eren els més exposats. |
| **Equifax** (2017) | Van robar dades d'uns 147 milions de persones per un error d'Apache Struts que tenia pedaç **des de feia setmanes**. | Les biblioteques que van dins d'una aplicació també s'actualitzen. |
| **Log4Shell** (2021) | Un error en una biblioteca de registre de Java (Log4j) present en milers de productes. | El difícil va ser **saber on era**: sense inventari no hi ha manera d'actualitzar. |
| **NemesIIS** (des. 2026) | Microsoft va corregir aquest error dels servidors web IIS (CVE-2026-142748) el dia 8. L'endemà ja circulaven exploits i en tres dies s'atacava en massa. El dia 10 va caler un altre pedaç urgent, per a un segon error (CVE-2026-105519) que ja s'explotava. [SOCRadar](https://socradar.io/blog/cve-2026-105519-iis-zero-day-out-of-band-update/) · [Outpost24](https://outpost24.com/blog/december-2026-patch-tuesday-iis-fixes/) | Un servidor exposat a Internet no espera la finestra del mes. Cal comprovar que hi ha **tots dos** pedaços i reiniciar. |
| **Actualitzacions falses** (continu) | Webs compromeses mostren «El teu navegador està desactualitzat, prem aquí» i descarreguen programari maliciós. | Les actualitzacions **mai** arriben per un avís dins d'un web ni per un correu. |
| **Atacs de dia zero a mòbils** | Apple i Google publiquen diverses vegades l'any pedaços urgents d'errors que ja s'estaven explotant (programari espia). | Al mòbil, la urgència és real: actualitza tan bon punt arribi. |

## Mites freqüents

??? question "«Si funciona, no ho toquis»"
    Funcionar i ser segur són coses diferents. Un equip sense actualitzar funciona perfectament... fins que
    algú hi entra. El professional no és «no tocar»: és **provar abans** i **saber tornar enrere**
    (ho veuràs al nivell 3).

??? question "«Jo no tinc res que els interessi»"
    La majoria d'atacs no t'escullen a tu: escanegen tot Internet buscant qualsevol equip vulnerable.
    El teu ordinador serveix per minar criptomonedes, enviar correu brossa, atacar altres o demanar un
    rescat per les teves fotos.

??? question "«Les actualitzacions fan que vagi lent»"
    De vegades una versió nova demana més recursos, però les **de seguretat** gairebé mai. Si un equip
    ja no pot amb la versió amb suport, el problema és que ha arribat a la fi de la seva vida, i la
    solució és un altre sistema (per exemple, un Linux lleuger) o renovar-lo, no quedar-se sense actualitzacions.

??? question "«Tinc antivirus, no cal»"
    L'antivirus detecta programes coneguts; el pedaç **tanca la porta** per on entren. Són capes
    diferents i calen totes dues. A més, l'antivirus mateix també s'actualitza.

??? question "«El mòbil s'actualitza sol»"
    El sistema, potser. Però hi ha **diverses capes**: el pedaç del fabricant, el de Google Play, les
    aplicacions de Google Play, les de la botiga del fabricant... i quan el mòbil deixa de tenir suport,
    no arriba res. Ho veuràs a [Android](plataformes/android.md) i [Samsung](plataformes/samsung.md).

## El que ningú actualitza (i és justament el que s'ataca)

- L'**encaminador** (router) de casa i la càmera IP.
- El **firmware** (BIOS/UEFI) de l'ordinador.
- Les **extensions** del navegador i els complements.
- Programes instal·lats «a mà» des d'un web fa anys.
- El **mòbil antic** que va quedar per als nens o com a càmera.
- Els equips amb un sistema **mort** (Windows 7, Android 10...): ja no reben actualitzacions, per molt que premis
  «cerca actualitzacions».

## Autoavaluació

??? question "1. Per què és més perillós un equip sense actualitzar *després* que surti el pedaç?"
    Perquè el pedaç revela on era l'error; els atacants l'analitzen i l'ataquen massivament.

??? question "2. Un web et diu que el teu navegador està desactualitzat i t'ofereix un botó. Què fas?"
    Tancar-lo. El navegador s'actualitza des del seu propi menú (Ajuda → Quant a) o des de la botiga
    del sistema, mai des d'un avís d'un web.

??? question "3. Què va ensenyar Log4Shell als administradors?"
    Que sense **inventari** de quin programari (i quines biblioteques) hi ha a cada lloc no es pot actualitzar.
