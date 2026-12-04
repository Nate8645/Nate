# Monetization Activation Guide — All 14 Products (`v2.0.0-rc2`)

> **Important Safety Rule:** This repository intentionally keeps **every `GamePassId` and `ProductId` set to `0`** so no accidental or fake charges can ever occur before you configure your own Roblox Creator Dashboard items. Arena.ai **never** automatically publishes or activates paid items without you.

All 14 items follow our strict **Fair Play 3.0 Promise**:
- **Zero** Pay-to-Win gameplay advantages (`0.0%` income/combat gap in `scripts/simulate-economy.py`).
- **Zero** paid random rewards / lootboxes (`HAS_PAID_RANDOM_ITEMS = false` — compliant with NL/BE/UK/EU/US policies).
- **Zero** manipulative dark patterns (every live item opens an equal-weight `CANCEL` / `OPEN ROBLOX PROMPT` confirmation modal in `ExpansionPanels.ShowPurchaseConfirm`, plus **1-click `RESTORE PURCHASES`**!).
- **Dynamic Regional Pricing:** Client UI queries `MarketplaceService:GetProductInfo()` live (with fallback to `SuggestedRobuxPrice`) so Roblox's regional/dynamic pricing displays accurately in every country.
- **Anti-Spam Protection:** Paid shared server events (`SERVER_*`) enforce `600s` (10 min) cooldown AND max `2` per hour per player (`MonetizationService.GetPaidEventStatus`).
- **Idempotent Fulfillment:** `ProcessReceipt` persists each `PurchaseId` inside `profile.ProcessedReceipts` (ring buffer of 200) and returns `PurchaseGranted` strictly **after** grant + commit — duplicate callbacks NEVER double-grant!

---

## Step 1: Publish Your Experience Privately First

