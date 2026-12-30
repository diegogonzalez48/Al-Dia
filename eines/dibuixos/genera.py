"""Genera los dibujos de Al día, en castellano y en catalán.

    python3 eines/dibuixos/genera.py    ->  docs/assets/images/{es,ca}/*.svg

Cada texto se escribe una vez en cada idioma: t("castellano", "catalán").
Los SVG se guardan en el repositorio: la web no carga ningún script ni CDN.
Para cambiar un dibujo, edita este fichero y vuelve a ejecutarlo; no retoques
los SVG a mano. El estilo (estil.py) es el mismo que en MP07, MP08 y MP14.

CADUCA: SUPORT, más abajo, repite fechas de la página «Ciclo de vida».
"""
import pathlib
from estil import *

VERD, VERD_C, GROC, GROC_C = "#2e7d32", "#e3f3e4", "#8a6100", "#fff3cd"
L = "es"
t = lambda es, ca: es if L == "es" else ca


def nota(d, y, *linies):
    d.caixa(28, y, 744, 18 + 22 * len(linies), GRIS_C, VORA, 8)
    for i, l in enumerate(linies):
        d.text(44, y + 24 + i * 22, l, 14, anc="start")


def bloc(d, x, y, w, h, titol, linies=(), color=TEAL, fons=TEAL_C, mida=15):
    d.caixa(x, y, w, h, fons, color, 9, 1.6)
    y0 = y + h / 2 + 5 - len(linies) * 9.5
    d.text(x + w / 2, y0, titol, mida, color, pes=700)
    for i, l in enumerate(linies):
        d.text(x + w / 2, y0 + 20 + i * 18, l, 13, TINTA)


def marca(d, x, y, ok):
    c, p = (VERD, "M-6 0l4 5l8-10") if ok else (VERMELL, "M-5-5l10 10m0-10l-10 10")
    d._(f'<circle cx="{x}" cy="{y}" r="13" fill="{c}"/><path transform="translate({x} {y})" d="{p}" stroke="#fff" stroke-width="3" fill="none" stroke-linecap="round" stroke-linejoin="round"/>')


def mapa():
    d = Dibuix("mapa-curs", 392, t("Por dónde empezar", "Per on començar"),
        t("Nivel 1, para todos: por qué, hábitos, avisos, ciclo de vida y segunda mano. Nivel 2: capas y plataformas, y virtualización. Nivel 3: firmware, capas ocultas, proceso y laboratorios.",
          "Nivell 1, per a tothom: per què, hàbits, avisos, cicle de vida i segona mà. Nivell 2: capes i plataformes, i virtualització. Nivell 3: firmware, capes ocultes, procés i laboratoris."))
    files = ((62, "1", t("Para todos", "Per a tothom"), "1 h", VERD, VERD_C, (t("Por qué", "Per què"), t("Hábitos", "Hàbits"), t("Avisos", "Avisos"), t("Ciclo de vida", "Cicle de vida"), t("2.ª mano", "2a mà")), ""),
             (148, "2", t("Avanzado", "Avançat"), "4–6 h", GROC, GROC_C, (t("Mapa de capas", "Mapa de capes"), t("Tu plataforma", "La teva plataforma")), "Windows · Linux · macOS · iPhone · Android"),
             (234, "2", t("Virtualización", "Virtualització"), t("también nivel 2", "també nivell 2"), GROC, GROC_C, ("Hardware" if L == "es" else "Maquinari", "Proxmox VE", "PBS", "TrueNAS"), ""),
             (320, "3", t("Especialista", "Especialista"), "8–12 h", VERMELL, VERMELL_C, ("Firmware", t("Capas ocultas", "Capes ocultes"), t("Proceso", "Procés"), "Labs 1–5"), ""))
    for k, (y, n, nom, h, c, f, pag, sub) in enumerate(files):
        d.caixa(28, y, 744, 56, f, c, 10, 1.6); d.numero(54, y + 28, n, c)
        d.text(76, y + 25, nom, 15, c, "start", 700); d.text(76, y + 43, h, 13, SUAU, "start")
        x0, W0 = 208, 552; w = W0 / len(pag)
        for i, p in enumerate(pag):
            x = x0 + i * w
            d.caixa(x + 4, y + 9, w - 18, 38, FONS, c, 6, 1.2)
            if sub and i == 1: d.text(x + w / 2 - 5, y + 25, p, 14, pes=600); d.text(x + w / 2 - 5, y + 41, sub, 11.5, SUAU)
            else: d.text(x + w / 2 - 5, y + 33, p, 14, pes=600)
            if i < len(pag) - 1: d.linia([(x + w - 13, y + 28), (x + w + 3, y + 28)], c, 2.2, fletxa=True)
        if k < 3: d.linia([(118, y + 57), (118, y + 84)], TINTA, 2.2, fletxa=True)
    return d


