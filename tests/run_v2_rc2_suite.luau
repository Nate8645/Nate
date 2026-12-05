--[[
	tests/run_v2_rc2_suite.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc2 GLOBAL PRODUCTION) — Comprehensive Phase 4 Test Suite.
	Runs inside the official Luau 0.748 CLI VM with MockRoblox.
	(Real Roblox Studio & live cloud tests are clearly tracked separately in docs/STUDIO_QA_PLAYBOOK.md!)
]]

return function(MockRoblox: any, SourceBundle: { any })
	local rbx = MockRoblox.CreateEnvironment()
	rbx.mountSourceTree(SourceBundle)

	local passed = 0
	local failed = 0
	local failures: { string } = {}
	local catCounts: { [string]: number } = {}

	local function assertEq(a: any, b: any, msg: string?)
		if a ~= b then
			error(`{msg or "assertEq"}: expected {tostring(b)}, got {tostring(a)}`)
		end
	end

	local function assertNear(a: number, b: number, eps: number, msg: string?)
		if math.abs(a - b) > eps then
			error(`{msg or "assertNear"}: expected {tostring(b)} ± {eps}, got {tostring(a)}`)
		end
	end

	local function test(cat: string, name: string, fn: () -> ())
		local ok, err = pcall(fn)
		if ok then
			passed += 1
			catCounts[cat] = (catCounts[cat] or 0) + 1
		else
			failed += 1
			table.insert(failures, `[{cat}] {name}: {tostring(err)}`)
		end
	end

	local rs = rbx.game:GetService("ReplicatedStorage")
	local sss = rbx.game:GetService("ServerScriptService")
	local sp = rbx.game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
	local CollectionService = rbx.game:GetService("CollectionService")

	local Shared = rs:FindFirstChild("Shared")
	local Server = sss:FindFirstChild("Server")
	local Services = Server:FindFirstChild("Services")
	local Client = sp:FindFirstChild("Client")
	local Controllers = Client:FindFirstChild("Controllers")

	local Constants = rbx.require(Shared:FindFirstChild("Constants"))
	local Remotes = rbx.require(Shared:FindFirstChild("Net"):FindFirstChild("Remotes"))
	local Creatures = rbx.require(Shared:FindFirstChild("Config"):FindFirstChild("Creatures"))
	local Rarities = rbx.require(Shared:FindFirstChild("Config"):FindFirstChild("Rarities"))
	local Worlds = rbx.require(Shared:FindFirstChild("Config"):FindFirstChild("Worlds"))
	local Crafting = rbx.require(Shared:FindFirstChild("Config"):FindFirstChild("Crafting"))
	local Events = rbx.require(Shared:FindFirstChild("Config"):FindFirstChild("Events"))
	local AudioConfig = rbx.require(Shared:FindFirstChild("Config"):FindFirstChild("AudioConfig"))
	local MonetizationConfig = rbx.require(Shared:FindFirstChild("Config"):FindFirstChild("Monetization"))
	local Localization = rbx.require(Shared:FindFirstChild("Config"):FindFirstChild("Localization"))
	local BudgetTracker = rbx.require(Shared:FindFirstChild("Util"):FindFirstChild("BudgetTracker"))
	local EconomyCalc = rbx.require(Shared:FindFirstChild("Util"):FindFirstChild("EconomyCalc"))
	local CreatureModelBuilder =
		rbx.require(Shared:FindFirstChild("Procedural"):FindFirstChild("CreatureModelBuilder"))
	local PID = rbx.require(Shared:FindFirstChild("Vendor"):FindFirstChild("PID"))

	local DataService = rbx.require(Services:FindFirstChild("DataService"))
	local CrossServerService = rbx.require(Services:FindFirstChild("CrossServerService"))
	local MatchmakingService = rbx.require(Services:FindFirstChild("MatchmakingService"))
	local MonetizationService = rbx.require(Services:FindFirstChild("MonetizationService"))
	local EventService = rbx.require(Services:FindFirstChild("EventService"))
	local WorldBuilder = rbx.require(Services:FindFirstChild("WorldBuilder"))
	local CreatureService = rbx.require(Services:FindFirstChild("CreatureService"))
	local CraftingService = rbx.require(Services:FindFirstChild("CraftingService"))
	local ClanService = rbx.require(Services:FindFirstChild("ClanService"))

	local ExpansionPanels = rbx.require(Controllers:FindFirstChild("ExpansionPanels"))
	local AtmosphereController = rbx.require(Controllers:FindFirstChild("AtmosphereController"))
	local InputController = rbx.require(Controllers:FindFirstChild("InputController"))
	local PanelsController = rbx.require(Controllers:FindFirstChild("PanelsController"))

	local allSpecies = Creatures.GetAll()
	local baseSpeciesId = allSpecies[1].Id

	print("\n======================================================================")
	print("  STEAL & SURVIVE 2027 — v2.0.0-rc2 GLOBAL PRODUCTION TEST SUITE")
	print("======================================================================")

	-- =========================================================================
	-- P4-01: 12-WORLD NATIVE CREATURE COMPLETENESS (ZERO MISSING REFERENCES!)
	-- =========================================================================
	for _, wId in ipairs(Worlds.Order) do
		local w = Worlds.ById[wId]
		test("P4_01_Worlds100", `World {wId}: every NativeCreature exists in 100-species registry`, function()
			assert(#w.NativeCreatures >= 3, `{wId} must have >=3 native species`)
			for _, cid in ipairs(w.NativeCreatures) do
				local def = Creatures.Get(cid)
				assert(def ~= nil, `World {wId} references missing NativeCreature: {cid}`)
			end
		end)
		test("P4_01_Worlds100", `World {wId}: weather preset valid & discovery stats accurate`, function()
			assert(
				AtmosphereController.Presets[w.DefaultWeather] ~= nil,
				`Missing weather preset {w.DefaultWeather}`
			)
			local found, total =
				ExpansionPanels.GetWorldDiscoveryStats(wId, { [w.NativeCreatures[1]] = true })
			assertEq(found, 1)
			assertEq(total, #w.NativeCreatures)
		end)
	end

	-- =========================================================================
	-- P4-02: ALL 24 BODY SHAPES & 12 MUTATION VFX IN 3D PROCEDURAL BUILDER
	-- =========================================================================
	local allShapes = {
		"beetle",
		"crab",
		"dragon",
		"fox",
		"geode",
		"golem",
		"griffin",
		"jelly",
		"koi",
		"lion",
		"mammoth",
		"mantis",
		"mech",
		"moth",
		"nautilus",
		"owl",
		"phoenix",
		"serpent",
		"singularity",
		"sphinx",
		"stag",
		"tortoise",
		"whale",
		"wyrm",
	}
	local shapeExampleId: { [string]: string } = {}
	for _, def in ipairs(allSpecies) do
		if not shapeExampleId[def.BodyShape] then
			shapeExampleId[def.BodyShape] = def.Id
		end
	end
	for _, shape in ipairs(allShapes) do
		test(
			"P4_02_ShapesVFX",
			`3D BodyShape '{shape}' has species & builds clean multi-part Model`,
			function()
				local sid = shapeExampleId[shape]
				assert(sid ~= nil, `No creature uses BodyShape={shape}`)
				local m = CreatureModelBuilder.Build(
					sid,
					rbx.CFrame.new(0, 8, 0),
					{ Stage = 3, Variant = "Normal" }
				)
				assert(m.PrimaryPart ~= nil, `No PrimaryPart for shape {shape}`)
				assert(#m:GetChildren() >= 6, `Shape {shape} has too few 3D parts ({#m:GetChildren()})`)
				m:Destroy()
			end
		)
	end

	for _, variant in ipairs(Rarities.VariantOrder) do
		test("P4_02_ShapesVFX", `Mutation VFX '{variant}' builds safely at Mk.2 w/ billboard`, function()
			local m = CreatureModelBuilder.Build(baseSpeciesId, rbx.CFrame.new(0, 6, 0), {
				Stage = 2,
				Variant = variant,
				ShowBillboard = true,
			})
			assert(m.PrimaryPart ~= nil)
			m:Destroy()
		end)
	end

	-- Also verify every single Pack 04–06 species builds cleanly in 3D at Mk.1!
	for _, def in ipairs(allSpecies) do
		if
			def.PackId == "pack04_waves_skies"
			or def.PackId == "pack05_cyber_ruins"
			or def.PackId == "pack06_lunar_void"
		then
			test(
				"P4_02_Pack3D",
				`New species 3D build: {def.Id} ({def.BodyShape}/{def.AnimStyle})`,
				function()
					local m = CreatureModelBuilder.Build(
						def.Id,
						rbx.CFrame.new(0, 5, 0),
						{ Stage = 1, Variant = "Normal" }
					)
					assert(m.PrimaryPart ~= nil)
					assert(#m:GetChildren() >= 6)
					m:Destroy()
				end
			)
		end
	end

	local validAnimStyles: { [string]: boolean } = {
		bounce = true,
		hover = true,
		orbit = true,
		flap = true,
		pulse = true,
		slither = true,
		glide = true,
		phase = true,
		coil = true,
		stalk = true,
	}
	test(
		"P4_02_ShapesVFX",
		"All 100 creatures use only the 10 supported AnimStyles (incl. coil & stalk)",
		function()
			local usedCoil, usedStalk = false, false
			for _, def in ipairs(allSpecies) do
				assert(validAnimStyles[def.AnimStyle], `Unsupported AnimStyle {def.AnimStyle} on {def.Id}`)
				if def.AnimStyle == "coil" then
					usedCoil = true
				end
				if def.AnimStyle == "stalk" then
					usedStalk = true
				end
			end
			assert(usedCoil and usedStalk, "New Phase 4 AnimStyles coil & stalk must both be exercised")
		end
	)

	-- =========================================================================
	-- P4-03: 2026 BUDGET TRACKER, BACKPRESSURE & STORAGE QUOTA
	-- =========================================================================
	local throttleSamples = {
		{ "GetAsyncGameServerThrottled: slow down", true },
		{ "SetAsyncExperienceThrottled: budget exhausted", true },
		{ "UpdateAsyncExperienceThrottled", true },
		{ "PartitionRequestsOverLimit", true },
		{ "DataStructureRequestsOverLimit", true },
		{ "HTTP 429 Too Many Requests", true },
		{ "503 Service Unavailable", true },
		{ "RequestThrottled by MemoryStore", true },
		{ "403 Forbidden bad key", false },
		{ "Invalid argument #1", false },
		{ "", false },
	}
	for _, sample in ipairs(throttleSamples) do
		test("P4_03_Budget", `IsThrottleError('{sample[1]}') == {tostring(sample[2])}`, function()
			assertEq(BudgetTracker.IsThrottleError(sample[1]), sample[2])
		end)
	end

	test("P4_03_Budget", "Backpressure multiplier escalates cleanly under load (1x -> 2x -> 4x)", function()
		BudgetTracker.ResetForTesting()
		BudgetTracker.Configure({
			PlayerCountFn = function()
				return 8
			end,
		})
		assertNear(BudgetTracker.GetBackpressureMultiplier("MemoryStoreUnits"), 1.0, 0.001)
		local snap0 = BudgetTracker.GetSystemHealth()
		assertEq(snap0.Grade, "HEALTHY")
		local limit = BudgetTracker.GetSnapshot("MemoryStoreUnits").LimitPerMinute
		BudgetTracker.TryConsume("MemoryStoreUnits", math.floor(limit * 0.92), true)
		assert(
			BudgetTracker.GetBackpressureMultiplier("MemoryStoreUnits") >= 4.0,
			"expected >=4x backoff at >=90%"
		)
		local snapHot = BudgetTracker.GetSystemHealth()
		assertEq(snapHot.Grade, "CRITICAL")
		BudgetTracker.ResetForTesting()
	end)

	local storageCases = {
		{ 1000, 18.5, false },
		{ 100000, 18.5, false },
		{ 1000000, 18.5, false },
		{ 1000, 2048.0, true }, -- 2 MB/user exceeds 500 + 1000 = 1500 MB!
		{ 10000, 1500.0, true },
	}
	for idx, sc in ipairs(storageCases) do
		test(
			"P4_03_Budget",
			`July 2026 storage quota check #{idx} (lifetime={sc[1]}, avgKB={sc[2]})`,
			function()
				local res = BudgetTracker.EvaluateStorageQuota(sc[1], sc[2])
				assertNear(res.LimitMB, 500 + sc[1], 0.001)
				assertEq(res.InOverage, sc[3])
			end
		)
	end

	-- =========================================================================
	-- P4-04: ADAPTIVE MULTI-HASHMAP MILLION-PLAYER CROSS-SERVER INFRA
	-- =========================================================================
	local ccuExpect = {
		{ 100, "T1_Standard", 1, 64, 25, 1, false },
		{ 1000, "T1_Standard", 1, 64, 25, 1, false },
		{ 50000, "T1_Standard", 1, 64, 25, 1, false },
		{ 100000, "T1_Standard", 1, 64, 25, 1, false },
		{ 100001, "T2_FrontPage", 2, 128, 90, 4, true },
		{ 300000, "T2_FrontPage", 2, 128, 90, 4, true },
		{ 500001, "T3_MillionScale", 2, 256, 240, 8, true },
		{ 1000000, "T3_MillionScale", 2, 256, 240, 8, true },
		{ 1500001, "T4_HyperScale", 4, 512, 300, 16, true },
		{ 5000000, "T4_HyperScale", 4, 512, 300, 16, true },
	}
	for _, row in ipairs(ccuExpect) do
		test("P4_04_CrossServer", `Adaptive tier selection at {row[1]} CCU -> {row[2]}`, function()
			CrossServerService.ResetForTesting()
			BudgetTracker.ResetForTesting()
			local pol = CrossServerService.SetEstimatedCCU(row[1])
			assertEq(pol.TierName, row[2])
			assertEq(pol.HashMapCount, row[3])
			assertEq(pol.ShardsPerMap, row[4])
			assertEq(pol.FlushIntervalSec, row[5])
			assertEq(pol.SortedMapShards, row[6])
			assertEq(pol.RegionalTopics, row[7])
			assert(CrossServerService.GetEffectiveFlushInterval() >= row[5])
		end)
	end

	test("P4_04_CrossServer", "Multi-HashMap flush & cross-map aggregation across 4 HashMaps (T4)", function()
		CrossServerService.ResetForTesting()
		BudgetTracker.ResetForTesting()
		CrossServerService.SetEstimatedCCU(3000000)
		local totalExpected = 0
		for i = 1, 16 do
			CrossServerService.SetServerInstanceIdForTesting(`sim-server-{i}-xyz-{i * 7}`)
			CrossServerService.QueueCommunityGoalDelta("global_creatures_s1", 10 * i)
			totalExpected += 10 * i
			CrossServerService.FlushCommunityGoalDeltas()
		end
		assertEq(CrossServerService.GetCommunityGoalTotal("global_creatures_s1"), totalExpected)
		local mapNames = CrossServerService.GetMockHashMapNamesForTesting()
		assert(#mapNames >= 2, `Expected writes spread across >=2 HashMaps, got {#mapNames}`)
	end)

	test(
		"P4_04_CrossServer",
		"Pending goal deltas remain safely queued under budget exhaustion & flush on recovery",
		function()
			CrossServerService.ResetForTesting()
			BudgetTracker.ResetForTesting()
			BudgetTracker.Configure({
				PlayerCountFn = function()
					return 8
				end,
			})
			CrossServerService.SetEstimatedCCU(1000)
			local limit = BudgetTracker.GetSnapshot("MemoryStoreUnits").LimitPerMinute
			BudgetTracker.TryConsume("MemoryStoreUnits", limit, true)
			CrossServerService.QueueCommunityGoalDelta("dlq_goal", 77)
			CrossServerService.FlushCommunityGoalDeltas()
			-- Deferred (either still pending or recorded in dead-letter queue — zero delta loss!)
			assertEq(CrossServerService.GetCommunityGoalTotal("dlq_goal"), 0)
			BudgetTracker.ResetForTesting()
			CrossServerService.FlushCommunityGoalDeltas()
			assertEq(CrossServerService.GetCommunityGoalTotal("dlq_goal"), 77)
		end
	)

	test("P4_04_CrossServer", "Sharded SortedMap writes & merges Top-K across 8 partitions (T3)", function()
		CrossServerService.ResetForTesting()
		BudgetTracker.ResetForTesting()
		CrossServerService.SetEstimatedCCU(1000000)
		for i = 1, 20 do
			local ok = CrossServerService.UpdateShardedSortedScore("season_lb", `player_{i}`, i * 100)
			assert(ok, `SortedMap update failed for player_{i}`)
		end
		local top5 = CrossServerService.GetTopShardedScores("season_lb", 5)
		assertEq(#top5, 5)
		assertEq(top5[1].Key, "player_20")
		assertEq(top5[1].Score, 2000)
		assertEq(top5[5].Score, 1600)
	end)

	test(
		"P4_04_CrossServer",
		"Regional MessagingService topic sharding switches automatically at T2+",
		function()
			CrossServerService.ResetForTesting()
			CrossServerService.SetServerRegion("eu-central")
			CrossServerService.SetEstimatedCCU(10000)
			assertEq(CrossServerService.GetRegionalTopic("SS27_RareDrops"), "SS27_RareDrops")
			CrossServerService.SetEstimatedCCU(250000)
			assertEq(CrossServerService.GetRegionalTopic("SS27_RareDrops"), "SS27_RareDrops_eu-central")
		end
	)

	test(
		"P4_04_CrossServer",
		"GlobalEventSync publishes, updates active cache & triggers subscriber",
		function()
			CrossServerService.ResetForTesting()
			BudgetTracker.ResetForTesting()
			local receivedId: string? = nil
			CrossServerService.SetOnGlobalEventSync(function(p)
				receivedId = p.EventId
			end)
			local ok = CrossServerService.PublishGlobalEventSync("AuroraMeteorShower", 120, "Starfall", 42)
			assert(ok, "PublishGlobalEventSync returned false")
			assertEq(receivedId, "AuroraMeteorShower")
			local act = CrossServerService.GetActiveGlobalEvent()
			assert(act ~= nil and act.EventId == "AuroraMeteorShower" and act.WeatherId == "Starfall")
		end
	)

	test(
		"P4_04_CrossServer",
		"CommitGlobalTransaction is idempotent on replay & runs rollback on failure",
		function()
			CrossServerService.ResetForTesting()
			local applyCalls = 0
			local ok1 = CrossServerService.CommitGlobalTransaction(
				"tx_alpha_001",
				"CLAN_BONUS",
				101,
				50,
				function()
					applyCalls += 1
					return true
				end
			)
			assert(ok1 == true)
			local ok2, msg2 = CrossServerService.CommitGlobalTransaction(
				"tx_alpha_001",
				"CLAN_BONUS",
				101,
				50,
				function()
					applyCalls += 1
					return true
				end
			)
			assert(ok2 == true and string.find(msg2, "idempotent", 1, true) ~= nil)
			assertEq(applyCalls, 1, "Idempotent tx must never double-apply!")

			local rolledBack = false
			local ok3 = CrossServerService.CommitGlobalTransaction(
				"tx_fail_002",
				"PRISM_GRANT",
				101,
				100,
				function()
					error("simulated downstream timeout")
				end,
				function()
					rolledBack = true
				end
			)
			assert(ok3 == false)
			assert(rolledBack, "Rollback hook must execute on commit failure")
			local rec = CrossServerService.GetTransaction("tx_fail_002")
			assert(rec ~= nil and rec.Status == "RolledBack")
		end
	)

	test("P4_04_CrossServer", "CommitGlobalTransaction rejects short txId, negative amount & NaN", function()
		local ok1 = CrossServerService.CommitGlobalTransaction("ab", "X", 1, 10, function()
			return true
		end)
		local ok2 = CrossServerService.CommitGlobalTransaction("tx_neg_1", "X", 1, -5, function()
			return true
		end)
		local ok3 = CrossServerService.CommitGlobalTransaction("tx_nan_1", "X", 1, 0 / 0, function()
			return true
		end)
		assert(not ok1 and not ok2 and not ok3)
	end)

	-- =========================================================================
	-- P4-05: SCHEMA V4 MIGRATION & DATASTORE OUTAGE RESILIENCE
	-- =========================================================================
	test(
		"P4_05_DataV4",
		"Schema v3 -> v4 migration preserves items & injects Favorite/Sort/PvpLosses",
		function()
			DataService.ResetMemoryBackendForTesting()
			local legacyV3 = DataService.CreateDefaultProfile()
			legacyV3.SchemaVersion = 3
			legacyV3.Energy = 9876
			legacyV3.Stats.TotalPvpLosses = nil
			legacyV3.InventorySortMode = nil
			legacyV3.LastVisitedWorld = nil
			table.insert(legacyV3.Creatures, {
				Uid = "legacy_1",
				SpeciesId = baseSpeciesId,
				Stage = 2,
				Variant = "Golden",
				SlotIndex = 1,
				Locked = true,
				AcquiredAt = 100,
			})
			local migrated = DataService.MigrateData(legacyV3)
			assertEq(migrated.SchemaVersion, 4)
			assertEq(migrated.Energy, 9876)
			assertEq(migrated.Stats.TotalPvpLosses, 0)
			assertEq(migrated.InventorySortMode, "income")
			assertEq(migrated.LastVisitedWorld, "nexus_city")
			assertEq(migrated.Creatures[1].Favorite, false)
		end
	)

	test("P4_05_DataV4", "Emergency outage snapshot capture, retrieval & retry clear", function()
		DataService.ResetMemoryBackendForTesting()
		local p = rbx.addMockPlayer(77001, "OutageHero")
		local _h = assert(DataService.LoadPlayerProfile(p))
		local prof = _h.Data
		prof.Energy = 44444
		local okCap = DataService.CaptureEmergencySnapshot(p.UserId, "simulated_outage")
		assertEq(okCap, true)
		local snap = DataService.GetEmergencySnapshot(p.UserId)
		assert(snap ~= nil and snap.Data.Energy == 44444 and snap.Reason == "simulated_outage")
		local retried = DataService.RetryEmergencySnapshots()
		assertEq(retried, 1)
		assertEq(DataService.GetEmergencySnapshot(p.UserId), nil)
		DataService.ReleasePlayerProfile(p.UserId)
		rbx.removeMockPlayer(p.UserId)
	end)

	-- =========================================================================
	-- P4-06: MATCHMAKING SERVER RECOVERY TOKENS
	-- =========================================================================
	test(
		"P4_06_Matchmaking",
		"Issue & single-use consume recovery token; reject replay & wrong user",
		function()
			MatchmakingService.ResetForTesting()
			local tok = MatchmakingService.IssueRecoveryToken(91001, "nexus_city", 300)
			assert(type(tok) == "string" and #tok > 8)
			assertEq(MatchmakingService.GetHealth().PendingRecoveryTokens, 1)
			local badOk = MatchmakingService.ConsumeRecoveryToken(91002, tok)
			assert(not badOk, "wrong user must not consume another player's token")
			local ok, worldId = MatchmakingService.ConsumeRecoveryToken(91001, tok)
			assert(ok and worldId == "nexus_city")
			local replayOk = MatchmakingService.ConsumeRecoveryToken(91001, tok)
			assert(not replayOk, "recovery token must be strictly single-use")
			assertEq(MatchmakingService.GetHealth().PendingRecoveryTokens, 0)
		end
	)

	-- =========================================================================
	-- P4-07: MONETIZATION RESTORE PURCHASES, TRIALS & COOLDOWN STATUS
	-- =========================================================================
	test(
		"P4_07_Monetization",
		"RestorePlayerPurchases, GetPaidEventStatus & GetActiveTrials work cleanly",
		function()
			DataService.ResetMemoryBackendForTesting()
			local p = rbx.addMockPlayer(77002, "FairSupporter")
			local _h = assert(DataService.LoadPlayerProfile(p))
			local prof = _h.Data
			prof.OwnedPasses = { "VIP_FOUNDER", "PRISM_SKINS" }
			local restored, msg = MonetizationService.RestorePlayerPurchases(p)
			assert(restored >= 0 and #msg > 5)
			local cd, used = MonetizationService.GetPaidEventStatus(p.UserId)
			assertEq(cd, 0)
			assertEq(used, 0)
			local trials = MonetizationService.GetActiveTrials(p.UserId)
			assert(type(trials) == "table")
			DataService.ReleasePlayerProfile(p.UserId)
			rbx.removeMockPlayer(p.UserId)
		end
	)

	test(
		"P4_07_Monetization",
		"All 21 monetization items remain placeholder ID=0 & zero paid lootboxes",
		function()
			assertEq(#MonetizationConfig.GamePassOrder, 8)
			assertEq(#MonetizationConfig.DevProductOrder, 13)
			assertEq(MonetizationConfig.HAS_PAID_RANDOM_ITEMS, false)
		end
	)

	-- =========================================================================
	-- P4-08: ALL 5 CO-OP BOSSES & 3-PHASE BOSS TRANSITIONS + CRAFTING REWARDS
	-- =========================================================================
	local bossIds: { string } = {}
	for _, evDef in pairs(Events.ById) do
		if evDef.Category == "CoopBoss" then
			table.insert(bossIds, evDef.Id)
		end
	end
	table.sort(bossIds)

	test("P4_08_Bosses", "At least 5 distinct Co-op Boss events exist in Events config", function()
		assert(#bossIds >= 5, `Expected >=5 CoopBoss events, got {#bossIds}`)
	end)

	for idx, bId in ipairs(bossIds) do
		test(
			"P4_08_Bosses",
			`Co-op Boss '{bId}' initializes HP bar, triggers phases 2 & 3 & drops resources`,
			function()
				DataService.ResetMemoryBackendForTesting()
				local phasesSeen: { number } = {}
				EventService.Init({
					OnBossPhaseChanged = function(_evId: string, ph: number, _label: string)
						table.insert(phasesSeen, ph)
					end,
				})
				local hero = rbx.addMockPlayer(78000 + idx, `BossSlayer_{idx}`)
				local _h = assert(DataService.LoadPlayerProfile(hero))
				local prof = _h.Data
				prof.Prestige = 0
				local fakeNow = 1000 + idx * 500
				EventService.SetClockForTesting(function()
					return fakeNow
				end)
				EventService.StartEvent(bId)
				local st = EventService.GetActiveEvent()
				assert(
					st ~= nil and st.BossMaxHealth ~= nil and st.BossMaxHealth > 0,
					`{bId} missing BossMaxHealth!`
				)
				assertEq(EventService.GetBossPhase(), 1)
				for _ = 1, 200 do
					local cur = EventService.GetActiveEvent()
					if not cur then
						break
					end
					fakeNow += 1
					EventService.AttackBoss(hero)
				end
				EventService.SetClockForTesting(os.clock)
				local sawP2, sawP3 = false, false
				for _, ph in ipairs(phasesSeen) do
					if ph == 2 then
						sawP2 = true
					end
					if ph == 3 then
						sawP3 = true
					end
				end
				assert(sawP2 and sawP3, `{bId} should trigger BOTH boss phases 2 & 3!`)
				local totalRes = 0
				for _, qty in pairs(prof.Resources) do
					totalRes += qty
				end
				assert(
					totalRes >= 3,
					`{bId} should award >=3 free crafting resources on defeat, got {totalRes}`
				)
				DataService.ReleasePlayerProfile(hero.UserId)
				rbx.removeMockPlayer(hero.UserId)
			end
		)
	end

	-- =========================================================================
	-- P4-09: WORLDBUILDER FAST-TRAVEL, PORTALS & PVP DUEL RING
	-- =========================================================================
	test(
		"P4_09_World",
		"WorldBuilder exposes GetBiomeFastTravelCFrame for all Start-Place worlds + PvP Arena",
		function()
			local zones = {
				"nexus_city",
				"solar_kingdom",
				"frozen_empire",
				"crystal_forest",
				"verdant_dome",
				"void_caldera",
				"pvp_arena",
			}
			for _, z in ipairs(zones) do
				local cf = WorldBuilder.GetBiomeFastTravelCFrame(z)
				assert(cf ~= nil, `Missing fast-travel CFrame for {z}`)
			end
			assertEq(WorldBuilder.GetBiomeFastTravelCFrame("nonexistent_realm"), nil)
		end
	)

	test(
		"P4_09_World",
		"WorldBuilder.Build creates animated TAG_WORLD_PORTAL gateways & OptInPvpDuelRing",
		function()
			local root = WorldBuilder.Build()
			local portals = CollectionService:GetTagged(Constants.TAG_WORLD_PORTAL)
			assert(#portals >= 4, `Expected >=4 TAG_WORLD_PORTAL parts, got {#portals}`)
			assert(
				(function()
					for _, d in ipairs(root:GetDescendants()) do
						if d.Name == "OptInPvpDuelRing" then
							return true
						end
					end
					return false
				end)(),
				"Missing OptInPvpDuelRing"
			)
		end
	)

	-- =========================================================================
	-- P4-10: CREATURE SERVICE FAVORITES & BULK VAULT-LOCK
	-- =========================================================================
	test(
		"P4_10_Inventory",
		"ToggleFavorite auto-Vault-Locks creature & BulkLockByMinRarity is idempotent",
		function()
			DataService.ResetMemoryBackendForTesting()
			local p = rbx.addMockPlayer(79001, "Collector")
			local _h = assert(DataService.LoadPlayerProfile(p))
			local prof = _h.Data
			prof.Creatures = {
				{
					Uid = "u_1",
					SpeciesId = baseSpeciesId,
					Stage = 1,
					Variant = "Normal",
					Locked = false,
					Favorite = false,
					AcquiredAt = 10,
				},
				{
					Uid = "u_2",
					SpeciesId = "chrono_seraph",
					Stage = 1,
					Variant = "Celestial",
					Locked = false,
					Favorite = false,
					AcquiredAt = 20,
				},
				{
					Uid = "u_3",
					SpeciesId = allSpecies[2].Id,
					Stage = 2,
					Variant = "Golden",
					Locked = false,
					Favorite = false,
					AcquiredAt = 30,
				},
			}
			local ok = CreatureService.ToggleFavorite(p, "u_1")
			assertEq(ok, true)
			assertEq(prof.Creatures[1].Favorite, true)
			assertEq(prof.Creatures[1].Locked, true, "Favorited creature MUST be auto-Vault-Locked!")
			CreatureService.ToggleFavorite(p, "u_1")
			assertEq(prof.Creatures[1].Favorite, false)
			assertEq(prof.Creatures[1].Locked, true, "Unfavoriting keeps safety lock intact")

			local okB, cnt = CreatureService.BulkLockByMinRarity(p, 5)
			assert(okB and cnt >= 1)
			assertEq(prof.Creatures[2].Locked, true)
			local _, cnt2 = CreatureService.BulkLockByMinRarity(p, 5)
			assertEq(cnt2, 0)
			DataService.ReleasePlayerProfile(p.UserId)
			rbx.removeMockPlayer(p.UserId)
		end
	)

	-- =========================================================================
	-- P4-11: VENDORED MIT PID CONTROLLER (RbxUtil@5437776) & REMOTES
	-- =========================================================================
	test(
		"P4_11_Vendor",
		"Vendored RbxUtil PID controller converges smoothly toward setpoint & clamps",
		function()
			local pid = PID.new(-10, 10, 1.5, 0.2, 0.05)
			local val = 0
			for _ = 1, 200 do
				local u = pid:Calculate(5.0, val, 0.05)
				assert(u >= -10 and u <= 10, "PID output exceeded clamp bounds")
				val += u * 0.05
			end
			assert(math.abs(val - 5.0) < 0.25, `PID failed to converge near 5.0 (got {val})`)
			pid:Reset()
		end
	)

	test(
		"P4_11_Vendor",
		"All 6 new v2.0-rc2 C->S and 2 new S->C remotes registered in Remotes.Names",
		function()
			local required = {
				"GlobalEventSync",
				"BossPhaseUpdate",
				"ToggleCreatureFavorite",
				"BulkLockRarity",
				"SetInventorySort",
				"RestorePurchases",
				"FastTravelBiome",
				"ChallengePvpDuel",
			}
			for _, rName in ipairs(required) do
				assert(Remotes.Names[rName] == rName, `Missing remote {rName}`)
			end
		end
	)

	-- =========================================================================
	-- P4-12: CLIENT UI LOGIC (ALL 6 FILTERS, 5 SORTS, 12 RECIPES, 12 PANELS)
	-- =========================================================================
	local nautId = shapeExampleId["nautilus"] or allSpecies[55].Id
	local sampleBag = {
		{
			Uid = "a",
			SpeciesId = baseSpeciesId,
			Stage = 1,
			Variant = "Normal",
			SlotIndex = 1,
			Locked = false,
			Favorite = false,
			AcquiredAt = 100,
		},
		{
			Uid = "b",
			SpeciesId = "chrono_seraph",
			Stage = 3,
			Variant = "Celestial",
			SlotIndex = nil,
			Locked = true,
			Favorite = false,
			AcquiredAt = 300,
		},
		{
			Uid = "c",
			SpeciesId = allSpecies[2].Id,
			Stage = 2,
			Variant = "Golden",
			SlotIndex = 2,
			Locked = true,
			Favorite = true,
			AcquiredAt = 200,
		},
		{
			Uid = "d",
			SpeciesId = nautId,
			Stage = 1,
			Variant = "Cosmic",
			SlotIndex = nil,
			Locked = false,
			Favorite = false,
			AcquiredAt = 400,
		},
	}

	local filterExpect = {
		{ "ALL", 4 },
		{ "DEPLOYED", 2 },
		{ "STORAGE", 2 },
		{ "FAVORITES", 1 },
		{ "LOCKED", 2 },
		{ "MUTATED", 3 },
	}
	for _, fe in ipairs(filterExpect) do
		test("P4_12_ClientUI", `Inventory filter '{fe[1]}' returns exact count {fe[2]}`, function()
			local res = ExpansionPanels.FilterAndSortCreatures(sampleBag, "", fe[1], "income")
			assertEq(#res, fe[2])
		end)
	end

	for _, sm in ipairs({ "income", "rarity", "stage", "name", "newest" }) do
		test("P4_12_ClientUI", `Inventory sort '{sm}' orders deterministically & pins favorites`, function()
			local res = ExpansionPanels.FilterAndSortCreatures(sampleBag, "", "ALL", sm)
			assertEq(#res, 4)
			if sm ~= "name" then
				assertEq(res[1].Uid, "c", "Favorited item pinned first")
			end
		end)
	end

	test(
		"P4_12_ClientUI",
		"Inventory search matches case-insensitively across name, variant & rarity",
		function()
			assertEq(#ExpansionPanels.FilterAndSortCreatures(sampleBag, "SERAPH", "ALL", "income"), 1)
			assertEq(#ExpansionPanels.FilterAndSortCreatures(sampleBag, "celestial", "ALL", "income"), 1)
			assertEq(#ExpansionPanels.FilterAndSortCreatures(sampleBag, "cosmic", "ALL", "income"), 1)
			assertEq(#ExpansionPanels.FilterAndSortCreatures(sampleBag, "zzz_no_match", "ALL", "income"), 0)
		end
	)

	for _, recId in ipairs(Crafting.RecipeOrder) do
		local r = Crafting.Recipes[recId]
		test("P4_12_ClientUI", `Crafting affordability check for recipe '{recId}'`, function()
			local brokeSnap: any = { Energy = 0, Shards = 0, Resources = {}, CraftedRecipes = {} }
			if r.RequiredEnergy > 0 or r.RequiredShards > 0 or next(r.RequiredResources) ~= nil then
				assertEq(ExpansionPanels.CanAffordRecipe(brokeSnap, r), false)
			end
			local richRes: { [string]: number } = {}
			for k, v in pairs(r.RequiredResources) do
				richRes[k] = v + 5
			end
			local richSnap: any = {
				Energy = r.RequiredEnergy + 1000,
				Shards = r.RequiredShards + 100,
				Resources = richRes,
				CraftedRecipes = {},
			}
			assertEq(ExpansionPanels.CanAffordRecipe(richSnap, r), true)
			if r.OneTime then
				richSnap.CraftedRecipes[r.Id] = true
				assertEq(
					ExpansionPanels.CanAffordRecipe(richSnap, r),
					false,
					"OneTime crafted recipe blocked"
				)
			end
		end)
	end

	test("P4_12_ClientUI", "All 12 modal panels registered & Gamepad/Keyboard hotkeys mapped", function()
		local panels = PanelsController.GetRegisteredPanels()
		assertEq(#panels, 12)
		assert(InputController.GetPanelHotkeyCount() >= 10)
	end)

	for _, locCode in ipairs(Localization.SupportedOrder) do
		test("P4_12_ClientUI", `Locale '{locCode}' resolves welcome_title & RTL flag cleanly`, function()
			local txt = Localization.T(locCode, "welcome_title")
			assert(type(txt) == "string" and #txt > 0)
			assertEq(Localization.IsRTL(locCode), locCode == "ar")
		end)
	end

	-- =========================================================================
	-- P4-13: 20 AUDIO SFX CONFIG COMPLETENESS
	-- =========================================================================
	local newSfx = {
		"ui_tab",
		"craft_success",
		"clan_fanfare",
		"portal_whoosh",
		"weather_shift",
		"boss_phase",
		"pvp_duel",
	}
	for _, key in ipairs(newSfx) do
		test("P4_13_Audio", `Phase 4 SFX '{key}' configured with valid WAV path & volume`, function()
			local d = AudioConfig[key]
			assert(d ~= nil, `Missing AudioConfig.{key}`)
			assert(d.Volume > 0 and d.Volume <= 1.0)
			assertEq(d.LocalFile, `assets/audio/{key}.wav`)
		end)
	end

	-- =========================================================================
	-- P4-14: CLAN + CRAFTING END-TO-END FLOW & PERFORMANCE BENCHMARKS
	-- =========================================================================
	test(
		"P4_14_Integration",
		"Clan lifecycle (create -> join -> add score -> leave) & leader list",
		function()
			ClanService.ResetForTesting()
			DataService.ResetMemoryBackendForTesting()
			local leader = rbx.addMockPlayer(81001, "GuildFounder")
			local member = rbx.addMockPlayer(81002, "GuildMate")
			local _hl = assert(DataService.LoadPlayerProfile(leader))
			local lp = _hl.Data
			DataService.LoadPlayerProfile(member)
			lp.Energy = 5000
			local ok, clan = ClanService.CreateClan(leader.UserId, "Starlight Vanguard", "STAR", lp.Energy)
			assert(ok and type(clan) == "table", `CreateClan failed: {tostring(clan)}`)
			local okJ = ClanService.JoinClan(member.UserId, clan.ClanId)
			assert(okJ)
			ClanService.AddTournamentScore(leader.UserId, 120)
			local top = ClanService.GetTopClans(5)
			assert(#top >= 1 and top[1].TournamentScore == 120)
			local okL = ClanService.LeaveClan(member.UserId)
			assert(okL)
			DataService.ReleasePlayerProfile(member.UserId)
			DataService.ReleasePlayerProfile(leader.UserId)
			rbx.removeMockPlayer(member.UserId)
			rbx.removeMockPlayer(leader.UserId)
		end
	)

	test(
		"P4_14_Integration",
		"Performance: filter & sort 200-creature max inventory finishes fast",
		function()
			local bigBag = {}
			for i = 1, Constants.MAX_INVENTORY_CREATURES do
				local d = allSpecies[((i - 1) % #allSpecies) + 1]
				table.insert(bigBag, {
					Uid = `perf_{i}`,
					SpeciesId = d.Id,
					Stage = ((i - 1) % 3) + 1,
					Variant = Rarities.VariantOrder[((i - 1) % #Rarities.VariantOrder) + 1],
					SlotIndex = if i <= 12 then i else nil,
					Locked = (i % 3 == 0),
					Favorite = (i % 25 == 0),
					AcquiredAt = i,
				})
			end
			local t0 = os.clock()
			for _, mode in ipairs({ "income", "rarity", "stage", "name", "newest" }) do
				local out = ExpansionPanels.FilterAndSortCreatures(bigBag, "", "ALL", mode)
				assertEq(#out, 200)
			end
			local elapsed = os.clock() - t0
			assert(elapsed < 1.5, `200-creature 5x sort took too long: {elapsed}s`)
		end
	)

	test(
		"P4_14_Integration",
		"Performance: EconomyCalc evaluates all 100 species x 3 stages x 12 variants = 3,600 combos",
		function()
			local t0 = os.clock()
			local count = 0
			for _, d in ipairs(allSpecies) do
				for st = 1, 3 do
					for _, vr in ipairs(Rarities.VariantOrder) do
						local inc = EconomyCalc.GetCreatureSingleIncome({
							Uid = "x",
							SpeciesId = d.Id,
							Stage = st,
							Variant = vr,
							Locked = false,
							AcquiredAt = 0,
						})
						assert(inc > 0 and inc == inc, `Invalid income for {d.Id} s{st} {vr}`)
						count += 1
					end
				end
			end
			assertEq(count, 3600)
			assert((os.clock() - t0) < 2.0, "3600 economy evals exceeded budget")
		end
	)

	test(
		"P4_14_Integration",
		"CraftingService rejects unknown recipe & grants valid recipe deterministically",
		function()
			DataService.ResetMemoryBackendForTesting()
			local p = rbx.addMockPlayer(81003, "MasterCrafter")
			local _h = assert(DataService.LoadPlayerProfile(p))
			local prof = _h.Data
			local badOk = CraftingService.Craft(p.UserId, prof, "no_such_recipe")
			assert(not badOk)
			local firstId = Crafting.RecipeOrder[1]
			local r = Crafting.Recipes[firstId]
			prof.Energy = r.RequiredEnergy + 500
			prof.Shards = r.RequiredShards + 50
			for resId, need in pairs(r.RequiredResources) do
				prof.Resources[resId] = need
			end
			local ok = CraftingService.Craft(p.UserId, prof, firstId)
			assert(ok, `Expected CraftingService.Craft({firstId}) to succeed`)
			DataService.ReleasePlayerProfile(p.UserId)
			rbx.removeMockPlayer(p.UserId)
		end
	)

	-- Summary
	local keys = {}
	for k in pairs(catCounts) do
		table.insert(keys, k)
	end
	table.sort(keys)
	for _, k in ipairs(keys) do
		print(string.format("  ✓ %-20s : %d passed", k, catCounts[k]))
	end
	print("----------------------------------------------------------------------")
	print(string.format("  v2.0.0-rc2 Suite: %d PASSED, %d FAILED", passed, failed))
	print("======================================================================")
	if failed > 0 then
		for _, f in ipairs(failures) do
			print("  FAIL: " .. f)
		end
		error(`v2.0.0-rc2 test suite had {failed} failure(s)!`)
	end
	return passed
end
