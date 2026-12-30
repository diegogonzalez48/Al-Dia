# 🟢 Cicle de vida: vius, a punt de morir i morts

!!! abstract "En 1 minut"
    Tot sistema té **data de caducitat**. Després d'aquesta data continua funcionant, però **no rep
    actualitzacions de seguretat**: cada error nou queda obert per sempre. Aquesta pàgina és l'avís: què té suport, què el
    perd aviat i què ja és mort. **Estat a 12/12/2026**; revisa-la cada any.

!!! info "Com llegir les dates"
    - **Suport principal / estàndard**: pedaços i millores.
    - **Suport estès / ESM / ESU / ELS**: només pedaços de seguretat; sovint **de pagament** o amb condicions.
    - **Mort (EOL)**: cap pedaç. Un equip així s'aïlla de la xarxa o se substitueix.
    - Apple **no publica dates**: a la pràctica aplica pedaços a la versió actual i a les dues anteriors.

## 🟢 Amb suport

[![Any de fi de suport dels sistemes principals](../assets/images/ca/linea-soporte.svg){ width="800" loading=lazy }](../assets/images/ca/linea-soporte.svg)

| Sistema | Fi del suport | Notes |
| --- | --- | --- |
| Windows 11 **26H2** | ~oct. 2028 (Home/Pro) · ~oct. 2029 (Enterprise/Education) | Versió actual des del 29/9/2026; arriba com a paquet d'habilitació des de 24H2/25H2 |
| Windows 11 **25H2** | 12/10/2027 (Home/Pro) · 10/10/2028 (Enterprise/Education) | |
| Windows 11 **26H1** | — | Només equips nous amb Snapdragon X2; no passa a 26H2 |
| Windows 11 **Enterprise LTSC 2024** | 9/10/2029 (IoT: 2034) | |
| Windows **Server 2025** | 13/11/2029 principal · 14/11/2034 estès | Hotpatch amb Azure Arc |
| Windows **Server 2022** | 14/10/2031 estès | El principal va acabar el 13/10/2026 |
| Windows **Server 2019** | 9/1/2029 estès | |
| **Microsoft 365 Apps** · **Office LTSC 2024** | sense data · 9/10/2029 | |
| **Ubuntu 26.04 LTS** | 2031 estàndard · 2036 amb Ubuntu Pro | Gratuït per a 5 equips personals |
| **Ubuntu 24.04 LTS** | 2029 estàndard · 2034 amb Ubuntu Pro | |
| **Debian 13** «trixie» | ~ag. 2028 · LTS fins al juny del 2030 | |
| **AlmaLinux / Rocky / RHEL 10** | maig 2035 | 10.3 publicada el 16/11/2026 |
| **AlmaLinux / Rocky / RHEL 9** | maig 2032 | |
| **AlmaLinux / Rocky / RHEL 8** | maig 2029 | |
| **macOS 27** Golden Gate · **26** Tahoe · **15** Sequoia | sense data (Apple) | 26 és l'últim per a Intel; 15 només rep seguretat |
| **iOS / iPadOS 27** | sense data | iPhone 11 i posteriors |
| **Android 17 · 16 · 15 · 14** | segons el fabricant | Les versions que cobreix el butlletí de Google (set. 2026) |
| **Samsung Galaxy S24 i posteriors** · **Pixel 8 i posteriors** | 7 anys des del llançament | |
| **Proxmox VE 9** | per anunciar | |

## 🟡 A punt de morir (pròxims 18 mesos)

| Sistema | Mor | Què cal fer |
| --- | --- | --- |
| **Windows Server 2016** | 12/1/2027 | Migrar a 2025 (des de 2019/2022 ja es pot fer per Windows Update) |
| **Windows 10 Enterprise LTSC 2021** | 12/1/2027 | LTSC 2024 |
| **Galaxy S22** i **S21 FE** | ~febr. 2027 (ja amb actualitzacions trimestrals) | Planificar el canvi |
| **Node.js 22** | 30/4/2027 | Node 24 LTS |
| **Ubuntu 22.04 LTS** | suport estàndard: 2027 | Passar a 24.04/26.04 o activar Ubuntu Pro |
| **CentOS Stream 9** | ~maig 2027 | Stream 10 o AlmaLinux/Rocky |
| **Windows 10** amb **ESU** per a particulars | 12/10/2027 | Windows 11 o Linux; a l'EEE exigeix iniciar sessió amb compte Microsoft |
| **Windows 11 25H2** Home/Pro | 12/10/2027 | Acceptar 26H2 |
| **Python 3.11** | oct. 2027 | 3.13 o 3.14 |
| **macOS 14** Sonoma | a la fase final (Apple no avisa) | Pujar de versió si el Mac ho permet |

## 🔴 Morts (històric)

