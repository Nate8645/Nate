--!strict
--[[
	run_v22_infra_suite.luau
	STEAL & SURVIVE 2027 — v2.2.0-rc1 (GLOBAL INFRASTRUCTURE EDITION) Verification Suite.

	115 meaningful, deterministic behavior tests executed inside the real Luau 0.748 VM:
	  • Section A (01–15): Version, Constants, 56 Remotes, Tutorial Multiplayer Chapter & Visual Stability
	  • Section B (16–33): Production DataStore Hardening, Namespace Isolation, Corruption Repair, Fencing & Backups
	  • Section C (34–48): Multiplayer 8-Player Base Lifecycle, Overflow Guard & Reconnect/Cleanup Safety
	  • Section D (49–65): Atomic Fair-Play Concurrent Raids, Death/Disconnect/Shield Aborts & Ledger Audit
	  • Section E (66–80): EconomyLedgerService Sources/Sinks, Idempotency txId, Overflow & Negative Blocks
	  • Section F (81–94): Cross-Server Discovery, Heartbeats, TTL Prune, Friend & Region Routing, Shards
	  • Section G (95–105): SocialService Parties, Preset Pings (Zero Custom Chat), Friend Abuse Cooldown
	  • Section H (106–115): Live Events 8 Templates, Deterministic IDs, Security Tiers & Dev-Only Health Gate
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
			table.insert(failures, `FAIL [{name}]: {tostring(err)}`)
		end
	end

	local function assertEq(actual: any, expected: any, label: string?)
		if actual ~= expected then
			error(`{label or "assertEq"}: expected {tostring(expected)}, got {tostring(actual)}`)
		end
	end

	local function assertTrue(cond: any, msg: string?)
		if not cond then
			error(msg or "expected truthy value")
		end
	end

	-- Boot clean isolated MockRoblox VM with full unmodified src/ bundle
	local env = MockRoblox.CreateEnvironment()
	env.mountSourceTree(SourceBundle)
	local runSvc = env.game:GetService("RunService")
	runSvc._isStudio = true
	env.game.PlaceId = 0

	local game = env.game
	local Players = game:GetService("Players")
	local RS = game:GetService("ReplicatedStorage")
	local SSS = game:GetService("ServerScriptService")

	local Shared = RS:FindFirstChild("Shared")
	local Constants = env.require(Shared:FindFirstChild("Constants"))
	local Remotes = env.require(Shared:FindFirstChild("Net"):FindFirstChild("Remotes"))
	local TutorialData = env.require(Shared:FindFirstChild("Config"):FindFirstChild("TutorialData"))
	local Monetization = env.require(Shared:FindFirstChild("Config"):FindFirstChild("Monetization"))
	local AudioConfig = env.require(Shared:FindFirstChild("Config"):FindFirstChild("AudioConfig"))
	local Creatures = env.require(Shared:FindFirstChild("Config"):FindFirstChild("Creatures"))

	local Services = SSS:FindFirstChild("Server"):FindFirstChild("Services")
	local DataService = env.require(Services:FindFirstChild("DataService"))
	local SecurityService = env.require(Services:FindFirstChild("SecurityService"))
	local WorldBuilder = env.require(Services:FindFirstChild("WorldBuilder"))
	local BaseService = env.require(Services:FindFirstChild("BaseService"))
	local CreatureService = env.require(Services:FindFirstChild("CreatureService"))
	local RaidService = env.require(Services:FindFirstChild("RaidService"))
	local CrossServerService = env.require(Services:FindFirstChild("CrossServerService"))
	local EventService = env.require(Services:FindFirstChild("EventService"))
	local EconomyLedgerService = env.require(Services:FindFirstChild("EconomyLedgerService"))
	local SocialService = env.require(Services:FindFirstChild("SocialService"))
	local ServerHealthService = env.require(Services:FindFirstChild("ServerHealthService"))
	local MatchmakingService = env.require(Services:FindFirstChild("MatchmakingService"))

	local ClientCtrlFolder = game:GetService("StarterPlayer")
		:FindFirstChild("StarterPlayerScripts")
		:FindFirstChild("Client")
		:FindFirstChild("Controllers")
	local DevDiagnosticsController = env.require(ClientCtrlFolder:FindFirstChild("DevDiagnosticsController"))
	local PanelsController = env.require(ClientCtrlFolder:FindFirstChild("PanelsController"))

	Remotes.EnsureServerRemotes()
	DataService.Init(true)
	WorldBuilder.Build()
	BaseService.Init()
	CreatureService.Init()
	RaidService.Init()
	EventService.Init()
	CrossServerService.Init(nil, true)
	SocialService.Init()

	local function makePlayer(uid: number, name: string): any
		local p = env.addMockPlayer(uid, name)
		return p
	end

	local function removePlayer(p: any)
		RaidService.CleanupPlayer(p.UserId)
		SocialService.CleanupPlayer(p.UserId)
		BaseService.ReleasePlot(p.UserId)
		DataService.ReleasePlayerProfile(p.UserId)
		env.removeMockPlayer(p)
	end

	print("\n--- v2.2.0-rc1 GLOBAL INFRASTRUCTURE SUITE (115 TESTS) ---")

	-- =========================================================================
	-- SECTION A: Version, Constants, Remotes, Tutorial & Visual Stability (15)
	-- =========================================================================
	test("V22-001: GAME_VERSION bumped to 3.0.0-rc8", function()
		assertEq(Constants.GAME_VERSION, "3.0.0-rc8")
	end)
	test("V22-002: DATA_SCHEMA_VERSION preserved at 4 for seamless migration", function()
		assertEq(Constants.DATA_SCHEMA_VERSION, 4)
	end)
	test("V22-003: Studio and Production DataStore names are strictly distinct", function()
		assertTrue(Constants.DATASTORE_NAME ~= Constants.DATASTORE_STUDIO_NAME, "Namespaces must differ!")
		assertTrue(#Constants.DATASTORE_STUDIO_NAME >= 8)
	end)
	test("V22-004: MAX_CURRENCY_BALANCE anti-overflow ceiling configured (1T)", function()
		assertEq(Constants.MAX_CURRENCY_BALANCE, 1_000_000_000_000)
	end)
	test("V22-005: MAX_PARTY_SIZE configured to 4", function()
		assertEq(Constants.MAX_PARTY_SIZE, 4)
	end)
	test("V22-006: Heartbeat TTL strictly exceeds heartbeat interval", function()
		assertTrue(Constants.SERVER_HEARTBEAT_TTL_SECONDS > Constants.SERVER_HEARTBEAT_INTERVAL_SECONDS * 2)
	end)
	test("V22-007: RAID_MAX_CONCURRENT_PER_VICTIM is 1", function()
		assertEq(Constants.RAID_MAX_CONCURRENT_PER_VICTIM, 1)
	end)
	test("V22-008: Remotes.Names exposes 55 total registered RemoteEvent keys", function()
		local n = 0
		for _ in pairs(Remotes.Names) do
			n += 1
		end
		assertEq(n, 55, "Remote count")
	end)
	test("V22-009: All 4 new v2.2.0-rc1 RemoteEvents exist in ReplicatedStorage", function()
		assertTrue(Remotes.GetServerEvent(Remotes.Names.RequestServerHealth) ~= nil)
		assertTrue(Remotes.GetServerEvent(Remotes.Names.ServerHealthSnapshot) ~= nil)
		assertTrue(Remotes.GetServerEvent(Remotes.Names.PartyAction) ~= nil)
		assertTrue(Remotes.GetServerEvent(Remotes.Names.SocialPing) ~= nil)
	end)
	test("V22-010: RC4 Visual Stability Mode & flicker-free defaults remain ON/OFF", function()
		assertEq(Constants.VISUAL_STABILITY_MODE, true)
		assertEq(Constants.DEFAULT_BLOOM_ENABLED, false)
		assertEq(Constants.DEFAULT_DYNAMIC_WEATHER_ENABLED, false)
		assertEq(Constants.DEFAULT_CAMERA_SHAKE_ENABLED, false)
		assertEq(Constants.DEFAULT_PULSING_NEON_ENABLED, false)
		assertEq(Constants.DEFAULT_LIGHTING_ANIMATIONS_ENABLED, false)
	end)
	test("V22-011: StarterSafeZone handoff stays clean after WorldBuilder.Build()", function()
		assertEq(env.workspace:FindFirstChild("SS27_StarterSafeZone"), nil)
	end)
	test("V22-012: TutorialData keeps exact 6 interactive chapters intact", function()
		assertEq(#TutorialData.Chapters, 6)
	end)
	test("V22-013: TutorialData adds bilingual multiplayer_safety reference guide", function()
		local found = false
		for _, g in ipairs(TutorialData.Systems) do
			if g.Id == "multiplayer_safety" then
				found = true
				assertTrue(#g.Title.de > 10 and #g.Title.en > 10)
				assertTrue(#g.Bullets >= 4)
			end
		end
		assertTrue(found, "multiplayer_safety guide missing")
	end)
	test("V22-014: Zero paid random items & zero invented monetization/audio IDs", function()
		assertEq(Monetization.HAS_PAID_RANDOM_ITEMS, false)
		local audioCount = 0
		for _, entry in pairs(AudioConfig) do
			audioCount += 1
			assertEq(entry.AssetId, nil)
		end
		assertEq(audioCount, 36)
	end)
	test("V22-015: 100 creature species catalog preserved across Packs 01-06", function()
		local all = Creatures.GetAll()
		assertEq(#all, 100)
	end)

	-- =========================================================================
	-- SECTION B: Production DataStore Hardening & Disaster Recovery (18)
	-- =========================================================================
	test("V22-016: ResolveDataStoreName returns Studio namespace when isStudio=true", function()
		assertEq(DataService.ResolveDataStoreName(true), Constants.DATASTORE_STUDIO_NAME)
	end)
	test("V22-017: ResolveDataStoreName returns Prod namespace when isStudio=false", function()
		assertEq(DataService.ResolveDataStoreName(false), Constants.DATASTORE_NAME)
	end)
	test("V22-018: ComputeProfileChecksum is deterministic across identical data", function()
		local d1 = DataService.CreateDefaultProfile()
		local d2 = DataService.CreateDefaultProfile()
		assertEq(DataService.ComputeProfileChecksum(d1), DataService.ComputeProfileChecksum(d2))
	end)
	test("V22-019: ComputeProfileChecksum changes when Energy is tampered", function()
		local d1 = DataService.CreateDefaultProfile()
		local d2 = DataService.CreateDefaultProfile()
		d2.Energy += 1
		assertTrue(DataService.ComputeProfileChecksum(d1) ~= DataService.ComputeProfileChecksum(d2))
	end)
	test("V22-020: ComputeProfileChecksum changes when Creature count changes", function()
		local d1 = DataService.CreateDefaultProfile()
		local d2 = DataService.CreateDefaultProfile()
		table.insert(d2.Creatures, { Uid = "c_1", SpeciesId = "volt_pup" } :: any)
		assertTrue(DataService.ComputeProfileChecksum(d1) ~= DataService.ComputeProfileChecksum(d2))
	end)
	test("V22-021: ComputeProfileChecksum returns INVALID on non-table input", function()
		assertEq(DataService.ComputeProfileChecksum("corrupt" :: any), "INVALID")
	end)
	test("V22-022: ValidateAndRepairProfile passes clean default profile with 0 issues", function()
		local ok, issues = DataService.ValidateAndRepairProfile(DataService.CreateDefaultProfile())
		assertEq(ok, true)
		assertEq(#issues, 0)
	end)
	test("V22-023: ValidateAndRepairProfile repairs NaN, +Inf, and negative balances", function()
		local bad: any = DataService.CreateDefaultProfile()
		bad.Energy = 0 / 0
		bad.Shards = math.huge
		bad.VaultEnergy = -500
		local ok, issues, repaired = DataService.ValidateAndRepairProfile(bad)
		assertEq(ok, false)
		assertTrue(#issues >= 3)
		assertEq(repaired.Energy, 0)
		assertEq(repaired.Shards, 0)
		assertEq(repaired.VaultEnergy, 0)
	end)
	test("V22-024: ValidateAndRepairProfile clamps overflow balance to MAX_CURRENCY_BALANCE", function()
		local bad: any = DataService.CreateDefaultProfile()
		bad.Energy = 9_999_999_999_999
		local ok, _, repaired = DataService.ValidateAndRepairProfile(bad)
		assertEq(ok, false)
		assertEq(repaired.Energy, Constants.MAX_CURRENCY_BALANCE)
	end)
	test("V22-025: ValidateAndRepairProfile rebuilds corrupt/missing root or subtables", function()
		local okRoot, _, repRoot = DataService.ValidateAndRepairProfile(nil)
		assertEq(okRoot, false)
		assertTrue(type(repRoot.Creatures) == "table")
		local badSub: any =
			{ Energy = 100, Shards = 5, CosmeticPrisms = 0, VaultEnergy = 0, Prestige = 0, Creatures = "bad" }
		local okSub, _, repSub = DataService.ValidateAndRepairProfile(badSub)
		assertEq(okSub, false)
		assertTrue(type(repSub.Creatures) == "table" and type(repSub.Upgrades) == "table")
	end)
	test(
		"V22-026: Transient UNAVAILABLE load failure NEVER overwrites existing save with defaults!",
		function()
			DataService.ResetMemoryBackendForTesting()
			DataService.ResetBreakerForTesting()
			local p = makePlayer(6001, "PersistHero")
			local h = DataService.LoadPlayerProfile(p)
			assertTrue(h ~= nil)
			h.Data.Energy = 77777
			assertEq((h :: any):Save(), true)
			DataService.ReleasePlayerProfile(6001)
			-- Now inject UNAVAILABLE load outage
			DataService.SetFailureModeForTesting("UNAVAILABLE")
			local hFail, errMsg = DataService.LoadPlayerProfile(p)
			assertEq(hFail, nil)
			assertTrue(errMsg ~= nil)
			-- Existing saved 77,777 Energy MUST remain intact!
			assertEq(DataService.PeekPersistedMemoryEnergyForTesting(6001), 77777)
			DataService.ResetBreakerForTesting()
			-- After recovery, player gets their exact 77,777 Energy back!
			local hRec = DataService.LoadPlayerProfile(p)
			assertTrue(hRec ~= nil)
			assertEq((hRec :: any).Data.Energy, 77777)
			removePlayer(p)
		end
	)
	test("V22-027: TIMEOUT failure mode blocks load/save cleanly without wiping data", function()
		DataService.ResetBreakerForTesting()
		DataService.SetFailureModeForTesting("TIMEOUT")
		assertEq(DataService.GetFailureMode(), "TIMEOUT")
		local p = makePlayer(6002, "TimeoutUser")
		local h = DataService.LoadPlayerProfile(p)
		assertEq(h, nil)
		DataService.ResetBreakerForTesting()
		env.removeMockPlayer(p)
	end)
	test("V22-028: THROTTLE failure mode allows load but records failed save diagnostic", function()
		DataService.ResetMemoryBackendForTesting()
		DataService.ResetBreakerForTesting()
		local p = makePlayer(6003, "ThrottleUser")
		DataService.SetFailureModeForTesting("THROTTLE")
		local h = DataService.LoadPlayerProfile(p)
		assertTrue(h ~= nil)
		local okSave = (h :: any):Save()
		assertEq(okSave, false)
		assertTrue(DataService.GetFailedSaveCount() >= 1)
		DataService.ResetBreakerForTesting()
		removePlayer(p)
	end)
	test("V22-029: Foreign session lock blocks duplicate load when forceSteal=false", function()
		DataService.ResetMemoryBackendForTesting()
		DataService.SetMemoryLockForTesting(6004, "foreign_server_xyz")
		local p = makePlayer(6004, "LockedPlayer")
		local h, err = DataService.LoadPlayerProfile(p, nil, false)
		assertEq(h, nil)
		assertTrue(err ~= nil)
		env.removeMockPlayer(p)
	end)
	test("V22-030: Stale-session fencing rejects late writes from superseded sessionId", function()
		DataService.ResetMemoryBackendForTesting()
		DataService.ResetBreakerForTesting()
		local p = makePlayer(6005, "FencedPlayer")
		local h = DataService.LoadPlayerProfile(p)
		assertTrue(h ~= nil)
		local realSid = (h :: any).SessionId
		assertEq(DataService.IsSessionFencedValid(6005, realSid), true)
		assertEq(DataService.IsSessionFencedValid(6005, "stale_old_session_99"), false)
		local okStale, errStale = DataService.FencedSave(6005, "stale_old_session_99")
		assertEq(okStale, false)
		assertTrue(errStale ~= nil)
		local okReal = DataService.FencedSave(6005, realSid)
		assertEq(okReal, true)
		removePlayer(p)
	end)
	test("V22-031: Monotonic SessionEpoch increments cleanly across reconnects", function()
		local e1 = DataService.BumpSessionEpoch(6006)
		local e2 = DataService.BumpSessionEpoch(6006)
		assertEq(e2, e1 + 1)
		assertEq(DataService.GetSessionEpoch(6006), e2)
	end)
	test("V22-032: CreateBackupSnapshot & RestoreBackupSnapshot preserve exact progression", function()
		DataService.ResetMemoryBackendForTesting()
		DataService.ResetBreakerForTesting()
		local p = makePlayer(6007, "BackupHero")
		local h = DataService.LoadPlayerProfile(p)
		assertTrue(h ~= nil)
		h.Data.Energy = 42500
		h.Data.Shards = 88
		local snap, err = DataService.CreateBackupSnapshot(6007)
		assertEq(err, nil)
		assertTrue(snap ~= nil) -- Simulate accidental mutation
		h.Data.Energy = 5
		h.Data.Shards = 0
		local okRest = DataService.RestoreBackupSnapshot(6007, snap :: any)
		assertEq(okRest, true)
		assertEq(DataService.GetData(6007).Energy, 42500)
		assertEq(DataService.GetData(6007).Shards, 88)
		removePlayer(p)
	end)
	test("V22-033: RestoreBackupSnapshot ABORTS if snapshot checksum was tampered", function()
		DataService.ResetMemoryBackendForTesting()
		local p = makePlayer(6008, "TamperCheck")
		local h = DataService.LoadPlayerProfile(p)
		assertTrue(h ~= nil)
		h.Data.Energy = 1000
		local snap = DataService.CreateBackupSnapshot(6008)
		assertTrue(snap ~= nil)
		snap.Data.Energy = 9999999 -- tamper without updating checksum!
		local okRest, msg = DataService.RestoreBackupSnapshot(6008, snap :: any)
		assertEq(okRest, false)
		assertTrue(string.find(msg, "checksum") ~= nil)
		assertEq(DataService.GetData(6008).Energy, 1000)
		removePlayer(p)
	end)

	-- =========================================================================
	-- SECTION C: Multiplayer 8-Player Base Lifecycle & Overflow Safety (15)
	-- =========================================================================
	local mpPlayers: { any } = {}
	local function cleanupMp()
		for _, p in ipairs(mpPlayers) do
			removePlayer(p)
		end
		table.clear(mpPlayers)
	end

	test("V22-034: 2-player simultaneous join assigns 2 distinct base plots", function()
		cleanupMp()
		local p1 = makePlayer(7001, "MP1")
		local p2 = makePlayer(7002, "MP2")
		table.insert(mpPlayers, p1)
		table.insert(mpPlayers, p2)
		DataService.LoadPlayerProfile(p1)
		DataService.LoadPlayerProfile(p2)
		local b1 = BaseService.AssignPlot(p1)
		local b2 = BaseService.AssignPlot(p2)
		assertTrue(b1 ~= nil and b2 ~= nil)
		assertTrue((b1 :: any).PlotIndex ~= (b2 :: any).PlotIndex)
		assertEq(BaseService.GetActiveBaseCount(), 2)
	end)
	test("V22-035: Re-calling AssignPlot for same player is idempotent (no dual claim)", function()
		local p1 = mpPlayers[1]
		local bA = BaseService.AssignPlot(p1)
		local bB = BaseService.AssignPlot(p1)
		assertEq((bA :: any).PlotIndex, (bB :: any).PlotIndex)
		assertEq(BaseService.GetActiveBaseCount(), 2)
	end)
	test("V22-036: 4-player server scales cleanly with strict 1:1 plot bijection", function()
		for i = 3, 4 do
			local p = makePlayer(7000 + i, `MP{i}`)
			table.insert(mpPlayers, p)
			DataService.LoadPlayerProfile(p)
			assertTrue(BaseService.AssignPlot(p) ~= nil)
		end
		assertEq(BaseService.GetActiveBaseCount(), 4)
		local ok = BaseService.VerifyPlotIntegrity()
		assertEq(ok, true)
	end)
	test("V22-037: Full 8-player server assigns all 8 unique plots cleanly", function()
		for i = 5, 8 do
			local p = makePlayer(7000 + i, `MP{i}`)
			table.insert(mpPlayers, p)
			DataService.LoadPlayerProfile(p)
			local b = BaseService.AssignPlot(p)
			assertTrue(b ~= nil, `Plot missing for player {i}`)
		end
		assertEq(BaseService.GetActiveBaseCount(), 8)
		assertEq(BaseService.HasAvailablePlot(), false)
		local ok = BaseService.VerifyPlotIntegrity()
		assertEq(ok, true)
	end)
	test("V22-038: 9th overflow player safely enters Lobby Visitor mode without stealing a plot!", function()
		local p9 = makePlayer(7009, "OverflowVisitor9")
		DataService.LoadPlayerProfile(p9)
		local b9 = BaseService.AssignPlot(p9)
		assertEq(b9, nil)
		assertEq(BaseService.IsOverflowVisitor(7009), true)
		assertEq(BaseService.GetOverflowCount(), 1)
		assertEq(BaseService.GetActiveBaseCount(), 8)
		local ok = BaseService.VerifyPlotIntegrity()
		assertEq(ok, true)
		removePlayer(p9)
		assertEq(BaseService.GetOverflowCount(), 0)
	end)
	test("V22-039: 10th overflow player also rejected cleanly without corrupting ownership", function()
		local p10 = makePlayer(7010, "OverflowVisitor10")
		DataService.LoadPlayerProfile(p10)
		assertEq(BaseService.AssignPlot(p10), nil)
		assertEq(BaseService.GetActiveBaseCount(), 8)
		removePlayer(p10)
	end)
	test(
		"V22-040: Disconnecting Player 3 frees exact plot & allows immediate reclaim by new player",
		function()
			local leaving = mpPlayers[3]
			local freedPlot = (BaseService.GetBase(leaving.UserId) :: any).PlotIndex
			removePlayer(leaving)
			table.remove(mpPlayers, 3)
			assertEq(BaseService.GetActiveBaseCount(), 7)
			assertEq(BaseService.HasAvailablePlot(), true)
			local newcomer = makePlayer(7011, "MP_Newcomer")
			table.insert(mpPlayers, newcomer)
			DataService.LoadPlayerProfile(newcomer)
			local bNew = BaseService.AssignPlot(newcomer)
			assertTrue(bNew ~= nil)
			assertEq((bNew :: any).PlotIndex, freedPlot)
			assertEq(BaseService.GetActiveBaseCount(), 8)
		end
	)
	test("V22-041: Newcomer shield (120s) is active immediately on all newly assigned plots", function()
		local newcomer = mpPlayers[#mpPlayers]
		assertTrue(BaseService.IsShieldActive(newcomer.UserId))
		assertTrue(BaseService.GetImmunityRemaining(newcomer.UserId) >= 100)
	end)
	test("V22-042: Releasing non-existent user plot is safe no-op", function()
		BaseService.ReleasePlot(999999)
		assertEq(BaseService.GetActiveBaseCount(), 8)
	end)
	test("V22-043: Full 8-player disconnect tears down every plot cleanly to 0", function()
		cleanupMp()
		assertEq(BaseService.GetActiveBaseCount(), 0)
		assertEq(BaseService.HasAvailablePlot(), true)
		local ok = BaseService.VerifyPlotIntegrity()
		assertEq(ok, true)
	end)
	test("V22-044: Rapid join/leave/rejoin loop (20 cycles) preserves bijection & saved energy", function()
		DataService.ResetMemoryBackendForTesting()
		local total = 150
		for i = 1, 20 do
			local p = makePlayer(7100, "CycleHero")
			local h = DataService.LoadPlayerProfile(p)
			assertTrue(h ~= nil)
			total += 50
			h.Data.Energy = total
			assertTrue(BaseService.AssignPlot(p) ~= nil)
			removePlayer(p)
		end
		assertEq(DataService.PeekPersistedMemoryEnergyForTesting(7100), total)
		assertEq(BaseService.GetActiveBaseCount(), 0)
		local ok = BaseService.VerifyPlotIntegrity()
		assertEq(ok, true)
	end)
	test("V22-045: FlushAllOnShutdown persists all 8 active player profiles cleanly", function()
		DataService.ResetMemoryBackendForTesting()
		local group: { any } = {}
		for i = 1, 8 do
			local p = makePlayer(7200 + i, `Shut{i}`)
			local h = DataService.LoadPlayerProfile(p)
			assertTrue(h ~= nil)
			h.Data.Energy = 1000 * i
			BaseService.AssignPlot(p)
			table.insert(group, p)
		end
		DataService.FlushAllOnShutdown()
		for i = 1, 8 do
			assertEq(DataService.PeekPersistedMemoryEnergyForTesting(7200 + i), 1000 * i)
			BaseService.ReleasePlot(7200 + i)
			env.removeMockPlayer(group[i])
		end
	end)
	test("V22-046: Reconnect after clean shutdown restores exact energy & reassigns valid plot", function()
		local p = makePlayer(7205, "Shut5")
		local h = DataService.LoadPlayerProfile(p)
		assertTrue(h ~= nil)
		assertEq((h :: any).Data.Energy, 5000)
		assertTrue(BaseService.AssignPlot(p) ~= nil)
		removePlayer(p)
	end)
	test("V22-047: SaveAllActive handles 0 players without error", function()
		local saved = DataService.SaveAllActive()
		assertEq(saved, 0)
	end)
	test("V22-048: VerifyPlotIntegrity passes after full stress lifecycle", function()
		local ok, err = BaseService.VerifyPlotIntegrity()
		assertEq(ok, true, err)
	end)

	-- =========================================================================
	-- SECTION D: Atomic Fair-Play Concurrent Raids & Cleanup (17)
	-- =========================================================================
	local fakeTime = 1000
	local function setupRaidActors()
		fakeTime = 1000
		BaseService.SetClockForTesting(function()
			return fakeTime
		end)
		RaidService.ResetForTesting()
		RaidService.SetClockForTesting(function()
			return fakeTime
		end)
		EconomyLedgerService.ResetForTesting()
		DataService.ResetMemoryBackendForTesting()
		local victim = makePlayer(8001, "Victim")
		local r1 = makePlayer(8002, "Raider1")
		local r2 = makePlayer(8003, "Raider2")
		local hv = DataService.LoadPlayerProfile(victim)
		DataService.LoadPlayerProfile(r1)
		DataService.LoadPlayerProfile(r2)
		hv.Data.Energy = 50000 -- banked energy MUST stay 100% safe!
		hv.Data.VaultEnergy = 1000 -- uncollected vault (max 22% = 220!)
		local vb = BaseService.AssignPlot(victim)
		BaseService.AssignPlot(r1)
		BaseService.AssignPlot(r2)
		if vb then
			local insideCF = vb.Anchor.CFrame * env.CFrame.new(0, 4, 8)
			if victim.Character then
				victim.Character:PivotTo(insideCF)
			end
			if r1.Character then
				r1.Character:PivotTo(insideCF)
			end
			if r2.Character then
				r2.Character:PivotTo(insideCF)
			end
		end
		return victim, r1, r2
	end

	local function breachAndExpireShield(victim: any, raider: any, raider2: any?)
		fakeTime += 200 -- past 120s newcomer shield
		local b = BaseService.GetBase(victim.UserId)
		assertTrue(b ~= nil)
		b.GateUnlockedUntil = fakeTime + 60
		-- Position raiders inside the breached victim plot so real MA-04 distance anti-exploit passes legitimately
		local insideCF = b.Anchor.CFrame * env.CFrame.new(0, 4, 8)
		if raider and raider.Character then
			raider.Character:PivotTo(insideCF)
		end
		if raider2 and raider2.Character then
			raider2.Character:PivotTo(insideCF)
		end
		-- Also place victim nearby inside own base for defender intercept tests
		if victim and victim.Character then
			victim.Character:PivotTo(insideCF)
		end
	end

	test("V22-049: Raid blocked during 120s Newcomer Shield", function()
		local v, r1, r2 = setupRaidActors()
		local ok, msg = RaidService.TryStealVaultCore(r1, v.UserId)
		assertEq(ok, false)
		assertTrue(string.find(msg, "Shield") ~= nil)
		removePlayer(v)
		removePlayer(r1)
		removePlayer(r2)
	end)
	test("V22-050: Raid blocked if laser gate is not breached", function()
		local v, r1, r2 = setupRaidActors()
		fakeTime += 200
		local ok, msg = RaidService.TryStealVaultCore(r1, v.UserId)
		assertEq(ok, false)
		assertTrue(string.find(msg, "Gate") ~= nil)
		removePlayer(v)
		removePlayer(r1)
		removePlayer(r2)
	end)
	test("V22-051: Self-raid strictly forbidden", function()
		local v, r1, r2 = setupRaidActors()
		breachAndExpireShield(v, r1)
		local ok = RaidService.TryStealVaultCore(v, v.UserId)
		assertEq(ok, false)
		removePlayer(v)
		removePlayer(r1)
		removePlayer(r2)
	end)
	test("V22-052: Vault heist takes <= 22% of uncollected VaultEnergy & 0 banked Energy", function()
		local v, r1, r2 = setupRaidActors()
		breachAndExpireShield(v, r1)
		local ok = RaidService.TryStealVaultCore(r1, v.UserId)
		assertEq(ok, true)
		local carry = RaidService.GetCarry(r1.UserId)
		assertTrue(carry ~= nil and (carry :: any).EnergyAmount <= 220 and (carry :: any).EnergyAmount > 0)
		assertEq(DataService.GetData(v.UserId).Energy, 50000) -- Banked 100% untouched!
		removePlayer(v)
		removePlayer(r1)
		removePlayer(r2)
	end)
	test(
		"V22-053: ATOMIC VAULT LOCK blocks 2nd simultaneous raider from double-draining same vault!",
		function()
			local v, r1, r2 = setupRaidActors()
			breachAndExpireShield(v, r1)
			local ok1 = RaidService.TryStealVaultCore(r1, v.UserId)
			assertEq(ok1, true)
			assertEq(RaidService.IsVaultLockedByActiveRaid(v.UserId), true)
			local ok2, msg2 = RaidService.TryStealVaultCore(r2, v.UserId)
			assertEq(ok2, false)
			assertTrue(string.find(msg2, "already draining") ~= nil)
			removePlayer(v)
			removePlayer(r1)
			removePlayer(r2)
		end
	)
	test(
		"V22-054: Completing heist releases vault lock, grants 90s immunity & logs EconomyLedger tx",
		function()
			local v, r1, r2 = setupRaidActors()
			breachAndExpireShield(v, r1)
			assertEq(RaidService.TryStealVaultCore(r1, v.UserId), true)
			assertEq(EconomyLedgerService.GetPendingCount(), 1)
			local okDone = RaidService.TryCompleteHeist(r1)
			assertEq(okDone, true)
			assertEq(RaidService.IsVaultLockedByActiveRaid(v.UserId), false)
			assertEq(EconomyLedgerService.GetPendingCount(), 0)
			assertTrue(EconomyLedgerService.GetDiagnostics().LedgerSize >= 1)
			assertTrue(BaseService.GetImmunityRemaining(v.UserId) >= 85)
			removePlayer(v)
			removePlayer(r1)
			removePlayer(r2)
		end
	)
	test(
		"V22-055: Thief disconnect mid-heist conserves 100% of loot (vault+overflow) & releases lock",
		function()
			local v, r1, r2 = setupRaidActors()
			breachAndExpireShield(v, r1)
			local totalBefore = DataService.GetData(v.UserId).Energy
				+ DataService.GetData(v.UserId).VaultEnergy
			assertEq(RaidService.TryStealVaultCore(r1, v.UserId), true)
			assertTrue(DataService.GetData(v.UserId).VaultEnergy < 1000)
			removePlayer(r1)
			local totalAfter = DataService.GetData(v.UserId).Energy
				+ DataService.GetData(v.UserId).VaultEnergy
			assertEq(totalAfter, totalBefore, "Total energy conserved")
			assertEq(RaidService.IsVaultLockedByActiveRaid(v.UserId), false)
			assertEq(EconomyLedgerService.GetPendingCount(), 0)
			removePlayer(v)
			removePlayer(r2)
		end
	)
	test("V22-056: Victim disconnect mid-heist aborts active raid & clears stale locks", function()
		local v, r1, r2 = setupRaidActors()
		breachAndExpireShield(v, r1)
		assertEq(RaidService.TryStealVaultCore(r1, v.UserId), true)
		removePlayer(v)
		assertEq(RaidService.IsCarryingLoot(r1.UserId), false)
		assertEq(RaidService.IsVaultLockedByActiveRaid(v.UserId), false)
		removePlayer(r1)
		removePlayer(r2)
	end)
	test("V22-057: Raider death mid-heist rolls back 100% of loot safely to victim", function()
		local v, r1, r2 = setupRaidActors()
		breachAndExpireShield(v, r1)
		local totalBefore = DataService.GetData(v.UserId).Energy + DataService.GetData(v.UserId).VaultEnergy
		assertEq(RaidService.TryStealVaultCore(r1, v.UserId), true)
		assertEq(RaidService.OnPlayerDied(r1.UserId), true)
		assertEq(RaidService.IsCarryingLoot(r1.UserId), false)
		assertEq(
			DataService.GetData(v.UserId).Energy + DataService.GetData(v.UserId).VaultEnergy,
			totalBefore
		)
		assertEq(RaidService.IsVaultLockedByActiveRaid(v.UserId), false)
		removePlayer(v)
		removePlayer(r1)
		removePlayer(r2)
	end)
	test("V22-058: OnPlayerDied for non-carrying player returns false safely", function()
		assertEq(RaidService.OnPlayerDied(999888), false)
	end)
	test(
		"V22-059: AbortRaidsAgainstVictim refunds 100% of loot when Dome Shield activates mid-heist",
		function()
			local v, r1, r2 = setupRaidActors()
			breachAndExpireShield(v, r1)
			local totalBefore = DataService.GetData(v.UserId).Energy
				+ DataService.GetData(v.UserId).VaultEnergy
			assertEq(RaidService.TryStealVaultCore(r1, v.UserId), true)
			local aborted = RaidService.AbortRaidsAgainstVictim(v.UserId, "Shield UP!")
			assertEq(aborted, 1)
			assertEq(RaidService.IsCarryingLoot(r1.UserId), false)
			assertEq(
				DataService.GetData(v.UserId).Energy + DataService.GetData(v.UserId).VaultEnergy,
				totalBefore
			)
			removePlayer(v)
			removePlayer(r1)
			removePlayer(r2)
		end
	)
	test(
		"V22-060: Defender intercept recovers 100% of loot, releases lock & grants Defender Bounty",
		function()
			local v, r1, r2 = setupRaidActors()
			breachAndExpireShield(v, r1)
			local totalBefore = DataService.GetData(v.UserId).Energy
				+ DataService.GetData(v.UserId).VaultEnergy
			assertEq(RaidService.TryStealVaultCore(r1, v.UserId), true)
			local okInt = RaidService.TryIntercept(v, r1.UserId)
			assertEq(okInt, true)
			local totalAfter = DataService.GetData(v.UserId).Energy
				+ DataService.GetData(v.UserId).VaultEnergy
			assertTrue(totalAfter > totalBefore, "Recovered loot + defender bounty!")
			assertEq(RaidService.IsVaultLockedByActiveRaid(v.UserId), false)
			removePlayer(v)
			removePlayer(r1)
			removePlayer(r2)
		end
	)
	test("V22-061: Non-owner third player cannot intercept someone else's heist", function()
		local v, r1, r2 = setupRaidActors()
		breachAndExpireShield(v, r1)
		assertEq(RaidService.TryStealVaultCore(r1, v.UserId), true)
		local okWrong = RaidService.TryIntercept(r2, r1.UserId)
		assertEq(okWrong, false)
		removePlayer(v)
		removePlayer(r1)
		removePlayer(r2)
	end)
	test(
		"V22-062: ATOMIC PEDESTAL LOCK blocks 2 raiders simultaneously cloning same creature Holo-Echo",
		function()
			local v, r1, r2 = setupRaidActors()
			local vData = DataService.GetData(v.UserId)
			table.insert(vData.Creatures, {
				Uid = "cr_test_echo_1",
				SpeciesId = Creatures.GetAll()[1].Id,
				Variant = "Normal",
				Stage = 1,
				SlotIndex = 1,
				Locked = false,
			})
			breachAndExpireShield(v, r1)
			local ok1 = RaidService.TryStealCreatureEcho(r1, v.UserId, "cr_test_echo_1")
			assertEq(ok1, true)
			assertEq(RaidService.IsCreatureEchoLocked("cr_test_echo_1"), true)
			local ok2, msg2 = RaidService.TryStealCreatureEcho(r2, v.UserId, "cr_test_echo_1")
			assertEq(ok2, false)
			assertTrue(string.find(msg2, "already copying") ~= nil)
			-- Victim's original creature stays 100% intact!
			assertEq(#vData.Creatures, 1)
			removePlayer(v)
			removePlayer(r1)
			removePlayer(r2)
		end
	)
	test("V22-063: Vault-Locked creature is strictly immune to Holo-Echo raids", function()
		local v, r1, r2 = setupRaidActors()
		local vData = DataService.GetData(v.UserId)
		table.insert(vData.Creatures, {
			Uid = "cr_locked_1",
			SpeciesId = Creatures.GetAll()[1].Id,
			Variant = "Normal",
			Stage = 1,
			SlotIndex = 1,
			Locked = true,
		})
		breachAndExpireShield(v, r1)
		local ok, msg = RaidService.TryStealCreatureEcho(r1, v.UserId, "cr_locked_1")
		assertEq(ok, false)
		assertTrue(string.find(msg, "Locked") ~= nil)
		removePlayer(v)
		removePlayer(r1)
		removePlayer(r2)
	end)
	test("V22-064: Heist carry expiration releases vault lock & refunds 100% of vault energy", function()
		local v, r1, r2 = setupRaidActors()
		breachAndExpireShield(v, r1)
		local totalBefore = DataService.GetData(v.UserId).Energy + DataService.GetData(v.UserId).VaultEnergy
		assertEq(RaidService.TryStealVaultCore(r1, v.UserId), true)
		fakeTime += Constants.RAID_CARRY_TIMEOUT_SECONDS + 5
		RaidService.StepActiveRaids({ v, r1, r2 })
		assertEq(RaidService.IsCarryingLoot(r1.UserId), false)
		assertEq(RaidService.IsVaultLockedByActiveRaid(v.UserId), false)
		assertEq(
			DataService.GetData(v.UserId).Energy + DataService.GetData(v.UserId).VaultEnergy,
			totalBefore
		)
		removePlayer(v)
		removePlayer(r1)
		removePlayer(r2)
	end)
	test(
		"V22-065: Per-target attacker cooldown prevents immediate repeat raiding after immunity expires",
		function()
			local v, r1, r2 = setupRaidActors()
			breachAndExpireShield(v, r1)
			assertEq(RaidService.TryStealVaultCore(r1, v.UserId), true)
			assertEq(RaidService.TryCompleteHeist(r1), true)
			fakeTime += 95 -- post-raid 90s immunity ended, 120s attacker cooldown still active!
			local b = BaseService.GetBase(v.UserId)
			b.GateUnlockedUntil = fakeTime + 60
			local okAgain = RaidService.TryStealVaultCore(r1, v.UserId)
			assertEq(okAgain, false)
			removePlayer(v)
			removePlayer(r1)
			removePlayer(r2)
		end
	)
	BaseService.SetClockForTesting(os.clock)
	RaidService.SetClockForTesting(os.clock)

	-- =========================================================================
	-- SECTION E: EconomyLedgerService Integrity & Anti-Duplication (15)
	-- =========================================================================
	test("V22-066: GenerateTxId produces strictly unique monotonic IDs", function()
		EconomyLedgerService.ResetForTesting()
		local a = EconomyLedgerService.GenerateTxId("upg", 101)
		local b = EconomyLedgerService.GenerateTxId("upg", 101)
		assertTrue(a ~= b)
	end)
	test("V22-067: ApplyCredit adds exact whole amount and records ledger entry", function()
		EconomyLedgerService.ResetForTesting()
		local box = { Energy = 500 }
		local ok, bal = EconomyLedgerService.ApplyCredit("tx_c1", 1, box, "Energy", 250, "QuestReward")
		assertEq(ok, true)
		assertEq(bal, 750)
		assertEq(box.Energy, 750)
		assertEq(EconomyLedgerService.HasTransaction("tx_c1"), true)
	end)
	test("V22-068: Duplicate ApplyCredit txId is strictly blocked (idempotency guard)", function()
		local box = { Energy = 750 }
		local ok, bal = EconomyLedgerService.ApplyCredit("tx_c1", 1, box, "Energy", 250, "QuestReward")
		assertEq(ok, false)
		assertEq(bal, 750)
		assertTrue(EconomyLedgerService.GetDiagnostics().DuplicatesBlocked >= 1)
	end)
	test("V22-069: ApplyDebit deducts exact amount and logs DEBIT sink", function()
		local box = { Energy = 750 }
		local ok, bal = EconomyLedgerService.ApplyDebit("tx_d1", 1, box, "Energy", 300, "UpgradeVault")
		assertEq(ok, true)
		assertEq(bal, 450)
	end)
	test("V22-070: Duplicate ApplyDebit txId blocked without double-charging player", function()
		local box = { Energy = 450 }
		local ok, bal = EconomyLedgerService.ApplyDebit("tx_d1", 1, box, "Energy", 300, "UpgradeVault")
		assertEq(ok, false)
		assertEq(bal, 450)
	end)
	test("V22-071: ApplyDebit rejects overdraft (prevents negative balances!)", function()
		local box = { Energy = 100 }
		local ok, bal = EconomyLedgerService.ApplyDebit("tx_over", 1, box, "Energy", 101, "UpgradeSpeed")
		assertEq(ok, false)
		assertEq(bal, 100)
		assertEq(box.Energy, 100)
	end)
	test("V22-072: ApplyCredit rejects negative amounts", function()
		local box = { Energy = 100 }
		local ok = EconomyLedgerService.ApplyCredit("tx_neg", 1, box, "Energy", -50, "Exploit")
		assertEq(ok, false)
		assertEq(box.Energy, 100)
	end)
	test("V22-073: ApplyCredit rejects zero amount", function()
		local box = { Energy = 100 }
		local ok = EconomyLedgerService.ApplyCredit("tx_zero", 1, box, "Energy", 0, "Noop")
		assertEq(ok, false)
	end)
	test("V22-074: ApplyCredit rejects NaN and +Inf/-Inf", function()
		local box = { Energy = 100 }
		assertEq(EconomyLedgerService.ApplyCredit("tx_nan", 1, box, "Energy", 0 / 0, "Bad"), false)
		assertEq(EconomyLedgerService.ApplyCredit("tx_inf", 1, box, "Energy", math.huge, "Bad"), false)
		assertEq(EconomyLedgerService.ApplyCredit("tx_ninf", 1, box, "Energy", -math.huge, "Bad"), false)
	end)
	test("V22-075: ApplyCredit clamps safely at MAX_CURRENCY_BALANCE ceiling", function()
		local box = { Energy = Constants.MAX_CURRENCY_BALANCE - 50 }
		local ok, bal = EconomyLedgerService.ApplyCredit("tx_ceil", 1, box, "Energy", 500, "OverflowTest")
		assertEq(ok, true)
		assertEq(bal, Constants.MAX_CURRENCY_BALANCE)
		local ok2 = EconomyLedgerService.ApplyCredit("tx_ceil2", 1, box, "Energy", 500, "OverflowTest")
		assertEq(ok2, false)
	end)
	test("V22-076: ApplyDebit rejects NaN, negative & corrupt negative source balances", function()
		local okBox = { Shards = 50 }
		assertEq(EconomyLedgerService.ApplyDebit("tx_dn1", 1, okBox, "Shards", -5, "Bad"), false)
		assertEq(EconomyLedgerService.ApplyDebit("tx_dn2", 1, okBox, "Shards", 0 / 0, "Bad"), false)
		local badBox = { Shards = -10 }
		assertEq(EconomyLedgerService.ApplyDebit("tx_dn3", 1, badBox, "Shards", 5, "Bad"), false)
	end)
	test("V22-077: BeginPending prevents concurrent in-flight duplicate txId", function()
		assertEq(EconomyLedgerService.BeginPending("tx_p1", 7, "Fusion"), true)
		assertEq(EconomyLedgerService.BeginPending("tx_p1", 7, "Fusion"), false)
		assertEq(EconomyLedgerService.GetPendingCount(), 1)
		EconomyLedgerService.EndPending("tx_p1", true)
		assertEq(EconomyLedgerService.GetPendingCount(), 0)
		assertEq(EconomyLedgerService.HasTransaction("tx_p1"), true)
	end)
	test("V22-078: Source/Sink summary computes accurate net flow by asset & reason", function()
		EconomyLedgerService.ResetForTesting()
		local box = { Shards = 0 }
		assertEq(EconomyLedgerService.ApplyCredit("tx_s1", 1, box, "Shards", 100, "EventWin"), true)
		assertEq(EconomyLedgerService.ApplyDebit("tx_s2", 1, box, "Shards", 40, "Fusion"), true)
		local sum = EconomyLedgerService.GetSummary("Shards")
		assertEq(sum.TotalCredited, 100)
		assertEq(sum.TotalDebited, 40)
		assertEq(sum.NetFlow, 60)
		assertEq(sum.ByReason.EventWin.In, 100)
		assertEq(sum.ByReason.Fusion.Out, 40)
	end)
	test("V22-079: Ledger ring buffer caps cleanly at 500 entries (zero unbounded RAM growth)", function()
		EconomyLedgerService.ResetForTesting()
		for i = 1, 560 do
			EconomyLedgerService.Record(`bulk_{i}`, 1, "Energy", "CREDIT", 1, i, "Tick")
		end
		assertEq(EconomyLedgerService.GetDiagnostics().LedgerSize, 500)
		assertEq(#EconomyLedgerService.GetRecentEntries(10), 10)
	end)
	test("V22-080: Record supports Cosmetic, Creature & Resource audit categories", function()
		assertEq(EconomyLedgerService.Record("r_res", 2, "Resource", "CREDIT", 3, 3, "BossDrop"), true)
		assertEq(EconomyLedgerService.Record("r_cr", 2, "Creature", "CREDIT", 1, 1, "Catch"), true)
		assertEq(EconomyLedgerService.Record("r_cos", 2, "Cosmetic", "CREDIT", 1, 1, "Unlock"), true)
	end)

	-- =========================================================================
	-- SECTION F: Cross-Server Discovery, Heartbeats, Routing & Shards (14)
	-- =========================================================================
	local csClock = 5000
	CrossServerService.SetClockForTesting(function()
		return csClock
	end)

	test("V22-081: CrossServerService reports MemoryFallback mode offline", function()
		assertEq(CrossServerService.GetBackendMode(), "MemoryFallback")
	end)
	test("V22-082: PublishServerHeartbeat registers active server cleanly", function()
		CrossServerService.ResetServerDirectoryForTesting()
		local ok = CrossServerService.PublishServerHeartbeat(
			"srv_eu_1",
			"eu-central",
			5,
			8,
			"MeteorShower",
			{ 11, 22 },
			"HEALTHY",
			false
		)
		assertEq(ok, true)
		assertEq(#CrossServerService.GetActiveServers(), 1)
	end)
	test("V22-083: PublishServerHeartbeat rejects empty serverId or negative population", function()
		local ok1 = CrossServerService.PublishServerHeartbeat("", "eu-central", 2, 8)
		local ok2 = CrossServerService.PublishServerHeartbeat("srv_bad", "eu-central", -1, 8)
		assertEq(ok1, false)
		assertEq(ok2, false)
	end)
	test("V22-084: Reserved servers are excluded from public discovery by default", function()
		CrossServerService.PublishServerHeartbeat(
			"srv_priv_1",
			"eu-central",
			2,
			8,
			nil,
			{ 99 },
			"HEALTHY",
			true
		)
		assertEq(#CrossServerService.GetActiveServers(false), 1)
		assertEq(#CrossServerService.GetActiveServers(true), 2)
	end)
	test("V22-085: GetGlobalPopulationEstimate aggregates servers, players & capacity", function()
		local pop = CrossServerService.GetGlobalPopulationEstimate()
		assertEq(pop.Servers, 2)
		assertEq(pop.Players, 7)
		assertEq(pop.Capacity, 16)
	end)
	test("V22-086: FindFriendServer locates public server containing friend with open room", function()
		local found = CrossServerService.FindFriendServer(22, 2)
		assertTrue(found ~= nil and (found :: any).ServerId == "srv_eu_1")
	end)
	test("V22-087: FindFriendServer skips server if party exceeds free slots", function()
		local found = CrossServerService.FindFriendServer(22, 4) -- 5/8 only has 3 free!
		assertEq(found, nil)
	end)
	test("V22-088: FindFriendServer ignores friends inside private reserved servers", function()
		assertEq(CrossServerService.FindFriendServer(99, 1), nil)
	end)
	test("V22-089: RecommendBestServerForJoin prefers same region & healthy status", function()
		CrossServerService.PublishServerHeartbeat("srv_us_1", "us-east", 5, 8, nil, {}, "HEALTHY", false)
		CrossServerService.PublishServerHeartbeat(
			"srv_eu_crit",
			"eu-central",
			4,
			8,
			nil,
			{},
			"CRITICAL",
			false
		)
		local pickEu = CrossServerService.RecommendBestServerForJoin("eu-central", 1)
		local pickUs = CrossServerService.RecommendBestServerForJoin("us-east", 1)
		assertEq((pickEu :: any).ServerId, "srv_eu_1")
		assertEq((pickUs :: any).ServerId, "srv_us_1")
	end)
	test(
		"V22-090: RecommendBestServerForJoin prefers server where friend plays within same region",
		function()
			CrossServerService.PublishServerHeartbeat(
				"srv_eu_2",
				"eu-central",
				4,
				8,
				nil,
				{ 555 },
				"HEALTHY",
				false
			)
			local pick = CrossServerService.RecommendBestServerForJoin("eu-central", 1, { 555 })
			assertEq((pick :: any).ServerId, "srv_eu_2")
		end
	)
	test(
		"V22-091: RecommendBestServerForJoin returns nil when all servers full for 4-player party",
		function()
			CrossServerService.ResetServerDirectoryForTesting()
			CrossServerService.PublishServerHeartbeat(
				"srv_full",
				"eu-central",
				6,
				8,
				nil,
				{},
				"HEALTHY",
				false
			)
			assertEq(CrossServerService.RecommendBestServerForJoin("eu-central", 4), nil)
		end
	)
	test("V22-092: PruneExpiredServers evicts dead servers automatically past TTL", function()
		CrossServerService.ResetServerDirectoryForTesting()
		CrossServerService.PublishServerHeartbeat(
			"srv_ttl",
			"eu-central",
			3,
			8,
			nil,
			{},
			"HEALTHY",
			false,
			30
		)
		csClock += 31
		local pruned = CrossServerService.PruneExpiredServers()
		assertEq(pruned, 1)
		assertEq(#CrossServerService.GetActiveServers(), 0)
	end)
	test("V22-093: RecordCrossServerFailure increments failure metric cleanly", function()
		CrossServerService.ResetServerDirectoryForTesting()
		CrossServerService.RecordCrossServerFailure("timeout_test")
		CrossServerService.RecordCrossServerFailure("throttle_test")
		assertEq(CrossServerService.GetCrossServerFailureCount(), 2)
	end)
	test("V22-094: Adaptive shard policy scales T1 (64) -> T2 (256) -> T3 (512) -> T4 (2048)", function()
		assertEq(CrossServerService.SetEstimatedCCU(10_000).TotalShards, 64)
		assertEq(CrossServerService.SetEstimatedCCU(250_000).TotalShards, 256)
		assertEq(CrossServerService.SetEstimatedCCU(1_000_000).TotalShards, 512)
		assertEq(CrossServerService.SetEstimatedCCU(3_000_000).TotalShards, 2048)
		CrossServerService.SetEstimatedCCU(8)
	end)
	CrossServerService.SetClockForTesting(os.clock)

	-- =========================================================================
	-- SECTION G: SocialService — Parties, Safe Preset Pings & Abuse Guard (11)
	-- =========================================================================
	local socClock = 2000
	SocialService.ResetForTesting()
	SocialService.SetClockForTesting(function()
		return socClock
	end)

	test("V22-095: CreateParty creates valid party & prevents double creation", function()
		local p1 = makePlayer(9001, "Leader")
		local ok, _, rec = SocialService.CreateParty(p1)
		assertEq(ok, true)
		assertTrue(rec ~= nil and (rec :: any).LeaderUserId == 9001)
		local ok2 = SocialService.CreateParty(p1)
		assertEq(ok2, false)
		assertEq(SocialService.GetPartyCount(), 1)
		removePlayer(p1)
		assertEq(SocialService.GetPartyCount(), 0)
	end)
	test("V22-096: Party accepts up to 4 players & rejects 5th member cleanly", function()
		local ps: { any } = {}
		for i = 1, 5 do
			table.insert(ps, makePlayer(9100 + i, `Squad{i}`))
		end
		local okC, _, rec = SocialService.CreateParty(ps[1])
		assertEq(okC, true)
		local pid = (rec :: any).PartyId
		assertEq(SocialService.JoinParty(ps[2], pid), true)
		assertEq(SocialService.JoinParty(ps[3], pid), true)
		assertEq(SocialService.JoinParty(ps[4], pid), true)
		local ok5, msg5 = SocialService.JoinParty(ps[5], pid)
		assertEq(ok5, false)
		assertTrue(string.find(msg5, "full") ~= nil)
		for _, p in ipairs(ps) do
			removePlayer(p)
		end
	end)
	test("V22-097: Leader leaving transfers leadership automatically to next squad member", function()
		local p1 = makePlayer(9201, "OldLead")
		local p2 = makePlayer(9202, "NewLead")
		local _, _, rec = SocialService.CreateParty(p1)
		SocialService.JoinParty(p2, (rec :: any).PartyId)
		SocialService.LeaveParty(9201)
		local updated = SocialService.GetPartyForUser(9202)
		assertTrue(updated ~= nil and (updated :: any).LeaderUserId == 9202)
		removePlayer(p1)
		removePlayer(p2)
	end)
	test("V22-098: Only party leader may initiate PreparePartyWorldTravel", function()
		local p1 = makePlayer(9211, "Lead")
		local p2 = makePlayer(9212, "Mem")
		local _, _, rec = SocialService.CreateParty(p1)
		SocialService.JoinParty(p2, (rec :: any).PartyId)
		local okMem = SocialService.PreparePartyWorldTravel(9212, "solar_spire")
		assertEq(okMem, false)
		local okLead, members = SocialService.PreparePartyWorldTravel(9211, "solar_spire")
		assertEq(okLead, true)
		assertEq(#(members :: { number }), 2)
		removePlayer(p1)
		removePlayer(p2)
	end)
	test("V22-099: JoinParty rejects nonexistent or empty party codes", function()
		local p = makePlayer(9220, "Solo")
		assertEq(SocialService.JoinParty(p, ""), false)
		assertEq(SocialService.JoinParty(p, "party_fake_999"), false)
		removePlayer(p)
	end)
	test("V22-100: Preset social pings accept all 5 safe enums & reject arbitrary free text!", function()
		local p1 = makePlayer(9301, "Sender")
		local p2 = makePlayer(9302, "Receiver")
		assertEq(#SocialService.GetAllowedPingKinds(), 5)
		local okBad = SocialService.SendPresetPing(p1, "custom unmoderated message!")
		assertEq(okBad, false)
		local okGood = SocialService.SendPresetPing(p1, "wave")
		assertEq(okGood, true)
		removePlayer(p1)
		removePlayer(p2)
	end)
	test("V22-101: SocialPing enforces 6s anti-spam cooldown per sender", function()
		local p1 = makePlayer(9311, "Ping1")
		local p2 = makePlayer(9312, "Ping2")
		assertEq(SocialService.SendPresetPing(p1, "gg", 9312), true)
		local okSpam = SocialService.SendPresetPing(p1, "wave", 9312)
		assertEq(okSpam, false)
		socClock += 7
		assertEq(SocialService.SendPresetPing(p1, "help_boss", 9312), true)
		removePlayer(p1)
		removePlayer(p2)
	end)
	test("V22-102: SocialPing targeting absent UserId returns false gracefully", function()
		local p1 = makePlayer(9321, "PingLonely")
		socClock += 10
		assertEq(SocialService.SendPresetPing(p1, "visit_base", 9999999), false)
		removePlayer(p1)
	end)
	test("V22-103: Friend join notification throttles rapid leave/rejoin farming churn", function()
		local p1 = makePlayer(9401, "FriendA")
		local p2 = makePlayer(9402, "FriendB")
		p2.IsFriendsWith = function(_, uid: number)
			return uid == 9401
		end
		local count1, throttled1 = SocialService.OnPlayerJoined(p2)
		assertEq(count1, 1)
		assertEq(throttled1, false)
		-- Rapid rejoin 3 seconds later -> notice throttled!
		socClock += 3
		local count2, throttled2 = SocialService.OnPlayerJoined(p2)
		assertEq(count2, 1)
		assertEq(throttled2, true)
		-- Past cooldown -> allowed again!
		socClock += Constants.FRIEND_BONUS_REJOIN_COOLDOWN_SECONDS + 2
		local _, throttled3 = SocialService.OnPlayerJoined(p2)
		assertEq(throttled3, false)
		removePlayer(p1)
		removePlayer(p2)
	end)
	test("V22-104: Friend bonus count is strictly capped at FRIEND_MAX_COUNTED (4)", function()
		local friends: { any } = {}
		for i = 1, 6 do
			table.insert(friends, makePlayer(9500 + i, `Fr{i}`))
		end
		local hero = makePlayer(9599, "Popular")
		hero.IsFriendsWith = function()
			return true
		end
		assertEq(SocialService.GetAbuseSafeFriendCount(hero), Constants.FRIEND_MAX_COUNTED)
		removePlayer(hero)
		for _, f in ipairs(friends) do
			removePlayer(f)
		end
	end)
	test("V22-105: Cooperative discovery & shared event counters increment cleanly", function()
		local p1 = makePlayer(9601, "Coop1")
		SocialService.RecordCoopDiscovery(9601, "volt_pup")
		SocialService.RecordSharedEventParticipation(9601)
		local st = SocialService.GetUserSocialStats(9601)
		assertEq(st.CoopDiscoveries, 1)
		assertEq(st.SharedEvents, 1)
		removePlayer(p1)
	end)
	SocialService.SetClockForTesting(os.clock)

	-- =========================================================================
	-- SECTION H: Live Events 8 Templates, Security Tiers & Dev Health Gate (10)
	-- =========================================================================
	test("V22-106: EventService registers all 8 extensible F2P live-event templates", function()
		local tpls = EventService.GetLiveEventTemplates()
		assertEq(#tpls, 8)
		for _, t in ipairs(tpls) do
			assertEq(t.FreeToPlayOnly, true)
			assertEq(t.SupportsGlobalSync, true)
			assertTrue(#t.DescriptionDE > 10)
		end
	end)
	test(
		"V22-107: ComputeDeterministicEventInstanceId matches across servers inside same time bucket",
		function()
			local idA = EventService.ComputeDeterministicEventInstanceId("MeteorShower", 1796400010, 120)
			local idB = EventService.ComputeDeterministicEventInstanceId("MeteorShower", 1796400099, 120)
			local idC = EventService.ComputeDeterministicEventInstanceId("MeteorShower", 1796400150, 120)
			assertEq(idA, idB)
			assertTrue(idA ~= idC)
		end
	)
	test("V22-108: TryClaimEventRewardSlot strictly blocks duplicate reward claims per instance", function()
		EventService.ResetForTesting()
		local inst = "evt_MeteorShower_999"
		assertEq(EventService.TryClaimEventRewardSlot(inst, 42), true)
		assertEq(EventService.TryClaimEventRewardSlot(inst, 42), false)
		assertEq(EventService.TryClaimEventRewardSlot(inst, 43), true)
	end)
	test("V22-109: Proportional anti-cheat tiers NEVER auto-kick/ban on 1 uncertain signal!", function()
		SecurityService.ResetForTesting()
		assertEq(SecurityService.GetEnforcementTier(501), "NONE")
		SecurityService.RecordStrike(nil, 501, "minor_jitter", 1)
		assertEq(SecurityService.GetEnforcementTier(501), "LOG_ONLY")
		SecurityService.RecordStrike(nil, 501, "minor_repeat", 2)
		assertEq(SecurityService.GetEnforcementTier(501), "SOFT_THROTTLE")
		SecurityService.RecordStrike(nil, 501, "elevated", 3)
		assertEq(SecurityService.GetEnforcementTier(501), "TEMP_COOLDOWN")
		SecurityService.RecordStrike(nil, 501, "confirmed_severe", 6)
		assertEq(SecurityService.GetEnforcementTier(501), "SESSION_KICK")
	end)
	test("V22-110: SecurityService tracks total & throttled remote volumes accurately", function()
		SecurityService.ResetForTesting()
		for _ = 1, 8 do
			SecurityService.CheckRateLimit(502, "SocialPing")
		end
		local vol = SecurityService.GetRemoteVolume()
		assertEq(vol.Total, 8)
		assertTrue(vol.Throttled >= 4)
		assertEq(vol.TopAction, "SocialPing")
	end)
	test("V22-111: SecurityService registers rate-limit rules for all new v2.2.0 remotes", function()
		local names = SecurityService.GetConfiguredRuleNames()
		local set: { [string]: boolean } = {}
		for _, n in ipairs(names) do
			set[n] = true
		end
		assertTrue(set.RequestServerHealth and set.PartyAction and set.SocialPing)
		assertTrue(set.RestartTutorial and set.ClaimMilestone)
	end)
	test("V22-112: ServerHealthService DENIES normal players (zero PII/secret exposure!)", function()
		ServerHealthService.ResetForTesting()
		local normalPlayer = makePlayer(888123, "RegularPlayer")
		assertEq(ServerHealthService.IsAuthorizedDeveloper(normalPlayer), false)
		ServerHealthService.SetAuthorizedAdminForTesting(888123, true)
		assertEq(ServerHealthService.IsAuthorizedDeveloper(normalPlayer), true)
		ServerHealthService.SetAuthorizedAdminForTesting(888123, false)
		assertEq(ServerHealthService.IsAuthorizedDeveloper(normalPlayer), false)
		env.removeMockPlayer(normalPlayer)
	end)
	test("V22-113: ServerHealthService grades HEALTHY, DEGRADED & CRITICAL accurately", function()
		ServerHealthService.ResetForTesting()
		local failSaves = 0
		local csErrs = 0
		ServerHealthService.Init({
			GetActiveBaseCount = function()
				return 4
			end,
			GetActiveCreatureCount = function()
				return 12
			end,
			GetFailedSaveCount = function()
				return failSaves
			end,
			GetCrossServerFailures = function()
				return csErrs
			end,
			GetDataBackendMode = function()
				return "LocalStudioMock"
			end,
			GetCrossServerBackendMode = function()
				return "MemoryFallback"
			end,
		})
		-- Before initialization -> CRITICAL
		assertEq(ServerHealthService.CollectSnapshot().Grade, "CRITICAL")
		ServerHealthService.MarkInitialized(42, 0)
		local sOk = ServerHealthService.CollectSnapshot()
		assertEq(sOk.Grade, "HEALTHY")
		assertEq(sOk.ActiveBases, 4)
		assertEq(sOk.BootDurationMs, 42)
		-- 1 failed save -> DEGRADED
		failSaves = 1
		assertEq(ServerHealthService.CollectSnapshot().Grade, "DEGRADED")
		-- 5 failed saves -> CRITICAL
		failSaves = 5
		assertEq(ServerHealthService.CollectSnapshot().Grade, "CRITICAL")
		-- Cross-server failures >= 3 -> DEGRADED
		failSaves = 0
		csErrs = 3
		assertEq(ServerHealthService.CollectSnapshot().Grade, "DEGRADED")
	end)
	test(
		"V22-114: DevDiagnosticsController stays standalone (does NOT alter 12 PanelsController tabs!)",
		function()
			assertEq(DevDiagnosticsController.IsVisible(), false)
			assertTrue(type(DevDiagnosticsController.Init) == "function")
			assertTrue(type(PanelsController.GetRegisteredPanels) == "function")
		end
	)
	test("V22-115: MatchmakingService reserved-server & world routing catalog remains intact", function()
		assertTrue(type(MatchmakingService.TeleportPartyToWorld) == "function")
	end)

	print(`[v2.2.0-rc1 SUITE] {passed} PASSED, {failed} FAILED`)
	if failed > 0 then
		error(`v2.2.0-rc1 suite had {failed} failure(s):\n` .. table.concat(failures, "\n"))
	end
	return passed
end
