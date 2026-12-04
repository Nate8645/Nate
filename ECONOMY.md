# ECONOMY.md — Spielökonomie & Balancing

> **Stand `v1.0.0-rc2`:** Multiplikatoren erweitert um **6 Mutationen** (`Normal` 1×, `Giant` 2×, `Golden` 2.5×, `Radiant` 4×, `Prismatic` 5× [+30 💎 Erstfund], `Voidtouched` 6× [+45 💎 Erstfund]), **Gratis-Freundesbonus** (`1.0 + min(friends, 4) * 0.10`), **Co-op Server Hype** (`2.0×` für 30 s nach Server-Mission), **Saison-Shard-Bonus** (`1.2×` in `winter_frost` u. a.), **Prestige 2.0** (`40 + (p-1) * 15 💎`, 7 Titel) sowie dynamisches `EconomyCalc.ComputeNextGoal(data)`.

Alle Formeln leben an **einer einzigen Quelle der Wahrheit**: `src/shared/Util/EconomyCalc.luau`.

## 1. Währungen

| Währung | Symbol | Quellen (Sources) | Senken (Sinks) | Schutz |
|---|---|---|---|---|
| **Energy** | ⚡ | Basis-Kreaturen (Vault-Tick), Offline-Earnings (25 %, max. 2h), Fair Raids & Defender Bounties, Server-Events | 6 Basis-Upgrades (Sockel, Vault, Shield, Gate, Speed, Etagen), Prestige-Reset | Gebankte Energy ist **100 % raid-sicher**; nur max. 22 % *ungesammelter* Vault-Energy angreifbar |
| **Starlight Shards** | 💎 | Codex-Erstentdeckungen (3–200), Meteor-/Titan-Pickups, Event-Belohnungen (8–30), Co-op Boss (30), Easter Eggs (65), Raids (+4) / Defense (+3), Prestige (+40), optionaler direkter Cosmetic-Pack | Deterministische 3-zu-1 Fusion, Basis-Themes (35–120), Hof-Dekorationen (15–45) | 100 % raid-sicher; **KEINE** RNG-/Lootbox-Ausgabe! |

## 2. Einkommensformeln (`EconomyCalc.luau`)

- **Einzelne Kreatur (Energy/s):**
  `SingleIncome = BaseIncome × StageMult × VariantMult`
  - `StageMult`: Mk.I = **`1.0×`**, Mk.II = **`2.6×`**, Mk.III = **`7.2×`**
    *(Begründung: 3× Mk.I belegen 3 Sockel für 3.0×; Fusion zu 1× Mk.II liefert 2.6× auf **1 Sockel** und macht 2 wertvolle Sockel frei!)*
  - `VariantMult`: Normal = `1.0×`, Giant = `2.0×`, Golden = `2.5×`, Radiant = `4.0×`
- **Gesamteinkommen Basis:**
  `TotalIPS = Sum(DeployedSingleIncome) × (1 + Prestige × 0.50) × (1 + AbilityIncomeBonus) × EventMult`
  - `EventMult`: `2.0` während *IonStorm*, sonst `1.0`
  - **VIP-Faktor:** **`1.0×` (bewusst KEIN Pay-to-Win-Einkommensbonus!)**
- **Ability-Obergrenzen (Anti-Runaway Caps):**
  - `IncomeBonus ≤ +300 %`
  - `ShieldCooldownReduction ≤ -45 %`
  - `SpeedBonus ≤ +45 %` (WalkSpeed strikt gedeckelt auf `10..56`)
  - `VaultCapacityBonus ≤ +200 %`
  - `GateBreachBonus ≤ +150 %`
  - `BossDamageBonus ≤ +250 %`

## 3. Upgrade-Kosten & Progression

| Track | Max Lv. | Basis-Kosten | Wachstumsfaktor | Effektbereich |
|---|---:|---:|---:|---|
| `SlotsLevel` | 9 | 100 ⚡ | `2.05×` | 4 → 12 Sockel (5–8 ab Etage 2, 9–12 ab Etage 3) |
| `VaultLevel` | 10 | 90 ⚡ | `2.15×` | 400 → ~482K Basis-Cap (× Abilities × Prestige) |
| `ShieldLevel` | 8 | 140 ⚡ | `1.90×` | 36s → 78s Dauer; Cooldown sinkt |
| `GateLevel` | 8 | 160 ⚡ | `1.95×` | 2.7s → 7.6s Basis-Knackzeit |
| `SpeedLevel` | 8 | 120 ⚡ | `1.85×` | 20 → 35.4 Basis-WalkSpeed |
| `FloorLevel` | 3 | 1,800 ⚡ | `5.50×` | 1 → 3 Etagen mit Holo-Lift |

## 4. Pacing-Ziele (Session-Kurve)
- **0–30 Sek.:** Starter-Voltpup (`4/s`) + 1. wilde Kreatur + `120 ⚡` Startguthaben → sofort 1. Vault-Upgrade (`90 ⚡`) oder Sockel (`100 ⚡`)!
- **3–8 Min.:** 4 Sockel voll, erstes *Rare*-Tier, erste *3-zu-1 Fusion*, erstes Server-Event (ab Sekunde 55!).
- **15–25 Min.:** Etage 2 freigeschaltet (`1.800 ⚡`), erste Fair-Raids / Verteidigungen, Basis-Theme gekauft.
- **45–90 Min.:** Erste **Prestige-Ascension** (`25.000 ⚡`), Kosten wachsen danach mit `3.2^Prestige` (`25K → 80K → 256K → 819K...`).

## 5. Offline-Einkommen & Fair-Raid-Formel
- **Offline:** Nach mind. `60s` Abwesenheit, max. **`7.200s` (2 Stunden)** bei **`25 %`** der Online-Rate, begrenzt durch `VaultCapacity`.
- **Vault-Heist:** `clamp(floor(VaultEnergy × 0.22), 5, 250_000)` (nur wenn `VaultEnergy >= 20`). Bei Abfang/Timeout/Disconnect wird **100 % verlustfrei** zurückerstattet (inkl. Überlauf ins sichere `Energy`-Konto!).
- **Holo-Echo-Heist:** `max(40, floor(SingleIncome × 35))` als Bounty — Original-Kreatur bleibt beim Besitzer!
- **Defender Bounty:** `max(25, floor(StolenEnergy × 0.50))` + `3 Shards`.
