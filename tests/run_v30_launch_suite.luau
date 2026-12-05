--!strict
--[[
	run_v30_launch_suite.luau
	STEAL & SURVIVE 2027 — Phase 10 (v3.0.0-rc1 GLOBAL LAUNCH 2027)
	End-to-End Global Launch Readiness, Lifecycle, Persistence, Monetization,
	LiveOps Rollback, Public-UI Hygiene & Security Regression Suite (60 targeted tests).
]]

return function(MockRoblox: any, SourceBundle: { { path: string, className: string, source: string } }): number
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
	test("V30-001: GAME_VERSION is 3.0.0-final-rc", function()
		assertEq(Constants.GAME_VERSION, "3.0.0-final-rc")
	end)
	test("V30-002: RELEASE_CODENAME is GLOBAL LAUNCH 2027", function()
		assertEq(Constants.RELEASE_CODENAME, "GLOBAL LAUNCH 2027")
	end)
	test("V30-003: RELEASE_CHANNEL is FINAL_RC (not prematurely GA)", function()
		assertEq(Constants.RELEASE_CHANNEL, "FINAL_RC")
	end)
	test("V30-004: LiveOps MinClientVersion matches Constants.GAME_VERSION (fixed stale v2.0.0-rc1 bug)", function()
		LiveOpsService.ResetForTesting()
		local snap = LiveOpsService.GetSnapshot()
		assertEq(snap.MinClientVersion, Constants.GAME_VERSION)
	end)
	test("V30-005: LiveOps NeedsMigration returns false for current v3.0.0-final-rc build", function()
		LiveOpsService.ResetForTesting()
		assertEq(LiveOpsService.NeedsMigration("3.0.0-final-rc"), false)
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
		BaseService.SetClockForTesting(function() return t end)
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
		BaseService.SetClockForTesting(function() return t end)
		RaidService.SetClockForTesting(function() return t end)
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
		local mk = function(u: number): any return { UserId = u, Name = `M{u}`, DisplayName = `M{u}` } end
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
		local receipt = { PurchaseId = "rcpt_v30_001", PlayerId = 30402, ProductId = 990001, CurrencySpent = 49 }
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
		assertEq(DataService.HasProcessedReceipt(assert(DataService.GetData(30404)), "rcpt_v30_retry"), false, "rolled back!")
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
	test("V30-050: Client entrypoint hides internal file path from live players (IsStudio guarded)", function()
		local src = findSource("StarterPlayerScripts/Client")
		assertEq(string.find(src, "MONETIZATION_ACTIVATION_GUIDE", 1, true), nil, "outdated doc reference removed")
		assertTrue(string.find(src, "RunService:IsStudio()", 1, true) ~= nil, "Studio guard present")
	end)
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
		HighlightService.SetClockForTesting(function() return now end)
		local ok1 = HighlightService.RecordHighlight(30501, "PlayerA", "LegendaryDiscovery", "Volt-Pup")
		local ok2 = HighlightService.RecordHighlight(30501, "PlayerA", "LegendaryDiscovery", "Volt-Pup")
		assertEq(ok1, true)
		assertEq(ok2, false, "8s cooldown active")
	end)
	test("V30-060: Analytics snapshot preserves DataOrigin=REAL_RUNTIME & Remotes contract (55 keys)", function()
		RevenueAnalyticsService.ResetForTesting()
		local snap = RevenueAnalyticsService.GetDashboardSnapshot(rbx.game.CreatorId)
		assertTrue(snap ~= nil)
		assertEq(assert(snap).DataOrigin, "REAL_RUNTIME")
		local remoteCount = 0
		for _ in pairs(Remotes.Names) do
			remoteCount += 1
		end
		assertEq(remoteCount, 55)
	end)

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
	test("V30-062: Server enforces LiveOps MaintenanceMode gate on PlayerAdded (allows Studio/Creator)", function()
		local srv = findSource("ServerScriptService/Server")
		assertTrue(string.find(srv, "LiveOpsService.IsMaintenanceMode()", 1, true) ~= nil)
		assertTrue(string.find(srv, "game.CreatorId", 1, true) ~= nil)
	end)
	test("V30-063: Server wires HighlightService.RecordHighlight for evolution & base defense", function()
		local srv = findSource("ServerScriptService/Server")
		assertTrue(string.find(srv, '"SpectacularEvolution"', 1, true) ~= nil)
		assertTrue(string.find(srv, '"BaseDefenseVictory"', 1, true) ~= nil)
		assertTrue(string.find(srv, 'IsFlagEnabled("HighlightCapturesEnabled"', 1, true) ~= nil)
	end)
	test("V30-064: Server wires RevenueAnalyticsService live funnel hooks (first creature & upgrade)", function()
		local srv = findSource("ServerScriptService/Server")
		assertTrue(string.find(srv, "RevenueAnalyticsService.RecordFirstCreature(", 1, true) ~= nil)
		assertTrue(string.find(srv, "RevenueAnalyticsService.RecordFirstUpgrade(", 1, true) ~= nil)
		assertTrue(string.find(srv, "RevenueAnalyticsService.RecordHighlightTriggered()", 1, true) ~= nil)
	end)
	test("V30-065: Client header comments accurately reflect 13 Locales (no stale '12 Locales')", function()
		local cli = findSource("StarterPlayerScripts/Client")
		local exp = findSource("Controllers/ExpansionPanels")
		assertEq(string.find(cli, "12 Locales", 1, true), nil)
		assertEq(string.find(exp, "12 Locales", 1, true), nil)
	end)

	print(string.format("[V30 LAUNCH SUITE] %d passed, %d failed", passed, failed))
	if failed > 0 then
		for _, line in ipairs(failures) do
			print(line)
		end
		error(`v3.0.0-rc1 launch suite had {failed} failure(s)`)
	end
	return passed
end
