# STEAL & SURVIVE 2027 — `RC9` Multiplayer Test Report (`2 / 4 / 8` Spieler)

- **Version:** `v3.0.0-rc9` · **Testdatum (UTC):** `2026-12-04`
- **Zugehöriges Gate:** `G18` (**`BLOCKED`** — echter Roblox Studio Local Server nicht verfügbar)
- **Umgebung:** Headless Linux `6.1.158+ x86_64` — **kein echter Roblox Studio Local Server (`Clients and Servers`) ausführbar.**
- **Methode:** Ergänzende Offline-Luau-VM-Simulation (`1 / 2 / 4 / 8` Mock-Spieler, Plot-Isolation, Leave/Rejoin, `FlushAllOnShutdown`, Economy-Soak). **Ersetzt KEINEN echten Roblox-Studio-Multiplayer-Server (keine echte Netzwerk-Replikation, keine Physics-Kollisionen, keine parallelen Client-Prozesse)!**

---

## 1. Real-World Roblox Studio Local Server Status (`BLOCKED`)

| Szenario | Echter Local Server | Status | RAM-Hinweis (Owner-PC: 8 GB DDR4!) |
|---|---|---|---|
| **2 Spieler** | Nicht ausgeführt | **`BLOCKED`** | Problemlos auf 8 GB RAM (1 Server + 2 Studio-Clients) |
| **4 Spieler** | Nicht ausgeführt | **`BLOCKED`** | Browser & Hintergrund-Apps schliessen! |
| **8 Spieler** | Nicht ausgeführt | **`BLOCKED`** | **Achtung 8 GB RAM:** 1 Server + 8 Studio-Clients belegen unter Windows 11 oft `> 7–10 GB` RAM (Paging/Swap). Falls lokal instabil, RAM-Peak dokumentieren und 8P-Last ggf. über **privaten** Test-Place mit echten Beta-Testern prüfen! |

---

## 2. Ergänzende Offline-VM-Messungen *(KEIN echter Local Server!)*

| Spielerzahl | Unique Plots | Ghost Bases nach 50%-Leave | Verbleibende Daten isoliert | Rejoin-Restore | Workspace BaseParts *(leere Starter-Basen)* | VM-Setup-Zeit *(ms)* |
|---:|---|---|---|---|---:|---:|
| **1 P** | `1/1` | n/a | n/a | n/a | `2,905` | `76.35` |
| **2 P** | `2/2` | `0` (PASS) | PASS | PASS (`Energy=500`) | `3,002` (`+97/Basis`) | `74.75` |
| **4 P** | `4/4` | `0` (PASS) | PASS | PASS (`Energy=500`) | `3,196` | `78.21` |
| **8 P** | `8/8` | `0` (PASS) | PASS | PASS (`Energy=500`) | `3,584` *(bis ~`5,760` voll ausgebaut)* | `82.09` |

Zusätzliche Offline-Soak-Benchmarks aus `scripts/run-tests.sh` (`2026-12-04`):
- `8 players × 1,000 economy ticks` = **`104.78 ms`** (`0.105 ms/tick`)
- `8 players × 1,000-tick v2 omega soak` = **`115.30 ms`** (`0.115 ms/tick`)
- `100-player full load → mutate → save → release soak` = **`24.63 ms`** (`0.246 ms/player`)
- `10,000 batched 64-shard community goal ops` = **`3.17 ms`**
- Negative Local-Server-`UserId` (`-1, -2, ...`): `Vendor/ProfileStore.luau` `AddUserId` ignoriert IDs `< 0` sicher (verifiziert im Code-Audit).
- Disconnecting mid-heist: gibt transit Vault-Energy sauber ans Opfer zurück (VM-Suite `[7]`).
- `Humanoid.Died`: lässt Raid-Loot fallen & bereinigt getragene Kreatur (`src/server/init.server.luau:1776-1804`).

---

## 3. Screenshots & Logs

- **Echte Local-Server-Logs:** **Keine vorhanden.**
- **Ziel-Logs auf Windows 11:** `windows-rc9-qa-kit/results/mp-2p.txt`, `mp-4p.txt`, `mp-8p.txt`.
- **Bereites Studio-Skript:** `scripts/studio-multiplayer-qa.luau` (im Launcher Taste `[3]`).

## 4. Gefundene Bugs & angewendete Fixes

- Keine neuen serverseitigen Multiplayer-Bugs im Turn-8-Audit gefunden.
- **Neuer Regressionstest hinzugefügt:** `V30-201` (2/4/8P Plot-Isolation, 0 Ghost-Bases nach 50%-Leave, Datenisolation, Rejoin-Restore, `FlushAllOnShutdown`).
- **Bekannte Low-Priority-Hinweise (unverändert, kein P0/P1):**
  - `ClanService` speichert Clans aktuell in-memory pro Server (keine Cross-Server-Duplikatsprüfung).
  - `ToggleCreatureLock` hat keinen Client-Echo-Lock.

## 5. Offene Punkte (Windows 11)

1. In Roblox Studio `TEST → Clients and Servers` starten mit **2**, dann **4**, dann **8** Spielern.
2. Im **Server**-Command-Bar-Fenster `scripts/studio-multiplayer-qa.luau` ausführen und Output speichern.
3. Live prüfen: Spawn-Kollisionen, Replikation von Kreaturen/Carry, Vault-Raid zwischen 2 Spielern, Dome-Shield-Block, Leave/Rejoin ohne Ghost-Base, Boss-Co-op-Belohnung für alle Teilnehmer, Windows-RAM-Verbrauch bei 4P/8P.
