--!strict
--[[
	WorldVisualRebuild.luau
	STEAL & SURVIVE 2027 (v3.0.0-rc3 — ULTIMATE VISUAL REBUILD)

	Transforms the flat prototype world into a rich, cohesive, sunlit stylized
	futuristic-fantasy island inspired by industry visual quality principles
	(100% original visual identity — "Sunlit Rift-Fantasy 2027"):

	  1. Native Roblox `workspace.Terrain` surrounding world (sparkling turquoise
	     ocean moat, sandy cove beaches, 4 outer archipelago atolls, and 4 towering
	     themed distant horizon mountain ranges: Solar Sandstone Mesas, Cryo Alpine
	     Peaks, Verdant Highland Cliffs + Waterfall Basins, Void Obsidian Caldera).
	  2. Volumetric Roblox `Clouds` under `workspace.Terrain` + tuned PBR water.
	  3. Stylized non-blocky multi-puff Trees (5 unique species: Nexus Emerald/Sakura,
	     Solar Oasis Date Palm, Cryo Frosted Pine, Verdant Canopy + Giant Spotted
	     Toadstools, Void Twisted Obsidian Crystal Tree) built from tapered trunks
	     and overlapping rounded `PartType.Ball` foliage clusters (zero Z-fighting!).
	  4. 3 Cozy Pitched-Roof Stylized Buildings using real `WedgePart` sloped roofs
	     (`ClayRoofTiles` / `Slate`), recessed windows, shutters, porches & signs:
	       • Creature Nursery Boutique (67.5°, r = 148)
	       • Explorer's Guild Hall    (112.5°, r = 148)
	       • Rift Café & Tea Gazebo   (247.5°, r = 148)
	  5. 5 Dedicated Biome Creature Habitats (1 per world: Nexus Meadow Sanctuary,
	     Solar Oasis Grove, Cryo Glacier Cove, Verdant Mushroom Grotto, Void Crater)
	     filling the 4 huge square corners of the island + central garden pocket,
	     with decorative water pools & arched timber bridges.
	  6. Boulevard Street Furniture along all 8 cobblestone roads: 32 stylized
	     wrought-iron streetlamps, 16 cozy wooden park benches, 48 colorful flowerbeds
	     & rounded boulder clusters, plus a grand Welcome Entry Pergola facing spawn.
	  7. Outer Floating Stylized Sky Islands & Fluffy Multi-Puff Clouds overhead.

	Hard Quality & Performance Contracts:
	  • ZERO Neon / ForceField / Glass materials (RC4-08 safe)
	  • ZERO coplanar flat top faces >= 0.14 separation & ZERO 3D OBB solid overlaps
	    among non-Ball BaseParts (RC4-01 / RC4-02 safe)
	  • 100% Anchored, CanTouch = false on decorative foliage/props (GT 1030 friendly)
	  • All island parts strictly inside [-207, 207] XZ (terrain extends cleanly beyond)
]]

local WorldVisualRebuild = {}

local ISLAND_LIMIT = 205

export type RebuildStats = {
	TotalParts: number,
	TreesBuilt: number,
	BuildingsBuilt: number,
	HabitatsBuilt: number,
	PondsBuilt: number,
	BridgesBuilt: number,
	StreetlampsBuilt: number,
	FlowerbedsBuilt: number,
	BouldersBuilt: number,
	CrystalsBuilt: number,
	TerrainOps: number,
	HasClouds: boolean,
	WorldLandmarksRC5: number,
	AnimatedProps: number,
	HiddenNooks: number,
}

local CollectionService = game:GetService("CollectionService")

local lastStats: RebuildStats = {
	TotalParts = 0,
	TreesBuilt = 0,
	BuildingsBuilt = 0,
	HabitatsBuilt = 0,
	PondsBuilt = 0,
	BridgesBuilt = 0,
	StreetlampsBuilt = 0,
	FlowerbedsBuilt = 0,
	BouldersBuilt = 0,
	CrystalsBuilt = 0,
	TerrainOps = 0,
	HasClouds = false,
	WorldLandmarksRC5 = 0,
	AnimatedProps = 0,
	HiddenNooks = 0,
}

-- =========================================================================
-- Safe Primitive Builders (Zero Neon/ForceField/Glass, Anchored, Low-Cost)
-- =========================================================================