def cursa():
    d = Dibuix("carrera-parche", 366, t("La carrera que empieza con cada parche", "La cursa que comença amb cada pedaç"),
        t("Día 0, se publica el parche. En los días siguientes se analiza. Después llega el ataque automatizado. El equipo que actualiza pronto sale de la carrera; el olvidado sigue expuesto.",
          "Dia 0, es publica el pedaç. Els dies següents s'analitza. Després arriba l'atac automatitzat. L'equip que actualitza aviat surt de la cursa; l'oblidat continua exposat."))
    fases = ((t("Día 0", "Dia 0"), t("Sale el parche", "Surt el pedaç"), t("y la pista del fallo", "i la pista de l'error"), TEAL, TEAL_C), (t("Horas o días", "Hores o dies"), t("Lo analizan", "L'analitzen"), t("¿qué ha cambiado?", "què ha canviat?"), GROC, GROC_C),
             (t("Días o semanas", "Dies o setmanes"), t("Ataque automático", "Atac automàtic"), t("escaneos masivos", "escanejos massius"), TARONJA, TARONJA_C), (t("Meses o años", "Mesos o anys"), t("Equipos olvidados", "Equips oblidats"), t("siguen cayendo", "continuen caient"), VERMELL, VERMELL_C))
    for i, (q, a, b, c, f) in enumerate(fases):
        x = 28 + i * 190
        d.text(x + 87, 74, q, 14, c, pes=700); bloc(d, x, 84, 174, 60, a, (b,), c, f)
        if i < 3: d.linia([(x + 174, 114), (x + 189, 114)], TINTA, 2.5, fletxa=True)
    for y, n, trams in ((172, t("Quien actualiza el primer día", "Qui actualitza el primer dia"), ((28, 122, VERMELL, t("expuesto", "exposat")), (124, 772, VERD, t("protegido", "protegit")))),
                        (236, t("Quien lo deja para luego", "Qui ho deixa per a després"), ((28, 772, VERMELL, t("expuesto, y cada día hay más gente que sabe entrar", "exposat, i cada dia hi ha més gent que sap entrar-hi")),))):
        d.text(28, y, n, 14, anc="start", pes=600)
        for a, b, c, s in trams: d.caixa(a, y + 8, b - a, 30, c, c, 5); d.text((a + b) / 2, y + 28, s, 14, "#ffffff", pes=600)
    nota(d, 292, t("El dibujo no está a escala. En diciembre de 2026, un fallo de IIS ya se atacaba en masa a los pocos días", "El dibuix no és a escala. El desembre de 2026, un error d'IIS ja s'atacava en massa al cap de pocs dies"),
         t("de salir el parche: la segunda fase puede durar horas.", "de sortir el pedaç: la segona fase pot durar hores."))
    return d


