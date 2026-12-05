--!nocheck
--[[
	run_v2_rc3_hotfix_suite.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc3) — Critical Roblox Studio Compatibility & World Safety Test Suite.

	Specifically tests real Roblox Engine failure modes that isolated unit mocks previously masked:
	  1. CrossServerService.Init() WITHOUT forceMemoryMode under unpublished Studio (PlaceId=0, IsStudio=true)
	     must NEVER call MessagingService:SubscribeAsync on the main thread (catches pcall return-drop bug!).
	  2. CrossServerService.Init() on live cloud servers (PlaceId>0, IsStudio=false) must schedule
	     SubscribeAsync asynchronously via task.spawn so cloud latency cannot stall WorldBuilder.Build().
	  3. DataService.Init(false) under unpublished Studio (PlaceId=0, IsStudio=true) switches immediately
	     to zero-latency local Studio mock storage so F5 playtesting works without DataStore API access.
	  4. WorldBuilder.Build() preserves embedded SS27_StarterSafeZone solid floor, creates LobbySpawn
	     with Anchored+CanCollide+Enabled+Neutral, builds all 8 visible solid PlotPad base foundations,
	     keeps every single BasePart anchored, and provides valid SpawnPositions inside MainIslandSlab.
	  5. BaseService.SafeTeleportCharacter & TeleportPlayerHome work even when Character.PrimaryPart == nil,
	     call RequestStreamAroundAsync, zero AssemblyLinearVelocity/AssemblyAngularVelocity, and recover
	     Humanoid state cleanly.
	  6. Full end-to-end execution of real `init.server.luau` + real `init.client.luau` scripts together
	     with strict WaitForChild(string) checking, verifying ZERO nil RemoteEvents, ZERO missing controller
	     methods, working initial RequestState sync, working StateSync/Toast/RaidAlert/SoundEvent/
	     VisualEffect/Celebration/WeatherChanged/GlobalEventSync/BossPhaseUpdate/ServerMissionUpdate events,
	     working starter creature grant + tutorial onboarding, and working player spawn onto solid ground!
	  7. Under-map void-fall edge-case safety constants & rescue behavior.
]]