local function makeBox(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	canCollide: boolean,
	castShadow: boolean?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Block
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = canCollide
	p.CanTouch = false
	p.CanQuery = canCollide
	p.CastShadow = if castShadow == nil then false else castShadow
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	lastStats.TotalParts += 1
	return p
end

local function makeCyl(
	parent: Instance,
	name: string,
	radius: number,
	height: number,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	canCollide: boolean,
	castShadow: boolean?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Cylinder
	-- Roblox Cylinder axis is local X; rotate 90° around Z so height runs along Y!
	p.Size = Vector3.new(height, radius * 2, radius * 2)
	p.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = canCollide
	p.CanTouch = false
	p.CanQuery = canCollide
	p.CastShadow = if castShadow == nil then false else castShadow
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	lastStats.TotalParts += 1
	return p
end

local function makeBall(
	parent: Instance,
	name: string,
	diameter: number,
	pos: Vector3,
	color: Color3,
	material: Enum.Material,
	canCollide: boolean,
	castShadow: boolean?,
	meshScale: Vector3?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(diameter, diameter, diameter)
	p.CFrame = CFrame.new(pos)
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.CanCollide = canCollide
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = if castShadow == nil then false else castShadow
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if meshScale then
		local sm = Instance.new("SpecialMesh")
		sm.MeshType = Enum.MeshType.Sphere
		sm.Scale = meshScale
		sm.Parent = p
	end
	p.Parent = parent
	lastStats.TotalParts += 1
	return p
end

local function makeWedge(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	canCollide: boolean,
	castShadow: boolean?
): WedgePart
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Size = size
	w.CFrame = cf
	w.Color = color
	w.Material = material
	w.Anchored = true
	w.CanCollide = canCollide
	w.CanTouch = false
	w.CanQuery = canCollide
	w.CastShadow = if castShadow == nil then true else castShadow
	w.Parent = parent
	lastStats.TotalParts += 1
	return w
end

local function addShopSign(
	parent: Part?,
	face: Enum.NormalId,
	title: string,
	subtitle: string,
	bgCol: Color3,
	accentCol: Color3
)
	if not parent then
		return
	end
	local sg = Instance.new("SurfaceGui")
	sg.Name = "SignGui"
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 36
	sg.LightInfluence = 0.2
	sg.Parent = parent

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = bgCol
	bg.BorderSizePixel = 0
	bg.Parent = sg

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = bg

	local stroke = Instance.new("UIStroke")
	stroke.Color = accentCol
	stroke.Thickness = 4
	stroke.Parent = bg

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(0.92, 0, 0.54, 0)
	t.Position = UDim2.new(0.04, 0, 0.12, 0)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.Text = title
	t.TextColor3 = Color3.fromRGB(255, 252, 244)
	t.Parent = bg

	local s = Instance.new("TextLabel")
	s.Size = UDim2.new(0.92, 0, 0.28, 0)
	s.Position = UDim2.new(0.04, 0, 0.65, 0)
	s.BackgroundTransparency = 1
	s.Font = Enum.Font.GothamBold
	s.TextScaled = true
	s.Text = subtitle
	s.TextColor3 = accentCol
	s.Parent = bg
end

local function polarPos(deg: number, r: number, y: number): Vector3
	local a = math.rad(deg)
	return Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
end

local function polarLookCenter(deg: number, r: number, y: number): CFrame
	local pos = polarPos(deg, r, y)
	return CFrame.lookAt(pos, Vector3.new(0, y, 0))
end

local function inIslandBounds(pos: Vector3, margin: number): boolean
	return math.abs(pos.X) <= (ISLAND_LIMIT - margin) and math.abs(pos.Z) <= (ISLAND_LIMIT - margin)
end

-- =========================================================================
-- 1) Native Roblox Terrain: Surrounding Turquoise Ocean, Beaches & 4 Mountain Ranges
-- =========================================================================
local function buildSurroundingTerrain()
	local terrain = workspace.Terrain
	if not terrain then
		return
	end

	local ok = pcall(function()
		terrain:Clear()

		-- Tune water to bright sunlit turquoise (Adopt Me / Dragon Adventures style!)
		terrain.WaterColor = Color3.fromRGB(36, 188, 224)
		terrain.WaterReflectance = 0.36
		terrain.WaterTransparency = 0.28
		terrain.WaterWaveSize = 0.12
		terrain.WaterWaveSpeed = 8

		local ops = 0

		-- 4 surrounding ocean water bands framing the 420x420 island (NO overlap with MainIslandSlab!)
		local waterY = -10
		local waterH = 14 -- topY = -3.0 (just below MainIslandSlab topY=0.0!)
		local seaBands = {
			{ pos = Vector3.new(0, waterY, 330), size = Vector3.new(900, waterH, 232) },
			{ pos = Vector3.new(0, waterY, -330), size = Vector3.new(900, waterH, 232) },
			{ pos = Vector3.new(330, waterY, 0), size = Vector3.new(232, waterH, 428) },
			{ pos = Vector3.new(-330, waterY, 0), size = Vector3.new(232, waterH, 428) },
		}
		for _, band in ipairs(seaBands) do
			terrain:FillBlock(CFrame.new(band.pos), band.size, Enum.Material.Water)
			-- Bright sandy ocean floor underneath so shallow water glows aquamarine!
			terrain:FillBlock(
				CFrame.new(band.pos.X, -20, band.pos.Z),
				Vector3.new(band.size.X, 8, band.size.Z),
				Enum.Material.Sand
			)
			ops += 2
		end

		-- Gentle outer rock & sandy beach shoreline shelves hugging the cliff base (below Y = -1.2)
		for edge = 0, 3 do
			local ang = edge * math.pi * 0.5
			local ca, sa = math.cos(ang), math.sin(ang)
			for i = -3, 3 do
				local along = i * 54
				local bx = ca * 224 - sa * along
				local bz = sa * 224 + ca * along
				local r = 20 + (math.abs(i) % 2) * 8
				local mat = if i % 2 == 0 then Enum.Material.Sand else Enum.Material.Rock
				terrain:FillBall(Vector3.new(bx, -14, bz), r, mat)
				ops += 1
			end
		end

		-- 4 Iconic Distant Biome Horizon Mountain Ranges (gives epic 360° "weenie" sightlines!)
		local mountainRanges = {
			-- Solar Spire (337.5°): Golden Sandstone Mesas & Sweeping Dunes
			{
				deg = 337.5,
				baseMat = Enum.Material.Sand,
				peakMat = Enum.Material.Sandstone,
				capMat = Enum.Material.Sandstone,
				peaks = {
					{ dOff = -18, r = 345, y = 18, rad = 44 },
					{ dOff = -6, r = 365, y = 42, rad = 52 },
					{ dOff = 4, r = 355, y = 58, rad = 46 },
					{ dOff = 15, r = 348, y = 30, rad = 42 },
				},
			},
			-- Cryo Vault (202.5°): Towering Snow-Capped Glacier Alpine Peaks
			{
				deg = 202.5,
				baseMat = Enum.Material.Glacier,
				peakMat = Enum.Material.Snow,
				capMat = Enum.Material.Snow,
				peaks = {
					{ dOff = -18, r = 345, y = 26, rad = 42 },
					{ dOff = -5, r = 368, y = 56, rad = 50 },
					{ dOff = 7, r = 360, y = 72, rad = 48 },
					{ dOff = 19, r = 346, y = 34, rad = 40 },
				},
			},
			-- Verdant Dome (22.5°): Emerald Highland Cliffs & Sparkling Waterfall Lake
			{
				deg = 22.5,
				baseMat = Enum.Material.Rock,
				peakMat = Enum.Material.Grass,
				capMat = Enum.Material.LeafyGrass,
				peaks = {
					{ dOff = -17, r = 346, y = 22, rad = 44 },
					{ dOff = -4, r = 362, y = 48, rad = 52 },
					{ dOff = 8, r = 356, y = 62, rad = 48 },
					{ dOff = 18, r = 344, y = 28, rad = 40 },
				},
			},
			-- Void Caldera (157.5°): Dramatic Obsidian Volcanic Ridge & CrackedLava Core
			{
				deg = 157.5,
				baseMat = Enum.Material.Basalt,
				peakMat = Enum.Material.Rock,
				capMat = Enum.Material.CrackedLava,
				peaks = {
					{ dOff = -16, r = 348, y = 28, rad = 44 },
					{ dOff = -3, r = 368, y = 64, rad = 54 },
					{ dOff = 9, r = 358, y = 50, rad = 46 },
					{ dOff = 20, r = 345, y = 26, rad = 38 },
				},
			},
		}

		for _, mr in ipairs(mountainRanges) do
			for _, pk in ipairs(mr.peaks) do
				local a = math.rad(mr.deg + pk.dOff)
				local px = math.cos(a) * pk.r
				local pz = math.sin(a) * pk.r
				-- Wide grounded base
				terrain:FillBall(Vector3.new(px, -8, pz), pk.rad * 1.18, mr.baseMat)
				-- Mid peak mass
				terrain:FillBall(Vector3.new(px, pk.y * 0.52, pz), pk.rad * 0.86, mr.peakMat)
				-- Sculpted summit cap
				terrain:FillBall(Vector3.new(px, pk.y, pz), pk.rad * 0.48, mr.capMat)
				ops += 3
			end
		end

		-- 4 Scenic Outer Archipelago Atolls at diagonal horizons (45°/135°/225°/315°)
		local atolls = {
			{ deg = 67.5, r = 315, mat = Enum.Material.Grass, h = 16, rad = 32 },
			{ deg = 112.5, r = 320, mat = Enum.Material.LeafyGrass, h = 22, rad = 36 },
			{ deg = 247.5, r = 316, mat = Enum.Material.Grass, h = 18, rad = 34 },
			{ deg = 292.5, r = 322, mat = Enum.Material.Sandstone, h = 24, rad = 34 },
		}
		for _, at in ipairs(atolls) do
			local p = polarPos(at.deg, at.r, -6)
			terrain:FillBall(p, at.rad, Enum.Material.Sand)
			terrain:FillBall(Vector3.new(p.X, at.h * 0.45, p.Z), at.rad * 0.72, at.mat)
			ops += 2
		end

		lastStats.TerrainOps = ops

		-- Remove any stale generated Clouds before creating crisp sunlit volumetric sky clouds
		local oldClouds = terrain:FindFirstChild("SS27_SkyClouds")
		if oldClouds then
			oldClouds:Destroy()
		end
		local clouds = Instance.new("Clouds")
		clouds.Name = "SS27_SkyClouds"
		clouds.Cover = 0.46
		clouds.Density = 0.54
		clouds.Color = Color3.fromRGB(255, 252, 246)
		clouds.Parent = terrain
		lastStats.HasClouds = true
	end)
	if not ok then
		lastStats.HasClouds = false
	end
end

-- =========================================================================
-- 2) Stylized Non-Blocky Biome Tree Builders (Ball Foliage = ZERO Z-Fighting!)
-- =========================================================================

local function buildStylizedTree(
	parent: Instance,
	name: string,
	pos: Vector3,
	style: "meadow" | "sakura" | "palm" | "pine" | "willow" | "void",
	scale: number,
	yawDeg: number
)
	if not inIslandBounds(pos, 8) then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent

	local baseCF = CFrame.new(pos) * CFrame.Angles(0, math.rad(yawDeg), 0)

	if style == "meadow" or style == "sakura" then
		local trunkH = 7.4 * scale
		local trunkR = 0.78 * scale
		local barkCol = Color3.fromRGB(118, 82, 54)
		-- Root mound (rounded Ball resting snugly on grass)
		makeBall(
			folder,
			"RootMound",
			3.1 * scale,
			pos + Vector3.new(0, 0.35 * scale, 0),
			barkCol,
			Enum.Material.Wood,
			false,
			false,
			Vector3.new(1.15, 0.42, 1.15)
		)
		-- Trunk cylinder starting strictly at ground Y
		makeCyl(
			folder,
			"Trunk",
			trunkR,
			trunkH,
			baseCF * CFrame.new(0, trunkH * 0.5, 0),
			barkCol,
			Enum.Material.Wood,
			true,
			true
		)
		local cDeep = if style == "sakura" then Color3.fromRGB(228, 126, 162) else Color3.fromRGB(52, 146, 84)
		local cMid = if style == "sakura" then Color3.fromRGB(248, 166, 198) else Color3.fromRGB(84, 188, 102)
		local cHi = if style == "sakura" then Color3.fromRGB(255, 212, 228) else Color3.fromRGB(134, 218, 118)
		local topY = pos.Y + trunkH
		makeBall(
			folder,
			"CanopyCore",
			6.8 * scale,
			Vector3.new(pos.X, topY + 1.8 * scale, pos.Z),
			cDeep,
			Enum.Material.LeafyGrass,
			false,
			true,
			Vector3.new(1.12, 0.90, 1.12)
		)
		makeBall(
			folder,
			"CanopyL",
			5.2 * scale,
			(baseCF * CFrame.new(-2.8 * scale, trunkH + 1.1 * scale, 0.9 * scale)).Position,
			cMid,
			Enum.Material.LeafyGrass,
			false,
			false
		)
		makeBall(
			folder,
			"CanopyR",
			5.0 * scale,
			(baseCF * CFrame.new(2.7 * scale, trunkH + 1.4 * scale, -0.8 * scale)).Position,
			cMid,
			Enum.Material.LeafyGrass,
			false,
			false
		)
		makeBall(
			folder,
			"CanopyF",
			4.6 * scale,
			(baseCF * CFrame.new(0.4 * scale, trunkH + 0.9 * scale, 2.7 * scale)).Position,
			cMid,
			Enum.Material.LeafyGrass,
			false,
			false
		)
		makeBall(
			folder,
			"CanopyB",
			4.5 * scale,
			(baseCF * CFrame.new(-0.5 * scale, trunkH + 1.5 * scale, -2.6 * scale)).Position,
			cDeep,
			Enum.Material.LeafyGrass,
			false,
			false
		)
		makeBall(
			folder,
			"CanopyCrown",
			4.8 * scale,
			(baseCF * CFrame.new(0.4 * scale, trunkH + 3.9 * scale, 0.4 * scale)).Position,
			cHi,
			Enum.Material.LeafyGrass,
			false,
			false,
			Vector3.new(1.08, 0.85, 1.08)
		)
		-- Tiny blossom / sunlit fruit accents
		local blCol = if style == "sakura"
			then Color3.fromRGB(255, 244, 248)
			else Color3.fromRGB(248, 212, 74)
		makeBall(
			folder,
			"Accent1",
			0.95 * scale,
			(baseCF * CFrame.new(-3.2 * scale, trunkH + 1.9 * scale, 2.2 * scale)).Position,
			blCol,
			Enum.Material.SmoothPlastic,
			false,
			false
		)
		makeBall(
			folder,
			"Accent2",
			0.85 * scale,
			(baseCF * CFrame.new(3.0 * scale, trunkH + 2.2 * scale, 1.4 * scale)).Position,
			blCol,
			Enum.Material.SmoothPlastic,
			false,
			false
		)
	elseif style == "palm" then
		-- Slender desert oasis palm with slightly flared base + radiating arched fronds
		local trunkH = 10.6 * scale
		makeBall(
			folder,
			"SandMound",
			3.4 * scale,
			pos + Vector3.new(0, 0.30 * scale, 0),
			Color3.fromRGB(224, 182, 112),
			Enum.Material.Sand,
			false,
			false,
			Vector3.new(1.2, 0.36, 1.2)
		)
		makeCyl(
			folder,
			"Trunk",
			0.62 * scale,
			trunkH,
			baseCF * CFrame.new(0, trunkH * 0.5, 0),
			Color3.fromRGB(142, 98, 56),
			Enum.Material.WoodPlanks,
			true,
			true
		)
		local crownY = pos.Y + trunkH
		for k = 0, 5 do
			local a = math.rad(yawDeg + k * 60)
			local dx, dz = math.cos(a), math.sin(a)
			local fCol = if k % 2 == 0 then Color3.fromRGB(76, 178, 88) else Color3.fromRGB(118, 204, 96)
			makeBall(
				folder,
				`Frond_{k}`,
				4.6 * scale,
				Vector3.new(pos.X + dx * 3.1 * scale, crownY + 0.5 * scale, pos.Z + dz * 3.1 * scale),
				fCol,
				Enum.Material.Grass,
				false,
				true,
				Vector3.new(1.25, 0.28, 1.25)
			)
		end
		makeBall(
			folder,
			"CrownCenter",
			2.4 * scale,
			Vector3.new(pos.X, crownY + 1.2 * scale, pos.Z),
			Color3.fromRGB(128, 212, 102),
			Enum.Material.Grass,
			false,
			false
		)
		for c = 0, 2 do
			local a = math.rad(c * 120 + yawDeg)
			makeBall(
				folder,
				`Coconut_{c}`,
				0.92 * scale,
				Vector3.new(
					pos.X + math.cos(a) * 0.9 * scale,
					crownY - 0.45 * scale,
					pos.Z + math.sin(a) * 0.9 * scale
				),
				Color3.fromRGB(132, 84, 38),
				Enum.Material.Wood,
				false,
				false
			)
		end
	elseif style == "pine" then
		-- Frosted alpine pine with tiered emerald-teal spruce & powder-snow cushions
		local trunkH = 3.8 * scale
		makeCyl(
			folder,
			"Trunk",
			0.68 * scale,
			trunkH,
			baseCF * CFrame.new(0, trunkH * 0.5, 0),
			Color3.fromRGB(98, 72, 54),
			Enum.Material.Wood,
			true,
			true
		)
		local tiers = {
			{ y = 4.6, d = 6.8, col = Color3.fromRGB(48, 114, 112) },
			{ y = 5.8, d = 5.6, col = Color3.fromRGB(232, 246, 255) },
			{ y = 7.4, d = 5.2, col = Color3.fromRGB(58, 132, 128) },
			{ y = 8.5, d = 4.2, col = Color3.fromRGB(236, 248, 255) },
			{ y = 10.0, d = 3.6, col = Color3.fromRGB(68, 146, 140) },
			{ y = 11.2, d = 2.6, col = Color3.fromRGB(242, 250, 255) },
		}
		for ti, t in ipairs(tiers) do
			local mat = if ti % 2 == 0 then Enum.Material.Snow else Enum.Material.LeafyGrass
			makeBall(
				folder,
				`PineTier_{ti}`,
				t.d * scale,
				Vector3.new(pos.X, pos.Y + t.y * scale, pos.Z),
				t.col,
				mat,
				false,
				ti == 1,
				Vector3.new(1.15, 0.56, 1.15)
			)
		end
	elseif style == "willow" then
		-- Giant fantasy emerald-jade tree with luminous aqua canopy highlights
		local trunkH = 9.4 * scale
		makeBall(
			folder,
			"MossRoot",
			4.2 * scale,
			pos + Vector3.new(0, 0.4 * scale, 0),
			Color3.fromRGB(64, 148, 86),
			Enum.Material.LeafyGrass,
			false,
			false,
			Vector3.new(1.2, 0.4, 1.2)
		)
		makeCyl(
			folder,
			"Trunk",
			1.05 * scale,
			trunkH,
			baseCF * CFrame.new(0, trunkH * 0.5, 0),
			Color3.fromRGB(94, 72, 52),
			Enum.Material.Wood,
			true,
			true
		)
		local cols =
			{ Color3.fromRGB(42, 152, 108), Color3.fromRGB(62, 198, 142), Color3.fromRGB(112, 228, 168) }
		makeBall(
			folder,
			"CanopyMain",
			8.8 * scale,
			Vector3.new(pos.X, pos.Y + trunkH + 2.2 * scale, pos.Z),
			cols[1],
			Enum.Material.LeafyGrass,
			false,
			true,
			Vector3.new(1.25, 0.78, 1.25)
		)
		for k = 0, 4 do
			local a = math.rad(yawDeg + k * 72)
			local c = cols[(k % 2) + 2]
			makeBall(
				folder,
				`WillowPuff_{k}`,
				5.4 * scale,
				Vector3.new(
					pos.X + math.cos(a) * 4.2 * scale,
					pos.Y + trunkH + 1.0 * scale,
					pos.Z + math.sin(a) * 4.2 * scale
				),
				c,
				Enum.Material.LeafyGrass,
				false,
				false,
				Vector3.new(1.0, 0.86, 1.0)
			)
			-- Hanging blossom orb (zero Neon — pure smooth jewel!)
			makeBall(
				folder,
				`WillowDrop_{k}`,
				1.0 * scale,
				Vector3.new(
					pos.X + math.cos(a) * 4.8 * scale,
					pos.Y + trunkH - 1.8 * scale,
					pos.Z + math.sin(a) * 4.8 * scale
				),
				Color3.fromRGB(148, 246, 206),
				Enum.Material.SmoothPlastic,
				false,
				false
			)
		end
	elseif style == "void" then
		-- Stylized basalt trunk topped by layered amethyst/orchid crystal-cloud orbs
		local trunkH = 8.0 * scale
		makeBall(
			folder,
			"BasaltBase",
			3.4 * scale,
			pos + Vector3.new(0, 0.35 * scale, 0),
			Color3.fromRGB(54, 42, 76),
			Enum.Material.Basalt,
			false,
			false,
			Vector3.new(1.15, 0.42, 1.15)
		)
		makeCyl(
			folder,
			"Trunk",
			0.78 * scale,
			trunkH,
			baseCF * CFrame.new(0, trunkH * 0.5, 0),
			Color3.fromRGB(56, 44, 82),
			Enum.Material.Basalt,
			true,
			true
		)
		makeBall(
			folder,
			"VoidCrown",
			6.2 * scale,
			Vector3.new(pos.X, pos.Y + trunkH + 1.9 * scale, pos.Z),
			Color3.fromRGB(108, 62, 168),
			Enum.Material.Granite,
			false,
			true
		)
		makeBall(
			folder,
			"VoidL",
			4.4 * scale,
			(baseCF * CFrame.new(-2.8 * scale, trunkH + 1.2 * scale, 1.0 * scale)).Position,
			Color3.fromRGB(158, 86, 224),
			Enum.Material.SmoothPlastic,
			false,
			false
		)
		makeBall(
			folder,
			"VoidR",
			4.2 * scale,
			(baseCF * CFrame.new(2.7 * scale, trunkH + 1.5 * scale, -0.9 * scale)).Position,
			Color3.fromRGB(178, 98, 238),
			Enum.Material.SmoothPlastic,
			false,
			false
		)
		makeBall(
			folder,
			"VoidHi",
			3.4 * scale,
			(baseCF * CFrame.new(0.2 * scale, trunkH + 4.3 * scale, 0.2 * scale)).Position,
			Color3.fromRGB(224, 152, 252),
			Enum.Material.SmoothPlastic,
			false,
			false
		)
	end

	lastStats.TreesBuilt += 1
end

local function buildGiantMushroom(
	parent: Instance,
	name: string,
	pos: Vector3,
	scale: number,
	capColor: Color3
)
	if not inIslandBounds(pos, 6) then
		return
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	local stemH = 5.4 * scale
	makeCyl(
		f,
		"Stem",
		0.95 * scale,
		stemH,
		CFrame.new(pos.X, pos.Y + stemH * 0.5, pos.Z),
		Color3.fromRGB(238, 228, 206),
		Enum.Material.SmoothPlastic,
		true,
		true
	)
	makeBall(
		f,
		"Cap",
		7.4 * scale,
		Vector3.new(pos.X, pos.Y + stemH + 0.8 * scale, pos.Z),
		capColor,
		Enum.Material.SmoothPlastic,
		false,
		true,
		Vector3.new(1.15, 0.48, 1.15)
	)
	for i = 0, 4 do
		local a = math.rad(i * 72 + 18)
		makeBall(
			f,
			`Spot_{i}`,
			1.25 * scale,
			Vector3.new(
				pos.X + math.cos(a) * 2.5 * scale,
				pos.Y + stemH + 1.95 * scale,
				pos.Z + math.sin(a) * 2.5 * scale
			),
			Color3.fromRGB(252, 248, 238),
			Enum.Material.SmoothPlastic,
			false,
			false,
			Vector3.new(1.0, 0.45, 1.0)
		)
	end
	lastStats.TreesBuilt += 1
end

local function buildFlowerbed(
	parent: Instance,
	name: string,
	pos: Vector3,
	scale: number,
	blossomA: Color3,
	blossomB: Color3
)
	if not inIslandBounds(pos, 4) then
		return
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	makeBall(
		f,
		"BushC",
		3.1 * scale,
		pos + Vector3.new(0, 0.65 * scale, 0),
		Color3.fromRGB(64, 174, 92),
		Enum.Material.LeafyGrass,
		false,
		false,
		Vector3.new(1.25, 0.58, 1.15)
	)
	makeBall(
		f,
		"BushL",
		2.3 * scale,
		pos + Vector3.new(-1.6 * scale, 0.48 * scale, 0.6 * scale),
		Color3.fromRGB(82, 192, 104),
		Enum.Material.LeafyGrass,
		false,
		false,
		Vector3.new(1.15, 0.56, 1.1)
	)
	makeBall(
		f,
		"BushR",
		2.2 * scale,
		pos + Vector3.new(1.5 * scale, 0.48 * scale, -0.5 * scale),
		Color3.fromRGB(54, 158, 84),
		Enum.Material.LeafyGrass,
		false,
		false,
		Vector3.new(1.15, 0.56, 1.1)
	)
	local blossoms = {
		{ x = -0.8, y = 1.38, z = 0.4, c = blossomA },
		{ x = 0.6, y = 1.46, z = -0.3, c = blossomB },
		{ x = -1.7, y = 1.02, z = 0.7, c = blossomB },
		{ x = 1.6, y = 1.00, z = -0.4, c = blossomA },
		{ x = 0.1, y = 1.35, z = 0.9, c = Color3.fromRGB(255, 246, 214) },
	}
	for i, bl in ipairs(blossoms) do
		makeBall(
			f,
			`Flower_{i}`,
			0.72 * scale,
			pos + Vector3.new(bl.x * scale, bl.y * scale, bl.z * scale),
			bl.c,
			Enum.Material.SmoothPlastic,
			false,
			false
		)
	end
	lastStats.FlowerbedsBuilt += 1
end

local function buildBoulderCluster(
	parent: Instance,
	name: string,
	pos: Vector3,
	scale: number,
	colA: Color3,
	colB: Color3,
	mat: Enum.Material
)
	if not inIslandBounds(pos, 6) then
		return
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	makeBall(
		f,
		"RockMain",
		5.2 * scale,
		pos + Vector3.new(0, 1.25 * scale, 0),
		colA,
		mat,
		false,
		true,
		Vector3.new(1.22, 0.68, 1.05)
	)
	makeBall(
		f,
		"RockSub1",
		3.4 * scale,
		pos + Vector3.new(2.6 * scale, 0.82 * scale, 1.1 * scale),
		colB,
		mat,
		false,
		false,
		Vector3.new(1.12, 0.64, 0.98)
	)
	makeBall(
		f,
		"RockSub2",
		2.7 * scale,
		pos + Vector3.new(-2.1 * scale, 0.65 * scale, -1.2 * scale),
		colA,
		mat,
		false,
		false,
		Vector3.new(1.05, 0.62, 1.12)
	)
	lastStats.BouldersBuilt += 1
end

local function buildCrystalCluster(
	parent: Instance,
	name: string,
	pos: Vector3,
	scale: number,
	colMain: Color3,
	colTip: Color3,
	baseMat: Enum.Material
)
	if not inIslandBounds(pos, 5) then
		return
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	makeBall(
		f,
		"GeodeBase",
		4.2 * scale,
		pos + Vector3.new(0, 0.6 * scale, 0),
		colMain,
		baseMat,
		false,
		false,
		Vector3.new(1.2, 0.42, 1.15)
	)
	-- Faceted elongated sphere-crystals (PartType.Ball with tall meshScale -> zero Z-fighting!)
	makeBall(
		f,
		"ShardCenter",
		2.2 * scale,
		pos + Vector3.new(0, 3.8 * scale, 0),
		colTip,
		Enum.Material.Ice,
		false,
		true,
		Vector3.new(0.75, 2.8, 0.75)
	)
	makeBall(
		f,
		"ShardA",
		1.7 * scale,
		pos + Vector3.new(1.7 * scale, 2.4 * scale, 0.6 * scale),
		colMain,
		Enum.Material.Ice,
		false,
		false,
		Vector3.new(0.72, 2.1, 0.72)
	)
	makeBall(
		f,
		"ShardB",
		1.5 * scale,
		pos + Vector3.new(-1.5 * scale, 2.1 * scale, -0.7 * scale),
		colTip,
		Enum.Material.Ice,
		false,
		false,
		Vector3.new(0.68, 1.9, 0.68)
	)
	lastStats.CrystalsBuilt += 1
end

-- =========================================================================
-- 3) Stylized Wrought-Iron Streetlamp & Cozy Park Bench (Strict non-overlap)
-- =========================================================================
local function buildStreetlamp(parent: Instance, name: string, cf: CFrame)
	if not inIslandBounds(cf.Position, 3) then
		return
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	-- Pedestal [0.00, 1.10]
	makeCyl(
		f,
		"Base",
		0.68,
		1.10,
		cf * CFrame.new(0, 0.55, 0),
		Color3.fromRGB(196, 192, 180),
		Enum.Material.Limestone,
		true,
		false
	)
	-- Fluted pole [1.10, 8.90]
	makeCyl(
		f,
		"Pole",
		0.24,
		7.80,
		cf * CFrame.new(0, 1.10 + 3.90, 0),
		Color3.fromRGB(54, 66, 92),
		Enum.Material.Metal,
		true,
		true
	)
	-- Brass collar [8.90, 9.34]
	makeCyl(
		f,
		"Collar",
		0.42,
		0.44,
		cf * CFrame.new(0, 8.90 + 0.22, 0),
		Color3.fromRGB(238, 192, 68),
		Enum.Material.Metal,
		false,
		false
	)
	-- Cross arm projecting toward road (+Z or +X) [9.34, 9.64]
	makeBox(
		f,
		"Arm",
		Vector3.new(0.24, 0.30, 2.10),
		cf * CFrame.new(0, 9.34 + 0.15, 0.85),
		Color3.fromRGB(54, 66, 92),
		Enum.Material.Metal,
		false,
		false
	)
	-- Warm golden frosted globe lantern (Ball, zero Neon!)
	makeBall(
		f,
		"Globe",
		1.35,
		(cf * CFrame.new(0, 8.68, 1.72)).Position,
		Color3.fromRGB(255, 232, 146),
		Enum.Material.SmoothPlastic,
		false,
		false
	)
	-- Roof cap on globe
	makeBall(
		f,
		"LanternCap",
		1.62,
		(cf * CFrame.new(0, 9.38, 1.72)).Position,
		Color3.fromRGB(54, 66, 92),
		Enum.Material.Metal,
		false,
		false,
		Vector3.new(1.0, 0.35, 1.0)
	)
	lastStats.StreetlampsBuilt += 1