def capes():
    d = Dibuix("doce-capas", 538, t("Doce capas: ¿cuáles se actualizan solas?", "Dotze capes: quines s'actualitzen soles?"),
        t("Se actualizan solas el núcleo, el sistema base, los componentes, las tiendas, los repositorios añadidos y las aplicaciones autoactualizables. Pocas veces, el firmware y las claves de arranque. Nunca solas: gestores de terceros, gestores de lenguaje, programas sueltos e imágenes.",
          "S'actualitzen soles el nucli, el sistema base, els components, les botigues, els repositoris afegits i les aplicacions que s'autoactualitzen. Poques vegades, el firmware i les claus d'arrencada. Mai soles: gestors de tercers, gestors de llenguatge, programes solts i imatges."))
    S, P, N = 0, 1, 2
    capa = ((12, t("Imágenes y plantillas", "Imatges i plantilles"), "Docker, Vagrant, ISO", N, t("se reconstruyen", "es reconstrueixen")), (11, t("Sueltos", "Solts"), "AppImage, /opt, C:\\Tools", N, t("a mano", "a mà")),
            (10, t("Se actualizan ellas", "S'actualitzen elles"), "Chrome, Zoom, Office", S, t("si tienen permisos", "si tenen permisos")), (9, t("Gestores de lenguaje", "Gestors de llenguatge"), "pip, npm, cargo", N, t("a mano", "a mà")),
            (8, t("Repositorios añadidos", "Repositoris afegits"), "PPA, EPEL, Docker", S, t("con apt o dnf", "amb apt o dnf")), (7, t("Gestores de terceros", "Gestors de tercers"), "winget, Homebrew", N, t("hay que lanzarlos", "cal llançar-los")),
            (6, t("Tiendas", "Botigues"), "Play, App Store, Snap", S, t("cada una por su lado", "cadascuna a banda")), (5, t("Componentes aparte", "Components a banda"), "Defender, WebView", S, t("por su canal", "pel seu canal")),
            (4, t("Sistema base", "Sistema base"), "Windows Update, apt", S, t("si está configurado", "si està configurat")), (3, t("Núcleo", "Nucli"), "Linux, Windows, XNU", S, t("solo tras reiniciar", "només en reiniciar")),
            (2, t("Claves de arranque", "Claus d'arrencada"), "Secure Boot 2023", P, t("si el fabricante deja", "si el fabricant ho permet")), (1, "Firmware", "BIOS/UEFI, SSD", P, t("pocas veces", "poques vegades")))
    est = {S: (VERD, VERD_C, t("Sola", "Sola")), P: (GROC, GROC_C, t("A veces", "De vegades")), N: (VERMELL, VERMELL_C, "No")}
    for i, (n, a, b, e, q) in enumerate(capa):
        y = 60 + i * 34; c, f, s = est[e]
        d.caixa(28, y, 744, 30, f, c, 5, 1.2)
        d.text(56, y + 20, str(n), 14, c, "end", 700); d.text(70, y + 20, a, 14, anc="start", pes=700); d.text(262, y + 20, b, 13, SUAU, "start")
        d.caixa(478, y + 4, 84, 22, c, c, 5); d.text(520, y + 20, s, 13, "#ffffff", pes=700); d.text(576, y + 20, q, 13, anc="start")
    nota(d, 478, t("«Buscar actualizaciones» suele cubrir solo las capas 3, 4 y 5. Las rojas dependen de que alguien se acuerde.", "«Cerca actualitzacions» sol cobrir només les capes 3, 4 i 5. Les vermelles depenen que algú se'n recordi."))
    return d


