# 🟡 iPhone i iPad

!!! abstract "En 1 minut"
    Activa **totes** les actualitzacions automàtiques, incloses les **millores de seguretat en segon pla**,
    i les de l'App Store. iOS 27 funciona a l'iPhone 11 i posteriors. Quan Apple publica un pedaç
    «urgent» (errors que ja s'exploten), actualitza el mateix dia.

## Les capes

| Capa | On |
| --- | --- |
| iOS / iPadOS (inclou firmware i mòdem) | Configuració → General → Actualització de programari |
| Millores de seguretat en segon pla (des de 26.1) | Configuració → General → Actualització de programari → Actualitzacions automàtiques → **Millores de seguretat en segon pla** |
| Apps | Configuració → App Store → Actualitzacions d'apps |
| Configuració de l'operador | Apareix un avís sol; Configuració → General → Informació |
| Apple Watch, AirPods, AirTag | App Watch / automàtic a prop de l'iPhone |
| Apps amb perfil d'empresa o d'una botiga alternativa (UE) | Cada botiga a banda |

## El que és difícil o poc conegut

- **Les millores en segon pla** apareixen com a «iOS 26.3.1 (a)». Es poden **retirar** des del mateix
  menú si donen problemes, cosa que no passa amb una actualització normal.
- **Triar versió**: quan surt una versió major, Apple sol permetre quedar-se un temps a l'anterior amb
  pedaços de seguretat. Útil a les empreses per provar; no és per sempre.
- **Mode d'aïllament** (*Lockdown Mode*): per a persones amb risc de programari espia dirigit. No
  substitueix l'actualització.
- **iPhone sense suport**: deixa d'aparèixer la versió nova. Mira si encara rep pedaços de seguretat de
  la versió anterior; si no, renova'l.
- **A l'empresa o al centre educatiu**: Apple Business/School Manager + MDM permeten ajornar fins a 90
  dies o **forçar** una versió amb data límit (*Declarative Device Management*). Apple Configurator per
  restaurar dispositius.
- **Botigues alternatives a la UE**: les apps instal·lades des d'una altra botiga s'actualitzen **des d'aquella botiga**.

## Autoavaluació

??? question "1. Què té d'especial una versió «(a)» com iOS 26.3.1 (a)?"
    És una millora de seguretat en segon pla: arriba sola i es pot retirar.

??? question "2. Com obliga una empresa els iPhone a actualitzar abans d'una data?"
    Amb un MDM que faci servir Declarative Device Management per exigir la versió amb data límit.