end

local function buildCozyBench(parent: Instance, name: string, cf: CFrame)
	if not inIslandBounds(cf.Position, 4) then
		return
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	-- Twin iron legs [0.00, 1.10]
	makeBox(
		f,
		"LegL",
		Vector3.new(0.42, 1.10, 1.50),
		cf * CFrame.new(-2.1, 0.55, 0),
		Color3.fromRGB(56, 68, 94),
		Enum.Material.Metal,
		true,
		false
	)
	makeBox(
		f,
		"LegR",
		Vector3.new(0.42, 1.10, 1.50),
		cf * CFrame.new(2.1, 0.55, 0),
		Color3.fromRGB(56, 68, 94),
		Enum.Material.Metal,
		true,
		false
	)
	-- Warm timber seat [1.10, 1.44]
	makeBox(
		f,
		"Seat",
		Vector3.new(5.4, 0.34, 1.70),
		cf * CFrame.new(0, 1.10 + 0.17, 0),
		Color3.fromRGB(168, 118, 72),
		Enum.Material.WoodPlanks,
		true,
		true
	)
	-- Backrest mounted strictly behind and above seat [1.44, 2.74]
	makeBox(
		f,
		"Back",
		Vector3.new(5.4, 1.30, 0.34),
		cf * CFrame.new(0, 1.44 + 0.65, -0.68),
		Color3.fromRGB(154, 106, 64),
		Enum.Material.WoodPlanks,
		true,
		false
	)
end

-- =========================================================================
-- 4) Sparkling Decorative Pond + Arched Timber Bridge
-- =========================================================================
local function buildDecorativePond(
	parent: Instance,
	name: string,
	center: Vector3,
	radius: number,
	waterCol: Color3,
	rimCol: Color3,
	rimMat: Enum.Material,
	withLilies: boolean,
	withBridge: boolean,
	bridgeYawDeg: number
)
	if not inIslandBounds(center, radius + 3) then
		return
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent

	-- Grounded serene turquoise water disc: Y in [0.00, 0.34] (well clear of 0.14 threshold vs MainIslandSlab 0.00!)
	makeCyl(
		f,
		"WaterDisc",
		radius,
		0.34,
		CFrame.new(center.X, 0.17, center.Z),
		waterCol,
		Enum.Material.Ice,
		false,
		false
	)

	-- Organic cobblestone / glacier / basalt river-rock rim made of rounded Balls (0 flat faces!)
	local count = math.max(12, math.floor(radius * 1.65))
	for i = 0, count - 1 do
		local a = (i / count) * math.pi * 2
		local rx = center.X + math.cos(a) * (radius + 0.25)
		local rz = center.Z + math.sin(a) * (radius + 0.25)
		local d = if i % 2 == 0 then 2.65 else 2.05
		makeBall(
			f,
			`RimRock_{i}`,
			d,
			Vector3.new(rx, 0.42, rz),
			rimCol,
			rimMat,
			false,
			false,
			Vector3.new(1.15, 0.56, 1.05)
		)
	end

	if withLilies then
		local lils = {
			{ x = -radius * 0.42, z = radius * 0.28, d = 2.4, flower = true },
			{ x = radius * 0.38, z = -radius * 0.32, d = 2.1, flower = true },
			{ x = radius * 0.12, z = radius * 0.48, d = 1.9, flower = false },
			{ x = -radius * 0.26, z = -radius * 0.44, d = 2.2, flower = true },
		}
		for li, l in ipairs(lils) do
			makeBall(
				f,
				`LilyPad_{li}`,
				l.d,
				Vector3.new(center.X + l.x, 0.38, center.Z + l.z),
				Color3.fromRGB(68, 186, 98),
				Enum.Material.LeafyGrass,
				false,
				false,
				Vector3.new(1.0, 0.14, 1.0)
			)
			if l.flower then
				makeBall(
					f,
					`Lotus_{li}`,
					0.78,
					Vector3.new(center.X + l.x, 0.62, center.Z + l.z),
					Color3.fromRGB(252, 168, 206),
					Enum.Material.SmoothPlastic,
					false,
					false
				)
			end
		end
	end

	if withBridge then
		-- Stepped arched storybook wooden bridge cleanly clearing water disc (topY >= 0.78)!
		local bCF = CFrame.new(center.X, 0, center.Z) * CFrame.Angles(0, math.rad(bridgeYawDeg), 0)
		local span = radius * 2.15
		local steps = 5
		local segLen = (span / steps) - 0.18
		for s = 1, steps do
			local u = ((s - 1) / (steps - 1)) * 2 - 1 -- -1..1
			local z = u * (span * 0.40)
			local archLift = (1 - u * u) * 1.45
			local deckTop = 0.88 + archLift
			local deckH = 0.34
			makeBox(
				f,
				`BridgeDeck_{s}`,
				Vector3.new(4.4, deckH, segLen),
				bCF * CFrame.new(0, deckTop - deckH * 0.5, z),
				Color3.fromRGB(166, 118, 70),
				Enum.Material.WoodPlanks,
				true,
				true
			)
			for _, side in ipairs({ -2.42, 2.42 }) do
				makeBox(
					f,
					`BridgePost_{s}_{if side < 0 then "L" else "R"}`,
					Vector3.new(0.36, 2.10, 0.36),
					bCF * CFrame.new(side, deckTop + 1.05, z),
					Color3.fromRGB(132, 92, 56),
					Enum.Material.Wood,
					true,
					false
				)
				makeBall(
					f,
					`BridgeFinial_{s}_{if side < 0 then "L" else "R"}`,
					0.56,
					(bCF * CFrame.new(side, deckTop + 2.26, z)).Position,
					Color3.fromRGB(242, 198, 74),
					Enum.Material.Metal,
					false,
					false
				)
			end
		end
		lastStats.BridgesBuilt += 1
	end

	lastStats.PondsBuilt += 1
end

