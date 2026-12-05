# ROBLOX DISCOVERY OPTIMIZATION PLAN — STEAL & SURVIVE 2027 (`v2.5.0-rc1`)

**Stand:** `2026-12-05` · **Quellen:** `create.roblox.com/docs/discovery`, Roblox Newsroom *(15. Juni 2026)*, Roblox DevForum *(19. Okt. 2026)*

---

## 1. Verifizierte Roblox-Discovery-Regeln 2026

1. **Zweistufiges „Recommended for You“-System:**
   - *Stufe 1 (Retrieval):* Signale aus Search, Friends, Invites, Social Media, Charts & Curation beschleunigen die Erstberücksichtigung.
   - *Stufe 2 (Ranking):* **Nur** das Engagement & die Retention von Spielern, die **über Recommended for You** beitreten, bestimmen die langfristige Home-Reichweite! *(Externe Traffic-Spikes helfen beim Start, ersetzen aber niemals echtes Gameplay.)*
2. **28-Tage-Retention-Update (seit 15. Juni 2026):**
   - Roblox bewertet nicht mehr nur 7 Tage, sondern **`Day 1`**, **`Day 2–7`** und **`Day 8–28`**!
   - **Wichtigste Signale:**
     - **Play-Through Rate (PTR):** Klick-zu-Spiel-Rate auf der Home-Kachel.
     - **First Play Bounce Rate *(negatives Signal!)*:** Ausstiege unter **`< 60 Sekunden`** und **`61–180 Sekunden`** → deshalb startet unser *Golden Glowfin* direkt vor dem Tor (`< 10 s`) und wird in `RevenueAnalyticsService` exakt erfasst!
     - **Play Days per User (`D1 / D2–7 / D8–28`):** Unterstützt durch faire 7-Tage-Serie (+1 Tag Schonfrist), wöchentliche & monatliche Ziele (`RetentionGoals.luau`).
     - **Playtime per User** *(max. 60 Min./Tag/Spiel gewertet)*: Unterstützt durch natürlichen 10-Minuten-Entdecker-Meilenstein & 4 Biome.
     - **Intentional Co-Play Days per User:** Unterstützt durch `SocialService` (2P/4P-Koop-Missionen, offizielle `PromptGameInvite`-API, Freunde-Bonus `+10 %` bis `+40 %`).
3. **Pflicht zu benutzerdefiniertem 16:9-Thumbnail (seit 19. Oktober 2026):**
   - Spiele mit Standard-Placeholder-Thumbnail sind **vollständig von Home-Empfehlungen ausgeschlossen!**
   - Upload **`2–5` klar unterschiedliche `1920×1080` (`< 3 MB`) Thumbnails** auf den **Home Page Tab**, um Roblox **Thumbnail Personalization** (~`+12 %` Play-Lift laut Roblox-Daten) zu aktivieren. Mindestens **7 Tage** warten zwischen Testrunden (sinnvolle Daten ab ~`1.000` täglichen Spielern).
   - **Unteren Bildrand freihalten** — Roblox blendet dort die Spielerzahl ein!

---

## 2. Fünf präzise Titel- & Beschreibungs-Varianten (0 Keyword-Stuffing, 0 Irreführung!)

### Variante A *(EMPFOHLENER GEWINNER — höchste Klarheit + 2026-Genre-Passung)*
- **Titel:** `Steal & Survive 2027` *(bei Live-Events kurzer Tag z. B. `[❄️ FROST] Steal & Survive 2027`)*
- **Kurz-Pitch:** *Collect 100 original creatures, guard your base, outsmart rival raiders, and evolve rare companions together — 100% free & zero Pay-to-Win!*
- **Warum Gewinner:** Kurz (22 Zeichen — bricht auf Smartphones nie ab!), sofort lesbares Genre-Verb (*Steal & Survive*), klares 2027-Branding, Platz für saisonale 1-Wort-Event-Tags wie bei Top-Spielen (`[ADVENT]`, `[FROST]`).