def passos():
    d = Dibuix("cinco-pasos", 238, t("Instalar es solo un paso de cinco", "Instal·lar és només un pas de cinc"),
        t("Inventario, canal, actualizar, reiniciar y verificar. Si falla la verificación, se vuelve atrás.", "Inventari, canal, actualitzar, reiniciar i verificar. Si falla la verificació, es torna enrere."))
    p = ((t("Inventario", "Inventari"), t("¿qué hay?", "què hi ha?"), TEAL, TEAL_C), ("Canal", t("¿por dónde?", "per on?"), TEAL, TEAL_C), (t("Actualizar", "Actualitzar"), t("con copia hecha", "amb còpia feta"), BLAU, BLAU_C),
         ("Reiniciar", t("o no protege", "o no protegeix"), TARONJA, TARONJA_C), ("Verificar", t("¿ha funcionado?", "ha funcionat?"), VERD, VERD_C))
    for i, (a, b, c, f) in enumerate(p):
        x = 28 + i * 153; bloc(d, x, 64, 132, 62, a, (b,), c, f)
        if i < 4: d.linia([(x + 134, 95), (x + 151, 95)], TINTA, 2.5, fletxa=True)
    d.linia([(706, 130), (706, 154), (400, 154), (400, 134)], VERMELL, 2.2, "6 4", fletxa=True)
    d.text(553, 174, t("si falla, volver atrás", "si falla, tornar enrere"), 14, VERMELL, pes=600)
    nota(d, 186, t("Los dos pasos que más se olvidan son el primero (nadie sabe que existe) y el cuarto (instalado, sin reiniciar).", "Els dos passos que més s'obliden són el primer (ningú sap que existeix) i el quart (instal·lat, sense reiniciar)."))
    return d


# (nombre, fin del soporte normal, fin del soporte extendido o None, nota) — años con decimales
SUPORT = (("Windows Server 2016", None, 2027.03), ("Windows 11 25H2 (Home/Pro)", 2027.78, None), ("Windows 10 + ESU", None, 2027.78), ("Windows 11 26H2 (Home/Pro)", 2028.78, None),
          ("Windows Server 2022", None, 2031.78), ("Windows Server 2025", 2029.87, 2034.87), ("Debian 13", 2028.6, 2030.5), ("Ubuntu 24.04 LTS", 2029.4, 2034.3), ("Ubuntu 26.04 LTS", 2031.4, 2036.3), ("AlmaLinux 9", 2027.4, 2032.4), ("AlmaLinux 10", 2030.4, 2035.4))


def suport():
    d = Dibuix("linea-soporte", 470, t("¿Hasta cuándo llega cada uno?", "Fins quan arriba cadascun?"),
        t("Años de fin de soporte: ", "Anys de fi de suport: ") + "; ".join(f"{n}, {int(e or p)}" for n, p, e in SUPORT) + ".")
    X = lambda a: 232 + (a - 2027) * 54
    for a in range(2027, 2037):
        d.linia([(X(a), 78), (X(a), 402)], VORA, 1); d.text(X(a) + 27, 74, str(a), 13, SUAU, pes=600)
    for i, (n, p, e) in enumerate(SUPORT):
        y = 86 + i * 28.5; d.text(222, y + 16, n, 13.5, anc="end", pes=600)
        if e: d.caixa(X(2027), y, X(min(e, 2036.7)) - X(2027), 21, TARONJA_C, TARONJA, 4, 1.3)
        if p: d.caixa(X(2027), y, X(p) - X(2027), 21, VERD, VERD, 4)
    d._(f'<rect x="28" y="415" width="16" height="14" rx="3" fill="{VERD}"/><rect x="236" y="415" width="16" height="14" rx="3" fill="{TARONJA_C}" stroke="{TARONJA}"/>')
    d.text(52, 427, t("Soporte normal", "Suport normal"), 14, anc="start", pes=600); d.text(260, 427, t("Solo parches de seguridad; a veces, de pago o con condiciones", "Només pedaços de seguretat; de vegades, de pagament o amb condicions"), 14, anc="start")
    d.text(28, 453, t("Donde acaba la barra, cada fallo nuevo se queda abierto para siempre. Fechas exactas, en las tablas.", "On acaba la barra, cada error nou queda obert per sempre. Dates exactes, a les taules."), 14, SUAU, "start")
    return d


