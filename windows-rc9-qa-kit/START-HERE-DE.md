# WINDOWS 11 TESTPAKET — STEAL & SURVIVE 2027 (`v3.0.0-rc9`)

> **Ziel-PC:** AMD Athlon 3000G (2C/4T) · 8 GB DDR4 RAM · NVIDIA GT 1030 (+ Vega iGPU) · Windows 11 · NVMe SSD
> **Budget:** `CHF 0` · **Dauer:** ca. `25–35 Minuten` · **Wichtig:** **NICHT** öffentlich veröffentlichen!

---

## Schnellstart (1 Befehl in PowerShell)

1. Repository auf Windows 11 aktualisieren:
   ```powershell
   git fetch origin
   git checkout arena/b75b80b7-nate
   git pull origin arena/b75b80b7-nate
   ```
2. Interaktiven QA-Launcher starten:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\windows-rc9-qa-kit\Run-RC9-Studio-QA.ps1
   ```
   Das Skript:
   - prüft, ob **Roblox Studio** installiert ist (`%LOCALAPPDATA%\Roblox\Versions\*\RobloxStudioBeta.exe`),
   - speichert echte Hardware-Daten (CPU, RAM, GPU, Treiber, OS) in `results/hardware-info.txt`,
   - prüft die SHA-256-Prüfsumme von `releases/StealAndSurvive2027.rbxlx`,
   - öffnet **`releases/StealAndSurvive2027.rbxlx`** direkt in Roblox Studio,
   - kopiert dir auf Tastendruck jedes QA-Luau-Skript direkt in die Zwischenablage!

> **Hinweis NVIDIA GT 1030 vs. Vega iGPU (Windows 11):**
> Stelle unter `Windows Einstellungen → System → Bildschirm → Grafik` sicher, dass `RobloxStudioBeta.exe` auf **Hohe Leistung (NVIDIA GeForce GT 1030)** steht (nicht versehentlich auf der Vega-iGPU!).

---

## Die 6 Testschritte (mit exakten Dateinamen für `results/`)

| Schritt | Gate(s) | Modus in Studio | Skript (Taste im Launcher) | Output speichern als |
|---|---|---|---|---|
| **1. Solo F5 + Server Auto-QA** | `G02, G04, G05, G06, G23` | `Play (F5)` → Command Bar **Server** | `[1]` `scripts/studio-auto-qa.luau` | `results/server-auto-qa.txt` |
| **2. Visual QA (Desktop 720p & 1080p)** | `G11` | `Play (F5)` → Command Bar **Client** | `[2]` `scripts/studio-visual-mobile-gamepad-qa.luau` | `results/client-qa-desktop.txt` |
| **3. Mobile Emulator (`390×844` & `844×390`)** | `G12` | `TEST → Device Emulator` → **Client** | `[2]` `scripts/studio-visual-mobile-gamepad-qa.luau` | `results/client-qa-390x844.txt` & `client-qa-844x390.txt` |
| **4. Gamepad-Test** | `G13` | Controller anschliessen → `F5` | Manuell: `LB/RB`, `B`, `R2`, `L3`, alle 12 Modals, Einkommen-Tick abwarten (Fokus bleibt!), `ConfirmModal`, Respawn | in `results/manual-checks.json` |
| **5. Multiplayer Local Server (`2 / 4 / 8` P)** | `G18` | `TEST → Clients and Servers → 2 / 4 / 8` → **Server** | `[3]` `scripts/studio-multiplayer-qa.luau` | `results/mp-2p.txt`, `mp-4p.txt`, `mp-8p.txt` *(bei 8 GB RAM ggf. 8P separat testen & RAM beobachten!)* |
| **6. Live DataStore (PRIVATER Test-Place!)** | `G17` | `File → Publish to Roblox As…` (**Private!**) → API Services **ON** → `F5` → **Server** | `[4]` `scripts/studio-datastore-qa.luau` | `results/datastore-qa.txt` |
| **7. Hardware Performance (30s pro Preset)** | `G21` | `Play (F5)` → **Client** (dabei laufen/Basis/Boss) | `[5]` `scripts/studio-perf-benchmark.luau` | `results/perf-720p-low.txt`, `perf-720p-med.txt`, `perf-1080p-low.txt`, `perf-1080p-med.txt` |

*(Falls du ein **echtes Smartphone** per Roblox-App auf deinen **privaten** Test-Place einlädst, trage dies ebenfalls in `manual-checks.json` ein — erst damit gilt der echte Gerätetest als bestanden!)*

---

## Ergebnisse automatisch auswerten

Danach einfach starten:
```powershell
powershell -ExecutionPolicy Bypass -File .\windows-rc9-qa-kit\Import-RC9-Results.ps1
```
Dadurch wird **`windows-rc9-qa-kit/results/PARSED-SUMMARY.md`** erzeugt. Schicke mir den Inhalt von `PARSED-SUMMARY.md` (plus evtl. Fehlerzeilen aus dem Output-Fenster und Screenshots), dann aktualisiere ich alle Gates `G01–G24` mit deinen **echten** Messwerten und behebe sofort jeden gefundenen Fehler!
