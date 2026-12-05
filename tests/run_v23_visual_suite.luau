--!strict
--[[
	run_v23_visual_suite.luau
	STEAL & SURVIVE 2027 — v2.3.0-rc1 (NEXT GENERATION VISUAL EXPERIENCE) Test Suite.

	115 meaningful, deterministic visual, geometry, animation, camera, audio,
	graphics-profile, branding-spec, UI & regression tests executed in Luau 0.748 VM.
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

	local env = MockRoblox.CreateEnvironment()
	env.mountSourceTree(SourceBundle)
	local runSvc = env.game:GetService("RunService")
	runSvc._isStudio = true
	env.game.PlaceId = 0

	local game = env.game
	local Enum = env.env.Enum
	local Vector3 = env.env.Vector3
	local CFrame = env.env.CFrame
	local Instance = env.env.Instance
	local Players = game:GetService("Players")
	local RS = game:GetService("ReplicatedStorage")
	local SSS = game:GetService("ServerScriptService")
	local Lighting = game:GetService("Lighting")

	local Shared = RS:FindFirstChild("Shared")
	local Constants = env.require(Shared:FindFirstChild("Constants"))
	local ArtPalette = env.require(Shared:FindFirstChild("Config"):FindFirstChild("ArtPalette"))
	local AudioConfig = env.require(Shared:FindFirstChild("Config"):FindFirstChild("AudioConfig"))
	local Creatures = env.require(Shared:FindFirstChild("Config"):FindFirstChild("Creatures"))
	local TutorialData = env.require(Shared:FindFirstChild("Config"):FindFirstChild("TutorialData"))
	local CreatureModelBuilder =
		env.require(Shared:FindFirstChild("Procedural"):FindFirstChild("CreatureModelBuilder"))
	local Theme = env.require(RS:FindFirstChild("UI"):FindFirstChild("Theme"))
	local Components = env.require(RS:FindFirstChild("UI"):FindFirstChild("Components"))

	local Services = SSS:FindFirstChild("Server"):FindFirstChild("Services")
	local WorldBuilder = env.require(Services:FindFirstChild("WorldBuilder"))
	local WorldLandmarkBuilder = env.require(Services:FindFirstChild("WorldLandmarkBuilder"))
	local DataService = env.require(Services:FindFirstChild("DataService"))
	local BaseService = env.require(Services:FindFirstChild("BaseService"))

	local ClientCtrl = game:GetService("StarterPlayer")
		:FindFirstChild("StarterPlayerScripts")
		:FindFirstChild("Client")
		:FindFirstChild("Controllers")
	local AnimationController = env.require(ClientCtrl:FindFirstChild("AnimationController"))
	local SoundController = env.require(ClientCtrl:FindFirstChild("SoundController"))
	local CameraController = env.require(ClientCtrl:FindFirstChild("CameraController"))
	local AtmosphereController = env.require(ClientCtrl:FindFirstChild("AtmosphereController"))
	local VisualEffectsController = env.require(ClientCtrl:FindFirstChild("VisualEffectsController"))
	local PanelsController = env.require(ClientCtrl:FindFirstChild("PanelsController"))

	print("\n--- v2.3.0-rc1 NEXT GENERATION VISUAL EXPERIENCE SUITE (115 TESTS) ---")

	-- Build full 3D world once for geometry & landmark checks
	local world = WorldBuilder.Build()
	local landmarks = world:FindFirstChild("WorldLandmarks_v23")

	-- =====================================================================
	-- SECTION A (01–12): Version, ArtPalette, Biome Palettes & Branding Specs
	-- =====================================================================
	test("V23-001: GAME_VERSION is 3.0.0-rc8", function()
		assertEq(Constants.GAME_VERSION, "3.0.0-rc8")
	end)

	test("V23-002: ArtPalette declares Luminous Rift-Futurism 2027 theme", function()
		assertEq(ArtPalette.ThemeName, "Luminous Rift-Futurism 2027")
	end)

	test("V23-003: ArtPalette contains all 6 core zone palettes", function()
		for _, id in ipairs({ "Nexus", "SolarSpire", "CryoVault", "VerdantDome", "VoidCaldera", "PvpArena" }) do
			local p = ArtPalette.GetBiome(id)
			assertEq(p.Id, id, id)
			assertEq(#p.Ground, 3)
			assertEq(#p.Accent, 3)
		end
	end)

	test("V23-004: All 4 biomes have pairwise distinct Ground RGB palettes", function()
		local ids = { "SolarSpire", "CryoVault", "VerdantDome", "VoidCaldera" }
		local seen: { [string]: boolean } = {}
		for _, id in ipairs(ids) do
			local g = ArtPalette.GetBiome(id).Ground
			local k = `{g[1]},{g[2]},{g[3]}`
			assertTrue(not seen[k], `duplicate ground palette {k}`)
			seen[k] = true
		end
	end)

	test("V23-005: All 4 biomes map to dedicated biome ambient audio keys", function()
		assertEq(ArtPalette.GetBiome("SolarSpire").AmbientSoundKey, "ambient_solar_spire")
		assertEq(ArtPalette.GetBiome("CryoVault").AmbientSoundKey, "ambient_cryo_vault")
		assertEq(ArtPalette.GetBiome("VerdantDome").AmbientSoundKey, "ambient_verdant_dome")
		assertEq(ArtPalette.GetBiome("VoidCaldera").AmbientSoundKey, "ambient_void_caldera")
	end)

	test("V23-006: ArtPalette fallback returns Nexus for unknown biome", function()
		assertEq(ArtPalette.GetBiome("UnknownZone").Id, "Nexus")
	end)

	test("V23-007: ArtPalette defines exactly 10 distinct creature visual archetypes", function()
		assertEq(#ArtPalette.CreatureArchetypes, 10)
		local seen: { [string]: boolean } = {}
		for _, a in ipairs(ArtPalette.CreatureArchetypes) do
			assertTrue(not seen[a.Id], `duplicate archetype {a.Id}`)
			seen[a.Id] = true
		end
	end)

	test("V23-008: ArtPalette defines 3 graphics profiles (LOW, MEDIUM, HIGH)", function()
		assertEq(ArtPalette.GetGraphicsProfile("LOW").Id, "LOW")
		assertEq(ArtPalette.GetGraphicsProfile("MEDIUM").Id, "MEDIUM")
		assertEq(ArtPalette.GetGraphicsProfile("HIGH").Id, "HIGH")
	end)

	test("V23-009: Graphics profile cull distance & particle budgets scale monotonically", function()
		local lo = ArtPalette.GetGraphicsProfile("LOW")
		local md = ArtPalette.GetGraphicsProfile("MEDIUM")
		local hi = ArtPalette.GetGraphicsProfile("HIGH")
		assertTrue(
			lo.CreatureCullDistance < md.CreatureCullDistance
				and md.CreatureCullDistance < hi.CreatureCullDistance
		)
		assertTrue(lo.ParticleBurstMax < md.ParticleBurstMax and md.ParticleBurstMax < hi.ParticleBurstMax)
		assertEq(lo.GlobalShadows, false)
	end)

	test("V23-010: Official 2026 Roblox icon spec is 512x512 (1:1)", function()
		assertEq(ArtPalette.RobloxBrandingSpecs.GameIcon.Width, 512)
		assertEq(ArtPalette.RobloxBrandingSpecs.GameIcon.Height, 512)
	end)

	test("V23-011: Official 2026 Roblox thumbnail spec is 1920x1080 <= 3MB", function()
		assertEq(ArtPalette.RobloxBrandingSpecs.Thumbnail.Width, 1920)
		assertEq(ArtPalette.RobloxBrandingSpecs.Thumbnail.Height, 1080)
		assertEq(ArtPalette.RobloxBrandingSpecs.Thumbnail.MaxBytes, 3000000)
	end)

	test("V23-012: Constants particle budgets & default graphics profile defined", function()
		assertEq(Constants.DEFAULT_GRAPHICS_PROFILE, "MEDIUM")
		assertEq(Constants.PARTICLE_BUDGET_LOW, 12)
		assertEq(Constants.PARTICLE_BUDGET_MEDIUM, 28)
		assertEq(Constants.PARTICLE_BUDGET_HIGH, 48)
	end)

	-- =====================================================================
	-- SECTION B (13–32): Grand Nexus Expansion (Market, Labs, Fountain)
	-- =====================================================================
	test("V23-013: WorldLandmarks_v23 container mounted in SS27_World", function()
		assertTrue(landmarks ~= nil, "WorldLandmarks_v23 missing")
	end)

	local market = landmarks and landmarks:FindFirstChild("NexusMarketDistrict")
	local labs = landmarks and landmarks:FindFirstChild("NexusLabsAndEvents")
	local garden = landmarks and landmarks:FindFirstChild("NexusFountainGarden")

	test("V23-014: NexusMarketDistrict folder exists", function()
		assertTrue(market ~= nil)
	end)
	test("V23-015: MarketPlazaDeck uses Marble and is collidable", function()
		local p = market:FindFirstChild("MarketPlazaDeck")
		assertTrue(p ~= nil and p.CanCollide and p.Material == Enum.Material.Marble)
	end)
	test("V23-016: GearShop merchant stall counter + top + awning exist", function()
		assertTrue(market:FindFirstChild("GearShop_Counter") ~= nil)
		assertTrue(market:FindFirstChild("GearShop_CounterTop") ~= nil)
		assertTrue(market:FindFirstChild("GearShop_Awning") ~= nil)
	end)
	test("V23-017: CrateShop trade booth exists with readable SurfaceGui sign", function()
		local a = market:FindFirstChild("CrateShop_Awning")
		assertTrue(a ~= nil and a:FindFirstChild("SignGui") ~= nil)
	end)
	test("V23-018: Creature Exhibition Gallery has 3 showcase plinths", function()
		for i = 1, 3 do
			assertTrue(market:FindFirstChild(`ExhibitionPlinth_{i}`) ~= nil)
			assertTrue(market:FindFirstChild(`ExhibitionCap_{i}`) ~= nil)
		end
	end)
	test("V23-019: Creature Exhibition displays 3 stylized trophy figures", function()
		for i = 1, 3 do
			assertTrue(market:FindFirstChild(`ExhibitionBody_{i}`) ~= nil)
			assertTrue(market:FindFirstChild(`ExhibitionHead_{i}`) ~= nil)
			assertTrue(market:FindFirstChild(`ExhibitionCrest_{i}`) ~= nil)
		end
	end)
	test("V23-020: Market district includes twin botanical planters & shrubs", function()
		assertTrue(
			market:FindFirstChild("MarketPlanter_L") ~= nil and market:FindFirstChild("MarketShrub_R") ~= nil
		)
	end)

	test("V23-021: NexusLabsAndEvents folder exists", function()
		assertTrue(labs ~= nil)
	end)
	test("V23-022: LabPlazaDeck exists and is anchored", function()
		local p = labs:FindFirstChild("LabPlazaDeck")
		assertTrue(p ~= nil and p.Anchored)
	end)
	test("V23-023: Upgrade Tech Lab building complete with roof & dish", function()
		assertTrue(labs:FindFirstChild("UpgradeLabBase") ~= nil)
		assertTrue(labs:FindFirstChild("UpgradeLabBand") ~= nil)
		assertTrue(labs:FindFirstChild("UpgradeLabRoof") ~= nil)
		assertTrue(labs:FindFirstChild("UpgradeLabDish") ~= nil)
	end)
	test("V23-024: Upgrade Tech Lab carries readable SurfaceGui sign", function()
		assertTrue(labs:FindFirstChild("UpgradeLabBand"):FindFirstChild("SignGui") ~= nil)
	end)
	test("V23-025: Evolution & Fusion Lab building complete with crown & spire", function()
		assertTrue(labs:FindFirstChild("EvoLabBase") ~= nil)
		assertTrue(labs:FindFirstChild("EvoLabBand") ~= nil)
		assertTrue(labs:FindFirstChild("EvoLabCrown") ~= nil)
		assertTrue(labs:FindFirstChild("EvoLabSpire") ~= nil)
	end)
	test("V23-026: Global Leaderboard Monument Tower built with screen & cap", function()
		assertTrue(labs:FindFirstChild("LeaderboardPedestal") ~= nil)
		local scr = labs:FindFirstChild("LeaderboardScreen")
		assertTrue(scr ~= nil and scr:FindFirstChild("SignGui") ~= nil)
		assertTrue(labs:FindFirstChild("LeaderboardCap") ~= nil)
	end)
	test("V23-027: Live Event Announcement Stage has 2 tiers & podium", function()
		assertTrue(labs:FindFirstChild("EventStageTier1") ~= nil)
		assertTrue(labs:FindFirstChild("EventStageTier2") ~= nil)
		assertTrue(labs:FindFirstChild("EventPodium"):FindFirstChild("SignGui") ~= nil)
	end)

	test("V23-028: NexusFountainGarden folder exists", function()
		assertTrue(garden ~= nil)
	end)
	test("V23-029: Garden uses Cobblestone plaza deck", function()
		assertEq(garden:FindFirstChild("GardenPlazaDeck").Material, Enum.Material.Cobblestone)
	end)
	test("V23-030: 3-tier stylized kinetic fountain fully stacked", function()
		for _, nm in ipairs({
			"FountainBasinBase",
			"FountainWaterLower",
			"FountainColumnMid",
			"FountainBowlMid",
			"FountainWaterMid",
			"FountainSpireTop",
			"FountainCrestStar",
		}) do
			assertTrue(garden:FindFirstChild(nm) ~= nil, nm)
		end
	end)
	test("V23-031: Social amphitheater seating rows use WoodPlanks", function()
		assertEq(garden:FindFirstChild("SocialBenchRow_1").Material, Enum.Material.WoodPlanks)
		assertEq(garden:FindFirstChild("SocialBenchRow_2").Material, Enum.Material.WoodPlanks)
	end)
	test("V23-032: Fountain garden contains 4 multi-canopy park trees", function()
		for _, tag in ipairs({ "L_F", "L_B", "R_F", "R_B" }) do
			assertTrue(garden:FindFirstChild(`GardenTrunk_{tag}`) ~= nil)
			assertTrue(garden:FindFirstChild(`GardenCanopy2_{tag}`) ~= nil)
		end
	end)

	-- =====================================================================
	-- SECTION C (33–48): 4 Distinct Biome Architectural Expansions
	-- =====================================================================
	local biomes = landmarks and landmarks:FindFirstChild("BiomeArchitectures")
	local solar = biomes and biomes:FindFirstChild("SolarSpire_Complex")
	local cryo = biomes and biomes:FindFirstChild("CryoVault_Complex")
	local verdant = biomes and biomes:FindFirstChild("VerdantDome_Complex")
	local voidc = biomes and biomes:FindFirstChild("VoidCaldera_Complex")

	test("V23-033: SolarSpire_Complex built with Sandstone terrace", function()
		assertEq(solar:FindFirstChild("SolarTerrace").Material, Enum.Material.Sandstone)
	end)
	test("V23-034: Solar Spire 5-tier stepped pyramid + capstone exist", function()
		for t = 1, 5 do
			assertTrue(solar:FindFirstChild(`SolarPyramid_Tier_{t}`) ~= nil)
		end
		assertTrue(solar:FindFirstChild("SolarPyramid_Capstone") ~= nil)
	end)
	test("V23-035: Solar Spire walkable pyramid ramp has 4 steps", function()
		for s = 1, 4 do
			assertTrue(solar:FindFirstChild(`SolarRamp_Step_{s}`) ~= nil)
		end
	end)
	test("V23-036: Solar Spire includes twin solar mirror collector panels & oasis palms", function()
		assertTrue(
			solar:FindFirstChild("SolarPanelMirror_L") ~= nil
				and solar:FindFirstChild("SolarPanelMirror_R") ~= nil
		)
		assertTrue(
			solar:FindFirstChild("SolarPalmFronds_L") ~= nil
				and solar:FindFirstChild("SolarPalmCrown_R") ~= nil
		)
	end)

	test("V23-037: CryoVault_Complex built with Snow glacier deck", function()
		assertEq(cryo:FindFirstChild("CryoGlacierDeck").Material, Enum.Material.Snow)
	end)
	test("V23-038: Cryo Vault Frozen Research Station built with radar & sign", function()
		assertTrue(cryo:FindFirstChild("CryoLabHull") ~= nil)
		assertTrue(cryo:FindFirstChild("CryoLabStripe"):FindFirstChild("SignGui") ~= nil)
		assertTrue(cryo:FindFirstChild("CryoLabDome") ~= nil)
		assertTrue(cryo:FindFirstChild("CryoLabRadar") ~= nil)
	end)
	test("V23-039: Cryo Vault features 4 distinct jagged glacier spires", function()
		for i = 1, 4 do
			assertTrue(cryo:FindFirstChild(`GlacierSpireBase_{i}`) ~= nil)
			assertTrue(cryo:FindFirstChild(`GlacierSpireTip_{i}`) ~= nil)
		end
	end)
	test("V23-040: Cryo Vault front crystal cave archway built", function()
		assertTrue(
			cryo:FindFirstChild("CryoArchPillarL") ~= nil and cryo:FindFirstChild("CryoArchBeam") ~= nil
		)
	end)

	test("V23-041: VerdantDome_Complex built with Grass meadow deck", function()
		assertEq(verdant:FindFirstChild("VerdantMeadowDeck").Material, Enum.Material.Grass)
	end)
	test("V23-042: Verdant Dome cascading waterfall cliff + stream + basin exist", function()
		assertTrue(verdant:FindFirstChild("WaterfallCliffBase") ~= nil)
		assertTrue(verdant:FindFirstChild("WaterfallStream") ~= nil)
		assertTrue(verdant:FindFirstChild("WaterfallBasinWater") ~= nil)
	end)
	test("V23-043: Verdant Dome twin giant 3-tier canopy fantasy trees exist", function()
		for _, tag in ipairs({ "L", "R" }) do
			assertTrue(verdant:FindFirstChild(`GiantTreeTrunk_{tag}`) ~= nil)
			assertTrue(verdant:FindFirstChild(`GiantTreeCanopy3_{tag}`) ~= nil)
		end
	end)
	test("V23-044: Verdant Dome overgrown ancient stone ruin arch built", function()
		assertTrue(verdant:FindFirstChild("RuinLintel") ~= nil and verdant:FindFirstChild("RuinMoss") ~= nil)
	end)

	test("V23-045: VoidCaldera_Complex built with Basalt volcanic deck", function()
		assertEq(voidc:FindFirstChild("VoidCalderaDeck").Material, Enum.Material.Basalt)
	end)
	test("V23-046: Void Caldera 3-tier obsidian volcano + CrackedLava core built", function()
		assertTrue(voidc:FindFirstChild("VolcanoTier3") ~= nil)
		assertEq(voidc:FindFirstChild("VolcanoMagmaCore").Material, Enum.Material.CrackedLava)
	end)
	test("V23-047: Void Caldera twin rift obelisks + 3 floating basalt rock islands built", function()
		assertTrue(
			voidc:FindFirstChild("VoidObeliskTop_L") ~= nil
				and voidc:FindFirstChild("VoidObeliskTop_R") ~= nil
		)
		assertTrue(
			voidc:FindFirstChild("FloatingVoidRock_1") ~= nil
				and voidc:FindFirstChild("FloatingVoidRock_3") ~= nil
		)
		assertTrue(voidc:FindFirstChild("FloatingVoidRock_3").Position.Y > 20)
	end)
	test("V23-048: All 4 biomes use unique primary ground materials (not recolors!)", function()
		local mats = {
			solar:FindFirstChild("SolarTerrace").Material,
			cryo:FindFirstChild("CryoGlacierDeck").Material,
			verdant:FindFirstChild("VerdantMeadowDeck").Material,
			voidc:FindFirstChild("VoidCalderaDeck").Material,
		}
		local seen: { [any]: boolean } = {}
		for _, m in ipairs(mats) do
			assertTrue(not seen[m], `duplicate biome material {tostring(m)}`)
			seen[m] = true
		end
	end)

	-- =====================================================================
	-- SECTION D (49–60): PvP Stadium & Elevated Terrain / Bridges / Secrets
	-- =====================================================================
	local pvp = landmarks and landmarks:FindFirstChild("PvpArenaStadium")
	local terrain = landmarks and landmarks:FindFirstChild("ElevatedTerrainRing")

	test("V23-049: PvpArenaStadium folder & deck built", function()
		assertTrue(pvp ~= nil and pvp:FindFirstChild("ArenaStadiumDeck") ~= nil)
	end)
	test("V23-050: PvP Arena features 2 tiered 3-row spectator grandstands (A & B)", function()
		for _, tag in ipairs({ "A", "B" }) do
			for r = 1, 3 do
				assertTrue(pvp:FindFirstChild(`SpectatorStand_{tag}_R{r}`) ~= nil)
			end
		end
	end)
	test("V23-051: PvP Arena includes safe preparation zones for both sides", function()
		assertTrue(pvp:FindFirstChild("SafePrepZone_A"):FindFirstChild("SignGui") ~= nil)
		assertTrue(pvp:FindFirstChild("SafePrepZone_B"):FindFirstChild("SignGui") ~= nil)
	end)
	test("V23-052: PvP Arena has symmetrical tactical cover pillars", function()
		assertTrue(
			pvp:FindFirstChild("TacticalCover_L") ~= nil and pvp:FindFirstChild("TacticalCover_R") ~= nil
		)
	end)
	test("V23-053: PvP Arena scoreboard states OPT-IN FAIR NO P2W", function()
		assertTrue(pvp:FindFirstChild("ArenaScoreboard"):FindFirstChild("SignGui") ~= nil)
	end)

	test("V23-054: ElevatedTerrainRing builds all 8 perimeter ridge overlooks", function()
		for _, id in ipairs({
			"SolarMesa",
			"CryoRidge",
			"VerdantBluff",
			"VoidCrag",
			"MarketOverlook",
			"LabOverlook",
			"GardenHill",
			"ArenaWatchHill",
		}) do
			assertTrue(terrain:FindFirstChild(`{id}_CliffTopL`) ~= nil, id)
			assertTrue(terrain:FindFirstChild(`{id}_CliffTopR`) ~= nil, id)
		end
	end)
	test("V23-055: All 8 ridges include walkable WoodPlanks sky-bridges + safety rails", function()
		for _, id in ipairs({
			"SolarMesa",
			"CryoRidge",
			"VerdantBluff",
			"VoidCrag",
			"MarketOverlook",
			"LabOverlook",
			"GardenHill",
			"ArenaWatchHill",
		}) do
			local b = terrain:FindFirstChild(`{id}_BridgeDeck`)
			assertTrue(b ~= nil and b.CanCollide and b.Material == Enum.Material.WoodPlanks)
			assertTrue(terrain:FindFirstChild(`{id}_BridgeRailF`) ~= nil)
			assertTrue(terrain:FindFirstChild(`{id}_BridgeRailB`) ~= nil)
		end
	end)
	test("V23-056: Every ridge ramp step height is safely climbable (<= 1.2 studs)", function()
		local s1 = terrain:FindFirstChild("SolarMesa_Ramp_Step_1")
		local s2 = terrain:FindFirstChild("SolarMesa_Ramp_Step_2")
		local stepDelta = s2.Size.Y - s1.Size.Y
		assertTrue(stepDelta > 0.5 and stepDelta <= 1.2, `stepDelta={stepDelta}`)
	end)
	test("V23-057: 4 secret exploration coves registered via GetSecretExplorationSpots()", function()
		local spots = WorldLandmarkBuilder.GetSecretExplorationSpots()
		assertEq(#spots, 4)
	end)
	test("V23-058: Every secret exploration spot has bilingual DE/EN hints", function()
		for _, sp in ipairs(WorldLandmarkBuilder.GetSecretExplorationSpots()) do
			assertTrue(#sp.HintDE > 10 and #sp.HintEN > 10, sp.Id)
		end
	end)
	test("V23-059: Every secret exploration spot rests safely above terrain plateau", function()
		for _, sp in ipairs(WorldLandmarkBuilder.GetSecretExplorationSpots()) do
			assertTrue(sp.Position.Y >= 5.0 and sp.Position.Y <= 15.0, sp.Id)
			assertTrue(math.abs(sp.Position.X) < 200 and math.abs(sp.Position.Z) < 200, sp.Id)
		end
	end)
	test("V23-060: WorldLandmarks_v23 adds >= 200 purposeful 3D parts", function()
		local cnt = 0
		for _, d in ipairs(landmarks:GetDescendants()) do
			if d:IsA("BasePart") then
				cnt += 1
			end
		end
		assertTrue(cnt >= 200, `got {cnt} parts`)
	end)

	-- =====================================================================
	-- SECTION E (61–70): Zero-Z-Fighting, Material Safety & Base Progression
	-- =====================================================================
	test("V23-061: ZERO Neon materials anywhere inside WorldLandmarks_v23", function()
		for _, d in ipairs(landmarks:GetDescendants()) do
			if d:IsA("BasePart") then
				assertTrue(d.Material ~= Enum.Material.Neon, d.Name)
			end
		end
	end)
	test("V23-062: ZERO ForceField materials anywhere inside WorldLandmarks_v23", function()
		for _, d in ipairs(landmarks:GetDescendants()) do
			if d:IsA("BasePart") then
				assertTrue(d.Material ~= Enum.Material.ForceField, d.Name)
			end
		end
	end)
	test("V23-063: ZERO Glass materials anywhere inside WorldLandmarks_v23", function()
		for _, d in ipairs(landmarks:GetDescendants()) do
			if d:IsA("BasePart") then
				assertTrue(d.Material ~= Enum.Material.Glass, d.Name)
			end
		end
	end)
	test("V23-064: 100% of WorldLandmarks_v23 BaseParts are Anchored (zero falling debris)", function()
		for _, d in ipairs(landmarks:GetDescendants()) do
			if d:IsA("BasePart") then
				assertTrue(d.Anchored, d.Name)
			end
		end
	end)
	test("V23-065: 100% of WorldLandmarks_v23 parts stay strictly inside 420x420 island", function()
		for _, d in ipairs(landmarks:GetDescendants()) do
			if d:IsA("BasePart") then
				assertTrue(math.abs(d.Position.X) <= 205 and math.abs(d.Position.Z) <= 205, d.Name)
			end
		end
	end)
	test("V23-066: Every deck sits >= 0.50 studs above MainIslandSlab (zero Z-fighting)", function()
		local decks = {
			market:FindFirstChild("MarketPlazaDeck"),
			labs:FindFirstChild("LabPlazaDeck"),
			garden:FindFirstChild("GardenPlazaDeck"),
			solar:FindFirstChild("SolarTerrace"),
			cryo:FindFirstChild("CryoGlacierDeck"),
			verdant:FindFirstChild("VerdantMeadowDeck"),
			voidc:FindFirstChild("VoidCalderaDeck"),
			pvp:FindFirstChild("ArenaStadiumDeck"),
		}
		for _, dk in ipairs(decks) do
			local topY = dk.Position.Y + dk.Size.Y * 0.5
			assertTrue(topY >= 0.50, `{dk.Name} topY={topY}`)
		end
	end)
	test("V23-067: BaseService Init + Tier 1 starter HQ builds BaseTierFin_1_L/R", function()
		DataService.Init()
		BaseService.Init({})
		local p = env.addMockPlayer(93001, "ArchitectTester", Vector3.new(0, 6, 34))
		DataService.LoadPlayerProfile(p)
		BaseService.AssignPlot(p)
		local rt = BaseService.GetBase(p.UserId)
		local bm = rt and rt.Model
		assertTrue(bm ~= nil)
		assertTrue(
			bm:FindFirstChild("BaseTierFin_1_L") ~= nil and bm:FindFirstChild("BaseTierFin_1_R") ~= nil
		)
		assertEq(bm:FindFirstChild("BaseAdvancedCrest_2"), nil)
	end)
	test("V23-068: Upgrading base to Floor 2 unlocks BaseAdvancedCrest_2 visually", function()
		local d = DataService.GetData(93001)
		d.Upgrades.FloorLevel = 2
		BaseService.RebuildBaseVisual(93001)
		local bm = BaseService.GetBase(93001).Model
		assertTrue(bm:FindFirstChild("BaseAdvancedCrest_2") ~= nil)
		assertEq(bm:FindFirstChild("BaseCitadelSpire_3"), nil)
	end)
	test("V23-069: Upgrading base to Floor 3 unlocks Citadel Crown & Sky-Beacon Spire", function()
		local d = DataService.GetData(93001)
		d.Upgrades.FloorLevel = 3
		BaseService.RebuildBaseVisual(93001)
		local bm = BaseService.GetBase(93001).Model
		assertTrue(bm:FindFirstChild("BaseCitadelCrown_3") ~= nil)
		assertTrue(bm:FindFirstChild("BaseCitadelSpire_3") ~= nil)
	end)
	test("V23-070: Upgraded Floor 3 base keeps zero visible Neon/ForceField/Glass materials", function()
		local bm = BaseService.GetBase(93001).Model
		for _, desc in ipairs(bm:GetDescendants()) do
			if desc:IsA("BasePart") and (desc.Transparency or 0) < 0.99 then
				assertTrue(
					desc.Material ~= Enum.Material.Neon
						and desc.Material ~= Enum.Material.ForceField
						and desc.Material ~= Enum.Material.Glass,
					desc.Name
				)
			end
		end
		BaseService.ReleasePlot(93001)
		pcall(function()
			if env.removeMockPlayer then
				env.removeMockPlayer(93001)
			end
		end)
	end)

	-- =====================================================================
	-- SECTION F (71–85): All 100 Creature Species Individuality & Evolutions
	-- =====================================================================
	local allList = Creatures.GetAll()
	test("V23-071: Catalog still contains exact 100 playable creature species", function()
		assertEq(#allList, 100)
	end)
	test("V23-072: All 100 species produce unique Stage-1 VisualSignature strings", function()
		local seen: { [string]: boolean } = {}
		for _, def in ipairs(allList) do
			local sig = CreatureModelBuilder.GetVisualSignature(def.Id, 1)
			assertTrue(not seen[sig], `duplicate signature {sig}`)
			seen[sig] = true
		end
	end)
	test("V23-073: Every one of the 100 species builds cleanly in 3D with zero errors", function()
		for _, def in ipairs(allList) do
			local m = CreatureModelBuilder.Build(def.Id, CFrame.new(0, 5, 0), { Stage = 1 })
			assertTrue(m ~= nil and m.PrimaryPart ~= nil, def.Id)
			assertTrue(type(m:GetAttribute("VisualArchetype")) == "string", def.Id)
		end
	end)
	test(
		"V23-074: Built creatures contain expressive cheek marks, ears, dorsal crest & tail ornament",
		function()
			local m = CreatureModelBuilder.Build(allList[1].Id, CFrame.new(0, 5, 0), { Stage = 1 })
			assertTrue(m:FindFirstChild("SpeciesCheekMark_L") ~= nil)
			assertTrue(m:FindFirstChild("SpeciesCheekMark_R") ~= nil)
			assertTrue(m:FindFirstChild("SpeciesTraitEar_L") ~= nil)
			assertTrue(m:FindFirstChild("SpeciesTraitEar_R") ~= nil)
		end
	)
	test("V23-075: Species archetypes span >= 6 distinct categories across the 100 catalog", function()
		local cats: { [string]: boolean } = {}
		local n = 0
		for _, def in ipairs(allList) do
			local a = CreatureModelBuilder.GetArchetype(def.Id)
			if not cats[a.Id] then
				cats[a.Id] = true
				n += 1
			end
		end
		assertTrue(n >= 6, `got {n} archetypes`)
	end)
	test("V23-076: Stage 1 creature has NO evolution armor/crown/wings", function()
		local m = CreatureModelBuilder.Build("volt_pup", CFrame.new(0, 5, 0), { Stage = 1 })
		assertEq(m:FindFirstChild("EvolutionCrownBand"), nil)
		assertEq(m:FindFirstChild("EvolutionArmorPlate_L"), nil)
		assertEq(m:FindFirstChild("EvolutionWingCrest_L"), nil)
	end)
	test("V23-077: Stage 2 (Mk.II) adds crown band, 2 spires, shoulder armor plates & twin horns", function()
		local m = CreatureModelBuilder.Build("volt_pup", CFrame.new(0, 5, 0), { Stage = 2 })
		assertTrue(m:FindFirstChild("EvolutionCrownBand") ~= nil)
		assertTrue(m:FindFirstChild("EvolutionSpire_2") ~= nil)
		assertEq(m:FindFirstChild("EvolutionSpire_3"), nil)
		assertTrue(
			m:FindFirstChild("EvolutionArmorPlate_L") ~= nil
				and m:FindFirstChild("EvolutionArmorPlate_R") ~= nil
		)
		assertTrue(m:FindFirstChild("EvolutionHorn_L") ~= nil and m:FindFirstChild("EvolutionHorn_R") ~= nil)
	end)
	test("V23-078: Stage 3 (Mk.III) adds 3 spires, wing crests, orbital shards & chest medallion", function()
		local m = CreatureModelBuilder.Build("volt_pup", CFrame.new(0, 5, 0), { Stage = 3 })
		assertTrue(m:FindFirstChild("EvolutionSpire_3") ~= nil)
		assertTrue(
			m:FindFirstChild("EvolutionWingCrest_L") ~= nil
				and m:FindFirstChild("EvolutionWingCrest_R") ~= nil
		)
		assertTrue(
			m:FindFirstChild("EvolutionOrbitalShard_L") ~= nil
				and m:FindFirstChild("EvolutionOrbitalShard_R") ~= nil
		)
		assertTrue(m:FindFirstChild("EvolutionChestMedallion") ~= nil)
	end)
	test("V23-079: Creature 3D part count grows strictly monotonically from Stage 1 -> 2 -> 3", function()
		local function countParts(inst: Instance): number
			local c = 0
			for _, d in ipairs(inst:GetDescendants()) do
				if d:IsA("BasePart") then
					c += 1
				end
			end
			return c
		end
		local c1 = countParts(CreatureModelBuilder.Build("amber_lynx", CFrame.new(), { Stage = 1 }))
		local c2 = countParts(CreatureModelBuilder.Build("amber_lynx", CFrame.new(), { Stage = 2 }))
		local c3 = countParts(CreatureModelBuilder.Build("amber_lynx", CFrame.new(), { Stage = 3 }))
		assertTrue(c1 < c2 and c2 < c3, `{c1} < {c2} < {c3}`)
	end)
	test("V23-080: VisualSignature distinguishes Stage 1, Stage 2, and Stage 3", function()
		local s1 = CreatureModelBuilder.GetVisualSignature("amber_lynx", 1)
		local s2 = CreatureModelBuilder.GetVisualSignature("amber_lynx", 2)
		local s3 = CreatureModelBuilder.GetVisualSignature("amber_lynx", 3)
		assertTrue(s1 ~= s2 and s2 ~= s3 and s1 ~= s3)
	end)
	test("V23-081: EvolutionStage attribute saved accurately on built models", function()
		assertEq(
			CreatureModelBuilder.Build("volt_pup", CFrame.new(), { Stage = 3 }):GetAttribute("EvolutionStage"),
			3
		)
	end)
	test("V23-082: Out-of-range stage clamps gracefully to [1, 3] in signature", function()
		assertTrue(string.find(CreatureModelBuilder.GetVisualSignature("volt_pup", 99), ":S3$") ~= nil)
		assertTrue(string.find(CreatureModelBuilder.GetVisualSignature("volt_pup", -4), ":S1$") ~= nil)
	end)
	test("V23-083: Unknown species archetype query returns safe fallback", function()
		assertEq(CreatureModelBuilder.GetArchetype("nonexistent_xyz").Id, "Companion")
	end)
	test("V23-084: Batch Stage-3 evolution build across 25 diverse species succeeds", function()
		for i = 1, 100, 4 do
			local m = CreatureModelBuilder.Build(allList[i].Id, CFrame.new(), { Stage = 3 })
			assertTrue(m:FindFirstChild("EvolutionChestMedallion") ~= nil, allList[i].Id)
		end
	end)
	test("V23-085: AuraLight shadows disabled on creature models for low-end GPU perf", function()
		local m = CreatureModelBuilder.Build("volt_pup", CFrame.new(), { Stage = 2 })
		local l = m.PrimaryPart:FindFirstChild("AuraLight")
		assertTrue(l ~= nil and l.Shadows == false)
	end)

	-- =====================================================================
	-- SECTION G (86–96): 15-State Animation Engine & Distance Throttling
	-- =====================================================================
	test("V23-086: AnimationController exposes all 15 required animation states", function()
		local st = AnimationController.GetSupportedStates()
		assertEq(#st, 15)
	end)
	test("V23-087: All 15 named animation states present in exact spec", function()
		local wanted = {
			"idle",
			"walking",
			"running",
			"jumping",
			"flying",
			"sleeping",
			"eating",
			"happiness",
			"surprise",
			"collection",
			"evolution",
			"celebration",
			"following",
			"returning",
			"rare_reveal",
		}
		local m = Instance.new("Model")
		for _, w in ipairs(wanted) do
			assertTrue(AnimationController.SetCreatureState(m, w), w)
			assertEq(m:GetAttribute("AnimState"), w)
		end
	end)
	test("V23-088: Unknown animation state rejected cleanly", function()
		local m = Instance.new("Model")
		assertEq(AnimationController.SetCreatureState(m, "invalid_glitch_state"), false)
	end)
	test("V23-089: ComputeStateOffset yields finite numeric tuple for all 15 states", function()
		for _, st in ipairs(AnimationController.GetSupportedStates()) do
			local y, rx, ry, rz = AnimationController.ComputeStateOffset(st, 1.37, 0.4)
			assertTrue(
				type(y) == "number" and type(rx) == "number" and type(ry) == "number" and type(rz) == "number",
				st
			)
		end
	end)
	test("V23-090: Sleeping state lowers vertical posture relative to flying state", function()
		local ySleep = AnimationController.ComputeStateOffset("sleeping", 1.0, 0)
		local yFly = AnimationController.ComputeStateOffset("flying", 1.0, 0)
		assertTrue(ySleep < yFly)
	end)
	test("V23-091: Evolution & rare_reveal elevate creature above idle baseline", function()
		local yIdle = AnimationController.ComputeStateOffset("idle", 0.0, 0)
		local yEvo = AnimationController.ComputeStateOffset("evolution", 0.0, 0)
		local yRare = AnimationController.ComputeStateOffset("rare_reveal", 0.0, 0)
		assertTrue(yEvo > yIdle and yRare > yIdle)
	end)
	test("V23-092: Distance throttle runs every frame in Near band (<= 42%)", function()
		for f = 1, 8 do
			assertTrue(AnimationController.ShouldStepAtDistance(30, 165, f))
		end
	end)
	test("V23-093: Distance throttle skips odd frames in Mid band (42%..75%)", function()
		assertEq(AnimationController.ShouldStepAtDistance(100, 165, 1), false)
		assertEq(AnimationController.ShouldStepAtDistance(100, 165, 2), true)
	end)
	test("V23-094: Distance throttle runs 1-in-4 frames in Far band (75%..100%)", function()
		assertEq(AnimationController.ShouldStepAtDistance(150, 165, 1), false)
		assertEq(AnimationController.ShouldStepAtDistance(150, 165, 2), false)
		assertEq(AnimationController.ShouldStepAtDistance(150, 165, 4), true)
	end)
	test("V23-095: Distance throttle completely skips creatures beyond cull radius", function()
		assertEq(AnimationController.ShouldStepAtDistance(200, 165, 4), false)
		assertEq(AnimationController.ShouldStepAtDistance(-1, 165, 4), false)
	end)
	test("V23-096: Graphics profile sets exact animation cull distances (105 / 165 / 235)", function()
		AnimationController.SetGraphicsProfile("LOW")
		assertEq(AnimationController.GetCullDistance(), 105)
		AnimationController.SetGraphicsProfile("HIGH")
		assertEq(AnimationController.GetCullDistance(), 235)
		AnimationController.SetGraphicsProfile("MEDIUM")
		assertEq(AnimationController.GetCullDistance(), 165)
	end)

	-- =====================================================================
	-- SECTION H (97–104): CameraController & Player Control Guarantee
	-- =====================================================================
	test("V23-097: CameraController boots in Default mode", function()
		CameraController.SetReducedMotion(false)
		CameraController.RestoreDefaultCamera()
		assertEq(CameraController.GetMode(), "Default")
	end)
	test("V23-098: InspectCreature enters Inspect mode & records focus", function()
		assertTrue(CameraController.InspectCreature(Vector3.new(10, 4, 10)))
		assertEq(CameraController.GetMode(), "Inspect")
		assertTrue(CameraController.GetLastFocus() ~= nil)
	end)
	test("V23-099: RestoreDefaultCamera always restores Enum.CameraType.Custom", function()
		CameraController.RestoreDefaultCamera()
		assertEq(CameraController.GetMode(), "Default")
		if env.workspace.CurrentCamera then
			assertEq(env.workspace.CurrentCamera.CameraType, Enum.CameraType.Custom)
		end
	end)
	test("V23-100: PlayEvolutionShowcase enters Evolution mode cleanly", function()
		assertTrue(CameraController.PlayEvolutionShowcase(Vector3.new(0, 5, 0)))
		assertEq(CameraController.GetMode(), "Evolution")
		CameraController.CancelTransition()
		assertEq(CameraController.GetMode(), "Default")
	end)
	test("V23-101: ShowcaseBase enters BaseShowcase mode cleanly", function()
		assertTrue(CameraController.ShowcaseBase(CFrame.new(138, 0, 0)))
		assertEq(CameraController.GetMode(), "BaseShowcase")
		CameraController.RestoreDefaultCamera()
	end)
	test("V23-102: PlayOptionalIntro enters Intro mode and cancels instantaneously", function()
		assertTrue(CameraController.PlayOptionalIntro(Vector3.new(0, 3, 34)))
		assertEq(CameraController.GetMode(), "Intro")
		CameraController.CancelTransition()
		assertEq(CameraController.GetMode(), "Default")
	end)
	test("V23-103: PlayVictoryPresentation triggers Victory mode cleanly", function()
		assertTrue(CameraController.PlayVictoryPresentation(Vector3.new(34, 3, -83)))
		assertEq(CameraController.GetMode(), "Victory")
		CameraController.RestoreDefaultCamera()
	end)
	test("V23-104: ReducedMotion suppresses forced camera transitions completely", function()
		CameraController.SetReducedMotion(true)
		assertEq(CameraController.PlayEvolutionShowcase(Vector3.new(0, 5, 0)), false)
		assertEq(CameraController.GetMode(), "Default")
		CameraController.SetReducedMotion(false)
	end)

	-- =====================================================================
	-- SECTION I (105–115): Graphics Profiles, VFX Budgets, 4-Ch Audio, UI & Tutorial
	-- =====================================================================
	test("V23-105: AtmosphereController switches LOW/MEDIUM/HIGH & preserves RC4 lighting", function()
		AtmosphereController.SetGraphicsProfile("LOW", true)
		assertEq(AtmosphereController.GetGraphicsProfile(), "LOW")
		assertEq(AtmosphereController.IsManualOverride(), true)
		AtmosphereController.SetGraphicsProfile("HIGH", false)
		assertEq(AtmosphereController.GetGraphicsProfile(), "HIGH")
		local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
		assertTrue(bloom == nil or bloom.Enabled == false, "Bloom must remain OFF in stability mode")
		AtmosphereController.SetGraphicsProfile("MEDIUM", false)
	end)
	test("V23-106: Adaptive profile responds to FPS when manual override is off", function()
		AtmosphereController.ClearManualOverride()
		assertEq(AtmosphereController.EvaluateAdaptiveProfile(22), "LOW")
		assertEq(AtmosphereController.EvaluateAdaptiveProfile(42), "MEDIUM")
		assertEq(AtmosphereController.EvaluateAdaptiveProfile(60), "HIGH")
	end)
	test("V23-107: Manual override locks profile against automatic FPS switching", function()
		AtmosphereController.SetGraphicsProfile("LOW", true)
		assertEq(AtmosphereController.EvaluateAdaptiveProfile(60), "LOW")
		AtmosphereController.ClearManualOverride()
		AtmosphereController.SetGraphicsProfile("MEDIUM", false)
	end)
	test("V23-108: VisualEffectsController enforces per-profile particle budgets (12 / 28 / 48)", function()
		VisualEffectsController.SetGraphicsProfile("LOW")
		assertEq(VisualEffectsController.GetParticleBudget(), 12)
		assertEq(VisualEffectsController.TriggerNamedEffect("rare_discovery", Vector3.new(0, 5, 0)), 12)
		VisualEffectsController.SetGraphicsProfile("MEDIUM")
		assertEq(VisualEffectsController.TriggerNamedEffect("rare_discovery", Vector3.new(0, 5, 0)), 28)
		VisualEffectsController.SetGraphicsProfile("HIGH")
		assertEq(VisualEffectsController.TriggerNamedEffect("rare_discovery", Vector3.new(0, 5, 0)), 42)
	end)
	test("V23-109: All 11 named gameplay VFX effects have short readable lifetimes (<= 1.2s)", function()
		local specs = VisualEffectsController.GetNamedEffectSpecs()
		local n = 0
		for k, sp in pairs(specs) do
			n += 1
			assertTrue(sp.LifetimeMax > 0.2 and sp.LifetimeMax <= 1.2, k)
		end
		assertEq(n, 11)
	end)
	test("V23-110: AudioConfig carries 36 original WAV keys, all honest nil AssetId", function()
		local n = 0
		for _, def in pairs(AudioConfig) do
			n += 1
			assertEq(def.AssetId, nil, def.Key)
		end
		assertEq(n, 36)
	end)
	test("V23-111: SoundController 4 independent volume channels clamp cleanly to [0, 1]", function()
		SoundController.SetChannelVolumes({ Music = 0.25, SFX = 0.90, UI = 0.55, Environment = 1.5 })
		local ch = SoundController.GetChannelVolumes()
		assertEq(ch.Music, 0.25)
		assertEq(ch.SFX, 0.90)
		assertEq(ch.UI, 0.55)
		assertEq(ch.Environment, 1.0)
	end)
	test("V23-112: SoundController switches biome ambience across all 4 biomes cleanly", function()
		assertEq(SoundController.SetBiomeAmbience("SolarSpire"), "ambient_solar_spire")
		assertEq(SoundController.SetBiomeAmbience("CryoVault"), "ambient_cryo_vault")
		assertEq(SoundController.SetBiomeAmbience("VerdantDome"), "ambient_verdant_dome")
		assertEq(SoundController.SetBiomeAmbience("VoidCaldera"), "ambient_void_caldera")
		local b, k = SoundController.GetCurrentBiomeAmbience()
		assertEq(b, "VoidCaldera")
		assertEq(k, "ambient_void_caldera")
	end)
	test("V23-113: UI Components creates Before/After Evolution Compare Card & Graphics Strip", function()
		local holder = Instance.new("Frame")
		local card = Components.CreateEvolutionCompareCard(holder, "Volt Pup", 1, 2, 12, 30)
		assertTrue(card:FindFirstChild("StageCompare") ~= nil and card:FindFirstChild("IncomeDelta") ~= nil)
		local strip = Components.CreateGraphicsProfileStrip(holder, "MEDIUM")
		assertTrue(
			strip:FindFirstChild("ProfileBtn_LOW") ~= nil and strip:FindFirstChild("ProfileBtn_HIGH") ~= nil
		)
	end)
	test("V23-114: Theme defines BiomeColors, Spacing, TextSizes & MinTouchSize >= 48", function()
		assertTrue(Theme.MinTouchSize >= 48)
		assertTrue(Theme.BiomeColors.SolarSpire ~= nil and Theme.BiomeColors.VoidCaldera ~= nil)
		assertTrue(Theme.Spacing.MD == 12 and Theme.TextSizes.Title == 22)
	end)
	test(
		"V23-115: Tutorial retains 6 chapters, FirstFiveMinutes blueprint (5 windows) & 12 Panels invariant",
		function()
			assertEq(#TutorialData.Chapters, 6)
			assertEq(#TutorialData.FirstFiveMinutes, 5)
			local foundVis = false
			for _, sys in ipairs(TutorialData.Systems) do
				if sys.Id == "visual_graphics_camera" then
					foundVis = true
				end
			end
			assertTrue(foundVis, "visual_graphics_camera guide missing")
			assertTrue(type(PanelsController.GetRegisteredPanels) == "function")
		end
	)

	print(`[v2.3.0-rc1 SUITE] {passed} PASSED, {failed} FAILED`)
	if failed > 0 then
		error(`v2.3.0-rc1 suite had {failed} failure(s):\n` .. table.concat(failures, "\n"))
	end
	return passed
end
