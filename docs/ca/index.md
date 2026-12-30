# Al dia: curs d'actualitzacions

Gairebé tots els atacs que surten a les notícies entren per alguna cosa que **ja tenia solució publicada**. Aquest
curs ensenya a mantenir al dia *tot* el que hi ha en un equip, no només «el sistema»: el firmware, les
botigues d'aplicacions, els paquets de Python, les extensions del navegador, l'encaminador, el mòbil...

!!! abstract "En una frase"
    Actualitzar és **tancar portes que altres ja saben obrir**. El que no s'actualitza sol, algú ha de
    saber que existeix, i el que ja no té suport s'ha de substituir.

## Tres nivells, un mateix curs

| Nivell | Per a qui | Què aconsegueixes | Temps |
| --- | --- | --- | --- |
| 🟢 **1 · Per a tothom** | Qualsevol persona amb un mòbil o un ordinador | Entendre el risc, crear deu hàbits i saber on és el botó d'actualitzar a cada aparell | 1 h |
| 🟡 **2 · Usuari avançat** | Qui ajuda la família o els companys, suport tècnic | Conèixer totes les capes de cada plataforma i les ordres per revisar-les | 4–6 h |
| 🔴 **3 · Especialista** | Administradors de sistemes i ciberseguretat | Firmware i Secure Boot, capes ocultes, procés professional, laboratoris i scripts | 8–12 h |

```text
 🟢 Per què ─► Hàbits ─► Avisos ─► Cicle de vida ─► Segona mà
                             │
 🟡 Mapa de capes ─► Windows · Ubuntu · AlmaLinux · macOS · iPhone · Android · Samsung
                             │
 🟡 Virtualització ─► Maquinari · Proxmox VE · Windows a Proxmox · PBS · TrueNAS
                             │
 🔴 Firmware ─► Capes ocultes ─► Procés ─► Laboratoris 1–5
```

!!! tip "Com fer servir el web"
    - Cada pàgina comença amb un requadre **«En 1 minut»** i acaba amb una **autoavaluació**.
    - Les ordres de cada sistema van en **pestanyes**. Copia-les amb el botó de la cantonada.
    - Els scripts són a la carpeta [`scripts/`](https://github.com/diegogonzalez48/Al-Dia/tree/main/scripts)
      del repositori i el web els mostra **tal com són**. Els seus missatges estan en castellà.
    - Els scripts d'**inventari només llegeixen**: no canvien res. Els pots executar sense por.

## Què ha canviat el 2026 (i per què aquest curs no és del 2020)

- Els **certificats de Secure Boot del 2011 van caducar** el juny i l'octubre del 2026. L'equip continua
  arrencant, però sense els del 2023 deixa de rebre correccions de l'arrencada. → [Firmware](especialistes/firmware.md)
- **Windows 10** sense suport des de l'octubre del 2025 (ESU gratuït per a particulars fins al 12/10/2027) i
  **Windows 11 24H2 Home/Pro** sense suport des del 13/10/2026. → [Cicle de vida](cicle-de-vida.md)
- **Android** publica gairebé tots els pedaços per trimestres i, des del 30/9/2026, comença a exigir
  desenvolupadors verificats també fora de Google Play. → [Android](plataformes/android.md)
- **Apple** va substituir les «respostes ràpides de seguretat» per les **millores de seguretat en segon
  pla**, i macOS 26 Tahoe és l'últim per a Mac amb Intel. → [macOS](plataformes/macos.md)
- **Ubuntu 26.04 LTS** porta `sudo-rs` i coreutils en Rust, i **AlmaLinux 10.3** va sortir el 16/11/2026.

*Autor: Diego González · Llicència del contingut: CC BY-SA 4.0 · Estat revisat el 14/12/2026.*
