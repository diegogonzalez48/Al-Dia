# 🔴 Procés professional d'actualització

!!! abstract "En 1 minut"
    En una organització no s'«actualitza quan es pot»: hi ha **inventari**, **prioritats** (primer el
    que s'explota), **anells** de desplegament (proves → pilot → tothom), **finestres** de manteniment,
    **tornada enrere** preparada i **mètriques**. I el que no es pot actualitzar es **mitiga** i es documenta.

## El cicle

```text
 1 inventari ─► 2 avisos ─► 3 prioritzar ─► 4 provar ─► 5 desplegar per anells ─► 6 verificar ─► 7 informar
       ▲                                                                                      │
       └──────────────────────────── 8 excepcions i mitigacions ◄───────────────────────────────┘
```

| Pas | Què es fa | Eines |
| --- | --- | --- |
| 1. Inventari | Què hi ha, quina versió, qui n'és el responsable | Scripts del curs, GLPI, Intune, Ansible facts, SBOM (Syft) |
| 2. Avisos | Subscriure's a les fonts | [Calendari i fonts](../annexos/fonts.md) |
| 3. Prioritzar | Explotat activament (**CISA KEV**) > probabilitat d'explotació (**EPSS**) > gravetat (**CVSS**) > exposició (és a Internet?) | KEV, EPSS, Wazuh, OpenVAS/Greenbone |
| 4. Provar | En rèplica o en equips de proves, amb instantània prèvia | Proxmox/Vagrant/Incus, *staging* |
| 5. Desplegar | Anell 0 (TI) → 1 (pilot, 5–10 %) → 2 (tothom) | Ansible, GPO/Intune, Landscape, Foreman/Katello |
| 6. Verificar | Versió instal·lada, reinici fet, servei en marxa, nou escaneig | Scripts d'inventari, `needs-restarting`, escàner |
| 7. Informar | Percentatge d'equips al dia, temps mitjà fins a aplicar el pedaç, excepcions | Tauler (Grafana, Zabbix) |
| 8. Excepcions | Si no es pot aplicar el pedaç: mitigar (tallafocs, desactivar la funció, aïllar) i fixar data de revisió | Registre de riscos |

## Terminis orientatius

| Tipus | Termini raonable |
| --- | --- |
| A **KEV** o explotat i exposat a Internet | 24–72 h |
| Crític (CVSS ≥ 9) | 7 dies |
| Alt | 14–30 dies |
| Mitjà i baix | Cicle mensual |
| Sistema **mort** | No hi ha pedaç: pla de substitució amb data |

(Ajusta'ls a la normativa que t'apliqui: ENS, NIS2, ISO 27001, PCI DSS...)

## Saber tornar enrere

| Plataforma | Tornada enrere |
| --- | --- |
| VM | Instantània de l'hipervisor **abans** (i esborra-la després: les instantànies no són còpies de seguretat) |
| Ubuntu | Nucli anterior al GRUB; `apt install paquet=versió`; Btrfs/ZFS amb instantànies |
| AlmaLinux | `dnf history undo N`; nucli anterior; `snapper` amb Btrfs |
| Snap | `snap revert paquet` |
| Windows | Configuració → Windows Update → Historial → Desinstal·la actualitzacions; `wusa /uninstall /kb:NNNN`; punt de restauració |
| iOS | Retirar una millora de seguretat en segon pla; a la resta, no hi ha tornada enrere |
| Android | No hi ha tornada enrere (anti-rollback): prova en un equip abans, a l'empresa |
| Xarxa | Configuració i imatge anterior desades; `boot system` amb l'anterior |

## Mètriques que importen

- **% d'equips amb el pedaç** a 7, 14 i 30 dies.
- **MTTP** (temps mitjà fins a aplicar el pedaç) per gravetat.
- **Equips amb reinici pendent** de més de 7 dies.
- **Sistemes morts** en producció (hauria de ser 0 o tenir una excepció signada).

## Autoavaluació

??? question "1. Què va primer: un CVSS 9,8 sense explotar en un servidor intern o un CVSS 7,5 a KEV exposat a Internet?"
    El de KEV exposat: s'està explotant i és accessible.

??? question "2. Per què no es desplega un pedaç a tothom el mateix dia?"
    Per detectar problemes en un grup petit (anells) abans que afectin tothom.

??? question "3. Una instantània de VM és una còpia de seguretat?"
    No: depèn del mateix emmagatzematge i degrada el rendiment si es deixa. És una xarxa de seguretat temporal.
