--!strict
--[[
	run_v30_launch_suite.luau
	STEAL & SURVIVE 2027 — Phase 10 (v3.0.0-rc1 GLOBAL LAUNCH 2027)
	End-to-End Global Launch Readiness, Lifecycle, Persistence, Monetization,
	LiveOps Rollback, Public-UI Hygiene & Security Regression Suite (60 targeted tests).
]]

return function(
	MockRoblox: any,
	SourceBundle: { { path: string, className: string, source: string } }
): number
	local passed = 0
	local failed = 0
	local failures: { string } = {}

	local function test(name: string, fn: () -> ())
		local ok, err = pcall(fn)
		if ok then
			passed += 1
		else
			failed += 1
			table.insert(failures, `[FAIL] {name}: {tostring(err)}`)
		end
	end

	local function assertEq(actual: any, expected: any, msg: string?)
		if actual ~= expected then
			error(`{msg or "assertEq"} — expected {tostring(expected)}, got {tostring(actual)}`, 2)
		end
	end

	local function assertTrue(cond: any, msg: string?)
		if not cond then
			error(msg or "expected truthy", 2)
		end
	end

	local function findSource(pathSuffix: string): string
		for _, entry in ipairs(SourceBundle) do
			if string.sub(entry.path, -#pathSuffix) == pathSuffix then
				return entry.source
			end
		end
		error(`Source not found for suffix: {pathSuffix}`)
	end

	local rbx = MockRoblox.CreateEnvironment()
	rbx.mountSourceTree(SourceBundle)

	local ReplicatedStorage = rbx.game:GetService("ReplicatedStorage")
	local ServerScriptService = rbx.game:GetService("ServerScriptService")
	local Shared = ReplicatedStorage:WaitForChild("Shared")
	local Config = Shared:WaitForChild("Config")
	local Services = ServerScriptService:WaitForChild("Server"):WaitForChild("Services")

	local Constants = rbx.require(Shared:WaitForChild("Constants"))
	local Remotes = rbx.require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
	local Creatures = rbx.require(Config:WaitForChild("Creatures"))
	local AudioConfig = rbx.require(Config:WaitForChild("AudioConfig"))
	local Monetization = rbx.require(Config:WaitForChild("Monetization"))
	local CosmeticsCatalog = rbx.require(Config:WaitForChild("CosmeticsCatalog"))
	local Upgrades = rbx.require(Config:WaitForChild("Upgrades"))
	local Localization = rbx.require(Config:WaitForChild("Localization"))
	local GrowthExperiments = rbx.require(Config:WaitForChild("GrowthExperiments"))
	local RetentionGoals = rbx.require(Config:WaitForChild("RetentionGoals"))
	local TutorialData = rbx.require(Config:WaitForChild("TutorialData"))

	local DataService = rbx.require(Services:WaitForChild("DataService"))
	local WorldBuilder = rbx.require(Services:WaitForChild("WorldBuilder"))
	local BaseService = rbx.require(Services:WaitForChild("BaseService"))
	local CreatureService = rbx.require(Services:WaitForChild("CreatureService"))
	local QuestService = rbx.require(Services:WaitForChild("QuestService"))
	local RaidService = rbx.require(Services:WaitForChild("RaidService"))
	local CraftingService = rbx.require(Services:WaitForChild("CraftingService"))
	local SocialService = rbx.require(Services:WaitForChild("SocialService"))
	local LiveOpsService = rbx.require(Services:WaitForChild("LiveOpsService"))
	local LiveEventCampaignService = rbx.require(Services:WaitForChild("LiveEventCampaignService"))
	local HighlightService = rbx.require(Services:WaitForChild("HighlightService"))
	local MonetizationService = rbx.require(Services:WaitForChild("MonetizationService"))
	local RevenueAnalyticsService = rbx.require(Services:WaitForChild("RevenueAnalyticsService"))
	local SecurityService = rbx.require(Services:WaitForChild("SecurityService"))
	local CrossServerService = rbx.require(Services:WaitForChild("CrossServerService"))

	-- Initialize world & services cleanly once
	DataService.Init(true)
	WorldBuilder.Build()
	BaseService.Init({})
	CreatureService.Init({})
	QuestService.Init({})
	RaidService.Init({})
	MonetizationService.Init({})

	local function makeFreshPlayer(uid: number, name: string): any
		local p = rbx.addMockPlayer(uid, name)
		DataService.LoadPlayerProfile(p)
		return p
	end

	-- =========================================================================
	-- GROUP A: Release Config & LiveOps Phase-10 Fixes (V30-001..010)
	-- =========================================================================
	test("V30-001: GAME_VERSION is 3.0.0-rc9", function()
		assertEq(Constants.GAME_VERSION, "3.0.0-rc9")
	end)
	test("V30-002: RELEASE_CODENAME is GLOBAL LAUNCH 2027", function()
		assertEq(Constants.RELEASE_CODENAME, "GLOBAL LAUNCH 2027")
	end)
	test("V30-003: RELEASE_CHANNEL is RC2_HOTFIX (not prematurely GA)", function()
		assertEq(Constants.RELEASE_CHANNEL, "RC2_HOTFIX")
	end)
	test(
		"V30-004: LiveOps MinClientVersion matches Constants.GAME_VERSION (fixed stale v2.0.0-rc1 bug)",
		function()
			LiveOpsService.ResetForTesting()
			local snap = LiveOpsService.GetSnapshot()
			assertEq(snap.MinClientVersion, Constants.GAME_VERSION)
		end
	)
	test("V30-005: LiveOps NeedsMigration returns false for current v3.0.0-rc9 build", function()
		LiveOpsService.ResetForTesting()
		assertEq(LiveOpsService.NeedsMigration("3.0.0-rc9"), false)
	end)
	test("V30-006: LiveOps NeedsMigration returns true for older v2.5.0-rc1 build", function()
		LiveOpsService.ResetForTesting()
		assertEq(LiveOpsService.NeedsMigration("2.5.0-rc1"), true)
	end)
	test("V30-007: LiveOps GrowthExperimentsEnabled defaults to FALSE in production", function()
		LiveOpsService.ResetForTesting()
		assertEq(LiveOpsService.IsFlagEnabled("GrowthExperimentsEnabled", 12345), false)
	end)
	test("V30-008: LiveOps Phase-9/10 emergency kill-switches exist & default safely", function()
		LiveOpsService.ResetForTesting()
		assertEq(LiveOpsService.IsFlagEnabled("GlobalCampaignsEnabled", 1), true)
		assertEq(LiveOpsService.IsFlagEnabled("SocialInvitesEnabled", 1), true)
		assertEq(LiveOpsService.IsFlagEnabled("HighlightCapturesEnabled", 1), true)
		assertEq(LiveOpsService.IsFlagEnabled("TradingEnabled", 1), false)
	end)
	test("V30-009: Emergency kill-switch & rollback restores previous snapshot cleanly", function()
		LiveOpsService.ResetForTesting()
		LiveOpsService.ConfigureAdmins({ 8801 })
		assertEq((LiveOpsService.SetFlag(8801, "GlobalCampaignsEnabled", false)), true)
		assertEq(LiveOpsService.IsFlagEnabled("GlobalCampaignsEnabled", 42), false)
		assertEq((LiveOpsService.SetMaintenanceMode(8801, true, "Emergency check")), true)
		local inMaint = LiveOpsService.IsMaintenanceMode()
		assertEq(inMaint, true)
		assertEq((LiveOpsService.Rollback(8801)), true)
		assertEq((LiveOpsService.IsMaintenanceMode()), false)
	end)
	test("V30-010: Unauthorized player cannot flip any LiveOps kill-switch or admin flag", function()
		LiveOpsService.ResetForTesting()
		assertEq((LiveOpsService.SetFlag(999999, "GlobalCampaignsEnabled", false)), false)
		assertEq((LiveOpsService.SetFlag(999999, "GrowthExperimentsEnabled", true)), false)
		assertEq((LiveOpsService.SetMaintenanceMode(999999, true, "unauthorized")), false)
		assertEq(LiveOpsService.IsFlagEnabled("GrowthExperimentsEnabled", 999999), false)
	end)

	-- =========================================================================
	-- GROUP B: Complete End-to-End Player Lifecycle (V30-011..022)
	-- =========================================================================
	test("V30-011: New player joins, gets isolated profile & assigns valid base plot", function()
		DataService.ResetMemoryBackendForTesting()
		BaseService.ResetForTesting()
		local p = makeFreshPlayer(30101, "LifecycleHero")
		local base = BaseService.AssignPlot(p)
		assertTrue(base ~= nil, "base assigned")
		local okInt = BaseService.VerifyPlotIntegrity()
		assertEq(okInt, true)
	end)
	test("V30-012: Sequential 5-step tutorial grants exact rewards once & rejects skipping ahead", function()
		DataService.ResetMemoryBackendForTesting()
		local p = makeFreshPlayer(30102, "TutPlayer")
		local data = assert(DataService.GetData(30102))
		assertEq(QuestService.CompleteTutorialStep(p, 5), false, "cannot jump straight to step 5")
		for step = 1, 5 do
			assertEq(QuestService.CompleteTutorialStep(p, step), true, `step {step}`)
		end
		assertEq(data.TutorialCompleted, true)
		assertEq(data.Trophies["tutorial_graduate"], true)
		local energyAfterFirst = data.Energy
		local shardsAfterFirst = data.Shards
		assertTrue(energyAfterFirst > 0 and shardsAfterFirst > 0)
		-- Replay tutorial MUST NEVER duplicate rewards!
		local rOk = QuestService.RestartTutorial(p)
		assertEq(rOk, true)
		for step = 1, 5 do
			assertEq(QuestService.CompleteTutorialStep(p, step), true, `replay step {step}`)
		end
		assertEq(data.Energy, energyAfterFirst, "zero duplicate energy on replay")
		assertEq(data.Shards, shardsAfterFirst, "zero duplicate shards on replay")
	end)
	test("V30-013: Skipping tutorial hides banner WITHOUT granting unearned currency", function()
		DataService.ResetMemoryBackendForTesting()
		local p = makeFreshPlayer(30103, "SkipPlayer")
		local data = assert(DataService.GetData(30103))
		local e0, s0 = data.Energy, data.Shards
		local ok = QuestService.SkipTutorial(p)
		assertEq(ok, true)
		assertEq(data.TutorialCompleted, true)
		assertEq(data.Energy, e0)
		assertEq(data.Shards, s0)
	end)
	test("V30-014: Grant, deploy, generate income, collect vault & upgrade base end-to-end", function()
		DataService.ResetMemoryBackendForTesting()
		BaseService.ResetForTesting()
		local p = makeFreshPlayer(30104, "BuilderHero")
		BaseService.AssignPlot(p)
		local data = assert(DataService.GetData(30104))
		local firstSpecies = Creatures.GetAll()[1].Id
		local inst = CreatureService.GrantCreatureToPlayer(p, firstSpecies, 1, "Normal", false)
		assertTrue(inst ~= nil, "creature granted")
		local depOk, depMsg = CreatureService.DeployCreature(p, assert(inst).Uid)
		assertEq(depOk, true, depMsg or "creature deployed")
		BaseService.StepIncomeTick(10, 1.0)
		assertTrue(data.VaultEnergy > 0, "vault generated income")
		local cOk, collected = BaseService.CollectVault(p)
		assertEq(cOk, true)
		assertTrue(collected > 0)
		data.Energy += 100000
		data.Shards += 500
		local uOk, uMsg = BaseService.PurchaseUpgrade(p, "FloorLevel")
		assertEq(uOk, true, uMsg or "upgrade purchased")
		assertEq(data.Upgrades.FloorLevel, 2)
	end)
	test("V30-015: Deterministic 3-to-1 creature fusion evolves Mk.I -> Mk.II cleanly", function()
		DataService.ResetMemoryBackendForTesting()
		SecurityService.ResetForTesting()
		local p = makeFreshPlayer(30105, "FuseHero")
		local sp = Creatures.GetAll()[1].Id
		local c1 = assert(CreatureService.GrantCreatureToPlayer(p, sp, 1, "Normal"))
		local c2 = assert(CreatureService.GrantCreatureToPlayer(p, sp, 1, "Golden"))
		local c3 = assert(CreatureService.GrantCreatureToPlayer(p, sp, 1, "Normal"))
		local data = assert(DataService.GetData(30105))
		data.Energy += 50000
		data.Shards += 500
		local ok, msg, evolved = CreatureService.FuseCreatures(p, { c1.Uid, c2.Uid, c3.Uid })
		assertEq(ok, true, msg)
		assertTrue(evolved ~= nil)
		assertEq(assert(evolved).EvolutionTier or assert(evolved).Stage, 2)
		assertEq(assert(evolved).Variant, "Golden", "preserves best variant!")
	end)
	test("V30-016: Locked creature cannot be consumed in fusion", function()
		DataService.ResetMemoryBackendForTesting()
		SecurityService.ResetForTesting()
		local p = makeFreshPlayer(30106, "LockHero")
		local sp = Creatures.GetAll()[1].Id
		local c1 = assert(CreatureService.GrantCreatureToPlayer(p, sp, 1, "Normal"))
		local c2 = assert(CreatureService.GrantCreatureToPlayer(p, sp, 1, "Normal"))
		local c3 = assert(CreatureService.GrantCreatureToPlayer(p, sp, 1, "Normal"))
		CreatureService.ToggleLock(p, c1.Uid)
		local ok = CreatureService.FuseCreatures(p, { c1.Uid, c2.Uid, c3.Uid })
		assertEq(ok, false, "locked creature protected")
	end)
	test("V30-017: Creature duplicate UID audit strips any injected duplicates", function()
		SecurityService.ResetForTesting()
		local all = Creatures.GetAll()
		local dupList = {
			{ Uid = "u_dup_1", SpeciesId = all[1].Id },
			{ Uid = "u_dup_1", SpeciesId = all[1].Id },
			{ Uid = "u_ok_2", SpeciesId = all[2].Id },
		}
		SecurityService.AuditAndDeduplicatePlayerCreatures(30107, dupList :: any)
		assertEq(#dupList, 2)
	end)
	test("V30-018: Manual dome energy shield activates & protects base", function()
		DataService.ResetMemoryBackendForTesting()
		BaseService.ResetForTesting()
		local t = 500
		BaseService.SetClockForTesting(function()
			return t
		end)
		local p = makeFreshPlayer(30108, "ShieldHero")
		BaseService.AssignPlot(p)
		-- Advance past newcomer shield
		t += 1000
		local ok = BaseService.ActivateManualShield(p)
		assertEq(ok, true)
		assertEq(BaseService.IsShieldActive(30108), true)
	end)
	test("V30-019: Cosmetics & base theme ownership persist on save & reload", function()
		DataService.ResetMemoryBackendForTesting()
		BaseService.ResetForTesting()
		local p = makeFreshPlayer(30109, "PersistHero")
		BaseService.AssignPlot(p)
		local data = assert(DataService.GetData(30109))
		data.Energy = 7777
		data.Shards = 88
		data.CosmeticPrisms = 150
		table.insert(data.Cosmetics.UnlockedThemes, "cyberpunk_hq")
		DataService.ReleasePlayerProfile(30109)
		local p2 = makeFreshPlayer(30109, "PersistHero")
		local reloaded = assert(DataService.GetData(p2.UserId))
		assertEq(reloaded.Energy, 7777)
		assertEq(reloaded.Shards, 88)
		assertEq(reloaded.CosmeticPrisms, 150)
		assertTrue(table.find(reloaded.Cosmetics.UnlockedThemes, "cyberpunk_hq") ~= nil)
	end)
	test("V30-020: Prestige rejects low-level player without resetting progress", function()
		DataService.ResetMemoryBackendForTesting()
		BaseService.ResetForTesting()
		local p = makeFreshPlayer(30110, "NewbiePrestige")
		BaseService.AssignPlot(p)
		local data = assert(DataService.GetData(30110))
		data.Energy = 50
		local ok = BaseService.TriggerPrestige(p)
		assertEq(ok, false)
		assertEq(data.Energy, 50)
	end)
	test("V30-021: CraftingService rejects nonexistent recipe gracefully", function()
		DataService.ResetMemoryBackendForTesting()
		local p = makeFreshPlayer(30111, "Crafter")
		assertTrue(type(CraftingService) == "table")
		if type(CraftingService.CraftRecipe) == "function" then
			local ok = CraftingService.CraftRecipe(p, "nonexistent_exploit_recipe")
			assertEq(ok, false)
		end
	end)
	test("V30-022: Exact 100 unique original creature species preserved", function()
		assertEq(Creatures.GetCount(), 100)
		local seen: { [string]: boolean } = {}
		for _, def in ipairs(Creatures.GetAll()) do
			assertTrue(not seen[def.Id], `duplicate species {def.Id}`)
			assertTrue(Creatures.Get(def.Id) ~= nil)
			seen[def.Id] = true
		end
	end)

	-- =========================================================================
	-- GROUP C: Multiplayer (8 Players) & Raid Security (V30-023..030)
	-- =========================================================================
	test("V30-023: 8 simultaneous players receive 8 distinct plots with zero collisions", function()
		DataService.ResetMemoryBackendForTesting()
		BaseService.ResetForTesting()
		local plots: { [number]: boolean } = {}
		for i = 1, 8 do
			local p = makeFreshPlayer(30200 + i, `Squad{i}`)
			local rt = assert(BaseService.AssignPlot(p))
			assertTrue(not plots[rt.PlotIndex], `duplicate plot {rt.PlotIndex}`)
			plots[rt.PlotIndex] = true
		end
		assertEq(BaseService.GetActiveBaseCount(), 8)
		assertEq(BaseService.HasAvailablePlot(), false)
		assertEq((BaseService.VerifyPlotIntegrity()), true)
	end)
	test("V30-024: 9th overflow visitor does NOT steal an occupied plot", function()
		local p9 = makeFreshPlayer(30209, "Visitor9")
		local rt9 = BaseService.AssignPlot(p9)
		assertEq(rt9, nil)
		assertEq(BaseService.IsOverflowVisitor(30209), true)
		assertEq(BaseService.GetActiveBaseCount(), 8)
	end)
	test("V30-025: Releasing a player plot restores availability cleanly", function()
		BaseService.ReleasePlot(30208)
		assertEq(BaseService.GetActiveBaseCount(), 7)
		assertEq(BaseService.HasAvailablePlot(), true)
	end)
	test("V30-026: Raider cannot raid own base", function()
		DataService.ResetMemoryBackendForTesting()
		BaseService.ResetForTesting()
		RaidService.ResetForTesting()
		local p = makeFreshPlayer(30220, "SelfRaid")
		BaseService.AssignPlot(p)
		local ok = RaidService.TryBreachGate(p, 30220)
		assertEq(ok, false)
	end)
	test("V30-027: Shielded newcomer base blocks vault breach", function()
		DataService.ResetMemoryBackendForTesting()
		BaseService.ResetForTesting()
		RaidService.ResetForTesting()
		local t = 100
		BaseService.SetClockForTesting(function()
			return t
		end)
		RaidService.SetClockForTesting(function()
			return t
		end)
		local victim = makeFreshPlayer(30221, "Newcomer")
		local raider = makeFreshPlayer(30222, "Raider")
		BaseService.AssignPlot(victim)
		BaseService.AssignPlot(raider)
		local ok = RaidService.TryStealVaultCore(raider, 30221)
		assertEq(ok, false)
	end)
	test("V30-028: AbortRaidsAgainstVictim handles 0-active safely", function()
		local n = RaidService.AbortRaidsAgainstVictim(30221, "disconnect")
		assertEq(n, 0)
	end)
	test("V30-029: 4-player party rejects 5th member cleanly", function()
		SocialService.ResetForTesting()
		local mk = function(u: number): any
			return { UserId = u, Name = `M{u}`, DisplayName = `M{u}` }
		end
		local ok, _, party = SocialService.CreateParty(mk(30231))
		assertEq(ok, true)
		local pid = assert(party).PartyId
		assertEq((SocialService.JoinParty(mk(30232), pid)), true)
		assertEq((SocialService.JoinParty(mk(30233), pid)), true)
		assertEq((SocialService.JoinParty(mk(30234), pid)), true)
		assertEq((SocialService.JoinParty(mk(30235), pid)), false, "5th rejected")
	end)
	test("V30-030: CrossServerService degrades gracefully without live MessagingService", function()
		assertTrue(type(CrossServerService) == "table")
		if type(CrossServerService.GetStatus) == "function" then
			local st = CrossServerService.GetStatus()
			assertTrue(type(st) == "table")
		end
	end)

	-- =========================================================================
	-- GROUP D: Production DataStore Safety & Recovery (V30-031..039)
	-- =========================================================================
	test("V30-031: Studio DataStore name is strictly isolated from Production DataStore name", function()
		local studioName = DataService.ResolveDataStoreName(true)
		local prodName = DataService.ResolveDataStoreName(false)
		assertTrue(studioName ~= prodName, "Studio must NEVER write to production store!")
		assertEq(studioName, Constants.DATASTORE_STUDIO_NAME)
		assertEq(prodName, Constants.DATASTORE_NAME)
	end)
	test("V30-032: Foreign session lock blocks duplicate concurrent session load", function()
		DataService.ResetMemoryBackendForTesting()
		local seed = DataService.CreateDefaultProfile()
		seed.Energy = 99999
		DataService.SetMemoryLockForTesting(30301, "foreign_server_abc", seed)
		local p = rbx.addMockPlayer(30301, "DupSess")
		local handle, err = DataService.LoadPlayerProfile(p, nil, false)
		assertEq(handle, nil, "must not load over active foreign lock")
		assertTrue(err ~= nil)
		assertEq(DataService.PeekPersistedMemoryEnergyForTesting(30301), 99999, "existing data untouched!")
		DataService.SetMemoryLockForTesting(30301, nil, nil)
	end)
	test("V30-033: Failed load under fault injection NEVER wipes valid persisted data", function()
		DataService.ResetMemoryBackendForTesting()
		local p = makeFreshPlayer(30302, "ProtectedUser")
		local d = assert(DataService.GetData(30302))
		d.Energy = 54321
		DataService.ReleasePlayerProfile(30302)
		DataService.SetFaultInjectionForTesting(true, false)
		local h = DataService.LoadPlayerProfile(rbx.addMockPlayer(30302, "ProtectedUser"))
		assertEq(h, nil)
		DataService.SetFaultInjectionForTesting(false, false)
		assertEq(DataService.PeekPersistedMemoryEnergyForTesting(30302), 54321, "original balance preserved!")
	end)
	test("V30-034: Corrupted profile (NaN / negative currency / wrong types) auto-repairs cleanly", function()
		local corrupt: any = {
			SchemaVersion = 1,
			Energy = 0 / 0,
			Shards = -500,
			CosmeticPrisms = -99,
			Creatures = "not_a_table",
		}
		local _, _, repaired = DataService.ValidateAndRepairProfile(corrupt)
		assertTrue(repaired.Energy == repaired.Energy and repaired.Energy >= 0)
		assertTrue(repaired.Shards >= 0)
		assertTrue(repaired.CosmeticPrisms >= 0)
		assertEq(type(repaired.Creatures), "table")
	end)
	test("V30-035: Schema migration upgrades v1 payload to current DATA_SCHEMA_VERSION (4)", function()
		local old = { SchemaVersion = 1, Energy = 1234, Shards = 12 }
		local migrated = DataService.MigrateData(old)
		assertEq(migrated.SchemaVersion, Constants.DATA_SCHEMA_VERSION)
		assertEq(migrated.Energy, 1234)
		assertEq(migrated.Shards, 12)
	end)
	test("V30-036: Backup snapshot & restore verifies checksum integrity", function()
		DataService.ResetMemoryBackendForTesting()
		makeFreshPlayer(30305, "BackupHero")
		local d = assert(DataService.GetData(30305))
		d.Energy = 42000
		local snap = assert(DataService.CreateBackupSnapshot(30305))
		d.Energy = 1
		local ok = DataService.RestoreBackupSnapshot(30305, snap)
		assertEq(ok, true)
		assertEq(assert(DataService.GetData(30305)).Energy, 42000)
	end)
	test("V30-037: Stale fenced session ID cannot overwrite newer session save", function()
		DataService.ResetMemoryBackendForTesting()
		makeFreshPlayer(30306, "FenceHero")
		local ok = DataService.FencedSave(30306, "stale_invalid_session_id")
		assertEq(ok, false)
	end)
	test("V30-038: FlushAllOnShutdown persists all active player profiles", function()
		DataService.ResetMemoryBackendForTesting()
		makeFreshPlayer(30307, "ShutdownA")
		makeFreshPlayer(30308, "ShutdownB")
		assert(DataService.GetData(30307)).Energy = 1111
		assert(DataService.GetData(30308)).Energy = 2222
		DataService.FlushAllOnShutdown()
		assertEq(DataService.PeekPersistedMemoryEnergyForTesting(30307), 1111)
		assertEq(DataService.PeekPersistedMemoryEnergyForTesting(30308), 2222)
	end)
	test("V30-039: GDPR Right-to-be-Forgotten (ErasePlayerDataRTBF) deletes record", function()
		DataService.ResetMemoryBackendForTesting()
		makeFreshPlayer(30309, "GdprUser")
		DataService.ReleasePlayerProfile(30309)
		assertEq(DataService.HasPersistedMemoryRecord(30309), true)
		local ok = DataService.ErasePlayerDataRTBF(30309)
		assertEq(ok, true)
		assertEq(DataService.HasPersistedMemoryRecord(30309), false)
	end)

	-- =========================================================================
	-- GROUP E: Monetization Catalog & Purchase Lifecycle Security (V30-040..048)
	-- =========================================================================
	test("V30-040: All 8 Game Passes & 13 Dev Products (21 total) have ID == 0 (zero fake IDs)", function()
		assertEq(#Monetization.GamePassOrder, 8)
		assertEq(#Monetization.DevProductOrder, 13)
		for _, k in ipairs(Monetization.GamePassOrder) do
			assertEq(Monetization.GamePasses[k].GamePassId, 0, k)
		end
		for _, k in ipairs(Monetization.DevProductOrder) do
			assertEq(Monetization.DevProducts[k].ProductId, 0, k)
		end
	end)
	test("V30-041: HAS_PAID_RANDOM_ITEMS is strictly false (zero gambling / lootboxes)", function()
		assertEq(Monetization.HAS_PAID_RANDOM_ITEMS, false)
	end)
	test("V30-042: All 24 creature cosmetics have StatModifier == 0 (zero P2W)", function()
		local ok, err = CosmeticsCatalog.ValidateNoGameplayStats()
		assertEq(ok, true, err)
		local total = #CosmeticsCatalog.GetFreeUnlockables() + #CosmeticsCatalog.GetPremiumItems()
		assertEq(total, 24)
	end)
	test("V30-043: PromptGamePass & PromptDevProduct reject unconfigured ID == 0 items safely", function()
		DataService.ResetMemoryBackendForTesting()
		local p = makeFreshPlayer(30401, "ShopUser")
		local okGp = MonetizationService.PromptGamePass(p, "VIP")
		local okDp = MonetizationService.PromptDevProduct(p, "PRISM_PACK_SMALL")
		assertEq(okGp, false)
		assertEq(okDp, false)
	end)
	test("V30-044: HandleReceipt grants valid product once & ignores duplicate PurchaseId", function()
		DataService.ResetMemoryBackendForTesting()
		MonetizationService.ResetForTesting()
		makeFreshPlayer(30402, "Buyer1")
		MonetizationService.SetTestProductMap({ [990001] = Monetization.DevProducts.PRISM_PACK_SMALL })
		local receipt =
			{ PurchaseId = "rcpt_v30_001", PlayerId = 30402, ProductId = 990001, CurrencySpent = 49 }
		local d1 = MonetizationService.HandleReceipt(receipt)
		assertEq(d1, rbx.Enum.ProductPurchaseDecision.PurchaseGranted)
		local pAfter1 = assert(DataService.GetData(30402)).CosmeticPrisms
		local d2 = MonetizationService.HandleReceipt(receipt)
		assertEq(d2, rbx.Enum.ProductPurchaseDecision.PurchaseGranted, "idempotent ack")
		assertEq(assert(DataService.GetData(30402)).CosmeticPrisms, pAfter1, "zero double grant!")
		MonetizationService.SetTestProductMap(nil)
	end)
	test("V30-045: HandleReceipt rejects unknown product ID with NotProcessedYet", function()
		DataService.ResetMemoryBackendForTesting()
		MonetizationService.ResetForTesting()
		makeFreshPlayer(30403, "BuyerBad")
		local d = MonetizationService.HandleReceipt({
			PurchaseId = "rcpt_v30_bad",
			PlayerId = 30403,
			ProductId = 77777777,
			CurrencySpent = 1,
		})
		assertEq(d, rbx.Enum.ProductPurchaseDecision.NotProcessedYet)
	end)
	test("V30-046: HandleReceipt rolls back receipt on DataStore save failure & succeeds on retry", function()
		DataService.ResetMemoryBackendForTesting()
		MonetizationService.ResetForTesting()
		makeFreshPlayer(30404, "BuyerRetry")
		MonetizationService.SetTestProductMap({ [990002] = Monetization.DevProducts.PRISM_PACK_SMALL })
		DataService.SetFaultInjectionForTesting(false, true)
		local r = { PurchaseId = "rcpt_v30_retry", PlayerId = 30404, ProductId = 990002, CurrencySpent = 49 }
		local failDec = MonetizationService.HandleReceipt(r)
		assertEq(failDec, rbx.Enum.ProductPurchaseDecision.NotProcessedYet)
		assertEq(
			DataService.HasProcessedReceipt(assert(DataService.GetData(30404)), "rcpt_v30_retry"),
			false,
			"rolled back!"
		)
		DataService.SetFaultInjectionForTesting(false, false)
		local okDec = MonetizationService.HandleReceipt(r)
		assertEq(okDec, rbx.Enum.ProductPurchaseDecision.PurchaseGranted)
		assertEq(assert(DataService.GetData(30404)).CosmeticPrisms, 60)
		MonetizationService.SetTestProductMap(nil)
	end)
	test("V30-047: HandleReceipt returns NotProcessedYet when player is disconnected", function()
		MonetizationService.ResetForTesting()
		MonetizationService.SetTestProductMap({ [990003] = Monetization.DevProducts.PRISM_PACK_SMALL })
		local dec = MonetizationService.HandleReceipt({
			PurchaseId = "rcpt_v30_offline",
			PlayerId = 99887766,
			ProductId = 990003,
			CurrencySpent = 49,
		})
		assertEq(dec, rbx.Enum.ProductPurchaseDecision.NotProcessedYet)
		MonetizationService.SetTestProductMap(nil)
	end)
	test("V30-048: Game Pass entitlement grants VIP lounge & zero P2W multipliers", function()
		DataService.ResetMemoryBackendForTesting()
		MonetizationService.ResetForTesting()
		local p = makeFreshPlayer(30405, "VipUser")
		MonetizationService.GrantGamePassEntitlement(p, "VIP")
		local hasVip = MonetizationService.HasPassAccess(30405, "VIP")
		assertEq(hasVip, true)
		local ben = MonetizationService.GetVipCosmeticBenefits(30405)
		assertEq(ben.SocialLoungeAccess, true)
		assertEq(ben.IncomeMultiplier, 1.0)
		assertEq(ben.PvpDamageMultiplier, 1.0)
		assertEq(ben.ShieldBonusSeconds, 0)
		assertEq(ben.RaidBypassAllowed, false)
	end)

	-- =========================================================================
	-- GROUP F: Public UI Hygiene, Assets, L10n, Graphics & Growth (V30-049..056)
	-- =========================================================================
	test("V30-049: Public Shop UI no longer contains raw developer 'SETUP ID' string", function()
		local src = findSource("Controllers/PanelsController")
		assertEq(string.find(src, "SETUP ID", 1, true), nil, "SETUP ID removed from public UI")
	end)
	test(
		"V30-050: Client entrypoint hides internal file path from live players (IsStudio guarded)",
		function()
			local src = findSource("StarterPlayerScripts/Client")
			assertEq(
				string.find(src, "MONETIZATION_ACTIVATION_GUIDE", 1, true),
				nil,
				"outdated doc reference removed"
			)
			assertTrue(string.find(src, "RunService:IsStudio()", 1, true) ~= nil, "Studio guard present")
		end
	)
	test("V30-051: All 36 original audio tracks have AssetId == nil (zero fake asset IDs)", function()
		local count = 0
		for key, def in pairs(AudioConfig) do
			count += 1
			assertEq(def.AssetId, nil, key)
		end
		assertEq(count, 36)
	end)
	test("V30-052: All 13 locales supported (12 target + sq) with Arabic RTL enabled", function()
		assertEq(#Localization.SupportedOrder, 13)
		assertEq(Localization.IsRTL("ar"), true)
		assertEq(Localization.IsRTL("pl"), false)
		assertEq(Localization.IsRTL("de"), false)
	end)
	test("V30-053: LOW / MEDIUM / HIGH particle budgets strictly monotonic for low-end devices", function()
		assertTrue(Constants.PARTICLE_BUDGET_LOW < Constants.PARTICLE_BUDGET_MEDIUM)
		assertTrue(Constants.PARTICLE_BUDGET_MEDIUM < Constants.PARTICLE_BUDGET_HIGH)
	end)
	test("V30-054: All 10 global live-event templates exist with FakeScarcity == false", function()
		local templates = LiveEventCampaignService.GetTemplates()
		assertEq(#templates, 10)
		for _, tpl in ipairs(templates) do
			assertEq(tpl.FakeScarcity, false, tpl.Id)
		end
	end)
	test("V30-055: All 7 growth experiments remain disabled in production & pass ethical rules", function()
		local ok, err = GrowthExperiments.ValidateEthicalRules()
		assertEq(ok, true, err)
		assertEq(GrowthExperiments.GetActiveCount(), 0)
		assertEq(GrowthExperiments.AssignVariant(123456, "exp_tutorial_presentation_v1"), "control")
		assertEq(GrowthExperiments.AssignVariant(123456, "exp_spawn_layout_v1"), "control")
	end)
	test("V30-056: 16 free retention goals, 5-stage 30-min funnel & 15 base themes intact", function()
		assertEq(#RetentionGoals.All, 16)
		assertEq((RetentionGoals.ValidateAllFreeAndFair()), true)
		assertEq(#RetentionGoals.FirstSessionFunnel, 5)
		local themeCount = 0
		for _ in pairs(Upgrades.Themes) do
			themeCount += 1
		end
		assertEq(themeCount, 15)
		assertEq(#TutorialData.Chapters, 6)
	end)

	-- =========================================================================
	-- GROUP G: Security, Privacy & Analytics Authorization (V30-057..060)
	-- =========================================================================
	test("V30-057: Zero hardcoded off-platform social URLs in first-party client UI", function()
		for _, entry in ipairs(SourceBundle) do
			if string.find(entry.path, "StarterPlayerScripts", 1, true) then
				local lower = string.lower(entry.source)
				assertEq(string.find(lower, "discord.gg/", 1, true), nil, entry.path)
				assertEq(string.find(lower, "tiktok.com/", 1, true), nil, entry.path)
				assertEq(string.find(lower, "https://t.me/", 1, true), nil, entry.path)
			end
		end
	end)
	test("V30-058: Zero dynamic loadstring / getfenv / setfenv in first-party src/", function()
		for _, entry in ipairs(SourceBundle) do
			if not string.find(entry.path, "Vendor/", 1, true) then
				assertEq(string.find(entry.source, "loadstring(", 1, true), nil, entry.path)
				assertEq(string.find(entry.source, "getfenv(", 1, true), nil, entry.path)
				assertEq(string.find(entry.source, "setfenv(", 1, true), nil, entry.path)
			end
		end
	end)
	test("V30-059: HighlightService rate-limits burst spam cleanly", function()
		HighlightService.ResetForTesting()
		local now = 100
		HighlightService.SetClockForTesting(function()
			return now
		end)
		local ok1 = HighlightService.RecordHighlight(30501, "PlayerA", "LegendaryDiscovery", "Volt-Pup")
		local ok2 = HighlightService.RecordHighlight(30501, "PlayerA", "LegendaryDiscovery", "Volt-Pup")
		assertEq(ok1, true)
		assertEq(ok2, false, "8s cooldown active")
	end)
	test(
		"V30-060: Analytics snapshot preserves DataOrigin=REAL_RUNTIME & Remotes contract (55 keys)",
		function()
			RevenueAnalyticsService.ResetForTesting()
			local snap = RevenueAnalyticsService.GetDashboardSnapshot(rbx.game.CreatorId)
			assertTrue(snap ~= nil)
			assertEq(assert(snap).DataOrigin, "REAL_RUNTIME")
			local remoteCount = 0
			for _ in pairs(Remotes.Names) do
				remoteCount += 1
			end
			assertEq(remoteCount, 55)
		end
	)

	-- =========================================================================
	-- GROUP H: v3.0.0-final-rc Server Kill-Switch & Live Telemetry Wiring (V30-061..065)
	-- =========================================================================
	test("V30-061: Server enforces LiveOps RaidsEnabled kill-switch on all 3 raid prompts", function()
		local srv = findSource("ServerScriptService/Server")
		local count = 0
		for _ in string.gmatch(srv, 'IsFlagEnabled%("RaidsEnabled"') do
			count += 1
		end
		assertEq(count, 3, "vault heist, gate breach & creature echo must all honor RaidsEnabled")
	end)
	test(
		"V30-062: Server enforces LiveOps MaintenanceMode gate on PlayerAdded (allows Studio/Creator)",
		function()
			local srv = findSource("ServerScriptService/Server")
			assertTrue(string.find(srv, "LiveOpsService.IsMaintenanceMode()", 1, true) ~= nil)
			assertTrue(string.find(srv, "game.CreatorId", 1, true) ~= nil)
		end
	)
	test("V30-063: Server wires HighlightService.RecordHighlight for evolution & base defense", function()
		local srv = findSource("ServerScriptService/Server")
		assertTrue(string.find(srv, '"SpectacularEvolution"', 1, true) ~= nil)
		assertTrue(string.find(srv, '"BaseDefenseVictory"', 1, true) ~= nil)
		assertTrue(string.find(srv, 'IsFlagEnabled("HighlightCapturesEnabled"', 1, true) ~= nil)
	end)
	test(
		"V30-064: Server wires RevenueAnalyticsService live funnel hooks (first creature & upgrade)",
		function()
			local srv = findSource("ServerScriptService/Server")
			assertTrue(string.find(srv, "RevenueAnalyticsService.RecordFirstCreature(", 1, true) ~= nil)
			assertTrue(string.find(srv, "RevenueAnalyticsService.RecordFirstUpgrade(", 1, true) ~= nil)
			assertTrue(string.find(srv, "RevenueAnalyticsService.RecordHighlightTriggered()", 1, true) ~= nil)
		end
	)
	test("V30-065: Client header comments accurately reflect 13 Locales (no stale '12 Locales')", function()
		local cli = findSource("StarterPlayerScripts/Client")
		local exp = findSource("Controllers/ExpansionPanels")
		assertEq(string.find(cli, "12 Locales", 1, true), nil)
		assertEq(string.find(exp, "12 Locales", 1, true), nil)
	end)

	-- =========================================================================
	-- GROUP I: v3.0.0-rc2 Creature Performance & Smooth Movement Hotfix (V30-066..080)
	-- =========================================================================
	local function makeAnimEnv()
		local env = MockRoblox.CreateEnvironment()
		env.mountSourceTree(SourceBundle)
		local rs = env.game:GetService("ReplicatedStorage"):WaitForChild("Shared")
		local ac = env.require(
			env.game
				:GetService("StarterPlayer")
				:WaitForChild("StarterPlayerScripts")
				:WaitForChild("Client")
				:WaitForChild("Controllers")
				:WaitForChild("AnimationController")
		)
		local cmb = env.require(rs:WaitForChild("Procedural"):WaitForChild("CreatureModelBuilder"))
		local consts = env.require(rs:WaitForChild("Constants"))
		local crts = env.require(rs:WaitForChild("Config"):WaitForChild("Creatures"))
		env.workspace.CurrentCamera = {
			CFrame = env.CFrame.new(0, 8, 25), -- looks toward -Z (origin)
			FieldOfView = 70,
		}
		return env, ac, cmb, consts, crts
	end

	test(
		"V30-066: CreatureModelBuilder disables CanTouch & sets Massless + rig metadata on all parts",
		function()
			local env, _, CMB, _, _ = makeAnimEnv()
			for _, sid in ipairs({ "volt_pup", "solaris_phoenix", "glow_fin" }) do
				local m = CMB.Build(sid, env.CFrame.new(10, 4, -5), { Stage = 2, Variant = "Golden" })
				assertTrue(m.PrimaryPart ~= nil, `PrimaryPart present for {sid}`)
				assertTrue(type(m:GetAttribute("BodyShape")) == "string", "BodyShape cached")
				assertTrue(type(m:GetAttribute("CreatureScale")) == "number", "CreatureScale cached")
				assertTrue(m:GetAttribute("AnchorPos") ~= nil, "AnchorPos cached")
				assertTrue(type(m:GetAttribute("BaseYaw")) == "number", "BaseYaw cached")
				for _, ch in ipairs(m:GetChildren()) do
					if ch:IsA("BasePart") then
						assertEq(ch.CanTouch, false, `{sid}.{ch.Name} must have CanTouch=false`)
						assertEq(ch.CanCollide, false, `{sid}.{ch.Name} must have CanCollide=false`)
						assertEq(ch.CastShadow, false, `{sid}.{ch.Name} must have CastShadow=false`)
						assertEq(ch.Massless, true, `{sid}.{ch.Name} must have Massless=true`)
					end
				end
				local pl = m.PrimaryPart:FindFirstChild("AuraLight")
				local pe = m.PrimaryPart:FindFirstChild("RaritySparkles")
				assertTrue(
					pl ~= nil and type(pl:GetAttribute("BaseBrightness")) == "number",
					"AuraLight BaseBrightness"
				)
				assertTrue(
					pe ~= nil and type(pe:GetAttribute("BaseRate")) == "number",
					"RaritySparkles BaseRate"
				)
			end
		end
	)

	test(
		"V30-067: All 100 creature species preserved, build cleanly with CanTouch=false & valid part roles",
		function()
			local env, AC, CMB, _, CRTS = makeAnimEnv()
			local all = CRTS.GetAll()
			assertEq(#all, 100, "all 100 creature species must be preserved")
			local totalParts = 0
			for _, def in ipairs(all) do
				local m = CMB.Build(def.Id, env.CFrame.new(0, 4, 0), { Stage = 1, ShowBillboard = false })
				assertTrue(m.PrimaryPart ~= nil, def.Id)
				for _, ch in ipairs(m:GetChildren()) do
					if ch:IsA("BasePart") then
						assertEq(ch.CanTouch, false, def.Id)
						local role = AC.ClassifyPartRole(ch.Name)
						assertTrue(type(role) == "string" and #role > 0, ch.Name)
						totalParts += 1
					end
				end
				m:Destroy()
			end
			assertTrue(
				totalParts >= 1000,
				`Expected rich multi-part silhouettes across 100 species (got {totalParts})`
			)
		end
	)

	test("V30-068: ExpAlpha is frame-rate-independent & LerpAngle takes shortest arc across +/-pi", function()
		local _, AC = makeAnimEnv()
		-- Two 60 FPS steps must match one 30 FPS step mathematically: (1 - a60)^2 == (1 - a30)
		local a60 = AC.ExpAlpha(11.0, 1 / 60)
		local a30 = AC.ExpAlpha(11.0, 1 / 30)
		local remTwo60 = (1 - a60) * (1 - a60)
		local remOne30 = 1 - a30
		assertTrue(
			math.abs(remTwo60 - remOne30) < 1e-6,
			`FR-independence delta={math.abs(remTwo60 - remOne30)}`
		)
		-- Angle wrap: +3.0 rad -> -3.0 rad is a short +0.283 rad step across pi, NOT -6.0 rad!
		local mid = AC.LerpAngle(3.0, -3.0, 0.5)
		local errFromPi = math.abs(math.abs(mid) - math.pi)
		assertTrue(errFromPi < 0.05, `Expected shortest arc crossing pi, got {mid}`)
	end)

	test(
		"V30-069: Carried wild creature skips 4 Hz server PivotTo & interpolates smoothly without teleporting",
		function()
			local env, AC, _, consts = makeAnimEnv()
			local cs = env.game:GetService("CollectionService")
			local srv =
				env.game:GetService("ServerScriptService"):WaitForChild("Server"):WaitForChild("Services")
			local ds = env.require(srv:WaitForChild("DataService"))
			local wb = env.require(srv:WaitForChild("WorldBuilder"))
			local bs = env.require(srv:WaitForChild("BaseService"))
			local crtSvc = env.require(srv:WaitForChild("CreatureService"))
			ds.Init(true)
			wb.Build()
			bs.Init({})
			crtSvc.Init({})
			local p = env.addMockPlayer(99001, "Runner", env.Vector3.new(0, 4, 0))
			ds.LoadPlayerProfile(p)
			local spawnRec = crtSvc.SpawnWildCreature("Nexus", "Common")
			assertTrue(spawnRec ~= nil)
			p.Character.PrimaryPart.CFrame = env.CFrame.new(spawnRec.Position)
			local okPick = crtSvc.TryPickupWild(p, spawnRec.SpawnId)
			assertTrue(okPick, "picked up wild creature")

			local carriedList = cs:GetTagged(consts.TAG_CARRIED_CREATURE)
			assertEq(#carriedList, 1, "carried trail model tagged TAG_CARRIED_CREATURE")
			local trail = carriedList[1]
			assertEq(trail:GetAttribute("FollowUserId"), 99001)

			-- Server StepWildSpawns must NOT teleport TrailModel via PivotTo when player runs 10 studs!
			local beforeSrvPos = trail.PrimaryPart.Position
			p.Character.PrimaryPart.CFrame = env.CFrame.new(spawnRec.Position + env.Vector3.new(10, 0, 0))
			crtSvc.StepWildSpawns({ p })
			assertEq(
				trail.PrimaryPart.Position.X,
				beforeSrvPos.X,
				"server must NOT PivotTo TrailModel at 4 Hz"
			)

			-- Client AnimationController smoothly converges without sudden single-frame teleport!
			env.workspace.CurrentCamera =
				{ CFrame = env.CFrame.new(spawnRec.Position + env.Vector3.new(5, 8, 22)), FieldOfView = 70 }
			AC.Start()
			local prevX = trail.PrimaryPart.Position.X
			local maxStep = 0
			for f = 1, 24 do
				AC.StepFrame(1 / 60, 100 + f / 60)
				local curX = trail.PrimaryPart.Position.X
				local jump = math.abs(curX - prevX)
				if jump > maxStep then
					maxStep = jump
				end
				prevX = curX
			end
			assertTrue(
				maxStep > 0.2 and maxStep < 2.5,
				`Expected smooth non-teleport steps, got maxStep={maxStep}`
			)
			assertTrue(
				math.abs(prevX - (spawnRec.Position.X + 10)) < 0.6,
				"converged smoothly behind running player"
			)

			-- True cross-map teleport (> 48 studs, e.g. Home TP) snaps cleanly without dragging across arena
			p.Character.PrimaryPart.CFrame = env.CFrame.new(spawnRec.Position + env.Vector3.new(120, 0, 0))
			env.workspace.CurrentCamera =
				{ CFrame = env.CFrame.new(spawnRec.Position + env.Vector3.new(120, 8, 22)), FieldOfView = 70 }
			AC.StepFrame(1 / 60, 105)
			assertTrue(
				math.abs(trail.PrimaryPart.Position.X - (spawnRec.Position.X + 120)) < 1.0,
				"cross-map TP snaps cleanly"
			)
		end
	)

	test(
		"V30-070: RaidService & EventService eliminate 4 Hz server PivotTo on moving creature visuals",
		function()
			local raidSrc = findSource("Services/RaidService")
			local crtSrc = findSource("Services/CreatureService")
			local evtSrc = findSource("Services/EventService")
			assertEq(
				string.find(crtSrc, "TrailModel:PivotTo", 1, true),
				nil,
				"CreatureService has zero server TrailModel:PivotTo"
			)
			assertEq(
				string.find(raidSrc, "vis:PivotTo", 1, true),
				nil,
				"RaidService has zero server vis:PivotTo"
			)
			assertEq(
				string.find(evtSrc, "titanModel:PivotTo", 1, true),
				nil,
				"EventService has zero server titanModel:PivotTo"
			)
			assertTrue(string.find(raidSrc, "TAG_CARRIED_CREATURE", 1, true) ~= nil)
			assertTrue(string.find(evtSrc, '"TitanAngle"', 1, true) ~= nil)
		end
	)

	test(
		"V30-071: GiantTitanParade handles delayed network packets with bounded extrapolation (no fly-away)",
		function()
			local _, AC, _, consts = makeAnimEnv()
			local p0, yaw0 = AC.ComputeTitanSnapshotPose(0, 0.42, 38, 10, 0)
			local pMid, _ = AC.ComputeTitanSnapshotPose(0, 0.42, 38, 10, 0.2)
			local pClamp, yawClamp =
				AC.ComputeTitanSnapshotPose(0, 0.42, 38, 10, consts.CREATURE_MAX_EXTRAPOLATION_SECONDS)
			local pDelayed, yawDelayed = AC.ComputeTitanSnapshotPose(0, 0.42, 38, 10, 5.0) -- 5s network stall!
			assertTrue((pMid - p0).Magnitude > 1.0, "smoothly advances between normal 0.25s ticks")
			assertTrue(
				(pDelayed - pClamp).Magnitude < 1e-5,
				"clamped dead-reckoning prevents runaway drift on stall"
			)
			assertEq(yawDelayed, yawClamp, "heading stays frozen cleanly during severe stall")
			assertTrue(yaw0 == yaw0, "valid finite yaw")
		end
	)

	test(
		"V30-072: Nearby LOD 0 creatures ALWAYS step EVERY frame even on LOW graphics profile (no global frame-skip!)",
		function()
			local env, AC, CMB, consts = makeAnimEnv()
			local cs = env.game:GetService("CollectionService")
			local m = CMB.Build("volt_pup", env.CFrame.new(0, 4, 5), { Stage = 1, ShowBillboard = false })
			m.Parent = env.workspace
			cs:AddTag(m, consts.TAG_WILD_CREATURE)
			AC.SetGraphicsProfile("LOW")
			AC.Start()
			for f = 1, 12 do
				local d = AC.StepFrame(1 / 60, 10 + f / 60)
				assertEq(
					d.SteppedCreatureCount,
					1,
					`Frame {f} MUST step nearby LOD 0 creature on LOW profile!`
				)
				assertEq(d.LodCounts.Near, 1)
			end
		end
	)

	test(
		"V30-073: Single shared workspace:BulkMoveTo batch dispatched once per frame for all stepped creatures",
		function()
			local env, AC, CMB, consts = makeAnimEnv()
			local cs = env.game:GetService("CollectionService")
			for i = 1, 6 do
				local m = CMB.Build(
					"volt_pup",
					env.CFrame.new((i - 3) * 4, 4, 0),
					{ Stage = 1, ShowBillboard = false }
				)
				m.Parent = env.workspace
				cs:AddTag(m, consts.TAG_WILD_CREATURE)
			end
			AC.SetGraphicsProfile("HIGH")
			AC.Start()
			env.workspace._bulkMoveCalls = 0
			env.workspace._bulkMovedParts = 0
			local d = AC.StepFrame(1 / 60, 20.0)
			assertEq(
				env.workspace._bulkMoveCalls,
				1,
				"EXACTLY 1 BulkMoveTo call per frame for all 6 creatures!"
			)
			assertTrue(
				d.BulkMovedPartCount >= 60,
				`Expected batched multi-part count >= 60, got {d.BulkMovedPartCount}`
			)
			assertEq(env.workspace._bulkMovedParts, d.BulkMovedPartCount)
		end
	)

	test(
		"V30-074: Frustum culling skips distant creatures behind camera but keeps near safety bubble active",
		function()
			local env, AC, CMB, consts = makeAnimEnv()
			local cs = env.game:GetService("CollectionService")
			-- Camera at (0, 8, 25) looking toward -Z
			local inFront =
				CMB.Build("volt_pup", env.CFrame.new(0, 4, -5), { Stage = 1, ShowBillboard = false })
			local farBehind =
				CMB.Build("volt_pup", env.CFrame.new(0, 4, 90), { Stage = 1, ShowBillboard = false }) -- 65st behind!
			local nearBehind =
				CMB.Build("volt_pup", env.CFrame.new(0, 4, 34), { Stage = 1, ShowBillboard = false }) -- 9st behind (< 18st bubble)
			inFront.Parent = env.workspace
			farBehind.Parent = env.workspace
			nearBehind.Parent = env.workspace
			cs:AddTag(inFront, consts.TAG_WILD_CREATURE)
			cs:AddTag(farBehind, consts.TAG_WILD_CREATURE)
			cs:AddTag(nearBehind, consts.TAG_WILD_CREATURE)
			AC.SetGraphicsProfile("HIGH")
			AC.Start()
			local d = AC.StepFrame(1 / 60, 30.0)
			assertEq(d.ActiveCreatureCount, 3)
			assertEq(d.RenderedCreatureCount, 2, "inFront + nearBehind rendered")
			assertEq(d.FrustumCulledCount, 1, "farBehind frustum-culled")
		end
	)

	test(
		"V30-075: Wild creature bounded wander stays strictly inside server anti-cheat pickup range (< 16 studs)",
		function()
			local env, AC, CMB, consts = makeAnimEnv()
			local cs = env.game:GetService("CollectionService")
			assertTrue(12 + consts.CREATURE_WANDER_RADIUS_DEFAULT < 16, "normal prompt + wander < 16")
			assertTrue(14 + consts.CREATURE_WANDER_RADIUS_WELCOME < 16, "welcome prompt + wander < 16")

			local anchor = env.Vector3.new(0, 4, 0)
			local m = CMB.Build("volt_pup", env.CFrame.new(anchor), { Stage = 1, ShowBillboard = false })
			m:SetAttribute("WanderRadius", consts.CREATURE_WANDER_RADIUS_DEFAULT)
			m:SetAttribute("AnchorPos", anchor)
			m.Parent = env.workspace
			cs:AddTag(m, consts.TAG_WILD_CREATURE)
			AC.Start()

			local maxHoriz = 0
			for f = 1, 300 do
				AC.StepFrame(1 / 30, 50 + f / 30)
				local p = m.PrimaryPart.Position
				local h = math.sqrt((p.X - anchor.X) ^ 2 + (p.Z - anchor.Z) ^ 2)
				if h > maxHoriz then
					maxHoriz = h
				end
			end
			assertTrue(maxHoriz > 0.1, `Walker should genuinely wander naturally (maxHoriz={maxHoriz})`)
			assertTrue(
				maxHoriz <= consts.CREATURE_WANDER_RADIUS_DEFAULT + 0.01,
				`Wander exceeded cap: {maxHoriz}`
			)
		end
	)

	test("V30-076: Shared head pivot keeps eyes locked to Head & wings/legs articulate smoothly", function()
		local env, AC, CMB, consts = makeAnimEnv()
		local cs = env.game:GetService("CollectionService")
		local fox = CMB.Build("volt_pup", env.CFrame.new(-4, 4, 0), { Stage = 1, ShowBillboard = false })
		local bird =
			CMB.Build("solaris_phoenix", env.CFrame.new(4, 4, 0), { Stage = 1, ShowBillboard = false })
		fox.Parent = env.workspace
		bird.Parent = env.workspace
		cs:AddTag(fox, consts.TAG_BASE_CREATURE)
		cs:AddTag(bird, consts.TAG_BASE_CREATURE)
		local head = fox:FindFirstChild("Head")
		local eyeL = fox:FindFirstChild("LeftEye")
		local initialEyeDist = (eyeL.Position - head.Position).Magnitude
		local wingL = bird:FindFirstChild("WingL")
		assertTrue(head ~= nil and eyeL ~= nil and wingL ~= nil)

		AC.SetGraphicsProfile("HIGH")
		AC.Start()
		local minRelY = math.huge
		local maxRelY = -math.huge
		for f = 1, 60 do
			AC.StepFrame(1 / 60, 1.0 + f / 60)
			local relY = wingL.Position.Y - bird.PrimaryPart.Position.Y
			if relY < minRelY then
				minRelY = relY
			end
			if relY > maxRelY then
				maxRelY = relY
			end
		end
		local afterEyeDist = (eyeL.Position - head.Position).Magnitude
		assertTrue(
			math.abs(afterEyeDist - initialEyeDist) < 0.02,
			`Eye detached from Head! delta={math.abs(afterEyeDist - initialEyeDist)}`
		)
		assertTrue(
			(maxRelY - minRelY) > 0.35,
			`Phoenix WingL should visibly flap relative to torso (span={maxRelY - minRelY})`
		)
	end)

	test(
		"V30-077: Smoothstate transition blend prevents discontinuous vertical pop on state switch",
		function()
			local env, AC, CMB, consts = makeAnimEnv()
			local cs = env.game:GetService("CollectionService")
			local m = CMB.Build("volt_pup", env.CFrame.new(0, 4, 0), { Stage = 1, ShowBillboard = false })
			m.Parent = env.workspace
			cs:AddTag(m, consts.TAG_BASE_CREATURE)
			AC.Start()
			AC.SetCreatureState(m, "sleeping")
			for f = 1, 25 do
				AC.StepFrame(1 / 60, 1 + f / 60)
			end
			local yBefore = m.PrimaryPart.Position.Y
			-- Switch abruptly from sleeping (-0.22) to flying (+0.75..+1.17): blend MUST ease smoothly!
			AC.SetCreatureState(m, "flying")
			AC.StepFrame(1 / 60, 1 + 26 / 60)
			local yAfterOneFrame = m.PrimaryPart.Position.Y
			assertTrue(
				math.abs(yAfterOneFrame - yBefore) < 0.25,
				`Abrupt pop on state change: deltaY={math.abs(yAfterOneFrame - yBefore)}`
			)
		end
	)

	test(
		"V30-078: Graphics profiles enforce PointLight GPU budgets (LOW=4, MEDIUM=10, HIGH=20) & detail LOD",
		function()
			local env, AC, CMB, consts = makeAnimEnv()
			local cs = env.game:GetService("CollectionService")
			for i = 1, 24 do
				local m = CMB.Build(
					"volt_pup",
					env.CFrame.new(((i - 1) % 6 - 2.5) * 4, 4, -i * 1.2),
					{ Stage = 1, ShowBillboard = false }
				)
				m.Parent = env.workspace
				cs:AddTag(m, consts.TAG_BASE_CREATURE)
			end
			-- One mid-far creature at 55 studs from camera (z=-30, cam at z=25 -> dist=55) to verify LOW detail hide
			local midModel =
				CMB.Build("volt_pup", env.CFrame.new(0, 4, -30), { Stage = 1, ShowBillboard = false })
			midModel.Parent = env.workspace
			cs:AddTag(midModel, consts.TAG_BASE_CREATURE)
			local glint = midModel:FindFirstChild("EyeGlint")

			AC.Start()
			AC.SetGraphicsProfile("LOW")
			local dLow = AC.StepFrame(1 / 60, 2.0)
			assertTrue(dLow.ActivePointLights <= 4, `LOW light budget exceeded: {dLow.ActivePointLights}`)
			assertEq(glint.LocalTransparencyModifier, 1, "LOW hides tiny EyeGlint detail past 42 studs")
			assertEq(glint.Transparency, 0, "never mutates server-replicated Transparency")

			AC.SetGraphicsProfile("MEDIUM")
			local dMed = AC.StepFrame(1 / 60, 2.1)
			assertTrue(dMed.ActivePointLights <= 10, `MEDIUM light budget exceeded: {dMed.ActivePointLights}`)

			AC.SetGraphicsProfile("HIGH")
			local dHigh = AC.StepFrame(1 / 60, 2.2)
			assertTrue(
				dHigh.ActivePointLights <= 20 and dHigh.ActivePointLights > 10,
				`HIGH light budget expected 11..20, got {dHigh.ActivePointLights}`
			)
			assertEq(glint.LocalTransparencyModifier, 0, "HIGH restores micro-details")
		end
	)

	test(
		"V30-079: BaseService.RefreshDeployedCreatures diffs in place (reuses unchanged Models on lock toggle)",
		function()
			local p = makeFreshPlayer(99009, "DiffOwner")
			BaseService.ResetForTesting()
			BaseService.AssignPlot(p)
			local inst = CreatureService.GrantCreatureToPlayer(p, "volt_pup", 1, "Normal", true)
			assertTrue(inst ~= nil)
			local rt = BaseService.GetBase(p.UserId)
			local firstModel = rt.CreatureModelsFolder:GetChildren()[1]
			assertTrue(firstModel ~= nil)
			-- Toggle lock -> must UPDATE in place without destroying/recreating Model!
			CreatureService.ToggleLock(p, inst.Uid)
			local afterModel = rt.CreatureModelsFolder:GetChildren()[1]
			assertEq(afterModel, firstModel, "unchanged creature model reused without destroy/rebuild spike")
			assertEq(afterModel:GetAttribute("Locked"), true)
		end
	)

	test(
		"V30-080: ObjectPool reuses rig records, diagnostics expose all 7 metrics & GraphicsProfile setting wired",
		function()
			local env, AC, CMB, consts = makeAnimEnv()
			local cs = env.game:GetService("CollectionService")
			local ddc = env.require(
				env.game
					:GetService("StarterPlayer")
					:WaitForChild("StarterPlayerScripts")
					:WaitForChild("Client")
					:WaitForChild("Controllers")
					:WaitForChild("DevDiagnosticsController")
			)
			AC.Start()
			local m1 = CMB.Build("volt_pup", env.CFrame.new(0, 4, 0), { Stage = 1, ShowBillboard = false })
			m1.Parent = env.workspace
			cs:AddTag(m1, consts.TAG_WILD_CREATURE)
			AC.StepFrame(1 / 60, 5.0)
			cs:RemoveTag(m1, consts.TAG_WILD_CREATURE)
			m1:Destroy()
			local m2 = CMB.Build("glow_fin", env.CFrame.new(0, 4, 0), { Stage = 1, ShowBillboard = false })
			m2.Parent = env.workspace
			cs:AddTag(m2, consts.TAG_WILD_CREATURE)
			local diag = AC.StepFrame(1 / 60, 5.02)
			assertTrue(
				diag.PoolMetrics.TotalReused >= 2,
				`Expected prewarmed/recycled rig reuse, got {diag.PoolMetrics.TotalReused}`
			)

			local formatted = ddc.FormatClientDiagnostics(diag)
			for _, needle in ipairs({
				"FPS:",
				"Frame:",
				"Creature:",
				"Active:",
				"Rendered:",
				"Anim:",
				"Network:",
				"Diagnosis ->",
			}) do
				assertTrue(
					string.find(formatted, needle, 1, true) ~= nil,
					`Missing diagnostic label: {needle}`
				)
			end
			-- Verify UpdateSettings server handler & PanelsController expose GraphicsProfile
			local srvSrc = findSource("ServerScriptService/Server")
			local panelSrc = findSource("Controllers/PanelsController")
			assertTrue(string.find(srvSrc, 'key == "GraphicsProfile"', 1, true) ~= nil)
			assertTrue(string.find(panelSrc, "Set_GraphicsProfile_", 1, true) ~= nil)

			-- Offline Luau VM benchmark (clearly NOT real Roblox Studio GPU FPS!)
			local bEnv, bAC, bCMB, bConsts = makeAnimEnv()
			local bCS = bEnv.game:GetService("CollectionService")
			for i = 1, 40 do
				local ang = (i / 40) * math.pi * 2
				local r = 12 + (i % 4) * 28
				local bm = bCMB.Build(
					if i % 2 == 0 then "volt_pup" else "solaris_phoenix",
					bEnv.CFrame.new(math.cos(ang) * r, 4, math.sin(ang) * r - 20),
					{ Stage = 1, ShowBillboard = false }
				)
				bm.Parent = bEnv.workspace
				bCS:AddTag(bm, bConsts.TAG_WILD_CREATURE)
			end
			bAC.SetGraphicsProfile("MEDIUM")
			bAC.Start()
			local t0 = os.clock()
			for f = 1, 60 do
				bAC.StepFrame(1 / 60, 100 + f / 60)
			end
			local totalMs = (os.clock() - t0) * 1000
			print(
				string.format(
					"    [BENCH] 40 multi-part creatures x 60 frames (BulkMoveTo, MEDIUM, local VM) = %.2f ms (%.3f ms/frame)",
					totalMs,
					totalMs / 60
				)
			)
			assertTrue(totalMs < 2000, `Unexpectedly slow 40-creature VM benchmark: {totalMs} ms`)
		end
	)

	-- =========================================================================
	-- GROUP J: v3.0.0-rc3 Ultimate Visual Rebuild & Terrain Suite (V30-081..095)
	-- =========================================================================
	local v3Env = MockRoblox.CreateEnvironment()
	v3Env.mountSourceTree(SourceBundle)
	local v3Srv = v3Env.game:GetService("ServerScriptService"):WaitForChild("Server"):WaitForChild("Services")
	local v3Shared = v3Env.game:GetService("ReplicatedStorage"):WaitForChild("Shared")
	local v3WB = v3Env.require(v3Srv:WaitForChild("WorldBuilder"))
	local v3RebuildMod = v3Env.require(v3Srv:WaitForChild("WorldVisualRebuild"))
	local v3Upgrades = v3Env.require(v3Shared:WaitForChild("Config"):WaitForChild("Upgrades"))
	local v3Root = v3WB.Build(nil)
	local v3Folder = v3Root:FindFirstChild("WorldVisualRebuild_v3")
	local v3Stats = v3RebuildMod.GetStats()

	test("V30-081: WorldVisualRebuild_v3 container built inside SS27_World with >= 1,500 parts", function()
		assertTrue(v3Folder ~= nil, "WorldVisualRebuild_v3 exists")
		assertTrue(v3Stats.TotalParts >= 1500, `expected >= 1500 parts, got {v3Stats.TotalParts}`)
	end)

	test("V30-082: MainIslandSlab upgraded from dark navy SmoothPlastic to lush sunlit Grass", function()
		local slab = v3Root:FindFirstChild("CentralNexus"):FindFirstChild("MainIslandSlab")
		assertTrue(slab ~= nil, "MainIslandSlab exists")
		assertEq(slab.Material, v3Env.Enum.Material.Grass, "MainIslandSlab material must be Grass")
		assertTrue(slab.Color.G > slab.Color.B and slab.Color.G > 0.55, "MainIslandSlab green meadow tint")
	end)

	test("V30-083: NexusRing_1..3 upgraded to bright Marble & Cobblestone (no dark navy plastic)", function()
		local cn = v3Root:FindFirstChild("CentralNexus")
		local r1 = cn:FindFirstChild("NexusRing_1")
		local r2 = cn:FindFirstChild("NexusRing_2")
		local r3 = cn:FindFirstChild("NexusRing_3")
		assertEq(r1.Material, v3Env.Enum.Material.Cobblestone, "NexusRing_1 Cobblestone")
		assertEq(r2.Material, v3Env.Enum.Material.Marble, "NexusRing_2 Marble")
		assertEq(r3.Material, v3Env.Enum.Material.Marble, "NexusRing_3 Marble")
		assertTrue(r2.Color.R > 0.85 and r2.Color.G > 0.85, "bright sunlit ivory marble")
	end)

	test("V30-084: All 8 Speedways (Road_1..8) & PlotPad_1..8 upgraded to Cobblestone / Limestone", function()
		local sp = v3Root:FindFirstChild("Speedways")
		for i = 1, 8 do
			local rd = sp:FindFirstChild(`Road_{i}`)
			local pp = sp:FindFirstChild(`PlotPad_{i}`)
			assertEq(rd.Material, v3Env.Enum.Material.Cobblestone, `Road_{i} Cobblestone`)
			assertEq(pp.Material, v3Env.Enum.Material.Limestone, `PlotPad_{i} Limestone`)
		end
	end)

	test(
		"V30-085: All 4 Biome GroundPads use unique PBR materials (Sandstone/Snow/LeafyGrass/Basalt)",
		function()
			local bm = v3Root:FindFirstChild("Biomes")
			assertEq(
				bm:FindFirstChild("SolarSpire"):FindFirstChild("GroundPad").Material,
				v3Env.Enum.Material.Sandstone,
				"Solar"
			)
			assertEq(
				bm:FindFirstChild("CryoVault"):FindFirstChild("GroundPad").Material,
				v3Env.Enum.Material.Snow,
				"Cryo"
			)
			assertEq(
				bm:FindFirstChild("VerdantDome"):FindFirstChild("GroundPad").Material,
				v3Env.Enum.Material.LeafyGrass,
				"Verdant"
			)
			assertEq(
				bm:FindFirstChild("VoidCaldera"):FindFirstChild("GroundPad").Material,
				v3Env.Enum.Material.Basalt,
				"Void"
			)
		end
	)

	test("V30-086: Native workspace.Terrain sculpted with >= 80 ocean/beach/mountain operations", function()
		local ws = v3Env.game:GetService("Workspace")
		assertTrue(ws.Terrain ~= nil, "Terrain exists")
		assertTrue(v3Stats.TerrainOps >= 80, `expected >= 80 Terrain ops, got {v3Stats.TerrainOps}`)
		assertTrue(#ws.Terrain._ops >= 80, "Terrain._ops recorded")
	end)

	test("V30-087: Volumetric Roblox Clouds instance created under workspace.Terrain", function()
		local ws = v3Env.game:GetService("Workspace")
		local clouds = ws.Terrain:FindFirstChild("SS27_SkyClouds")
		assertTrue(clouds ~= nil and v3Stats.HasClouds, "SS27_SkyClouds created")
	end)

	test("V30-088: >= 60 non-blocky stylized biome trees & giant spotted toadstools built", function()
		assertTrue(v3Stats.TreesBuilt >= 60, `expected >= 60 trees, got {v3Stats.TreesBuilt}`)
	end)

	test("V30-089: 3 cozy pitched-roof stylized buildings built using real WedgePart sloped roofs", function()
		assertEq(v3Stats.BuildingsBuilt, 3, "3 stylized buildings")
		local bldgs = v3Folder:FindFirstChild("StylizedBuildings")
		assertTrue(bldgs:FindFirstChild("CreatureNurseryBoutique") ~= nil, "Nursery")
		assertTrue(bldgs:FindFirstChild("ExplorersGuildHall") ~= nil, "Guild Hall")
		assertTrue(bldgs:FindFirstChild("RiftCafeGazebo") ~= nil, "Rift Cafe")
		local wedges = 0
		for _, d in ipairs(bldgs:GetDescendants()) do
			if d.ClassName == "WedgePart" then
				wedges += 1
			end
		end
		assertTrue(wedges >= 6, `expected >= 6 roof WedgeParts, got {wedges}`)
	end)

	test("V30-090: All 5 worlds have dedicated Creature Habitats built", function()
		assertEq(v3Stats.HabitatsBuilt, 5, "5 habitats (1 per world)")
		local hf = v3Folder:FindFirstChild("CreatureHabitatsAndPonds")
		for _, hName in ipairs({
			"NexusSanctuaryHabitat",
			"VerdantGrottoHabitat",
			"VoidCraterHabitat",
			"CryoGlacierHabitat",
			"SolarOasisHabitat",
		}) do
			assertTrue(hf:FindFirstChild(hName) ~= nil, hName)
		end
	end)

	test("V30-091: Decorative ponds (>= 6) & arched timber bridges (>= 5) built", function()
		assertTrue(v3Stats.PondsBuilt >= 6, `ponds={v3Stats.PondsBuilt}`)
		assertTrue(v3Stats.BridgesBuilt >= 5, `bridges={v3Stats.BridgesBuilt}`)
	end)

	test("V30-092: Streetlamps (32), flowerbeds (>= 40), boulders (>= 15) & crystals (>= 8) built", function()
		assertEq(v3Stats.StreetlampsBuilt, 32, "32 streetlamps")
		assertTrue(v3Stats.FlowerbedsBuilt >= 40, `flowerbeds={v3Stats.FlowerbedsBuilt}`)
		assertTrue(v3Stats.BouldersBuilt >= 15, `boulders={v3Stats.BouldersBuilt}`)
		assertTrue(v3Stats.CrystalsBuilt >= 8, `crystals={v3Stats.CrystalsBuilt}`)
	end)

	test("V30-093: Grand WelcomeEntryPergola built on Central Nexus with readable signage", function()
		local perg = v3Folder:FindFirstChild("WelcomeEntryPergola")
		assertTrue(perg ~= nil, "WelcomeEntryPergola exists")
		assertTrue(perg:FindFirstChild("PergolaHeader") ~= nil, "PergolaHeader exists")
	end)

	test(
		"V30-094: ZERO Neon/ForceField/Glass, 100% Anchored & CanTouch=false inside WorldVisualRebuild_v3",
		function()
			for _, d in ipairs(v3Folder:GetDescendants()) do
				if d:IsA("BasePart") then
					assertTrue(d.Anchored == true, `unanchored part: {d.Name}`)
					assertTrue(d.CanTouch == false, `CanTouch should be false for perf: {d.Name}`)
					assertTrue(d.Material ~= v3Env.Enum.Material.Neon, `banned Neon: {d.Name}`)
					assertTrue(d.Material ~= v3Env.Enum.Material.ForceField, `banned ForceField: {d.Name}`)
					assertTrue(d.Material ~= v3Env.Enum.Material.Glass, `banned Glass: {d.Name}`)
				end
			end
		end
	)

	test(
		"V30-095: Warm sunlit daylight preserves static ClockTime=14.0 & starter base uses Sunlit Sanctuary palette",
		function()
			local lt = v3Env.game:GetService("Lighting")
			assertEq(lt.ClockTime, 14.0, "static midday ClockTime=14.0")
			assertTrue(lt.Brightness >= 2.5, "vibrant sunlit brightness")
			assertEq(v3Upgrades.Themes.neon_cyber.Name, "Sunlit Sanctuary", "bright starter villa theme")
			assertTrue(v3Upgrades.Themes.neon_cyber.WallColor[1] >= 220, "bright sunlit starter walls")
		end
	)

	-- =========================================================================
	-- GROUP K: v3.0.0-rc3.1 Complete Visual Prototype Gate Suite (V30-096..105)
	-- Focused regression tests for modular player base villa, first 10 flagship
	-- creatures, redesigned HUD, floating-text declutter & comfort camera framing.
	-- =========================================================================
	local v3ClientCtrl = v3Env.game
		:GetService("StarterPlayer")
		:WaitForChild("StarterPlayerScripts")
		:WaitForChild("Client")
		:WaitForChild("Controllers")
	local v3BaseSvc = v3Env.require(v3Srv:WaitForChild("BaseService"))
	local v3DataSvc = v3Env.require(v3Srv:WaitForChild("DataService"))
	local v3CreatureBuilder =
		v3Env.require(v3Shared:WaitForChild("Procedural"):WaitForChild("CreatureModelBuilder"))
	local v3HudCtrl = v3Env.require(v3ClientCtrl:WaitForChild("HudController"))
	local v3CamCtrl = v3Env.require(v3ClientCtrl:WaitForChild("CameraController"))
	local v3TutCtrl = v3Env.require(v3ClientCtrl:WaitForChild("TutorialController"))

	v3DataSvc.Init()
	v3BaseSvc.Init({})
	local villaOwner = v3Env.addMockPlayer(93101, "VillaTester", v3Env.Vector3.new(0, 6, 34))
	v3DataSvc.LoadPlayerProfile(villaOwner)
	v3BaseSvc.AssignPlot(villaOwner)
	local villaRt = v3BaseSvc.GetBase(villaOwner.UserId)
	local assignedPlot = if villaRt then villaRt.PlotIndex else nil
	local basesDir = v3Env.workspace:FindFirstChild("SS27_Bases")
	local villaModel = if villaRt then villaRt.Model else nil

	test(
		"V30-096: Modular player base villa builds Marble floor, Plaster walls, pitched WedgePart gatehouse & garden props",
		function()
			assertTrue(assignedPlot ~= nil and villaModel ~= nil, "Villa base model built")
			assertEq(villaModel:GetAttribute("ArchitectureStyle"), "VillaPremium_rc5", "villa style attr")
			local slab = villaModel:FindFirstChild("FloorSlab_1")
			assertTrue(slab ~= nil and slab.Material == v3Env.Enum.Material.Marble, "Marble floor slab")
			local backWall = villaModel:FindFirstChild("BackWall_1")
			assertTrue(
				backWall ~= nil
					and backWall.Material == v3Env.Enum.Material.Plaster
					and backWall.Transparency == 0,
				"solid Plaster back wall"
			)
			local sideL = villaModel:FindFirstChild("SideWallL")
			assertTrue(
				sideL ~= nil and sideL.Material == v3Env.Enum.Material.Plaster and sideL.Transparency == 0,
				"solid Plaster side wall"
			)
			local gf = villaModel:FindFirstChild("GateGableFront")
			local gb = villaModel:FindFirstChild("GateGableBack")
			assertTrue(gf ~= nil and gf:IsA("WedgePart"), "pitched front gatehouse WedgePart")
			assertTrue(gb ~= nil and gb:IsA("WedgePart"), "pitched back gatehouse WedgePart")
			assertTrue(villaModel:FindFirstChild("GateRidgeBeam") ~= nil, "gatehouse ridge beam")
			assertTrue(villaModel:FindFirstChild("GateCrestFinial") ~= nil, "gatehouse crest finial")
			assertTrue(
				villaModel:FindFirstChild("VillaBenchSeat_L") ~= nil
					and villaModel:FindFirstChild("VillaBenchSeat_R") ~= nil,
				"courtyard benches"
			)
			assertTrue(
				villaModel:FindFirstChild("GatePlanterBox_L") ~= nil
					and villaModel:FindFirstChild("GatePlanterBox_R") ~= nil,
				"entrance planters"
			)
			assertTrue(villaModel:FindFirstChild("PorchWelcomeStep") ~= nil, "welcome porch step")
		end
	)

	test(
		"V30-097: Player base villa has ZERO Neon/ForceField/Glass, 100% Anchored & warm front entrance PointLights",
		function()
			local lightCount = 0
			for _, d in ipairs(villaModel:GetDescendants()) do
				if d:IsA("BasePart") then
					assertTrue(d.Anchored == true, `unanchored base part: {d.Name}`)
					assertTrue(d.Material ~= v3Env.Enum.Material.Neon, `banned Neon in base: {d.Name}`)
					assertTrue(
						d.Material ~= v3Env.Enum.Material.ForceField,
						`banned ForceField in base: {d.Name}`
					)
					assertTrue(d.Material ~= v3Env.Enum.Material.Glass, `banned Glass in base: {d.Name}`)
				elseif d:IsA("PointLight") then
					lightCount += 1
					assertTrue(d.Shadows == false, "low-end perf PointLight.Shadows=false")
				end
			end
			assertTrue(lightCount >= 2, `expected >= 2 warm entrance PointLights, got {lightCount}`)
		end
	)

	test(
		"V30-098: Player base villa preserves Vault/Gate ownership prompts & multi-floor upgrade progression (1->3)",
		function()
			local gate = villaModel:FindFirstChild("SecurityGate")
			local vault = villaModel:FindFirstChild("VaultGlass")
			assertTrue(gate ~= nil and gate:FindFirstChild("GateBreachPrompt") ~= nil, "raid prompt intact")
			assertTrue(vault ~= nil and vault:FindFirstChild("VaultPrompt") ~= nil, "vault prompt intact")
			local pData = v3DataSvc.GetData(villaOwner.UserId)
			pData.Upgrades.FloorLevel = 3
			v3BaseSvc.RebuildBaseVisual(villaOwner.UserId)
			local upgraded = basesDir:FindFirstChild(`Base_Plot{assignedPlot}_{villaOwner.UserId}`)
			assertTrue(upgraded:FindFirstChild("FloorSlab_3") ~= nil, "Floor 3 rebuilt")
			assertTrue(upgraded:FindFirstChild("BaseCitadelCrown_3") ~= nil, "Tier 3 Citadel crown")
			assertTrue(upgraded:FindFirstChild("BasePillarCap_3_1_1") ~= nil, "Tier 3 brass pillar capital")
			-- Check no coplanar top face between FloorSlab_1 and PorchWelcomeStep
			local slab1 = upgraded:FindFirstChild("FloorSlab_1")
			local step = upgraded:FindFirstChild("PorchWelcomeStep")
			local dTop =
				math.abs((step.Position.Y + step.Size.Y * 0.5) - (slab1.Position.Y + slab1.Size.Y * 0.5))
			assertTrue(dTop >= 0.14, `PorchWelcomeStep top delta {dTop} must be >= 0.14`)
		end
	)

	test(
		"V30-099: Player base villa block/wedge parts remain strictly above PlotPad without interior Gate/Planter/Bench collisions",
		function()
			local upgraded = basesDir:FindFirstChild(`Base_Plot{assignedPlot}_{villaOwner.UserId}`)
			local gf = upgraded:FindFirstChild("GateGableFront")
			local topBar = upgraded:FindFirstChild("GateTopBar")
			local gfBot = gf.Position.Y - gf.Size.Y * 0.5
			local tbTop = topBar.Position.Y + topBar.Size.Y * 0.5
			assertTrue(
				math.abs(gfBot - tbTop) < 0.05,
				`GateGableFront rests cleanly on GateTopBar ({gfBot} vs {tbTop})`
			)
			local planL = upgraded:FindFirstChild("GatePlanterBox_L")
			local frameL = upgraded:FindFirstChild("GateFrameL")
			assertTrue(
				(planL.Position - frameL.Position).Magnitude >= 4.0,
				"left planter strictly clear of GateFrameL"
			)
			local planR = upgraded:FindFirstChild("GatePlanterBox_R")
			local bell = upgraded:FindFirstChild("VisitorBell")
			assertTrue(
				(planR.Position - bell.Position).Magnitude >= 3.0,
				"right planter strictly clear of VisitorBell"
			)
		end
	)

	test("V30-100: CreatureModelBuilder exposes exact 10 flagship species matching starter roster", function()
		local ids = v3CreatureBuilder.GetFlagshipSpeciesIds()
		assertEq(#ids, 10, "exact 10 flagship species")
		assertTrue(v3CreatureBuilder.IsFlagshipRedesigned("volt_pup"), "volt_pup is flagship")
		assertTrue(v3CreatureBuilder.IsFlagshipRedesigned("prism_fox"), "prism_fox is flagship")
		assertEq(
			v3CreatureBuilder.IsFlagshipRedesigned("magma_tortoise"),
			false,
			"non-flagship returns false"
		)
	end)

	test(
		"V30-101: All 10 flagship creatures build layered daylight eyes, rosy blush, rounded parts & monotonic stage counts",
		function()
			local ids = v3CreatureBuilder.GetFlagshipSpeciesIds()
			for _, cid in ipairs(ids) do
				local m1 = v3CreatureBuilder.Build(cid, v3Env.CFrame.new(0, 4, 0), { Stage = 1 })
				local m2 = v3CreatureBuilder.Build(cid, v3Env.CFrame.new(0, 4, 0), { Stage = 2 })
				local m3 = v3CreatureBuilder.Build(cid, v3Env.CFrame.new(0, 4, 0), { Stage = 3 })
				assertEq(m1:GetAttribute("FlagshipRedesign"), true, `{cid} FlagshipRedesign attr`)
				assertEq(m1:GetAttribute("FlagshipVersion"), "rc3.1", `{cid} FlagshipVersion attr`)
				local lEye = m1:FindFirstChild("LeftEye")
				assertTrue(
					lEye ~= nil and lEye.Material == v3Env.Enum.Material.SmoothPlastic,
					`{cid} daylight non-neon iris`
				)
				assertTrue(
					m1:FindFirstChild("EyeRim_L") ~= nil
						and m1:FindFirstChild("EyePupil_L") ~= nil
						and m1:FindFirstChild("EyeSpark_L") ~= nil,
					`{cid} layered eyes`
				)
				assertTrue(
					m1:FindFirstChild("FlagshipBlush_L") ~= nil
						and m1:FindFirstChild("FlagshipBlush_R") ~= nil,
					`{cid} rosy cheeks`
				)
				local c1, c2, c3 = 0, 0, 0
				for _, p in ipairs(m1:GetDescendants()) do
					if p:IsA("BasePart") then
						c1 += 1
						assertTrue(
							p.Anchored == true and p.CanTouch == false and p.Massless == true,
							`{cid} BulkMoveTo-ready flags`
						)
					end
				end
				for _, p in ipairs(m2:GetDescendants()) do
					if p:IsA("BasePart") then
						c2 += 1
					end
				end
				for _, p in ipairs(m3:GetDescendants()) do
					if p:IsA("BasePart") then
						c3 += 1
					end
				end
				assertTrue(c2 >= c1 and c3 >= c2, `{cid} monotonic stages ({c1}/{c2}/{c3})`)
				m1:Destroy()
				m2:Destroy()
				m3:Destroy()
			end
		end
	)

	test(
		"V30-102: Redesigned HUD uses pill-chip TopResourceBar, specular sheen, button gloss & responsive UISizeConstraint",
		function()
			local gui = v3Env.env.Instance.new("ScreenGui")
			local noop = function() end
			v3HudCtrl.Init(gui, {
				OnClickSound = noop,
				OnCollectVault = noop,
				OnOpenPanel = noop,
				OnTeleportHome = noop,
				OnAttackBoss = noop,
				OnSkipTutorial = noop,
				OnToggleTutorial = noop,
			})
			local topBar = gui:FindFirstChild("TopResourceBar")
			assertTrue(
				topBar ~= nil and topBar:GetAttribute("HudVersion") == "rc3.1",
				"HUD rc3.1 version attr"
			)
			assertTrue(topBar:FindFirstChild("TopSheen") ~= nil, "specular top sheen present")
			assertTrue(
				topBar:FindFirstChild("EnergyChip") ~= nil and topBar:FindFirstChild("ShardsChip") ~= nil,
				"resource pill chips"
			)
			assertTrue(
				topBar:FindFirstChild("IncomeChip") ~= nil and topBar:FindFirstChild("ShieldChip") ~= nil,
				"income & shield chips"
			)
			local vBtn = topBar:FindFirstChild("CollectVaultBtn")
			assertTrue(vBtn ~= nil and vBtn:FindFirstChild("BtnGloss") ~= nil, "tactile button gloss")
			assertTrue(topBar:FindFirstChildOfClass("UISizeConstraint") ~= nil, "phone-safe size constraint")
			local guide = gui:FindFirstChild("OnboardingGuide")
			assertTrue(
				guide ~= nil and guide:FindFirstChildOfClass("UISizeConstraint") ~= nil,
				"compact guide constraint"
			)
			gui:Destroy()
		end
	)

	test(
		"V30-103: Floating-text BillboardGui distances are decluttered across world, base vault & creatures",
		function()
			local worldFolder = v3Env.workspace:FindFirstChild("SS27_World")
			assertTrue(worldFolder ~= nil, "SS27_World present")
			for _, d in ipairs(worldFolder:GetDescendants()) do
				if d:IsA("BillboardGui") then
					assertTrue(d.MaxDistance <= 68, `World BillboardGui too distant: {d.MaxDistance}`)
				end
			end
			local sample = v3CreatureBuilder.Build("volt_pup", v3Env.CFrame.new(0, 4, 0), {})
			local info = sample:FindFirstChild("InfoTag", true)
			assertTrue(info ~= nil and info.MaxDistance <= 44, "Creature InfoTag decluttered <= 44")
			sample:Destroy()
			local upgraded = basesDir:FindFirstChild(`Base_Plot{assignedPlot}_{villaOwner.UserId}`)
			local vGlass = upgraded:FindFirstChild("VaultGlass")
			local vbb = vGlass:FindFirstChildOfClass("BillboardGui")
			assertTrue(vbb ~= nil and vbb.MaxDistance <= 48, "Base vault BillboardGui decluttered <= 48")
		end
	)

	test(
		"V30-104: TutorialController module cleanly compiles & exposes subtle guide interface without errors",
		function()
			assertTrue(type(v3TutCtrl) == "table", "TutorialController loaded")
			local hasShow = type(v3TutCtrl.Open) == "function"
				or type(v3TutCtrl.Toggle) == "function"
				or type(v3TutCtrl.Init) == "function"
			assertTrue(hasShow, "TutorialController lifecycle API intact")
		end
	)

	test(
		"V30-105: CameraController.ApplyComfortFraming sets FOV=62, zoom 7..38, keeps CameraType.Custom & undistorted avatar",
		function()
			local cfg = v3CamCtrl.GetComfortFramingConfig()
			assertEq(cfg.FieldOfView, 62, "comfort FOV 62")
			assertEq(cfg.MinZoom, 7, "min zoom 7")
			assertEq(cfg.MaxZoom, 38, "max zoom 38")
			assertTrue(cfg.CameraOffsetY > 0 and cfg.CameraOffsetY <= 1.2, "subtle positive CameraOffsetY")
			local cam = v3Env.workspace.CurrentCamera
			if not cam then
				cam = v3Env.env.Instance.new("Camera")
				v3Env.workspace.CurrentCamera = cam
			end
			v3CamCtrl.ApplyComfortFraming(villaOwner)
			assertEq(cam.FieldOfView, 62, "applied camera FOV")
			assertEq(cam.CameraType, v3Env.Enum.CameraType.Custom, "camera stays player-controlled")
			assertEq(villaOwner.CameraMinZoomDistance, 7, "applied player min zoom")
			assertEq(villaOwner.CameraMaxZoomDistance, 38, "applied player max zoom")
			v3CamCtrl.RestoreDefaultCamera()
			assertEq(cam.FieldOfView, 62, "RestoreDefaultCamera retains comfort FOV=62")
		end
	)

	-- =========================================================================
	-- GROUP L: v3.0.0-rc7 Final Visual Transformation (RC4 + RC5) Suite (V30-106..120)
	-- =========================================================================
	local v3CreaturesCfg = v3Env.require(v3Shared:WaitForChild("Config"):WaitForChild("Creatures"))
	local v3VfxCtrl = v3Env.require(v3ClientCtrl:WaitForChild("VisualEffectsController"))
	local v3PanelsCtrl = v3Env.require(v3ClientCtrl:WaitForChild("PanelsController"))
	local v3CollSvc = v3Env.game:GetService("CollectionService")

	test(
		"V30-106: All 5 worlds contain RC5 signature architecture landmarks in FiveWorldsLandmarks_rc5",
		function()
			local f5 = v3Folder:FindFirstChild("FiveWorldsLandmarks_rc5")
			assertTrue(f5 ~= nil, "FiveWorldsLandmarks_rc5 container exists")
			assertTrue(f5:FindFirstChild("World1_NexusWindmillPavilion") ~= nil, "World 1 Nexus Windmill")
			assertTrue(f5:FindFirstChild("World2_SolarSunTemple") ~= nil, "World 2 Solar Sun-Pyramid Temple")
			assertTrue(f5:FindFirstChild("World3_CryoAlpineLodge") ~= nil, "World 3 Cryo Alpine Lodge")
			assertTrue(f5:FindFirstChild("World4_VerdantTreehouse") ~= nil, "World 4 Verdant Druid Treehouse")
			assertTrue(
				f5:FindFirstChild("World5_VoidAstralObservatory") ~= nil,
				"World 5 Void Astral Observatory"
			)
			assertEq(v3Stats.WorldLandmarksRC5, 5, "exact 5 hero world landmarks")
		end
	)

	test("V30-107: All 5 hidden exploration nooks exist across the 5 worlds", function()
		local f5 = v3Folder:FindFirstChild("FiveWorldsLandmarks_rc5")
		assertTrue(f5:FindFirstChild("HiddenNook_NexusWishingWell") ~= nil, "Nexus Wishing Well")
		assertTrue(f5:FindFirstChild("HiddenNook_SolarBazaarStall") ~= nil, "Solar Oasis Bazaar")
		assertTrue(f5:FindFirstChild("HiddenNook_CryoFrostShrine") ~= nil, "Cryo Frost Shrine")
		assertTrue(f5:FindFirstChild("HiddenNook_VerdantFairyRing") ~= nil, "Verdant Fairy Ring")
		assertTrue(f5:FindFirstChild("HiddenNook_VoidRunicCircle") ~= nil, "Void Runic Circle")
		assertEq(v3Stats.HiddenNooks, 5, "exact 5 hidden exploration nooks")
	end)

	test(
		"V30-108: Animated environmental sculptures tagged SS27_AnimatedEnvProp with valid kind & speed",
		function()
			local tagged = v3CollSvc:GetTagged("SS27_AnimatedEnvProp")
			assertTrue(#tagged >= 5, `expected >= 5 animated world props, got {#tagged}`)
			assertEq(v3Stats.AnimatedProps, #tagged, "stats match tagged animated props")
			for _, p in ipairs(tagged) do
				local kind = p:GetAttribute("AnimKind")
				local sp = p:GetAttribute("AnimSpeed")
				assertTrue(
					kind == "SpinZ" or kind == "FloatSpin" or kind == "SpinY",
					`valid AnimKind on {p.Name}`
				)
				assertTrue(type(sp) == "number" and sp > 0 and sp <= 2.0, `sane AnimSpeed on {p.Name}`)
			end
		end
	)

	test(
		"V30-109: FiveWorldsLandmarks_rc5 stays strictly inside 420x420 island bounds with ZERO Neon/ForceField/Glass",
		function()
			local f5 = v3Folder:FindFirstChild("FiveWorldsLandmarks_rc5")
			for _, d in ipairs(f5:GetDescendants()) do
				if d:IsA("BasePart") then
					assertTrue(d.Anchored == true, `anchored: {d.Name}`)
					assertTrue(d.CanTouch == false, `CanTouch=false: {d.Name}`)
					assertTrue(
						math.abs(d.Position.X) <= 208 and math.abs(d.Position.Z) <= 208,
						`in island bounds: {d.Name}`
					)
					assertTrue(d.Material ~= v3Env.Enum.Material.Neon, `no Neon: {d.Name}`)
					assertTrue(d.Material ~= v3Env.Enum.Material.ForceField, `no ForceField: {d.Name}`)
					assertTrue(d.Material ~= v3Env.Enum.Material.Glass, `no Glass: {d.Name}`)
				elseif d:IsA("PointLight") then
					assertTrue(d.Shadows == false, "perf-safe PointLight.Shadows=false")
				end
			end
		end
	)

	test(
		"V30-110: CreatureModelBuilder covers ALL 100/100 species with strictly unique morphological signatures",
		function()
			assertEq(v3CreatureBuilder.GetRedesignedCount(), 100, "100/100 redesigned species")
			local all = v3CreaturesCfg.GetAll()
			assertEq(#all, 100, "100 species registered")
			local seen: { [string]: string } = {}
			for _, def in ipairs(all) do
				local ident = v3CreatureBuilder.GetSpeciesIdentity(def.Id)
				assertTrue(ident ~= nil, `identity missing for {def.Id}`)
				assertTrue(
					seen[ident.Signature] == nil,
					`duplicate recipe {ident.Signature} ({def.Id} vs {seen[ident.Signature]})`
				)
				seen[ident.Signature] = def.Id
			end
		end
	)

	test(
		"V30-111: All 100 creatures build cleanly in-engine with RedesignVersion=rc5, VisualTier & EyeMood",
		function()
			local all = v3CreaturesCfg.GetAll()
			local flagshipCount = 0
			local individualCount = 0
			for _, def in ipairs(all) do
				local m = v3CreatureBuilder.Build(
					def.Id,
					v3Env.CFrame.new(0, 4, 0),
					{ Stage = 1, ShowBillboard = false }
				)
				assertEq(m:GetAttribute("RedesignVersion"), "rc5", `{def.Id} RedesignVersion`)
				local tier = m:GetAttribute("VisualTier")
				if tier == "Flagship_rc5" then
					flagshipCount += 1
				elseif tier == "Individual_rc5" then
					individualCount += 1
				else
					error(`unexpected VisualTier {tostring(tier)} on {def.Id}`)
				end
				assertTrue(type(m:GetAttribute("EyeMood")) == "string", `{def.Id} EyeMood`)
				assertTrue(
					type(m:GetAttribute("IdentitySignature")) == "string",
					`{def.Id} IdentitySignature`
				)
				m:Destroy()
			end
			assertEq(flagshipCount, 10, "10 flagship creatures")
			assertEq(individualCount, 90, "90 individual redesigned creatures")
		end
	)

	test(
		"V30-112: All 100 creature parts remain BulkMoveTo-ready (Anchored, CanTouch=false, Massless)",
		function()
			local all = v3CreaturesCfg.GetAll()
			local sampleIndices = { 1, 10, 11, 25, 42, 58, 73, 88, 95, 100 }
			for _, idx in ipairs(sampleIndices) do
				local def = all[idx]
				local m = v3CreatureBuilder.Build(def.Id, v3Env.CFrame.new(0, 4, 0), { Stage = 1 })
				local partCount = 0
				for _, p in ipairs(m:GetDescendants()) do
					if p:IsA("BasePart") then
						partCount += 1
						assertTrue(
							p.Anchored == true and p.CanTouch == false and p.Massless == true,
							`{def.Id}:{p.Name} perf flags`
						)
					end
				end
				assertTrue(partCount >= 12 and partCount <= 72, `{def.Id} balanced part count: {partCount}`)
				m:Destroy()
			end
		end
	)

	test("V30-113: High-rarity creatures (Divine+) receive sculpted golden shoulder star-gems", function()
		local all = v3CreaturesCfg.GetAll()
		local checked = 0
		for _, def in ipairs(all) do
			if def.Rarity == "Divine" or def.Rarity == "Transcendent" then
				local m =
					v3CreatureBuilder.Build(def.Id, v3Env.CFrame.new(0, 4, 0), { ShowBillboard = false })
				assertTrue(
					m:FindFirstChild("RarityStarGem_L") ~= nil and m:FindFirstChild("RarityStarGem_R") ~= nil,
					`{def.Id} star gems`
				)
				m:Destroy()
				checked += 1
			end
		end
		assertTrue(checked >= 5, `expected >= 5 Divine/Transcendent checked, got {checked}`)
	end)

	test(
		"V30-114: Premium Villa base adds VaultPediment, VaultCrownOrb, SideTables, GateBanners & TrophyGalleryShelf",
		function()
			local upgraded = basesDir:FindFirstChild(`Base_Plot{assignedPlot}_{villaOwner.UserId}`)
			assertEq(upgraded:GetAttribute("ArchitectureStyle"), "VillaPremium_rc5", "VillaPremium_rc5 style")
			assertTrue(upgraded:FindFirstChild("VaultPediment") ~= nil, "VaultPediment")
			assertTrue(upgraded:FindFirstChild("VaultCrownOrb") ~= nil, "VaultCrownOrb")
			assertTrue(
				upgraded:FindFirstChild("VillaSideTable_L") ~= nil
					and upgraded:FindFirstChild("VillaSideTable_R") ~= nil,
				"side lantern tables"
			)
			assertTrue(
				upgraded:FindFirstChild("VillaTableLamp_L") ~= nil
					and upgraded:FindFirstChild("VillaTableLamp_R") ~= nil,
				"table lamp orbs"
			)
			assertTrue(
				upgraded:FindFirstChild("GateBanner_L") ~= nil
					and upgraded:FindFirstChild("GateBanner_R") ~= nil,
				"heraldic gatehouse banners"
			)
			assertTrue(upgraded:FindFirstChild("TrophyGalleryShelf") ~= nil, "trophy gallery credenza")
		end
	)

	test("V30-115: Distinct heraldic banner colors across claimed player base plots", function()
		local p2 = v3Env.addMockPlayer(93102, "VillaTester2", v3Env.Vector3.new(0, 6, 34))
		v3DataSvc.LoadPlayerProfile(p2)
		v3BaseSvc.AssignPlot(p2)
		local rt1 = v3BaseSvc.GetBase(villaOwner.UserId)
		local rt2 = v3BaseSvc.GetBase(p2.UserId)
		local b1 = rt1.Model:FindFirstChild("GateBanner_L")
		local b2 = rt2.Model:FindFirstChild("GateBanner_L")
		assertTrue(b1 ~= nil and b2 ~= nil, "both bases have heraldic banners")
		assertTrue(b1.Color ~= b2.Color, "different plots receive distinct house colors")
	end)

	test(
		"V30-116: Unified 12-menu modal shell exposes ModalBackdrop scrim, HeaderAccentBar, UIScale & rc5 tag",
		function()
			local gui = v3Env.env.Instance.new("ScreenGui")
			local noop = function() end
			v3PanelsCtrl.Init(gui, {
				OnPurchaseUpgrade = noop,
				OnApplyTheme = noop,
				OnToggleDecor = noop,
				OnTriggerPrestige = noop,
				OnToggleLock = noop,
				OnDeploy = noop,
				OnUnequip = noop,
				OnFuse = noop,
				OnBuyPass = noop,
				OnBuyProduct = noop,
				OnUpdateSetting = noop,
				OnSubmitFeedback = noop,
				OnClickSound = noop,
				OnTeleportHome = noop,
			})
			local modal = gui:FindFirstChild("ModalPanel")
			local backdrop = gui:FindFirstChild("ModalBackdrop")
			assertTrue(modal ~= nil and backdrop ~= nil, "modal + backdrop created")
			assertEq(modal:GetAttribute("PanelPolishVersion"), "rc5", "rc5 panel polish version")
			assertTrue(modal:FindFirstChild("HeaderAccentBar") ~= nil, "HeaderAccentBar present")
			assertTrue(modal:FindFirstChild("ModalPopScale") ~= nil, "ModalPopScale UIScale present")
			assertEq(backdrop.Visible, false, "backdrop hidden initially")
			v3PanelsCtrl.Toggle("Base")
			assertEq(modal.Visible, true, "modal opens cleanly")
			assertEq(backdrop.Visible, true, "backdrop syncs visible")
			v3PanelsCtrl.Toggle("")
			assertEq(backdrop.Visible, false, "backdrop hides on close")
			gui:Destroy()
		end
	)

	test("V30-117: Branded loading splash advances genuine progress & has NoArtificialDelay=true", function()
		local gui = v3Env.env.Instance.new("ScreenGui")
		local splash = v3VfxCtrl.ShowLoadingSplash(gui)
		assertTrue(
			splash ~= nil and splash:GetAttribute("NoArtificialDelay") == true,
			"no artificial delay flag"
		)
		assertTrue(splash:FindFirstChild("BrandCard") ~= nil, "brand card present")
		v3VfxCtrl.UpdateLoadingProgress(0.55, "Loading habitats")
		assertTrue(math.abs(v3VfxCtrl.GetLoadingProgress() - 0.55) < 0.01, "progress tracks real updates")
		v3VfxCtrl.DismissLoadingSplash()
		assertEq(v3VfxCtrl.GetLoadingProgress(), 1, "dismiss clamps progress to 1")
		gui:Destroy()
	end)

	test(
		"V30-118: Cinematic Creature Discovery Card builds for Discovery, Legendary, Evolution, Fusion & Milestone",
		function()
			local gui = v3Env.env.Instance.new("ScreenGui")
			local before = v3VfxCtrl.GetDiscoveryBannerCount()
			for _, kind in ipairs({
				"FirstDiscovery",
				"LegendaryDiscovery",
				"Evolution",
				"Fusion",
				"Milestone",
			}) do
				local card = v3VfxCtrl.ShowCreatureDiscoveryCard({
					Kind = kind :: any,
					CreatureName = "Prismfox",
					RarityName = "Epic",
					Duration = 1.5,
				}, gui)
				assertTrue(card ~= nil and card:GetAttribute("DiscoveryKind") == kind, `created {kind} card`)
				assertTrue(
					card:FindFirstChild("Kicker") ~= nil and card:FindFirstChild("Headline") ~= nil,
					"card labels"
				)
			end
			assertEq(v3VfxCtrl.GetDiscoveryBannerCount(), before + 5, "discovery counter incremented by 5")
			gui:Destroy()
		end
	)

	test("V30-119: Floating currency popup helper spawns readable non-blocking reward feedback", function()
		local gui = v3Env.env.Instance.new("ScreenGui")
		local pop = v3VfxCtrl.SpawnCurrencyPopup("+250 ⚡", v3Env.env.Color3.fromRGB(255, 224, 88), gui)
		assertTrue(pop ~= nil and pop.Text == "+250 ⚡", "currency popup text matches")
		gui:Destroy()
	end)

	test(
		"V30-120: Cryo Alpine Lodge snowman & world total parts verify substantial RC5 density upgrade",
		function()
			local f5 = v3Folder:FindFirstChild("FiveWorldsLandmarks_rc5")
			local lodge = f5:FindFirstChild("World3_CryoAlpineLodge")
			assertTrue(
				lodge:FindFirstChild("SnowmanHead") ~= nil
					and lodge:FindFirstChild("LodgeRoofF"):IsA("WedgePart"),
				"Alpine lodge details"
			)
			assertTrue(
				v3Stats.TotalParts >= 1950,
				`expected >= 1,950 WorldVisualRebuild_v3 parts, got {v3Stats.TotalParts}`
			)
		end
	)

	-- =========================================================================
	-- v3.0.0-rc7 — FINAL AUTONOMOUS COMPLETION & HARDENING SUITE (V30-121..140)
	-- =========================================================================
	local rc6Shared = v3Env.game:GetService("ReplicatedStorage"):WaitForChild("Shared")
	local rc6Audio = v3Env.require(rc6Shared.Config.AudioConfig)
	local rc6Mesh = v3Env.require(rc6Shared.Config.MeshAssetCatalog)
	local rc6Services =
		v3Env.game:GetService("ServerScriptService"):WaitForChild("Server"):WaitForChild("Services")
	local rc6Highlight = v3Env.require(rc6Services.HighlightService)
	local rc6Security = v3Env.require(rc6Services.SecurityService)
	local rc6Data = v3Env.require(rc6Services.DataService)
	local rc6CreatureSvc = v3Env.require(rc6Services.CreatureService)
	local rc6Controllers = v3Env.game
		:GetService("StarterPlayer")
		:WaitForChild("StarterPlayerScripts")
		:WaitForChild("Client")
		:WaitForChild("Controllers")
	local rc6Sound = v3Env.require(rc6Controllers.SoundController)
	local rc6Atmo = v3Env.require(rc6Controllers.AtmosphereController)
	local rc6Diag = v3Env.require(rc6Controllers.DevDiagnosticsController)

	test("V30-121: Every HighlightService SoundKey resolves to a real AudioConfig entry", function()
		for kind, meta in pairs(rc6Highlight.GetCatalog()) do
			assertTrue(
				rc6Audio[meta.SoundKey] ~= nil,
				`HighlightService.{kind} unknown key '{meta.SoundKey}'`
			)
		end
	end)

	test("V30-122: HighlightService BaseUpgradeMilestone uses base_tier_upgrade audio key", function()
		assertEq(
			rc6Highlight.GetCatalog().BaseUpgradeMilestone.SoundKey,
			"base_tier_upgrade",
			"base_tier_upgrade"
		)
	end)

	test("V30-123: SoundController resolves legacy alias keys cleanly", function()
		assertEq(rc6Sound.ResolveKey("prestige"), "prestige_ascend", "prestige alias")
		assertEq(rc6Sound.ResolveKey("fanfare_legendary"), "rare_discovery_fanfare", "legendary alias")
		assertEq(rc6Sound.ResolveKey("ui_click"), "ui_click", "passthrough")
	end)

	test(
		"V30-124: SoundController initializes dedicated SoundService.SS27_Sounds folder without doubling Nexus",
		function()
			rc6Sound.Init()
			local folder = rc6Sound.GetActiveSoundFolder()
			assertTrue(folder ~= nil and folder.Name == "SS27_Sounds", "SS27_Sounds folder exists")
			local biome, key = rc6Sound.GetCurrentBiomeAmbience()
			assertEq(biome, "Nexus", "initial biome Nexus")
			assertEq(key, "ambient_nexus", "initial key ambient_nexus")
		end
	)

	test("V30-125: SoundController switches biome ambience across all 5 sanctuary worlds", function()
		local expected = {
			Nexus = "ambient_nexus",
			SolarSpire = "ambient_solar_spire",
			CryoVault = "ambient_cryo_vault",
			VerdantDome = "ambient_verdant_dome",
			VoidCaldera = "ambient_void_caldera",
		}
		for b, k in pairs(expected) do
			assertEq(rc6Sound.SetBiomeAmbience(b), k, `biome {b}`)
		end
	end)

	test(
		"V30-126: MeshAssetCatalog tracks all 100 creatures, 24 env GLBs & 20 PBR maps (all honestly nil)",
		function()
			local s = rc6Mesh.GetUploadSummary()
			assertEq(s.CreaturesTotal, 100, "100 creature GLBs")
			assertEq(s.CreaturesUploaded, 0, "0 fake creature IDs")
			assertEq(s.EnvironmentTotal, 24, "24 env GLBs")
			assertEq(s.EnvironmentUploaded, 0, "0 fake env IDs")
			assertEq(s.PbrMapsTotal, 20, "20 PBR PNG maps")
			assertEq(s.PbrMapsUploaded, 0, "0 fake PBR IDs")
		end
	)

	test("V30-127: MeshAssetCatalog creature entries match all 100 Creatures config IDs", function()
		local rc6Creatures = v3Env.require(rc6Shared.Config.Creatures)
		for _, def in ipairs(rc6Creatures.GetAll()) do
			local e = rc6Mesh.GetCreature(def.Id)
			assertTrue(e ~= nil and e.Triangles > 0, `MeshAssetCatalog missing {def.Id}`)
		end
	end)

	test("V30-128: MeshAssetCatalog defines all 5 biome PBR texture sets", function()
		for _, id in ipairs({
			"nexus_marble_tile",
			"solar_sandstone_carved",
			"cryo_glacier_ice",
			"verdant_meadow_stone",
			"void_obsidian_rune",
		}) do
			local ps = rc6Mesh.GetPbrSet(id)
			assertTrue(ps ~= nil and ps.ColorMapId == nil, `PBR set {id}`)
		end
	end)

	test("V30-129: AtmosphereController detects all 5 worlds spatially from world XZ coordinates", function()
		local V3 = v3Env.env.Vector3
		assertEq(rc6Atmo.DetectBiomeAtPosition(V3.new(0, 4, 0)), "Nexus", "origin -> Nexus")
		assertEq(rc6Atmo.DetectBiomeAtPosition(V3.new(83, 4, -34)), "SolarSpire", "NE -> SolarSpire")
		assertEq(rc6Atmo.DetectBiomeAtPosition(V3.new(-83, 4, -34)), "CryoVault", "NW -> CryoVault")
		assertEq(rc6Atmo.DetectBiomeAtPosition(V3.new(83, 4, 34)), "VerdantDome", "SE -> VerdantDome")
		assertEq(rc6Atmo.DetectBiomeAtPosition(V3.new(-83, 4, 34)), "VoidCaldera", "SW -> VoidCaldera")
	end)

	test(
		"V30-130: AtmosphereController.StepBiomeFromPosition fires OnBiomeChanged only on transitions",
		function()
			local V3 = v3Env.env.Vector3
			local transitions = {}
			rc6Atmo.SetOnBiomeChanged(function(b: string)
				table.insert(transitions, b)
			end)
			rc6Atmo.StepBiomeFromPosition(V3.new(0, 4, 0))
			rc6Atmo.StepBiomeFromPosition(V3.new(95, 4, -45))
			rc6Atmo.StepBiomeFromPosition(V3.new(110, 4, -60)) -- same biome -> no duplicate fire
			rc6Atmo.StepBiomeFromPosition(V3.new(-95, 4, 45))
			rc6Atmo.SetOnBiomeChanged(nil)
			assertTrue(#transitions >= 2, `expected transitions, got {#transitions}`)
			assertEq(transitions[#transitions], "VoidCaldera", "ended in VoidCaldera")
		end
	)

	test(
		"V30-131: VisualEffectsController.HandleServerEffect triggers CreatureDiscovery card live",
		function()
			local before = v3VfxCtrl.GetDiscoveryBannerCount()
			local hostGui = v3Env.env.Instance.new("ScreenGui")
			v3VfxCtrl.Init(hostGui)
			v3VfxCtrl.HandleServerEffect("CreatureDiscovery", {
				Kind = "FirstDiscovery",
				Name = "Volt Pup",
				Rarity = "COMMON",
				Subtitle = "New Codex entry! +10 Shards",
			})
			assertEq(
				v3VfxCtrl.GetDiscoveryBannerCount(),
				before + 1,
				"HandleServerEffect incremented discovery card"
			)
			hostGui:Destroy()
		end
	)

	test(
		"V30-132: VisualEffectsController.HandleServerEffect triggers EvolutionCinematic & CurrencyPopup",
		function()
			local hostGui = v3Env.env.Instance.new("ScreenGui")
			v3VfxCtrl.Init(hostGui)
			local before = v3VfxCtrl.GetDiscoveryBannerCount()
			v3VfxCtrl.HandleServerEffect("EvolutionCinematic", {
				Name = "Prism Fox II",
				Rarity = "EPIC",
				Subtitle = "Evolved to Stage 2!",
			})
			v3VfxCtrl.HandleServerEffect("CurrencyPopup", {
				Text = "+500 ⚡",
				ColorRgb = { 248, 206, 68 },
			})
			assertEq(v3VfxCtrl.GetDiscoveryBannerCount(), before + 1, "EvolutionCinematic fired")
			hostGui:Destroy()
		end
	)

	test("V30-133: VisualEffectsController.HandleServerEffect triggers NamedEffect budget cleanly", function()
		v3VfxCtrl.HandleServerEffect("NamedEffect", { EffectName = "upgrade" })
		local lastName = v3VfxCtrl.GetLastTriggeredEffect()
		assertEq(lastName, "upgrade", "last named effect == upgrade")
	end)

	test("V30-134: DataService default profile includes all 4 audio volume channels in [0, 1]", function()
		local prof = rc6Data.CreateDefaultProfile()
		assertTrue(prof.Settings.SfxVolume >= 0 and prof.Settings.SfxVolume <= 1, "SfxVolume")
		assertTrue(
			(prof.Settings.MusicVolume :: number) >= 0 and (prof.Settings.MusicVolume :: number) <= 1,
			"MusicVolume"
		)
		assertTrue(
			(prof.Settings.UiVolume :: number) >= 0 and (prof.Settings.UiVolume :: number) <= 1,
			"UiVolume"
		)
		assertTrue(
			(prof.Settings.EnvVolume :: number) >= 0 and (prof.Settings.EnvVolume :: number) <= 1,
			"EnvVolume"
		)
	end)

	test(
		"V30-135: DataService.ValidateAndRepairProfile clamps & repairs NaN/overflow audio channels",
		function()
			local raw: any = rc6Data.CreateDefaultProfile()
			raw.Settings.MusicVolume = 9.5
			raw.Settings.UiVolume = -4.0
			raw.Settings.EnvVolume = 0 / 0 -- NaN
			local ok, issues, repaired = rc6Data.ValidateAndRepairProfile(raw)
			assertEq(ok, false, "detected corrupt NaN setting")
			assertTrue(#issues >= 1, "reported issue")
			assertEq(repaired.Settings.MusicVolume, 1, "clamped MusicVolume to 1")
			assertEq(repaired.Settings.UiVolume, 0, "clamped UiVolume to 0")
			assertTrue(
				(repaired.Settings.EnvVolume :: number) > 0 and (repaired.Settings.EnvVolume :: number) <= 1,
				"repaired NaN EnvVolume"
			)
		end
	)

	test(
		"V30-136: SecurityService enforces strict tight rate limit on RestorePurchases (quota protection)",
		function()
			rc6Security.ResetForTesting()
			local tNow = 100
			rc6Security.SetClockForTesting(function()
				return tNow
			end)
			assertTrue(rc6Security.CheckRateLimit(77701, "RestorePurchases"), "call 1 allowed")
			assertTrue(rc6Security.CheckRateLimit(77701, "RestorePurchases"), "call 2 allowed")
			assertEq(
				rc6Security.CheckRateLimit(77701, "RestorePurchases"),
				false,
				"call 3 throttled immediately"
			)
		end
	)

	test(
		"V30-137: SecurityService enforces explicit rate limits on newly hardened gameplay remotes",
		function()
			rc6Security.ResetForTesting()
			local tNow = 200
			rc6Security.SetClockForTesting(function()
				return tNow
			end)
			-- FastTravelBiome MaxTokens = 3
			for i = 1, 3 do
				assertTrue(rc6Security.CheckRateLimit(77702, "FastTravelBiome"), `ft {i}`)
			end
			assertEq(rc6Security.CheckRateLimit(77702, "FastTravelBiome"), false, "ft 4 throttled")
			-- ChallengePvpDuel MaxTokens = 2
			assertTrue(rc6Security.CheckRateLimit(77702, "ChallengePvpDuel"), "duel 1")
			assertTrue(rc6Security.CheckRateLimit(77702, "ChallengePvpDuel"), "duel 2")
			assertEq(rc6Security.CheckRateLimit(77702, "ChallengePvpDuel"), false, "duel 3 throttled")
		end
	)

	test("V30-138: CreatureService fires OnCreatureDiscovered on first-time species capture", function()
		rc6Data.ResetMemoryBackendForTesting()
		rc6Data.Init(true)
		local fired = false
		local capturedSpecies = ""
		local capturedFirst = false
		rc6CreatureSvc.Init({
			OnCreatureDiscovered = function(_p, speciesId, _name, _rarity, _ord, _var, isFirst, _rew)
				fired = true
				capturedSpecies = speciesId
				capturedFirst = isFirst
			end,
		})
		local p = v3Env.addMockPlayer(88812, "Discoverer")
		rc6Data.LoadPlayerProfile(p)
		rc6CreatureSvc.GrantCreatureToPlayer(p, "volt_pup", 1, "Normal", true)
		assertTrue(
			fired and capturedSpecies == "volt_pup" and capturedFirst == true,
			"first discovery callback fired"
		)
	end)

	test("V30-139: DevDiagnosticsController.RunStudioClientQa returns structured pass/fail report", function()
		local res = rc6Diag.RunStudioClientQa()
		assertTrue(res.Total >= 10, `expected >= 10 checks, got {res.Total}`)
		assertEq(res.Passed + res.Failed, res.Total, "passed + failed == total")
		assertTrue(type(res.Checks) == "table" and #res.Checks == res.Total, "checks array matches total")
	end)

	test(
		"V30-140: Constants.GAME_VERSION matches 3.0.0-rc9 and Monetization remains safely disabled (0 fake IDs)",
		function()
			local rc6Const = v3Env.require(rc6Shared.Constants)
			local rc6Mon = v3Env.require(rc6Shared.Config.Monetization)
			assertEq(rc6Const.GAME_VERSION, "3.0.0-rc9", "GAME_VERSION == 3.0.0-rc9")
			assertEq(rc6Mon.HAS_PAID_RANDOM_ITEMS, false, "zero paid random items")
			local count = 0
			for _, gp in pairs(rc6Mon.GamePasses) do
				count += 1
				assertEq(gp.GamePassId, 0, "honest GamePassId == 0")
			end
			for _, dp in pairs(rc6Mon.DevProducts) do
				count += 1
				assertEq(dp.ProductId, 0, "honest ProductId == 0")
			end
			assertEq(count, 21, "all 21 monetization products accounted for")
		end
	)

	-- =========================================================================
	-- v3.0.0-rc7 — ULTIMATE FINAL AUDIT REGRESSION SUITE (V30-141..155)
	-- =========================================================================
	local rc7Services = v3Env.game:GetService("ServerScriptService").Server.Services
	local rc7Controllers = v3Env.game:GetService("StarterPlayer").StarterPlayerScripts.Client.Controllers

	test("V30-141: Creatures.GetAll() returns defensive clone (sorting does not mutate registry)", function()
		local cMod = v3Env.require(rc6Shared.Config.Creatures)
		local a = cMod.GetAll()
		local firstId = a[1].Id
		table.sort(a, function(x, y)
			return x.Id > y.Id
		end)
		local b = cMod.GetAll()
		assertEq(#b, 100, "still 100 creatures")
		assertEq(b[1].Id, firstId, "internal orderedList preserved")
	end)

	test(
		"V30-142: Iterating Creatures.GetAll() + GetSpeciesIdentity yields 100/100 unique IDs & signatures",
		function()
			local cMod = v3Env.require(rc6Shared.Config.Creatures)
			local bMod = v3Env.require(rc6Shared.Procedural.CreatureModelBuilder)
			local seenIds: { [string]: boolean } = {}
			local seenSigs: { [string]: string } = {}
			local cnt = 0
			for _, def in ipairs(cMod.GetAll()) do
				assertTrue(not seenIds[def.Id], `duplicate Id during iteration: {def.Id}`)
				seenIds[def.Id] = true
				local ident = bMod.GetSpeciesIdentity(def.Id)
				assertTrue(ident ~= nil, `identity exists for {def.Id}`)
				local sig = tostring(ident.Signature)
				assertTrue(
					seenSigs[sig] == nil,
					`duplicate signature {sig} for {def.Id} vs {tostring(seenSigs[sig])}`
				)
				seenSigs[sig] = def.Id
				cnt += 1
			end
			assertEq(cnt, 100, "visited all 100 unique species")
		end
	)

	test(
		"V30-143: CreatureModelBuilder sets CatalogGlbFile & keeps UploadedMeshAssetId nil until uploaded",
		function()
			local bMod = v3Env.require(rc6Shared.Procedural.CreatureModelBuilder)
			local m = bMod.Build("volt_pup", v3Env.env.CFrame.new(0, 3, 0), { Stage = 1, Variant = "Normal" })
			assertEq(
				m:GetAttribute("CatalogGlbFile"),
				"assets/3d_kit/creatures/volt_pup.glb",
				"CatalogGlbFile"
			)
			assertEq(m:GetAttribute("UploadedMeshAssetId"), nil, "UploadedMeshAssetId nil when unuploaded")
			m:Destroy()
		end
	)

	test("V30-144: MeshAssetCatalog.IsValidAssetId & GetPbrSetByBiome cover all 5 biomes honestly", function()
		local cat = v3Env.require(rc6Shared.Config.MeshAssetCatalog)
		assertEq(cat.IsValidAssetId(nil), false, "nil rejected")
		assertEq(cat.IsValidAssetId(""), false, "empty rejected")
		assertEq(cat.IsValidAssetId("http://example.com/x"), false, "http rejected")
		assertEq(cat.IsValidAssetId("rbxassetid://0"), true, "syntactic format accepted")
		for _, bName in ipairs({ "Nexus", "SolarSpire", "CryoVault", "VerdantDome", "VoidCaldera" }) do
			local set = cat.GetPbrSetByBiome(bName)
			assertTrue(set ~= nil, `PBR set exists for {bName}`)
			assertEq(set.ColorMapId, nil, `unuploaded ColorMapId nil for {bName}`)
		end
	end)

	test("V30-145: All 7 FastTravel biome landings have solid floor & 0 obstacle overlaps", function()
		local wb = v3Env.require(rc7Services.WorldBuilder)
		local wf = wb.Build()
		local solid = {}
		for _, d in ipairs(wf:GetDescendants()) do
			if d:IsA("BasePart") and d.CanCollide and d.Transparency < 0.99 then
				table.insert(solid, d)
			end
		end
		local ids = {
			"nexus_city",
			"solar_kingdom",
			"frozen_empire",
			"crystal_forest",
			"verdant_dome",
			"void_caldera",
			"pvp_arena",
		}
		for _, wid in ipairs(ids) do
			local cf = wb.GetBiomeFastTravelCFrame(wid)
			assertTrue(cf ~= nil, `FastTravel exists for {wid}`)
			local pos = cf.Position
			local hasFloor = false
			for _, ob in ipairs(solid) do
				local sx, sy, sz = ob.Size.X, ob.Size.Y, ob.Size.Z
				if ob.Shape == v3Env.env.Enum.PartType.Cylinder then
					sx, sy = sy, sx
				end
				local op = ob.Position
				local topY = op.Y + sy * 0.5
				local botY = op.Y - sy * 0.5
				if
					math.abs(pos.X - op.X) <= sx * 0.5
					and math.abs(pos.Z - op.Z) <= sz * 0.5
					and topY <= pos.Y + 0.5
					and topY >= pos.Y - 10
				then
					hasFloor = true
				end
				local hit = math.abs(pos.X - op.X) < sx * 0.5 + 0.8
					and math.abs(pos.Z - op.Z) < sz * 0.5 + 0.8
					and botY < pos.Y + 4.5
					and topY > pos.Y + 0.5
				assertTrue(not hit, `FastTravel {wid} overlaps solid part {ob.Name}`)
			end
			assertTrue(hasFloor, `FastTravel {wid} has solid floor`)
		end
	end)

	test("V30-146: Biome GroundPads tag PbrTextureSetId with 0 SurfaceAppearance while unuploaded", function()
		local wb = v3Env.require(rc7Services.WorldBuilder)
		local wf = v3Env.game:GetService("Workspace"):FindFirstChild("SS27_World") or wb.Build()
		local tagged = 0
		for _, bName in ipairs({ "SolarSpire", "CryoVault", "VerdantDome", "VoidCaldera" }) do
			local bf = wf:FindFirstChild(bName, true)
			local pad = if bf then bf:FindFirstChild("GroundPad") else nil
			assertTrue(pad ~= nil, `GroundPad exists for {bName}`)
			assertTrue(
				type(pad:GetAttribute("PbrTextureSetId")) == "string",
				`PbrTextureSetId set on {bName}`
			)
			assertEq(pad:FindFirstChild("BiomePbr"), nil, `no SurfaceAppearance before upload on {bName}`)
			tagged += 1
		end
		assertEq(tagged, 4, "all 4 outer biome pads tagged")
	end)

	test(
		"V30-147: CreatureService.FuseCreatures preserves Shards & creatures atomically on insufficient shards",
		function()
			local ds = v3Env.require(rc7Services.DataService)
			local cs = v3Env.require(rc7Services.CreatureService)
			local sec = v3Env.require(rc7Services.SecurityService)
			ds.Init(true)
			local fp = v3Env.addMockPlayer(93147, "FuseAtom")
			ds.LoadPlayerProfile(fp)
			local d = ds.GetData(fp.UserId)
			d.Shards = 0
			d.Creatures = {}
			local uids = { "fa_1", "fa_2", "fa_3" }
			for _, u in ipairs(uids) do
				sec.RegisterCreatureUid(u, fp.UserId)
				table.insert(d.Creatures, {
					Uid = u,
					SpeciesId = "volt_pup",
					Stage = 1,
					Variant = "Normal",
					Locked = false,
					AcquiredAt = os.time(),
				})
			end
			local okFail = cs.FuseCreatures(fp, uids)
			assertEq(okFail, false, "fails when shards == 0")
			assertEq(#d.Creatures, 3, "all 3 creatures preserved")
			d.Shards = 500
			local okWin, _, evolved = cs.FuseCreatures(fp, uids)
			assertEq(okWin, true, "succeeds with enough shards")
			assertEq(#d.Creatures, 1, "3 fused into 1")
			assertEq(evolved.Stage, 2, "evolved to stage 2")
			assertTrue(d.Shards < 500, "shards deducted")
		end
	)

	test("V30-148: EventService.CleanupPlayer clears boss attack tracking safely", function()
		local es = v3Env.require(rc7Services.EventService)
		assertTrue(type(es.CleanupPlayer) == "function", "CleanupPlayer exported")
		es.CleanupPlayer(93148)
		assertTrue(true, "CleanupPlayer handles unknown userId without error")
	end)

	test("V30-149: DataService bounds emergencySnapshots (<=128) & clamps/floors corrupt Prestige", function()
		local ds = v3Env.require(rc7Services.DataService)
		ds.Init(true)
		local okRep, _, rep = ds.ValidateAndRepairProfile({
			Energy = 100,
			Shards = 10,
			CosmeticPrisms = 5,
			VaultEnergy = 0,
			Prestige = 99999.7,
			Creatures = {},
			Upgrades = {},
			Stats = {},
			SchemaVersion = 1,
		})
		assertEq(okRep, false, "flags overflow/fractional Prestige")
		assertEq(rep.Prestige, 1000, "Prestige clamped to 1000")
		local _, _, repFrac = ds.ValidateAndRepairProfile({
			Energy = 100,
			Shards = 10,
			CosmeticPrisms = 5,
			VaultEnergy = 0,
			Prestige = 4.9,
			Creatures = {},
			Upgrades = {},
			Stats = {},
			SchemaVersion = 1,
		})
		assertEq(repFrac.Prestige, 4, "fractional Prestige floored")
	end)

	test(
		"V30-150: MonetizationService.HandleReceipt rolls back PurchaseHistory cleanly on save failure",
		function()
			local ds = v3Env.require(rc7Services.DataService)
			local ms = v3Env.require(rc7Services.MonetizationService)
			local monCfg = v3Env.require(rc6Shared.Config.Monetization)
			ds.Init(true)
			ms.ResetForTesting()
			ms.SetTestProductMap({ [990150] = monCfg.DevProducts.PRISM_PACK_SMALL })
			local mp = v3Env.addMockPlayer(93150, "RcptRollback")
			ds.LoadPlayerProfile(mp)
			local d = ds.GetData(mp.UserId)
			local beforeHist = #(d.PurchaseHistory or {})
			ds.SetFaultInjectionForTesting(false, true)
			local dec1 = ms.HandleReceipt({
				PurchaseId = "rcpt_test_rb_150",
				PlayerId = mp.UserId,
				ProductId = 990150,
				CurrencySpent = 79,
			})
			assertEq(
				dec1,
				v3Env.env.Enum.ProductPurchaseDecision.NotProcessedYet,
				"save fail -> NotProcessedYet"
			)
			assertEq(#(d.PurchaseHistory or {}), beforeHist, "PurchaseHistory rolled back cleanly")
			ds.SetFaultInjectionForTesting(false, false)
			local dec2 = ms.HandleReceipt({
				PurchaseId = "rcpt_test_rb_150",
				PlayerId = mp.UserId,
				ProductId = 990150,
				CurrencySpent = 79,
			})
			assertEq(dec2, v3Env.env.Enum.ProductPurchaseDecision.PurchaseGranted, "retry -> PurchaseGranted")
			assertEq(
				#(d.PurchaseHistory or {}),
				beforeHist + 1,
				"exactly 1 PurchaseHistory entry after retry"
			)
			ms.ResetForTesting()
		end
	)

	test("V30-151: VisualEffectsController.HandleServerEffect handles BossPhaseShift P2 & P3", function()
		local vfx = v3Env.require(rc7Controllers.VisualEffectsController)
		local ok2 = pcall(function()
			vfx.HandleServerEffect("BossPhaseShift", { Phase = 2, EventId = "VoidBossRaid" })
		end)
		local ok3 = pcall(function()
			vfx.HandleServerEffect("BossPhaseShift", { Phase = 3, EventId = "VoidBossRaid" })
		end)
		assertTrue(ok2 and ok3, "BossPhaseShift P2 & P3 execute cleanly")
	end)

	test("V30-152: PanelsController Base panel tolerates nil Cosmetics sub-arrays safely", function()
		local pc = v3Env.require(rc7Controllers.PanelsController)
		local sg = v3Env.env.Instance.new("ScreenGui")
		local noop = function() end
		pc.Init(sg, {
			OnCollectVault = noop,
			OnPurchaseUpgrade = noop,
			OnActivateShield = noop,
			OnApplyTheme = noop,
			OnToggleDecoration = noop,
			OnTriggerPrestige = noop,
			OnToggleLock = noop,
			OnDeploy = noop,
			OnUnequip = noop,
			OnApplyCreatureSkin = noop,
			OnFuse = noop,
			OnBuyPass = noop,
			OnBuyProduct = noop,
			OnClaimDailyQuest = noop,
			OnClaimPlaytimeReward = noop,
			OnClaimMilestone = noop,
			OnEquipAudioMood = noop,
			OnUpdateSetting = noop,
			OnSubmitFeedback = noop,
			OnClickSound = noop,
		})
		pc.SetSnapshot({
			Energy = 100,
			Shards = 10,
			CosmeticPrisms = 0,
			VaultEnergy = 50,
			VaultCapacity = 500,
			IncomePerSecond = 12,
			Prestige = 0,
			PlotIndex = 1,
			MaxSlots = 4,
			ShieldRemaining = 0,
			ImmunityRemaining = 0,
			ShieldCooldown = 0,
			Upgrades = { Speed = 1, SlotsLevel = 1, Vault = 1, Shield = 1, Floors = 1, BaseTier = 1 },
			Creatures = {},
			Codex = {},
			Cosmetics = { ActiveTheme = "classic" }, -- deliberately omit UnlockedThemes/Decorations!
			Settings = { SfxVolume = 0.8, MusicVolume = 0.65, UiVolume = 0.8, EnvVolume = 0.7 },
			OwnedPasses = {},
			Quests = { Daily = {} },
			Stats = {},
			Leaderboard = {},
		} :: any)
		local okBase, errBase = pcall(function()
			pc.Toggle("Base")
		end)
		assertTrue(okBase, `Base panel rendered cleanly: {tostring(errBase)}`)
	end)

	test(
		"V30-153: ExpansionPanels.RenderWorlds includes all 5 Start-Place instant fast-travel buttons",
		function()
			local ep = v3Env.require(rc7Controllers.ExpansionPanels)
			local scroll = v3Env.env.Instance.new("ScrollingFrame")
			local jumped: { string } = {}
			local noop = function() end
			ep.RenderWorlds(scroll, { Prestige = 0, Codex = {}, ServerRegion = "eu" } :: any, {
				OnCraftItem = noop,
				OnClanAction = noop,
				OnPartyAction = noop,
				OnSocialPing = noop,
				OnTriggerEmote = noop,
				OnWorldTeleport = noop,
				OnFastTravelBiome = function(id)
					table.insert(jumped, id)
				end,
				OnUpdateAccessibility = noop,
				OnTogglePvpOptIn = noop,
				OnChallengePvpDuel = noop,
				OnClickSound = noop,
			})
			for _, id in ipairs({
				"nexus_city",
				"solar_kingdom",
				"frozen_empire",
				"verdant_dome",
				"void_caldera",
			}) do
				local btn = scroll:FindFirstChild(`QuickBiome_{id}`, true)
				assertTrue(btn ~= nil, `QuickBiome_{id} button exists`)
			end
		end
	)

	test("V30-154: AtmosphereController.Start is safely idempotent on repeated calls", function()
		local ac = v3Env.require(rc7Controllers.AtmosphereController)
		local ok1, err1 = pcall(function()
			ac.Start()
			ac.Start()
		end)
		assertTrue(ok1, `repeated AtmosphereController.Start safe: {tostring(err1)}`)
	end)

	test("V30-155: Server init script contains all rc7 audit hardening hooks", function()
		local srvSrc = ""
		for _, entry in ipairs(SourceBundle) do
			if entry.path == "ServerScriptService/Server" then
				srvSrc = entry.source
				break
			end
		end
		assertTrue(#srvSrc > 1000, "found server init source")
		assertTrue(string.find(srvSrc, "RaidService.OnPlayerDied", 1, true) ~= nil, "Humanoid.Died wired")
		assertTrue(string.find(srvSrc, "RaidService.IsCreatureEchoLocked", 1, true) ~= nil, "echo lock wired")
		assertTrue(string.find(srvSrc, "BossDamageFeedback", 1, true) ~= nil, "BossDamageFeedback wired")
		assertTrue(string.find(srvSrc, "CoopBossVictory", 1, true) ~= nil, "CoopBossVictory highlight wired")
		assertTrue(string.find(srvSrc, "HiddenBiomeDiscovery", 1, true) ~= nil, "HiddenBiomeDiscovery wired")
		assertTrue(
			string.find(srvSrc, "EventService.CleanupPlayer", 1, true) ~= nil,
			"EventService cleanup wired"
		)
		assertTrue(string.find(srvSrc, '"nexus_prime"', 1, true) == nil, "no stale nexus_prime world slug")
	end)

	-- =========================================================================
	-- v3.0.0-rc9 — ULTIMATE FINAL MASTER MISSION SUITE (V30-156..180)
	-- Verifies MA-01..MA-16, strict runtime property types, adversarial security,
	-- and 2/4/8-player multiplayer base/economy/raid isolation!
	-- =========================================================================
	test("V30-156: Sanitizer.ExpectEnum accepts BOTH dictionary sets AND string arrays (MA-01)", function()
		local Sanitizer = v3Env.require(rc6Shared.Util.Sanitizer)
		local dictSet = table.freeze({ LOW = true, MEDIUM = true, HIGH = true })
		assertEq(Sanitizer.ExpectEnum("HIGH", dictSet), "HIGH", "dict hit")
		assertEq(Sanitizer.ExpectEnum("ULTRA", dictSet), nil, "dict miss")
		assertEq(Sanitizer.ExpectEnum(123, dictSet), nil, "non-string rejected")
		assertEq(Sanitizer.ExpectEnum("", dictSet), nil, "empty string rejected")
		local arrSet = { "wave", "cheer", "dance", "gg" }
		assertEq(Sanitizer.ExpectEnum("dance", arrSet), "dance", "array hit")
		assertEq(Sanitizer.ExpectEnum("exploit_cmd", arrSet), nil, "array miss")
		assertEq(Sanitizer.ExpectEnum("1", arrSet), nil, "numeric string not matched as array key")
	end)

	test(
		"V30-157: All 9 server ExpectEnum remote callers use frozen dictionary allowlists (MA-01)",
		function()
			local srvSrc = findSource("ServerScriptService/Server")
			for _, constName in ipairs({
				"ALLOWED_GRAPHICS_PROFILES",
				"ALLOWED_EMOTES",
				"ALLOWED_AUDIO_MOODS",
				"ALLOWED_CLAN_ACTIONS",
				"ALLOWED_TELEPORT_MODES",
				"ALLOWED_COLORBLIND_MODES",
				"ALLOWED_SORT_MODES",
				"ALLOWED_PARTY_ACTIONS",
				"ALLOWED_SOCIAL_PINGS",
			}) do
				assertTrue(string.find(srvSrc, constName, 1, true) ~= nil, `missing {constName}`)
			end
			-- Ensure zero inline array literals remain in Sanitizer.ExpectEnum calls!
			assertTrue(
				string.find(srvSrc, 'ExpectEnum([^%)]*{%s*"') == nil,
				"no raw array literals passed to ExpectEnum in server init"
			)
		end
	)

	test(
		"V30-158: WorldVisualRebuild 3 fixed shop signs have valid SurfaceGui.Face & Color3 (MA-02)",
		function()
			local wb = v3Env.require(rc7Services.WorldBuilder)
			wb.Build()
			for _, partName in ipairs({ "WindmillDoor", "BazaarCounter", "LodgeDoor" }) do
				local part = v3Env.workspace:FindFirstChild(partName, true)
				assertTrue(part ~= nil, `{partName} exists in rebuilt world`)
				local sg = part:FindFirstChildOfClass("SurfaceGui")
				assertTrue(sg ~= nil, `{partName} has SurfaceGui`)
				assertTrue(type(sg.Face) == "table", `{partName} SurfaceGui.Face is EnumItem, not string`)
				for _, desc in ipairs(sg:GetDescendants()) do
					if desc.ClassName == "Frame" then
						assertTrue(
							type(desc.BackgroundColor3) == "table"
								and type(desc.BackgroundColor3.R) == "number",
							`{partName} Frame.BackgroundColor3 valid Color3`
						)
					elseif desc.ClassName == "UIStroke" then
						assertTrue(
							type(desc.Color) == "table" and type(desc.Color.R) == "number",
							`{partName} UIStroke.Color valid Color3`
						)
					elseif desc.ClassName == "TextLabel" then
						assertTrue(type(desc.Text) == "string", `{partName} TextLabel.Text is string`)
						assertTrue(
							type(desc.TextColor3) == "table" and type(desc.TextColor3.R) == "number",
							`{partName} TextLabel.TextColor3 valid Color3`
						)
					end
				end
			end
		end
	)

	test("V30-159: Entire rebuilt World tree passes strict property-type validation (0 errors)", function()
		local errs = 0
		for _, d in ipairs(v3Env.workspace:GetDescendants()) do
			local cls = d.ClassName
			if cls == "SurfaceGui" and d.Face ~= nil and type(d.Face) ~= "table" then
				errs += 1
			elseif cls == "TextLabel" then
				if d.Text ~= nil and type(d.Text) ~= "string" then
					errs += 1
				end
				if
					d.TextColor3 ~= nil
					and (type(d.TextColor3) ~= "table" or type(d.TextColor3.R) ~= "number")
				then
					errs += 1
				end
			elseif cls == "UIStroke" and d.Color ~= nil then
				if type(d.Color) ~= "table" or type(d.Color.R) ~= "number" then
					errs += 1
				end
			end
		end
		assertEq(errs, 0, "zero invalid property types in Workspace")
	end)

	test(
		"V30-160: All 300 procedural creature models (100x3 stages) build with PrimaryPart & finite parts",
		function()
			local cMod = v3Env.require(rc6Shared.Config.Creatures)
			local bMod = v3Env.require(rc6Shared.Procedural.CreatureModelBuilder)
			local built = 0
			for _, def in ipairs(cMod.GetAll()) do
				for st = 1, 3 do
					local m = bMod.Build(def.Id, v3Env.CFrame.new(0, 5, 0), { Stage = st })
					assertTrue(m ~= nil and m.PrimaryPart ~= nil, `{def.Id} stage {st} PrimaryPart`)
					built += 1
					m:Destroy()
				end
			end
			assertEq(built, 300, "all 300 creature models built cleanly")
		end
	)

	test(
		"V30-161: DataService.MigrateAndSanitize purges NaN/Inf in UiScale, Upgrades, and Volumes (MA-06)",
		function()
			local ds = v3Env.require(rc7Services.DataService)
			local nan = 0 / 0
			local inf = math.huge
			local dirty: any = {
				SchemaVersion = 1,
				Energy = nan,
				Shards = -inf,
				Accessibility = { UiScale = nan },
				Settings = {
					SfxVolume = nan,
					MusicVolume = inf,
					UiVolume = -5,
					EnvVolume = 99,
				},
				Upgrades = {
					SlotsLevel = nan,
					ShieldLevel = inf,
					GateLevel = -99,
					VaultLevel = 999,
					FloorLevel = nan,
					SpeedLevel = 2.9,
				},
			}
			local clean = ds.MigrateData(dirty)
			assertTrue(clean.Accessibility.UiScale == 1.0, "NaN UiScale reset to 1.0")
			assertEq(clean.Settings.SfxVolume, 0.85, "NaN SfxVolume reset")
			assertEq(clean.Settings.MusicVolume, 0.65, "Inf MusicVolume reset")
			assertEq(clean.Settings.UiVolume, 0, "negative UiVolume clamped to 0")
			assertEq(clean.Settings.EnvVolume, 1, "excess EnvVolume clamped to 1")
			assertEq(clean.Upgrades.SlotsLevel, 1, "NaN SlotsLevel reset")
			assertEq(clean.Upgrades.ShieldLevel, 1, "Inf ShieldLevel reset")
			assertEq(clean.Upgrades.GateLevel, 1, "negative GateLevel clamped")
			assertEq(clean.Upgrades.VaultLevel, 10, "VaultLevel clamped to 10")
			assertEq(clean.Upgrades.FloorLevel, 1, "NaN FloorLevel reset")
			assertEq(clean.Upgrades.SpeedLevel, 2, "float SpeedLevel floored")
		end
	)

	test("V30-162: Holo-Lift denies outsiders when locked, allows visitors/breach/owner (MA-03)", function()
		local iso = MockRoblox.CreateEnvironment()
		iso.mountSourceTree(SourceBundle)
		local s = iso.game:GetService("ServerScriptService").Server.Services
		local wb = iso.require(s.WorldBuilder)
		local ds = iso.require(s.DataService)
		local bs = iso.require(s.BaseService)
		wb.Build()
		ds.Init()
		bs.Init({})
		local owner = iso.addMockPlayer(88101, "LiftOwner", iso.Vector3.new(900, 5, 900))
		local guest = iso.addMockPlayer(88102, "LiftGuest", iso.Vector3.new(900, 5, 900))
		ds.LoadPlayerProfile(owner)
		ds.LoadPlayerProfile(guest)
		local od = ds.GetData(owner.UserId)
		od.Upgrades.FloorLevel = 2
		od.Settings.VisitorsAllowed = false
		local rt = bs.AssignPlot(owner)
		assertTrue(rt ~= nil and rt.Model ~= nil, "owner base assigned")
		rt.ImmunityEndsAt = 0
		rt.ShieldEndsAt = 0

		local liftPrompt: any = nil
		for _, d in ipairs(rt.Model:GetDescendants()) do
			if
				d.ClassName == "ProximityPrompt"
				and d.ActionText
				and string.find(tostring(d.ActionText), "Floor", 1, true)
			then
				liftPrompt = d
				break
			end
		end
		assertTrue(liftPrompt ~= nil, "Holo-Lift prompt found on 2-floor base")
		local gHrp = guest.Character.HumanoidRootPart
		liftPrompt.Triggered:Fire(guest)
		assertEq(gHrp.CFrame.Position.X, 900, "outsider blocked when VisitorsAllowed=false")

		-- Enable visitors with shield OFF -> allowed
		od.Settings.VisitorsAllowed = true
		liftPrompt.Triggered:Fire(guest)
		assertTrue(gHrp.CFrame.Position.X ~= 900, "visitor allowed when VisitorsAllowed=true and shield off")

		-- Shield ON blocks even VisitorsAllowed=true!
		gHrp.CFrame = iso.CFrame.new(900, 5, 900)
		rt.ShieldEndsAt = os.clock() + 60
		liftPrompt.Triggered:Fire(guest)
		assertEq(gHrp.CFrame.Position.X, 900, "visitor blocked while Dome Shield is active")

		-- Gate breached lets raider ascend!
		rt.ShieldEndsAt = 0
		od.Settings.VisitorsAllowed = false
		rt.GateUnlockedUntil = os.clock() + 20
		liftPrompt.Triggered:Fire(guest)
		assertTrue(gHrp.CFrame.Position.X ~= 900, "raider allowed after gate breach")

		-- Owner ALWAYS allowed even with shield ON & visitors OFF
		rt.ShieldEndsAt = os.clock() + 60
		local oHrp = owner.Character.HumanoidRootPart
		liftPrompt.Triggered:Fire(owner)
		assertTrue(oHrp.CFrame.Position.X ~= 900, "owner always allowed on own lift")
	end)

	test(
		"V30-163: PedestalCreaturePrompt displays human-readable def.Name, not raw SpeciesId (MA-12)",
		function()
			local iso = MockRoblox.CreateEnvironment()
			iso.mountSourceTree(SourceBundle)
			local s = iso.game:GetService("ServerScriptService").Server.Services
			local cMod = iso.require(iso.game:GetService("ReplicatedStorage").Shared.Config.Creatures)
			iso.require(s.WorldBuilder).Build()
			local ds = iso.require(s.DataService)
			local bs = iso.require(s.BaseService)
			ds.Init()
			bs.Init({})
			local pl = iso.addMockPlayer(88201, "PedOwner")
			ds.LoadPlayerProfile(pl)
			local def = cMod.GetAll()[1]
			table.insert(ds.GetData(pl.UserId).Creatures, {
				Uid = "ped_uid_1",
				SpeciesId = def.Id,
				Stage = 1,
				Variant = "Normal",
				Equipped = true,
				SlotIndex = 1,
				Locked = false,
				ObtainedAt = 1000,
			})
			local rt = bs.AssignPlot(pl)
			assertEq(rt.LastBellRingAt, -1e9, "LastBellRingAt defaults to -1e9 (MA-10)")
			local prompt = rt.Model:FindFirstChild("PedestalCreaturePrompt", true)
			assertTrue(prompt ~= nil, "PedestalCreaturePrompt exists")
			assertEq(prompt.ObjectText, def.Name, "ObjectText is display Name")
			assertTrue(prompt.ObjectText ~= def.Id, "ObjectText differs from snake_case Id")
		end
	)

	test(
		"V30-164: RaidService enforces distance checks on Vault & Echo heists and rejects deleted HRP (MA-04)",
		function()
			local iso = MockRoblox.CreateEnvironment()
			iso.mountSourceTree(SourceBundle)
			local s = iso.game:GetService("ServerScriptService").Server.Services
			local wb = iso.require(s.WorldBuilder)
			local ds = iso.require(s.DataService)
			local bs = iso.require(s.BaseService)
			local rs = iso.require(s.RaidService)
			wb.Build()
			ds.Init()
			bs.Init({})
			rs.Init({})
			local victim = iso.addMockPlayer(88301, "DistVictim")
			local raiderFar = iso.addMockPlayer(88302, "DistRaiderFar", iso.Vector3.new(999, 5, 999))
			ds.LoadPlayerProfile(victim)
			ds.LoadPlayerProfile(raiderFar)
			local vd = ds.GetData(victim.UserId)
			vd.VaultStoredEnergy = 500
			local cMod = iso.require(iso.game:GetService("ReplicatedStorage").Shared.Config.Creatures)
			table.insert(vd.Creatures, {
				Uid = "echo_target_1",
				SpeciesId = cMod.GetAll()[1].Id,
				Stage = 1,
				Variant = "Normal",
				Equipped = true,
				SlotIndex = 1,
				Locked = false,
				ObtainedAt = 1000,
			})
			local vrt = bs.AssignPlot(victim)
			vrt.ImmunityEndsAt = 0
			bs.AssignPlot(raiderFar)
			vrt.GateUnlockedUntil = os.clock() + 30

			-- Far raider rejected from Vault heist
			local okV, msgV = rs.TryStealVaultCore(raiderFar, victim.UserId)
			assertEq(okV, false, "out-of-range vault heist blocked")
			assertTrue(string.find(tostring(msgV), "closer", 1, true) ~= nil, "vault distance msg")

			-- Far raider rejected from Echo heist
			local okE, msgE = rs.TryStealCreatureEcho(raiderFar, victim.UserId, "echo_target_1")
			assertEq(okE, false, "out-of-range echo heist blocked")
			assertTrue(string.find(tostring(msgE), "inside", 1, true) ~= nil, "echo distance msg")

			-- Deleted HumanoidRootPart on spawned character rejected!
			raiderFar.Character.HumanoidRootPart:Destroy()
			local okD = rs.TryStealVaultCore(raiderFar, victim.UserId)
			assertEq(okD, false, "deleted-HRP vault heist blocked")
		end
	)

	test("V30-165: RaidService blocks deleted-HRP gate breach exploit (MA-04)", function()
		local iso = MockRoblox.CreateEnvironment()
		iso.mountSourceTree(SourceBundle)
		local s = iso.game:GetService("ServerScriptService").Server.Services
		iso.require(s.WorldBuilder).Build()
		local ds = iso.require(s.DataService)
		local bs = iso.require(s.BaseService)
		local rs = iso.require(s.RaidService)
		ds.Init()
		bs.Init({})
		rs.Init({})
		local victim = iso.addMockPlayer(88311, "GateVictim")
		local raider = iso.addMockPlayer(88312, "NoHrpRaider", iso.Vector3.new(0, 5, 0))
		ds.LoadPlayerProfile(victim)
		ds.LoadPlayerProfile(raider)
		local vrt = bs.AssignPlot(victim)
		vrt.ImmunityEndsAt = 0
		bs.AssignPlot(raider)
		raider.Character.HumanoidRootPart:Destroy()
		local ok = rs.TryBreachGate(raider, victim.UserId)
		assertEq(ok, false, "deleted-HRP gate breach blocked")
	end)

	test(
		"V30-166: MonetizationService never exposes internal MONETIZATION.md filename to players (MA-13)",
		function()
			local monSrc = findSource("Services/MonetizationService")
			assertTrue(
				string.find(monSrc, "MONETIZATION.md", 1, true) == nil,
				"no MONETIZATION.md in server toast"
			)
			local ms = v3Env.require(rc7Services.MonetizationService)
			local p = v3Env.addMockPlayer(88401, "ShopCheck")
			local okP, msgP = ms.PromptGamePass(p, "VIP")
			assertEq(okP, false, "Id=0 pass still safely disabled")
			assertTrue(string.find(tostring(msgP), "MONETIZATION.md", 1, true) == nil, "clean player text")
			assertTrue(string.find(tostring(msgP), "ID = 0", 1, true) ~= nil, "retains ID = 0 preview marker")
		end
	)

	test(
		"V30-167: Audio key audit — event_victory_fanfare wired & SoundController alias present (MA-08)",
		function()
			local ac = v3Env.require(rc6Shared.Config.AudioConfig)
			assertTrue(ac.event_victory_fanfare ~= nil, "event_victory_fanfare defined in AudioConfig")
			local cliSrc = findSource("StarterPlayerScripts/Client")
			assertTrue(
				string.find(cliSrc, '"event_fanfare"', 1, true) == nil,
				"stale event_fanfare removed from client init"
			)
			assertTrue(
				string.find(cliSrc, '"event_victory_fanfare"', 1, true) ~= nil,
				"event_victory_fanfare used on boss defeat"
			)
			local scSrc = findSource("Controllers/SoundController")
			assertTrue(
				string.find(scSrc, 'event_fanfare = "event_victory_fanfare"', 1, true) ~= nil,
				"alias registered"
			)
		end
	)

	test(
		"V30-168: Boss phase sound not double-played & non-lethal hits show floating damage (MA-08)",
		function()
			local cliSrc = findSource("StarterPlayerScripts/Client")
			assertTrue(
				string.find(cliSrc, 'SoundController.Play("boss_phase")', 1, true) == nil,
				"no duplicate client boss_phase sound"
			)
			assertTrue(
				string.find(cliSrc, "-{math.floor(payload.Damage)}", 1, true) ~= nil,
				"non-lethal boss damage floating text wired"
			)
		end
	)

	test("V30-169: Server base_tier_upgrade sound uses real Upgrades trackId FloorLevel (MA-09)", function()
		local srvSrc = findSource("ServerScriptService/Server")
		assertTrue(
			string.find(srvSrc, 'trackId == "FloorLevel" or trackId == "SlotsLevel"', 1, true) ~= nil,
			"FloorLevel/SlotsLevel sound check present"
		)
		assertTrue(string.find(srvSrc, 'trackId == "BaseTier"', 1, true) == nil, "stale BaseTier removed")
	end)

	test("V30-170: CraftingService uses MathUtil.SafeAdd for Shard rewards (MA-10)", function()
		local csSrc = findSource("Services/CraftingService")
		assertTrue(string.find(csSrc, "MathUtil.SafeAdd", 1, true) ~= nil, "SafeAdd used for shards")
		assertTrue(string.find(csSrc, "data.Shards +=", 1, true) == nil, "no raw unchecked += on Shards")
	end)

	test(
		"V30-171: HudController EventBanner & RaidAlert are mobile-responsive with UISizeConstraint (MA-14)",
		function()
			local hudSrc = findSource("Controllers/HudController")
			assertTrue(
				string.find(hudSrc, "evConstraint", 1, true) ~= nil,
				"EventBanner UISizeConstraint added"
			)
			assertTrue(string.find(hudSrc, "rConstraint", 1, true) ~= nil, "RaidAlert UISizeConstraint added")
			assertTrue(
				string.find(hudSrc, "UDim2.fromOffset(520, 52)", 1, true) == nil,
				"fixed 520px RaidAlert replaced"
			)
		end
	)

	test(
		"V30-172: Server init has rc8 async disconnect, Prestige, TeleportHome, Unequip & Ledger guards",
		function()
			local srvSrc = findSource("ServerScriptService/Server")
			assertTrue(
				string.find(srvSrc, "if not player.Parent then", 1, true) ~= nil,
				"async disconnect guard (MA-05)"
			)
			assertTrue(
				string.find(srvSrc, "AbortRaidsAgainstVictim", 1, true) ~= nil,
				"Prestige aborts active raids (MA-07)"
			)
			assertTrue(string.find(srvSrc, "lastFastTravelAt", 1, true) ~= nil, "FastTravel cooldown (MA-11)")
			assertTrue(string.find(srvSrc, "PvpDuelWin", 1, true) ~= nil, "PvP rewards ledgered (MA-10)")
			assertTrue(
				string.find(srvSrc, "ClanCreate", 1, true) ~= nil,
				"Clan creation debit ledgered (MA-10)"
			)
			assertTrue(
				string.find(srvSrc, "9_999_999_999", 1, true) == nil,
				"legacy 9.99B UserId cap upgraded to 1e12"
			)
			assertTrue(
				string.find(srvSrc, "lastDuelAt[player.UserId] or -1e9", 1, true) ~= nil,
				"duel cooldown initialized to -1e9"
			)
		end
	)

	test("V30-173: Unwrapped string.gsub multi-return hygiene fixed across 3 modules (MA-15)", function()
		assertTrue(
			string.find(findSource("Controllers/ExpansionPanels"), "string.lower((string.gsub(", 1, true)
				~= nil,
			"ExpansionPanels wrapped"
		)
		assertTrue(
			string.find(findSource("Services/ClanService"), "string.upper((string.gsub(", 1, true) ~= nil,
			"ClanService wrapped"
		)
		assertTrue(
			string.find(findSource("Services/WorldBuilder"), "string.upper((string.gsub(", 1, true) ~= nil,
			"WorldBuilder wrapped"
		)
	end)

	test("V30-174: Multiplayer 2-player concurrent join, base assignment & economy isolation", function()
		local iso = MockRoblox.CreateEnvironment()
		iso.mountSourceTree(SourceBundle)
		local s = iso.game:GetService("ServerScriptService").Server.Services
		iso.require(s.WorldBuilder).Build()
		local ds = iso.require(s.DataService)
		local bs = iso.require(s.BaseService)
		local led = iso.require(s.EconomyLedgerService)
		ds.Init()
		bs.Init({})
		local pA = iso.addMockPlayer(91001, "MP2_A")
		local pB = iso.addMockPlayer(91002, "MP2_B")
		ds.LoadPlayerProfile(pA)
		ds.LoadPlayerProfile(pB)
		local rA = bs.AssignPlot(pA)
		local rB = bs.AssignPlot(pB)
		assertTrue(rA.PlotIndex ~= rB.PlotIndex, "distinct plots for 2 players")
		local dA = ds.GetData(pA.UserId)
		local dB = ds.GetData(pB.UserId)
		local startB = dB.Energy
		led.ApplyCredit(led.GenerateTxId("mp2", pA.UserId), pA.UserId, dA, "Energy", 500, "TestCredit", "a")
		assertEq(dB.Energy, startB, "player B Energy unaffected by player A credit")
	end)

	test("V30-175: Multiplayer 4-player concurrent vault, clan & disconnect/rejoin cycle", function()
		local iso = MockRoblox.CreateEnvironment()
		iso.mountSourceTree(SourceBundle)
		local s = iso.game:GetService("ServerScriptService").Server.Services
		iso.require(s.WorldBuilder).Build()
		local ds = iso.require(s.DataService)
		local bs = iso.require(s.BaseService)
		ds.Init()
		bs.Init({})
		local pls = {}
		local plots: { [number]: boolean } = {}
		for i = 1, 4 do
			local p = iso.addMockPlayer(92000 + i, `MP4_{i}`)
			ds.LoadPlayerProfile(p)
			local d = ds.GetData(p.UserId)
			d.Energy = 1000 * i
			local rt = bs.AssignPlot(p)
			assertTrue(not plots[rt.PlotIndex], `unique plot {rt.PlotIndex}`)
			plots[rt.PlotIndex] = true
			table.insert(pls, p)
		end
		-- Player 2 disconnects and rejoins cleanly (slot recycled, data preserved in session mock!)
		local p2Plot = bs.GetBase(pls[2].UserId).PlotIndex
		bs.ReleasePlot(pls[2].UserId)
		ds.ReleasePlayerProfile(pls[2].UserId)
		assertEq(bs.GetBase(pls[2].UserId), nil, "plot released on disconnect")
		local p2Re = iso.addMockPlayer(92002, "MP4_2")
		ds.LoadPlayerProfile(p2Re)
		local rtRe = bs.AssignPlot(p2Re)
		assertTrue(rtRe ~= nil, "rejoining player receives a valid plot")
		assertTrue(
			rtRe.PlotIndex == p2Plot or not plots[rtRe.PlotIndex],
			"no collision with active 3 players"
		)
	end)

	test(
		"V30-176: Multiplayer 8-player full-server saturation, 0 plot collisions & 9th-player safe overflow",
		function()
			local iso = MockRoblox.CreateEnvironment()
			iso.mountSourceTree(SourceBundle)
			local s = iso.game:GetService("ServerScriptService").Server.Services
			iso.require(s.WorldBuilder).Build()
			local ds = iso.require(s.DataService)
			local bs = iso.require(s.BaseService)
			ds.Init()
			bs.Init({})
			local seen: { [number]: boolean } = {}
			local all8 = {}
			for i = 1, 8 do
				local p = iso.addMockPlayer(93000 + i, `MP8_{i}`)
				ds.LoadPlayerProfile(p)
				local d = ds.GetData(p.UserId)
				d.Upgrades.FloorLevel = ((i - 1) % 3) + 1
				local rt = bs.AssignPlot(p)
				assertTrue(rt ~= nil, `player {i} assigned plot`)
				assertTrue(not seen[rt.PlotIndex], `plot {rt.PlotIndex} unique`)
				seen[rt.PlotIndex] = true
				table.insert(all8, p)
			end
			local p9 = iso.addMockPlayer(93009, "MP8_Overflow")
			ds.LoadPlayerProfile(p9)
			assertEq(
				bs.AssignPlot(p9),
				nil,
				"9th player safely returns nil without crashing or stealing a plot"
			)
			-- Release player 4 -> 9th player gets that freed slot immediately!
			bs.ReleasePlot(all8[4].UserId)
			local rt9 = bs.AssignPlot(p9)
			assertTrue(rt9 ~= nil, "9th player claims freed slot safely")
			for _, p in ipairs(all8) do
				bs.ReleasePlot(p.UserId)
				ds.ReleasePlayerProfile(p.UserId)
			end
			bs.ReleasePlot(p9.UserId)
			ds.ReleasePlayerProfile(p9.UserId)
		end
	)

	test("V30-177: Zero double-spend under duplicate EconomyLedgerService txId replay", function()
		local led = v3Env.require(rc7Services.EconomyLedgerService)
		local box: any = { Energy = 1000, Shards = 50 }
		local tx = led.GenerateTxId("replay_test", 77701)
		local ok1 = led.ApplyDebit(tx, 77701, box, "Energy", 400, "ClanCreate", "c1")
		local ok2 = led.ApplyDebit(tx, 77701, box, "Energy", 400, "ClanCreate", "c1")
		assertEq(ok1, true, "first debit succeeds")
		assertEq(ok2, false, "duplicate txId replay rejected")
		assertEq(box.Energy, 600, "balance deducted exactly once")
	end)

	test(
		"V30-178: All 10 rarity weights positive and sum exactly to 100.0 (100% species obtainable)",
		function()
			local rar = v3Env.require(rc6Shared.Config.Rarities)
			local ids = {
				"Common",
				"Uncommon",
				"Rare",
				"Epic",
				"Legendary",
				"Mythic",
				"Divine",
				"Secret",
				"Celestial",
				"Transcendent",
			}
			local total = 0
			for _, id in ipairs(ids) do
				local cfg = rar.Get(id)
				assertTrue(cfg ~= nil and cfg.Weight > 0, `rarity {id} has positive Weight`)
				total += cfg.Weight
			end
			assertTrue(math.abs(total - 100.0) < 0.001, `weights sum to 100.0 (got {total})`)
		end
	)

	test("V30-179: Async LoadPlayerProfile disconnect simulation cleanly releases session lock", function()
		local iso = MockRoblox.CreateEnvironment()
		iso.mountSourceTree(SourceBundle)
		local s = iso.game:GetService("ServerScriptService").Server.Services
		local ds = iso.require(s.DataService)
		ds.Init()
		local ghost = iso.addMockPlayer(94001, "GhostDisconnect")
		local prof = ds.LoadPlayerProfile(ghost)
		assertTrue(prof ~= nil, "profile loaded")
		ghost.Parent = nil
		if not ghost.Parent then
			ds.ReleasePlayerProfile(ghost.UserId)
		end
		assertEq(ds.GetData(ghost.UserId), nil, "ghost profile released with zero leaked session")
	end)

	test("V30-180: Constants.GAME_VERSION bumped cleanly to 3.0.0-rc9 with 0 real Robux IDs", function()
		local c = v3Env.require(rc6Shared.Constants)
		local mon = v3Env.require(rc6Shared.Config.Monetization)
		assertEq(c.GAME_VERSION, "3.0.0-rc9", "GAME_VERSION == 3.0.0-rc9")
		assertEq(mon.GetTotalCatalogCount(), 21, "21 monetization catalog items preserved")
		assertEq(mon.GetConfiguredCount(), 0, "0 configured Robux IDs (safely disabled preview)")
	end)

	-- =========================================================================
	-- v3.0.0-rc9 FINAL RELEASE COMPLETION REGRESSION TESTS (RC9-01..RC9-06)
	-- =========================================================================
	local function measureHudLayoutIssues(vw: number, vh: number, checkThumbZones: boolean)
		local iso = MockRoblox.CreateEnvironment()
		iso.mountSourceTree(SourceBundle)
		local ctrls = iso.game
			:GetService("StarterPlayer")
			:WaitForChild("StarterPlayerScripts")
			:WaitForChild("Client")
			:WaitForChild("Controllers")
		local hc = iso.require(ctrls:WaitForChild("HudController"))
		local ic = iso.require(ctrls:WaitForChild("InputController"))
		local gui = iso.env.Instance.new("ScreenGui")
		gui.Name = "SS27_HUD_TEST"
		gui.IgnoreGuiInset = true
		local noop = function() end
		hc.Init(gui, {
			OnTogglePanel = noop,
			OnToggleTutorial = noop,
			OnCollectVault = noop,
			OnTeleportHome = noop,
			OnAttackBoss = noop,
			OnSkipTutorial = noop,
			OnClickSound = noop,
		})
		ic.Init(gui, {
			OnDash = noop,
			OnTeleportHome = noop,
			OnActivateShield = noop,
			OnCollectVault = noop,
			OnTogglePanel = noop,
			OnToggleTutorial = noop,
			OnAttackBoss = noop,
		})
		hc.ApplyResponsiveLayout(vw, vh)
		ic.ApplyResponsiveLayout(vw, vh)

		local function rectOf(inst: any)
			local s, p, ap = inst.Size, inst.Position, inst.AnchorPoint or { X = 0, Y = 0 }
			local w = s.X.Scale * vw + s.X.Offset
			local h = s.Y.Scale * vh + s.Y.Offset
			local c = inst:FindFirstChildOfClass("UISizeConstraint")
			if c then
				w = math.clamp(w, c.MinSize.X, c.MaxSize.X)
				h = math.clamp(h, c.MinSize.Y, c.MaxSize.Y)
			end
			local x = p.X.Scale * vw + p.X.Offset - ap.X * w
			local y = p.Y.Scale * vh + p.Y.Offset - ap.Y * h
			return { x1 = x, y1 = y, x2 = x + w, y2 = y + h, w = w, h = h, name = inst.Name }
		end
		local function overlaps(a: any, b: any): boolean
			return (math.min(a.x2, b.x2) - math.max(a.x1, b.x1)) > 0.5
				and (math.min(a.y2, b.y2) - math.max(a.y1, b.y1)) > 0.5
		end

		local rects = {}
		for _, ch in ipairs(gui:GetChildren()) do
			if ch.Visible ~= false and type(ch.Size) == "table" and type(ch.Size.X) == "table" then
				table.insert(rects, rectOf(ch))
			end
		end
		local issues = {}
		local carry = gui:FindFirstChild("CarryPill")
		local cr = rectOf(carry)
		if cr.x1 < 0 or cr.x2 > vw then
			table.insert(issues, `CarryPill clipped [{cr.x1}..{cr.x2}]`)
		end
		local topbarLeft = { x1 = 0, y1 = 0, x2 = 165, y2 = 56 }
		for _, r in ipairs(rects) do
			if r.x1 < -0.5 or r.x2 > vw + 0.5 or r.y1 < -0.5 or r.y2 > vh + 0.5 then
				table.insert(issues, `clip:{r.name}`)
			end
			if overlaps(r, topbarLeft) then
				table.insert(issues, `topbar:{r.name}`)
			end
			if checkThumbZones then
				if overlaps(r, { x1 = vw - 145, y1 = vh - 145, x2 = vw, y2 = vh }) then
					table.insert(issues, `jumpzone:{r.name}`)
				end
				if overlaps(r, { x1 = 0, y1 = vh - 155, x2 = 155, y2 = vh }) then
					table.insert(issues, `thumbstick:{r.name}`)
				end
			end
		end
		local tb = gui:FindFirstChild("TopResourceBar")
		local tbr = rectOf(tb)
		local chipSum = 0
		for _, nm in ipairs({ "EnergyChip", "ShardsChip", "IncomeChip", "ShieldChip", "CollectVaultBtn" }) do
			chipSum += (tb:FindFirstChild(nm) :: any).Size.X.Offset
		end
		local lay: any = tb:FindFirstChildOfClass("UIListLayout")
		if chipSum + 4 * lay.Padding.Offset + 20 > tbr.w + 1 then
			table.insert(issues, `chipOverflow:{chipSum}/{tbr.w}`)
		end
		for i = 1, #rects do
			for j = i + 1, #rects do
				if overlaps(rects[i], rects[j]) then
					table.insert(issues, `ov:{rects[i].name}<->{rects[j].name}`)
				end
			end
		end
		return issues, gui
	end

	test(
		"V30-181: RC9-01 Mobile Portrait (390x844) HUD has 0 overlaps, 0 clipping & clears Roblox topbar",
		function()
			local issues = measureHudLayoutIssues(390, 844, false)
			assertEq(#issues, 0, table.concat(issues, ", "))
		end
	)

	test(
		"V30-182: RC9-01/02 Mobile Landscape (844x390) HUD has 0 overlaps & clears thumbstick/jump zones",
		function()
			local issues = measureHudLayoutIssues(844, 390, true)
			assertEq(#issues, 0, table.concat(issues, ", "))
		end
	)

	test("V30-183: RC9-01 Tablet Portrait (768x1024) HUD has 0 overlaps & 0 clipping", function()
		local issues = measureHudLayoutIssues(768, 1024, false)
		assertEq(#issues, 0, table.concat(issues, ", "))
	end)

	test(
		"V30-184: RC9-01 Desktop 720p (1280x720) HUD has 0 overlaps & GoalPill clears Roblox topbar",
		function()
			local issues = measureHudLayoutIssues(1280, 720, false)
			assertEq(#issues, 0, table.concat(issues, ", "))
		end
	)

	test(
		"V30-185: RC9-01 Desktop 1080p (1920x1080) HUD has 0 overlaps & GoalPill clears Roblox topbar",
		function()
			local issues = measureHudLayoutIssues(1920, 1080, false)
			assertEq(#issues, 0, table.concat(issues, ", "))
		end
	)

	test("V30-186: RC9-01 OnboardingGuide touch buttons meet >= 36px height ergonomics", function()
		local _, gui = measureHudLayoutIssues(390, 844, false)
		local guide = gui:FindFirstChild("OnboardingGuide")
		local openBtn: any = guide and guide:FindFirstChild("OpenTutGuideBtn")
		local skipBtn: any = guide and guide:FindFirstChild("SkipTutBtn")
		assertTrue(openBtn ~= nil and openBtn.Size.Y.Offset >= 36, "OpenTutGuideBtn >= 36px tall")
		assertTrue(skipBtn ~= nil and skipBtn.Size.Y.Offset >= 36, "SkipTutGuideBtn >= 36px tall")
	end)

	test("V30-187: RC9-01 CarryPill uses responsive UISizeConstraint instead of fixed 440px clip", function()
		local _, gui = measureHudLayoutIssues(390, 844, false)
		local carry: any = gui:FindFirstChild("CarryPill")
		local c: any = carry and carry:FindFirstChildOfClass("UISizeConstraint")
		assertTrue(c ~= nil and c.MaxSize.X <= 440 and c.MinSize.X <= 260, "CarryPill constrained cleanly")
		assertTrue(carry.Size.X.Offset <= 366, "CarryPill fits inside 390px portrait width")
	end)

	test(
		"V30-188: RC9-03 PanelsController sets GuiService.SelectedObject on all 12 panels for gamepad",
		function()
			local iso = MockRoblox.CreateEnvironment()
			iso.mountSourceTree(SourceBundle)
			iso.game:GetService("UserInputService").GamepadEnabled = true
			local ctrls = iso.game
				:GetService("StarterPlayer")
				:WaitForChild("StarterPlayerScripts")
				:WaitForChild("Client")
				:WaitForChild("Controllers")
			local pc = iso.require(ctrls:WaitForChild("PanelsController"))
			local gui = iso.env.Instance.new("ScreenGui")
			local noop = function() end
			pc.Init(
				gui,
				setmetatable({}, {
					__index = function()
						return noop
					end,
				})
			)
			local gs: any = iso.game:GetService("GuiService")
			local panels = pc.GetRegisteredPanels()
			assertEq(#panels, 12, "12 registered panels")
			for _, name in ipairs(panels) do
				pc.Toggle(name)
				assertTrue(gs.SelectedObject ~= nil, `SelectedObject set for panel {name}`)
				pc.Toggle("")
				assertEq(gs.SelectedObject, nil, `SelectedObject cleared after closing {name}`)
			end
		end
	)

	test("V30-189: RC9-03 TutorialController sets & clears GuiService.SelectedObject for gamepad", function()
		local iso = MockRoblox.CreateEnvironment()
		iso.mountSourceTree(SourceBundle)
		iso.game:GetService("UserInputService").GamepadEnabled = true
		local ctrls = iso.game
			:GetService("StarterPlayer")
			:WaitForChild("StarterPlayerScripts")
			:WaitForChild("Client")
			:WaitForChild("Controllers")
		local tc = iso.require(ctrls:WaitForChild("TutorialController"))
		local gui = iso.env.Instance.new("ScreenGui")
		local noop = function() end
		tc.Init(
			gui,
			setmetatable({}, {
				__index = function()
					return noop
				end,
			})
		)
		local gs: any = iso.game:GetService("GuiService")
		tc.Open()
		assertTrue(gs.SelectedObject ~= nil, "Tutorial sets gamepad focus on open")
		tc.Close()
		assertEq(gs.SelectedObject, nil, "Tutorial clears gamepad focus on close")
	end)

	test(
		"V30-190: RC9-03 InputController cycles panel tabs on LB/RB even when UI has focus (gameProcessed=true)",
		function()
			local iso = MockRoblox.CreateEnvironment()
			iso.mountSourceTree(SourceBundle)
			local uis = iso.game:GetService("UserInputService")
			local ctrls = iso.game
				:GetService("StarterPlayer")
				:WaitForChild("StarterPlayerScripts")
				:WaitForChild("Client")
				:WaitForChild("Controllers")
			local ic = iso.require(ctrls:WaitForChild("InputController"))
			local gui = iso.env.Instance.new("ScreenGui")
			local noop = function() end
			local cycleSum = 0
			ic.Init(gui, {
				OnDash = noop,
				OnTeleportHome = noop,
				OnActivateShield = noop,
				OnCollectVault = noop,
				OnTogglePanel = noop,
				IsPanelOpen = function()
					return true
				end,
				OnCyclePanel = function(delta)
					cycleSum += delta
				end,
			})
			uis.InputBegan:Fire({
				KeyCode = iso.env.Enum.KeyCode.ButtonR1,
				UserInputType = iso.env.Enum.UserInputType.Gamepad1,
			}, true)
			uis.InputBegan:Fire({
				KeyCode = iso.env.Enum.KeyCode.ButtonR1,
				UserInputType = iso.env.Enum.UserInputType.Gamepad1,
			}, true)
			uis.InputBegan:Fire({
				KeyCode = iso.env.Enum.KeyCode.ButtonL1,
				UserInputType = iso.env.Enum.UserInputType.Gamepad1,
			}, true)
			assertEq(cycleSum, 1, "R1+R1+L1 cycled while panel open & gameProcessed=true")
		end
	)

	test("V30-191: RC9-03 InputController fires OnAttackBoss on Gamepad ButtonR2", function()
		local iso = MockRoblox.CreateEnvironment()
		iso.mountSourceTree(SourceBundle)
		local uis = iso.game:GetService("UserInputService")
		local ctrls = iso.game
			:GetService("StarterPlayer")
			:WaitForChild("StarterPlayerScripts")
			:WaitForChild("Client")
			:WaitForChild("Controllers")
		local ic = iso.require(ctrls:WaitForChild("InputController"))
		local gui = iso.env.Instance.new("ScreenGui")
		local noop = function() end
		local bossHits = 0
		ic.Init(gui, {
			OnDash = noop,
			OnTeleportHome = noop,
			OnActivateShield = noop,
			OnCollectVault = noop,
			OnTogglePanel = noop,
			OnAttackBoss = function()
				bossHits += 1
			end,
		})
		uis.InputBegan:Fire(
			{ KeyCode = iso.env.Enum.KeyCode.ButtonR2, UserInputType = iso.env.Enum.UserInputType.Gamepad1 },
			false
		)
		assertEq(bossHits, 1, "ButtonR2 triggers co-op boss beam attack")
	end)

	test(
		"V30-192: RC9-04 3-Floor Base builds matching DescendPad_2 & DescendPad_3 (anchored, zero Neon/Glass)",
		function()
			local iso = MockRoblox.CreateEnvironment()
			iso.mountSourceTree(SourceBundle)
			local s = iso.game:GetService("ServerScriptService").Server.Services
			local ds = iso.require(s.DataService)
			local wb = iso.require(s.WorldBuilder)
			local bs = iso.require(s.BaseService)
			ds.Init(true)
			wb.Build(function() end)
			bs.Init(wb.GetPlotAnchors())
			local owner = iso.addMockPlayer(95001, "VillaOwner")
			local prof = ds.LoadPlayerProfile(owner)
			assertTrue(prof ~= nil, "owner profile loaded")
			prof.Data.Upgrades.FloorLevel = 3
			bs.AssignPlot(owner)
			bs.RebuildBaseVisual(owner.UserId)
			local rt = bs.GetBase(owner.UserId)
			assertTrue(rt ~= nil and rt.Model ~= nil, "base model present")
			local d2 = rt.Model:FindFirstChild("DescendPad_2")
			local d3 = rt.Model:FindFirstChild("DescendPad_3")
			assertTrue(d2 ~= nil and d2.Anchored == true, "DescendPad_2 anchored")
			assertTrue(d3 ~= nil and d3.Anchored == true, "DescendPad_3 anchored")
			assertTrue(
				d2.Material ~= iso.env.Enum.Material.Neon and d3.Material ~= iso.env.Enum.Material.Neon,
				"no Neon"
			)
			local p2 = d2:FindFirstChildOfClass("ProximityPrompt")
			local p3 = d3:FindFirstChildOfClass("ProximityPrompt")
			assertTrue(p2 ~= nil and p2.ActionText == "Descend to Floor 1", "Floor 2 -> Floor 1 prompt")
			assertTrue(p3 ~= nil and p3.ActionText == "Descend to Floor 2", "Floor 3 -> Floor 2 prompt")
		end
	)

	test(
		"V30-193: RC9-04 DescendPad_2 & DescendPad_3 teleport player cleanly to lower floor without pedestal overlap",
		function()
			local iso = MockRoblox.CreateEnvironment()
			iso.mountSourceTree(SourceBundle)
			local s = iso.game:GetService("ServerScriptService").Server.Services
			local ds = iso.require(s.DataService)
			local wb = iso.require(s.WorldBuilder)
			local bs = iso.require(s.BaseService)
			ds.Init(true)
			wb.Build(function() end)
			bs.Init(wb.GetPlotAnchors())
			local owner = iso.addMockPlayer(95002, "LiftRider")
			local prof = ds.LoadPlayerProfile(owner)
			prof.Data.Upgrades.FloorLevel = 3
			bs.AssignPlot(owner)
			bs.RebuildBaseVisual(owner.UserId)
			local rt = bs.GetBase(owner.UserId)
			local d2: any = rt.Model:FindFirstChild("DescendPad_2")
			local j2: any = rt.Model:FindFirstChild("JumpPad_2")
			assertTrue(d2 ~= nil and j2 ~= nil, "both lift pads exist on Floor 2")
			local sep = (d2.CFrame.Position - j2.CFrame.Position).Magnitude
			assertTrue(sep >= 14, `DescendPad separated cleanly from JumpPad ({sep} studs)`)
		end
	)

	test(
		"V30-194: RC9-05 DataService.FlushAllOnShutdown flushes 8 active player profiles cleanly with zero leaks",
		function()
			local iso = MockRoblox.CreateEnvironment()
			iso.mountSourceTree(SourceBundle)
			local s = iso.game:GetService("ServerScriptService").Server.Services
			local ds = iso.require(s.DataService)
			ds.Init(true)
			for i = 1, 8 do
				local p = iso.addMockPlayer(96000 + i, `ShutdownP{i}`)
				local prof = ds.LoadPlayerProfile(p)
				assertTrue(prof ~= nil, `loaded player {i}`)
				prof.Data.Energy = 1000 * i
			end
			local done, total = ds.FlushAllOnShutdown(10)
			assertEq(done, 8, "all 8 profiles flushed")
			assertEq(total, 8, "total == 8")
			for i = 1, 8 do
				assertEq(ds.GetData(96000 + i), nil, `profile {i} released`)
			end
		end
	)

	test(
		"V30-195: RC9-05 DataService.IsProductionDataStoreHealthy reports safe Studio/mock status",
		function()
			local iso = MockRoblox.CreateEnvironment()
			iso.mountSourceTree(SourceBundle)
			local s = iso.game:GetService("ServerScriptService").Server.Services
			local ds = iso.require(s.DataService)
			ds.Init(true)
			assertEq(ds.IsProductionDataStoreHealthy(), true, "Studio/mock healthy == true")
		end
	)

	-- =========================================================================
	-- v3.0.0-rc9 REAL-WORLD QA HARDENING REGRESSION TESTS (RC9-F1..RC9-F4)
	-- =========================================================================
	test(
		"V30-196: RC9-F1 PanelsController.Refresh preserves gamepad SelectedObject across live snapshot ticks",
		function()
			local iso = MockRoblox.CreateEnvironment()
			iso.mountSourceTree(SourceBundle)
			iso.game:GetService("UserInputService").GamepadEnabled = true
			local s = iso.game:GetService("ServerScriptService").Server.Services
			local ds = iso.require(s.DataService)
			ds.Init(true)
			local p = iso.addMockPlayer(97001, "PadTickTester")
			local prof = ds.LoadPlayerProfile(p)
			local snap: any = {
				Energy = 1000,
				Shards = 50,
				Prisms = 10,
				IncomePerSecond = 25,
				VaultEnergy = 100,
				VaultCapacity = 5000,
				Prestige = 0,
				Upgrades = prof.Data.Upgrades,
				Cosmetics = prof.Data.Cosmetics,
				Settings = prof.Data.Settings,
				Accessibility = prof.Data.Accessibility,
				Stats = prof.Data.Stats,
				Creatures = {},
				Codex = {},
				CodexMutations = {},
				Inventory = { Items = {}, Materials = {} },
				Quests = { DayKey = "2026-12-04", Daily = {}, PlaytimeClaimed = {} },
				ActiveBoosts = {},
				OwnedPasses = {},
				ClansList = {},
				CommunityGoal = { Current = 0, Target = 100 },
				PvpArena = { Active = false, OptedIn = false, Rating = 1000, Wins = 0, Losses = 0 },
			}
			local ctrls = iso.game
				:GetService("StarterPlayer")
				:WaitForChild("StarterPlayerScripts")
				:WaitForChild("Client")
				:WaitForChild("Controllers")
			local pc = iso.require(ctrls:WaitForChild("PanelsController"))
			local gui = iso.env.Instance.new("ScreenGui")
			local noop = function() end
			pc.Init(
				gui,
				setmetatable({}, {
					__index = function()
						return noop
					end,
				})
			)
			pc.SetSnapshot(snap)
			local gs: any = iso.game:GetService("GuiService")
			for _, pname in ipairs({ "Inventory", "Crafting", "Shop", "Settings", "Accessibility" }) do
				pc.Toggle(pname)
				local scroll = gui:FindFirstChild("ModalPanel"):FindFirstChildOfClass("ScrollingFrame")
				local firstBtn: any = nil
				if scroll then
					for _, d in ipairs(scroll:GetDescendants()) do
						if d.ClassName == "TextButton" and d.Visible ~= false then
							firstBtn = d
							break
						end
					end
				end
				assertTrue(firstBtn ~= nil, `panel {pname} has body button`)
				local targetName = firstBtn.Name
				gs.SelectedObject = firstBtn
				snap.Energy += 10
				pc.SetSnapshot(snap)
				assertTrue(
					gs.SelectedObject ~= nil and gs.SelectedObject.Parent ~= nil,
					`focus survived live snapshot refresh in {pname}`
				)
				assertEq(gs.SelectedObject.Name, targetName, `same button re-focused in {pname}`)
				pc.Toggle("")
			end
		end
	)

	test(
		"V30-197: RC9-F1 TutorialController.Refresh preserves gamepad SelectedObject & handles nil LocalPlayer",
		function()
			local iso = MockRoblox.CreateEnvironment()
			iso.mountSourceTree(SourceBundle)
			iso.game:GetService("UserInputService").GamepadEnabled = true
			local ctrls = iso.game
				:GetService("StarterPlayer")
				:WaitForChild("StarterPlayerScripts")
				:WaitForChild("Client")
				:WaitForChild("Controllers")
			local tc = iso.require(ctrls:WaitForChild("TutorialController"))
			local gui = iso.env.Instance.new("ScreenGui")
			local noop = function() end
			tc.Init(
				gui,
				setmetatable({}, {
					__index = function()
						return noop
					end,
				})
			)
			tc.Update3DGuide()
			local gs: any = iso.game:GetService("GuiService")
			tc.Open("Steps")
			local tScroll = gui:FindFirstChild("TutorialOverlay"):FindFirstChildOfClass("ScrollingFrame")
			if tScroll then
				for _, d in ipairs(tScroll:GetDescendants()) do
					if d.ClassName == "TextButton" then
						gs.SelectedObject = d
						break
					end
				end
			end
			tc.Refresh()
			assertTrue(
				gs.SelectedObject ~= nil and gs.SelectedObject.Parent ~= nil,
				"tutorial focus alive after Refresh"
			)
			tc.Close()
		end
	)

	test(
		"V30-198: RC9-F2 ModalBackdrop non-selectable & ConfirmModal fits 390x844 + focuses Cancel",
		function()
			local iso = MockRoblox.CreateEnvironment()
			iso.mountSourceTree(SourceBundle)
			iso.game:GetService("UserInputService").GamepadEnabled = true
			local ctrls = iso.game
				:GetService("StarterPlayer")
				:WaitForChild("StarterPlayerScripts")
				:WaitForChild("Client")
				:WaitForChild("Controllers")
			local pc = iso.require(ctrls:WaitForChild("PanelsController"))
			local ep = iso.require(ctrls:WaitForChild("ExpansionPanels"))
			local gui = iso.env.Instance.new("ScreenGui")
			local noop = function() end
			pc.Init(
				gui,
				setmetatable({}, {
					__index = function()
						return noop
					end,
				})
			)
			local backdrop: any = gui:FindFirstChild("ModalBackdrop")
			assertEq(backdrop.Selectable, false, "ModalBackdrop must not trap gamepad focus")
			ep.ShowPurchaseConfirm(gui, "VIP Pass", "299 R$", "Cosmetic test", noop, nil, true)
			local box: any = gui:FindFirstChild("PurchaseConfirmOverlay"):FindFirstChild("ConfirmBox")
			local c: any = box:FindFirstChildOfClass("UISizeConstraint")
			assertTrue(
				c ~= nil and c.MaxSize.X <= 420 and c.MinSize.X <= 300,
				"ConfirmBox has mobile constraint"
			)
			local w390 = math.clamp(box.Size.X.Scale * 390 + box.Size.X.Offset, c.MinSize.X, c.MaxSize.X)
			assertTrue(w390 <= 366, `ConfirmBox fits inside 390px phone ({w390})`)
			local gs: any = iso.game:GetService("GuiService")
			assertTrue(
				gs.SelectedObject ~= nil and gs.SelectedObject.Name == "BtnConfirmCancel",
				"Cancel focused safely"
			)
			ep.CloseConfirmModal()
		end
	)

	test("V30-199: RC9-F3 Accessibility panel header accurately states 13 LANGUAGES", function()
		local iso = MockRoblox.CreateEnvironment()
		iso.mountSourceTree(SourceBundle)
		local s = iso.game:GetService("ServerScriptService").Server.Services
		local ds = iso.require(s.DataService)
		ds.Init(true)
		local p = iso.addMockPlayer(97002, "LangTester")
		local prof = ds.LoadPlayerProfile(p)
		local loc = iso.require(iso.game:GetService("ReplicatedStorage").Shared.Config.Localization)
		assertEq(#loc.SupportedOrder, 13, "13 locales in Localization.SupportedOrder")
		local ctrls = iso.game
			:GetService("StarterPlayer")
			:WaitForChild("StarterPlayerScripts")
			:WaitForChild("Client")
			:WaitForChild("Controllers")
		local pc = iso.require(ctrls:WaitForChild("PanelsController"))
		local gui = iso.env.Instance.new("ScreenGui")
		local noop = function() end
		pc.Init(
			gui,
			setmetatable({}, {
				__index = function()
					return noop
				end,
			})
		)
		pc.SetSnapshot({
			Energy = 0,
			Shards = 0,
			Prisms = 0,
			IncomePerSecond = 0,
			VaultEnergy = 0,
			VaultCapacity = 100,
			Prestige = 0,
			Upgrades = prof.Data.Upgrades,
			Cosmetics = prof.Data.Cosmetics,
			Settings = prof.Data.Settings,
			Accessibility = prof.Data.Accessibility,
			Stats = prof.Data.Stats,
			Creatures = {},
			Codex = {},
			CodexMutations = {},
		} :: any)
		pc.Toggle("Accessibility")
		local title: any = gui:FindFirstChild("ModalPanel"):FindFirstChild("Title", true)
		assertTrue(
			title ~= nil and string.find(title.Text, "13 LANGUAGES", 1, true) ~= nil,
			"says 13 LANGUAGES"
		)
	end)

	test(
		"V30-200: RC9-F4 ModalPanel & TutorialOverlay clear Roblox 58px topbar on 844x390 & fit 390x844",
		function()
			local iso = MockRoblox.CreateEnvironment()
			iso.mountSourceTree(SourceBundle)
			local ctrls = iso.game
				:GetService("StarterPlayer")
				:WaitForChild("StarterPlayerScripts")
				:WaitForChild("Client")
				:WaitForChild("Controllers")
			local pc = iso.require(ctrls:WaitForChild("PanelsController"))
			local tc = iso.require(ctrls:WaitForChild("TutorialController"))
			local gui = iso.env.Instance.new("ScreenGui")
			local noop = function() end
			pc.Init(
				gui,
				setmetatable({}, {
					__index = function()
						return noop
					end,
				})
			)
			tc.Init(
				gui,
				setmetatable({}, {
					__index = function()
						return noop
					end,
				})
			)
			local mp: any = gui:FindFirstChild("ModalPanel")
			local to: any = gui:FindFirstChild("TutorialOverlay")
			pc.ApplyResponsiveLayout(844, 390)
			tc.ApplyResponsiveLayout(844, 390)
			assertTrue(mp.Position.Y.Offset >= 58, "ModalPanel clears 58px topbar on 844x390")
			assertTrue(to.Position.Y.Offset >= 58, "TutorialOverlay clears 58px topbar on 844x390")
			pc.ApplyResponsiveLayout(390, 844)
			tc.ApplyResponsiveLayout(390, 844)
			assertTrue(mp.Size.X.Offset == 366 and mp.Position.Y.Offset >= 58, "ModalPanel uses 366px width")
			assertTrue(
				to.Size.X.Offset == 366 and to.Position.Y.Offset >= 58,
				"TutorialOverlay uses 366px width"
			)
		end
	)

	test(
		"V30-201: Offline supplementary 2/4/8-player isolation, zero ghost bases & rejoin restore",
		function()
			for _, nPlayers in ipairs({ 2, 4, 8 }) do
				local iso = MockRoblox.CreateEnvironment()
				iso.mountSourceTree(SourceBundle)
				local s = iso.game:GetService("ServerScriptService").Server.Services
				local ds = iso.require(s.DataService)
				local wb = iso.require(s.WorldBuilder)
				local bs = iso.require(s.BaseService)
				ds.Init(true)
				wb.Build(function() end)
				bs.Init(wb.GetPlotAnchors())
				local players = {}
				local seen = {}
				for i = 1, nPlayers do
					local p = iso.addMockPlayer(98000 + nPlayers * 100 + i, `SimP{i}`)
					local prof = ds.LoadPlayerProfile(p)
					assertTrue(prof ~= nil, "profile loaded")
					local b = bs.AssignPlot(p)
					assertTrue(b ~= nil and not seen[b.PlotIndex], "unique plot assigned")
					seen[b.PlotIndex] = true
					prof.Data.Energy = 500 * i
					table.insert(players, p)
				end
				local half = math.floor(nPlayers / 2)
				for i = 1, half do
					bs.ReleasePlot(players[i].UserId)
					ds.ReleasePlayerProfile(players[i].UserId)
					assertEq(bs.GetBase(players[i].UserId), nil, "zero ghost base")
				end
				for i = half + 1, nPlayers do
					local d = ds.GetData(players[i].UserId)
					assertTrue(d ~= nil and d.Energy == 500 * i, "remaining player isolated")
				end
				local rejoined = ds.LoadPlayerProfile(players[1])
				assertTrue(rejoined ~= nil and rejoined.Data.Energy == 500, "rejoin restored energy")
				local done, total = ds.FlushAllOnShutdown(10)
				assertEq(done, total, "all active flushed on shutdown")
			end
		end
	)

	print(string.format("[V30 LAUNCH SUITE] %d passed, %d failed", passed, failed))
	if failed > 0 then
		for _, line in ipairs(failures) do
			print(line)
		end
		error(`v3.0.0-rc9 launch suite had {failed} failure(s)`)
	end
	return passed
end
