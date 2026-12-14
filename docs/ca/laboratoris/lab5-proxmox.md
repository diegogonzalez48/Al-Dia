# Lab 5 · Proxmox, PBS i TrueNAS: de zero a 3-2-1

| Camp | Valor |
| --- | --- |
| **Nivell** | 🟡/🔴 |
| **Objectiu** | Muntar un node Proxmox VE 9.3 segur, amb un contenidor i una VM Windows ben configurats, còpies xifrades a Proxmox Backup Server i un TrueNAS que comparteix les ISO i guarda instantànies |
| **Equips** | El node de l'aula (`pve01`) o el Proxmox del grup. PBS i TrueNAS poden ser VM **en un altre node** (o al mateix, només per aprendre) |
| **Scripts** | `scripts/proxmox/comprueba-nodo.sh`, `scripts/proxmox/crea-vm-windows.sh`, `scripts/windows/Comprueba-VM-Proxmox.ps1` |
| **Durada** | 6 h (tres sessions de 2 h) |

```text
            ┌────────────── vmbr0 (VLAN-aware) ──────────────┐
            │                                                 │
   pve01 192.168.150.10      pbs01 192.168.150.20      nas01 192.168.150.30
   ├─ CT 300 ct-web           └─ datastore «copies»     ├─ pool «dades» (mirall)
   └─ VM 110 dc01 (WS 2025)      (xifrat al client)     ├─ NFS iso-proxmox ──► pve01
                                                         └─ instantànies cada hora
```

## Sessió 1 · El node

1. **Maquinari.** Al node (o al PC on el vols instal·lar, amb un USB *live*):

    ```bash
    sudo apt install -y pciutils dmidecode
    sudo bash Al-Dia/scripts/proxmox/comprueba-nodo.sh | tee comprova-$(hostname).txt
    ```

    Apunta el **nivell x86-64**, la controladora de disc i les targetes de xarxa. Hi ha alguna de la taula de
    [problemes coneguts](../virtualitzacio/maquinari.md)?

2. **Repositoris i actualització**: segueix [Proxmox VE 8 i 9](../plataformes/proxmox.md) fins que
   `apt policy proxmox-ve` surti de `pve-no-subscription` i `pveversion` digui 9.3.
3. **Bastionatge** ([taula](../virtualitzacio/proxmox-ve.md)):
    - [ ] 2FA a `root@pam`.
    - [ ] Usuari `nom.cognom@pve` amb el rol `PVEAdmin` i 2FA.
    - [ ] Regla de tallafocs per a 8006 i 22 des de la xarxa de gestió **i després** tallafocs activat.
    - [ ] SSH només amb claus.
4. **Xarxa**: `vmbr0` VLAN-aware i `vmbr1` sense targeta.

## Sessió 2 · Contenidor i Windows

1. **Contenidor Debian 13** amb `pveam`:

    ```bash
    pveam update
    pveam available --section system | grep debian-13
    pveam download local <nom-de-la-plantilla>
    ```

    Crea'l **sense privilegis**, amb *nesting*, a la VLAN 10 (ordre a [Proxmox VE](../virtualitzacio/proxmox-ve.md)).
    Actualitza'l per dins (`pct exec 300 -- apt full-upgrade -y`) i explica per què `pveam update` no ho havia fet.

2. **VM Windows Server 2025** (o Windows 11 26H2):

    ```bash
    ./crea-vm-windows.sh --tipo ws2025 --vmid 110 --nombre dc01 --vlan 10 --iso WS2025_eval.iso          # mira què farà
    ./crea-vm-windows.sh --tipo ws2025 --vmid 110 --nombre dc01 --vlan 10 --iso WS2025_eval.iso --aplica
    ```

    Instal·la-la carregant `vioscsi\2k25\amd64` i `NetKVM\2k25\amd64`, i després `virtio-win-guest-tools.exe`
    ([guia](../virtualitzacio/windows-proxmox.md)).

3. Comprovacions:

    ```powershell
    # Dins de Windows, com a administrador
    powershell -ExecutionPolicy Bypass -File .\Comprueba-VM-Proxmox.ps1
    ```

    ```bash
    # Al node: la secció «VM Windows» ha d'estar tota en verd
    sudo bash Al-Dia/scripts/proxmox/comprueba-nodo.sh
    ```

4. Treu les ISO dels CD i fes una **instantània** `net` de la VM.

## Sessió 3 · Còpies i NAS

1. **PBS** (`pbs01`): instal·la'l, repositoris sense subscripció, datastore `copies`, espai de noms `aula`,
   usuari `pve-aula@pbs` amb `DatastoreBackup` ([guia](../virtualitzacio/pbs.md)).
2. A Proxmox VE: afegeix `pbs01` **amb xifratge**. **Descarrega la clau i la *paper key*** i guarda-les fora.
3. Tasca de còpia nocturna (mode *snapshot*) de la VM 110 i el CT 300. Llança-la a mà un cop (*Run now*).
4. Al PBS: poda (`keep-daily=7, keep-weekly=4`), *garbage collection* diària, verificació setmanal i ✔ *Verify
   new snapshots*.
5. **Restauració de prova**: restaura la VM 110 com a **VM 910** sense xarxa i comprova que arrenca. Restaura un
   sol fitxer del CT 300 amb *File Restore*.
6. **TrueNAS** (`nas01`, VM amb 1 disc d'arrencada i 2 de dades): pool `dades` en mirall, dataset `iso-proxmox`
   compartit per **NFS** només per a `192.168.150.10`, i instantànies cada hora.
7. A Proxmox VE: *Storage → Add → NFS* amb el contingut **ISO image**. Puja-hi la ISO de virtio-win.

## Comprovació

- [ ] `comprueba-nodo.sh` sense avisos a la secció de VM Windows (CPU, disc EFI `ms-cert=2023k`, TPM, agent).
- [ ] El resum de la VM 110 mostra les IP (agent QEMU).
- [ ] El contenidor està actualitzat i és **sense privilegis**.
- [ ] Hi ha una còpia xifrada al PBS i **he restaurat** una VM i un fitxer.
- [ ] Tinc la clau de xifratge del PBS fora del node i fora del PBS.
- [ ] El TrueNAS comparteix les ISO per NFS i té instantànies programades.

## Reptes

1. **3-2-1 de veritat**: munta un segon PBS (un altre grup) i una *sync job* de tipus **pull** cap a ell. Per
   què *pull* i no *push*?
2. **Ransomware**: amb l'usuari `pve-aula@pbs`, intenta esborrar una còpia. Què passa? I amb `root@pam` del
   Proxmox VE?
3. **Connector de TrueNAS**: instal·la el connector oficial en el node, crea un emmagatzematge iSCSI i mou-hi
   el disc d'una VM en calent (*Disk Action → Move Storage*).
4. **Maquinari antic**: si teniu un servidor vell (ProLiant G5–G7, Opteron 6100...), passa-hi
   `comprueba-nodo.sh` i redacta un informe: hi pot anar Proxmox VE 9.3? I Windows Server 2025 en una VM?
