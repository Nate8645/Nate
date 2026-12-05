# GROWTH EXPERIMENTATION FRAMEWORK — STEAL & SURVIVE 2027 (`v2.5.0-rc1`)

**Stand:** `2026-12-05` · **Modul:** `src/shared/Config/GrowthExperiments.luau` *(`--!strict`, `luau-analyze` PASS)*

> ⚠️ **Produktionsstatus:** **ALLE `7` Experimente stehen auf `EnabledInProduction = false`!**  
> Solange du ein Experiment nicht ausdrücklich freigibst, gibt `GrowthExperiments.AssignVariant(userId, expId)` für **100 % aller Spieler sicher `"control"`** zurück (**verifiziert in Tests `V25-080` bis `V25-088`**).

---

## 1. Technische & ethische Garantien

- **Deterministische Zuweisung (32-Bit FNV-1a-Hash):** Reine Ganzzahl-Bit-Arithmetik (`bit32.bxor` + Prime-Mix auf `"{experimentId}:{userId}"`). Derselbe Spieler erhält über Serverwechsel & Rejoins hinweg **immer** dieselbe Variante (`V25-089`), mit ausgeglichener Verteilung (`V25-090`, `10.000` Zuweisungen in **`~119 ms`** in lokaler CLI-VM).
- **Ethische Sperre (`ValidateEthicalRules`):**
  - `ManipulatesSpending` **muss immer `false` sein** — keine Preisdiskriminierung, keine Druck-Popups, kein Ausnutzen jüngerer/vulnerabler Spieler!
  - Variante #1 ist immer `"control"`.
  - Mindest-Stichprobe `>= 500–800` Spieler **pro Variante** vor jeder Entscheidung (sonst statistisches Rauschen!).

---

## 2. Alle **7** vorbereiteten Experimente

| # | ID | Bereich | Varianten | Primär-Metrik | Guardrail-Metrik | Min. `N` / Var. | Aktiv? |
|---:|---|---|---|---|---|---:|:---:|
| 1 | `exp_tutorial_presentation_v1` | `Tutorial` | `control`, `compact_icon_hint` | `tutorial_completion_rate` | `bounce_rate_under_60s` | `500` | `false` |
| 2 | `exp_spawn_layout_v1` | `Spawn` | `control`, `direct_sightline_guide` | `bounce_rate_under_60s` | `first_creature_time_sec` | `500` | `false` |
| 3 | `exp_objective_clarity_v1` | `Objective` | `control`, `action_verb_labels`, `numbered_checklist` | `first_upgrade_within_5m_rate` | `avg_session_duration_sec` | `600` | `false` |
| 4 | `exp_reward_feedback_v1` | `RewardFeedback` | `control`, `crisp_fanfare_banner` | `first_session_duration_sec` | `reduced_motion_toggle_rate` | `500` | `false` |
| 5 | `exp_navigation_guidance_v1` | `Navigation` | `control`, `stud_distance_pills` | `biomes_visited_first_15m` | `client_fps_p10` | `500` | `false` |
| 6 | `exp_event_presentation_v1` | `Events` | `control`, `calm_20s_notice` | `event_participation_rate` | `avg_session_duration_sec` | `500` | `false` |
| 7 | `exp_creature_discovery_fx_v1` | `Discovery` | `control`, `codex_counter_badge` | `d1_retention_rate` | `client_fps_p10` | `800` | `false` |

---

## 3. Freigabe- & Auswertungsprozess
1. **Immer nur `1–2` Experimente gleichzeitig** aktivieren (keine Überlagerungseffekte!).
2. Mindestens **7–14 Tage** laufen lassen & Mindest-Stichprobe `N` erreichen.
3. **Abbruchkriterium:** Verschlechtert sich eine Guardrail-Metrik (z. B. `<60s` Bounce steigt oder FPS fällt), sofort zurück auf `"control"`.
4. Gewinner sauber als neuen Standard übernehmen und altes Experiment archivieren.
