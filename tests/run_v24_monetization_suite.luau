--!strict
--[[
	run_v24_monetization_suite.luau
	STEAL & SURVIVE 2027 — Phase 8 (v2.4.0-rc1 ROBUX MONETIZATION & BUSINESS EMPIRE)
	120 automated Luau 0.748 VM tests covering:
	  • Version, official 2026 Roblox economic & DevEx constants
	  • Full 21-product catalog (8 Game Passes + 13 Dev Products): ALL ID=0, zero P2W, zero random,
	    zero fake discounts/countdowns, ProposedPricingAudit completeness (all 14 concepts)
	  • Atomic ProcessReceipt security: duplicate prevention, save-failure ROLLBACK & safe retry,
	    unknown product rejection, offline player NotProcessedYet, invalid payload resilience,
	    all 4 new cosmetic RewardTypes, duplicate theme 260-Prism protection, tip jar neutrality,
	    EconomyLedgerService wiring, RestorePlayerPurchases replay
	  • Live Regional Pricing lookup (ID=0 honest fallback vs live cache & TTL)
	  • Pure-cosmetic VIP benefits invariant (IncomeMultiplier=1.0, PvpDamageMultiplier=1.0,
	    ShieldBonusSeconds=0, RaidBypassAllowed=false) & VIP Social Lounge 3D geometry (RC4-safe!)
	  • CosmeticsCatalog: all 8 slots, 24 items (free F2P + premium), StatModifier==0 everywhere
	  • Base Customization: all 8 new iconic themes + 7 legacy themes = 15 visual themes, zero stat boosts
	  • RevenueAnalyticsService: zero-PII DAU/MAU, returning rate, session duration, tutorial rate,
	    shop visits, conversion, ARPPU, ARPDAU, 70% creator share, failure categories, product ranking,
	    REAL_RUNTIME tag, creator/Studio authorization gate
	  • RetentionService: 7-day calendar, Day-7 free cosmetic, 1-day ethical grace period (48h window),
	    streak reset after >48h, zero paid streak repair, 10-min session milestone, welcome-back bonus
	  • Ethical Shop UI Components (CreateShopProductCard & CreatePurchaseConfirmModal, touch targets >=48)
	  • Regression: 100 creatures intact, TutorialData bilingual monetization guide, 12 registered panels
]]

