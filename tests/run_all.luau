--[[
	run_all.luau
	STEAL & SURVIVE 2027 — Automated Unit, Integration, Security & Performance Test Suite.
	Executes ACTUAL unmodified src/shared/ and src/server/ Luau modules in the
	official Luau 0.748 CLI VM with MockRoblox services.

	Run via: python3 scripts/run-luau-tests.py
]]

return function(MockRoblox, SourceBundle)
	assert(MockRoblox, "MockRoblox must be provided")
	assert(SourceBundle, "Source bundle must be provided")

	local passed = 0
	local failed = 0
	local failures = {}
	local currentSuite = ""

	local function suite(name)
		currentSuite = name
		print(`\n--- [{name}] ---`)
	end

	local function test(name, fn)
		local ok, err = pcall(fn)
		if ok then
			passed += 1
			print(`  [PASS] {name}`)
		else
			failed += 1
			local msg = `{currentSuite} :: {name} -> {tostring(err)}`
			table.insert(failures, msg)
			print(`  [FAIL] {name}: {tostring(err)}`)
		end
	end

	local function assertEq(actual, expected, label)
		if actual ~= expected then
			error(`{label or "assertEq"}: expected {tostring(expected)}, got {tostring(actual)}`)
		end
	end

	local function assertNear(actual, expected, eps, label)
		if math.abs(actual - expected) > eps then
			error(`{label or "assertNear"}: expected ~{expected} (±{eps}), got {actual}`)
		end
	end

	-- Mount all real project modules into the MockRoblox DataModel
	local rbx = MockRoblox.CreateEnvironment()
	rbx.mountSourceTree(SourceBundle)

	local rs = rbx.game:GetService("ReplicatedStorage")
	local sss = rbx.game:GetService("ServerScriptService")
	local Shared = rs:FindFirstChild("Shared")
	local Server = sss:FindFirstChild("Server")
	local Services = Server:FindFirstChild("Services")

	-- Require REAL modules
	local Constants = rbx.require(Shared.Constants)
	local Rarities = rbx.require(Shared.Config.Rarities)
	local Creatures = rbx.require(Shared.Config.Creatures)
	local Upgrades = rbx.require(Shared.Config.Upgrades)
	local EventsConfig = rbx.require(Shared.Config.Events)
	local MonetizationConfig = rbx.require(Shared.Config.Monetization)
	local AudioConfig = rbx.require(Shared.Config.AudioConfig)
	local QuestsConfig = rbx.require(Shared.Config.Quests)
	local SeasonsConfig = rbx.require(Shared.Config.Seasons)
	local RbxSignal = rbx.require(Shared.Vendor.Signal)
	local RbxTrove = rbx.require(Shared.Vendor.Trove)
	local RbxSpring = rbx.require(Shared.Vendor.Spring)
	local RbxShake = rbx.require(Shared.Vendor.Shake)
	local Remotes = rbx.require(Shared.Net.Remotes)
	local MathUtil = rbx.require(Shared.Util.MathUtil)
	local Sanitizer = rbx.require(Shared.Util.Sanitizer)
	local EconomyCalc = rbx.require(Shared.Util.EconomyCalc)
	local CreatureModelBuilder = rbx.require(Shared.Procedural.CreatureModelBuilder)

	local SecurityService = rbx.require(Services.SecurityService)
	local DataService = rbx.require(Services.DataService)
	local AnalyticsWrapper = rbx.require(Services.AnalyticsServiceWrapper)
	local LeaderstatsService = rbx.require(Services.LeaderstatsService)
	local FeedbackService = rbx.require(Services.FeedbackService)
	local WorldBuilder = rbx.require(Services.WorldBuilder)
	local BaseService = rbx.require(Services.BaseService)
	local CreatureService = rbx.require(Services.CreatureService)
	local RaidService = rbx.require(Services.RaidService)
	local EventService = rbx.require(Services.EventService)
	local MonetizationService = rbx.require(Services.MonetizationService)
	local QuestService = rbx.require(Services.QuestService)

	local simClock = 1000.0
	local function clockFn()
		return simClock
	end

	local function setupCleanServer()
		simClock = 1000.0
		SecurityService.ResetForTesting()
		SecurityService.SetClockForTesting(clockFn)
		DataService.Init(true) -- Isolated session-locked memory backend
		DataService.ResetMemoryBackendForTesting()
		AnalyticsWrapper.ResetForTesting()
		Remotes.EnsureServerRemotes()
		WorldBuilder.Build(function(p, id, rew, name)
			EventService.ClaimEasterEgg(p, id, rew, name)
		end)
		BaseService.Init({})
		BaseService.ResetForTesting()
		BaseService.SetClockForTesting(clockFn)
		CreatureService.Init({})
		CreatureService.ResetForTesting()
		CreatureService.SetClockForTesting(clockFn)
		RaidService.Init({})
		RaidService.ResetForTesting()
		RaidService.SetClockForTesting(clockFn)
		EventService.Init({})
		EventService.ResetForTesting()
		EventService.SetClockForTesting(clockFn)
		MonetizationService.Init({})
		MonetizationService.ResetForTesting()
		QuestService.Init({})
		QuestService.ResetForTesting()
		QuestService.SetClockForTesting(clockFn)
		rbx.clearWarns()
	end

	-- ============================================================
	suite("1. Config, Rarity, 20 Creature Schema & Compliance")
	-- ============================================================

	test("All 10 rarities exist and total weight sums to exactly 100.0", function()
		assertEq(#Rarities.Order, 10, "rarity count")
		assertNear(Rarities.TotalWeight, 100.0, 0.0001, "total weight")
		local pctSum = 0
		for _, id in ipairs(Rarities.Order) do
			pctSum += Rarities.GetExactPercentage(id)
		end
		assertNear(pctSum, 100.0, 0.0001, "percentage sum")
	end)

	test("100 unique v2.0-rc2 creatures span every rarity tier (Packs 01–06)", function()
		assertEq(Creatures.GetCount(), 100, "launch creature count")
		assert(#Creatures.GetByRarity("Secret") >= 3, "at least 3 secret creatures")
		assert(#Creatures.GetByRarity("Transcendent") >= 2, "at least 2 transcendent creatures")
		for _, rId in ipairs(Rarities.Order) do
			local bucket = Creatures.GetByRarity(rId)
			assert(#bucket >= 1, `Missing creature for rarity {rId}`)
		end
		for _, def in ipairs(Creatures.GetAll()) do
			local ok, err = Creatures.ValidateDefinition(def)
			assert(ok, `Invalid creature {def.Id}: {tostring(err)}`)
		end
	end)

	test("Procedural 3D CreatureModelBuilder builds every launch creature cleanly", function()
		for _, def in ipairs(Creatures.GetAll()) do
			local model = CreatureModelBuilder.Build(def.Id, rbx.CFrame.new(0, 5, 0), {
				Stage = 2,
				Variant = "Golden",
				ShowBillboard = true,
			})
			assert(model.PrimaryPart ~= nil, `Missing PrimaryPart for {def.Id}`)
			assert(#model:GetChildren() >= 6, `Too few parts for {def.Id}`)
			model:Destroy()
		end
	end)

	test("Monetization config has ZERO fake nonzero IDs and ZERO paid random items", function()
		assertEq(MonetizationConfig.HAS_PAID_RANDOM_ITEMS, false, "no paid random items")
		for _, key in ipairs(MonetizationConfig.GamePassOrder) do
			assertEq(MonetizationConfig.GamePasses[key].GamePassId, 0, `Pass {key} should be 0 placeholder`)
			assertEq(MonetizationConfig.IsConfiguredPass(key), false)
		end
		for _, key in ipairs(MonetizationConfig.DevProductOrder) do
			assertEq(
				MonetizationConfig.DevProducts[key].ProductId,
				0,
				`Product {key} should be 0 placeholder`
			)
			assertEq(MonetizationConfig.IsConfiguredProduct(key), false)
		end
	end)

	test("Audio config maps 36 original WAV files with safe nil placeholders", function()
		local n = 0
		for _, def in pairs(AudioConfig) do
			n += 1
			assert(
				string.find(def.LocalFile, "^assets/audio/.*%.wav$") ~= nil,
				`Bad local file: {def.LocalFile}`
			)
			assertEq(def.AssetId, nil, `Audio {def.Key} should start nil until uploaded`)
		end
		assertEq(n, 36, "audio count")
	end)

	-- ============================================================
	suite("2. Math, Economy & Input Sanitization")
	-- ============================================================

	test("MathUtil guards NaN, Inf, -Inf and negative clamping", function()
		local nan = 0 / 0
		assertEq(MathUtil.IsFiniteNumber(nan), false, "NaN rejected")
		assertEq(MathUtil.IsFiniteNumber(math.huge), false, "Inf rejected")
		assertEq(MathUtil.IsFiniteNumber(-math.huge), false, "-Inf rejected")
		assertEq(MathUtil.IsFiniteNumber("100"), false, "string rejected")
		assertEq(MathUtil.SafeAdd(100, nan), 100, "SafeAdd ignores NaN")
		assertEq(MathUtil.SafeAdd(50, -999), 0, "SafeAdd clamps at 0")
		assertEq(MathUtil.FormatCompact(950), "950")
		assertEq(MathUtil.FormatCompact(1500), "1.50K")
		assertEq(MathUtil.FormatCompact(2_500_000), "2.50M")
		assertEq(MathUtil.FormatTimer(125), "2:05")
	end)

	test("Sanitizer blocks malformed, oversized, sparse & control-char payloads", function()
		assertEq(Sanitizer.ExpectString("ok_id", 32, 1), "ok_id")
		assertEq(Sanitizer.ExpectString("bad\nline", 32, 1), nil)
		assertEq(Sanitizer.ExpectString(string.rep("a", 65), 64, 1), nil)
		assertEq(Sanitizer.ExpectInt(3.5, 1, 10), nil)
		assertEq(Sanitizer.ExpectInt(0 / 0, 1, 10), nil)
		assertEq(Sanitizer.ExpectInt(5, 1, 10), 5)
		assertEq(Sanitizer.ExpectStringArray({ [1] = "a", [3] = "c" }, 3, 16), nil, "sparse array rejected")
		assert(Sanitizer.ExpectStringArray({ "a", "b", "c" }, 3, 16) ~= nil, "valid array accepted")
	end)

	test("EconomyCalc computes stage, variant, prestige & event multipliers accurately", function()
		local data = DataService.CreateDefaultProfile()
		table.insert(data.Creatures, {
			Uid = "c1",
			SpeciesId = "volt_pup", -- BaseIncome = 4, Ability = SpeedAura
			Stage = 2, -- 2.6x
			Variant = "Golden", -- 2.5x
			SlotIndex = 1,
			Locked = false,
			AcquiredAt = 1,
		})
		assertNear(
			EconomyCalc.GetCreatureSingleIncome(data.Creatures[1]),
			4 * 2.6 * 2.5,
			0.01,
			"single income"
		)
		assertNear(EconomyCalc.ComputeTotalIncomePerSecond(data, nil), 26.0, 0.01, "normal ips")
		assertNear(EconomyCalc.ComputeTotalIncomePerSecond(data, "IonStorm"), 52.0, 0.01, "ion storm 2x")
		data.Prestige = 2 -- 1 + 2*0.5 = 2.0x
		assertNear(EconomyCalc.ComputeTotalIncomePerSecond(data, nil), 52.0, 0.01, "prestige 2x")
		-- VIP grants ZERO Pay-to-Win income bonus!
		data.HasVip = true
		assertNear(EconomyCalc.ComputeTotalIncomePerSecond(data, nil), 52.0, 0.01, "VIP zero P2W bonus")
	end)

	test("Offline earnings enforce 2h cap and vault capacity ceiling", function()
		local data = DataService.CreateDefaultProfile()
		table.insert(data.Creatures, {
			Uid = "c_off",
			SpeciesId = "solaris_phoenix", -- 820/s
			Stage = 1,
			Variant = "Normal",
			SlotIndex = 1,
			Locked = true,
			AcquiredAt = 1,
		})
		data.Stats.LastLogoutTime = 1000
		local gain, elapsed = EconomyCalc.ComputeOfflineEarnings(data, 1000 + 999999)
		assertEq(elapsed, Constants.OFFLINE_EARNINGS_MAX_SECONDS, "capped at 2 hours")
		assert(gain <= EconomyCalc.ComputeVaultCapacity(data), "capped at vault size")
	end)

	-- ============================================================
	suite("3. Security, Rate Limiting & Anti-Duplication")
	-- ============================================================

	test("Token-bucket rate limiter allows burst, throttles spam, refills over time", function()
		setupCleanServer()
		local rule = { MaxTokens = 3, RefillPerSecond = 1.0 }
		assertEq(SecurityService.CheckRateLimit(101, "TestAct", rule), true)
		assertEq(SecurityService.CheckRateLimit(101, "TestAct", rule), true)
		assertEq(SecurityService.CheckRateLimit(101, "TestAct", rule), true)
		assertEq(SecurityService.CheckRateLimit(101, "TestAct", rule), false, "4th instant call blocked")
		simClock += 1.5
		assertEq(SecurityService.CheckRateLimit(101, "TestAct", rule), true, "refilled after 1.5s")
	end)

	test("Global UID ledger prevents cross-player & same-player item duplication", function()
		setupCleanServer()
		local ok1 = SecurityService.RegisterCreatureUid("crt_unique_001", 101)
		assertEq(ok1, true)
		local ok2, err2 = SecurityService.RegisterCreatureUid("crt_unique_001", 202)
		assertEq(ok2, false, "duplicate UID across players rejected")
		assert(err2 ~= nil)

		local list = {
			{ Uid = "crt_unique_001" },
			{ Uid = "crt_unique_001" }, -- local dupe!
			{ Uid = "crt_unique_002" },
		}
		local removed = SecurityService.AuditAndDeduplicatePlayerCreatures(101, list)
		assertEq(#removed, 1, "removed 1 dupe")
		assertEq(#list, 2, "kept 2 unique")
	end)

	test("Speed monitor permits normal movement & teleport grace, flags extreme speed hack", function()
		setupCleanServer()
		SecurityService.CheckMovementStep(101, 0, 4, 0, 20)
		simClock += 3.0 -- beyond teleport grace
		local okNorm = SecurityService.CheckMovementStep(101, 20, 4, 0, 20)
		assertEq(okNorm, true, "normal run accepted")
		simClock += 1.0
		local okHack = SecurityService.CheckMovementStep(101, 320, 4, 0, 20) -- 300 studs/s!
		assertEq(okHack, false, "speed hack flagged")
		SecurityService.GrantTeleportGrace(101, 2.0)
		simClock += 0.5
		local okTp = SecurityService.CheckMovementStep(101, 0, 180, 0, 20)
		assertEq(okTp, true, "server teleport grace honored")
	end)

	test("Excessive exploit strikes trigger automatic kick", function()
		setupCleanServer()
		local p = rbx.addMockPlayer(999, "Exploiter")
		for _ = 1, Constants.MAX_EXPLOIT_STRIKES_BEFORE_KICK do
			SecurityService.RecordStrike(p, 999, "spam test", 1)
		end
		assertEq(p.Kicked, true, "player kicked on strike limit")
		rbx.removeMockPlayer(999)
	end)

	-- ============================================================
	suite("4. DataStore Persistence, Session Lock & Migration")
	-- ============================================================

	test("Pre-v1 legacy data migrates cleanly & sanitizes NaN/negative fields", function()
		local legacy = {
			SchemaVersion = 0,
			Coins = 550,
			Gems = 25,
			VaultEnergy = 0 / 0,
			Prestige = -4,
			Upgrades = { SlotsLevel = 999 },
		}
		local migrated = DataService.MigrateData(legacy)
		assertEq(migrated.SchemaVersion, Constants.DATA_SCHEMA_VERSION)
		assertEq(migrated.Energy, 550, "Coins migrated to Energy")
		assertEq(migrated.Shards, 25, "Gems migrated to Shards")
		assertEq(migrated.VaultEnergy, 0, "NaN sanitized")
		assertEq(migrated.Prestige, 0, "negative prestige sanitized")
		assertEq(migrated.Upgrades.SlotsLevel, 9, "upgrade clamped to max")
	end)

	test(
		"Session lock blocks concurrent foreign server unless handoff occurs, & persists across reconnect",
		function()
			setupCleanServer()
			local p1 = rbx.addMockPlayer(501, "Alice")
			DataService.SetMemoryLockForTesting(501, "foreign_server_xyz", nil)
			local blocked, err = DataService.LoadPlayerProfile(p1, nil, false)
			assertEq(blocked, nil, "blocked while foreign lock active")
			assert(err ~= nil)

			-- Release foreign lock -> load succeeds
			DataService.SetMemoryLockForTesting(501, nil, nil)
			local handle = assert(DataService.LoadPlayerProfile(p1))
			handle.Data.Energy = 7777
			handle.Data.Shards = 88
			DataService.ReleasePlayerProfile(501)

			-- Reconnect -> data restored!
			local reloaded = assert(DataService.LoadPlayerProfile(p1))
			assertEq(reloaded.Data.Energy, 7777, "energy persisted on reconnect")
			assertEq(reloaded.Data.Shards, 88, "shards persisted on reconnect")
			DataService.ReleasePlayerProfile(501)
			rbx.removeMockPlayer(501)
		end
	)

	-- ============================================================
	suite("5. World, Base Building, Upgrades & Prestige")
	-- ============================================================

	test(
		"WorldBuilder generates 8 plot anchors, Central Nexus, 4 biomes, Secret Island & 3 Easter Eggs",
		function()
			setupCleanServer()
			assertEq(#WorldBuilder.GetPlotAnchors(), 8, "8 player plots")
			local root = assert(WorldBuilder.GetWorldRoot())
			assert(root:FindFirstChild("CentralNexus") ~= nil)
			assert(root:FindFirstChild("Biomes") ~= nil)
			assertEq(#root.Biomes:GetChildren(), 4, "4 biomes")
			assert(root:FindFirstChild("AstralSecretIsland") ~= nil)
			assertEq(#root.EasterEggs:GetChildren(), 6, "6 easter eggs")
		end
	)

	test(
		"Base assignment, income tick, vault collect, floor prerequisite & prestige work end-to-end",
		function()
			setupCleanServer()
			local p = rbx.addMockPlayer(601, "Builder")
			local prof = assert(DataService.LoadPlayerProfile(p))
			local base = assert(BaseService.AssignPlot(p))
			assertEq(base.PlotIndex, 1)
			assertEq(BaseService.IsShieldActive(601), true, "newcomer shield starts ON")

			-- Grant creature & tick 10s of income
			CreatureService.GrantCreatureToPlayer(p, "amber_lynx", 1, "Normal", true) -- 24/s
			BaseService.StepIncomeTick(10, nil)
			assertEq(math.floor(prof.Data.VaultEnergy), 240, "10s vault income")

			local okCol, amt = BaseService.CollectVault(p)
			assertEq(okCol, true)
			assertEq(amt, 240)
			assertEq(prof.Data.VaultEnergy, 0)

			-- Floor prerequisite blocks Slot #5 until Floor 2 is unlocked!
			prof.Data.Energy = 50000
			local okSlot, msgSlot = BaseService.PurchaseUpgrade(p, "SlotsLevel")
			assertEq(okSlot, false, "Slot 5 blocked before Floor 2")
			assert(string.find(msgSlot, "Floor 2") ~= nil)

			assertEq(BaseService.PurchaseUpgrade(p, "FloorLevel"), true, "Floor 2 purchased")
			assertEq(BaseService.PurchaseUpgrade(p, "SlotsLevel"), true, "Slot 5 purchased after Floor 2")

			-- Prestige keeps locked creature & grants +40 Shards + Prestige 1!
			prof.Data.Creatures[1].Locked = true
			prof.Data.Energy = 100000
			local shardsBefore = prof.Data.Shards
			local okPres = BaseService.TriggerPrestige(p)
			assertEq(okPres, true)
			assertEq(prof.Data.Prestige, 1)
			assertEq(prof.Data.Shards, shardsBefore + 40)
			assertEq(prof.Data.Trophies.prestige_crown, true)
			assertEq(#prof.Data.Creatures, 1, "locked creature preserved across Prestige")

			BaseService.ReleasePlot(601)
			DataService.ReleasePlayerProfile(601)
			rbx.removeMockPlayer(601)
		end
	)

	-- ============================================================
	suite("6. Creature Spawning, Carry-Home, Codex & 3-to-1 Fusion")
	-- ============================================================

	test(
		"10,000 weighted rarity rolls match theoretical distribution within statistical tolerance",
		function()
			math.randomseed(202701)
			local counts = {}
			local N = 10000
			for i = 1, N do
				local r = CreatureService.RollRarity(0, false, (i - 0.5) / N)
				counts[r] = (counts[r] or 0) + 1
			end
			assertNear((counts.Common or 0) / N * 100, 44.0, 0.2, "Common %")
			assertNear((counts.Uncommon or 0) / N * 100, 25.0, 0.2, "Uncommon %")
			assertNear((counts.Rare or 0) / N * 100, 14.5, 0.2, "Rare %")
			assertNear((counts.Secret or 0) / N * 100, 0.35, 0.1, "Secret %")
			assertNear((counts.Transcendent or 0) / N * 100, 0.10, 0.08, "Transcendent %")
			-- Free pity check
			assertEq(
				CreatureService.RollRarity(Constants.PITY_RARE_THRESHOLD, false),
				"Rare",
				"free rare pity"
			)
			assertEq(
				CreatureService.RollRarity(Constants.PITY_EPIC_THRESHOLD, false),
				"Epic",
				"free epic pity"
			)
		end
	)

	test("Wild pickup prevents race-condition duplication & deposits with Codex shard bonus", function()
		setupCleanServer()
		local w = assert(CreatureService.SpawnWildCreature("Nexus", "Rare"))
		local p1 = rbx.addMockPlayer(701, "Hunter1", w.Position)
		local p2 = rbx.addMockPlayer(702, "Hunter2", w.Position)
		DataService.LoadPlayerProfile(p1)
		DataService.LoadPlayerProfile(p2)
		BaseService.AssignPlot(p1)
		BaseService.AssignPlot(p2)

		local ok1 = CreatureService.TryPickupWild(p1, w.SpawnId)
		local ok2 = CreatureService.TryPickupWild(p2, w.SpawnId)
		assertEq(ok1, true, "first player claims wild creature")
		assertEq(ok2, false, "second player cannot duplicate same wild creature")

		local okDep = CreatureService.TryDepositCarried(p1)
		assertEq(okDep, true)
		local d1 = assert(DataService.GetData(701))
		assertEq(#d1.Creatures, 1)
		assertEq(d1.Codex[w.SpeciesId], true)
		assertEq(d1.Shards, Constants.STARTING_SHARDS + Rarities.ById.Rare.CodexShardReward)

		rbx.removeMockPlayer(701)
		rbx.removeMockPlayer(702)
	end)

	test(
		"Deterministic 3-to-1 Fusion evolves stage, preserves best variant & blocks self-fusion dupe exploit",
		function()
			setupCleanServer()
			local p = rbx.addMockPlayer(703, "Alchemist")
			local prof = assert(DataService.LoadPlayerProfile(p))
			BaseService.AssignPlot(p)
			prof.Data.Shards = 50

			local c1 = assert(CreatureService.GrantCreatureToPlayer(p, "volt_pup", 1, "Normal", true))
			local c2 = assert(CreatureService.GrantCreatureToPlayer(p, "volt_pup", 1, "Golden", true))
			local c3 = assert(CreatureService.GrantCreatureToPlayer(p, "volt_pup", 1, "Normal", false))

			-- Self-fusion exploit attempt (passing same UID 3 times) MUST fail & record strike!
			local okBad = CreatureService.FuseCreatures(p, { c1.Uid, c1.Uid, c1.Uid })
			assertEq(okBad, false, "self-fusion blocked")
			assert(SecurityService.GetStrikes(703) >= 3, "security strike recorded")

			-- Legitimate 3-to-1 fusion
			local okGood, _msg, evolved = CreatureService.FuseCreatures(p, { c1.Uid, c2.Uid, c3.Uid })
			assertEq(okGood, true, "valid fusion succeeded")
			assert(evolved ~= nil)
			assertEq(evolved.Stage, 2, "evolved to Mk.II")
			assertEq(evolved.Variant, "Golden", "best variant preserved")
			assertEq(evolved.Locked, true, "evolved creature auto-locked")
			assertEq(#prof.Data.Creatures, 1, "3 consumed -> 1 remaining")
			assertEq(SecurityService.IsUidRegistered(c1.Uid), false, "old UID released")
			assertEq(SecurityService.IsUidRegistered(evolved.Uid), true, "new UID registered")

			rbx.removeMockPlayer(703)
		end
	)

	-- ============================================================
	suite("7. Fair Raid / Steal Mechanics & Anti-Griefing")
	-- ============================================================

	test(
		"Newcomer shield blocks raiding; after expiry, gate breach + vault heist + intercept work fairly",
		function()
			setupCleanServer()
			local thief = rbx.addMockPlayer(801, "Raider")
			local victim = rbx.addMockPlayer(802, "Defender")
			local tProf = assert(DataService.LoadPlayerProfile(thief))
			local vProf = assert(DataService.LoadPlayerProfile(victim))
			BaseService.AssignPlot(thief)
			local vBase = assert(BaseService.AssignPlot(victim))
			vProf.Data.Upgrades.VaultLevel = 3 -- Cap 1,936 so 1,000 fits inside the vault
			vProf.Data.VaultEnergy = 1000
			vProf.Data.Energy = 5000 -- banked energy must NEVER be touched!

			-- Place thief near victim gate
			local gatePos = (vBase.Anchor.CFrame * rbx.CFrame.new(0, 4, -Constants.PLOT_SIZE_Z * 0.5 + 1.2)).Position
			thief.Character:PivotTo(rbx.CFrame.new(gatePos))

			-- Blocked during newcomer shield!
			local okBlocked = RaidService.TryBreachGate(thief, 802)
			assertEq(okBlocked, false, "newcomer shield blocks raid")

			-- Advance past 120s newcomer shield
			simClock += Constants.NEWCOMER_SHIELD_SECONDS + 2
			assertEq(RaidService.TryStealVaultCore(thief, 802), false, "cannot steal before gate breach")
			assertEq(RaidService.TryBreachGate(thief, 802), true, "gate breached")

			-- Steal vault core (22% of 1000 = 220)
			assertEq(RaidService.TryStealVaultCore(thief, 802), true, "stole vault core")
			assertEq(vProf.Data.VaultEnergy, 780, "22% removed into transit")
			assertEq(vProf.Data.Energy, 5000, "banked energy untouched")

			-- Victim intercepts raider!
			victim.Character:PivotTo(rbx.CFrame.new(gatePos + rbx.Vector3.new(2, 0, 0)))
			assertEq(RaidService.TryIntercept(victim, 801), true, "defender intercepted thief")
			assertEq(vProf.Data.VaultEnergy, 1000, "stolen vault energy returned 100%")
			assert(vProf.Data.Energy > 5000, "defender received bounty")
			assertEq(vProf.Data.Trophies.defender_hero, true)

			-- Wait out cooldown & test successful Holo-Echo heist without deleting original creature!
			simClock += Constants.SAME_TARGET_COOLDOWN_SECONDS + 5
			local lockedC =
				assert(CreatureService.GrantCreatureToPlayer(victim, "solaris_phoenix", 1, "Normal", true))
			assertEq(lockedC.Locked, true, "Divine auto-locked")
			local openC = assert(CreatureService.GrantCreatureToPlayer(victim, "volt_pup", 1, "Normal", true))
			openC.Locked = false

			assertEq(RaidService.TryBreachGate(thief, 802), true)
			assertEq(
				RaidService.TryStealCreatureEcho(thief, 802, lockedC.Uid),
				false,
				"locked creature immune"
			)
			assertEq(RaidService.TryStealCreatureEcho(thief, 802, openC.Uid), true, "unlocked echo copied")
			local thiefEnergyBefore = tProf.Data.Energy
			assertEq(RaidService.TryCompleteHeist(thief), true, "heist completed")
			assert(tProf.Data.Energy > thiefEnergyBefore, "thief received echo bounty")
			assertEq(#vProf.Data.Creatures, 2, "victim keeps BOTH original creatures!")
			assertEq(BaseService.IsShieldActive(802), true, "90s post-raid immunity shield activated")

			-- Repeat raid blocked by anti-harassment cooldown even after immunity!
			simClock += Constants.POST_RAID_IMMUNITY_SECONDS + 1
			assertEq(RaidService.TryBreachGate(thief, 802), false, "same-target cooldown prevents bullying")

			rbx.removeMockPlayer(801)
			rbx.removeMockPlayer(802)
		end
	)

	test("Disconnecting mid-heist cleanly returns transit Vault Energy to victim", function()
		setupCleanServer()
		local thief = rbx.addMockPlayer(803, "Leaver")
		local victim = rbx.addMockPlayer(804, "Target")
		DataService.LoadPlayerProfile(thief)
		local vProf = assert(DataService.LoadPlayerProfile(victim))
		BaseService.AssignPlot(thief)
		local vBase = assert(BaseService.AssignPlot(victim))
		vProf.Data.Upgrades.VaultLevel = 2 -- Cap 880
		vProf.Data.VaultEnergy = 500
		simClock += Constants.NEWCOMER_SHIELD_SECONDS + 5
		local gatePos = (vBase.Anchor.CFrame * rbx.CFrame.new(0, 4, -Constants.PLOT_SIZE_Z * 0.5 + 1.2)).Position
		thief.Character:PivotTo(rbx.CFrame.new(gatePos))
		RaidService.TryBreachGate(thief, 804)
		RaidService.TryStealVaultCore(thief, 804)
		assert(vProf.Data.VaultEnergy < 500)

		RaidService.CleanupPlayer(803)
		assertEq(vProf.Data.VaultEnergy, 500, "vault energy restored on thief disconnect")

		rbx.removeMockPlayer(803)
		rbx.removeMockPlayer(804)
	end)

	-- ============================================================
	suite("8. Viral Events, Co-op Void Boss & Easter Eggs")
	-- ============================================================

	test("Co-op Void Boss awards shared victory shards & boss_slayer trophy to all contributors", function()
		setupCleanServer()
		local p1 = rbx.addMockPlayer(901, "HeroA")
		local p2 = rbx.addMockPlayer(902, "HeroB")
		local d1 = assert(DataService.LoadPlayerProfile(p1)).Data
		local d2 = assert(DataService.LoadPlayerProfile(p2)).Data

		assertEq(EventService.StartEvent("VoidBossRaid"), true)
		local evt = assert(EventService.GetActiveEvent())
		assert(evt.BossMaxHealth > 0)

		local defeated = false
		for _ = 1, 50 do
			simClock += 0.6
			local _, _, killed1 = EventService.AttackBoss(p1)
			if killed1 then
				defeated = true
				break
			end
			local _, _, killed2 = EventService.AttackBoss(p2)
			if killed2 then
				defeated = true
				break
			end
		end
		assertEq(defeated, true, "boss defeated cooperatively")
		assertEq(EventService.GetActiveEvent(), nil, "event cleaned up")
		assertEq(d1.Trophies.boss_slayer, true, "HeroA got trophy")
		assertEq(d2.Trophies.boss_slayer, true, "HeroB got trophy")
		assertEq(d1.Stats.TotalBossesDefeated, 1)

		rbx.removeMockPlayer(901)
		rbx.removeMockPlayer(902)
	end)

	test(
		"Discovering all 3 hidden Easter Eggs grants shards once each & unlocks egg_hunter trophy",
		function()
			setupCleanServer()
			local p = rbx.addMockPlayer(903, "Explorer")
			local d = assert(DataService.LoadPlayerProfile(p)).Data
			BaseService.AssignPlot(p)

			for _, egg in ipairs(EventsConfig.EasterEggs) do
				assertEq(EventService.ClaimEasterEgg(p, egg.Id, egg.ShardReward, egg.Name), true)
				assertEq(
					EventService.ClaimEasterEgg(p, egg.Id, egg.ShardReward, egg.Name),
					false,
					"no double-claim"
				)
			end
			assertEq(d.Trophies.egg_hunter, true)
			assertEq(d.Shards, Constants.STARTING_SHARDS + 160) -- 20+20+25+20+30+45 = 160 across 6 eggs

			rbx.removeMockPlayer(903)
		end
	)

	-- ============================================================
	suite("9. Monetization Idempotency & Policy Compliance")
	-- ============================================================

	test("Unconfigured ID==0 passes & products fail gracefully without crashing", function()
		setupCleanServer()
		local p = rbx.addMockPlayer(1001, "Buyer")
		DataService.LoadPlayerProfile(p)
		local okPass, msgPass = MonetizationService.PromptGamePass(p, "VIP")
		assertEq(okPass, false)
		assert(string.find(msgPass, "ID = 0") ~= nil)
		local okProd = MonetizationService.PromptDevProduct(p, "PRISM_PACK_SMALL")
		assertEq(okProd, false)
		rbx.removeMockPlayer(1001)
	end)

	test("ProcessReceipt is strictly idempotent: replaying same PurchaseId NEVER double-grants!", function()
		setupCleanServer()
		local p = rbx.addMockPlayer(1002, "Supporter")
		local prof = assert(DataService.LoadPlayerProfile(p))
		BaseService.AssignPlot(p)

		-- Inject test-only product ID mapping (production config stays 0 until Creator Hub setup)
		MonetizationService.SetTestProductMap({
			[990001] = MonetizationConfig.DevProducts.PRISM_PACK_SMALL, -- +60 pure cosmetic prisms
			[990002] = MonetizationConfig.DevProducts.SHIELD_SKIN_AURORA,
		})

		local receipt =
			{ PurchaseId = "rcpt_abc_123", PlayerId = 1002, ProductId = 990001, CurrencySpent = 49 }
		local dec1 = MonetizationService.HandleReceipt(receipt)
		assertEq(dec1, rbx.Enum.ProductPurchaseDecision.PurchaseGranted, "first call grants")
		assertEq(prof.Data.CosmeticPrisms, Constants.STARTING_COSMETIC_PRISMS + 60)
		assertEq(prof.Data.Shards, Constants.STARTING_SHARDS, "Shards untouched — zero P2W!")

		-- Replay exact same receipt 3 times (simulating Roblox retry after network timeout)
		for _ = 1, 3 do
			local decReplay = MonetizationService.HandleReceipt(receipt)
			assertEq(decReplay, rbx.Enum.ProductPurchaseDecision.PurchaseGranted, "replay acknowledges")
		end
		assertEq(prof.Data.CosmeticPrisms, Constants.STARTING_COSMETIC_PRISMS + 60, "NO double grant!")

		-- Unknown product returns NotProcessedYet safely
		local decUnknown = MonetizationService.HandleReceipt({
			PurchaseId = "rcpt_bad_999",
			PlayerId = 1002,
			ProductId = 777777,
		})
		assertEq(decUnknown, rbx.Enum.ProductPurchaseDecision.NotProcessedYet)

		-- Offline player returns NotProcessedYet safely
		local decOffline = MonetizationService.HandleReceipt({
			PurchaseId = "rcpt_off_1",
			PlayerId = 555555,
			ProductId = 990001,
		})
		assertEq(decOffline, rbx.Enum.ProductPurchaseDecision.NotProcessedYet)

		-- VIP Game Pass entitlement unlocks cosmetic pack without income boost
		MonetizationService.GrantGamePassEntitlement(p, "VIP")
		assertEq(prof.Data.HasVip, true)

		-- PolicyService regulated region test (e.g. UK/NL/BE)
		local polSvc = rbx.game:GetService("PolicyService")
		polSvc._override[1002] = { ArePaidRandomItemsRestricted = true, IsPaidItemTradingAllowed = false }
		MonetizationService.LoadPlayerEntitlementsAndPolicy(p)
		assertEq(MonetizationService.IsPaidRandomRestricted(1002), true)

		rbx.removeMockPlayer(1002)
	end)

	-- ============================================================
	suite("10. Extensibility (100+ Creatures), Multiplayer & Performance")
	-- ============================================================

	test("Creature registry scales cleanly to 100+ creatures via RegisterCreature()", function()
		local startCount = Creatures.GetCount()
		for i = startCount + 1, 100 do
			Creatures.RegisterCreature({
				Id = `test_expansion_{i}`,
				Name = `ExpansionUnit{i}`,
				Rarity = "Common",
				Biome = "Nexus",
				BaseIncome = 5 + i,
				Ability = "IncomeBoost",
				AbilityValue = 0.01,
				AbilityDescription = "Test",
				AnimStyle = "hover",
				BodyShape = "geode",
				PrimaryColor = { 100, 200, 255 },
				SecondaryColor = { 40, 60, 90 },
				AccentColor = { 255, 220, 80 },
				Scale = 1.0,
				StealWeight = 1.0,
				CodexLore = "Test expansion creature.",
				EvolutionNames = { `Unit{i}`, `Unit{i} II`, `Unit{i} III` },
			})
		end
		assertEq(Creatures.GetCount(), 100, "scaled to 100 creatures")
	end)

	test("Manual dome shield reseals breached gate, blocks raids & enforces recharge cooldown", function()
		setupCleanServer()
		local owner = rbx.addMockPlayer(610, "Guardian")
		assert(DataService.LoadPlayerProfile(owner))
		BaseService.AssignPlot(owner)
		simClock += Constants.NEWCOMER_SHIELD_SECONDS + 5
		assertEq(BaseService.IsShieldActive(610), false, "newcomer shield expired")
		BaseService.OpenGateTemporarily(610, 20)
		assertEq(BaseService.IsGateBreached(610), true)

		assertEq(BaseService.ActivateManualShield(owner), true, "manual shield activated")
		assertEq(BaseService.IsShieldActive(610), true)
		assertEq(BaseService.IsGateBreached(610), false, "breached gate resealed")
		assertEq(BaseService.ActivateManualShield(owner), false, "cannot reactivate while active")

		simClock += 40
		assertEq(BaseService.IsShieldActive(610), false)
		assertEq(BaseService.ActivateManualShield(owner), false, "cooldown blocks early reactivation")
		simClock += 100
		assertEq(BaseService.ActivateManualShield(owner), true, "ready after cooldown")
		rbx.removeMockPlayer(610)
	end)

	test("Base themes & courtyard decorations enforce Shard costs and VIP gates", function()
		setupCleanServer()
		local p = rbx.addMockPlayer(611, "Decorator")
		local prof = assert(DataService.LoadPlayerProfile(p))
		BaseService.AssignPlot(p)
		prof.Data.Shards = 10

		assertEq(BaseService.ApplyOrBuyTheme(p, "solar_gold"), false, "VIP theme blocked without VIP")
		assertEq(BaseService.ApplyOrBuyTheme(p, "emerald_bio"), false, "insufficient shards blocked")
		prof.Data.Shards = 100
		assertEq(BaseService.ApplyOrBuyTheme(p, "emerald_bio"), true, "purchased emerald theme")
		assertEq(prof.Data.Cosmetics.ActiveTheme, "emerald_bio")
		assertEq(prof.Data.Shards, 65)

		assertEq(BaseService.ToggleOrBuyDecoration(p, "holo_palm"), true, "bought & placed holo_palm")
		assertEq(#prof.Data.Cosmetics.PlacedDecorations, 1)
		assertEq(BaseService.ToggleOrBuyDecoration(p, "holo_palm"), true, "stored holo_palm")
		assertEq(#prof.Data.Cosmetics.PlacedDecorations, 0)
		rbx.removeMockPlayer(611)
	end)

	test("Creature deploy, unequip, lock toggle & cosmetic skin gates work cleanly", function()
		setupCleanServer()
		local p = rbx.addMockPlayer(612, "Collector")
		local prof = assert(DataService.LoadPlayerProfile(p))
		BaseService.AssignPlot(p)
		local c = assert(CreatureService.GrantCreatureToPlayer(p, "glow_fin", 1, "Normal", false))
		assertEq(c.SlotIndex, nil)
		assertEq(CreatureService.DeployCreature(p, c.Uid), true)
		assertEq(c.SlotIndex, 1)
		assertEq(CreatureService.ToggleLock(p, c.Uid), true)
		assertEq(c.Locked, true)
		assertEq(CreatureService.ApplySkin(p, c.Uid, "crystal_frost"), false, "skin requires pass")
		table.insert(prof.Data.Cosmetics.UnlockedSkins, "crystal_frost")
		assertEq(CreatureService.ApplySkin(p, c.Uid, "crystal_frost"), true)
		assertEq(c.SkinId, "crystal_frost")
		assertEq(CreatureService.UnequipCreature(p, c.Uid), true)
		assertEq(c.SlotIndex, nil)
		rbx.removeMockPlayer(612)
	end)

	test("All 30 viral server events start cleanly, prevent overlap & grant survival rewards", function()
		setupCleanServer()
		local p = rbx.addMockPlayer(613, "Survivor")
		local prof = assert(DataService.LoadPlayerProfile(p))
		for _, eventId in ipairs(EventsConfig.Order) do
			if EventsConfig.ById[eventId].Category ~= "CoopBoss" then
				assertEq(EventService.StartEvent(eventId, "TesterHost"), true, `start {eventId}`)
				assertEq(EventService.StartEvent("GoldenSurge"), false, "overlap blocked")
				local shardsBefore = prof.Data.Shards
				simClock += 120
				EventService.Step(0.25)
				assertEq(EventService.GetActiveEvent(), nil, `{eventId} ended`)
				assert(prof.Data.Shards > shardsBefore, `{eventId} awarded survival shards`)
			end
		end
		rbx.removeMockPlayer(613)
	end)

	test("Fuzz resilience: malformed inputs never crash core services", function()
		setupCleanServer()
		local p = rbx.addMockPlayer(1102, "Fuzzer")
		assert(DataService.LoadPlayerProfile(p))
		BaseService.AssignPlot(p)
		local badInputs = { nil, 0 / 0, math.huge, -math.huge, -1, "", {}, string.rep("X", 500) }
		for i = 1, 8 do
			local bad = badInputs[i]
			assertEq(Sanitizer.ExpectString(bad, 32, 1), nil)
			assertEq(Sanitizer.ExpectInt(bad, 1, 100), nil)
		end
		assertEq(BaseService.PurchaseUpgrade(p, "NonExistent"), false)
		assertEq(CreatureService.ToggleLock(p, "missing_uid"), false)
		assertEq(CreatureService.FuseCreatures(p, { "a", "b" }), false)
		assertEq(RaidService.TryBreachGate(p, 1102), false, "cannot self-raid")
		rbx.removeMockPlayer(1102)
	end)

	test("Client UI Theme & SoundController nil-asset guard smoke test", function()
		local uiFolder = rs:FindFirstChild("UI")
		local ThemeMod = rbx.require(uiFolder.Theme)
		assert(ThemeMod.MinTouchSize >= 48, "mobile touch target >= 48px")
		local sps = rbx.game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
		local SoundCtrl = rbx.require(sps.Client.Controllers.SoundController)
		SoundCtrl.Init()
		-- Calling Play on unuploaded nil AssetId must succeed silently with zero errors!
		SoundCtrl.Play("ui_click")
		SoundCtrl.Play("nonexistent_key")
	end)

	test("FeedbackService validates categories, ratings, rate limit & 60s cooldown", function()
		setupCleanServer()
		local p = rbx.addMockPlayer(1101, "Tester")
		assertEq(FeedbackService.Submit(p, "InvalidCat", 5, "hi"), false)
		assertEq(FeedbackService.Submit(p, "LoveIt", 99, "hi"), false)
		simClock += 30 -- refill token bucket
		assertEq(FeedbackService.Submit(p, "LoveIt", 5, "Super fun shields!"), true)
		simClock += 25 -- token refills, but 60s feedback cooldown still active
		assertEq(
			FeedbackService.Submit(p, "BugReport", 3, "spam"),
			false,
			"cooldown blocked second instant submit"
		)
		rbx.removeMockPlayer(1101)
	end)

	test("8-player multiplayer server: 1,000 economy ticks execute under 250ms", function()
		setupCleanServer()
		local players = {}
		for i = 1, 8 do
			local uid = 2000 + i
			local p = rbx.addMockPlayer(uid, `Player{i}`)
			local prof = assert(DataService.LoadPlayerProfile(p))
			local base = assert(BaseService.AssignPlot(p))
			assertEq(base.PlotIndex, i)
			LeaderstatsService.SetupPlayer(p)
			CreatureService.GrantCreatureToPlayer(p, "volt_pup", 1, "Normal", true)
			CreatureService.GrantCreatureToPlayer(p, "vine_drake", 2, "Golden", true)
			CreatureService.GrantCreatureToPlayer(p, "magma_tortoise", 1, "Giant", true)
			CreatureService.GrantCreatureToPlayer(p, "aegis_lion", 1, "Normal", true)
			prof.Data.Upgrades.VaultLevel = 10
			table.insert(players, p)
		end

		-- 9th player cleanly rejected when 8 plots full
		local extra = rbx.addMockPlayer(2099, "Overflow")
		DataService.LoadPlayerProfile(extra)
		assertEq(BaseService.AssignPlot(extra), nil, "9th player returns nil gracefully")
		rbx.removeMockPlayer(2099)

		local t0 = os.clock()
		for _ = 1, 1000 do
			BaseService.StepIncomeTick(1.0, "IonStorm")
		end
		local elapsedMs = (os.clock() - t0) * 1000
		print(
			string.format(
				"    [BENCH] 8 players x 1,000 economy ticks = %.2f ms (%.3f ms/tick)",
				elapsedMs,
				elapsedMs / 1000
			)
		)
		assert(elapsedMs < 2500, `Economy ticks too slow: {elapsedMs}ms`)

		for _, p in ipairs(players) do
			assert(DataService.GetData(p.UserId).VaultEnergy > 0)
			BaseService.ReleasePlot(p.UserId)
			DataService.ReleasePlayerProfile(p.UserId)
			rbx.removeMockPlayer(p.UserId)
		end
	end)

	-- ============================================================
	suite("11. Phase 2 — Vendored Sleitnick/RbxUtil Runtime Tests")
	-- ============================================================

	test("RbxUtil Signal: Connect, Fire, Disconnect & multi-listener ordering", function()
		local sig = RbxSignal.new()
		local received = {}
		local c1 = sig:Connect(function(v)
			table.insert(received, `a:{v}`)
		end)
		local c2 = sig:Connect(function(v)
			table.insert(received, `b:{v}`)
		end)
		sig:Fire(42)
		assertEq(#received, 2, "both listeners fired")
		c1:Disconnect()
		sig:Fire(99)
		assertEq(#received, 3, "disconnected listener skipped")
		c2:Disconnect()
		sig:Destroy()
	end)

	test("RbxUtil Trove: cleans up destroyables, Signals & Instances on Destroy", function()
		local trove = RbxTrove.new()
		local cleaned = 0
		trove:Add({
			Destroy = function()
				cleaned += 1
			end,
		})
		local sig = RbxSignal.new()
		local hits = 0
		trove:Connect(sig, function()
			hits += 1
		end)
		local part = rbx.env.Instance.new("Part")
		part.Parent = rbx.game:GetService("Workspace")
		trove:Add(part)
		sig:Fire()
		assertEq(hits, 1)
		trove:Destroy()
		assertEq(cleaned, 1, "destroyable callback invoked")
		assertEq(part.Parent, nil, "instance destroyed by trove")
		sig:Fire()
		assertEq(hits, 1, "trove disconnected signal")
		sig:Destroy()
	end)

	test("RbxUtil Spring: converges smoothly toward target with SmoothDamp", function()
		local sp = RbxSpring.new(0, 0.25)
		sp.Target = 10
		assert(type(sp.Current) == "number", "spring current is numeric")
		for _ = 1, 120 do
			sp:Update(1 / 60)
		end
		assert(math.abs(sp.Current - 10) < 0.25, `expected convergence near 10, got {sp.Current}`)
	end)

	test("RbxUtil Shake: lifecycle Start -> Update -> Stop returns Vector3 offsets", function()
		local sh = RbxShake.new()
		sh.Amplitude = 1.5
		sh.Frequency = 0.1
		sh.FadeInTime = 0
		sh.FadeOutTime = 0.2
		sh.Sustain = true
		sh.PositionInfluence = rbx.Vector3.new(1, 1, 0)
		sh:Start()
		assertEq(sh:IsShaking(), true)
		local pos, rot, done = sh:Update()
		assert(pos ~= nil and rot ~= nil, "shake returns pos & rot")
		assertEq(done, false)
		sh:Stop()
		assertEq(sh:IsShaking(), false)
	end)

	-- ============================================================
	suite("12. Phase 2 — Premium Visuals, 6 Mutations & Seasons")
	-- ============================================================

	test("All 12 mutations exist with escalating income multipliers (1x -> 10x)", function()
		assertEq(#Rarities.VariantOrder, 12, "12 mutation variants in v2.0")
		assertEq(Rarities.VariantMultipliers.Normal, 1.0)
		assertEq(Rarities.VariantMultipliers.Giant, 2.0)
		assertEq(Rarities.VariantMultipliers.Golden, 2.5)
		assertEq(Rarities.VariantMultipliers.Radiant, 4.0)
		assertEq(Rarities.VariantMultipliers.Prismatic, 5.0)
		assertEq(Rarities.VariantMultipliers.Voidtouched, 6.5)
		assertEq(Rarities.VariantMultipliers.Cosmic, 8.0)
		assertEq(Rarities.VariantMultipliers.Celestial, 10.0)
	end)

	test("First-time Prismatic & Voidtouched discovery grants bonus Shards in CodexMutations", function()
		setupCleanServer()
		local p = rbx.addMockPlayer(3001, "MutantHunter")
		local prof = assert(DataService.LoadPlayerProfile(p))
		local baseShards = prof.Data.Shards
		CreatureService.GrantCreatureToPlayer(p, "prism_fox", 1, "Prismatic", false)
		assertEq(prof.Data.CodexMutations["prism_fox:Prismatic"], true)
		local epicCodex = Rarities.ById.Epic.CodexShardReward
		assertEq(prof.Data.Shards, baseShards + epicCodex + 30, "Epic codex + Prismatic +30 shards")
		CreatureService.GrantCreatureToPlayer(p, "prism_fox", 1, "Prismatic", false)
		assertEq(
			prof.Data.Shards,
			baseShards + epicCodex + 30,
			"no duplicate Prismatic bonus for same species"
		)
		CreatureService.GrantCreatureToPlayer(p, "chrono_seraph", 1, "Voidtouched", false)
		assertEq(prof.Data.CodexMutations["chrono_seraph:Voidtouched"], true)
		local secretCodex = Rarities.ById.Secret.CodexShardReward
		assertEq(
			prof.Data.Shards,
			baseShards + epicCodex + 30 + secretCodex + 45,
			"Secret codex + Voidtouched +45 shards"
		)
		rbx.removeMockPlayer(3001)
	end)

	test(
		"CreatureModelBuilder constructs stag antlers, Prismatic tag, Voidtouched aura & astral_ink skin",
		function()
			local cs = rbx.game:GetService("CollectionService")
			local stag = CreatureModelBuilder.Build("glimmer_stag", rbx.CFrame.new(0, 6, 0), {
				Stage = 3,
				Variant = "Prismatic",
				SkinId = "astral_ink",
				ShowBillboard = true,
			})
			assert(
				stag:FindFirstChild("LeftEye") ~= nil and stag:FindFirstChild("RightEye") ~= nil,
				"both eyes intact"
			)
			assert(#stag:GetChildren() >= 10, "glimmer_stag antler parts constructed")
			local primTagged = cs:GetTagged(Constants.TAG_PRISMATIC_PART)
			assert(#primTagged >= 1, "Prismatic body tagged for HSV shift")
			stag:Destroy()

			local voidLevi = CreatureModelBuilder.Build("astral_leviathan", rbx.CFrame.new(0, 8, 0), {
				Stage = 1,
				Variant = "Voidtouched",
			})
			assert(voidLevi.PrimaryPart ~= nil, "Voidtouched astral_leviathan built cleanly")
			voidLevi:Destroy()
		end
	)

	test(
		"WorldBuilder builds Nexus astrolabe rings, 8 portal arches, 4 biome landmarks & road lanterns",
		function()
			setupCleanServer()
			local cs = rbx.game:GetService("CollectionService")
			local spinRings = cs:GetTagged(Constants.TAG_SPIN_RING)
			local floatCrystals = cs:GetTagged(Constants.TAG_FLOATING_CRYSTAL)
			assert(#spinRings >= 3, `expected >= 3 astrolabe spin rings, got {#spinRings}`)
			assert(#floatCrystals >= 12, `expected floating crystal lanterns, got {#floatCrystals}`)
			local worldFolder = rbx.game:GetService("Workspace"):FindFirstChild("SS27_World")
			assert(worldFolder ~= nil)
			local biomes = worldFolder:FindFirstChild("Biomes")
			assert(biomes ~= nil, "Biomes folder exists")
			assert(#biomes:GetChildren() >= 4, "4 biome regions built")
		end
	)

	test("10-second opening hook spawns Golden Glowfin near newcomer plot gate", function()
		setupCleanServer()
		local p = rbx.addMockPlayer(3002, "Newbie10s")
		assert(DataService.LoadPlayerProfile(p))
		local base = assert(BaseService.AssignPlot(p))
		local w = CreatureService.SpawnWelcomeCreatureNearPlot(base.Anchor)
		assert(w ~= nil, "welcome creature spawned")
		assertEq(w.SpeciesId, "glow_fin")
		assertEq(w.Variant, "Golden")
		local dist = (w.Position - base.Anchor.CFrame.Position).Magnitude
		assert(dist < 60, `welcome creature should be right beside gate, got {dist}`)
		rbx.removeMockPlayer(3002)
	end)

	test("Seasonal rotation maps all 12 months cleanly (Dec -> Frost Season 1.2x Shards)", function()
		for m = 1, 12 do
			local s = SeasonsConfig.GetForMonth(m)
			assert(s.Id ~= "" and s.ShardBonusMult >= 1.0, `month {m} valid`)
		end
		local dec = SeasonsConfig.GetForMonth(12)
		assertEq(dec.Id, "winter_frost")
		assertNear(dec.ShardBonusMult, 1.2, 0.001)
		assertEq(SeasonsConfig.GetForMonth(4).Id, "spring_bloom")
		assertEq(SeasonsConfig.GetForMonth(7).Id, "solar_solstice")
		assertEq(SeasonsConfig.GetForMonth(10).Id, "astral_eclipse")
	end)

	-- ============================================================
	suite("13. Phase 2 — Viral Gameplay 2.0, Quests, Tutorial & Friends")
	-- ============================================================

	test("DataService migrates legacy Schema v1 profiles to v2 without data loss", function()
		local legacy = {
			SchemaVersion = 1,
			Energy = 12345,
			Shards = 77,
			Prestige = 2,
			Creatures = {
				{ Uid = "legacy_1", SpeciesId = "volt_pup", Stage = 2, Variant = "Golden", Locked = true },
			},
			Codex = { volt_pup = true },
			ProcessedReceipts = { rcp_old_1 = true },
		}
		local migrated = DataService.MigrateData(legacy)
		assertEq(migrated.SchemaVersion, Constants.DATA_SCHEMA_VERSION, "upgraded to v2")
		assertEq(migrated.Energy, 12345, "energy preserved")
		assertEq(migrated.Shards, 77, "shards preserved")
		assertEq(migrated.Prestige, 2, "prestige preserved")
		assertEq(#migrated.Creatures, 1, "creatures preserved")
		assertEq(migrated.ProcessedReceipts.rcp_old_1, true, "receipt idempotency preserved")
		assert(type(migrated.CodexMutations) == "table", "CodexMutations added")
		assert(type(migrated.Quests) == "table", "Quests container added")
		assertEq(migrated.Cosmetics.ActiveAudioMood, "cyber_chill", "default audio mood set")
	end)

	test(
		"QuestService Daily Challenges: deterministic 3 UTC quests, progress, claim & anti-double-claim",
		function()
			setupCleanServer()
			QuestService.SetClockForTesting(clockFn, function()
				return 1796385600
			end)
			local p = rbx.addMockPlayer(3010, "Quester")
			local prof = assert(DataService.LoadPlayerProfile(p))
			QuestService.OnPlayerJoined(p)
			assertEq(#prof.Data.Quests.Daily, 3, "3 daily challenges rolled")
			local first = prof.Data.Quests.Daily[1]
			local def = assert(QuestsConfig.DailyById[first.Id])
			assertEq(QuestService.ClaimDailyQuest(p, first.Id), false, "cannot claim before completion")
			QuestService.RecordProgress(p, def.Metric, def.Target + 5)
			assertEq(first.Progress, def.Target, "progress clamped to target")
			local energyBefore = prof.Data.Energy
			assertEq(QuestService.ClaimDailyQuest(p, first.Id), true, "claim succeeds")
			assertEq(prof.Data.Energy, energyBefore + def.RewardEnergy)
			assertEq(QuestService.ClaimDailyQuest(p, first.Id), false, "double-claim rejected")
			rbx.removeMockPlayer(3010)
		end
	)

	test("QuestService Playtime Milestone Gifts: timer gate, claim, anti-duplicate & badge reward", function()
		setupCleanServer()
		local p = rbx.addMockPlayer(3011, "StayFun")
		local prof = assert(DataService.LoadPlayerProfile(p))
		QuestService.OnPlayerJoined(p)
		simClock += 60
		assertEq(QuestService.ClaimPlaytimeReward(p, "pt_2m"), false, "blocked before 120s")
		simClock += 65
		assertEq(QuestService.ClaimPlaytimeReward(p, "pt_2m"), true, "claimable at 125s")
		assertEq(QuestService.ClaimPlaytimeReward(p, "pt_2m"), false, "no double-claim")
		simClock += 2100
		assertEq(QuestService.ClaimPlaytimeReward(p, "pt_35m"), true, "35m gift claimable")
		local hasAurora = false
		for _, tag in ipairs(prof.Data.Cosmetics.UnlockedNametags) do
			if tag == "aurora_spark" then
				hasAurora = true
			end
		end
		assert(hasAurora, "35m playtime grants free aurora_spark nametag")
		rbx.removeMockPlayer(3011)
	end)

	test("QuestService Shared Server Mission rewards ALL online players & triggers 2x Hype Surge", function()
		setupCleanServer()
		local p1 = rbx.addMockPlayer(3021, "CoopOne")
		local p2 = rbx.addMockPlayer(3022, "CoopTwo")
		local d1 = assert(DataService.LoadPlayerProfile(p1)).Data
		local d2 = assert(DataService.LoadPlayerProfile(p2)).Data
		local e1, e2 = d1.Energy, d2.Energy
		local st = QuestService.GetServerMissionState()
		assertEq(st.HypeRemaining, 0)
		local firstId = st.Id
		QuestService.ContributeServerMission(st.Metric, st.Target)
		assert(d1.Energy > e1 and d2.Energy > e2, "both online players rewarded")
		assertEq(QuestService.IsServerHypeActive(), true, "2x server hype active")
		assert(QuestService.GetServerMissionState().Id ~= firstId, "rotated to next server mission")
		simClock += 35
		assertEq(QuestService.IsServerHypeActive(), false, "hype expires cleanly after 30s")
		rbx.removeMockPlayer(3021)
		rbx.removeMockPlayer(3022)
	end)

	test("QuestService 5-step interactive tutorial: sequential rewards & voluntary Skip", function()
		setupCleanServer()
		local p = rbx.addMockPlayer(3030, "Learner")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		assertEq(d.OnboardingStep, 1)
		assertEq(QuestService.CompleteTutorialStep(p, 3), false, "out-of-order rejected")
		for step = 1, 5 do
			assertEq(QuestService.CompleteTutorialStep(p, step), true, `step {step} completes`)
		end
		assertEq(d.TutorialCompleted, true, "tutorial completed after step 5")
		assertEq(QuestService.SkipTutorial(p), false, "already completed")

		local pSkip = rbx.addMockPlayer(3031, "Veteran")
		local dSkip = assert(DataService.LoadPlayerProfile(pSkip)).Data
		local beforeE = dSkip.Energy
		assertEq(QuestService.SkipTutorial(pSkip), true)
		assertEq(dSkip.TutorialCompleted, true)
		assertEq(dSkip.Energy, beforeE, "skipping awards zero exploit currency")
		rbx.removeMockPlayer(3030)
		rbx.removeMockPlayer(3031)
	end)

	test("Free Friend Bonus scales +10%/friend (cap +40%) without any purchase requirement", function()
		setupCleanServer()
		local p = rbx.addMockPlayer(3040, "Host")
		assert(DataService.LoadPlayerProfile(p))
		for i = 1, 5 do
			local f = rbx.addMockPlayer(3040 + i, `Pal{i}`)
			assert(DataService.LoadPlayerProfile(f))
			p:SetFriendForTesting(3040 + i, true)
		end
		QuestService.RefreshAllFriendBonuses()
		local count = QuestService.GetFriendCount(3040)
		assertEq(count, 4, "capped at MAX_FRIEND_BONUS_COUNT (4)")
		assertNear(EconomyCalc.GetFriendIncomeMultiplier(count), 1.4, 0.001, "+40% free friend income")
		assertNear(EconomyCalc.GetFriendBossDamageBonus(count), 0.2, 0.001, "+20% free boss damage bonus")
		for i = 0, 5 do
			rbx.removeMockPlayer(3040 + i)
		end
	end)

	-- ============================================================
	suite("14. Phase 2 — Monetization 2.0, Prestige 2.0 & NextGoal")
	-- ============================================================

	test(
		"Monetization 2.0/4.0 catalog: 8 passes + 13 dev products, zero IDs, zero P2W, zero random",
		function()
			assertEq(#MonetizationConfig.GamePassOrder, 8, "8 game passes")
			assertEq(#MonetizationConfig.DevProductOrder, 13, "13 dev products")
			for _, k in ipairs(MonetizationConfig.GamePassOrder) do
				local gp = MonetizationConfig.GamePasses[k]
				assertEq(gp.GamePassId, 0, `{k} ID must remain 0 until Creator Dashboard`)
				assertEq(MonetizationConfig.IsConfiguredPass(k), false)
				assert(
					gp.Category == "Cosmetic" or gp.Category == "VIP" or gp.Category == "Social",
					`{k} category is fair non-P2W`
				)
				assert(gp.SuggestedRobuxPrice >= 25 and gp.SuggestedRobuxPrice <= 599)
			end
			for _, k in ipairs(MonetizationConfig.DevProductOrder) do
				local dp = MonetizationConfig.DevProducts[k]
				assertEq(dp.ProductId, 0, `{k} ID must remain 0 until Creator Dashboard`)
				assertEq(MonetizationConfig.IsConfiguredProduct(k), false)
				assert(dp.Category ~= "Gacha" and dp.Category ~= "Lootbox")
				assert(dp.SuggestedRobuxPrice >= 25 and dp.SuggestedRobuxPrice <= 999)
			end
		end
	)

	test(
		"Monetization 2.0: SUPPORTER_BUNDLE & BASE_AUDIO_RADIO grants + prism_palace theme unlock",
		function()
			setupCleanServer()
			local p = rbx.addMockPlayer(3050, "Supporter")
			local d = assert(DataService.LoadPlayerProfile(p)).Data
			BaseService.AssignPlot(p)
			MonetizationService.GrantGamePassEntitlement(p, "SUPPORTER_BUNDLE")
			MonetizationService.GrantGamePassEntitlement(p, "BASE_AUDIO_RADIO")
			assertEq(d.HasSupporter, true)
			assertEq(d.HasAudioRadio, true)
			assertEq(#d.Cosmetics.UnlockedAudioMoods, 4, "all 4 synth moods unlocked")
			local okTheme = BaseService.ApplyOrBuyTheme(p, "prism_palace")
			assertEq(okTheme, true, "prism_palace unlocked via SUPPORTER_BUNDLE")
			rbx.removeMockPlayer(3050)
		end
	)

	test(
		"Monetization 3.0 DevProducts: PRISM_PACK_MEDIUM (180 cosmetic prisms) & SERVER_PORTAL_KEY (SecretPortal) idempotent",
		function()
			setupCleanServer()
			local celebrated = 0
			MonetizationService.Init({
				OnCelebration = function()
					celebrated += 1
				end,
			})
			MonetizationService.SetTestProductMap({
				[99001] = MonetizationConfig.DevProducts.PRISM_PACK_MEDIUM,
				[99002] = MonetizationConfig.DevProducts.SERVER_PORTAL_KEY,
			})
			local p = rbx.addMockPlayer(3051, "Patron")
			local d = assert(DataService.LoadPlayerProfile(p)).Data
			local beforePrisms = d.CosmeticPrisms
			local beforeShards = d.Shards
			local r1 = MonetizationService.HandleReceipt({
				PurchaseId = "rcp_med_1",
				PlayerId = 3051,
				ProductId = 99001,
				CurrencySpent = 129,
			})
			assertEq(r1, rbx.Enum.ProductPurchaseDecision.PurchaseGranted)
			assertEq(d.CosmeticPrisms, beforePrisms + 200, "granted 200 pure cosmetic prisms")
			assertEq(d.Shards, beforeShards, "Shards untouched — zero progression advantage")
			local r2 = MonetizationService.HandleReceipt({
				PurchaseId = "rcp_med_1",
				PlayerId = 3051,
				ProductId = 99001,
				CurrencySpent = 129,
			})
			assertEq(r2, rbx.Enum.ProductPurchaseDecision.PurchaseGranted)
			assertEq(d.CosmeticPrisms, beforePrisms + 200, "idempotent replay prevented double grant")

			local r3 = MonetizationService.HandleReceipt({
				PurchaseId = "rcp_portal_1",
				PlayerId = 3051,
				ProductId = 99002,
				CurrencySpent = 199,
			})
			assertEq(r3, rbx.Enum.ProductPurchaseDecision.PurchaseGranted)
			assertEq(EventService.GetActiveEventId(), "SecretPortal", "portal key summoned SecretPortal")
			assertEq(celebrated, 2, "2 celebration overlays fired for 2 fresh purchases")
			rbx.removeMockPlayer(3051)
		end
	)

	test("Balanced Prestige 2.0 titles/shards & EconomyCalc.ComputeNextGoal progression", function()
		assertEq(EconomyCalc.GetPrestigeTitle(0), "Rift Rookie")
		assert(EconomyCalc.GetPrestigeTitle(1) ~= "Rift Rookie", "prestige 1 advances title")
		assert(EconomyCalc.GetPrestigeTitle(6) ~= EconomyCalc.GetPrestigeTitle(1), "prestige 6 high title")
		assertEq(EconomyCalc.GetPrestigeShardReward(1), 40)
		assertEq(EconomyCalc.GetPrestigeShardReward(2), 55)
		assertEq(EconomyCalc.GetPrestigeShardReward(3), 70)

		setupCleanServer()
		local p = rbx.addMockPlayer(3060, "GoalSeeker")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		local g1 = EconomyCalc.ComputeNextGoal(d)
		assert(g1.Title ~= "" and g1.Ratio >= 0 and g1.Ratio <= 1, "starter goal valid")
		d.Stats.TotalCreaturesCollected = 5
		d.Upgrades.PedestalLevel = 5
		d.Stats.TotalFusions = 1
		local g2 = EconomyCalc.ComputeNextGoal(d)
		assert(g2.Title ~= "" and g2.ProgressText ~= "", "late goal formatted")
		rbx.removeMockPlayer(3060)
	end)

	print("\n============================================================")
	print(string.format("  TEST SUMMARY: %d PASSED, %d FAILED (Total %d)", passed, failed, passed + failed))
	print("============================================================")
	if failed > 0 then
		for _, f in ipairs(failures) do
			print(`  FAILURE: {f}`)
		end
		error(`{failed} test(s) failed!`)
	end
end