-- =========================================================================
-- 5) Cozy Pitched-Roof Stylized Building (Real WedgePart Sloped Roof!)
-- =========================================================================
local function buildCozyStylizedBuilding(
	parent: Instance,
	name: string,
	cf: CFrame,
	title: string,
	subtitle: string,
	wallCol: Color3,
	roofCol: Color3,
	accentCol: Color3,
	roofMat: Enum.Material
)
	if not inIslandBounds(cf.Position, 16) then
		return
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent

	-- Stepped stone foundation [0.00, 0.90]
	makeBox(
		f,
		"Foundation",
		Vector3.new(20.0, 0.90, 15.0),
		cf * CFrame.new(0, 0.45, 0),
		Color3.fromRGB(194, 188, 174),
		Enum.Material.Cobblestone,
		true,
		true
	)
	-- Front entrance step [0.00, 0.45] strictly in front of Foundation (Z = -7.5..-9.6)
	makeBox(
		f,
		"FrontStep",
		Vector3.new(6.8, 0.45, 2.0),
		cf * CFrame.new(0, 0.225, -8.55),
		Color3.fromRGB(214, 208, 196),
		Enum.Material.Limestone,
		true,
		false
	)

	-- Main cottage/boutique walls [0.90, 10.10]
	makeBox(
		f,
		"MainBody",
		Vector3.new(17.6, 9.20, 12.2),
		cf * CFrame.new(0, 0.90 + 4.60, 0),
		wallCol,
		Enum.Material.Plaster,
		true,
		true
	)

	-- 4 Corner timber pilasters strictly outside MainBody (±9.05, ±6.35) [0.90, 10.10]
	for _, sx in ipairs({ -9.15, 9.15 }) do
		for _, sz in ipairs({ -6.45, 6.45 }) do
			makeBox(
				f,
				`CornerTrim_{if sx < 0 then "L" else "R"}_{if sz < 0 then "F" else "B"}`,
				Vector3.new(0.68, 8.95, 0.68),
				cf * CFrame.new(sx, 0.90 + 4.475, sz),
				Color3.fromRGB(122, 86, 56),
				Enum.Material.Wood,
				true,
				false
			)
		end
	end

	-- Roof cornice molding [10.10, 10.75]
	makeBox(
		f,
		"RoofCornice",
		Vector3.new(20.4, 0.65, 14.8),
		cf * CFrame.new(0, 10.10 + 0.325, 0),
		Color3.fromRGB(244, 240, 232),
		Enum.Material.Marble,
		true,
		false
	)

	-- TRUE SLOPED GABLE ROOF built from 2 opposite WedgeParts meeting cleanly along ridge X=0 [10.75, 16.55]!
	makeWedge(
		f,
		"RoofSlopeF",
		Vector3.new(20.8, 5.80, 7.6),
		cf * CFrame.new(0, 10.75 + 2.90, -3.82),
		roofCol,
		roofMat,
		true,
		true
	)
	makeWedge(
		f,
		"RoofSlopeB",
		Vector3.new(20.8, 5.80, 7.6),
		cf * CFrame.new(0, 10.75 + 2.90, 3.82) * CFrame.Angles(0, math.pi, 0),
		roofCol,
		roofMat,
		true,
		true
	)
	-- Ridge beam finial cap [16.55, 17.15]
	makeBox(
		f,
		"RidgeCap",
		Vector3.new(21.2, 0.60, 0.90),
		cf * CFrame.new(0, 16.55 + 0.30, 0),
		accentCol,
		Enum.Material.Metal,
		false,
		false
	)

	-- Cozy stone chimney rising strictly behind back slope top? Put on left gable ridge edge cleanly above slope!
	makeBox(
		f,
		"Chimney",
		Vector3.new(2.1, 3.2, 2.1),
		cf * CFrame.new(6.8, 17.15 + 1.60, 0),
		Color3.fromRGB(168, 160, 152),
		Enum.Material.Brick,
		false,
		true
	)
	makeBox(
		f,
		"ChimneyCap",
		Vector3.new(2.6, 0.36, 2.6),
		cf * CFrame.new(6.8, 20.35 + 0.18, 0),
		Color3.fromRGB(78, 86, 102),
		Enum.Material.Slate,
		false,
		false
	)

	-- Warm recessed wooden doorway frame on front face (Z = -6.10 -> mounted at Z = -6.36, disjoint!)
	makeBox(
		f,
		"DoorFrame",
		Vector3.new(4.2, 5.6, 0.42),
		cf * CFrame.new(0, 0.90 + 2.80, -6.36),
		Color3.fromRGB(116, 78, 48),
		Enum.Material.Wood,
		false,
		false
	)
	makeBox(
		f,
		"DoorAwning",
		Vector3.new(5.6, 0.46, 2.10),
		cf * CFrame.new(0, 6.72, -7.20),
		accentCol,
		Enum.Material.Fabric,
		false,
		true
	)

	-- Two flanking front sunlit windows with warm shutters (no Glass material — SmoothPlastic bright sky reflection!)
	for _, wx in ipairs({ -5.4, 5.4 }) do
		local side = if wx < 0 then "L" else "R"
		makeBox(
			f,
			`Window_{side}`,
			Vector3.new(2.8, 2.6, 0.34),
			cf * CFrame.new(wx, 5.2, -6.32),
			Color3.fromRGB(186, 232, 250),
			Enum.Material.SmoothPlastic,
			false,
			false
		)
		makeBox(
			f,
			`WindowSill_{side}`,
			Vector3.new(3.4, 0.36, 0.68),
			cf * CFrame.new(wx, 3.68, -6.48),
			Color3.fromRGB(238, 234, 224),
			Enum.Material.Limestone,
			false,
			false
		)
		makeBall(
			f,
			`WindowBush_{side}`,
			1.35,
			(cf * CFrame.new(wx, 4.18, -6.68)).Position,
			Color3.fromRGB(76, 186, 102),
			Enum.Material.LeafyGrass,
			false,
			false,
			Vector3.new(1.8, 0.52, 0.65)
		)
		makeBall(
			f,
			`WindowBloom_{side}`,
			0.55,
			(cf * CFrame.new(wx + 0.45, 4.45, -6.72)).Position,
			accentCol,
			Enum.Material.SmoothPlastic,
			false,
			false
		)
	end

	-- Readable shop signboard cleanly above door awning [7.45, 9.65]
	local signBoard = makeBox(
		f,
		"ShopSignBoard",
		Vector3.new(8.8, 2.20, 0.42),
		cf * CFrame.new(0, 8.55, -6.40),
		Color3.fromRGB(36, 46, 70),
		Enum.Material.Wood,
		false,
		false
	)
	addShopSign(signBoard, Enum.NormalId.Front, title, subtitle, Color3.fromRGB(34, 46, 72), accentCol)

	-- Flanking porch flowers & golden lantern globes
	buildFlowerbed(
		f,
		"PorchFlowersL",
		(cf * CFrame.new(-7.4, 0, -9.2)).Position,
		0.95,
		accentCol,
		Color3.fromRGB(255, 214, 92)
	)
	buildFlowerbed(
		f,
		"PorchFlowersR",
		(cf * CFrame.new(7.4, 0, -9.2)).Position,
		0.95,
		Color3.fromRGB(252, 148, 178),
		accentCol
	)
	makeBall(
		f,
		"PorchLampL",
		0.78,
		(cf * CFrame.new(-2.8, 6.2, -6.8)).Position,
		Color3.fromRGB(255, 236, 158),
		Enum.Material.SmoothPlastic,
		false,
		false
	)
	makeBall(
		f,
		"PorchLampR",
		0.78,
		(cf * CFrame.new(2.8, 6.2, -6.8)).Position,
		Color3.fromRGB(255, 236, 158),
		Enum.Material.SmoothPlastic,
		false,
		false
	)

	lastStats.BuildingsBuilt += 1
end

-- =========================================================================
-- 6) Dedicated Biome Creature Habitats (1 per World!)
-- =========================================================================
local function buildHabitatNest(
	parent: Instance,
	name: string,
	center: Vector3,
	bedCol: Color3,
	bedMat: Enum.Material,
	ringCol: Color3,
	ringMat: Enum.Material,
	eggColA: Color3,
	eggColB: Color3,
	labelText: string
)
	if not inIslandBounds(center, 12) then
		return
	end
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent

	-- Soft circular nest pad [0.00, 0.42]
	makeCyl(f, "NestPad", 7.8, 0.42, CFrame.new(center.X, 0.21, center.Z), bedCol, bedMat, true, false)

	-- Rounded organic border ring of stones/moss (Balls = 0 Z-fighting!)
	for i = 0, 13 do
		local a = (i / 14) * math.pi * 2
		local rx = center.X + math.cos(a) * 8.1
		local rz = center.Z + math.sin(a) * 8.1
		makeBall(
			f,
			`NestStone_{i}`,
			if i % 2 == 0 then 2.8 else 2.2,
			Vector3.new(rx, 0.65, rz),
			ringCol,
			ringMat,
			false,
			false,
			Vector3.new(1.15, 0.62, 1.05)
		)
	end

	-- Stylized decorative habitat eggs resting inside the nest
	makeBall(
		f,
		"EggA",
		2.0,
		center + Vector3.new(-1.8, 1.35, 0.9),
		eggColA,
		Enum.Material.SmoothPlastic,
		false,
		true,
		Vector3.new(0.84, 1.18, 0.84)
	)
	makeBall(
		f,
		"EggB",
		1.7,
		center + Vector3.new(1.7, 1.18, -0.8),
		eggColB,
		Enum.Material.SmoothPlastic,
		false,
		true,
		Vector3.new(0.84, 1.18, 0.84)
	)
	makeBall(
		f,
		"EggC",
		1.4,
		center + Vector3.new(0.1, 1.02, 2.0),
		Color3.fromRGB(255, 248, 224),
		Enum.Material.SmoothPlastic,
		false,
		false,
		Vector3.new(0.84, 1.18, 0.84)
	)

	-- Cute wooden/stone habitat totem sign strictly outside nest ring
	local tPos = center + Vector3.new(0, 0, -10.8)
	local tCF = CFrame.lookAt(tPos, Vector3.new(0, 0, 0))
	makeCyl(
		f,
		"TotemPost",
		0.36,
		4.4,
		tCF * CFrame.new(0, 2.2, 0),
		Color3.fromRGB(122, 86, 56),
		Enum.Material.Wood,
		true,
		false
	)
	local board = makeBox(
		f,
		"TotemBoard",
		Vector3.new(5.8, 1.8, 0.36),
		tCF * CFrame.new(0, 4.4 + 0.90, 0),
		Color3.fromRGB(36, 48, 72),
		Enum.Material.Wood,
		false,
		false
	)
	addShopSign(
		board,
		Enum.NormalId.Front,
		labelText,
		"CREATURE HABITAT",
		Color3.fromRGB(32, 44, 68),
		eggColA
	)

	lastStats.HabitatsBuilt += 1
end

-- =========================================================================
-- 7) Grand Welcome Entry Pergola (First-Frame Sightline from LobbySpawn!)
-- =========================================================================
local function buildWelcomePergola(parent: Instance)
	-- LobbySpawn sits around (0, 0.50, 34..36) facing (0,0,0); build a graceful open archway at Z = 48.0?
	-- Wait: keep strictly inside NexusRing_1 (r=56, topY=0.50), clear of NexusRing_2 (r=27),
	-- Road_3 (90° -> Z = +57..110), LobbySpawn (0, 36), TutorialKiosk (126°? check) & Wayfinders (r=51.2)!
	-- Put 2 ceremonial blossom planter arch-columns framing Z = 29.5, X = ±8.5? NexusRing_2 ends at r=27!
	-- Radius of (±7.5, 29.5) = 30.4 -> cleanly on NexusRing_1 (r in [27..56], topY = 0.50)!
	local f = Instance.new("Folder")
	f.Name = "WelcomeEntryPergola"
	f.Parent = parent

	local baseY = 0.50
	local zPos = -32.0 -- Grand North Ceremonial Welcome Arch facing directly toward LobbySpawn across the center!
	for _, sx in ipairs({ -7.4, 7.4 }) do
		local side = if sx < 0 then "L" else "R"
		-- Carved ivory pedestal [0.50, 1.90]
		makeBox(
			f,
			`Pedestal_{side}`,
			Vector3.new(2.2, 1.40, 2.2),
			CFrame.new(sx, baseY + 0.70, zPos),
			Color3.fromRGB(238, 234, 224),
			Enum.Material.Marble,
			true,
			true
		)
		-- Fluted marble pillar [1.90, 11.10]
		makeCyl(
			f,
			`Column_{side}`,
			0.68,
			9.20,
			CFrame.new(sx, baseY + 1.40 + 4.60, zPos),
			Color3.fromRGB(246, 243, 236),
			Enum.Material.Marble,
			true,
			true
		)
		-- Golden capital [11.10, 11.75]
		makeBox(
			f,
			`Capital_{side}`,
			Vector3.new(2.3, 0.65, 2.3),
			CFrame.new(sx, baseY + 10.60 + 0.325, zPos),
			Color3.fromRGB(240, 194, 68),
			Enum.Material.Metal,
			false,
			false
		)
		-- Hanging warm lantern orb & side blossom bush
		makeBall(
			f,
			`Lantern_{side}`,
			1.18,
			Vector3.new(sx + (if sx < 0 then 1.35 else -1.35), baseY + 10.1, zPos),
			Color3.fromRGB(255, 234, 148),
			Enum.Material.SmoothPlastic,
			false,
			false
		)
		buildFlowerbed(
			f,
			`Planter_{side}`,
			Vector3.new(sx + (if sx < 0 then -2.6 else 2.6), baseY, zPos),
			0.78,
			Color3.fromRGB(252, 152, 186),
			Color3.fromRGB(255, 214, 78)
		)
	end
	-- Open overhead timber-and-marble beam [11.75, 13.05] spanning cleanly above players!
	local beam = makeBox(
		f,
		"PergolaHeader",
		Vector3.new(17.8, 1.30, 2.00),
		CFrame.new(0, baseY + 11.25 + 0.65, zPos),
		Color3.fromRGB(42, 56, 88),
		Enum.Material.Marble,
		false,
		true
	)
	addShopSign(
		beam,
		Enum.NormalId.Back,
		"★ STEAL & SURVIVE 2027 ★",
		"EXPLORE 5 WORLDS • COLLECT 100 CREATURES",
		Color3.fromRGB(32, 46, 78),
		Color3.fromRGB(248, 206, 74)
	)
	addShopSign(
		beam,
		Enum.NormalId.Front,
		"★ GRAND NEXUS PLAZA ★",
		"SHOPS • HABITATS • PORTALS • RAIDS",
		Color3.fromRGB(32, 46, 78),
		Color3.fromRGB(72, 218, 240)
	)
	-- Golden sloped crown ridge [13.05, 14.35]
	makeWedge(
		f,
		"CrownF",
		Vector3.new(18.4, 1.30, 1.15),
		CFrame.new(0, baseY + 12.55 + 0.65, zPos - 0.60),
		Color3.fromRGB(240, 194, 68),
		Enum.Material.Metal,
		false,
		false
	)
	makeWedge(
		f,
		"CrownB",
		Vector3.new(18.4, 1.30, 1.15),
		CFrame.new(0, baseY + 12.55 + 0.65, zPos + 0.60) * CFrame.Angles(0, math.pi, 0),
		Color3.fromRGB(240, 194, 68),
		Enum.Material.Metal,
		false,
		false
	)
end