def anells():
    d = Dibuix("anillos", 500, t("El ciclo, y los tres anillos", "El cicle, i els tres anells"),
        t("Ocho pasos: inventario, avisos, priorizar, probar, desplegar por anillos, verificar, informar y excepciones. Los anillos son el equipo de TI, un piloto del 5 al 10 por ciento y, al final, todos.",
          "Vuit passos: inventari, avisos, prioritzar, provar, desplegar per anells, verificar, informar i excepcions. Els anells són l'equip de TI, un pilot del 5 al 10 per cent i, al final, tothom."))
    n = (t("Inventario", "Inventari"), t("Avisos", "Avisos"), t("Priorizar", "Prioritzar"), t("Probar", "Provar"), t("Desplegar", "Desplegar"), t("Verificar", "Verificar"), t("Informar", "Informar"), t("Excepciones", "Excepcions"))
    for i in range(8):
        x = 28 + (i if i < 4 else 7 - i) * 196; y = 60 if i < 4 else 142
        c, f = ((TARONJA, TARONJA_C) if i == 4 else (LILA, LILA_C) if i == 7 else (TEAL, TEAL_C))
        d.caixa(x, y, 156, 48, f, c, 9, 1.6); d.numero(x + 24, y + 24, i + 1, c); d.text(x + 46, y + 29, n[i], 15, c, "start", 700)
        if i < 3: d.linia([(x + 156, y + 24), (x + 194, y + 24)], TINTA, 2.5, fletxa=True)
        elif i == 3: d.linia([(x + 78, y + 48), (x + 78, 140)], TINTA, 2.5, fletxa=True)
        elif i < 7: d.linia([(x, y + 24), (x - 38, y + 24)], TINTA, 2.5, fletxa=True)
    d.linia([(106, 142), (106, 110)], TINTA, 2.5, fletxa=True)
    d.linia([(106, 206), (694, 206)], VORA, 1.5); d.text(28, 236, t("El paso 5, de cerca", "El pas 5, de prop"), 16, TARONJA, "start", 700)
    for r, c, f in ((92, VERD, VERD_C), (62, GROC, GROC_C), (30, TARONJA, TARONJA_C)): d._(f'<circle cx="140" cy="342" r="{r}" fill="{f}" stroke="{c}" stroke-width="2"/>')
    for y, s, c in ((347, "0", TARONJA), (300, "1", GROC), (268, "2", VERD)): d.text(140, y, s, 16, c, pes=700)
    for i, (a, b, q, c) in enumerate(((t("Anillo 0 · Informática", "Anell 0 · Informàtica"), t("Los equipos de quien sabe arreglarlos.", "Els equips de qui els sap arreglar."), "", TARONJA), (t("Anillo 1 · Piloto, del 5 al 10 %", "Anell 1 · Pilot, del 5 al 10 %"), t("Gente de cada departamento, avisada.", "Gent de cada departament, avisada."), "", GROC),
                                     (t("Anillo 2 · Todos", "Anell 2 · Tothom"), t("Con ventana de mantenimiento.", "Amb finestra de manteniment."), "", VERD))):
        y = 270 + i * 58; d.caixa(262, y - 18, 5, 44, c, c, 2); d.text(280, y, a, 15, c, "start", 700); d.text(280, y + 20, b, 14, anc="start")
    d.caixa(568, 262, 204, 132, VERMELL_C, VERMELL, 9, 1.6)
    d.text(670, 290, t("¿Algo falla?", "Falla alguna cosa?"), 15, VERMELL, pes=700)
    for i, s in enumerate((t("No se pasa al", "No es passa a"), t("anillo siguiente.", "l'anell següent."), t("Se vuelve atrás", "Es torna enrere"), t("y se investiga.", "i s'investiga."))): d.text(670, 313 + i * 19, s, 14)
    nota(d, 446, t("Lo que ya se está explotando y da a Internet no espera semanas: mismos anillos, en horas.", "El que ja s'està explotant i és a Internet no espera setmanes: els mateixos anells, en hores."))
    return d