1. Run `.\LAUNCH-GAME.ps1` on Windows to open `releases\StealAndSurvive2027.rbxlx` in Roblox Studio.
2. Click **File → Publish to Roblox As…** (set Privacy to **Private** while configuring!).
3. Enable **Game Settings → Security → Enable Studio Access to API Services** (required to test DataStores & `ProcessReceipt` in Studio). Keep `Allow HTTP Requests` **OFF** and `LoadStringEnabled` **OFF**!
4. Note your new **Universe ID** and **Start Place ID** from [create.roblox.com/dashboard/creations](https://create.roblox.com/dashboard/creations).

---

## Step 2: Create the 7 Game Passes (Creator Dashboard → Monetization → Passes)

For each row below, click **Create a Pass**, upload a clean square icon (or crop from `assets/marketing/`), save, open the pass → **Sales → Item for Sale (ON)**, enter the suggested price (and turn **Dynamic Price Optimization / Regional Pricing ON** where available), then copy the numeric **Pass ID** from the URL (`.../passes/<PASS_ID>/configure`).

| # | Config Key (`Monetization.GamePasses`) | Display Name | Suggested R$ | Category / What Player Receives |
|---:|---|---|---:|---|
| 1 | `VIP_FOUNDER` | VIP Founder Pass | `299` | Cosmetic gold crown tag `[VIP]`, golden trail, exclusive VIP base theme & lounge trim |
| 2 | `COSMETIC_THEMES` | Royal Base Themes Pack | `199` | Unlocks premium architectural color/material base themes (zero stats) |
| 3 | `PRISM_SKINS` | Holo-Prism Creature Skins | `149` | Unlocks cosmetic Holo/Astral creature surface shaders (cyclable in `[BAG]`!) |
| 4 | `STARLIGHT_EMOTES` | Starlight Emotes & Auras | `99` | Expressive lobby animations & celebratory particle trails |
| 5 | `BASE_DECOR_PACK` | Mega Courtyard Decor Pack | `179` | Purely visual courtyard statues, neon arches, holo-fountains & banners |
| 6 | `BASE_AUDIO_RADIO` | Personal Base Audio Radio | `129` | Unlocks selectable chill/synth ambient soundscapes for your base |
| 7 | `SUPPORTER_BUNDLE` | Ultimate Supporter Bundle | `599` | Value bundle unlocking VIP + Prism Palace theme + Supporter badge (zero P2W!) |

*(Verify exact `Name`, `SuggestedRobuxPrice`, and `Description` inside `src/shared/Config/Monetization.luau` before saving!)*

**Optional 2026 Feature — Pass Free Trials:** `MonetizationService` already tracks temporary trial grants (`GetActiveTrials`), displaying a live `⏱ TRIAL (mm:ss)` badge inside the Shop panel and upgrading cleanly to `✓ OWNED` if the player later buys the permanent pass.

---

## Step 3: Create the 7 Developer Products (Creator Dashboard → Monetization → Developer Products)

Open **Monetization → Developer Products → Create a Developer Product** for each item, enable Regional/Dynamic Pricing as desired, and copy the **Product ID**:

| # | Config Key (`Monetization.DevProducts`) | Display Name | Suggested R$ | Fulfillment / Notes |
|---:|---|---|---:|---|
| 1 | `PRISM_PACK_TINY` | Tiny Cosmetic Prism Pack | `49` | Direct exact Cosmetic Prisms (cosmetic-only currency, zero RNG!) |
| 2 | `PRISM_PACK_SMALL` | Small Cosmetic Prism Pack | `99` | Direct exact Cosmetic Prisms (cosmetic-only) |
| 3 | `PRISM_PACK_MEDIUM` | Medium Cosmetic Prism Pack | `249` | Direct exact Cosmetic Prisms (`180` prisms — exact amount shown before buy!) |
| 4 | `PRISM_PACK_LARGE` | Large Cosmetic Prism Pack | `499` | Direct exact Cosmetic Prisms (cosmetic-only) |
| 5 | `SERVER_PARTY_SURGE` | Server Party Surge | `99` | Shared server-wide fun event for **EVERY** player (`600s` cooldown, `2/hr` cap) |
| 6 | `SERVER_BOSS_SUMMON` | Server Boss Summon | `149` | Summons a co-op boss raid for the whole server (`600s` cooldown, `2/hr` cap) |
| 7 | `SERVER_PORTAL_KEY` | Secret Rift Portal Key | `129` | Opens a shared Secret Rift Portal for all online players (`600s` cooldown, `2/hr` cap) |

---

## Step 4: Paste Real IDs into `src/shared/Config/Monetization.luau`

1. Open `src/shared/Config/Monetization.luau` in your editor (or directly in Roblox Studio under `ReplicatedStorage/Shared/Config/Monetization`).
2. Replace `GamePassId = 0` for each of the 7 passes with its real numeric Creator Dashboard ID.
3. Replace `ProductId = 0` for each of the 7 dev products with its real numeric Creator Dashboard ID.
4. Rebuild the `.rbxlx` if editing on disk:
   ```powershell
   .\BUILD-GAME.ps1
   .\VALIDATE-MONETIZATION.ps1
   ```
5. Publish the updated place to Roblox (still **Private**!).

---

## Step 5: Verify Purchases Safely in Roblox Studio (Free Test Mode!)

Roblox Studio simulates purchases **without charging real Robux**:

1. Press **F5 (Play Solo)** on your published private experience.
2. Open **`[🛍 SHOP]`** in the bottom dock:
   - Confirm category tabs **`ALL (14)`**, **`PASSES (7)`**, **`PRISMS (4)`**, **`EVENTS (3)`** filter smoothly.
   - Confirm buttons show **`R$ <live price>`** (NOT `SETUP ID`).
3. Click **`VIP_FOUNDER`**:
   - Verify our **equal-weight Confirmation Modal** opens (`CANCEL` vs `OPEN ROBLOX PROMPT`).
   - Click `CANCEL` → verify NO Roblox prompt fires.
   - Re-open → click `OPEN ROBLOX PROMPT` → complete free Studio test purchase → verify `✓ OWNED` badge & toast appear!
4. Click **`🔄 RESTORE PURCHASES`**:
   - Verify toast reports restored entitlement count cleanly with zero duplicates.
5. Click **`PRISM_PACK_MEDIUM`**:
   - Complete free test purchase → check Output shows `PurchaseGranted` and `💠 Cosmetic Prisms` increases by exact pack amount.
   - Rejoin (stop & press F5 again) → verify **Prisms & Owned Pass persist** across sessions and do NOT double-grant!
6. Click **`SERVER_PARTY_SURGE`**:
   - Verify server-wide event starts for everyone AND Shop header immediately shows **`Shared Events Used: 1/2 hr (Cooldown 10:00)`** with event buttons disabled during cooldown!
7. Run **2-Player Local Server** (`Test → 2 Players → Start`): verify when Player 1 triggers a shared event, Player 2 also receives the toast, banner, and rewards!

---

## Step 6: Compliance Checklist Before Switching to Public

- [ ] Complete Roblox **Experience Guidelines Questionnaire** honestly (`Paid Random Items: NO`).
- [ ] Double-check `Monetization.HAS_PAID_RANDOM_ITEMS == false`.
- [ ] Confirm no product grants guaranteed combat wins, steal immunity bypass, or exclusive gameplay creatures.
- [ ] Confirm Refund/Support contact link is clearly listed on your Roblox Group / Community page.
- [ ] Enable **Regional/Dynamic Pricing** only after checking Roblox's minimum floor prices for your region.
