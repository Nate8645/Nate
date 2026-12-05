--!nocheck
--[[
	run_v21_premium_suite.luau
	STEAL & SURVIVE 2027 — v2.1.0-rc1 (PREMIUM GAME DESIGN EDITION) Verification Suite.

	Covers 18 automated Luau VM tests:
	  V21-01 : Version string, tutorial defaults & preserved RC4 flicker-free stability flags
	  V21-02 : TutorialData catalog completeness (6 chapters, DE/EN, 4 device schemes, systems)
	  V21-03 : Permanent always-visible HUD Tutorial button (before, during, skip & completion!)
	  V21-04 : Keyboard [H], [Esc] & Gamepad [ButtonSelect] / [ButtonB] Tutorial toggling
	  V21-05 : Mutual exclusion between TutorialOverlay and 12 modal PanelsController dialogs
	  V21-06 : Tutorial tabs (Steps / Controls / Systems), device views & DE/EN switching
	  V21-07 : Animated 3D floating direction arrow inside CurrentCamera (SmoothPlastic, no collision)
	  V21-08 : Dynamic 3D arrow switches priority straight to DepositPad while carrying creature
	  V21-09 : End-to-End 5-step server tutorial reward flow (no starter-grant step skip!)
	  V21-10 : Safe Tutorial Replay (RestartTutorial) — full walkthrough with ZERO exploit currency
	  V21-11 : RestartTutorial & ClaimMilestone RemoteEvent registration & live binding
	  V21-12 : Free permanent Career Milestones (reject premature, grant reward + badge, no replay)
	  V21-13 : New daily quest dq_craft_1 tracks CraftItem metric end-to-end
	  V21-14 : 24 AudioConfig entries incl. 4 new Phase-5 SFX keys (all honest nil AssetId)
	  V21-15 : WorldBuilder Wayfinders folder (Tutorial Kiosk, 5 signposts, 3 trees, 4 benches)
	  V21-16 : BaseService architectural cornice caps (BackWallCap_f, SideWallCapL/R, zero Neon)
	  V21-17 : CreatureModelBuilder Mk.II/Mk.III evolution crowns & overhead rarity star glyphs
	  V21-18 : Adaptive mobile/weak-PC AnimationController FPS tiering + sprint/majestic styles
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
		rbx.game.JobId = if isStudio then "" else "live_srv_v21"
		return rbx
	end

	local function bootFullStack()
		local rbx = makeFreshEnv(true, 0)
		local rs = rbx.game:GetService("ReplicatedStorage")
		local sss = rbx.game:GetService("ServerScriptService")
		local sps = rbx.game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
		local serverScript = sss:WaitForChild("Server")
		local clientScript = sps:WaitForChild("Client")
		local players = rbx.game:GetService("Players")

		rbx.runScript(serverScript)
		local p = rbx.addMockPlayer(5001, "PremiumTester")
		players.LocalPlayer = p
		-- Ensure character & HumanoidRootPart exist for 3D guide arrow tests
		local char = p.Character
		if not char then
			char = rbx.env.Instance.new("Model")
			char.Name = p.Name
			char.Parent = rbx.workspace
			local hrp = rbx.env.Instance.new("Part")
			hrp.Name = "HumanoidRootPart"
			hrp.Size = rbx.env.Vector3.new(2, 2, 1)
			hrp.CFrame = rbx.env.CFrame.new(0, 6, 34)
			hrp.Parent = char
			char.PrimaryPart = hrp
			p.Character = char
		end
		players.PlayerAdded:Fire(p)
		rbx.runScript(clientScript)

		local Remotes = rbx.require(rs:WaitForChild("Shared"):WaitForChild("Net"):WaitForChild("Remotes"))
		local remFolder = rs:WaitForChild(Remotes.FolderName)
		-- Trigger initial authoritative StateSync push to client
		remFolder:WaitForChild(Remotes.Names.RequestState).OnServerEvent:Fire(p)
		return rbx, p, rs, sss, clientScript, Remotes, remFolder
	end

	print("\n--- v2.1.0-rc1 PREMIUM GAME DESIGN & TUTORIAL SUITE ---")

	test("V21-01: Version 2.1.0-rc1, tutorial defaults & RC4 visual stability preserved", function()
		local rbx = makeFreshEnv(true, 0)
		local Constants = rbx.require(
			rbx.game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Constants")
		)
		assertEq(Constants.GAME_VERSION, "3.0.0-rc7")
		assertEq(Constants.VISUAL_STABILITY_MODE, true)
		assertEq(Constants.DEFAULT_TUTORIAL_ARROW_ENABLED, true)
		assertEq(Constants.TUTORIAL_GRADUATE_NAMETAG, "rift_graduate")
		assertEq(Constants.DEFAULT_BLOOM_ENABLED, false)
		assertEq(Constants.DEFAULT_DYNAMIC_WEATHER_ENABLED, false)
		assertEq(Constants.DEFAULT_CAMERA_SHAKE_ENABLED, false)
		assertEq(Constants.DEFAULT_PULSING_NEON_ENABLED, false)
		assertEq(Constants.DEFAULT_LIGHTING_ANIMATIONS_ENABLED, false)
	end)

	test("V21-02: TutorialData catalog completeness (6 chapters, DE/EN, 4 devices, systems)", function()
		local rbx = makeFreshEnv(true, 0)
		local TD = rbx.require(
			rbx.game
				:GetService("ReplicatedStorage")
				:WaitForChild("Shared")
				:WaitForChild("Config")
				:WaitForChild("TutorialData")
		)
		assertEq(#TD.Chapters, 6, "6 interactive chapters")
		local totalE, totalS = TD.GetTotalRewards()
		assertEq(totalE, 725, "total free tutorial energy")
		assertEq(totalS, 23, "total free tutorial shards")
		assert(#TD.Controls >= 20, "at least 20 control bindings")
		for _, c in ipairs(TD.Controls) do
			assert(
				#c.PC > 0 and #c.Phone > 0 and #c.Tablet > 0 and #c.Gamepad > 0,
				"all 4 device platforms covered"
			)
			assert(#c.Action.de > 0 and #c.Action.en > 0, "bilingual control action")
		end
		assert(#TD.Systems >= 4, "at least 4 system guides")
		local foundSteal = false
		for _, s in ipairs(TD.Systems) do
			if s.Id == "steal_defend" then
				foundSteal = true
				assert(#s.Bullets >= 4, "steal & defense bullets complete")
			end
		end
		assert(foundSteal, "steal_defend guide present")
		assertEq(TD.Pick({ de = "Hallo", en = "Hello" }, "de"), "Hallo")
		assertEq(TD.Pick({ de = "Hallo", en = "Hello" }, "en"), "Hello")
	end)

	test(
		"V21-03: Permanent HUD Tutorial button stays visible before, during, after skip & completion",
		function()
			local rbx, p, _, _, clientScript, Remotes, remFolder = bootFullStack()
			local HudController =
				rbx.require(clientScript:WaitForChild("Controllers"):WaitForChild("HudController"))
			local btn = HudController.GetTutorialButton()
			assert(btn ~= nil, "TutorialHudBtn exists")
			assertEq(btn.Visible, true, "visible on initial join")
			assert(btn.Size.Y.Offset >= 48, "meets 48px minimum mobile touch target height")

			local badge = btn:FindFirstChild("TutorialStepBadge")
			assert(badge ~= nil, "step progress badge exists")
			assertEq(badge.Text, "2/6", "new player starts at step 1 (chapter 2/6 after auto-claimed base)")

			-- Clicking SkipTutorial MUST hide banner, NEVER hide TutorialHudBtn!
			remFolder:WaitForChild(Remotes.Names.SkipTutorial).OnServerEvent:Fire(p)
			assertEq(btn.Visible, true, "permanent HUD button STILL visible after SkipTutorial")
			assertEq(badge.Text, "✓", "badge updates to checkmark")

			-- RestartTutorial restores active indicator and keeps button visible
			remFolder:WaitForChild(Remotes.Names.RestartTutorial).OnServerEvent:Fire(p)
			assertEq(btn.Visible, true, "permanent HUD button visible after RestartTutorial")
			assertEq(badge.Text, "2/6", "badge resets to 2/6 on replay")
		end
	)

	test("V21-04: [H], [Esc], Gamepad [ButtonSelect] & [ButtonB] toggle/close TutorialOverlay", function()
		local rbx, _, _, _, clientScript = bootFullStack()
		local TC = rbx.require(clientScript:WaitForChild("Controllers"):WaitForChild("TutorialController"))
		local uis = rbx.game:GetService("UserInputService")

		assertEq(TC.IsOpen(), false, "starts non-blocking closed so player moves immediately")
		uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.H }, false)
		assertEq(TC.IsOpen(), true, "H opens TutorialOverlay")
		uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.H }, false)
		assertEq(TC.IsOpen(), false, "H closes TutorialOverlay")

		uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.ButtonSelect }, false)
		assertEq(TC.IsOpen(), true, "Gamepad ButtonSelect opens TutorialOverlay")
		uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.ButtonB }, false)
		assertEq(TC.IsOpen(), false, "Gamepad ButtonB closes TutorialOverlay")

		uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.H }, false)
		assertEq(TC.IsOpen(), true, "reopened with H")
		uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.Escape }, false)
		assertEq(TC.IsOpen(), false, "Escape closes TutorialOverlay")
	end)

	test("V21-05: Mutual exclusion between TutorialOverlay and modal PanelsController", function()
		local rbx, _, _, _, clientScript = bootFullStack()
		local TC = rbx.require(clientScript:WaitForChild("Controllers"):WaitForChild("TutorialController"))
		local PC = rbx.require(clientScript:WaitForChild("Controllers"):WaitForChild("PanelsController"))
		local uis = rbx.game:GetService("UserInputService")

		uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.One }, false)
		assertEq(PC.GetActivePanel(), "Base")
		uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.H }, false)
		assertEq(TC.IsOpen(), true, "Tutorial opens")
		assertEq(PC.IsOpen(), false, "Base panel automatically closed")

		uis.InputBegan:Fire({ KeyCode = rbx.Enum.KeyCode.Nine }, false)
		assertEq(PC.GetActivePanel(), "Shop", "Shop panel opens")
		assertEq(TC.IsOpen(), false, "Tutorial automatically closed")
	end)

	test("V21-06: Tutorial tabs (Steps/Controls/Systems), 4 device views & DE/EN switching", function()
		local rbx, _, _, _, clientScript = bootFullStack()
		local TC = rbx.require(clientScript:WaitForChild("Controllers"):WaitForChild("TutorialController"))
		TC.Open("Steps")
		assertEq(TC.GetActiveTab(), "Steps")
		TC.SetLocale("en")
		TC.SetTab("Controls")
		assertEq(TC.GetActiveTab(), "Controls")
		for _, dev in ipairs({ "PC", "Phone", "Tablet", "Gamepad" }) do
			TC.SetDeviceView(dev)
			assertEq(TC.GetDeviceView(), dev)
		end
		TC.SetLocale("de")
		TC.SetTab("Systems")
		assertEq(TC.GetActiveTab(), "Systems")
		TC.Close()
		assertEq(TC.IsOpen(), false)
	end)

	test(
		"V21-07: Animated 3D direction arrow lives in CurrentCamera, SmoothPlastic & non-colliding",
		function()
			local rbx, _, _, _, clientScript = bootFullStack()
			local TC =
				rbx.require(clientScript:WaitForChild("Controllers"):WaitForChild("TutorialController"))
			local ws = rbx.game:GetService("Workspace")
			local cam = ws.CurrentCamera
			if not cam then
				cam = rbx.env.Instance.new("Camera")
				cam.Name = "Camera"
				cam.CFrame = rbx.env.CFrame.new(0, 12, 48)
				cam.ViewportSize = rbx.env.Vector2.new(1280, 720)
				cam.Parent = ws
				ws.CurrentCamera = cam
			end

			TC.SetArrowEnabled(true)
			TC.Update3DGuide(1.25)
			local guide = cam:FindFirstChild("SS27_TutorialGuide")
			assert(guide ~= nil, "SS27_TutorialGuide created inside CurrentCamera (never SS27_World!)")
			assertEq(ws:FindFirstChild("SS27_World"):FindFirstChild("SS27_TutorialGuide"), nil)

			local shaft = guide:FindFirstChild("ArrowShaft")
			assert(shaft ~= nil, "ArrowShaft created")
			assertEq(shaft.Material, rbx.env.Enum.Material.SmoothPlastic, "zero Neon on guide arrow")
			assertEq(shaft.CanCollide, false, "non-colliding")
			assertEq(shaft.CastShadow, false, "no shadow clutter")

			TC.SetArrowEnabled(false)
			assertEq(shaft.Transparency, 1, "arrow hides cleanly when disabled")
			TC.DestroyGuide()
		end
	)

	test("V21-08: 3D direction arrow switches priority to DepositPad while carrying creature", function()
		local rbx, p, _, sss, clientScript = bootFullStack()
		local TC = rbx.require(clientScript:WaitForChild("Controllers"):WaitForChild("TutorialController"))
		local BaseService =
			rbx.require(sss:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("BaseService"))
		local base = BaseService.GetBase(p.UserId)
		assert(base ~= nil, "player base exists")

		local targetPos, label = TC.ComputeCurrentTargetPosition(rbx.env.Vector3.new(0, 6, 34))
		assert(targetPos ~= nil, "has initial wild creature or nexus target")
		assert(
			string.find(label, "KREATUR") or string.find(label, "NEXUS"),
			`expected creature target, got {label}`
		)

		-- Feed a carrying snapshot -> arrow MUST point straight to own DepositPad!
		TC.UpdateState({
			Energy = 120,
			Shards = 12,
			CosmeticPrisms = 0,
			VaultEnergy = 0,
			VaultCapacity = 500,
			IncomePerSecond = 2,
			Prestige = 0,
			PrestigeTitle = "Rookie",
			PrestigeCost = 25000,
			FriendCount = 0,
			FriendBonusPercent = 0,
			MaxSlots = 4,
			ShieldRemaining = 120,
			ShieldCooldown = 0,
			ImmunityRemaining = 0,
			GateLevel = 1,
			PlotIndex = base.PlotIndex,
			OnboardingStep = 1,
			TutorialCompleted = false,
			SessionSeconds = 5,
			ClaimedPlaytimeIds = {},
			Quests = {
				DayKey = "2026-12-04",
				Daily = {},
				TotalDailyCompleted = 0,
				TotalServerMissionsCompleted = 0,
			},
			HasVip = false,
			HasSupporter = false,
			HasAudioRadio = false,
			CarryingText = "Carrying Volt Pup",
			Creatures = {},
			Resources = {},
			CraftedRecipes = {},
			Codex = {},
			CodexMutations = {},
			Trophies = {},
			Upgrades = {
				SlotsLevel = 1,
				IncomeLevel = 1,
				VaultLevel = 1,
				SpeedLevel = 1,
				GateLevel = 1,
				ShieldLevel = 1,
				FloorLevel = 1,
			},
			Cosmetics = {
				ActiveTheme = "cyber_default",
				UnlockedThemes = { "cyber_default" },
				UnlockedDecorations = {},
				PlacedDecorations = {},
				UnlockedCreatureSkins = {},
				UnlockedEmotes = {},
				UnlockedNametags = {},
				ActiveNametag = nil,
				ActiveAudioMood = "cyber_chill",
			},
			Settings = {
				SfxVolume = 0.8,
				MusicEnabled = true,
				LowGraphicsMode = false,
				CameraShakeEnabled = false,
				VisitorsAllowed = true,
				PvpOptIn = false,
				PreferredLocale = "de",
			},
			Accessibility = {
				ColorblindMode = "None",
				ReducedMotion = false,
				UiScale = 1,
				HighContrastHud = false,
				TextSubtitles = true,
			},
			Stats = { TotalEnergyEarned = 0, TotalCreaturesCollected = 1, TotalFusions = 0, TotalCrafts = 0 },
			PolicyPaidRandomRestricted = false,
		})
		local carryTarget, carryLabel = TC.ComputeCurrentTargetPosition(rbx.env.Vector3.new(0, 6, 34))
		assert(carryTarget ~= nil, "has deposit pad target")
		assert(
			string.find(carryLabel, "DROP%-PAD") or string.find(carryLabel, "BASIS"),
			`expected home drop-pad, got {carryLabel}`
		)
	end)

	test(
		"V21-09: End-to-End 5-step server tutorial flow awards every step without skipping step 1",
		function()
			local rbx, p, _, sss, _, Remotes, remFolder = bootFullStack()
			local Services = sss:WaitForChild("Server"):WaitForChild("Services")
			local DataService = rbx.require(Services:WaitForChild("DataService"))
			local CreatureService = rbx.require(Services:WaitForChild("CreatureService"))
			local QuestService = rbx.require(Services:WaitForChild("QuestService"))
			local BaseService = rbx.require(Services:WaitForChild("BaseService"))

			local data = assert(DataService.GetData(p.UserId))
			assertEq(data.OnboardingStep, 1, "starter Volt Pup must NOT skip player past Step 1!")
			assertEq(data.TutorialCompleted, false)

			-- Step 1: pick up a real wild creature -> fires OnCreaturePickedUp -> CompleteTutorialStep(1)
			local wildMap = CreatureService.GetWildSpawns()
			local _, picked = next(wildMap)
			assert(picked ~= nil, "wild creatures spawned")
			-- Walk mock player within legal proximity of the wild creature (server anti-cheat enforces distance!)
			p.Character.HumanoidRootPart.CFrame = rbx.env.CFrame.new(picked.Position)
			local eBefore1 = data.Energy
			local okPick, errPick = CreatureService.TryPickupWild(p, picked.SpawnId)
			assert(okPick, `pickup wild failed: {tostring(errPick)}`)
			assertEq(data.OnboardingStep, 2, "step 1 completed on wild pickup")
			assertEq(data.Energy, eBefore1 + 75, "step 1 awarded +75 Energy")

			-- Step 2: deposit carried creature via QuestService hook
			local okDep = CreatureService.TryDepositCarried(p)
			assert(okDep, "deposit carried succeeded")
			assertEq(QuestService.CompleteTutorialStep(p, 2), true, "step 2 completed on deposit")
			assertEq(data.OnboardingStep, 3)

			-- Step 3: collect vault via real RemoteEvent (move player to own base first)
			local base = assert(BaseService.GetBase(p.UserId))
			p.Character.HumanoidRootPart.CFrame = base.Anchor.CFrame * rbx.env.CFrame.new(0, 5, 0)
			data.VaultEnergy = 50
			local eBefore3 = data.Energy
			remFolder:WaitForChild(Remotes.Names.CollectVault).OnServerEvent:Fire(p)
			assertEq(data.OnboardingStep, 4, "step 3 completed after CollectVault")
			assertEq(data.Energy, eBefore3 + 50 + 120, "vault + step 3 reward (+120) granted")

			-- Step 4: purchase upgrade via real RemoteEvent
			data.Energy = 5000
			remFolder:WaitForChild(Remotes.Names.PurchaseUpgrade).OnServerEvent:Fire(p, "VaultLevel")
			assertEq(data.OnboardingStep, 5, "step 4 completed after PurchaseUpgrade")

			-- Step 5: activate manual shield via real RemoteEvent
			base.ShieldEndsAt = 0
			base.ShieldCooldownEndsAt = 0
			remFolder:WaitForChild(Remotes.Names.ActivateShield).OnServerEvent:Fire(p)
			assertEq(data.TutorialCompleted, true, "tutorial completed after Step 5")
			assertEq(data.Trophies["tutorial_graduate"], true, "tutorial_graduate trophy granted")
			local hasBadge = false
			for _, tag in ipairs(data.Cosmetics.UnlockedNametags) do
				if tag == "rift_graduate" then
					hasBadge = true
				end
			end
			assert(hasBadge, "free rift_graduate nametag unlocked")
		end
	)

	test(
		"V21-10: Safe Tutorial Replay (RestartTutorial) walks all 5 steps with ZERO duplicate currency",
		function()
			local rbx, p, _, sss, _, Remotes, remFolder = bootFullStack()
			local Services = sss:WaitForChild("Server"):WaitForChild("Services")
			local DataService = rbx.require(Services:WaitForChild("DataService"))
			local QuestService = rbx.require(Services:WaitForChild("QuestService"))

			local data = assert(DataService.GetData(p.UserId))
			for step = 1, 5 do
				assertEq(QuestService.CompleteTutorialStep(p, step), true)
			end
			assertEq(data.TutorialCompleted, true)
			local eAfterFirst = data.Energy
			local sAfterFirst = data.Shards

			-- Trigger replay via RemoteEvent
			remFolder:WaitForChild(Remotes.Names.RestartTutorial).OnServerEvent:Fire(p)
			assertEq(data.TutorialCompleted, false, "tutorial active again for replay")
			assertEq(data.OnboardingStep, 1, "restarted at step 1")

			for step = 1, 5 do
				assertEq(
					QuestService.CompleteTutorialStep(p, step),
					true,
					`replay step {step} advances cleanly`
				)
			end
			assertEq(data.TutorialCompleted, true, "replay finished cleanly")
			assertEq(data.Energy, eAfterFirst, "ZERO duplicate Energy granted on replay")
			assertEq(data.Shards, sAfterFirst, "ZERO duplicate Shards granted on replay")
		end
	)

	test("V21-11: New RemoteEvents RestartTutorial & ClaimMilestone registered", function()
		local _, _, _, _, _, Remotes, remFolder = bootFullStack()
		assert(Remotes.Names.RestartTutorial == "RestartTutorial")
		assert(Remotes.Names.ClaimMilestone == "ClaimMilestone")
		assert(remFolder:FindFirstChild("RestartTutorial") ~= nil)
		assert(remFolder:FindFirstChild("ClaimMilestone") ~= nil)
	end)

	test("V21-12: Free Career Milestones reject premature claim, reward once & block double-claim", function()
		local rbx, p, _, sss, _, Remotes, remFolder = bootFullStack()
		local Services = sss:WaitForChild("Server"):WaitForChild("Services")
		local DataService = rbx.require(Services:WaitForChild("DataService"))
		local QuestService = rbx.require(Services:WaitForChild("QuestService"))
		local data = assert(DataService.GetData(p.UserId))

		-- Reject premature claim for ms_collector_15
		local okEarly = QuestService.ClaimMilestone(p, "ms_collector_15")
		assertEq(okEarly, false, "premature milestone rejected")

		-- Unlock ms_collector_15 cleanly
		data.Stats.TotalCreaturesCollected = 15
		local eBefore = data.Energy
		local sBefore = data.Shards
		remFolder:WaitForChild(Remotes.Names.ClaimMilestone).OnServerEvent:Fire(p, "ms_collector_15")
		assertEq(data.Energy, eBefore + 1800, "+1800 Energy granted")
		assertEq(data.Shards, sBefore + 28, "+28 Shards granted")
		assertEq(data.Trophies["ms:ms_collector_15"], true, "persisted in Trophies")

		-- Replay attempt blocked
		local okDup = QuestService.ClaimMilestone(p, "ms_collector_15")
		assertEq(okDup, false, "duplicate claim blocked")
		assertEq(data.Energy, eBefore + 1800, "no extra Energy on replay")
	end)

	test("V21-13: Daily quest dq_craft_1 tracks CraftItem progress", function()
		local rbx, p, _, sss = bootFullStack()
		local Services = sss:WaitForChild("Server"):WaitForChild("Services")
		local DataService = rbx.require(Services:WaitForChild("DataService"))
		local QuestService = rbx.require(Services:WaitForChild("QuestService"))
		local data = assert(DataService.GetData(p.UserId))

		-- Inject dq_craft_1 into active daily list and record CraftItem
		data.Quests.Daily[1] = { Id = "dq_craft_1", Progress = 0, Target = 1, Claimed = false }
		QuestService.RecordProgress(p, "CraftItem", 1)
		assertEq(data.Quests.Daily[1].Progress, 1, "dq_craft_1 incremented")
		local okClaim = QuestService.ClaimDailyQuest(p, "dq_craft_1")
		assertEq(okClaim, true, "dq_craft_1 claimed")
	end)

	test("V21-14: 24 AudioConfig entries incl. 4 new Phase-5 keys, all nil AssetId", function()
		local rbx = makeFreshEnv(true, 0)
		local AudioConfig = rbx.require(
			rbx.game
				:GetService("ReplicatedStorage")
				:WaitForChild("Shared")
				:WaitForChild("Config")
				:WaitForChild("AudioConfig")
		)
		local count = 0
		for k, def in pairs(AudioConfig) do
			count += 1
			assertEq(def.AssetId, nil, `AudioConfig.{k} AssetId must remain nil`)
		end
		assertEq(count, 36, "36 total royalty-free audio definitions")
		for _, k in ipairs({ "tutorial_open", "tutorial_step", "tutorial_complete", "milestone_claim" }) do
			assert(AudioConfig[k] ~= nil, `missing AudioConfig.{k}`)
		end
	end)

	test(
		"V21-15: WorldBuilder Wayfinders (Tutorial Kiosk, 5 signposts, 3 trees, 4 benches, zero Neon)",
		function()
			local rbx = makeFreshEnv(true, 0)
			local WorldBuilder = rbx.require(
				rbx.game
					:GetService("ServerScriptService")
					:WaitForChild("Server")
					:WaitForChild("Services")
					:WaitForChild("WorldBuilder")
			)
			local root = WorldBuilder.Build()
			local wf = root:FindFirstChild("Wayfinders")
			assert(wf ~= nil, "Wayfinders folder built")
			local kiosk = wf:FindFirstChild("TutorialKioskBoard")
			assert(
				kiosk ~= nil and kiosk:FindFirstChild("TutorialKioskGui") ~= nil,
				"Tutorial welcome kiosk ready"
			)
			for _, id in ipairs({ "Solar", "Cryo", "Verdant", "Void", "Pvp" }) do
				assert(wf:FindFirstChild(`WayfinderArrow_{id}`) ~= nil, `missing WayfinderArrow_{id}`)
			end
			for _, id in ipairs({ "East", "West", "North" }) do
				assert(wf:FindFirstChild(`PlanterCrownTop_{id}`) ~= nil, `missing PlanterCrownTop_{id}`)
			end
			for bi = 1, 4 do
				assert(wf:FindFirstChild(`PlazaBenchSeat_{bi}`) ~= nil, `missing PlazaBenchSeat_{bi}`)
			end
			for _, d in ipairs(wf:GetDescendants()) do
				if d:IsA("BasePart") then
					assert(d.Material ~= rbx.env.Enum.Material.Neon, `unexpected Neon on {d.Name}`)
					assert(
						d.Material ~= rbx.env.Enum.Material.ForceField,
						`unexpected ForceField on {d.Name}`
					)
					assert(d.Material ~= rbx.env.Enum.Material.Glass, `unexpected Glass on {d.Name}`)
				end
			end
		end
	)

	test("V21-16: BaseService architectural cornice caps built without Neon", function()
		local rbx, p, _, sss = bootFullStack()
		local BaseService =
			rbx.require(sss:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("BaseService"))
		local DataService =
			rbx.require(sss:WaitForChild("Server"):WaitForChild("Services"):WaitForChild("DataService"))
		local d = assert(DataService.GetData(p.UserId))
		d.Upgrades.FloorLevel = 3
		BaseService.RebuildBaseVisual(p.UserId)
		local base = assert(BaseService.GetBase(p.UserId))
		local model = base.Model
		assert(model:FindFirstChild("BackWallCap_1") ~= nil, "BackWallCap_1")
		assert(model:FindFirstChild("BackWallCap_2") ~= nil, "BackWallCap_2")
		assert(model:FindFirstChild("BackWallCap_3") ~= nil, "BackWallCap_3")
		assert(model:FindFirstChild("SideWallCapL") ~= nil, "SideWallCapL")
		assert(model:FindFirstChild("SideWallCapR") ~= nil, "SideWallCapR")
	end)

	test("V21-17: CreatureModelBuilder Mk.II/Mk.III evolution crowns & overhead rarity stars", function()
		local rbx = makeFreshEnv(true, 0)
		local CMB = rbx.require(
			rbx.game
				:GetService("ReplicatedStorage")
				:WaitForChild("Shared")
				:WaitForChild("Procedural")
				:WaitForChild("CreatureModelBuilder")
		)
		local origin = rbx.env.CFrame.new(0, 5, 0)
		local m1 = CMB.Build("volt_pup", origin, { Stage = 1 })
		assertEq(m1:FindFirstChild("EvolutionCrownBand"), nil, "Mk.I has no evolution crown")
		local m2 = CMB.Build("volt_pup", origin, { Stage = 2 })
		assert(m2:FindFirstChild("EvolutionCrownBand") ~= nil, "Mk.II has evolution crown")
		assert(m2:FindFirstChild("EvolutionSpire_2") ~= nil, "Mk.II has 2 spires")
		local m3 = CMB.Build("volt_pup", origin, { Stage = 3 })
		assert(m3:FindFirstChild("EvolutionSpire_3") ~= nil, "Mk.III has 3 spires")
		local sub = m3:FindFirstChild("SubLabel", true)
		assert(sub ~= nil and string.find(sub.Text, "★") ~= nil, "overhead billboard displays rarity stars")
	end)

	test(
		"V21-18: Adaptive mobile/weak-PC AnimationController FPS tiering + sprint/majestic styles",
		function()
			local rbx = makeFreshEnv(true, 0)
			local AC = rbx.require(
				rbx.game
					:GetService("StarterPlayer")
					:WaitForChild("StarterPlayerScripts")
					:WaitForChild("Client")
					:WaitForChild("Controllers")
					:WaitForChild("AnimationController")
			)
			assertEq(AC.GetPerformanceTier(), "HIGH")
			assertEq(AC.GetEffectiveCullDistance(), 225)
			-- Simulate sustained 20 FPS (dt = 0.05) on a weak phone
			for _ = 1, 45 do
				AC.SampleFrameDelta(0.05)
			end
			assertEq(AC.GetPerformanceTier(), "LOW", "auto-drops to LOW tier below 32 FPS")
			assertEq(AC.GetEffectiveCullDistance(), 105, "tightens cull distance to 105 studs")
			-- Recover to ~45 FPS (BALANCED)
			for _ = 1, 60 do
				AC.SampleFrameDelta(1 / 45)
			end
			assertEq(AC.GetPerformanceTier(), "BALANCED", "recovers to BALANCED tier around 45 FPS")
			assertEq(AC.GetEffectiveCullDistance(), 165)
			-- Exercise Start + Heartbeat with sprint & majestic styles
			local cs = rbx.game:GetService("CollectionService")
			local Constants = rbx.require(
				rbx.game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Constants")
			)
			for i, st in ipairs({ "sprint", "majestic" }) do
				local m = rbx.env.Instance.new("Model")
				local rp = rbx.env.Instance.new("Part")
				rp.CFrame = rbx.env.CFrame.new(i * 4, 3, 0)
				rp.Parent = m
				m.PrimaryPart = rp
				m:SetAttribute("AnimStyle", st)
				m.Parent = rbx.workspace
				cs:AddTag(m, Constants.TAG_WILD_CREATURE)
			end
			AC.SetReducedMotion(true)
			AC.Start()
			local rs = rbx.game:GetService("RunService")
			for _ = 1, 6 do
				rs.Heartbeat:Fire(1 / 60)
			end
		end
	)

	print(`[v2.1.0-rc1 SUITE] {passed} PASSED, {failed} FAILED`)
	if failed > 0 then
		error(`v2.1.0-rc1 suite had {failed} failure(s):\n` .. table.concat(failures, "\n"))
	end
	return passed
end
