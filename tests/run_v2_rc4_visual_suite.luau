--!nocheck
--[[
	run_v2_rc4_visual_suite.luau
	STEAL & SURVIVE 2027 — v2.0.0-rc4 Visual Stability, Z-Fighting & Safe Handoff Suite.

	Verifies with real 3D rotated CFrame math (NO approximations!):
	  RC4-01 : Zero coplanar or near-coplanar horizontal top faces (|topA - topB| < 0.14 studs)
	           among overlapping visible BaseParts in the entire SS27_World
	  RC4-02 : Zero coplanar horizontal top faces across ALL 8 claimed player bases
	           (FloorLevel 1 & max FloorLevel 3 w/ all decorations) layered on top of SS27_World
	  RC4-03 : Strict horizontal (X, Z) disjointness between Nexus, all 4 Biomes, PvP Duel Ring,
	           all 4 World Gateway Portals, all 8 Speedways, and all 8 PlotPads
	  RC4-04 : Atomic SS27_StarterSafeZone safe handoff (early character lifted safely, duplicate
	           starter floor retired cleanly after MainIslandSlab + LobbySpawn + catch net verified)
	  RC4-05 : Fail-safe refusal — if MainIslandSlab is missing or unanchored, VerifyFinalGroundReady
	           returns false and RetireStarterSafeZone KEEPS SS27_StarterSafeZone alive
	  RC4-06 : Single visible base floor invariant across entire Workspace (exactly 1 part >= 300 studs)
	  RC4-07 : Default Studio stability lighting & post-processing (Bloom, SunRays, ColorCorrection,
	           particles & relic PointLights OFF; crisp static ClockTime = 14.0)
	  RC4-08 : Zero Neon, ForceField, or Glass materials in default SS27_World & claimed bases
	  RC4-09 : CameraShake defaults OFF; SetLowGraphics(false) NEVER turns Bloom/SunRays back on
	  RC4-10 : Static AtmosphereController (0 clock drift, ignores WeatherChanged when disabled) &
	           AnimationController (no pulsing WorldPortal / spinning rings when neon FX disabled)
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

	--- Compute exact world-space vertical bounds [minY, maxY] and 2D oriented box axes / radius for any BasePart
	local function partGeom(p, enumPartType)
		local cf = p.CFrame
		local sz = p.Size
		local r = cf._r
		local hx, hy, hz = sz.X * 0.5, sz.Y * 0.5, sz.Z * 0.5
		local pos = cf.Position
		-- Exact rotated AABB half-extent along world Y
		local extY = math.abs(r[4]) * hx + math.abs(r[5]) * hy + math.abs(r[6]) * hz
		-- Detect vertical cylinder (local X axis aligned with world Y -> circular disc in XZ!)
		local isBall = (p.Shape == enumPartType.Ball)
		local isCyl = (p.Shape == enumPartType.Cylinder)
		local isVerticalCyl = isCyl and math.abs(r[4]) > 0.99
		local extX = math.abs(r[1]) * hx + math.abs(r[2]) * hy + math.abs(r[3]) * hz
		local extZ = math.abs(r[7]) * hx + math.abs(r[8]) * hy + math.abs(r[9]) * hz
		-- For 2D flat-top oriented boxes (local Y axis aligned with world Y), store exact 2D OBB axes
		local isUprightBox = (not isBall and not isCyl) and math.abs(r[5]) > 0.99
		return {
			part = p,
			name = p.Name,
			cx = pos.X,
			cy = pos.Y,
			cz = pos.Z,
			minY = pos.Y - extY,
			maxY = pos.Y + extY,
			extX = extX,
			extZ = extZ,
			isBall = isBall,
			isVerticalCyl = isVerticalCyl,
			cylR = if isVerticalCyl then math.max(hy, hz) else 0,
			isUprightBox = isUprightBox,
			axX = r[1],
			axZ = r[7],
			azX = r[3],
			azZ = r[9],
			hx = hx,
			hz = hz,
		}
	end

	local function hypot2(x, y)
		return math.sqrt(x * x + y * y)
	end

	--- Exact 2D XZ overlap test (with small shrink eps so touching-edge neighbors don't false-trigger!)
	local function overlapsXZ(a, b, eps)
		eps = eps or 0.04
		-- Quick AABB reject
		if math.abs(a.cx - b.cx) >= (a.extX + b.extX - eps) then
			return false
		end
		if math.abs(a.cz - b.cz) >= (a.extZ + b.extZ - eps) then
			return false
		end
		-- Circle vs Circle
		if a.isVerticalCyl and b.isVerticalCyl then
			local d = hypot2(a.cx - b.cx, a.cz - b.cz)
			return d < (a.cylR + b.cylR - eps)
		end
		-- Circle vs Upright OBB
		if (a.isVerticalCyl and b.isUprightBox) or (b.isVerticalCyl and a.isUprightBox) then
			local c = if a.isVerticalCyl then a else b
			local o = if a.isVerticalCyl then b else a
			local dx, dz = c.cx - o.cx, c.cz - o.cz
			local lx = dx * o.axX + dz * o.axZ
			local lz = dx * o.azX + dz * o.azZ
			local qx = math.max(math.abs(lx) - (o.hx - eps * 0.5), 0)
			local qz = math.max(math.abs(lz) - (o.hz - eps * 0.5), 0)
			return hypot2(qx, qz) < (c.cylR - eps * 0.5)
		end
		-- OBB vs OBB (2D Separating Axis Theorem on 4 axes)
		if a.isUprightBox and b.isUprightBox then
			local dx, dz = b.cx - a.cx, b.cz - a.cz
			local axes = {
				{ a.axX, a.axZ },
				{ a.azX, a.azZ },
				{ b.axX, b.axZ },
				{ b.azX, b.azZ },
			}
			for _, ax in ipairs(axes) do
				local nx, nz = ax[1], ax[2]
				local dist = math.abs(dx * nx + dz * nz)
				local ra = a.hx * math.abs(a.axX * nx + a.axZ * nz) + a.hz * math.abs(a.azX * nx + a.azZ * nz)
				local rb = b.hx * math.abs(b.axX * nx + b.axZ * nz) + b.hz * math.abs(b.azX * nx + b.azZ * nz)
				if dist >= (ra + rb - eps) then
					return false
				end
			end
			return true
		end
		return true
	end

	local function collectVisibleFlatTopParts(root, enumPartType)
		local list = {}
		for _, desc in ipairs(root:GetDescendants()) do
			if desc:IsA("BasePart") and (desc.Transparency or 0) < 0.99 then
				local g = partGeom(desc, enumPartType)
				-- Ignore spheres (DomeShield / caps / decorative balls) which have no flat horizontal face
				if not g.isBall then
					table.insert(list, g)
				end
			end
		end
		return list
	end

	local function findCoplanarTopPairs(parts, minClearance)
		local hits = {}
		for i = 1, #parts do
			local a = parts[i]
			for j = i + 1, #parts do
				local b = parts[j]
				local dy = math.abs(a.maxY - b.maxY)
				if dy < minClearance and overlapsXZ(a, b, 0.05) then
					table.insert(
						hits,
						string.format(
							"%s (top=%.3f) vs %s (top=%.3f) [dy=%.3f]",
							a.name,
							a.maxY,
							b.name,
							b.maxY,
							dy
						)
					)
				end
			end
		end
		return hits
	end

	print("\n============================================================")
	print("  STEAL & SURVIVE 2027 v2.0.0-rc4 — VISUAL & Z-FIGHT SUITE")
	print("============================================================")

	-- RC4-01: Entire SS27_World coplanar top-face scan
	test("RC4-01: Zero coplanar or near-coplanar horizontal top faces (<0.14 studs) in SS27_World", function()
		local rbx = makeFreshEnv(true, 0)
		local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
		local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))
		local root = WorldBuilder.Build(nil)
		local parts = collectVisibleFlatTopParts(root, rbx.env.Enum.PartType)
		assert(#parts >= 220, `Expected >=220 visible world parts to audit, got {#parts}`)
		local hits = findCoplanarTopPairs(parts, 0.14)
		assert(#hits == 0, `Found {#hits} Z-fighting top-face pair(s): {table.concat(hits, "; ")}`)
	end)

	-- RC4-02: Entire world + ALL 8 claimed bases (Floor 1 & Floor 3 upgraded + all decorations)
	test(
		"RC4-02: Zero coplanar horizontal top faces across world + ALL 8 claimed bases (incl. Floor 3 + decor)",
		function()
			local rbx = makeFreshEnv(true, 0)
			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local DataService = rbx.require(Server:WaitForChild("Services"):WaitForChild("DataService"))
			local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))
			local BaseService = rbx.require(Server:WaitForChild("Services"):WaitForChild("BaseService"))

			DataService.Init(true)
			WorldBuilder.Build(nil)
			BaseService.Init({})

			for i = 1, 8 do
				local p = rbx.addMockPlayer(9000 + i, `Builder{i}`, rbx.Vector3.new(0, 6, 34))
				local prof = DataService.LoadPlayerProfile(p)
				if i % 2 == 0 then
					prof.Data.Upgrades.FloorLevel = 3
					prof.Data.Upgrades.SlotsLevel = 3
					prof.Data.Cosmetics.PlacedDecorations =
						{ "holo_palm", "neon_fountain", "star_arch", "solar_obelisk" }
				end
				BaseService.AssignPlot(p)
			end

			local allParts = {}
			for _, folderName in ipairs({ "SS27_World", "SS27_Bases" }) do
				local f = rbx.workspace:FindFirstChild(folderName)
				if f then
					for _, g in ipairs(collectVisibleFlatTopParts(f, rbx.env.Enum.PartType)) do
						table.insert(allParts, g)
					end
				end
			end
			assert(#allParts >= 500, `Expected >=500 visible world+base parts, got {#allParts}`)
			local hits = findCoplanarTopPairs(allParts, 0.14)
			assert(#hits == 0, `Found {#hits} world+base Z-fighting pair(s): {table.concat(hits, "; ")}`)

			-- Also assert ZERO 3D solid-volume intersections (except VaultFill intentionally housed inside translucent VaultGlass)
			local volHits = {}
			for i = 1, #allParts do
				local a = allParts[i]
				for j = i + 1, #allParts do
					local b = allParts[j]
					local isVaultCore = (a.name == "VaultFill" and b.name == "VaultGlass")
						or (b.name == "VaultFill" and a.name == "VaultGlass")
					if not isVaultCore then
						if
							a.minY < (b.maxY - 0.05)
							and b.minY < (a.maxY - 0.05)
							and overlapsXZ(a, b, 0.06)
						then
							table.insert(
								volHits,
								string.format(
									"%s [%.2f..%.2f] x %s [%.2f..%.2f]",
									a.name,
									a.minY,
									a.maxY,
									b.name,
									b.minY,
									b.maxY
								)
							)
						end
					end
				end
			end
			assert(
				#volHits == 0,
				`Found {#volHits} 3D intersecting world+base pair(s): {table.concat(volHits, "; ")}`
			)
		end
	)

	-- RC4-03: Strict horizontal (X, Z) disjointness between major map landmarks
	test(
		"RC4-03: Strict (X, Z) separation between Nexus, 4 Biomes, PvP Ring, 4 Portals, 8 Roads & 8 Plots",
		function()
			local rbx = makeFreshEnv(true, 0)
			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))
			local root = WorldBuilder.Build(nil)
			local pt = rbx.env.Enum.PartType

			local nexus = partGeom(root:FindFirstChild("CentralNexus"):FindFirstChild("NexusRing_1"), pt)
			local pvp =
				partGeom(root:FindFirstChild("WorldPortalsAndArena"):FindFirstChild("OptInPvpDuelRing"), pt)
			local zones = { nexus, pvp }

			local biomesFolder = root:FindFirstChild("Biomes")
			for _, bName in ipairs({ "SolarSpire", "CryoVault", "VerdantDome", "VoidCaldera" }) do
				local gp = biomesFolder:FindFirstChild(bName):FindFirstChild("GroundPad")
				local g = partGeom(gp, pt)
				g.name = `Biome_{bName}`
				table.insert(zones, g)
			end

			local roadsFolder = root:FindFirstChild("Speedways")
			for i = 1, 8 do
				table.insert(zones, partGeom(roadsFolder:FindFirstChild(`Road_{i}`), pt))
				table.insert(zones, partGeom(roadsFolder:FindFirstChild(`PlotPad_{i}`), pt))
			end

			local portalFolder = root:FindFirstChild("WorldPortalsAndArena")
			for _, pid in ipairs({
				"solar_kingdom",
				"frozen_empire",
				"crystal_forest",
				"secret_void_dimension",
			}) do
				table.insert(zones, partGeom(portalFolder:FindFirstChild(`WorldPortalFrame_{pid}`), pt))
			end

			local clashes = {}
			for i = 1, #zones do
				for j = i + 1, #zones do
					if overlapsXZ(zones[i], zones[j], 0.0) then
						table.insert(clashes, `{zones[i].name} <-> {zones[j].name}`)
					end
				end
			end
			assert(#clashes == 0, `Overlapping map landmark footprints: {table.concat(clashes, ", ")}`)
		end
	)

	-- RC4-04: Safe atomic StarterSafeZone handoff + early player lift
	test(
		"RC4-04: Atomic StarterSafeZone handoff lifts early player & removes duplicate starter floor",
		function()
			local rbx = makeFreshEnv(true, 0)
			local ws = rbx.workspace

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
			ss.Size = rbx.Vector3.new(12, 1, 12)
			ss.CFrame = rbx.CFrame.new(0, 0.5, 34)
			ss.Parent = sz

			-- Spawn an early player sitting low near starter ground (Y = 1.8)
			local early = rbx.addMockPlayer(55001, "EarlyJoiner", rbx.Vector3.new(0, 1.8, 34))

			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))
			local root = WorldBuilder.Build(nil)

			assertEq(WorldBuilder.IsStarterSafeZoneRetired(), true, "handoff marked complete")
			assertEq(
				ws:FindFirstChild("SS27_StarterSafeZone"),
				nil,
				"SS27_StarterSafeZone destroyed after verify"
			)
			assertEq(ss.Enabled, false, "StarterSpawnLocation disabled")
			assert(
				early.Character.HumanoidRootPart.Position.Y >= 5.0,
				"early player lifted safely above new ground"
			)

			-- Deep invisible catch net must exist strictly below MainIslandSlab bottom (-12)
			local catchNet = root:FindFirstChild("SafetySubFloor"):FindFirstChild("BackupArenaFloor")
			assertEq(catchNet.Transparency, 1.0, "SafetyCatchFloor MUST be 100% invisible (zero Z-fighting!)")
			assertEq(catchNet.CanCollide, true, "SafetyCatchFloor MUST catch falling players")
			assertEq(catchNet.Anchored, true, "SafetyCatchFloor MUST be anchored")
			local catchTopY = catchNet.CFrame.Position.Y + catchNet.Size.Y * 0.5
			assert(
				catchTopY <= -24,
				`SafetyCatchFloor topY={catchTopY} must sit far below MainIslandSlab bottom (-12)`
			)
		end
	)

	-- RC4-05: Fail-safe refusal keeps SS27_StarterSafeZone alive if MainIslandSlab is missing/unanchored
	test(
		"RC4-05: RetireStarterSafeZone REFUSES to remove SS27_StarterSafeZone if final floor fails verification",
		function()
			local rbx = makeFreshEnv(true, 0)
			local ws = rbx.workspace
			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))

			-- Case A: before world exists
			local sz = rbx.env.Instance.new("Model")
			sz.Name = "SS27_StarterSafeZone"
			sz.Parent = ws
			local okBefore, _ = WorldBuilder.VerifyFinalGroundReady()
			assertEq(okBefore, false, "unbuilt world fails verification")
			assertEq(WorldBuilder.RetireStarterSafeZone(), false, "refuses retirement before build")
			assert(
				ws:FindFirstChild("SS27_StarterSafeZone") ~= nil,
				"SS27_StarterSafeZone preserved when unbuilt"
			)

			-- Case B: world built, then MainIslandSlab compromised (unanchored)
			local root = WorldBuilder.Build(nil)
			local sz2 = rbx.env.Instance.new("Model")
			sz2.Name = "SS27_StarterSafeZone"
			sz2.Parent = ws
			local slab = root:FindFirstChild("CentralNexus"):FindFirstChild("MainIslandSlab")
			slab.Anchored = false
			assertEq(
				WorldBuilder.RetireStarterSafeZone(),
				false,
				"refuses retirement when MainIslandSlab unanchored"
			)
			assert(
				ws:FindFirstChild("SS27_StarterSafeZone") ~= nil,
				"SS27_StarterSafeZone preserved when slab unsafe"
			)

			-- Case C: restore slab -> now handoff succeeds
			slab.Anchored = true
			assertEq(WorldBuilder.RetireStarterSafeZone(), true, "retires safely once slab restored")
			assertEq(ws:FindFirstChild("SS27_StarterSafeZone"), nil, "SS27_StarterSafeZone cleanly retired")
		end
	)

	-- RC4-06: Single visible mega-floor invariant
	test(
		"RC4-06: Exactly ONE visible floor slab (>=300 studs wide) exists in Workspace after boot",
		function()
			local rbx = makeFreshEnv(true, 0)
			local ws = rbx.workspace
			-- Include both SS27_StarterSafeZone and default Studio Baseplate to prove both are cleaned up
			local bp = rbx.env.Instance.new("Part")
			bp.Name = "Baseplate"
			bp.Size = rbx.Vector3.new(512, 16, 512)
			bp.Parent = ws
			local sz = rbx.env.Instance.new("Model")
			sz.Name = "SS27_StarterSafeZone"
			sz.Parent = ws
			local sf = rbx.env.Instance.new("Part")
			sf.Name = "StarterSafeFloor"
			sf.Size = rbx.Vector3.new(420, 12, 420)
			sf.Parent = sz

			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))
			WorldBuilder.Build(nil)

			local megaVisible = {}
			for _, desc in ipairs(ws:GetDescendants()) do
				if desc:IsA("BasePart") and (desc.Transparency or 0) < 0.99 then
					local g = partGeom(desc, rbx.env.Enum.PartType)
					if g.extX >= 150 and g.extZ >= 150 then
						table.insert(megaVisible, desc.Name)
					end
				end
			end
			assertEq(
				#megaVisible,
				1,
				`Expected strictly 1 visible mega-floor, got: {table.concat(megaVisible, ", ")}`
			)
			assertEq(megaVisible[1], "MainIslandSlab", "single visible mega-floor is MainIslandSlab")
		end
	)

	-- RC4-07: Default Studio stability flags & Lighting post-processing all OFF
	test("RC4-07: Bloom, dynamic weather, camera shake, pulsing neon & lighting anims default OFF", function()
		local rbx = makeFreshEnv(true, 0)
		local Shared = rbx.game:GetService("ReplicatedStorage"):WaitForChild("Shared")
		local Constants = rbx.require(Shared:WaitForChild("Constants"))
		local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
		local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))
		local Lighting = rbx.game:GetService("Lighting")

		assertEq(Constants.VISUAL_STABILITY_MODE, true, "VISUAL_STABILITY_MODE")
		assertEq(Constants.DEFAULT_BLOOM_ENABLED, false, "DEFAULT_BLOOM_ENABLED")
		assertEq(Constants.DEFAULT_DYNAMIC_WEATHER_ENABLED, false, "DEFAULT_DYNAMIC_WEATHER_ENABLED")
		assertEq(Constants.DEFAULT_CAMERA_SHAKE_ENABLED, false, "DEFAULT_CAMERA_SHAKE_ENABLED")
		assertEq(Constants.DEFAULT_PULSING_NEON_ENABLED, false, "DEFAULT_PULSING_NEON_ENABLED")
		assertEq(Constants.DEFAULT_LIGHTING_ANIMATIONS_ENABLED, false, "DEFAULT_LIGHTING_ANIMATIONS_ENABLED")

		local root = WorldBuilder.Build(nil)
		assertEq(Lighting.ClockTime, 14.0, "crisp static midday ClockTime")
		local bloom = assert(Lighting:FindFirstChild("SS27_Bloom"), "SS27_Bloom exists")
		assertEq(bloom.Enabled, false, "Bloom disabled by default")
		assertEq(bloom.Intensity, 0, "Bloom intensity 0")
		local rays = assert(Lighting:FindFirstChild("SS27_SunRays"), "SS27_SunRays exists")
		assertEq(rays.Enabled, false, "SunRays disabled by default")
		local cc = assert(Lighting:FindFirstChild("SS27_ColorCorrection"), "SS27_ColorCorrection exists")
		assertEq(cc.Enabled, false, "ColorCorrection disabled by default")

		local plume = root:FindFirstChild("CentralNexus")
			:FindFirstChild("RiftBeaconBeam")
			:FindFirstChild("NexusRiftPlume")
		assertEq(plume.Enabled, false, "NexusRiftPlume disabled by default")
	end)

	-- RC4-08: Zero Neon / ForceField / Glass in default world & base builds
	test("RC4-08: Zero Neon, ForceField, or Glass materials in default SS27_World & Base_Plot*", function()
		local rbx = makeFreshEnv(true, 0)
		local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
		local DataService = rbx.require(Server:WaitForChild("Services"):WaitForChild("DataService"))
		local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))
		local BaseService = rbx.require(Server:WaitForChild("Services"):WaitForChild("BaseService"))

		DataService.Init(true)
		WorldBuilder.Build(nil)
		BaseService.Init({})
		local p = rbx.addMockPlayer(56001, "CleanMatTester", rbx.Vector3.new(0, 6, 34))
		DataService.LoadPlayerProfile(p)
		BaseService.AssignPlot(p)

		local matEnum = rbx.env.Enum.Material
		local banned = {}
		for _, desc in ipairs(rbx.workspace:GetDescendants()) do
			if desc:IsA("BasePart") and (desc.Transparency or 0) < 0.99 then
				local m = desc.Material
				if m == matEnum.Neon or m == matEnum.ForceField or m == matEnum.Glass then
					local label = if m == matEnum.Neon
						then "Neon"
						elseif m == matEnum.ForceField then "ForceField"
						else "Glass"
					table.insert(banned, `{desc.Name}({label})`)
				end
			end
		end
		assert(#banned == 0, `Found disallowed default materials: {table.concat(banned, ", ")}`)
	end)

	-- RC4-09: CameraShake defaults OFF & SetLowGraphics(false) never re-enables Bloom/SunRays
	test(
		"RC4-09: CameraShake defaults OFF and SetLowGraphics(false) keeps Bloom & SunRays disabled",
		function()
			local rbx = makeFreshEnv(true, 0)
			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local DataService = rbx.require(Server:WaitForChild("Services"):WaitForChild("DataService"))
			local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))
			WorldBuilder.Build(nil)

			local def = DataService.CreateDefaultProfile()
			assertEq(def.Settings.CameraShakeEnabled, false, "default profile CameraShakeEnabled == false")

			local lp = rbx.addMockPlayer(56002, "LocalVfx", rbx.Vector3.new(0, 6, 34))
			rbx.game:GetService("Players").LocalPlayer = lp
			local Client = rbx.game
				:GetService("StarterPlayer")
				:WaitForChild("StarterPlayerScripts")
				:WaitForChild("Client")
			local Vfx =
				rbx.require(Client:WaitForChild("Controllers"):WaitForChild("VisualEffectsController"))
			local gui = rbx.env.Instance.new("ScreenGui")
			gui.Parent = lp.PlayerGui
			Vfx.Init(gui)
			Vfx.SetLowGraphics(false)

			local Lighting = rbx.game:GetService("Lighting")
			assertEq(
				Lighting:FindFirstChild("SS27_Bloom").Enabled,
				false,
				"Bloom stays OFF after SetLowGraphics(false)"
			)
			assertEq(Lighting:FindFirstChild("SS27_Bloom").Intensity, 0, "Bloom intensity stays 0")
			assertEq(
				Lighting:FindFirstChild("SS27_SunRays").Enabled,
				false,
				"SunRays stay OFF after SetLowGraphics(false)"
			)

			local hum = lp.Character:FindFirstChildOfClass("Humanoid")
			hum.CameraOffset = rbx.Vector3.zero
			Vfx.TriggerCameraShake(1.5, 0.05, 0.3)
			assertEq(hum.CameraOffset.X, 0, "camera shake does not move CameraOffset when OFF")
			assertEq(hum.CameraOffset.Y, 0, "camera shake Y stays 0 when OFF")
		end
	)

	-- RC4-10: Static AtmosphereController & non-pulsing AnimationController
	test(
		"RC4-10: AtmosphereController has zero ClockTime drift & AnimationController skips pulsing VFX",
		function()
			local rbx = makeFreshEnv(true, 0)
			local Shared = rbx.game:GetService("ReplicatedStorage"):WaitForChild("Shared")
			local Remotes = rbx.require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
			Remotes.EnsureServerRemotes()
			local Server = rbx.game:GetService("ServerScriptService"):WaitForChild("Server")
			local WorldBuilder = rbx.require(Server:WaitForChild("Services"):WaitForChild("WorldBuilder"))
			local root = WorldBuilder.Build(nil)

			local lp = rbx.addMockPlayer(56003, "StaticClient", rbx.Vector3.new(0, 6, 34))
			rbx.game:GetService("Players").LocalPlayer = lp
			rbx.workspace.CurrentCamera = { CFrame = rbx.CFrame.new(0, 12, 50) }

			local Client = rbx.game
				:GetService("StarterPlayer")
				:WaitForChild("StarterPlayerScripts")
				:WaitForChild("Client")
			local Atmo = rbx.require(Client:WaitForChild("Controllers"):WaitForChild("AtmosphereController"))
			local Anim = rbx.require(Client:WaitForChild("Controllers"):WaitForChild("AnimationController"))
			Atmo.Start()
			Anim.Start()

			local portal = root:FindFirstChild("WorldPortalsAndArena")
				:FindFirstChild("WorldPortalFrame_solar_kingdom")
			local initialTrans = portal.Transparency
			local spinRing = root:FindFirstChild("CentralNexus"):FindFirstChild("AstrolabeOuter")
			local initialR0 = spinRing.CFrame._r[1]

			local runSvc = rbx.game:GetService("RunService")
			for _ = 1, 120 do
				runSvc.Heartbeat:Fire(1 / 60)
			end

			local Lighting = rbx.game:GetService("Lighting")
			assertEq(Lighting.ClockTime, 14.0, "zero ClockTime drift across 120 Heartbeat frames")
			assertEq(portal.Transparency, initialTrans, "WorldPortal transparency NOT pulsing by default")
			assertEq(spinRing.CFrame._r[1], initialR0, "Astrolabe ring NOT spinning by default")

			-- WeatherChanged S2C event must be ignored while DEFAULT_DYNAMIC_WEATHER_ENABLED == false
			local evWeather = Remotes.GetServerEvent(Remotes.Names.WeatherChanged)
			evWeather:FireClient(lp, "VoidRift")
			assertEq(Lighting.ClockTime, 14.0, "WeatherChanged ignored when dynamic weather disabled")
		end
	)

	print(
		string.format(
			"  v2.0.0-rc4 VISUAL SUITE SUMMARY: %d PASSED, %d FAILED (Total %d)",
			passed,
			failed,
			passed + failed
		)
	)
	if failed > 0 then
		for _, f in ipairs(failures) do
			print("  FAILURE: " .. f)
		end
		error(`{failed} v2.0.0-rc4 visual stability test(s) failed!`)
	end
	return passed
end
