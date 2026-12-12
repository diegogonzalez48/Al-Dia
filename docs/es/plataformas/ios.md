# 🟡 iPhone y iPad

!!! abstract "En 1 minuto"
    Activa **todas** las actualizaciones automáticas, incluidas las **mejoras de seguridad en segundo
    plano**, y las de la App Store. iOS 27 funciona en el iPhone 11 y posteriores. Cuando Apple publica
    un parche «urgente» (fallos que ya se explotan), actualiza el mismo día.

## Las capas

| Capa | Dónde |
| --- | --- |
| iOS / iPadOS (incluye firmware y módem) | Ajustes → General → Actualización de software |
| Mejoras de seguridad en segundo plano (desde 26.1) | Ajustes → General → Actualización de software → Actualizaciones automáticas → **Mejoras de seguridad en segundo plano** |
| Apps | Ajustes → App Store → Actualizaciones de apps |
| Ajustes del operador | Aparece un aviso solo; Ajustes → General → Información |
| Apple Watch, AirPods, AirTag | App Watch / automático cerca del iPhone |
| Apps con perfil de empresa o de una tienda alternativa (UE) | Cada tienda por separado |

## Lo difícil o poco conocido

- **Las mejoras en segundo plano** aparecen como «iOS 26.3.1 (a)». Se pueden **retirar** desde el
  mismo menú si dan problemas, cosa que no pasa con una actualización normal.
- **Elegir versión**: al salir una versión mayor, Apple suele permitir quedarse un tiempo en la
  anterior con parches de seguridad. Útil en empresas para probar; no es para siempre.
- **Modo de aislamiento** (*Lockdown Mode*): para personas con riesgo de spyware dirigido. No sustituye
  a actualizar.
- **iPhone sin soporte**: deja de aparecer la versión nueva. Mira si aún recibe parches de seguridad
  de la versión anterior; si no, renuévalo.
- **En empresa o centro educativo**: Apple Business/School Manager + MDM permiten aplazar hasta 90
  días o **forzar** una versión con fecha límite (*Declarative Device Management*). Apple Configurator
  para restaurar dispositivos.
- **Tiendas alternativas en la UE**: las apps instaladas desde otra tienda se actualizan **desde esa tienda**.

## Autoevaluación

??? question "1. ¿Qué tiene de especial una versión «(a)» como iOS 26.3.1 (a)?"
    Es una mejora de seguridad en segundo plano: llega sola y se puede retirar.

??? question "2. ¿Cómo obliga una empresa a que los iPhone actualicen antes de una fecha?"
    Con un MDM que use Declarative Device Management para exigir la versión con fecha límite.