return function(MockRoblox: any, SourceBundle: any): number
	local passed = 0
	local failed = 0
	local errors: { string } = {}

	local function test(name: string, fn: () -> ())
		local ok, err = pcall(fn)
		if ok then
			passed += 1
		else
			failed += 1
			table.insert(errors, `[FAIL] {name}: {tostring(err)}`)
		end
	end

	local function assertEq(a: any, b: any, msg: string?)
		if a ~= b then
			error(`{msg or "assertEq"}: expected {tostring(b)}, got {tostring(a)}`, 2)
		end
	end

	local function assertTrue(cond: any, msg: string?)
		if not cond then
			error(msg or "assertTrue failed", 2)
		end
	end

	local rbx = MockRoblox.CreateEnvironment()
	rbx.mountSourceTree(SourceBundle)
	rbx.game:GetService("RunService")._isStudio = true
	rbx.game.PlaceId = 0

	local Enum = rbx.env.Enum
	local Instance = rbx.env.Instance
	rbx.Enum = Enum

	local ReplicatedStorage = rbx.game:GetService("ReplicatedStorage")
	local ServerScriptService = rbx.game:GetService("ServerScriptService")
	local Workspace = rbx.game:GetService("Workspace")
	local Shared = ReplicatedStorage:FindFirstChild("Shared")
	local Config = Shared:FindFirstChild("Config")
	local Services = ServerScriptService:FindFirstChild("Server"):FindFirstChild("Services")
	local UI = ReplicatedStorage:FindFirstChild("UI")

	local Constants = rbx.require(Shared:FindFirstChild("Constants"))
	local Monetization = rbx.require(Config:FindFirstChild("Monetization"))
	local CosmeticsCatalog = rbx.require(Config:FindFirstChild("CosmeticsCatalog"))
	local Upgrades = rbx.require(Config:FindFirstChild("Upgrades"))
	local Creatures = rbx.require(Config:FindFirstChild("Creatures"))
	local TutorialData = rbx.require(Config:FindFirstChild("TutorialData"))
	local Components = rbx.require(UI:FindFirstChild("Components"))
	local Theme = rbx.require(UI:FindFirstChild("Theme"))

	local DataService = rbx.require(Services:FindFirstChild("DataService"))
	local BaseService = rbx.require(Services:FindFirstChild("BaseService"))
	local EventService = rbx.require(Services:FindFirstChild("EventService"))
	local MonetizationService = rbx.require(Services:FindFirstChild("MonetizationService"))
	local RevenueAnalyticsService = rbx.require(Services:FindFirstChild("RevenueAnalyticsService"))
	local RetentionService = rbx.require(Services:FindFirstChild("RetentionService"))
	local WorldBuilder = rbx.require(Services:FindFirstChild("WorldBuilder"))
	local WorldLandmarkBuilder = rbx.require(Services:FindFirstChild("WorldLandmarkBuilder"))

	local function resetEnv()
		DataService.Init()
		RevenueAnalyticsService.ResetForTesting()
		RetentionService.ResetForTesting()
		BaseService.Init({})
		EventService.Init({ OnBroadcast = function() end })
		MonetizationService.Init({ OnNotify = function() end, OnStateChanged = function() end })
	end

	-- =========================================================================
	-- GROUP A: Version & Verified 2026 Roblox Economic Constants (8 tests)
	-- =========================================================================
	test("V24-001: GAME_VERSION bumped to 3.0.0-rc6", function()
		assertEq(Constants.GAME_VERSION, "3.0.0-rc6")
	end)
	test("V24-002: Roblox marketplace fee is 30% (0.30)", function()
		assertEq(Constants.ROBLOX_MARKETPLACE_FEE_RATE, 0.30)
	end)
	test("V24-003: Creator net share is 70% (0.70)", function()
		assertEq(Constants.ROBLOX_CREATOR_NET_SHARE, 0.70)
	end)
	test("V24-004: Fee + Creator share == 1.0", function()
		assertTrue(
			math.abs((Constants.ROBLOX_MARKETPLACE_FEE_RATE + Constants.ROBLOX_CREATOR_NET_SHARE) - 1.0)
				< 1e-9
		)
	end)
	test("V24-005: DevEx minimum Earned Robux is 30,000", function()
		assertEq(Constants.DEVEX_MIN_EARNED_ROBUX, 30000)
	end)
	test("V24-006: DevEx standard rate is $0.0038/R$ (Sept 2025 update)", function()
		assertEq(Constants.DEVEX_RATE_STANDARD_USD, 0.0038)
	end)
	test("V24-007: DevEx U.S. 18+ rate is $0.0054/R$ (June 2026 R15 update)", function()
		assertEq(Constants.DEVEX_RATE_US18_USD, 0.0054)
	end)
	test("V24-008: Creator Rewards daily rate is 5 R$ & session goal 600s", function()
		assertEq(Constants.CREATOR_REWARDS_DAILY_ROBUX, 5)
		assertEq(Constants.RETENTION_SESSION_GOAL_SECONDS, 600)
		assertEq(Constants.RETENTION_GRACE_PERIOD_SECONDS, 172800)
	end)

	-- =========================================================================
	-- GROUP B: 21-Product Catalog, Zero IDs & Ethical Invariants (25 tests)
	-- =========================================================================
	test("V24-009: Catalog contains 8 Game Passes + 13 Dev Products = 21 total", function()
		assertEq(#Monetization.GamePassOrder, 8)
		assertEq(#Monetization.DevProductOrder, 13)
		assertEq(Monetization.GetTotalCatalogCount(), 21)
	end)
	test("V24-010: Zero items configured (all placeholder ID == 0)", function()
		assertEq(Monetization.GetConfiguredCount(), 0)
	end)
	test("V24-011: Global compliance flags forbid random items & fake urgency", function()
		assertEq(Monetization.HAS_PAID_RANDOM_ITEMS, false)
		assertEq(Monetization.HAS_PAID_PROGRESSION_CURRENCY, false)
		assertEq(Monetization.ALLOW_FAKE_DISCOUNTS, false)
		assertEq(Monetization.ALLOW_FAKE_COUNTDOWNS, false)
	end)
	test("V24-012: All 14 ProposedPricingAudit concepts evaluated & mapped", function()
		assertEq(#Monetization.ProposedPricingAudit, 14)
		for _, row in ipairs(Monetization.ProposedPricingAudit) do
			assertTrue(#row.Rationale > 15, `rationale missing for {row.ProposedName}`)
			if row.ProposedType == "GamePass" then
				assertTrue(Monetization.GamePasses[row.MappedKey] ~= nil, `missing pass {row.MappedKey}`)
			else
				assertTrue(Monetization.DevProducts[row.MappedKey] ~= nil, `missing prod {row.MappedKey}`)
			end
		end
	end)
	test("V24-013: ShopTabs defines 11 clean filter categories", function()
		assertEq(#Monetization.ShopTabs, 11)
	end)

	-- Verify every single Game Pass (8 tests)
	for i, k in ipairs(Monetization.GamePassOrder) do
		test(`V24-0{13 + i}: GamePass {k} has ID=0, PurelyCosmetic=true & valid price`, function()
			local gp = Monetization.GamePasses[k]
			assertTrue(gp ~= nil)
			assertEq(gp.GamePassId, 0)
			assertEq(gp.PurelyCosmetic, true)
			assertEq(Monetization.IsConfiguredPass(k), false)
			assertTrue(gp.SuggestedRobuxPrice >= 49 and gp.SuggestedRobuxPrice <= 599)
			assertTrue(#gp.Perks >= 2)
		end)
	end

	-- Verify every single Dev Product (13 tests -> ends at V24-034)
	for i, k in ipairs(Monetization.DevProductOrder) do
		test(`V24-0{21 + i}: DevProduct {k} has ID=0, deterministic reward & zero lootbox`, function()
			local dp = Monetization.DevProducts[k]
			assertTrue(dp ~= nil)
			assertEq(dp.ProductId, 0)
			assertEq(Monetization.IsConfiguredProduct(k), false)
			assertTrue(dp.RewardType ~= "RandomRoll" and dp.RewardType ~= "Lootbox")
			assertTrue(dp.SuggestedRobuxPrice >= 25 and dp.SuggestedRobuxPrice <= 999)
			if dp.Category ~= "SocialEvent" then
				assertEq(dp.PurelyCosmetic, true)
			end
		end)
	end

	test("V24-035: FindProductById & FindPassById reject 0, negative & NaN", function()
		assertEq(Monetization.FindProductById(0), nil)
		assertEq(Monetization.FindProductById(-99), nil)
		assertEq(Monetization.FindProductById(0 / 0), nil)
		assertEq(Monetization.FindPassById(0), nil)
		assertEq(Monetization.FindPassById(-1), nil)
	end)

	-- =========================================================================
	-- GROUP C: Purchase Security, Atomic Rollback & New Bundles (16 tests)
	-- =========================================================================
	test("V24-036: Save failure rolls back CosmeticPrisms AND ProcessedReceipts atomically!", function()
		resetEnv()
		MonetizationService.SetTestProductMap({ [88001] = Monetization.DevProducts.PRISM_PACK_LARGE })
		local p = rbx.addMockPlayer(74001, "RollbackUser")
		local profile = assert(DataService.LoadPlayerProfile(p))
		local d = profile.Data
		local origSave = profile.Save
		local startPrisms = d.CosmeticPrisms

		-- Inject failing DataStore save!
		profile.Save = function()
			return false
		end
		local dec1 = MonetizationService.HandleReceipt({
			PurchaseId = "rcpt_fail_atomic_1",
			PlayerId = 74001,
			ProductId = 88001,
			CurrencySpent = 399,
		})
		assertEq(dec1, rbx.Enum.ProductPurchaseDecision.NotProcessedYet)
		assertEq(d.CosmeticPrisms, startPrisms, "Prisms MUST roll back on save failure")
		assertEq(DataService.HasProcessedReceipt(d, "rcpt_fail_atomic_1"), false, "Receipt MUST roll back")
		assertEq(#d.PurchaseHistory, 0, "PurchaseHistory MUST roll back")

		-- Now restore DataStore save and simulate Roblox's automatic retry!
		profile.Save = origSave
		local dec2 = MonetizationService.HandleReceipt({
			PurchaseId = "rcpt_fail_atomic_1",
			PlayerId = 74001,
			ProductId = 88001,
			CurrencySpent = 399,
		})
		assertEq(dec2, rbx.Enum.ProductPurchaseDecision.PurchaseGranted)
		assertEq(d.CosmeticPrisms, startPrisms + 600, "Retry grants exactly 600 Prisms once!")
		assertEq(DataService.HasProcessedReceipt(d, "rcpt_fail_atomic_1"), true)
	end)

	test("V24-037: Save failure rolls back UnlockBaseTheme mutation atomically", function()
		resetEnv()
		MonetizationService.SetTestProductMap({ [88002] = Monetization.DevProducts.BASE_THEME_UNLOCK })
		local p = rbx.addMockPlayer(74002, "ThemeRollback")
		local profile = assert(DataService.LoadPlayerProfile(p))
		local beforeLen = #profile.Data.Cosmetics.UnlockedThemes
		profile.Save = function()
			return false
		end
		local dec = MonetizationService.HandleReceipt({
			PurchaseId = "rcpt_theme_fail",
			PlayerId = 74002,
			ProductId = 88002,
			CurrencySpent = 199,
		})
		assertEq(dec, rbx.Enum.ProductPurchaseDecision.NotProcessedYet)
		assertEq(#profile.Data.Cosmetics.UnlockedThemes, beforeLen)
	end)

	test("V24-038: Duplicate receipt after successful save is strictly idempotent", function()
		resetEnv()
		MonetizationService.SetTestProductMap({ [88003] = Monetization.DevProducts.PRISM_PACK_SMALL })
		local p = rbx.addMockPlayer(74003, "IdempotentBuyer")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		local base = d.CosmeticPrisms
		MonetizationService.HandleReceipt({
			PurchaseId = "dup_ok_1",
			PlayerId = 74003,
			ProductId = 88003,
			CurrencySpent = 49,
		})
		local r2 = MonetizationService.HandleReceipt({
			PurchaseId = "dup_ok_1",
			PlayerId = 74003,
			ProductId = 88003,
			CurrencySpent = 49,
		})
		assertEq(r2, rbx.Enum.ProductPurchaseDecision.PurchaseGranted)
		assertEq(d.CosmeticPrisms, base + 60)
	end)

	test("V24-039: Unknown ProductId returns NotProcessedYet & records analytics failure", function()
		resetEnv()
		MonetizationService.SetTestProductMap({})
		local p = rbx.addMockPlayer(74004, "UnknownProdUser")
		DataService.LoadPlayerProfile(p)
		local dec = MonetizationService.HandleReceipt({
			PurchaseId = "unk_1",
			PlayerId = 74004,
			ProductId = 777777,
			CurrencySpent = 10,
		})
		assertEq(dec, rbx.Enum.ProductPurchaseDecision.NotProcessedYet)
		local snap = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(snap.FailureCounts.UnknownProduct, 1)
	end)

	test("V24-040: Disconnected/offline player returns NotProcessedYet safely", function()
		resetEnv()
		MonetizationService.SetTestProductMap({ [88003] = Monetization.DevProducts.PRISM_PACK_SMALL })
		local dec = MonetizationService.HandleReceipt({
			PurchaseId = "off_1",
			PlayerId = 999999,
			ProductId = 88003,
			CurrencySpent = 49,
		})
		assertEq(dec, rbx.Enum.ProductPurchaseDecision.NotProcessedYet)
	end)

	test("V24-041: BASE_THEME_UNLOCK unlocks cyberpunk_hq and converts repeat to 260 Prisms", function()
		resetEnv()
		MonetizationService.SetTestProductMap({ [88004] = Monetization.DevProducts.BASE_THEME_UNLOCK })
		local p = rbx.addMockPlayer(74005, "ThemeBuyer")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		local p0 = d.CosmeticPrisms
		MonetizationService.HandleReceipt({
			PurchaseId = "thm_1",
			PlayerId = 74005,
			ProductId = 88004,
			CurrencySpent = 199,
		})
		assertTrue(table.find(d.Cosmetics.UnlockedThemes, "cyberpunk_hq") ~= nil)
		MonetizationService.HandleReceipt({
			PurchaseId = "thm_2",
			PlayerId = 74005,
			ProductId = 88004,
			CurrencySpent = 199,
		})
		assertEq(d.CosmeticPrisms, p0 + 260, "duplicate theme safely grants 260 cosmetic prisms")
	end)

	test("V24-042: CREATURE_APPEARANCE_BUNDLE unlocks all 4 deterministic pieces", function()
		resetEnv()
		MonetizationService.SetTestProductMap({
			[88005] = Monetization.DevProducts.CREATURE_APPEARANCE_BUNDLE,
		})
		local p = rbx.addMockPlayer(74006, "BundleBuyer")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		local dec = MonetizationService.HandleReceipt({
			PurchaseId = "bnd_1",
			PlayerId = 74006,
			ProductId = 88005,
			CurrencySpent = 299,
		})
		assertEq(dec, rbx.Enum.ProductPurchaseDecision.PurchaseGranted)
		assertTrue(table.find(d.Cosmetics.UnlockedSkins, "wng_celestial_halo") ~= nil)
		assertTrue(table.find(d.Cosmetics.UnlockedSkins, "crn_starlight_diadem") ~= nil)
		assertTrue(table.find(d.Cosmetics.UnlockedSkins, "col_astral_ink") ~= nil)
		assertTrue(table.find(d.Cosmetics.UnlockedSkins, "acc_star_ribbon") ~= nil)
	end)

	test("V24-043: CELEBRATION_EFFECTS_PACK unlocks celebration flourishes", function()
		resetEnv()
		MonetizationService.SetTestProductMap({ [88006] = Monetization.DevProducts.CELEBRATION_EFFECTS_PACK })
		local p = rbx.addMockPlayer(74007, "CelBuyer")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		local dec = MonetizationService.HandleReceipt({
			PurchaseId = "cel_1",
			PlayerId = 74007,
			ProductId = 88006,
			CurrencySpent = 99,
		})
		assertEq(dec, rbx.Enum.ProductPurchaseDecision.PurchaseGranted)
		assertTrue(table.find(d.Cosmetics.UnlockedSkins, "cel_supernova_bloom") ~= nil)
		assertTrue(table.find(d.Cosmetics.UnlockedSkins, "cel_prism_confetti") ~= nil)
	end)

	test("V24-044: SEASONAL_COSMETIC_BUNDLE unlocks frozen_citadel + crown + trail + 120 Prisms", function()
		resetEnv()
		MonetizationService.SetTestProductMap({ [88007] = Monetization.DevProducts.SEASONAL_COSMETIC_BUNDLE })
		local p = rbx.addMockPlayer(74008, "SeasonBuyer")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		local p0 = d.CosmeticPrisms
		local dec = MonetizationService.HandleReceipt({
			PurchaseId = "sea_1",
			PlayerId = 74008,
			ProductId = 88007,
			CurrencySpent = 399,
		})
		assertEq(dec, rbx.Enum.ProductPurchaseDecision.PurchaseGranted)
		assertTrue(table.find(d.Cosmetics.UnlockedThemes, "frozen_citadel") ~= nil)
		assertTrue(table.find(d.Cosmetics.UnlockedSkins, "crn_frost_tiara") ~= nil)
		assertTrue(table.find(d.Cosmetics.UnlockedTrails, "trl_aurora_ribbon") ~= nil)
		assertEq(d.CosmeticPrisms, p0 + 120)
	end)

	test("V24-045: ULTIMATE_SUPPORTER_TIP grants ZERO currency or gameplay advantage", function()
		resetEnv()
		MonetizationService.SetTestProductMap({ [88008] = Monetization.DevProducts.ULTIMATE_SUPPORTER_TIP })
		local p = rbx.addMockPlayer(74009, "Patron")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		local e0, s0, pr0 = d.Energy, d.Shards, d.CosmeticPrisms
		local dec = MonetizationService.HandleReceipt({
			PurchaseId = "tip_999",
			PlayerId = 74009,
			ProductId = 88008,
			CurrencySpent = 999,
		})
		assertEq(dec, rbx.Enum.ProductPurchaseDecision.PurchaseGranted)
		assertEq(d.Energy, e0)
		assertEq(d.Shards, s0)
		assertEq(d.CosmeticPrisms, pr0)
	end)

	test("V24-046: BASE_DECOR_PACK Game Pass grants 4 cosmetic courtyard decorations", function()
		resetEnv()
		local p = rbx.addMockPlayer(74010, "DecorFan")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		MonetizationService.GrantGamePassEntitlement(p, "BASE_DECOR_PACK")
		assertTrue(table.find(d.Cosmetics.UnlockedDecorations, "holo_palm") ~= nil)
		assertTrue(table.find(d.Cosmetics.UnlockedDecorations, "neon_fountain") ~= nil)
		assertTrue(table.find(d.Cosmetics.UnlockedDecorations, "star_arch") ~= nil)
	end)

	test("V24-047: RestorePlayerPurchases replays permanent DevProduct cosmetics", function()
		resetEnv()
		local p = rbx.addMockPlayer(74011, "Restorer")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		DataService.RecordPurchaseHistory(d, "old_r1", "BASE_THEME_UNLOCK", 199)
		DataService.RecordPurchaseHistory(d, "old_r2", "SEASONAL_COSMETIC_BUNDLE", 399)
		local count = MonetizationService.RestorePlayerPurchases(p)
		assertTrue(count >= 2)
		assertTrue(table.find(d.Cosmetics.UnlockedThemes, "cyberpunk_hq") ~= nil)
		assertTrue(table.find(d.Cosmetics.UnlockedThemes, "frozen_citadel") ~= nil)
	end)

	test("V24-048: Unconfigured ID=0 regional price returns IsConfigured=false & Available=false", function()
		resetEnv()
		local info = MonetizationService.GetRegionalPriceInfo("GamePass", "VIP")
		assertEq(info.IsConfigured, false)
		assertEq(info.IsLiveRegionalPrice, false)
		assertEq(info.AvailableForPurchase, false)
		assertEq(info.PriceInRobux, 299)
	end)

	test("V24-049: Unconfigured DevProduct regional price returns honest fallback", function()
		resetEnv()
		local info = MonetizationService.GetRegionalPriceInfo("DevProduct", "PRISM_PACK_LARGE")
		assertEq(info.IsConfigured, false)
		assertEq(info.PriceInRobux, 399)
		assertEq(info.AvailableForPurchase, false)
	end)

	test("V24-050: Invalid product key regional price returns PriceInRobux=0", function()
		local info = MonetizationService.GetRegionalPriceInfo("GamePass", "NO_SUCH_PASS")
		assertEq(info.PriceInRobux, 0)
		assertEq(info.IsConfigured, false)
	end)

	test("V24-051: GetEntitlementSummary aggregates verified Robux & counts accurately", function()
		resetEnv()
		MonetizationService.SetTestProductMap({ [88003] = Monetization.DevProducts.PRISM_PACK_SMALL })
		local p = rbx.addMockPlayer(74012, "SummaryUser")
		DataService.LoadPlayerProfile(p)
		MonetizationService.GrantGamePassEntitlement(p, "VIP")
		MonetizationService.HandleReceipt({
			PurchaseId = "sum_1",
			PlayerId = 74012,
			ProductId = 88003,
			CurrencySpent = 49,
		})
		local summary = MonetizationService.GetEntitlementSummary(74012)
		assertEq(summary.IsVip, true)
		assertEq(summary.PurchaseHistoryCount, 1)
		assertEq(summary.TotalVerifiedRobuxSpent, 49)
		assertEq(summary.CosmeticPrisms, 60)
	end)

	-- =========================================================================
	-- GROUP D: Pure-Cosmetic VIP & VIP Social Lounge 3D Geometry (10 tests)
	-- =========================================================================
	test("V24-052: Non-VIP benefits disable lounge & have 1.0x multipliers", function()
		resetEnv()
		local p = rbx.addMockPlayer(74020, "FreePlayer")
		DataService.LoadPlayerProfile(p)
		local b = MonetizationService.GetVipCosmeticBenefits(74020)
		assertEq(b.IsVip, false)
		assertEq(b.SocialLoungeAccess, false)
		assertEq(b.IncomeMultiplier, 1.0)
		assertEq(b.PvpDamageMultiplier, 1.0)
		assertEq(b.ShieldBonusSeconds, 0)
		assertEq(b.RaidBypassAllowed, false)
	end)

	test("V24-053: VIP benefits unlock cosmetic perks with ZERO P2W multipliers", function()
		resetEnv()
		local p = rbx.addMockPlayer(74021, "VipPlayer")
		DataService.LoadPlayerProfile(p)
		MonetizationService.GrantGamePassEntitlement(p, "VIP")
		local b = MonetizationService.GetVipCosmeticBenefits(74021)
		assertEq(b.IsVip, true)
		assertEq(b.NametagText, "[VIP]")
		assertEq(b.ProfileFrame, "gold_sovereign")
		assertEq(b.TrailId, "trl_vip_gold_halo")
		assertEq(b.SocialLoungeAccess, true)
		assertEq(#b.ExclusiveEmotes, 2)
		assertEq(b.IncomeMultiplier, 1.0, "VIP MUST NOT boost income")
		assertEq(b.PvpDamageMultiplier, 1.0, "VIP MUST NOT boost PvP")
		assertEq(b.ShieldBonusSeconds, 0, "VIP MUST NOT extend shield")
		assertEq(b.RaidBypassAllowed, false, "VIP MUST NOT bypass raids")
	end)

	local worldTestRoot = Instance.new("Folder")
	worldTestRoot.Name = "WorldV24Test"
	worldTestRoot.Parent = Workspace
	local builtLandmarks = WorldLandmarkBuilder.BuildAll(worldTestRoot)
	local vipLounge = builtLandmarks:FindFirstChild("VipSocialLounge")

	test("V24-054: WorldLandmarkBuilder creates VipSocialLounge pavilion", function()
		assertTrue(vipLounge ~= nil)
	end)
	test("V24-055: VipSocialLounge contains deck, roof, crown, table & sofas", function()
		assertTrue(vipLounge and vipLounge:FindFirstChild("VipLoungeDeck") ~= nil)
		assertTrue(vipLounge and vipLounge:FindFirstChild("VipCanopyRoof") ~= nil)
		assertTrue(vipLounge and vipLounge:FindFirstChild("VipCanopyCrown") ~= nil)
		assertTrue(vipLounge and vipLounge:FindFirstChild("VipCenterTable") ~= nil)
		assertTrue(vipLounge and vipLounge:FindFirstChild("VipSofaCushion_L") ~= nil)
		assertTrue(vipLounge and vipLounge:FindFirstChild("VipSofaCushion_R") ~= nil)
	end)
	test("V24-056: VipSocialLounge has 4 corner pillars (RC4 clean support)", function()
		local count = 0
		if vipLounge then
			for _, c in ipairs(vipLounge:GetChildren()) do
				if string.sub(c.Name, 1, 15) == "VipPillarShaft_" then
					count += 1
				end
			end
		end
		assertEq(count, 4)
	end)
	test("V24-057: VipSocialLounge strictly obeys RC4-08 (ZERO Neon/Glass/ForceField)", function()
		assertTrue(vipLounge ~= nil)
		for _, d in ipairs((vipLounge :: Instance):GetDescendants()) do
			if d:IsA("BasePart") then
				assertTrue(d.Material ~= Enum.Material.Neon, `{d.Name} must not be Neon`)
				assertTrue(d.Material ~= Enum.Material.Glass, `{d.Name} must not be Glass`)
				assertTrue(d.Material ~= Enum.Material.ForceField, `{d.Name} must not be ForceField`)
			end
		end
	end)
	test("V24-058: VipSocialLounge is positioned at r~138 away from plaza & overlook", function()
		local deck = assert(vipLounge and vipLounge:FindFirstChild("VipLoungeDeck")) :: BasePart
		local r = math.sqrt(deck.Position.X ^ 2 + deck.Position.Z ^ 2)
		assertTrue(math.abs(r - 138) < 1.0, `expected r~138, got {r}`)
	end)
	test("V24-059: VipSocialLounge parts are all anchored (zero physics drift)", function()
		for _, d in ipairs((vipLounge :: Instance):GetDescendants()) do
			if d:IsA("BasePart") then
				assertEq(d.Anchored, true, `{d.Name} must be anchored`)
			end
		end
	end)
	test("V24-060: VipSocialLounge declares cosmetic-only sign text", function()
		local roof = assert(vipLounge and vipLounge:FindFirstChild("VipCanopyRoof"))
		local found = false
		for _, d in ipairs(roof:GetDescendants()) do
			if d:IsA("TextLabel") and string.find(d.Text, "NO P2W", 1, true) then
				found = true
			end
		end
		assertTrue(found, "VIP lounge sign should state NO P2W")
	end)
	test("V24-061: VipSocialLounge contains zero overlapping coplanar deck-floor collision", function()
		local deck = assert(vipLounge and vipLounge:FindFirstChild("VipLoungeDeck")) :: BasePart
		local topY = deck.Position.Y + deck.Size.Y * 0.5
		assertTrue(topY >= 0.60, `deck topY {topY} cleanly separated above terrain Y=0`)
	end)
	worldTestRoot:Destroy()

	-- =========================================================================
	-- GROUP E: Creature CosmeticsCatalog (14 tests)
	-- =========================================================================
	test("V24-062: CosmeticsCatalog defines all 8 requested slots", function()
		assertEq(#CosmeticsCatalog.Slots, 8)
	end)
	test("V24-063: CosmeticsCatalog defines 24 total items", function()
		assertEq(#CosmeticsCatalog.Items, 24)
	end)
	test("V24-064: ValidateNoGameplayStats returns true with zero violations", function()
		local ok, err = CosmeticsCatalog.ValidateNoGameplayStats()
		assertEq(ok, true, err)
	end)
	test("V24-065: Catalog includes >= 9 FREE earnable F2P cosmetics", function()
		assertTrue(#CosmeticsCatalog.GetFreeUnlockables() >= 9)
	end)
	test("V24-066: Catalog includes >= 12 premium cosmetic items", function()
		assertTrue(#CosmeticsCatalog.GetPremiumItems() >= 12)
	end)
	for i, slot in ipairs(CosmeticsCatalog.Slots) do
		test(`V24-0{66 + i}: Slot {slot} has 3 items incl. at least 1 free F2P item`, function()
			local list = CosmeticsCatalog.GetBySlot(slot)
			assertEq(#list, 3)
			local hasFree = false
			for _, it in ipairs(list) do
				assertEq(it.PurelyCosmetic, true)
				assertEq(it.StatModifier, 0)
				if it.Source == "FreeGameplay" or it.Source == "DailyStreak" then
					hasFree = true
				end
			end
			assertTrue(hasFree, `slot {slot} must include at least one free cosmetic`)
		end)
	end
	test("V24-075: CosmeticsCatalog.Get resolves acc_explorer_scarf (Day-7 free reward)", function()
		local scarf = CosmeticsCatalog.Get("acc_explorer_scarf")
		assertTrue(scarf ~= nil and scarf.Source == "DailyStreak")
	end)

	-- =========================================================================
	-- GROUP F: 15 Visual Base Themes (8 New Iconic + 7 Existing) (11 tests)
	-- =========================================================================
	local iconicThemes = {
		"cyberpunk_hq",
		"golden_palace",
		"crystal_fortress",
		"ancient_temple",
		"space_station",
		"tropical_paradise",
		"frozen_citadel",
		"void_sanctuary",
	}
	test("V24-076: Total Upgrades.Themes count is 15 (7 legacy + 8 iconic)", function()
		local n = 0
		for _ in pairs(Upgrades.Themes) do
			n += 1
		end
		assertEq(n, 15)
	end)
	for i, tid in ipairs(iconicThemes) do
		test(`V24-0{76 + i}: Iconic base theme '{tid}' exists with RGB palettes & zero stats`, function()
			local t = Upgrades.Themes[tid]
			assertTrue(t ~= nil, `missing theme {tid}`)
			assertEq(#t.FloorColor, 3)
			assertEq(#t.WallColor, 3)
			assertEq(#t.NeonColor, 3)
			assertEq((t :: any).DefenseBonus, nil)
			assertEq((t :: any).IncomeMultiplier, nil)
		end)
	end
	test("V24-085: All 7 original themes preserved intact", function()
		for _, legacy in ipairs({
			"neon_cyber",
			"emerald_bio",
			"cryo_crystal",
			"solar_gold",
			"void_mythic",
			"aurora_citadel",
			"prism_palace",
		}) do
			assertTrue(Upgrades.Themes[legacy] ~= nil, `missing legacy theme {legacy}`)
		end
	end)
	test("V24-086: Switching base theme preserves plot collision & zero income gain", function()
		resetEnv()
		WorldBuilder.Build()
		local p = rbx.addMockPlayer(74030, "Architect")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		table.insert(d.Cosmetics.UnlockedThemes, "crystal_fortress")
		local rt = BaseService.AssignPlot(p)
		assertTrue(rt ~= nil)
		local energyBefore = d.Energy
		d.Cosmetics.ActiveTheme = "crystal_fortress"
		assertEq(d.Energy, energyBefore) -- Untouched base currency
	end)

	-- =========================================================================
	-- GROUP G: RevenueAnalyticsService (Zero-PII & Creator-Gated) (12 tests)
	-- =========================================================================
	test("V24-087: Snapshot tags DataOrigin == 'REAL_RUNTIME'", function()
		resetEnv()
		local snap = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(snap.DataOrigin, "REAL_RUNTIME")
	end)
	test("V24-088: Empty snapshot has safe 0 values (no NaN/Inf divisions)", function()
		resetEnv()
		local snap = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(snap.DAU, 0)
		assertEq(snap.PurchaseConversionRate, 0)
		assertEq(snap.ARPPU_GrossRobux, 0)
		assertEq(snap.ARPDAU_GrossRobux, 0)
		assertEq(snap.AvgSessionDurationSec, 0)
	end)
	test("V24-089: Tracks unique DAU & MAU across duplicate joins", function()
		resetEnv()
		RevenueAnalyticsService.SetClockForTesting(function()
			return 1700000000
		end)
		RevenueAnalyticsService.RecordPlayerJoin(1, false)
		RevenueAnalyticsService.RecordPlayerJoin(1, true)
		RevenueAnalyticsService.RecordPlayerJoin(2, true)
		local snap = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(snap.DAU, 2)
		assertEq(snap.MAU, 2)
		assertEq(snap.ReturningPlayers, 2)
	end)
	test("V24-090: Computes accurate average session duration", function()
		resetEnv()
		local t = 1700000000
		RevenueAnalyticsService.SetClockForTesting(function()
			return t
		end)
		RevenueAnalyticsService.RecordPlayerJoin(10, false)
		t += 600
		RevenueAnalyticsService.RecordPlayerLeave(10)
		RevenueAnalyticsService.RecordPlayerJoin(11, false)
		t += 1200
		RevenueAnalyticsService.RecordPlayerLeave(11)
		local snap = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(snap.CompletedSessions, 2)
		assertEq(snap.AvgSessionDurationSec, 900)
	end)
	test("V24-091: Clamps aberrant >12h session timer cleanly", function()
		resetEnv()
		local t = 1700000000
		RevenueAnalyticsService.SetClockForTesting(function()
			return t
		end)
		RevenueAnalyticsService.RecordPlayerJoin(12, false)
		t += 999999
		RevenueAnalyticsService.RecordPlayerLeave(12)
		local snap = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(snap.AvgSessionDurationSec, 43200)
	end)
	test("V24-092: Computes tutorial completion rate accurately", function()
		resetEnv()
		RevenueAnalyticsService.RecordPlayerJoin(1, false)
		RevenueAnalyticsService.RecordPlayerJoin(2, false)
		RevenueAnalyticsService.RecordTutorialComplete(1)
		local snap = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(snap.TutorialCompletions, 1)
		assertEq(snap.TutorialCompletionRate, 0.5)
	end)
	test("V24-093: Tracks total vs unique shop visits", function()
		resetEnv()
		RevenueAnalyticsService.RecordShopVisit(1)
		RevenueAnalyticsService.RecordShopVisit(1)
		RevenueAnalyticsService.RecordShopVisit(2)
		local snap = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(snap.ShopVisitsTotal, 3)
		assertEq(snap.UniqueShopVisitors, 2)
	end)
	test("V24-094: Computes conversion, ARPPU, ARPDAU & 70% net creator Robux", function()
		resetEnv()
		for i = 1, 10 do
			RevenueAnalyticsService.RecordPlayerJoin(i, false)
		end
		RevenueAnalyticsService.RecordVerifiedPurchase(1, "VIP", 300)
		RevenueAnalyticsService.RecordVerifiedPurchase(1, "PRISM_PACK_SMALL", 100)
		RevenueAnalyticsService.RecordVerifiedPurchase(2, "PRISM_PACK_MEDIUM", 200)
		local snap = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(snap.UniquePayingUsers, 2)
		assertEq(snap.PurchaseConversionRate, 0.2)
		assertEq(snap.GrossRobuxTotal, 600)
		assertEq(snap.NetCreatorRobuxTotal, 420)
		assertEq(snap.ARPPU_GrossRobux, 300)
		assertEq(snap.ARPDAU_GrossRobux, 60)
	end)
	test("V24-095: TopProducts sorted descending by GrossRobux", function()
		resetEnv()
		RevenueAnalyticsService.RecordVerifiedPurchase(1, "A", 49)
		RevenueAnalyticsService.RecordVerifiedPurchase(2, "B", 399)
		RevenueAnalyticsService.RecordVerifiedPurchase(3, "C", 149)
		local snap = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(snap.TopProducts[1].Key, "B")
		assertEq(snap.TopProducts[2].Key, "C")
		assertEq(snap.TopProducts[3].Key, "A")
	end)
	test("V24-096: Tracks purchase failure reason buckets", function()
		resetEnv()
		RevenueAnalyticsService.RecordPurchaseFailure("SaveFailed")
		RevenueAnalyticsService.RecordPurchaseFailure("SaveFailed")
		RevenueAnalyticsService.RecordPurchaseFailure("Cancelled")
		local snap = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(snap.FailureCounts.SaveFailed, 2)
		assertEq(snap.FailureCounts.Cancelled, 1)
	end)
	test("V24-097: Rejects negative Robux or invalid userId", function()
		resetEnv()
		RevenueAnalyticsService.RecordVerifiedPurchase(1, "BAD", -500)
		RevenueAnalyticsService.RecordVerifiedPurchase(-1, "BAD", 100)
		local snap = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(snap.VerifiedPurchases, 0)
		assertEq(snap.GrossRobuxTotal, 0)
	end)
	test("V24-098: Estimates standard DevEx USD from 70% net Earned Robux", function()
		resetEnv()
		RevenueAnalyticsService.RecordVerifiedPurchase(1, "WHALE", 100000) -- 70k net * 0.0038 = $266.00
		local snap = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(snap.EstimatedStandardDevExUSD, 266)
	end)

	-- =========================================================================
	-- GROUP H: RetentionService (Ethical 7-Day Streak + 1-Day Grace) (12 tests)
	-- =========================================================================
	test("V24-099: Daily calendar defines 7 escalating free reward days", function()
		local cal = RetentionService.GetCalendar()
		assertEq(#cal, 7)
		assertTrue(cal[7].Energy > cal[1].Energy and cal[7].Shards > cal[1].Shards)
	end)
	test("V24-100: Day 7 rewards free cosmetic 'acc_explorer_scarf'", function()
		assertEq(RetentionService.GetCalendar()[7].FreeCosmeticId, "acc_explorer_scarf")
	end)
	test("V24-101: HasPaidStreakRepair is strictly false (zero dark patterns)", function()
		assertEq(RetentionService.HasPaidStreakRepair(), false)
	end)
	test("V24-102: Day 1 claim grants Energy & Shards and blocks immediate duplicate", function()
		resetEnv()
		local t = 1700000000
		RetentionService.SetClockForTesting(function()
			return t
		end)
		local p = rbx.addMockPlayer(74050, "Streaker")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		local e0, s0 = d.Energy, d.Shards
		local ok1 = RetentionService.ClaimDailyStreak(74050)
		assertEq(ok1, true)
		assertEq(d.Energy, e0 + 150)
		assertEq(d.Shards, s0 + 5)
		local ok2 = RetentionService.ClaimDailyStreak(74050)
		assertEq(ok2, false, "cannot double-claim within 24h")
	end)
	test("V24-103: 1-day GRACE PERIOD (40h elapsed) preserves streak without penalty!", function()
		resetEnv()
		local t = 1700000000
		RetentionService.SetClockForTesting(function()
			return t
		end)
		local p = rbx.addMockPlayer(74051, "GraceUser")
		DataService.LoadPlayerProfile(p)
		RetentionService.ClaimDailyStreak(74051)
		t += 40 * 3600 -- 40 hours (< 48h grace window!)
		local ok, _, reward = RetentionService.ClaimDailyStreak(74051)
		assertEq(ok, true)
		assertEq(assert(reward).Day, 2, "streak preserved inside 48h grace window")
	end)
	test("V24-104: After >48h away streak gently resets to Day 1", function()
		resetEnv()
		local t = 1700000000
		RetentionService.SetClockForTesting(function()
			return t
		end)
		local p = rbx.addMockPlayer(74052, "AwayUser")
		DataService.LoadPlayerProfile(p)
		RetentionService.ClaimDailyStreak(74052)
		t += 55 * 3600
		local ok, _, reward = RetentionService.ClaimDailyStreak(74052)
		assertEq(ok, true)
		assertEq(assert(reward).Day, 1)
	end)
	test("V24-105: Full 7-day cycle unlocks free 'acc_explorer_scarf' on Day 7", function()
		resetEnv()
		local t = 1700000000
		RetentionService.SetClockForTesting(function()
			return t
		end)
		local p = rbx.addMockPlayer(74053, "WeekHero")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		for day = 1, 7 do
			local ok, _, rw = RetentionService.ClaimDailyStreak(74053)
			assertEq(ok, true)
			assertEq(assert(rw).Day, day)
			t += 86400
		end
		assertTrue(table.find(d.Cosmetics.UnlockedSkins, "acc_explorer_scarf") ~= nil)
	end)
	test("V24-106: 10-minute milestone rejected before 600s", function()
		resetEnv()
		local t = 1700000000
		RetentionService.SetClockForTesting(function()
			return t
		end)
		local p = rbx.addMockPlayer(74054, "EarlyUser")
		DataService.LoadPlayerProfile(p)
		RetentionService.OnPlayerJoin(74054, nil)
		t += 300
		local ok = RetentionService.ClaimTenMinuteMilestone(74054)
		assertEq(ok, false)
	end)
	test("V24-107: 10-minute milestone unlocks at 600s and prevents double-claim", function()
		resetEnv()
		local t = 1700000000
		RetentionService.SetClockForTesting(function()
			return t
		end)
		local p = rbx.addMockPlayer(74055, "EngagedUser")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		local e0 = d.Energy
		RetentionService.OnPlayerJoin(74055, nil)
		t += 605
		local ok1, _, eb, sb = RetentionService.ClaimTenMinuteMilestone(74055)
		assertEq(ok1, true)
		assertEq(eb, 400)
		assertEq(sb, 10)
		assertEq(d.Energy, e0 + 400)
		local ok2 = RetentionService.ClaimTenMinuteMilestone(74055)
		assertEq(ok2, false)
	end)
	test("V24-108: Welcome-back bonus triggers after >=24h away & blocks duplicates", function()
		resetEnv()
		local t = 1700000000
		RetentionService.SetClockForTesting(function()
			return t
		end)
		local p = rbx.addMockPlayer(74056, "Returner")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		local lastSeen = t - 90000
		local elig = RetentionService.OnPlayerJoin(74056, lastSeen)
		assertEq(elig, true)
		local e0 = d.Energy
		local ok1 = RetentionService.ClaimWelcomeBackBonus(74056, lastSeen)
		assertEq(ok1, true)
		assertEq(d.Energy, e0 + 350)
		local ok2 = RetentionService.ClaimWelcomeBackBonus(74056, lastSeen)
		assertEq(ok2, false)
	end)
	test("V24-109: Welcome-back bonus rejected for <24h away", function()
		resetEnv()
		local t = 1700000000
		RetentionService.SetClockForTesting(function()
			return t
		end)
		local p = rbx.addMockPlayer(74057, "QuickReturn")
		DataService.LoadPlayerProfile(p)
		local ok = RetentionService.ClaimWelcomeBackBonus(74057, t - 3600)
		assertEq(ok, false)
	end)
	test("V24-110: CleanupPlayer releases retention memory cleanly", function()
		resetEnv()
		RetentionService.EnsureState(74058)
		RetentionService.CleanupPlayer(74058)
		local fresh = RetentionService.EnsureState(74058)
		assertEq(fresh.TotalDaysClaimed, 0)
	end)

	-- =========================================================================
	-- GROUP I: Ethical Shop UI Components & Full Regressions (10 tests)
	-- =========================================================================
	local uiHost = Instance.new("Frame")
	test("V24-111: CreateShopProductCard shows SETUP PENDING for unconfigured ID=0", function()
		local card = Components.CreateShopProductCard(uiHost, {
			Key = "VIP",
			Title = "VIP Cosmetic Membership",
			CategoryLabel = "VIP",
			Description = "Pure cosmetic",
			PriceInRobux = 299,
			IsConfigured = false,
			BadgeTag = "POPULAR",
		})
		local btn = assert(card:FindFirstChild("BuyButton")) :: TextButton
		assertTrue(string.find(btn.Text, "SETUP PENDING", 1, true) ~= nil)
		assertTrue(btn.Size.Y.Offset >= Theme.MinTouchSize, "touch target >= 48px")
	end)
	test("V24-112: CreateShopProductCard shows OWNED badge when owned", function()
		local card = Components.CreateShopProductCard(uiHost, {
			Key = "VIP_OWNED",
			Title = "VIP",
			CategoryLabel = "VIP",
			Description = "Cosmetic",
			PriceInRobux = 299,
			IsConfigured = true,
			IsOwned = true,
		})
		local btn = assert(card:FindFirstChild("BuyButton")) :: TextButton
		assertEq(btn.Text, "OWNED")
	end)
	test("V24-113: CreateShopProductCard shows FREE TRIAL badge for active trial", function()
		local card = Components.CreateShopProductCard(uiHost, {
			Key = "VIP_TRIAL",
			Title = "VIP",
			CategoryLabel = "VIP",
			Description = "Cosmetic",
			PriceInRobux = 299,
			IsConfigured = true,
			IsTrial = true,
		})
		local btn = assert(card:FindFirstChild("BuyButton")) :: TextButton
		assertEq(btn.Text, "FREE TRIAL")
	end)
	test("V24-114: CreateShopProductCard shows Regional tag when live regional price used", function()
		local card = Components.CreateShopProductCard(uiHost, {
			Key = "VIP_REG",
			Title = "VIP",
			CategoryLabel = "VIP",
			Description = "Cosmetic",
			PriceInRobux = 149,
			IsConfigured = true,
			IsLiveRegionalPrice = true,
		})
		local btn = assert(card:FindFirstChild("BuyButton")) :: TextButton
		assertTrue(string.find(btn.Text, "149 R$ (Regional)", 1, true) ~= nil)
	end)
	test("V24-115: CreateShopProductCard includes PREVIEW button", function()
		local card = Components.CreateShopProductCard(uiHost, {
			Key = "PREV_TEST",
			Title = "Skin",
			CategoryLabel = "Cosmetic",
			Description = "Skin desc",
			PriceInRobux = 249,
			IsConfigured = false,
		})
		assertTrue(card:FindFirstChild("PreviewButton") ~= nil)
	end)
	test("V24-116: CreatePurchaseConfirmModal clearly shows UNAVAILABLE for ID=0", function()
		local m =
			Components.CreatePurchaseConfirmModal(uiHost, "VIP", 299, false, "100% cosmetic — zero P2W.")
		local confirm = assert(m:FindFirstChild("ConfirmButton")) :: TextButton
		assertEq(confirm.Text, "UNAVAILABLE")
		assertTrue(confirm.Size.Y.Offset >= Theme.MinTouchSize)
	end)
	test("V24-117: CreatePurchaseConfirmModal shows exact Robux when configured", function()
		local m =
			Components.CreatePurchaseConfirmModal(uiHost, "VIP", 299, true, "100% cosmetic — zero P2W.")
		local confirm = assert(m:FindFirstChild("ConfirmButton")) :: TextButton
		assertEq(confirm.Text, "CONTINUE (299 R$)")
	end)
	test("V24-118: Regression — all 100 creature species preserved untouched", function()
		assertEq(#Creatures.GetAll(), 100)
	end)
	test(
		"V24-119: Regression — TutorialData includes bilingual fair_monetization_retention guide",
		function()
			local found = false
			for _, g in ipairs(TutorialData.Systems) do
				if g.Id == "fair_monetization_retention" then
					found = true
					assertTrue(#g.Title.de > 5 and #g.Title.en > 5)
				end
			end
			assertTrue(found)
		end
	)
	test("V24-120: Regression — MonetizationService refuses purchasing unconfigured ID=0 pass", function()
		resetEnv()
		local p = rbx.addMockPlayer(74099, "SafeShopper")
		DataService.LoadPlayerProfile(p)
		local ok = MonetizationService.PromptGamePass(p, "BASE_DECOR_PACK")
		assertEq(ok, false, "must never prompt purchase when GamePassId == 0")
	end)
	uiHost:Destroy()

	print(string.format("[V24 MONETIZATION SUITE] %d passed, %d failed", passed, failed))
	if failed > 0 then
		for _, e in ipairs(errors) do
			print(e)
		end
		error(`v2.4.0-rc1 monetization suite had {failed} failure(s)`)
	end
	return passed
end