### Variante B *(Fokus Kreaturen-Sammlung)*
- **Titel:** `Steal & Survive: 100 Creatures`
- **Beschreibung:** *Discover 100 unique creatures across 4 sunlit biomes, evolve them to Mk.III, expand your 3-floor citadel, and defend your vault with friends. Fair gameplay — no paid lootboxes!*

### Variante C *(Fokus Basis-Verteidigung & Koop)*
- **Titel:** `Steal & Survive: Base Defense`
- **Beschreibung:** *Build a towering futuristic HQ, shield your vault against playful rival heists, and join friends to battle co-op Void Titan bosses across 4 distinct worlds.*

### Variante D *(Fokus Evolution & Geheimnisse)*
- **Titel:** `Steal & Survive: Creature Evolution`
- **Beschreibung:** *Catch glowing starter creatures in seconds, fuse 3-to-1 into armored Mk.III evolutions, hunt 4 hidden cliffside relics, and customize your base with 15 visual themes.*

### Variante E *(Deutschsprachige DACH-Variante für Creator-Hub-Lokalisierung `de`)*
- **Titel:** `Steal & Survive 2027`
- **Beschreibung:** *Sammle 100 einzigartige Kreaturen in 4 Biomen, entwickle sie weiter, beschütze deinen Tresor und spiele fair im Koop mit Freunden — 100 % kostenlos, kein Pay-to-Win, keine bezahlten Lootboxen!*

---

## 3. Vollständige englische Standard-Beschreibung (Creator Hub, copy-paste-fertig)

> Welcome to **STEAL & SURVIVE 2027** — a bright, fast-paced creature-collecting & base-defense adventure built for solo explorers and friend squads!
>
> **What You Can Do:**
> - **Collect 100 Original Creatures** across 4 distinct biomes (*Solar Spire, Cryo Vault, Verdant Dome & Void Caldera*)
> - **Deterministic 3-to-1 Evolution** (`Mk.I → Mk.II → Mk.III`) with unique crowns, armor, horns & wings
> - **Build & Defend Your 3-Floor Citadel** with dome energy shields, upgrades & **15 visual base themes**
> - **Play Fair With Friends** — 2P & 4P co-op objectives, free Friend Bonus (up to `+40%`), optional PvP Arena & shared live events!
> - **Fair Play Promise:** 100% playable for free. **Zero Pay-to-Win. Zero paid random lootboxes.**
> - **Smooth Performance:** Built-in `LOW / MEDIUM / HIGH` graphics profiles for mobile, tablets & everyday PCs.
> - Press **[H]** anytime for the interactive guide & free rewards!

---

## 4. Checkliste der 30-Minuten-Erst-Session (Discovery-Signal-Optimierung)

| Zeitfenster | Ziel im Spiel (`RetentionGoals.FirstSessionFunnel`) | Optimiertes Roblox-Signal |
|---|---|---|
| **0–10 Sek.** | Heller Tageslicht-Spawn (`ClockTime=14.0`), Null Z-Fighting, sofortige Sicht auf *Golden Glowfin* & Basis-Tor | Senkt **`< 60s` Bounce Rate** |
| **10–60 Sek.** | Erste Kreatur einsammeln, erste Belohnung, Tutorial-Schritt 1 | Senkt **`< 60s` Bounce Rate** |
| **1–5 Min.** | Tresor leeren, erstes Basis-Upgrade, 2. Kreatur platzieren, Biom erkunden | Senkt **`61–180s` Bounce Rate** |
| **5–15 Min.** | Mehrere neue Arten, erstes Live-Event, **10-Min-Entdecker-Meilenstein** (+400 Energy, +10 Shards) | Steigert **Playtime** & **Creator Rewards** |
| **15–30 Min.** | Sichtbare Basis-Etage, erste 3-zu-1-Evolutions-Vorschau, klare Wochen-/Codex-Ziele | Steigert **`D1` / `D2–7` / `D8–28` Retention** |

*Hinweis: Echte Retention-Werte werden erst nach Live-Spielerdaten gemessen — keine erfundenen Prozentangaben!*