-- =========================================================================
-- 8) Floating Stylized Sky Islands & Fluffy Multi-Puff Clouds (Y = 74..122)
-- =========================================================================
local function buildSkyAtmosphereProps(parent: Instance)
	local f = Instance.new("Folder")
	f.Name = "SkyIslandsAndClouds"
	f.Parent = parent

	-- 8 Fluffy multi-puff stylized cloud clusters ringing the high sky (pure Ball = zero overlap risk!)
	local cloudAngles = { 12, 58, 102, 148, 192, 238, 284, 330 }
	for i, deg in ipairs(cloudAngles) do
		local r = 135 + (i % 3) * 28
		local y = 84 + (i % 4) * 11
		local c = polarPos(deg, r, y)
		local col = Color3.fromRGB(254, 253, 250)
		makeBall(
			f,
			`Cloud_{i}_A`,
			18,
			c,
			col,
			Enum.Material.SmoothPlastic,
			false,
			false,
			Vector3.new(1.3, 0.62, 1.0)
		)
		makeBall(
			f,
			`Cloud_{i}_B`,
			14,
			c + Vector3.new(9, 1.5, 4),
			col,
			Enum.Material.SmoothPlastic,
			false,
			false,
			Vector3.new(1.2, 0.58, 1.0)
		)
		makeBall(
			f,
			`Cloud_{i}_C`,
			13,
			c + Vector3.new(-8.5, 1.0, -3.5),
			col,
			Enum.Material.SmoothPlastic,
			false,
			false,
			Vector3.new(1.15, 0.56, 1.0)
		)
		makeBall(
			f,
			`Cloud_{i}_D`,
			11,
			c + Vector3.new(1.5, 4.2, -1),
			col,
			Enum.Material.SmoothPlastic,
			false,
			false,
			Vector3.new(1.1, 0.62, 1.0)
		)
	end

	-- 4 Scenic Distant Floating Mini-Islands high above the 4 biome corners (Y = 64..78, inside 420x420!)
	local floaters = {
		{
			name = "VerdantSkyIsle",
			pos = Vector3.new(152, 66, 152),
			topCol = Color3.fromRGB(78, 188, 108),
			rockCol = Color3.fromRGB(132, 136, 140),
			accent = Color3.fromRGB(252, 158, 194),
		},
		{
			name = "VoidSkyIsle",
			pos = Vector3.new(-152, 72, 152),
			topCol = Color3.fromRGB(98, 62, 152),
			rockCol = Color3.fromRGB(56, 46, 78),
			accent = Color3.fromRGB(218, 136, 252),
		},
		{
			name = "CryoSkyIsle",
			pos = Vector3.new(-152, 68, -152),
			topCol = Color3.fromRGB(232, 246, 255),
			rockCol = Color3.fromRGB(122, 186, 224),
			accent = Color3.fromRGB(128, 232, 252),
		},
		{
			name = "SolarSkyIsle",
			pos = Vector3.new(152, 70, -152),
			topCol = Color3.fromRGB(236, 192, 118),
			rockCol = Color3.fromRGB(178, 128, 66),
			accent = Color3.fromRGB(252, 206, 68),
		},
	}
	for _, fl in ipairs(floaters) do
		makeBall(
			f,
			`{fl.name}_Rock`,
			18,
			fl.pos + Vector3.new(0, -4.5, 0),
			fl.rockCol,
			Enum.Material.Rock,
			false,
			false,
			Vector3.new(1.1, 0.92, 1.1)
		)
		makeBall(
			f,
			`{fl.name}_Top`,
			21,
			fl.pos + Vector3.new(0, 1.5, 0),
			fl.topCol,
			Enum.Material.Grass,
			false,
			false,
			Vector3.new(1.15, 0.34, 1.15)
		)
		makeBall(
			f,
			`{fl.name}_Canopy`,
			8.5,
			fl.pos + Vector3.new(2.5, 8.2, -1.5),
			fl.accent,
			Enum.Material.LeafyGrass,
			false,
			false
		)
		makeBall(
			f,
			`{fl.name}_Pebble`,
			4.8,
			fl.pos + Vector3.new(-6.0, -11.0, 4.5),
			fl.rockCol,
			Enum.Material.Rock,
			false,
			false
		)
	end
end