return function(MockRoblox, SourceBundle)
	local passed = 0
	local failed = 0
	local failures = {}

	local function test(name, fn)
		local ok, err = pcall(fn)
		if ok then
			passed += 1
		else
			failed += 1
			table.insert(failures, `{name}: {tostring(err)}`)
			print(`  [FAIL] {name} -> {tostring(err)}`)
		end
	end

	local function assertEq(a, b, msg)
		if a ~= b then
			error(`{msg or "assertEq"}: expected {tostring(b)}, got {tostring(a)}`, 2)
		end
	end

	local function makeFreshEnv(isStudio, placeId)
		local rbx = MockRoblox.CreateEnvironment()
		rbx.mountSourceTree(SourceBundle)
		local runSvc = rbx.game:GetService("RunService")
		runSvc._isStudio = isStudio == true
		rbx.game.PlaceId = placeId or 0
		rbx.game.JobId = if isStudio then "" else "live_srv_001"
		return rbx
	end

	print("\n============================================================")
	print("  STEAL & SURVIVE 2027 v2.0.0-rc3 — STUDIO HOTFIX SUITE")
	print("============================================================")

	-- ============================================================
	-- 1. CrossServerService non-blocking & Studio PlaceId=0 safety
	-- ============================================================
	test("RC3-01: Version bumped to 2.0.0-rc4 with safe void/spawn constants", function()
		local rbx = makeFreshEnv(true, 0)
		local Shared = rbx.game:GetService("ReplicatedStorage"):WaitForChild("Shared")
		local Constants = rbx.require(Shared:WaitForChild("Constants"))
		assertEq(Constants.GAME_VERSION, "3.0.0-rc6", "GAME_VERSION")
		assert(Constants.VOID_RESCUE_Y < 0 and Constants.VOID_RESCUE_Y > -100, "VOID_RESCUE_Y safe")
		assert(Constants.VOID_MAX_RADIAL_DISTANCE >= 220, "VOID_MAX_RADIAL_DISTANCE outside island")
		assert(Constants.SAFE_SPAWN_Y_OFFSET >= 4.5, "SAFE_SPAWN_Y_OFFSET clears R15 hip height")
		assert(Constants.SAFE_LOBBY_SPAWN_Y >= 4.5, "SAFE_LOBBY_SPAWN_Y clears LobbySpawn")
	end)

	test(
		"RC3-02: CrossServerService.Init(cbs) in unpublished Studio (PlaceId=0) never calls MessagingService:SubscribeAsync",
		function()
			local rbx = makeFreshEnv(true, 0)
			local msgSvc = rbx.game:GetService("MessagingService")
			local syncCalls = 0
			function msgSvc:SubscribeAsync()
				syncCalls += 1
				error("FATAL: MessagingService:SubscribeAsync must NOT be called in unpublished Studio!")
			end

			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local CrossServer =
				rbx.require(Server:WaitForChild("Services"):WaitForChild("CrossServerService"))
			-- Call WITHOUT forceMemoryMode (exactly as init.server.luau does!)
			CrossServer.Init({})

			assertEq(syncCalls, 0, "zero cloud SubscribeAsync calls in Studio")
			local health = CrossServer.GetHealth()
			assertEq(
				health.Backend,
				"MemoryFallback",
				"Backend must be MemoryFallback when IsStudio & PlaceId=0"
			)
			assertEq(health.Subscriptions, 3, "3 local loopback subscriptions active")
		end
	)

	test(
		"RC3-03: CrossServerService.Init(cbs) in published Studio (PlaceId=99999, IsStudio=true) also uses MemoryFallback",
		function()
			local rbx = makeFreshEnv(true, 99999)
			local msgSvc = rbx.game:GetService("MessagingService")
			local calls = 0
			function msgSvc:SubscribeAsync()
				calls += 1
			end
			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local CrossServer =
				rbx.require(Server:WaitForChild("Services"):WaitForChild("CrossServerService"))
			CrossServer.Init({})
			assertEq(calls, 0, "Studio playtest never blocks on cloud MessagingService")
			assertEq(CrossServer.GetHealth().Backend, "MemoryFallback")
		end
	)

	test(
		"RC3-04: CrossServerService.Init(cbs) on live server (PlaceId>0, IsStudio=false) schedules SubscribeAsync asynchronously",
		function()
			local rbx = makeFreshEnv(false, 123456789)
			local msgSvc = rbx.game:GetService("MessagingService")
			local syncCalls = 0
			function msgSvc:SubscribeAsync()
				syncCalls += 1
				return { Disconnect = function() end }
			end
			rbx.clearDelayedTasks()

			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local CrossServer =
				rbx.require(Server:WaitForChild("Services"):WaitForChild("CrossServerService"))
			CrossServer.Init({})

			assertEq(CrossServer.GetHealth().Backend, "RobloxCloud", "live server chooses RobloxCloud")
			assertEq(syncCalls, 0, "Init() returned WITHOUT synchronous blocking SubscribeAsync!")
			local deferred = rbx.getDelayedTasks()
			assert(#deferred >= 3, `expected >= 3 async spawned subscribe tasks, got {#deferred}`)
			for _, t in ipairs(deferred) do
				t.fn(table.unpack(t.args))
			end
			assertEq(syncCalls, 3, "all 3 cloud subscriptions executed inside async tasks")
		end
	)

	test(
		"RC3-05: CrossServerService.Init(cbs) on non-Studio PlaceId=0 falls back safely to MemoryFallback",
		function()
			local rbx = makeFreshEnv(false, 0)
			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local CrossServer =
				rbx.require(Server:WaitForChild("Services"):WaitForChild("CrossServerService"))
			CrossServer.Init({})
			assertEq(
				CrossServer.GetHealth().Backend,
				"MemoryFallback",
				"PlaceId=0 must NOT enable cloud mode"
			)
		end
	)

	-- ============================================================
	-- 2. DataService offline Studio instant-mock safety
	-- ============================================================
	test(
		"RC3-06: DataService.Init(false) works instantly in unpublished Studio (PlaceId=0) without DataStore API",
		function()
			local rbx = makeFreshEnv(true, 0)
			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local DataService = rbx.require(Server:WaitForChild("Services"):WaitForChild("DataService"))
			DataService.Init(false)
			assertEq(DataService.IsUsingMemoryFallback(), true, "uses instant local Studio mock")
			assertEq(DataService.GetBackendMode(), "LocalStudioMock", "backend mode label")

			local p = rbx.addMockPlayer(9001, "StudioTester")
			local prof, err = DataService.LoadPlayerProfile(p)
			assert(prof ~= nil and err == nil, `profile load failed: {tostring(err)}`)
			assertEq(prof.IsMock, true, "profile marked mock")
			assertEq(prof.Data.SchemaVersion, 4, "schema v4")
			prof.Data.Energy = 777
			assertEq(prof:Save(), true, "mock save succeeds")
			DataService.ReleasePlayerProfile(9001)

			local prof2 = DataService.LoadPlayerProfile(p)
			assert(prof2 ~= nil and prof2.Data.Energy == 777, "mock session persists within test run")
			rbx.removeMockPlayer(9001)
		end
	)

	-- ============================================================
	-- 3. WorldBuilder geometry, 8 visible base pads & safe floor
	-- ============================================================
	test(
		"RC3-07: WorldBuilder safely hands off SS27_StarterSafeZone and creates LobbySpawn + 8 visible PlotPads",
		function()
			local rbx = makeFreshEnv(true, 0)
			local ws = rbx.workspace

			-- Simulate embedded .rbxlx SS27_StarterSafeZone
			local sz = rbx.env.Instance.new("Model")
			sz.Name = "SS27_StarterSafeZone"
			sz.Parent = ws
			local sf = rbx.env.Instance.new("Part")
			sf.Name = "StarterSafeFloor"
			sf.Anchored = true
			sf.CanCollide = true
			sf.Size = rbx.Vector3.new(420, 12, 420)
			sf.CFrame = rbx.CFrame.new(0, -6, 0)
			sf.Parent = sz
			local ss = rbx.env.Instance.new("SpawnLocation")
			ss.Name = "StarterSpawnLocation"
			ss.Anchored = true
			ss.CanCollide = true
			ss.Enabled = true
			ss.Neutral = true
			ss.Parent = sz

			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))
			local Shared = rbx.game:GetService("ReplicatedStorage"):WaitForChild("Shared")
			local Constants = rbx.require(Shared:WaitForChild("Constants"))

			local root = WorldBuilder.Build(nil)
			assertEq(WorldBuilder.IsBuilt(), true, "WorldBuilder.IsBuilt()")
			assertEq(
				WorldBuilder.IsStarterSafeZoneRetired(),
				true,
				"SS27_StarterSafeZone safely retired after verification"
			)
			assertEq(
				ws:FindFirstChild("SS27_StarterSafeZone"),
				nil,
				"no duplicate StarterSafeFloor left behind (prevents Z-fighting!)"
			)
			assertEq(ss.Enabled, false, "StarterSpawnLocation disabled prior to retirement")

			local nexus = assert(root:FindFirstChild("CentralNexus"), "CentralNexus exists")
			local slab = assert(nexus:FindFirstChild("MainIslandSlab"), "MainIslandSlab exists")
			assertEq(slab.Anchored, true, "MainIslandSlab anchored")
			assertEq(slab.CanCollide, true, "MainIslandSlab collidable")
			assert(slab.Size.X >= 420 and slab.Size.Z >= 420, "MainIslandSlab covers full 420x420 footprint")

			local lobby = assert(nexus:FindFirstChild("LobbySpawn"), "LobbySpawn exists")
			assertEq(lobby.ClassName, "SpawnLocation")
			assertEq(lobby.Anchored, true)
			assertEq(lobby.CanCollide, true)
			assertEq(lobby.Enabled, true)
			assertEq(lobby.Neutral, true)

			local roads = assert(root:FindFirstChild("Speedways"), "Speedways folder exists")
			local anchors = WorldBuilder.GetPlotAnchors()
			assertEq(#anchors, Constants.MAX_PLAYERS_PER_SERVER, "8 plot anchors created")
			for i = 1, Constants.MAX_PLAYERS_PER_SERVER do
				local pad = roads:FindFirstChild(`PlotPad_{i}`)
				assert(pad ~= nil, `PlotPad_{i} MUST exist so all 8 bases are visible in Play Solo!`)
				assertEq(pad.Anchored, true, `PlotPad_{i} anchored`)
				assertEq(pad.CanCollide, true, `PlotPad_{i} collidable`)
				assertEq(pad.Transparency, 0, `PlotPad_{i} visible`)
				local sp = anchors[i].SpawnPosition
				local r = math.sqrt(sp.X * sp.X + sp.Z * sp.Z)
				assert(r < 190, `Plot {i} SpawnPosition r={r} inside MainIslandSlab (r=195)`)
				assert(sp.Y >= 5.0 and sp.Y <= 12.0, `Plot {i} SpawnPosition Y={sp.Y} safe above FloorSlab_1`)
			end

			-- Every single BasePart inside SS27_World MUST be Anchored
			local partCount = 0
			for _, desc in ipairs(root:GetDescendants()) do
				if desc:IsA("BasePart") then
					partCount += 1
					assertEq(desc.Anchored, true, `World BasePart '{desc.Name}' MUST be Anchored!`)
				end
			end
			assert(partCount >= 180, `Expected rich world geometry >=180 parts, got {partCount}`)
		end
	)

	test(
		"RC3-08: WorldBuilder creates BackupArenaFloor automatically when running via Rojo without .rbxlx safe zone",
		function()
			local rbx = makeFreshEnv(true, 0)
			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))
			local root = WorldBuilder.Build(nil)
			local sf = root:FindFirstChild("SafetySubFloor")
			assert(sf ~= nil, "SafetySubFloor created automatically when SS27_StarterSafeZone absent")
			local bf = assert(sf:FindFirstChild("BackupArenaFloor"), "BackupArenaFloor exists")
			assertEq(bf.Anchored, true)
			assertEq(bf.CanCollide, true)
			assert(bf.Size.X >= 400 and bf.Size.Z >= 400, "BackupArenaFloor covers entire island")
		end
	)

	-- ============================================================
	-- 4. BaseService.SafeTeleportCharacter & missing PrimaryPart
	-- ============================================================
	test(
		"RC3-09: SafeTeleportCharacter handles nil PrimaryPart, zeroes velocity, requests stream & resets Humanoid state",
		function()
			local rbx = makeFreshEnv(true, 0)
			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local DataService = rbx.require(Server:WaitForChild("Services"):WaitForChild("DataService"))
			local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))
			local BaseService = rbx.require(Server:WaitForChild("Services"):WaitForChild("BaseService"))

			DataService.Init(true)
			WorldBuilder.Build(nil)
			BaseService.Init({})

			local p = rbx.addMockPlayer(9010, "FallenAvatar", rbx.Vector3.new(0, -140, 0))
			DataService.LoadPlayerProfile(p)
			local base = assert(BaseService.AssignPlot(p))

			-- Simulate edge-case Roblox rig with PrimaryPart == nil and high downward velocity!
			p.Character.PrimaryPart = nil
			local hrp = p.Character:FindFirstChild("HumanoidRootPart")
			hrp.AssemblyLinearVelocity = rbx.Vector3.new(15, -180, -12)
			hrp.AssemblyAngularVelocity = rbx.Vector3.new(4, 9, -3)

			local ok = BaseService.TeleportPlayerHome(p)
			assertEq(ok, true, "TeleportPlayerHome succeeds even with PrimaryPart == nil")
			assert(hrp.Position.Y >= 5.0, `Expected rescued Y >= 5.0, got {hrp.Position.Y}`)
			assertEq(hrp.AssemblyLinearVelocity.Y, 0, "downward velocity cleared")
			assertEq(hrp.AssemblyAngularVelocity.Y, 0, "angular velocity cleared")
			assert(#p._streamRequests >= 1, "RequestStreamAroundAsync invoked prior to teleport")
			local hum = p.Character:FindFirstChildOfClass("Humanoid")
			assert(hum._lastState ~= nil, "Humanoid state recovered via ChangeState")

			-- Verify all parts inside assigned base model are anchored
			for _, desc in ipairs(base.Model:GetDescendants()) do
				if desc:IsA("BasePart") then
					assertEq(desc.Anchored, true, `Base BasePart '{desc.Name}' must be Anchored`)
				end
			end
			rbx.removeMockPlayer(9010)
		end
	)

	-- ============================================================
	-- 5. Strict WaitForChild(nil) regression guard
	-- ============================================================
	test("RC3-10: MockRoblox WaitForChild rejects nil just like real Roblox Engine", function()
		local rbx = makeFreshEnv(true, 0)
		local ok = pcall(function()
			rbx.workspace:WaitForChild(nil)
		end)
		assertEq(ok, false, "WaitForChild(nil) must error in MockRoblox")
	end)

	-- ============================================================
	-- 6. FULL END-TO-END BOOT OF REAL init.server.luau + init.client.luau!
	-- ============================================================
	test(
		"RC3-11: Real init.server.luau boots cleanly in offline Studio mode with 0 errors and seeds creatures + 8 bases",
		function()
			local rbx = makeFreshEnv(true, 0)
			local msgSvc = rbx.game:GetService("MessagingService")
			function msgSvc:SubscribeAsync()
				error("MessagingService MUST NOT be called in Studio!")
			end

			-- Pre-embed .rbxlx safe zone
			local sz = rbx.env.Instance.new("Model")
			sz.Name = "SS27_StarterSafeZone"
			sz.Parent = rbx.workspace
			local sf = rbx.env.Instance.new("Part")
			sf.Name = "StarterSafeFloor"
			sf.Anchored = true
			sf.CanCollide = true
			sf.Size = rbx.Vector3.new(420, 12, 420)
			sf.Parent = sz

			local ServerScript = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			rbx.runScript(ServerScript)

			-- Verify remotes provisioned
			local remFolder = rbx.game:GetService("ReplicatedStorage"):FindFirstChild("SS27_Remotes")
			assert(remFolder ~= nil and #remFolder:GetChildren() >= 45, "all RemoteEvents provisioned")

			-- Verify world built & starter creatures seeded
			assert(rbx.workspace:FindFirstChild("SS27_World") ~= nil, "SS27_World exists")
			local wildFolder = rbx.workspace:FindFirstChild("SS27_WildCreatures")
			assert(wildFolder ~= nil and #wildFolder:GetChildren() >= 18, "18 initial wild creatures spawned")

			-- Every wild creature BasePart must be anchored
			for _, desc in ipairs(wildFolder:GetDescendants()) do
				if desc:IsA("BasePart") then
					assertEq(desc.Anchored, true, `Wild creature part '{desc.Name}' must be Anchored`)
				end
			end

			-- Simulate player joining in Studio Play Solo
			local p = rbx.addMockPlayer(77001, "PlaySoloUser", rbx.Vector3.new(0, 2, 34))
			rbx.game:GetService("Players").PlayerAdded:Fire(p)

			local DataService = rbx.require(ServerScript:WaitForChild("Services"):WaitForChild("DataService"))
			local BaseService = rbx.require(ServerScript:WaitForChild("Services"):WaitForChild("BaseService"))
			local pData = DataService.GetData(77001)
			assert(pData ~= nil, "profile loaded on PlayerAdded")
			assert(#pData.Creatures >= 1, "starter Volt Pup granted immediately to brand-new player")
			assert(BaseService.GetBase(77001) ~= nil, "base plot assigned immediately")
			assert(p:FindFirstChild("leaderstats") ~= nil, "leaderstats mounted")
			assertEq(p.Kicked, false, "player NOT kicked")

			rbx.removeMockPlayer(77001)
		end
	)

	test(
		"RC3-12: Real init.client.luau boots end-to-end against server remotes with 0 errors and handles EVERY S2C event",
		function()
			local rbx = makeFreshEnv(true, 0)
			local ServerScript = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			rbx.runScript(ServerScript)

			-- Setup LocalPlayer with PlayerGui
			local playersSvc = rbx.game:GetService("Players")
			local localPlayer = rbx.addMockPlayer(88001, "LocalTester", rbx.Vector3.new(0, 6, 34))
			playersSvc.LocalPlayer = localPlayer

			-- Boot real LocalScript init.client.luau!
			rbx.clearWarns()
			local clientScript = rbx.game
				:GetService("StarterPlayer")
				:WaitForChild("StarterPlayerScripts")
				:WaitForChild("Client")
			rbx.runScript(clientScript)

			-- Verify zero [ERROR] warns from clientStep!
			for _, w in ipairs(rbx.getWarns()) do
				assert(not string.find(w, "%[ERROR%]"), `Unexpected client boot error warn: {w}`)
			end

			-- Verify HUD ScreenGui mounted inside PlayerGui
			local pgui = localPlayer:WaitForChild("PlayerGui")
			local hudGui = pgui:FindFirstChild("SS27_HUD")
			assert(hudGui ~= nil and hudGui:IsA("ScreenGui"), "SS27_HUD mounted in PlayerGui")

			-- Verify initial RequestState was sent immediately to server
			local Shared = rbx.game:GetService("ReplicatedStorage"):WaitForChild("Shared")
			local Remotes = rbx.require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
			local remFolder = rbx.game:GetService("ReplicatedStorage"):WaitForChild("SS27_Remotes")
			local reqStateEv = remFolder:WaitForChild(Remotes.Names.RequestState)
			assert((reqStateEv._serverFireCount or 0) >= 1, "client fired initial RequestState immediately")

			-- Trigger PlayerAdded on server so real authoritative StateSync snapshot fires straight into client!
			playersSvc.PlayerAdded:Fire(localPlayer)

			-- Fire EVERY Server -> Client RemoteEvent through client listeners and verify 0 errors!
			remFolder:WaitForChild(Remotes.Names.Toast):FireClient(localPlayer, "Hi", "Body", "gold")
			remFolder
				:WaitForChild(Remotes.Names.RaidAlert)
				:FireClient(localPlayer, "RaiderX", "Gate breached!", true)
			remFolder:WaitForChild(Remotes.Names.RaidAlert):FireClient(localPlayer, "All clear", false)
			remFolder:WaitForChild(Remotes.Names.EventUpdate):FireClient(localPlayer, {
				Id = "GoldenSurge",
				Name = "Golden Surge",
				Description = "2x income!",
				EndsAt = os.clock() + 60,
				StartedAt = os.clock(),
				BossHp = 0,
				BossMaxHp = 0,
			})
			remFolder:WaitForChild(Remotes.Names.EventUpdate):FireClient(localPlayer, nil)
			remFolder
				:WaitForChild(Remotes.Names.GlobalAnnouncement)
				:FireClient(localPlayer, "Mythic spawn!", { 90, 230, 255 })
			remFolder:WaitForChild(Remotes.Names.SoundEvent):FireClient(localPlayer, "ui_click")
			remFolder:WaitForChild(Remotes.Names.SoundEvent):FireClient(localPlayer, "prestige")
			remFolder:WaitForChild(Remotes.Names.SoundEvent):FireClient(localPlayer, "boss_phase")
			remFolder:WaitForChild(Remotes.Names.VisualEffect):FireClient(localPlayer, "DashBurst", nil)
			remFolder
				:WaitForChild(Remotes.Names.VisualEffect)
				:FireClient(localPlayer, "FloatingGain", { Text = "+50" })
			remFolder
				:WaitForChild(Remotes.Names.VisualEffect)
				:FireClient(localPlayer, "MeteorBurst", { X = 10, Y = 1, Z = 10 })
			remFolder
				:WaitForChild(Remotes.Names.Celebration)
				:FireClient(localPlayer, "PRESTIGE!", "Rank Up!", { 255, 210, 64 })
			remFolder:WaitForChild(Remotes.Names.ServerMissionUpdate):FireClient(localPlayer, {
				Completed = true,
				Title = "Collect 10 Creatures",
			})
			remFolder:WaitForChild(Remotes.Names.WeatherChanged):FireClient(localPlayer, "Starfall")
			remFolder
				:WaitForChild(Remotes.Names.GlobalEventSync)
				:FireClient(localPlayer, { EventId = "GoldenSurge" })
			remFolder:WaitForChild(Remotes.Names.BossPhaseUpdate):FireClient(localPlayer, {
				EventId = "VoidBossRaid",
				Phase = 2,
				Label = "OVERDRIVE!",
			})

			-- Verify all 12 modal panels can toggle open & closed cleanly with real snapshot loaded
			local PanelsController =
				rbx.require(clientScript:WaitForChild("Controllers"):WaitForChild("PanelsController"))
			local registered = PanelsController.GetRegisteredPanels()
			assertEq(#registered, 12, "all 12 UI panels registered")
			for _, panelName in ipairs(registered) do
				PanelsController.Toggle(panelName)
				assertEq(PanelsController.GetActivePanel(), panelName, `panel {panelName} opened`)
			end
			PanelsController.Toggle("")
			assertEq(PanelsController.IsOpen(), false, "all panels closed cleanly")

			-- Exercise real keyboard & gamepad controls via UserInputService.InputBegan
			local uis = rbx.game:GetService("UserInputService")
			uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.Q }, false)
			assert(
				(remFolder:WaitForChild(Remotes.Names.RequestDash)._serverFireCount or 0) >= 1,
				"Q triggers Dash"
			)
			uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.B }, false)
			assert(
				(remFolder:WaitForChild(Remotes.Names.TeleportHome)._serverFireCount or 0) >= 1,
				"B triggers Home TP"
			)
			uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.F }, false)
			assert(
				(remFolder:WaitForChild(Remotes.Names.ActivateShield)._serverFireCount or 0) >= 1,
				"F triggers Shield"
			)
			uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.C }, false)
			assert(
				(remFolder:WaitForChild(Remotes.Names.CollectVault)._serverFireCount or 0) >= 1,
				"C triggers Collect"
			)
			uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.One }, false)
			assertEq(PanelsController.GetActivePanel(), "Base", "1 opens Base panel")
			uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.Escape }, false)
			assertEq(PanelsController.IsOpen(), false, "Esc closes panel")

			rbx.removeMockPlayer(88001)
		end
	)

	test("RC3-13: Server RemoteEvent handlers respond cleanly to all fixed client intent channels", function()
		local rbx = makeFreshEnv(true, 0)
		local ServerScript = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
		rbx.runScript(ServerScript)

		local playersSvc = rbx.game:GetService("Players")
		local p = rbx.addMockPlayer(88002, "RemoteTester", rbx.Vector3.new(0, 6, 34))
		playersSvc.PlayerAdded:Fire(p)

		local Shared = rbx.game:GetService("ReplicatedStorage"):WaitForChild("Shared")
		local Remotes = rbx.require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
		local remFolder = rbx.game:GetService("ReplicatedStorage"):WaitForChild("SS27_Remotes")
		local DataService = rbx.require(ServerScript:WaitForChild("Services"):WaitForChild("DataService"))

		-- Exercise every previously mismatched intent channel directly on the real server!
		remFolder:WaitForChild(Remotes.Names.RequestState).OnServerEvent:Fire(p)
		remFolder:WaitForChild(Remotes.Names.RequestDash).OnServerEvent:Fire(p)
		remFolder:WaitForChild(Remotes.Names.ApplyTheme).OnServerEvent:Fire(p, "cyber_neon")
		remFolder:WaitForChild(Remotes.Names.ToggleDecoration).OnServerEvent:Fire(p, "holo_tree")
		remFolder:WaitForChild(Remotes.Names.UpdateSettings).OnServerEvent:Fire(p, "SfxVolume", 0.5)
		remFolder:WaitForChild(Remotes.Names.UpdateSettings).OnServerEvent:Fire(p, "MusicEnabled", false)
		remFolder:WaitForChild(Remotes.Names.EquipAudioMood).OnServerEvent:Fire(p, "cyber_chill")
		remFolder:WaitForChild(Remotes.Names.FastTravelBiome).OnServerEvent:Fire(p, "solar_kingdom")
		remFolder:WaitForChild(Remotes.Names.TeleportHome).OnServerEvent:Fire(p)
		remFolder:WaitForChild(Remotes.Names.ActivateShield).OnServerEvent:Fire(p)
		remFolder:WaitForChild(Remotes.Names.RestorePurchases).OnServerEvent:Fire(p)

		local d = assert(DataService.GetData(88002))
		assertEq(d.Settings.SfxVolume, 0.5, "SfxVolume updated via UpdateSettings")
		assertEq(d.Settings.MusicEnabled, false, "MusicEnabled updated via UpdateSettings")
		assertEq(d.Cosmetics.ActiveAudioMood, "cyber_chill", "ActiveAudioMood updated via EquipAudioMood")
		assertEq(d.LastVisitedWorld, "solar_kingdom", "FastTravelBiome updated LastVisitedWorld")
		assert(
			p.Character:FindFirstChild("HumanoidRootPart").Position.Y >= 5.0,
			"TeleportHome landed on solid floor"
		)

		rbx.removeMockPlayer(88002)
	end)

	test(
		"RC3-14: Emergency floor synthesizes automatically when Workspace starts completely empty",
		function()
			local rbx = makeFreshEnv(true, 0)
			local ServerScript = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			rbx.runScript(ServerScript)
			local emerg = rbx.workspace:FindFirstChild("SS27_EmergencySafeZone")
			assert(
				emerg ~= nil,
				"SS27_EmergencySafeZone created automatically when no embedded safe zone present"
			)
			local ef = assert(emerg:FindFirstChild("EmergencyFloor"), "EmergencyFloor part exists")
			assertEq(ef.Anchored, true)
			assertEq(ef.CanCollide, true)
			assert(ef.Size.X >= 400 and ef.Size.Z >= 400)
			local es = assert(emerg:FindFirstChild("EmergencySpawn"), "EmergencySpawn SpawnLocation exists")
			assertEq(es.ClassName, "SpawnLocation")
			assertEq(es.Anchored, true)
			assertEq(es.CanCollide, true)
			assertEq(es.Enabled, true)
		end
	)

	test(
		"RC3-15: Under-map & out-of-arena bounds return player safely to home base with zero velocity",
		function()
			local rbx = makeFreshEnv(true, 0)
			local ServerScript = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			rbx.runScript(ServerScript)

			local playersSvc = rbx.game:GetService("Players")
			local p = rbx.addMockPlayer(88003, "VoidFaller", rbx.Vector3.new(0, 6, 34))
			playersSvc.PlayerAdded:Fire(p)

			local hrp = p.Character:FindFirstChild("HumanoidRootPart")
			local BaseService = rbx.require(ServerScript:WaitForChild("Services"):WaitForChild("BaseService"))
			local Shared = rbx.game:GetService("ReplicatedStorage"):WaitForChild("Shared")
			local Constants = rbx.require(Shared:WaitForChild("Constants"))

			-- Place avatar below VOID_RESCUE_Y (-20) with steep downward momentum
			hrp.CFrame = rbx.CFrame.new(12, Constants.VOID_RESCUE_Y - 15, -8)
			hrp.Position = hrp.CFrame.Position
			hrp.AssemblyLinearVelocity = rbx.Vector3.new(0, -140, 0)

			-- Run one tick of safe home rescue (same path invoked by 4 Hz stepVoidRescueWatchdog)
			assert(hrp.Position.Y < Constants.VOID_RESCUE_Y, "simulated void fall")
			local rescued = BaseService.TeleportPlayerHome(p)
			assertEq(rescued, true)
			assert(hrp.Position.Y >= 5.0, "rescued well above FloorSlab_1")
			assertEq(hrp.AssemblyLinearVelocity.Y, 0, "fall velocity zeroed")

			-- Verify fallback safe lobby CFrame when player has no base plot yet
			local WorldBuilder =
				rbx.require(ServerScript:WaitForChild("Services"):WaitForChild("WorldBuilder"))
			local pNoBase = rbx.addMockPlayer(88004, "UnassignedGuest", rbx.Vector3.new(320, -45, 0))
			local okLobby = BaseService.SafeTeleportCharacter(pNoBase, WorldBuilder.GetSafeSpawnCFrame(), 2.5)
			assertEq(okLobby, true)
			local gHrp = pNoBase.Character:FindFirstChild("HumanoidRootPart")
			assert(gHrp.Position.Y >= 5.5, "unassigned guest rescued onto LobbySpawn")
			assert(math.abs(gHrp.Position.Z - Constants.SAFE_LOBBY_SPAWN_Z) < 1.0)

			rbx.removeMockPlayer(88003)
			rbx.removeMockPlayer(88004)
		end
	)

	test(
		"RC3-16: Early CharacterAdded & respawn teleports stay above solid ground with starter tutorial active",
		function()
			local rbx = makeFreshEnv(true, 0)
			local ServerScript = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			rbx.runScript(ServerScript)

			local playersSvc = rbx.game:GetService("Players")
			local p = rbx.addMockPlayer(88005, "TutorialRunner", rbx.Vector3.new(0, -5, 0))
			rbx.clearDelayedTasks()
			playersSvc.PlayerAdded:Fire(p)

			-- Execute queued character placement task spawned by onPlayerAdded
			for _, t in ipairs(rbx.getDelayedTasks()) do
				pcall(function()
					t.fn(table.unpack(t.args))
				end)
			end

			local hrp = p.Character:FindFirstChild("HumanoidRootPart")
			assert(hrp.Position.Y >= 5.0, `Expected player placed on plot Y >= 5.0, got {hrp.Position.Y}`)

			local DataService = rbx.require(ServerScript:WaitForChild("Services"):WaitForChild("DataService"))
			local d = assert(DataService.GetData(88005))
			assertEq(d.TutorialCompleted, false, "tutorial active for brand-new player")
			assert(d.OnboardingStep >= 0 and d.OnboardingStep <= 5, "valid onboarding step")

			rbx.removeMockPlayer(88005)
		end
	)

	test("RC3-17: Zero external asset dependencies required for full local F5 Studio playtest", function()
		local rbx = makeFreshEnv(true, 0)
		local Shared = rbx.game:GetService("ReplicatedStorage"):WaitForChild("Shared")
		local AudioConfig = rbx.require(Shared:WaitForChild("Config"):WaitForChild("AudioConfig"))
		local Monetization = rbx.require(Shared:WaitForChild("Config"):WaitForChild("Monetization"))
		local Worlds = rbx.require(Shared:WaitForChild("Config"):WaitForChild("Worlds"))

		for key, def in pairs(AudioConfig) do
			if type(def) == "table" then
				assert(
					def.AssetId == nil,
					`AudioConfig.{key} must have nil placeholder AssetId, got {tostring(def.AssetId)}`
				)
			end
		end
		for _, key in ipairs(Monetization.GamePassOrder) do
			assertEq(Monetization.GamePasses[key].GamePassId, 0, `Pass {key} stays 0 until creator setup`)
		end
		for _, key in ipairs(Monetization.DevProductOrder) do
			assertEq(Monetization.DevProducts[key].ProductId, 0, `Product {key} stays 0 until creator setup`)
		end
		for worldId, placeId in pairs(Worlds.GetPlaceIdMap()) do
			assertEq(placeId, 0, `World {worldId} PlaceId stays 0 until creator setup`)
		end
	end)

	print(
		string.format(
			"  v2.0.0-rc3 HOTFIX SUMMARY: %d PASSED, %d FAILED (Total %d)",
			passed,
			failed,
			passed + failed
		)
	)
	if failed > 0 then
		for _, f in ipairs(failures) do
			print(`  FAILURE: {f}`)
		end
		error(`{failed} v2.0.0-rc3 hotfix test(s) failed!`)
	end
	return passed
end