def secure():
    d = Dibuix("secure-boot", 480, t("Secure Boot: quién firma a quién", "Secure Boot: qui signa a qui"),
        t("La clave PK del fabricante autoriza la KEK, y la KEK autoriza cambios en db y dbx. En db, tres certificados de 2023 relevan a los de 2011. dbx es la lista de lo prohibido.",
          "La clau PK del fabricant autoritza la KEK, i la KEK autoritza canvis a db i dbx. A db, tres certificats del 2023 rellevan els del 2011. dbx és la llista del que està prohibit."))
    bloc(d, 28, 64, 200, 70, "PK", (t("la del fabricante", "la del fabricant"),), SUAU, GRIS_C, 17)
    bloc(d, 286, 64, 228, 70, "KEK", (t("puede cambiar las listas", "pot canviar les llistes"),), LILA, LILA_C, 17)
    d.linia([(228, 99), (282, 99)], TINTA, 2.5, fletxa=True); d.linia([(514, 99), (568, 99)], TINTA, 2.5, fletxa=True)
    d.linia([(400, 134), (400, 162)], TINTA, 2.5, fletxa=True)
    bloc(d, 572, 64, 200, 70, "dbx", (t("lo que está prohibido", "el que està prohibit"),), VERMELL, VERMELL_C, 17)
    d.caixa(28, 166, 744, 224, VERD_C, VERD, 12, 1.6); d.text(46, 192, "db", 17, VERD, "start", 700); d.text(74, 192, t("· lo que puede arrancar", "· el que pot arrencar"), 14, anc="start")
    d.text(200, 216, "2011", 14, SUAU, pes=700); d.text(474, 216, "2023", 14, VERD, pes=700); d.text(690, 216, t("Para qué", "Per a què"), 14, SUAU, pes=700)
    for i, (a, b, q) in enumerate((("Windows Production PCA", "Windows UEFI CA", "Windows"), ("Microsoft UEFI CA", "Microsoft UEFI CA", t("shim de Linux", "shim de Linux")), ("", "Microsoft Option ROM CA", t("tarjetas", "targetes")))):
        y = 226 + i * 52
        if a: d.caixa(66, y, 268, 40, GRIS_C, SUAU, 7, 1.3, "6 4"); d.text(200, y + 25, a, 14, SUAU)
        else: d.text(200, y + 25, t("(nuevo)", "(nou)"), 14, SUAU)
        d.linia([(338, y + 20), (352, y + 20)], TINTA, 2.2, fletxa=True) if a else None
        d.caixa(356, y, 236, 40, FONS, VERD, 7, 1.8); d.text(474, y + 25, b, 14, VERD, pes=700); d.text(690, y + 25, q, 14)
    nota(d, 402, t("Los de 2011 han caducado: el equipo arranca igual, pero sin los de 2023 no recibe correcciones del arranque.", "Els del 2011 han caducat: l'equip arrenca igual, però sense els del 2023 no rep correccions de l'arrencada."),
         t("Orden: primero las claves de la UEFI; después, el shim o el gestor de arranque.", "Ordre: primer les claus de la UEFI; després, el shim o el gestor d'arrencada."))
    return d


def copies():
    d = Dibuix("copia-321", 376, t("3-2-1: que un intruso no pueda borrarlo todo", "3-2-1: que un intrús no pugui esborrar-ho tot"),
        t("Proxmox VE envía copias al PBS principal con un usuario que no puede borrar. El PBS de otro edificio va a buscarlas: la conexión sale de él.", "Proxmox VE envia còpies al PBS principal amb un usuari que no pot esborrar. El PBS d'un altre edifici va a buscar-les: la connexió surt d'ell."))
    d.caixa(28, 62, 476, 216, GRIS_C, SUAU, 12, 1.5); d.text(44, 86, t("En el centro", "Al centre"), 14, SUAU, "start", 700)
    d.caixa(562, 62, 210, 216, VERD_C, VERD, 12, 1.5); d.text(578, 86, t("En otro edificio", "En un altre edifici"), 14, VERD, "start", 700)
    for x, n, a, b, c in ((104, 1, "Proxmox VE", t("los datos en uso", "les dades en ús"), BLAU), (416, 2, "pbs01", t("copia cada noche", "còpia cada nit"), TEAL), (667, 3, t("PBS remoto", "PBS remot"), t("copia de la copia", "còpia de la còpia"), VERD)):
        d.servidor(x, 166, c); d.numero(x - 40, 140, n, c); d.text(x, 218, a, 16, c, pes=700); d.text(x, 238, b, 13)
    d.linia([(136, 160), (384, 160)], BLAU, 3, fletxa=True); d.text(258, 148, t("envía copias cifradas", "envia còpies xifrades"), 14, BLAU, pes=600)
    d.text(258, 182, "DatastoreBackup:", 13, SUAU, mono=True); d.text(258, 200, t("no puede podar ni borrar", "no pot podar ni esborrar"), 13, SUAU)
    d.linia([(634, 160), (450, 160)], VERD, 3, fletxa=True); d.etiqueta(533, 134, "pull", VERD, FONS, 14)
    nota(d, 294, t("Con «pull», la conexión sale del PBS remoto. Si alguien toma el control de Proxmox o de pbs01,", "Amb «pull», la connexió surt del PBS remot. Si algú pren el control de Proxmox o de pbs01,"),
         t("no encuentra ninguna clave para borrar la tercera copia. Y guarda la clave de cifrado fuera de los tres.", "no hi troba cap clau per esborrar la tercera còpia. I desa la clau de xifratge fora de tots tres."))
    return d