| Sistema | Va morir | Comentari |
| --- | --- | --- |
| Windows XP | 8/4/2014 | WannaCry (2017) va obligar a publicar un pedaç excepcional |
| Windows Vista | 11/4/2017 | |
| Windows 7 | 14/1/2020 | ESU de pagament fins al gen. 2023 |
| Windows 8.1 | 10/1/2023 | |
| **Windows 10** (22H2) | **14/10/2025** | Només amb ESU o en edicions LTSC |
| Windows 11 21H2 · 22H2 · 23H2 (Home/Pro) | 2023 · 2024 · 11/11/2025 | |
| **Windows 11 24H2** Home/Pro | **13/10/2026** | Enterprise/Education fins al 12/10/2027 |
| **Windows 11 SE** | **oct. 2026** | El sistema dels portàtils escolars |
| Windows Server 2003 · 2008/R2 | 14/7/2015 · 14/1/2020 | |
| Windows Server 2012/R2 | 10/10/2023 | L'últim any d'ESU va acabar el 13/10/2026 |
| Office 2013 · 2016 · 2019 | 11/4/2023 · 14/10/2025 · 14/10/2025 | Exchange 2016/2019 també el 14/10/2025 |
| **Office 2021** / LTSC 2021 | **13/10/2026** | Sense ESU |
| Internet Explorer 11 · Adobe Flash | 15/6/2022 · 31/12/2020 | Encara apareixen en equips industrials |
| Ubuntu 18.04 · 20.04 | 2023 · 2025 (estàndard) | Només amb Ubuntu Pro |
| Ubuntu 24.10 · 25.04 · 25.10 | 2025 · 2026 · jul. 2026 | Les intermèdies duren 9 mesos |
| CentOS 8 · CentOS 7 · CentOS Stream 8 | 31/12/2021 · 30/6/2024 · 31/5/2024 | Origen d'AlmaLinux i Rocky |
| RHEL 7 | 30/6/2024 | ELS de pagament fins al 2028 |
| Debian 10 · Debian 11 (LTS) | 30/6/2024 · 31/8/2026 | Debian 12 va acabar la seguretat normal el juny del 2026 (LTS fins al 2028) |
| **Proxmox VE 8** | **ag. 2026** | Proxmox VE 7: jul. 2024 |
| macOS 12 Monterey · 13 Ventura | 2024 · 2025 | Apple va publicar el 2026 algun pedaç excepcional per a versions molt antigues |
| Android 13 i anteriors | — | Fora del butlletí de seguretat de Google |
| Galaxy S21 / S21+ / S21 Ultra | febr. 2026 | Últim pedaç: gener del 2026 |
| Python 3.9 · 3.10 | oct. 2025 · oct. 2026 | |
| Node.js 18 · 20 | abr. 2025 · 30/4/2026 | |
| PHP 8.1 · **8.2** | 31/12/2025 · **31/12/2026** | Passar a 8.4 o 8.5 |
| **.NET 8** (LTS) · **.NET 9** | **10/11/2026** | Windows Update encara instal·la l'últim pedaç (8.0.34); cal passar a **.NET 10 LTS** (fins al nov. 2028) |
| Visual C++ 2005 · 2008 · 2010 Redistributable | 2016 · 2018 · 2020 | Els deixen instal·lats programes antics; si res no els fa servir, desinstal·la'ls |

!!! warning "Un equip mort no s'«arregla» actualitzant"
    Per moltes vegades que premis *Cerca actualitzacions*, no arribarà res. Opcions, de millor a pitjor:
    **substituir-lo**, **canviar de sistema** (p. ex. un Linux amb suport), **pagar suport estès** si
    n'hi ha, o **aïllar-lo** (sense Internet, en una xarxa separada) i documentar el risc.

## On comprovar una data

- [endoflife.date](https://endoflife.date/) — base de dades oberta amb centenars de productes.
- [Microsoft Lifecycle](https://learn.microsoft.com/ca-es/lifecycle/) i
  [Windows release health](https://learn.microsoft.com/es-es/windows/release-health/).
- [Ubuntu release cycle](https://ubuntu.com/about/release-cycle) · [AlmaLinux](https://wiki.almalinux.org/release-notes/) · [Debian](https://wiki.debian.org/LTS).
- [Samsung Security Updates](https://security.samsungmobile.com/workScope.smsb) (llista de models amb suport).
- [Android Security Bulletins](https://source.android.com/docs/security/bulletin) (versions cobertes).
- [Apple security releases](https://support.apple.com/ca-es/100100).

Els scripts d'inventari del curs **avisen** si el sistema està caducat:
[Linux](laboratoris/lab1-inventari.md), [Windows](laboratoris/lab3-windows.md) i [macOS](plataformes/macos.md).

## Autoavaluació

??? question "1. Un portàtil amb Windows 11 23H2 Home diu «El dispositiu està actualitzat». Ho està?"
    No: 23H2 Home/Pro va morir l'11/11/2025 (i 24H2 el 13/10/2026). Cal passar a 25H2 o 26H2.

??? question "2. Quina diferència hi ha entre el suport estàndard i l'ESM/ESU?"
    L'estès només dona pedaços de seguretat i sol ser de pagament o amb condicions.

??? question "3. Què fas amb un equip industrial que només funciona amb Windows 7?"
    Aïllar-lo de la xarxa (o en una xarxa segmentada sense Internet), documentar el risc i planificar-ne la substitució.
