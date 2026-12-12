# 🔴 Proceso profesional de parcheo

!!! abstract "En 1 minuto"
    En una organización no se «actualiza cuando se puede»: hay **inventario**, **prioridades** (lo
    explotado primero), **anillos** de despliegue (pruebas → piloto → todos), **ventanas** de
    mantenimiento, **vuelta atrás** preparada y **métricas**. Y lo que no se puede parchear se **mitiga** y
    se documenta.

## El ciclo

```text
 1 inventario ─► 2 avisos ─► 3 priorizar ─► 4 probar ─► 5 desplegar por anillos ─► 6 verificar ─► 7 informar
       ▲                                                                                     │
       └──────────────────────────── 8 excepciones y mitigaciones ◄────────────────────────────┘
```

| Paso | Qué se hace | Herramientas |
| --- | --- | --- |
| 1. Inventario | Qué hay, qué versión, quién es el responsable | Scripts del curso, GLPI, Intune, Ansible facts, SBOM (Syft) |
| 2. Avisos | Suscribirse a las fuentes | [Calendario y fuentes](../anexos/fuentes.md) |
| 3. Priorizar | Explotado activamente (**CISA KEV**) > probabilidad de explotación (**EPSS**) > gravedad (**CVSS**) > exposición (¿está en Internet?) | KEV, EPSS, Wazuh, OpenVAS/Greenbone |
| 4. Probar | En réplica o en equipos de pruebas, con instantánea previa | Proxmox/Vagrant/Incus, *staging* |
| 5. Desplegar | Anillo 0 (TI) → 1 (piloto, 5–10 %) → 2 (todos) | Ansible, GPO/Intune, Landscape, Foreman/Katello |
| 6. Verificar | Versión instalada, reinicio hecho, servicio en marcha, nuevo escaneo | Scripts de inventario, `needs-restarting`, escáner |
| 7. Informar | Porcentaje parcheado, tiempo medio de parcheo, excepciones | Panel (Grafana, Zabbix) |
| 8. Excepciones | Si no se puede parchear: mitigar (cortafuegos, desactivar la función, aislar) y fijar fecha de revisión | Registro de riesgos |

## Plazos orientativos

| Tipo | Plazo razonable |
| --- | --- |
| En **KEV** o explotado y expuesto a Internet | 24–72 h |
| Crítico (CVSS ≥ 9) | 7 días |
| Alto | 14–30 días |
| Medio y bajo | Ciclo mensual |
| Sistema **muerto** | No hay parche: plan de sustitución con fecha |

(Ajústalos a la normativa que te aplique: ENS, NIS2, ISO 27001, PCI DSS...)

## Saber volver atrás

| Plataforma | Vuelta atrás |
| --- | --- |
| VM | Instantánea del hipervisor **antes** (y bórrala después: las instantáneas no son copias de seguridad) |
| Ubuntu | Núcleo anterior en GRUB; `apt install paquete=versión`; Btrfs/ZFS con instantáneas |
| AlmaLinux | `dnf history undo N`; núcleo anterior; `snapper` con Btrfs |
| Snap | `snap revert paquete` |
| Windows | Configuración → Windows Update → Historial → Desinstalar actualizaciones; `wusa /uninstall /kb:NNNN`; punto de restauración |
| iOS | Retirar una mejora de seguridad en segundo plano; en el resto, no hay vuelta atrás |
| Android | No hay vuelta atrás (anti-rollback): prueba en un equipo antes en empresa |
| Red | Configuración e imagen anterior guardadas; `boot system` con la anterior |

## Métricas que importan

- **% de equipos con el parche** a 7, 14 y 30 días.
- **MTTP** (tiempo medio hasta parchear) por gravedad.
- **Equipos con reinicio pendiente** de más de 7 días.
- **Sistemas muertos** en producción (debería ser 0 o tener excepción firmada).

## Autoevaluación

??? question "1. ¿Qué va antes: un CVSS 9,8 sin explotar en un servidor interno o un CVSS 7,5 en KEV expuesto a Internet?"
    El de KEV expuesto: está siendo explotado y es accesible.

??? question "2. ¿Por qué no se despliega un parche a todos el mismo día?"
    Para detectar problemas en un grupo pequeño (anillos) antes de que afecten a todos.

??? question "3. ¿Una instantánea de VM es una copia de seguridad?"
    No: depende del mismo almacenamiento y degrada el rendimiento si se deja. Es una red de seguridad temporal.