def falsa():
    d = Dibuix("verdadera-falsa", 392, t("¿De dónde ha salido ese aviso?", "D'on ha sortit aquest avís?"),
        t("Las actualizaciones de verdad llegan por Configuración, por la tienda o por el menú del programa. Las falsas llegan por una web, un mensaje o una llamada, y con prisa.", "Les actualitzacions de veritat arriben per Configuració, per la botiga o pel menú del programa. Les falses arriben per un web, un missatge o una trucada, i amb pressa."))
    for x, ok, tit, c, f, ll in ((28, True, t("De verdad: la buscas tú", "De veritat: la busques tu"), VERD, VERD_C, ((t("Configuración del aparato", "Configuració de l'aparell"), t("Windows Update, Actualización de software", "Windows Update, Actualització de programari")), (t("La tienda oficial", "La botiga oficial"), "Google Play, App Store, Microsoft Store"), (t("El menú del propio programa", "El menú del mateix programa"), t("Ayuda → Acerca de", "Ajuda → Quant a")))),
                                 (408, False, t("Falsa: te busca ella a ti", "Falsa: et busca ella a tu"), VERMELL, VERMELL_C, ((t("Una web", "Un web"), t("«Tu navegador está desactualizado»", "«El teu navegador està desactualitzat»")), (t("Un SMS, un correo o un chat", "Un SMS, un correu o un xat"), t("con un enlace, un .apk o un .exe", "amb un enllaç, un .apk o un .exe")), (t("Una llamada de «Microsoft»", "Una trucada de «Microsoft»"), t("te pide instalar AnyDesk o TeamViewer", "et demana instal·lar AnyDesk o TeamViewer"))))):
        d.caixa(x, 62, 364, 252, f, c, 12, 1.6); marca(d, x + 28, 88, ok); d.text(x + 50, 94, tit, 17, c, "start", 700)
        for i, (a, b) in enumerate(ll):
            y = 114 + i * 64; d.caixa(x + 14, y, 336, 54, FONS, VORA, 8); d.text(x + 28, y + 22, a, 15, anc="start", pes=700); d.text(x + 28, y + 42, b, 13, SUAU, "start")
    nota(d, 328, t("¿Dudas? Cierra el aviso o cuelga, y busca tú la actualización desde Configuración. Si era de verdad, estará allí.", "Dubtes? Tanca l'avís o penja, i busca tu l'actualització des de Configuració. Si era de veritat, hi serà."))
    return d


if __name__ == "__main__":
    base = pathlib.Path(__file__).resolve().parents[2] / "docs/assets/images"
    for L in ("es", "ca"):
        (base / L).mkdir(parents=True, exist_ok=True)
        for f in (mapa, cursa, capes, passos, suport, anells, secure, copies, falsa):
            d = f()
            (base / L / f"{d.nom}.svg").write_text(d.svg(), encoding="utf-8")
