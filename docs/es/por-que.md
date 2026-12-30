# 🟢 Por qué actualizar

!!! abstract "En 1 minuto"
    Cuando un fabricante publica un parche, publica también **la pista** de dónde estaba el fallo.
    Desde ese momento empieza una carrera: los atacantes automatizan el ataque y buscan equipos sin
    parchear. Actualizar pronto es salir de esa carrera. No actualizar no te deja «como estabas»:
    te deja **peor**, porque ahora el fallo es público.

## La carrera que empieza con cada parche

[![El parche, el análisis, el ataque automático y los equipos olvidados](../assets/images/es/carrera-parche.svg){ width="800" loading=lazy }](../assets/images/es/carrera-parche.svg)

Algunos casos reales que se estudian en cualquier curso de seguridad:

| Caso | Qué pasó | La lección |
| --- | --- | --- |
| **WannaCry** (2017) | Un ransomware se propagó solo por la red usando un fallo de SMB de Windows. El parche (MS17-010) llevaba **dos meses publicado**. Paralizó hospitales y empresas. | El parche existía; faltaba aplicarlo. Y los equipos con Windows XP sin soporte eran los más expuestos. |
| **Equifax** (2017) | Robaron datos de unos 147 millones de personas a través de un fallo de Apache Struts que tenía parche **desde hacía semanas**. | Las bibliotecas que van dentro de una aplicación también se actualizan. |
| **Log4Shell** (2021) | Un fallo en una biblioteca de registro de Java (Log4j) presente en miles de productos. | Lo difícil fue **saber dónde estaba**: sin inventario no hay parche posible. |
| **NemesIIS** (dic. 2026) | Microsoft corrigió este fallo de los servidores web IIS (CVE-2026-142748) el día 8. Al día siguiente ya circulaban exploits y en tres días se atacaba en masa. El día 10 hizo falta otro parche urgente, para un segundo fallo (CVE-2026-105519) que ya se explotaba. [SOCRadar](https://socradar.io/blog/cve-2026-105519-iis-zero-day-out-of-band-update/) · [Outpost24](https://outpost24.com/blog/december-2026-patch-tuesday-iis-fixes/) | Un servidor expuesto a Internet no espera a la ventana del mes. Hay que comprobar que están **los dos** parches y reiniciar. |
| **Falsas actualizaciones** (continuo) | Webs comprometidas muestran «Tu navegador está desactualizado, pulsa aquí» y descargan malware. | Las actualizaciones **nunca** llegan por un aviso dentro de una web ni por un correo. |
| **Ataques de día cero a móviles** | Apple y Google publican varias veces al año parches urgentes de fallos que ya se estaban explotando (spyware). | En el móvil, la urgencia es real: actualiza en cuanto llegue. |

## Mitos frecuentes

??? question "«Si funciona, no lo toques»"
    Funcionar y ser seguro son cosas distintas. Un equipo sin parches funciona perfectamente... hasta
    que alguien entra. Lo profesional no es «no tocar»: es **probar antes** y **saber volver atrás**
    (lo verás en el nivel 3).

??? question "«Yo no tengo nada que les interese»"
    La mayoría de ataques no te eligen a ti: escanean Internet entero buscando cualquier equipo
    vulnerable. Tu ordenador sirve para minar criptomonedas, enviar spam, atacar a otros o pedir un
    rescate por tus fotos.

??? question "«Las actualizaciones lo hacen ir lento»"
    A veces una versión nueva pide más recursos, pero las **de seguridad** casi nunca. Si un equipo ya
    no puede con la versión con soporte, el problema es que ha llegado a su fin de vida, y la solución
    es otro sistema (por ejemplo, un Linux ligero) o renovarlo, no quedarse sin parches.

??? question "«Tengo antivirus, no hace falta»"
    El antivirus detecta programas conocidos; el parche **cierra la puerta** por la que entran.
    Son capas distintas y hacen falta las dos. Además, el propio antivirus también se actualiza.

??? question "«El móvil se actualiza solo»"
    El sistema, quizá. Pero hay **varias capas**: el parche del fabricante, el de Google Play, las apps
    de Google Play, las de la tienda del fabricante... y cuando el móvil deja de tener soporte, no
    llega nada. Lo verás en [Android](plataformas/android.md) y [Samsung](plataformas/samsung.md).

## Lo que nadie actualiza (y es justo lo que se ataca)

- El **router** de casa y la cámara IP.
- El **firmware** (BIOS/UEFI) del ordenador.
- Las **extensiones** del navegador y los complementos.
- Programas instalados «a mano» desde una web hace años.
- El **móvil antiguo** que quedó para los niños o como cámara.
- Los equipos con un sistema **muerto** (Windows 7, Android 10...): ya no tienen parches, por mucho que
  pulses «buscar actualizaciones».

## Autoevaluación

??? question "1. ¿Por qué es más peligroso un equipo sin parchear *después* de que salga el parche?"
    Porque el parche revela dónde estaba el fallo; los atacantes lo analizan y lo atacan en masa.

??? question "2. Una web te dice que tu navegador está desactualizado y te ofrece un botón. ¿Qué haces?"
    Cerrarla. El navegador se actualiza desde su propio menú (Ayuda → Acerca de) o desde la tienda
    del sistema, nunca desde un aviso de una web.

??? question "3. ¿Qué enseñó Log4Shell a los administradores?"
    Que sin **inventario** de qué software (y qué bibliotecas) hay en cada sitio no se puede parchear.