-- =========================================================================
-- Public Entry Point: Called automatically by WorldBuilder.Build(root)
-- =========================================================================
function WorldVisualRebuild.BuildAll(worldRoot: Folder): Folder
	local existing = worldRoot:FindFirstChild("WorldVisualRebuild_v3")
	if existing then
		existing:Destroy()
	end

	lastStats = {
		TotalParts = 0,
		TreesBuilt = 0,
		BuildingsBuilt = 0,
		HabitatsBuilt = 0,
		PondsBuilt = 0,
		BridgesBuilt = 0,
		StreetlampsBuilt = 0,
		FlowerbedsBuilt = 0,
		BouldersBuilt = 0,
		CrystalsBuilt = 0,
		TerrainOps = 0,
		HasClouds = false,
		WorldLandmarksRC5 = 0,
		AnimatedProps = 0,
		HiddenNooks = 0,
	}

	local folder = Instance.new("Folder")
	folder.Name = "WorldVisualRebuild_v3"
	folder.Parent = worldRoot

	-- 1. Surrounding sculpted Roblox Terrain (turquoise sea, beaches, 4 biome mountain ranges) + volumetric Clouds
	buildSurroundingTerrain()

	-- 2. Grand Welcome Entry Pergola facing spawn
	buildWelcomePergola(folder)

	-- 3. Boulevard Street Furniture along ALL 8 sunlit cobblestone roads (streetlamps + flowerbeds + benches!)
	local streetFolder = Instance.new("Folder")
	streetFolder.Name = "BoulevardFurniture"
	streetFolder.Parent = folder
	local flowerPalettes = {
		{ Color3.fromRGB(252, 146, 178), Color3.fromRGB(255, 214, 78) },
		{ Color3.fromRGB(114, 218, 248), Color3.fromRGB(255, 244, 186) },
		{ Color3.fromRGB(198, 146, 252), Color3.fromRGB(252, 168, 198) },
		{ Color3.fromRGB(255, 176, 86), Color3.fromRGB(255, 234, 118) },
	}
	for i = 0, 7 do
		local ang = (i / 8) * math.pi * 2
		local pal = flowerPalettes[(i % 4) + 1]
		for _, r in ipairs({ 63.2, 103.8 }) do
			local mid = Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
			local toward = Vector3.new(math.cos(ang) * (r - 10), 0, math.sin(ang) * (r - 10))
			local roadCF = CFrame.lookAt(mid, toward)
			-- Existing RoadLanterns sit at r=69.6/97.0 (X=±6.9); place ornate lamps cleanly at r=63.2/103.8 (X=±9.2)!
			buildStreetlamp(
				streetFolder,
				`Lamp_{i + 1}_{math.floor(r)}_L`,
				roadCF * CFrame.new(-9.2, 0, 0) * CFrame.Angles(0, math.rad(90), 0)
			)
			buildStreetlamp(
				streetFolder,
				`Lamp_{i + 1}_{math.floor(r)}_R`,
				roadCF * CFrame.new(9.2, 0, 0) * CFrame.Angles(0, math.rad(-90), 0)
			)
		end
		-- Mid-boulevard cozy benches & flowerbeds at r = 83.0, X = ±9.6 (strictly outside curbs & clear of biomes!)
		local mid83 = Vector3.new(math.cos(ang) * 83.0, 0, math.sin(ang) * 83.0)
		local toward83 = Vector3.new(math.cos(ang) * 73.0, 0, math.sin(ang) * 73.0)
		local cf83 = CFrame.lookAt(mid83, toward83)
		buildCozyBench(
			streetFolder,
			`RoadBench_{i + 1}_L`,
			cf83 * CFrame.new(-9.8, 0, 0) * CFrame.Angles(0, math.rad(-90), 0)
		)
		buildCozyBench(
			streetFolder,
			`RoadBench_{i + 1}_R`,
			cf83 * CFrame.new(9.8, 0, 0) * CFrame.Angles(0, math.rad(90), 0)
		)
		buildFlowerbed(
			streetFolder,
			`RoadBed_{i + 1}_1`,
			(cf83 * CFrame.new(-9.6, 0, -5.8)).Position,
			0.85,
			pal[1],
			pal[2]
		)
		buildFlowerbed(
			streetFolder,
			`RoadBed_{i + 1}_2`,
			(cf83 * CFrame.new(9.6, 0, 5.8)).Position,
			0.85,
			pal[2],
			pal[1]
		)
		buildFlowerbed(
			streetFolder,
			`RoadBed_{i + 1}_3`,
			(cf83 * CFrame.new(-9.6, 0, 18.0)).Position,
			0.80,
			pal[1],
			pal[2]
		)
		buildFlowerbed(
			streetFolder,
			`RoadBed_{i + 1}_4`,
			(cf83 * CFrame.new(9.6, 0, -18.0)).Position,
			0.80,
			pal[2],
			pal[1]
		)
	end

	-- 4. Three Cozy Pitched-Roof Stylized Buildings in verified open mid-outer pockets (r = 148)!
	local bldgFolder = Instance.new("Folder")
	bldgFolder.Name = "StylizedBuildings"
	bldgFolder.Parent = folder
	buildCozyStylizedBuilding(
		bldgFolder,
		"CreatureNurseryBoutique",
		CFrame.lookAt(Vector3.new(102, 0, 178), Vector3.new(0, 0, 0)),
		"🐾 CREATURE NURSERY",
		"ADOPT • HATCH • CARE",
		Color3.fromRGB(252, 244, 232),
		Color3.fromRGB(218, 96, 108),
		Color3.fromRGB(246, 198, 72),
		Enum.Material.ClayRoofTiles
	)
	buildCozyStylizedBuilding(
		bldgFolder,
		"ExplorersGuildHall",
		polarLookCenter(112.5, 148, 0),
		"🧭 EXPLORER GUILD HALL",
		"QUESTS • SECRETS • LORE",
		Color3.fromRGB(238, 242, 248),
		Color3.fromRGB(58, 122, 174),
		Color3.fromRGB(72, 212, 236),
		Enum.Material.Slate
	)
	buildCozyStylizedBuilding(
		bldgFolder,
		"RiftCafeGazebo",
		polarLookCenter(247.5, 148, 0),
		"☕ RIFT CAFÉ & LOUNGE",
		"HANGOUT • TRADE • RELAX",
		Color3.fromRGB(250, 240, 224),
		Color3.fromRGB(64, 162, 118),
		Color3.fromRGB(252, 184, 86),
		Enum.Material.ClayRoofTiles
	)

	-- 5. Five Unique World Creature Habitats + Decorative Water Ponds & Arched Bridges!
	--    Fills ALL 4 massive empty 420x420 island corners + Nexus Meadow pocket!
	local habFolder = Instance.new("Folder")
	habFolder.Name = "CreatureHabitatsAndPonds"
	habFolder.Parent = folder

	-- (a) Central Nexus Meadow Sanctuary (67.5°, r = 114, cleanly between Market r=99 & VIP Lounge r=129!)
	buildHabitatNest(
		habFolder,
		"NexusSanctuaryHabitat",
		polarPos(67.5, 114, 0),
		Color3.fromRGB(118, 206, 116),
		Enum.Material.LeafyGrass,
		Color3.fromRGB(204, 200, 188),
		Enum.Material.Cobblestone,
		Color3.fromRGB(72, 214, 240),
		Color3.fromRGB(248, 204, 72),
		"NEXUS MEADOW"
	)
	-- Scenic Nexus Koi Pond with Arched Bridge (247.5°, r = 121, between Fountain Garden & Rift Café!)
	buildDecorativePond(
		habFolder,
		"NexusBlossomKoiPond",
		polarPos(247.5, 121, 0),
		10.5,
		Color3.fromRGB(58, 202, 228),
		Color3.fromRGB(186, 184, 174),
		Enum.Material.Cobblestone,
		true,
		true,
		-22.5
	)
	-- Scenic Guild Reflection Pond (112.5°, r = 121, between Labs & Guild Hall!)
	buildDecorativePond(
		habFolder,
		"GuildReflectionPond",
		polarPos(112.5, 121, 0),
		9.5,
		Color3.fromRGB(64, 198, 232),
		Color3.fromRGB(174, 182, 192),
		Enum.Material.Slate,
		true,
		true,
		22.5
	)

	-- (b) VERDANT DOME CORNER GROTTO (+166, +166)
	buildHabitatNest(
		habFolder,
		"VerdantGrottoHabitat",
		Vector3.new(172, 0, 152),
		Color3.fromRGB(66, 176, 102),
		Enum.Material.LeafyGrass,
		Color3.fromRGB(122, 134, 120),
		Enum.Material.Rock,
		Color3.fromRGB(78, 232, 148),
		Color3.fromRGB(244, 116, 126),
		"VERDANT GROTTO"
	)
	buildDecorativePond(
		habFolder,
		"VerdantEmeraldPond",
		Vector3.new(150, 0, 176),
		12.5,
		Color3.fromRGB(48, 206, 178),
		Color3.fromRGB(132, 144, 130),
		Enum.Material.Rock,
		true,
		true,
		45
	)

	-- (c) VOID CALDERA CORNER CRATER (-166, +166)
	buildHabitatNest(
		habFolder,
		"VoidCraterHabitat",
		Vector3.new(-172, 0, 152),
		Color3.fromRGB(74, 48, 112),
		Enum.Material.Basalt,
		Color3.fromRGB(54, 42, 76),
		Enum.Material.Basalt,
		Color3.fromRGB(198, 102, 248),
		Color3.fromRGB(246, 126, 212),
		"VOID CRATER"
	)
	buildDecorativePond(
		habFolder,
		"VoidArcanePool",
		Vector3.new(-150, 0, 176),
		12.0,
		Color3.fromRGB(134, 68, 204),
		Color3.fromRGB(52, 42, 74),
		Enum.Material.Basalt,
		false,
		false,
		0
	)

	-- (d) CRYO VAULT CORNER COVE (-166, -166)
	buildHabitatNest(
		habFolder,
		"CryoGlacierHabitat",
		Vector3.new(-172, 0, -152),
		Color3.fromRGB(224, 242, 254),
		Enum.Material.Snow,
		Color3.fromRGB(134, 206, 238),
		Enum.Material.Glacier,
		Color3.fromRGB(108, 224, 252),
		Color3.fromRGB(238, 248, 255),
		"CRYO GLACIER"
	)
	buildDecorativePond(
		habFolder,
		"CryoFrozenLagoon",
		Vector3.new(-150, 0, -176),
		12.5,
		Color3.fromRGB(142, 226, 252),
		Color3.fromRGB(226, 244, 255),
		Enum.Material.Snow,
		false,
		true,
		45
	)

	-- (e) SOLAR SPIRE CORNER OASIS (+166, -166)
	buildHabitatNest(
		habFolder,
		"SolarOasisHabitat",
		Vector3.new(172, 0, -152),
		Color3.fromRGB(236, 194, 122),
		Enum.Material.Sand,
		Color3.fromRGB(194, 142, 74),
		Enum.Material.Sandstone,
		Color3.fromRGB(252, 198, 62),
		Color3.fromRGB(248, 128, 66),
		"SOLAR OASIS"
	)
	buildDecorativePond(
		habFolder,
		"SolarOasisLagoon",
		Vector3.new(150, 0, -176),
		12.5,
		Color3.fromRGB(46, 196, 218),
		Color3.fromRGB(224, 182, 112),
		Enum.Material.Sandstone,
		true,
		true,
		-45
	)

	-- 6. Rich Biome-Specific Multi-Puff Forest, Giant Toadstools, Boulders, Crystals & Flowers!
	local floraFolder = Instance.new("Folder")
	floraFolder.Name = "BiomeFloraAndProps"
	floraFolder.Parent = folder

	-- 6a) Inner-Mid & Outer Meadow / Biome Groves strictly clear of Roads, PlotPads (±14° in r=[109..167]),
	--     Biomes (r=90±18), Complexes (r=138±16), and Perimeter Ridges (r=178)!
	local groveSpecs: { { deg: number, r: number, style: "meadow" | "sakura" | "palm" | "pine" | "willow" | "void", sc: number } } =
		{
			-- Verdant Dome sector (0°..45°, mid 22.5°)
			{ deg = 11.5, r = 74, style = "willow", sc = 0.92 },
			{ deg = 33.5, r = 74, style = "willow", sc = 0.88 },
			{ deg = 16.5, r = 117, style = "willow", sc = 1.02 },
			{ deg = 28.5, r = 117, style = "meadow", sc = 0.96 },
			{ deg = 14.0, r = 167, style = "willow", sc = 1.15 },
			{ deg = 31.0, r = 167, style = "meadow", sc = 1.12 },
			-- Market / Nexus park sector (45°..90°, mid 67.5°)
			{ deg = 56.5, r = 74, style = "sakura", sc = 0.95 },
			{ deg = 78.5, r = 74, style = "meadow", sc = 0.90 },
			{ deg = 58.0, r = 171, style = "sakura", sc = 1.18 },
			{ deg = 77.0, r = 171, style = "sakura", sc = 1.10 },
			-- Labs / Guild park sector (90°..135°, mid 112.5°)
			{ deg = 101.5, r = 74, style = "meadow", sc = 0.92 },
			{ deg = 123.5, r = 74, style = "sakura", sc = 0.90 },
			{ deg = 103.0, r = 171, style = "meadow", sc = 1.16 },
			{ deg = 122.0, r = 171, style = "sakura", sc = 1.08 },
			-- Void Caldera sector (135°..180°, mid 157.5°)
			{ deg = 146.5, r = 74, style = "void", sc = 0.94 },
			{ deg = 168.5, r = 74, style = "void", sc = 0.88 },
			{ deg = 151.5, r = 117, style = "void", sc = 1.04 },
			{ deg = 163.5, r = 117, style = "void", sc = 0.96 },
			{ deg = 149.0, r = 167, style = "void", sc = 1.16 },
			{ deg = 166.0, r = 167, style = "void", sc = 1.10 },
			-- Cryo Vault sector (180°..225°, mid 202.5°)
			{ deg = 191.5, r = 74, style = "pine", sc = 0.96 },
			{ deg = 213.5, r = 74, style = "pine", sc = 0.90 },
			{ deg = 196.5, r = 117, style = "pine", sc = 1.06 },
			{ deg = 208.5, r = 117, style = "pine", sc = 0.98 },
			{ deg = 194.0, r = 167, style = "pine", sc = 1.22 },
			{ deg = 211.0, r = 167, style = "pine", sc = 1.14 },
			-- Fountain Garden / Café sector (225°..270°, mid 247.5°)
			{ deg = 236.5, r = 74, style = "sakura", sc = 0.98 },
			{ deg = 258.5, r = 74, style = "sakura", sc = 0.92 },
			{ deg = 238.0, r = 171, style = "meadow", sc = 1.16 },
			{ deg = 257.0, r = 171, style = "sakura", sc = 1.14 },
			-- PvP Arena park sector (270°..315°, mid 292.5°)
			{ deg = 281.5, r = 74, style = "meadow", sc = 0.92 },
			{ deg = 303.5, r = 74, style = "palm", sc = 0.90 },
			{ deg = 283.0, r = 169, style = "meadow", sc = 1.14 },
			{ deg = 302.0, r = 169, style = "palm", sc = 1.08 },
			-- Solar Spire sector (315°..360°, mid 337.5°)
			{ deg = 326.5, r = 74, style = "palm", sc = 0.96 },
			{ deg = 348.5, r = 74, style = "palm", sc = 0.90 },
			{ deg = 331.5, r = 117, style = "palm", sc = 1.06 },
			{ deg = 343.5, r = 117, style = "palm", sc = 0.98 },
			{ deg = 329.0, r = 167, style = "palm", sc = 1.18 },
			{ deg = 346.0, r = 167, style = "palm", sc = 1.12 },
		}
	for idx, g in ipairs(groveSpecs) do
		local p = polarPos(g.deg, g.r, 0)
		buildStylizedTree(floraFolder, `GroveTree_{idx}_{g.style}`, p, g.style, g.sc, idx * 37)
	end

	-- 6b) 4 Lush Corner Forests, Giant Spotted Toadstools, Crystals & Organic Boulders!
	-- Verdant Corner (+X, +Z)
	buildStylizedTree(floraFolder, "VerdantCornerTree_1", Vector3.new(186, 0, 184), "willow", 1.32, 20)
	buildStylizedTree(floraFolder, "VerdantCornerTree_2", Vector3.new(192, 0, 134), "meadow", 1.18, 85)
	buildStylizedTree(floraFolder, "VerdantCornerTree_3", Vector3.new(124, 0, 190), "willow", 1.15, 140)
	buildGiantMushroom(
		floraFolder,
		"VerdantShroom_1",
		Vector3.new(188, 0, 166),
		1.15,
		Color3.fromRGB(238, 96, 114)
	)
	buildGiantMushroom(
		floraFolder,
		"VerdantShroom_2",
		Vector3.new(166, 0, 190),
		0.92,
		Color3.fromRGB(246, 148, 84)
	)
	buildGiantMushroom(
		floraFolder,
		"VerdantShroom_3",
		Vector3.new(134, 0, 162),
		0.78,
		Color3.fromRGB(238, 108, 142)
	)
	buildBoulderCluster(
		floraFolder,
		"VerdantRock_1",
		Vector3.new(190, 0, 118),
		1.15,
		Color3.fromRGB(132, 142, 132),
		Color3.fromRGB(164, 174, 160),
		Enum.Material.Rock
	)
	buildBoulderCluster(
		floraFolder,
		"VerdantRock_2",
		Vector3.new(112, 0, 192),
		1.05,
		Color3.fromRGB(128, 138, 128),
		Color3.fromRGB(158, 170, 156),
		Enum.Material.Rock
	)
	buildCrystalCluster(
		floraFolder,
		"VerdantCrystal_1",
		Vector3.new(192, 0, 150),
		1.05,
		Color3.fromRGB(64, 214, 148),
		Color3.fromRGB(162, 248, 206),
		Enum.Material.Rock
	)

	-- Void Corner (-X, +Z)
	buildStylizedTree(floraFolder, "VoidCornerTree_1", Vector3.new(-186, 0, 184), "void", 1.30, 42)
	buildStylizedTree(floraFolder, "VoidCornerTree_2", Vector3.new(-192, 0, 134), "void", 1.15, 112)
	buildStylizedTree(floraFolder, "VoidCornerTree_3", Vector3.new(-124, 0, 190), "void", 1.12, 195)
	buildCrystalCluster(
		floraFolder,
		"VoidCrystal_1",
		Vector3.new(-188, 0, 166),
		1.38,
		Color3.fromRGB(142, 72, 214),
		Color3.fromRGB(224, 142, 255),
		Enum.Material.Basalt
	)
	buildCrystalCluster(
		floraFolder,
		"VoidCrystal_2",
		Vector3.new(-166, 0, 190),
		1.18,
		Color3.fromRGB(122, 62, 196),
		Color3.fromRGB(246, 138, 224),
		Enum.Material.Basalt
	)
	buildCrystalCluster(
		floraFolder,
		"VoidCrystal_3",
		Vector3.new(-132, 0, 162),
		0.96,
		Color3.fromRGB(156, 84, 228),
		Color3.fromRGB(218, 168, 255),
		Enum.Material.Basalt
	)
	buildBoulderCluster(
		floraFolder,
		"VoidRock_1",
		Vector3.new(-190, 0, 118),
		1.22,
		Color3.fromRGB(56, 44, 78),
		Color3.fromRGB(78, 60, 108),
		Enum.Material.Basalt
	)
	buildBoulderCluster(
		floraFolder,
		"VoidRock_2",
		Vector3.new(-112, 0, 192),
		1.08,
		Color3.fromRGB(52, 42, 72),
		Color3.fromRGB(74, 58, 102),
		Enum.Material.Basalt
	)

	-- Cryo Corner (-X, -Z)
	buildStylizedTree(floraFolder, "CryoCornerTree_1", Vector3.new(-186, 0, -184), "pine", 1.38, 15)
	buildStylizedTree(floraFolder, "CryoCornerTree_2", Vector3.new(-192, 0, -134), "pine", 1.24, 72)
	buildStylizedTree(floraFolder, "CryoCornerTree_3", Vector3.new(-124, 0, -190), "pine", 1.18, 160)
	buildCrystalCluster(
		floraFolder,
		"CryoCrystal_1",
		Vector3.new(-188, 0, -166),
		1.35,
		Color3.fromRGB(98, 198, 240),
		Color3.fromRGB(218, 246, 255),
		Enum.Material.Snow
	)
	buildCrystalCluster(
		floraFolder,
		"CryoCrystal_2",
		Vector3.new(-166, 0, -190),
		1.16,
		Color3.fromRGB(116, 212, 246),
		Color3.fromRGB(236, 250, 255),
		Enum.Material.Snow
	)
	buildCrystalCluster(
		floraFolder,
		"CryoCrystal_3",
		Vector3.new(-132, 0, -162),
		0.94,
		Color3.fromRGB(84, 186, 232),
		Color3.fromRGB(204, 242, 255),
		Enum.Material.Snow
	)
	buildBoulderCluster(
		floraFolder,
		"CryoRock_1",
		Vector3.new(-190, 0, -118),
		1.18,
		Color3.fromRGB(204, 232, 248),
		Color3.fromRGB(236, 248, 255),
		Enum.Material.Glacier
	)
	buildBoulderCluster(
		floraFolder,
		"CryoRock_2",
		Vector3.new(-112, 0, -192),
		1.06,
		Color3.fromRGB(168, 214, 238),
		Color3.fromRGB(228, 246, 255),
		Enum.Material.Snow
	)

	-- Solar Corner (+X, -Z)
	buildStylizedTree(floraFolder, "SolarCornerTree_1", Vector3.new(186, 0, -184), "palm", 1.28, 33)
	buildStylizedTree(floraFolder, "SolarCornerTree_2", Vector3.new(192, 0, -134), "palm", 1.16, 98)
	buildStylizedTree(floraFolder, "SolarCornerTree_3", Vector3.new(124, 0, -190), "palm", 1.12, 210)
	buildBoulderCluster(
		floraFolder,
		"SolarRock_1",
		Vector3.new(188, 0, -166),
		1.28,
		Color3.fromRGB(214, 162, 92),
		Color3.fromRGB(238, 198, 128),
		Enum.Material.Sandstone
	)
	buildBoulderCluster(
		floraFolder,
		"SolarRock_2",
		Vector3.new(166, 0, -190),
		1.12,
		Color3.fromRGB(196, 144, 78),
		Color3.fromRGB(228, 184, 114),
		Enum.Material.Sandstone
	)
	buildBoulderCluster(
		floraFolder,
		"SolarRock_3",
		Vector3.new(190, 0, -118),
		1.16,
		Color3.fromRGB(208, 158, 88),
		Color3.fromRGB(234, 192, 122),
		Enum.Material.Sandstone
	)
	buildBoulderCluster(
		floraFolder,
		"SolarRock_4",
		Vector3.new(112, 0, -192),
		1.06,
		Color3.fromRGB(198, 148, 82),
		Color3.fromRGB(232, 190, 118),
		Enum.Material.Sandstone
	)
	buildCrystalCluster(
		floraFolder,
		"SolarCrystal_1",
		Vector3.new(132, 0, -162),
		1.02,
		Color3.fromRGB(246, 184, 54),
		Color3.fromRGB(255, 234, 132),
		Enum.Material.Sandstone
	)

	-- 6c) Outer Perimeter Meadow Trees, Boulders & Colorful Flowerbeds filling r = 188..198 edges!
	local outerTreeStyles: { "meadow" | "sakura" | "palm" | "pine" | "willow" | "void" } = {
		"willow",
		"willow",
		"sakura",
		"sakura",
		"meadow",
		"sakura",
		"void",
		"void",
		"pine",
		"pine",
		"sakura",
		"meadow",
		"meadow",
		"palm",
		"palm",
		"palm",
	}
	for i = 0, 15 do
		local deg = i * 22.5 + 11.25
		local p = polarPos(deg, 192, 0)
		if inIslandBounds(p, 8) then
			local pal = flowerPalettes[(i % 4) + 1]
			if i % 3 == 0 then
				buildStylizedTree(floraFolder, `OuterEdgeTree_{i}`, p, outerTreeStyles[i + 1], 1.28, i * 29)
			elseif i % 3 == 1 then
				buildFlowerbed(floraFolder, `EdgeFlowers_{i}`, p, 1.28, pal[1], pal[2])
			else
				buildBoulderCluster(
					floraFolder,
					`EdgeRock_{i}`,
					p,
					1.08,
					Color3.fromRGB(148, 152, 150),
					Color3.fromRGB(178, 180, 174),
					Enum.Material.Rock
				)
			end
		end
	end
	-- Additional lush framing trees along the 4 outer square straight aprons (well clear of r=178 ridges!)
	local apronTrees: { { pos: Vector3, style: "meadow" | "sakura" | "palm" | "pine" | "willow" | "void", sc: number } } =
		{
			{ pos = Vector3.new(192, 0, -48), style = "palm", sc = 1.32 },
			{ pos = Vector3.new(192, 0, 48), style = "willow", sc = 1.34 },
			{ pos = Vector3.new(-192, 0, -48), style = "pine", sc = 1.38 },
			{ pos = Vector3.new(-192, 0, 48), style = "void", sc = 1.30 },
			{ pos = Vector3.new(48, 0, -192), style = "palm", sc = 1.26 },
			{ pos = Vector3.new(-48, 0, -192), style = "sakura", sc = 1.32 },
			{ pos = Vector3.new(48, 0, 192), style = "sakura", sc = 1.32 },
			{ pos = Vector3.new(-48, 0, 192), style = "meadow", sc = 1.30 },
		}
	for ai, at in ipairs(apronTrees) do
		buildStylizedTree(floraFolder, `ApronTree_{ai}_{at.style}`, at.pos, at.style, at.sc, ai * 47)
	end

	-- 7. Overhead Fluffy Multi-Puff Clouds & 4 Distant Floating Mini-Islands
	buildSkyAtmosphereProps(folder)

	-- 8. v3.0.0-rc5 COMPLETE 5-WORLD TRANSFORMATION:
	--    Signature landmarks, market stalls, animated environmental sculptures & 5 hidden exploration nooks!
	local rc5Folder = Instance.new("Folder")
	rc5Folder.Name = "FiveWorldsLandmarks_rc5"
	rc5Folder.Parent = folder

	local function tagAnimProp(p: Part, kind: string, speed: number, baseCF: CFrame)
		p:SetAttribute("AnimKind", kind)
		p:SetAttribute("AnimSpeed", speed)
		p:SetAttribute("BaseY", baseCF.Position.Y)
		p:SetAttribute("PhaseOffset", (baseCF.Position.X + baseCF.Position.Z) * 0.03)
		CollectionService:AddTag(p, "SS27_AnimatedEnvProp")
		lastStats.AnimatedProps += 1
	end

	local function addWarmLanternLight(parent: Instance, color: Color3, brightness: number, range: number)
		local pl = Instance.new("PointLight")
		pl.Color = color
		pl.Brightness = brightness
		pl.Range = range
		pl.Shadows = false
		pl.Parent = parent
	end

	local brassGold = Color3.fromRGB(232, 186, 76)
	local warmIvory = Color3.fromRGB(244, 240, 228)
	local limestoneCol = Color3.fromRGB(218, 212, 198)
	local lanternCol = Color3.fromRGB(255, 236, 178)
	local timberCol = Color3.fromRGB(146, 98, 58)

	-- -------------------------------------------------------------------------
	-- WORLD 1: CENTRAL NEXUS — Sanctuary Windmill Pavilion + Hidden Wishing Well
	-- -------------------------------------------------------------------------
	do
		local wmModel = Instance.new("Model")
		wmModel.Name = "World1_NexusWindmillPavilion"
		wmModel.Parent = rc5Folder
		local wmCF = CFrame.lookAt(Vector3.new(64, 0, -184), Vector3.new(0, 0, 0))
		makeCyl(
			wmModel,
			"WindmillPlinth",
			7.6,
			0.90,
			wmCF * CFrame.new(0, 0.45, 0),
			limestoneCol,
			Enum.Material.Limestone,
			true,
			true
		)
		makeCyl(
			wmModel,
			"WindmillBase",
			5.2,
			6.4,
			wmCF * CFrame.new(0, 0.90 + 3.2, 0),
			warmIvory,
			Enum.Material.Plaster,
			true,
			true
		)
		makeCyl(
			wmModel,
			"WindmillCornice",
			5.7,
			0.50,
			wmCF * CFrame.new(0, 7.30 + 0.25, 0),
			brassGold,
			Enum.Material.Metal,
			false,
			false
		)
		makeCyl(
			wmModel,
			"WindmillUpper",
			4.1,
			6.2,
			wmCF * CFrame.new(0, 7.80 + 3.1, 0),
			warmIvory,
			Enum.Material.Marble,
			true,
			true
		)
		makeCyl(
			wmModel,
			"WindmillRoofRing",
			4.8,
			0.50,
			wmCF * CFrame.new(0, 14.0 + 0.25, 0),
			Color3.fromRGB(204, 92, 92),
			Enum.Material.ClayRoofTiles,
			false,
			true
		)
		makeBall(
			wmModel,
			"WindmillDomeCap",
			8.6,
			(wmCF * CFrame.new(0, 15.6, 0)).Position,
			Color3.fromRGB(212, 98, 96),
			Enum.Material.ClayRoofTiles,
			false,
			true,
			Vector3.new(1, 0.88, 1)
		)
		local finOrb = makeBall(
			wmModel,
			"WindmillFinial",
			1.8,
			(wmCF * CFrame.new(0, 19.8, 0)).Position,
			lanternCol,
			Enum.Material.SmoothPlastic,
			false,
			false
		)
		addWarmLanternLight(finOrb, Color3.fromRGB(255, 226, 162), 0.7, 22)
		-- Animated rotating windmill sail pair (strictly forward of cornice radius 5.7 at Z = -6.2/-6.7!)
		local sailH = makeBox(
			wmModel,
			"WindmillSailA",
			Vector3.new(13.6, 1.25, 0.26),
			wmCF * CFrame.new(0, 11.4, -6.2),
			Color3.fromRGB(250, 244, 226),
			Enum.Material.Fabric,
			false,
			true
		)
		tagAnimProp(sailH, "SpinZ", 0.72, sailH.CFrame)
		local sailV = makeBox(
			wmModel,
			"WindmillSailB",
			Vector3.new(1.25, 13.6, 0.26),
			wmCF * CFrame.new(0, 11.4, -6.7),
			Color3.fromRGB(246, 206, 112),
			Enum.Material.Fabric,
			false,
			true
		)
		tagAnimProp(sailV, "SpinZ", 0.72, sailV.CFrame)
		makeBall(
			wmModel,
			"WindmillHub",
			1.8,
			(wmCF * CFrame.new(0, 11.4, -6.45)).Position,
			brassGold,
			Enum.Material.Metal,
			false,
			false
		)
		local signDoor = makeBox(
			wmModel,
			"WindmillDoor",
			Vector3.new(2.8, 4.2, 0.30),
			wmCF * CFrame.new(0, 3.0, -5.35),
			timberCol,
			Enum.Material.WoodPlanks,
			false,
			false
		)
		addShopSign(
			signDoor,
			Enum.NormalId.Front,
			"🌬 SANCTUARY MILL",
			"NEXUS PLAZA",
			Color3.fromRGB(32, 46, 72),
			Color3.fromRGB(118, 212, 248)
		)
		lastStats.WorldLandmarksRC5 += 1

		-- Hidden Exploration Nook #1: Secret Blossom Wishing Well (-102, 0, 178)
		local wellModel = Instance.new("Model")
		wellModel.Name = "HiddenNook_NexusWishingWell"
		wellModel.Parent = rc5Folder
		local wCF = CFrame.lookAt(Vector3.new(-102, 0, 178), Vector3.new(0, 0, 0))
		makeCyl(
			wellModel,
			"WellTerrace",
			6.2,
			0.45,
			wCF * CFrame.new(0, 0.225, 0),
			limestoneCol,
			Enum.Material.Cobblestone,
			true,
			false
		)
		makeCyl(
			wellModel,
			"WellCurb",
			2.6,
			1.85,
			wCF * CFrame.new(0, 0.45 + 0.925, 0),
			Color3.fromRGB(168, 174, 176),
			Enum.Material.Rock,
			true,
			true
		)
		makeCyl(
			wellModel,
			"WellWater",
			2.0,
			0.22,
			wCF * CFrame.new(0, 2.30 + 0.11, 0),
			Color3.fromRGB(58, 212, 236),
			Enum.Material.SmoothPlastic,
			false,
			false
		)
		for _, sx in ipairs({ -2.9, 2.9 }) do
			makeBox(
				wellModel,
				`WellPost_{sx}`,
				Vector3.new(0.65, 4.8, 0.65),
				wCF * CFrame.new(sx, 0.45 + 2.4, 0),
				timberCol,
				Enum.Material.WoodPlanks,
				true,
				true
			)
		end
		makeBox(
			wellModel,
			"WellBeam",
			Vector3.new(7.2, 0.60, 0.90),
			wCF * CFrame.new(0, 5.25 + 0.30, 0),
			timberCol,
			Enum.Material.WoodPlanks,
			false,
			true
		)
		local wl = makeBall(
			wellModel,
			"WellLantern",
			1.2,
			(wCF * CFrame.new(0, 4.45, 0)).Position,
			lanternCol,
			Enum.Material.SmoothPlastic,
			false,
			false
		)
		addWarmLanternLight(wl, Color3.fromRGB(255, 224, 152), 0.65, 16)
		buildFlowerbed(
			wellModel,
			"WellFlowersL",
			(wCF * CFrame.new(-4.8, 0.45, 2.2)).Position,
			0.75,
			Color3.fromRGB(252, 146, 184),
			Color3.fromRGB(255, 224, 96)
		)
		buildFlowerbed(
			wellModel,
			"WellFlowersR",
			(wCF * CFrame.new(4.8, 0.45, -2.2)).Position,
			0.75,
			Color3.fromRGB(118, 218, 248),
			Color3.fromRGB(252, 146, 184)
		)
		lastStats.HiddenNooks += 1
	end

	-- -------------------------------------------------------------------------
	-- WORLD 2: SOLAR SPIRE — Stepped Sun-Pyramid Temple + Desert Bazaar Stall
	-- -------------------------------------------------------------------------
	do
		local sunModel = Instance.new("Model")
		sunModel.Name = "World2_SolarSunTemple"
		sunModel.Parent = rc5Folder
		local sCF = CFrame.lookAt(Vector3.new(182, 0, -104), Vector3.new(0, 0, 0))
		local sandWarm = Color3.fromRGB(228, 182, 114)
		local sandDeep = Color3.fromRGB(198, 142, 74)
		local terracotta = Color3.fromRGB(204, 102, 62)
		-- 4 strictly stacked pyramid tiers (zero overlap!)
		makeBox(
			sunModel,
			"PyramidTier1",
			Vector3.new(18.0, 2.2, 18.0),
			sCF * CFrame.new(0, 1.1, 0),
			sandWarm,
			Enum.Material.Sandstone,
			true,
			true
		)
		makeBox(
			sunModel,
			"PyramidTier2",
			Vector3.new(13.6, 2.2, 13.6),
			sCF * CFrame.new(0, 2.2 + 1.1, 0),
			sandDeep,
			Enum.Material.Sandstone,
			true,
			true
		)
		makeBox(
			sunModel,
			"PyramidTier3",
			Vector3.new(9.2, 2.2, 9.2),
			sCF * CFrame.new(0, 4.4 + 1.1, 0),
			sandWarm,
			Enum.Material.Sandstone,
			true,
			true
		)
		makeBox(
			sunModel,
			"PyramidSanctum",
			Vector3.new(5.2, 3.6, 5.2),
			sCF * CFrame.new(0, 6.6 + 1.8, 0),
			terracotta,
			Enum.Material.Sandstone,
			true,
			true
		)
		makeBox(
			sunModel,
			"PyramidCap",
			Vector3.new(5.8, 0.55, 5.8),
			sCF * CFrame.new(0, 10.2 + 0.275, 0),
			brassGold,
			Enum.Material.Metal,
			false,
			true
		)
		-- Animated rotating golden Sun-Dial Disc floating cleanly above temple cap!
		local sunDisc = makeBox(
			sunModel,
			"SolarSunDial",
			Vector3.new(5.4, 5.4, 0.55),
			sCF * CFrame.new(0, 14.6, 0) * CFrame.Angles(0, 0, math.rad(45)),
			brassGold,
			Enum.Material.Metal,
			false,
			true
		)
		tagAnimProp(sunDisc, "FloatSpin", 0.62, sunDisc.CFrame)
		local sOrb = makeBall(
			sunModel,
			"SolarSunOrb",
			2.8,
			(sCF * CFrame.new(0, 14.6, 0)).Position,
			Color3.fromRGB(255, 224, 102),
			Enum.Material.SmoothPlastic,
			false,
			false
		)
		addWarmLanternLight(sOrb, Color3.fromRGB(255, 214, 128), 0.75, 24)
		-- Front stepped access pads & corner brass urns
		for _, sx in ipairs({ -7.4, 7.4 }) do
			makeBall(
				sunModel,
				`SolarBrazier_{sx}`,
				1.7,
				(sCF * CFrame.new(sx, 3.05, -7.4)).Position,
				Color3.fromRGB(255, 186, 72),
				Enum.Material.Metal,
				false,
				false
			)
		end
		lastStats.WorldLandmarksRC5 += 1

		-- Hidden Exploration Nook #2: Sunlit Oasis Bazaar Market Stall (102, 0, -178)
		local bazModel = Instance.new("Model")
		bazModel.Name = "HiddenNook_SolarBazaarStall"
		bazModel.Parent = rc5Folder
		local bCF = CFrame.lookAt(Vector3.new(102, 0, -178), Vector3.new(0, 0, 0))
		makeBox(
			bazModel,
			"BazaarFloor",
			Vector3.new(12.0, 0.45, 7.6),
			bCF * CFrame.new(0, 0.225, 0),
			sandWarm,
			Enum.Material.Sandstone,
			true,
			false
		)
		makeBox(
			bazModel,
			"BazaarCounter",
			Vector3.new(8.2, 2.1, 1.8),
			bCF * CFrame.new(0, 0.45 + 1.05, -1.6),
			timberCol,
			Enum.Material.WoodPlanks,
			true,
			true
		)
		for _, sx in ipairs({ -4.8, 4.8 }) do
			for _, sz in ipairs({ -2.8, 2.8 }) do
				makeBox(
					bazModel,
					`BazaarPost_{sx}_{sz}`,
					Vector3.new(0.55, 5.4, 0.55),
					bCF * CFrame.new(sx, 0.45 + 2.7, sz),
					timberCol,
					Enum.Material.WoodPlanks,
					true,
					true
				)
			end
		end
		makeWedge(
			bazModel,
			"BazaarAwningL",
			Vector3.new(5.6, 1.5, 6.8),
			bCF * CFrame.new(-2.8, 5.85 + 0.75, 0),
			terracotta,
			Enum.Material.Fabric,
			false,
			true
		)
		makeWedge(
			bazModel,
			"BazaarAwningR",
			Vector3.new(5.6, 1.5, 6.8),
			bCF * CFrame.new(2.8, 5.85 + 0.75, 0),
			Color3.fromRGB(246, 198, 72),
			Enum.Material.Fabric,
			false,
			true
		)
		makeBall(
			bazModel,
			"SpiceJarA",
			1.1,
			(bCF * CFrame.new(-2.2, 3.1, -1.6)).Position,
			Color3.fromRGB(224, 96, 72),
			Enum.Material.SmoothPlastic,
			false,
			false
		)
		makeBall(
			bazModel,
			"SpiceJarB",
			1.0,
			(bCF * CFrame.new(2.0, 3.05, -1.6)).Position,
			Color3.fromRGB(64, 196, 178),
			Enum.Material.SmoothPlastic,
			false,
			false
		)
		addShopSign(
			bazModel:FindFirstChild("BazaarCounter") :: Part?,
			Enum.NormalId.Front,
			"☀ OASIS BAZAAR",
			"SOLAR SPIRE",
			Color3.fromRGB(68, 38, 24),
			terracotta
		)
		lastStats.HiddenNooks += 1
	end

	-- -------------------------------------------------------------------------
	-- WORLD 3: CRYO VAULT — Pitched-Roof Alpine Ice Lodge + Snowman + Shrine
	-- -------------------------------------------------------------------------
	do
		local cryoModel = Instance.new("Model")
		cryoModel.Name = "World3_CryoAlpineLodge"
		cryoModel.Parent = rc5Folder
		local cCF = CFrame.lookAt(Vector3.new(-182, 0, -104), Vector3.new(0, 0, 0))
		local snowCol = Color3.fromRGB(238, 246, 254)
		local iceCol = Color3.fromRGB(134, 214, 246)
		local pineWood = Color3.fromRGB(118, 86, 64)
		local slateBlue = Color3.fromRGB(58, 92, 128)
		makeBox(
			cryoModel,
			"LodgeDeck",
			Vector3.new(16.0, 0.85, 12.6),
			cCF * CFrame.new(0, 0.425, 0),
			Color3.fromRGB(182, 198, 214),
			Enum.Material.Cobblestone,
			true,
			true
		)
		makeBox(
			cryoModel,
			"LodgeBody",
			Vector3.new(12.6, 6.8, 9.2),
			cCF * CFrame.new(0, 0.85 + 3.4, 0.4),
			pineWood,
			Enum.Material.WoodPlanks,
			true,
			true
		)
		makeWedge(
			cryoModel,
			"LodgeRoofF",
			Vector3.new(14.8, 4.0, 5.4),
			cCF * CFrame.new(0, 7.65 + 2.0, -2.3),
			snowCol,
			Enum.Material.Snow,
			false,
			true
		)
		makeWedge(
			cryoModel,
			"LodgeRoofB",
			Vector3.new(14.8, 4.0, 5.4),
			cCF * CFrame.new(0, 7.65 + 2.0, 3.1) * CFrame.Angles(0, math.pi, 0),
			slateBlue,
			Enum.Material.Slate,
			false,
			true
		)
		makeBox(
			cryoModel,
			"LodgeChimney",
			Vector3.new(2.0, 3.4, 2.0),
			cCF * CFrame.new(4.2, 11.65 + 1.7, 1.8),
			Color3.fromRGB(128, 136, 148),
			Enum.Material.Rock,
			false,
			true
		)
		makeBox(
			cryoModel,
			"LodgeDoor",
			Vector3.new(2.6, 4.2, 0.24),
			cCF * CFrame.new(0, 0.85 + 2.1, -4.32),
			Color3.fromRGB(82, 56, 38),
			Enum.Material.Wood,
			false,
			false
		)
		for _, wx in ipairs({ -3.8, 3.8 }) do
			makeBox(
				cryoModel,
				`LodgeWindow_{wx}`,
				Vector3.new(2.4, 2.0, 0.22),
				cCF * CFrame.new(wx, 4.6, -4.32),
				Color3.fromRGB(255, 224, 148),
				Enum.Material.SmoothPlastic,
				false,
				false
			)
		end
		addShopSign(
			cryoModel:FindFirstChild("LodgeDoor") :: Part?,
			Enum.NormalId.Front,
			"❄ ALPINE LODGE",
			"CRYO VAULT",
			Color3.fromRGB(26, 44, 68),
			slateBlue
		)
		-- Friendly Snow-Guardian Snowman on left front corner of LodgeDeck!
		makeBall(
			cryoModel,
			"SnowmanBase",
			2.4,
			(cCF * CFrame.new(-6.0, 2.05, -4.4)).Position,
			snowCol,
			Enum.Material.Snow,
			false,
			true
		)
		makeBall(
			cryoModel,
			"SnowmanMid",
			1.75,
			(cCF * CFrame.new(-6.0, 3.85, -4.4)).Position,
			snowCol,
			Enum.Material.Snow,
			false,
			true
		)
		makeBall(
			cryoModel,
			"SnowmanScarf",
			1.85,
			(cCF * CFrame.new(-6.0, 4.55, -4.4)).Position,
			Color3.fromRGB(224, 76, 92),
			Enum.Material.Fabric,
			false,
			false,
			Vector3.new(1, 0.32, 1)
		)
		makeBall(
			cryoModel,
			"SnowmanHead",
			1.32,
			(cCF * CFrame.new(-6.0, 5.25, -4.4)).Position,
			snowCol,
			Enum.Material.Snow,
			false,
			true
		)
		-- Animated floating Aurora Ice-Prism Chime strictly outside Lodge roof overhang (X = +10.2)!
		local chime = makeBox(
			cryoModel,
			"CryoAuroraPrism",
			Vector3.new(1.8, 3.4, 1.8),
			cCF * CFrame.new(10.2, 7.6, -4.2) * CFrame.Angles(math.rad(18), 0, math.rad(18)),
			iceCol,
			Enum.Material.Ice,
			false,
			false
		)
		tagAnimProp(chime, "FloatSpin", 0.95, chime.CFrame)
		addWarmLanternLight(chime, Color3.fromRGB(168, 228, 255), 0.7, 20)
		lastStats.WorldLandmarksRC5 += 1

		-- Hidden Exploration Nook #3: Frost Crystal Shrine (-102, 0, -178)
		local fsModel = Instance.new("Model")
		fsModel.Name = "HiddenNook_CryoFrostShrine"
		fsModel.Parent = rc5Folder
		local fCF = CFrame.lookAt(Vector3.new(-102, 0, -178), Vector3.new(0, 0, 0))
		makeCyl(
			fsModel,
			"ShrinePad",
			5.8,
			0.50,
			fCF * CFrame.new(0, 0.25, 0),
			snowCol,
			Enum.Material.Snow,
			true,
			false
		)
		for k = 0, 3 do
			local ang = math.rad(45 + k * 90)
			makeBox(
				fsModel,
				`IcePillar_{k}`,
				Vector3.new(1.2, 4.6, 1.2),
				fCF * CFrame.new(math.cos(ang) * 4.0, 0.50 + 2.3, math.sin(ang) * 4.0),
				iceCol,
				Enum.Material.Ice,
				true,
				true
			)
		end
		buildCrystalCluster(
			fsModel,
			"ShrineCenterGem",
			(fCF * CFrame.new(0, 0.50, 0)).Position,
			1.35,
			iceCol,
			snowCol,
			Enum.Material.Ice
		)
		lastStats.HiddenNooks += 1
	end

	-- -------------------------------------------------------------------------
	-- WORLD 4: VERDANT DOME — Druid Treehouse Sanctuary + Fairy-Ring Clearing
	-- -------------------------------------------------------------------------
	do
		local thModel = Instance.new("Model")
		thModel.Name = "World4_VerdantTreehouse"
		thModel.Parent = rc5Folder
		local tCF = polarLookCenter(22.5, 162, 0)
		local barkCol = Color3.fromRGB(116, 78, 48)
		local emeraldLeaf = Color3.fromRGB(58, 174, 96)
		local limeLeaf = Color3.fromRGB(116, 214, 112)
		makeCyl(
			thModel,
			"TreehouseRoots",
			6.2,
			0.70,
			tCF * CFrame.new(0, 0.35, 0),
			Color3.fromRGB(78, 152, 82),
			Enum.Material.LeafyGrass,
			true,
			false
		)
		makeCyl(
			thModel,
			"TreehouseTrunk",
			3.4,
			7.6,
			tCF * CFrame.new(0, 0.70 + 3.8, 0),
			barkCol,
			Enum.Material.Wood,
			true,
			true
		)
		makeCyl(
			thModel,
			"TreehouseDeck",
			7.8,
			0.65,
			tCF * CFrame.new(0, 8.30 + 0.325, 0),
			timberCol,
			Enum.Material.WoodPlanks,
			true,
			true
		)
		makeBox(
			thModel,
			"TreehouseCabin",
			Vector3.new(7.4, 4.8, 6.4),
			tCF * CFrame.new(0, 8.95 + 2.4, 0),
			Color3.fromRGB(184, 138, 86),
			Enum.Material.WoodPlanks,
			true,
			true
		)
		makeWedge(
			thModel,
			"TreehouseRoofF",
			Vector3.new(9.2, 2.8, 3.9),
			tCF * CFrame.new(0, 13.75 + 1.4, -1.95),
			emeraldLeaf,
			Enum.Material.LeafyGrass,
			false,
			true
		)
		makeWedge(
			thModel,
			"TreehouseRoofB",
			Vector3.new(9.2, 2.8, 3.9),
			tCF * CFrame.new(0, 13.75 + 1.4, 1.95) * CFrame.Angles(0, math.pi, 0),
			limeLeaf,
			Enum.Material.LeafyGrass,
			false,
			true
		)
		-- Giant lush multi-puff rounded canopy hovering cleanly behind & around the treehouse roof
		makeBall(
			thModel,
			"CanopyCrownC",
			11.5,
			(tCF * CFrame.new(0, 20.6, 0.8)).Position,
			emeraldLeaf,
			Enum.Material.LeafyGrass,
			false,
			true,
			Vector3.new(1.18, 0.78, 1.12)
		)
		makeBall(
			thModel,
			"CanopyCrownL",
			8.2,
			(tCF * CFrame.new(-6.4, 18.2, 1.2)).Position,
			limeLeaf,
			Enum.Material.LeafyGrass,
			false,
			false
		)
		makeBall(
			thModel,
			"CanopyCrownR",
			8.2,
			(tCF * CFrame.new(6.4, 18.2, -0.6)).Position,
			limeLeaf,
			Enum.Material.LeafyGrass,
			false,
			false
		)
		local gLant = makeBall(
			thModel,
			"TreehouseLantern",
			1.5,
			(tCF * CFrame.new(0, 6.8, -6.2)).Position,
			lanternCol,
			Enum.Material.SmoothPlastic,
			false,
			false
		)
		addWarmLanternLight(gLant, Color3.fromRGB(255, 232, 152), 0.7, 22)
		lastStats.WorldLandmarksRC5 += 1

		-- Hidden Exploration Nook #4: Enchanted Fairy-Ring Toadstool Clearing (186, 0, 102)
		local frModel = Instance.new("Model")
		frModel.Name = "HiddenNook_VerdantFairyRing"
		frModel.Parent = rc5Folder
		local frCenter = Vector3.new(186, 0, 102)
		makeCyl(
			frModel,
			"FairyRingMoss",
			6.8,
			0.32,
			CFrame.new(frCenter + Vector3.new(0, 0.16, 0)),
			Color3.fromRGB(98, 198, 112),
			Enum.Material.LeafyGrass,
			true,
			false
		)
		local capCols = {
			Color3.fromRGB(234, 86, 98),
			Color3.fromRGB(248, 196, 72),
			Color3.fromRGB(186, 118, 242),
		}
		for m = 0, 5 do
			local ang = (m / 6) * math.pi * 2
			local mp = frCenter + Vector3.new(math.cos(ang) * 5.0, 0.32, math.sin(ang) * 5.0)
			buildGiantMushroom(frModel, `FairyShroom_{m}`, mp, 0.62 + (m % 2) * 0.16, capCols[(m % 3) + 1])
		end
		makeBall(
			frModel,
			"FairyWishStone",
			1.8,
			frCenter + Vector3.new(0, 1.25, 0),
			Color3.fromRGB(168, 255, 208),
			Enum.Material.Marble,
			false,
			false
		)
		lastStats.HiddenNooks += 1
	end

	-- -------------------------------------------------------------------------
	-- WORLD 5: VOID CALDERA — Sunlit-Twilight Astral Observatory + Runic Circle
	-- -------------------------------------------------------------------------
	do
		local obsModel = Instance.new("Model")
		obsModel.Name = "World5_VoidAstralObservatory"
		obsModel.Parent = rc5Folder
		local oCF = polarLookCenter(157.5, 162, 0)
		local basaltCol = Color3.fromRGB(64, 56, 88)
		local amethystCol = Color3.fromRGB(142, 92, 198)
		local lavSlate = Color3.fromRGB(94, 78, 132)
		makeCyl(
			obsModel,
			"ObsTerrace",
			8.2,
			0.90,
			oCF * CFrame.new(0, 0.45, 0),
			basaltCol,
			Enum.Material.Basalt,
			true,
			true
		)
		makeCyl(
			obsModel,
			"ObsTower",
			5.2,
			9.6,
			oCF * CFrame.new(0, 0.90 + 4.8, 0),
			lavSlate,
			Enum.Material.Granite,
			true,
			true
		)
		makeCyl(
			obsModel,
			"ObsBalcony",
			6.2,
			0.55,
			oCF * CFrame.new(0, 10.5 + 0.275, 0),
			brassGold,
			Enum.Material.Metal,
			false,
			true
		)
		makeBall(
			obsModel,
			"ObsDome",
			10.0,
			(oCF * CFrame.new(0, 12.6, 0)).Position,
			amethystCol,
			Enum.Material.Marble,
			false,
			true,
			Vector3.new(1, 0.88, 1)
		)
		-- Angled brass telescope emerging cleanly above the dome!
		makeCyl(
			obsModel,
			"ObsTelescope",
			0.95,
			6.2,
			oCF * CFrame.new(0, 17.8, -3.6) * CFrame.Angles(math.rad(-48), 0, 0),
			brassGold,
			Enum.Material.Metal,
			false,
			true
		)
		-- Animated floating Golden Astrolabe orbiting cleanly above telescope summit (top=20.58)!
		local astro = makeBox(
			obsModel,
			"VoidAstrolabeCore",
			Vector3.new(3.2, 3.2, 0.50),
			oCF * CFrame.new(0, 23.6, 0) * CFrame.Angles(math.rad(35), 0, math.rad(45)),
			brassGold,
			Enum.Material.Metal,
			false,
			false
		)
		tagAnimProp(astro, "FloatSpin", 0.78, astro.CFrame)
		local aOrb = makeBall(
			obsModel,
			"VoidAstrolabeGem",
			1.7,
			(oCF * CFrame.new(0, 23.6, 0)).Position,
			Color3.fromRGB(228, 176, 255),
			Enum.Material.SmoothPlastic,
			false,
			false
		)
		addWarmLanternLight(aOrb, Color3.fromRGB(218, 168, 255), 0.75, 24)
		lastStats.WorldLandmarksRC5 += 1

		-- Hidden Exploration Nook #5: Runic Standing Stone Circle (-186, 0, 102)
		local rcModel = Instance.new("Model")
		rcModel.Name = "HiddenNook_VoidRunicCircle"
		rcModel.Parent = rc5Folder
		local rcCenter = Vector3.new(-186, 0, 102)
		makeCyl(
			rcModel,
			"RunicPad",
			6.6,
			0.42,
			CFrame.new(rcCenter + Vector3.new(0, 0.21, 0)),
			basaltCol,
			Enum.Material.Basalt,
			true,
			false
		)
		for k = 0, 4 do
			local ang = (k / 5) * math.pi * 2
			local h = 4.4 + (k % 2) * 1.4
			local sp = rcCenter + Vector3.new(math.cos(ang) * 4.8, 0.42 + h * 0.5, math.sin(ang) * 4.8)
			makeBox(
				rcModel,
				`RuneMonolith_{k}`,
				Vector3.new(1.5, h, 0.95),
				CFrame.lookAt(sp, Vector3.new(rcCenter.X, sp.Y, rcCenter.Z)),
				lavSlate,
				Enum.Material.Basalt,
				true,
				true
			)
		end
		buildCrystalCluster(
			rcModel,
			"RunicHeartCrystal",
			rcCenter + Vector3.new(0, 0.42, 0),
			1.4,
			amethystCol,
			brassGold,
			Enum.Material.Granite
		)
		lastStats.HiddenNooks += 1
	end

	return folder
end

function WorldVisualRebuild.GetStats(): RebuildStats
	return lastStats
end

return WorldVisualRebuild
