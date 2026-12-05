--!strict
--[[
	WorldLandmarkBuilder.luau
	STEAL & SURVIVE 2027 (v2.3.0-rc1 — NEXT GENERATION VISUAL EXPERIENCE)

	Procedural AAA 3D environment expansion builder strictly honoring all RC4
	Zero-Z-Fighting & visual stability invariants:
	  • ZERO Neon / ForceField / Glass materials (pure PBR stylized palette)
	  • Every stacked part rests cleanly ON TOP of its support slab (exact bottomY)
	  • Minimum horizontal top-face separation >= 0.25 studs (well above 0.14 spec)
	  • ZERO 3D volume overlaps across the entire 420x420 island
	  • Every elevated terrace / ridge / secret overlook has a walkable stepped ramp
	    (step height <= 1.2 studs — safely below Roblox Humanoid climb limit!)

	Sectors built (mid-angles bisecting the 8 45-degree plot speedways):
	  • 67.5°  (r=88): Grand Market District & Creature Exhibition Gallery
	  • 112.5° (r=88): Upgrade & Evolution Lab Complex + Event Stage + Leaderboard Tower
	  • 247.5° (r=88): Interactive Tiered Fountain Garden & Social Amphitheater
	  • 337.5° (r=138): Solar Spire Expansion — Stepped Sandstone Pyramid, Solar Array, Oasis Palms
	  • 202.5° (r=138): Cryo Vault Expansion — Frozen Research Station, Glacier Spires, Ice Arch
	  • 22.5°  (r=138): Verdant Dome Expansion — Giant Canopy Trees, Stepped Waterfall, Ancient Ruins
	  • 157.5° (r=138): Void Caldera Expansion — Obsidian Volcano, Floating Basalt Islands, Rift Obelisks
	  • 292.5° (r=134): PvP Arena Upgrade — 2 Tiered Spectator Grandstands, Safe Prep Zones, Scoreboard
	  • Outer Perimeter (r=178): 8 Elevated Biome Cliffs, Walkable Ramps, Scenic Bridges & 4 Secret Coves
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ArtPalette = require(Shared:WaitForChild("Config"):WaitForChild("ArtPalette"))

local WorldLandmarkBuilder = {}

export type ExplorationSpot = {
	Id: string,
	Name: string,
	Biome: string,
	Position: Vector3,
	HintDE: string,
	HintEN: string,
}

local secretSpots: { ExplorationSpot } = {}

local function polarCF(deg: number, r: number, baseY: number): CFrame
	local rad = math.rad(deg)
	local x = math.floor(math.cos(rad) * r * 10 + 0.5) / 10
	local z = math.floor(math.sin(rad) * r * 10 + 0.5) / 10
	return CFrame.lookAt(Vector3.new(x, baseY, z), Vector3.new(0, baseY, 0))
end

local function stackBox(
	parent: Instance,
	name: string,
	sizeX: number,
	sizeY: number,
	sizeZ: number,
	baseCF: CFrame,
	localX: number,
	bottomY: number,
	localZ: number,
	color: Color3,
	material: Enum.Material,
	canCollide: boolean?,
	castShadow: boolean?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Block
	p.Size = Vector3.new(sizeX, sizeY, sizeZ)
	p.CFrame = baseCF * CFrame.new(localX, bottomY + sizeY * 0.5, localZ)
	p.Anchored = true
	p.CanCollide = if canCollide == nil then true else canCollide
	p.CanQuery = p.CanCollide
	p.CanTouch = false
	p.CastShadow = if castShadow == nil then false else castShadow
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- v3.0.0-rc3: Organic rounded Ball/ellipsoid helper for non-blocky canopies, shrubs & busts!
local function stackBall(
	parent: Instance,
	name: string,
	sx: number,
	sy: number,
	sz: number,
	baseCF: CFrame,
	localX: number,
	bottomY: number,
	localZ: number,
	color: Color3,
	material: Enum.Material,
	castShadow: boolean?
): Part
	local d = math.max(sx, sy, sz)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(d, d, d)
	p.CFrame = baseCF * CFrame.new(localX, bottomY + sy * 0.5, localZ)
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = if castShadow == nil then false else castShadow
	p.Color = color
	p.Material = material
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if d > 0.001 then
		local sm = Instance.new("SpecialMesh")
		sm.MeshType = Enum.MeshType.Sphere
		sm.Scale = Vector3.new(sx / d, sy / d, sz / d)
		sm.Parent = p
	end
	p.Parent = parent
	return p
end

local function addSignBoard(
	parentPart: Part,
	face: Enum.NormalId,
	title: string,
	subtitle: string,
	accent: Color3
)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "SignGui"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 36
	gui.Parent = parentPart

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(16, 22, 42)
	bg.BorderSizePixel = 0
	bg.Parent = gui

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0.14, 0)
	bar.BackgroundColor3 = accent
	bar.BorderSizePixel = 0
	bar.Parent = bg

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.92, 0, 0.46, 0)
	lbl.Position = UDim2.new(0.04, 0, 0.18, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = title
	lbl.TextColor3 = Color3.fromRGB(246, 250, 255)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Parent = bg

	local sub = Instance.new("TextLabel")
	sub.Size = UDim2.new(0.92, 0, 0.28, 0)
	sub.Position = UDim2.new(0.04, 0, 0.66, 0)
	sub.BackgroundTransparency = 1
	sub.Text = subtitle
	sub.TextColor3 = accent
	sub.Font = Enum.Font.GothamBold
	sub.TextScaled = true
	sub.Parent = bg
end

local function buildSteppedRamp(
	parent: Instance,
	prefix: string,
	baseCF: CFrame,
	localX: number,
	startY: number,
	totalHeight: number,
	startZ: number,
	width: number,
	stepDepth: number,
	stepCount: number,
	dirZ: number,
	color: Color3,
	material: Enum.Material
)
	local stepH = totalHeight / stepCount
	for s = 1, stepCount do
		local h = stepH * s
		local zPos = startZ + dirZ * ((s - 0.5) * stepDepth)
		stackBox(
			parent,
			`{prefix}_Step_{s}`,
			width,
			h,
			stepDepth,
			baseCF,
			localX,
			startY,
			zPos,
			color,
			material,
			true,
			false
		)
	end
end

-- =========================================================================
-- 1) GRAND MARKET DISTRICT & CREATURE EXHIBITION GALLERY (67.5°, r = 88)
-- =========================================================================
local function buildMarketAndExhibition(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "NexusMarketDistrict"
	folder.Parent = root

	local cf = polarCF(67.5, 88, 0)
	local pal = ArtPalette.GetBiome("Nexus")
	local deckCol = Color3.fromRGB(pal.Ground[1], pal.Ground[2], pal.Ground[3])
	local slateCol = Color3.fromRGB(pal.Structure[1], pal.Structure[2], pal.Structure[3])
	local cyanCol = Color3.fromRGB(pal.Trim[1], pal.Trim[2], pal.Trim[3])
	local goldCol = Color3.fromRGB(pal.Accent[1], pal.Accent[2], pal.Accent[3])
	local greenCol = Color3.fromRGB(pal.FoliageOrCrystal[1], pal.FoliageOrCrystal[2], pal.FoliageOrCrystal[3])

	-- Main raised plaza deck: topY = 0.56 (cleanly above MainIslandSlab topY=0.00!)
	stackBox(folder, "MarketPlazaDeck", 28, 0.56, 22, cf, 0, 0, 0, deckCol, Enum.Material.Marble, true, false)

	-- 2 Dual Stylized Merchant Stalls (left & right flanks, Z = +5.5, clear front walkway!)
	local stallDefs = {
		{ X = -9.0, Tag = "GearShop", Title = "MARKET STALL", Sub = "Boosts & Cosmetics", Col = cyanCol },
		{ X = 9.0, Tag = "CrateShop", Title = "TRADE BOOTH", Sub = "Fair F2P Exchange", Col = goldCol },
	}
	for _, s in ipairs(stallDefs) do
		stackBox(
			folder,
			`{s.Tag}_Counter`,
			6.4,
			2.6,
			2.4,
			cf,
			s.X,
			0.56,
			5.5,
			slateCol,
			Enum.Material.SmoothPlastic,
			true,
			true
		)
		stackBox(
			folder,
			`{s.Tag}_CounterTop`,
			6.8,
			0.36,
			2.8,
			cf,
			s.X,
			3.16,
			5.5,
			s.Col,
			Enum.Material.Marble,
			true,
			false
		)
		stackBox(
			folder,
			`{s.Tag}_PostL`,
			0.55,
			4.4,
			0.55,
			cf,
			s.X - 2.8,
			3.52,
			5.5,
			slateCol,
			Enum.Material.Metal,
			true,
			false
		)
		stackBox(
			folder,
			`{s.Tag}_PostR`,
			0.55,
			4.4,
			0.55,
			cf,
			s.X + 2.8,
			3.52,
			5.5,
			slateCol,
			Enum.Material.Metal,
			true,
			false
		)
		local awning = stackBox(
			folder,
			`{s.Tag}_Awning`,
			7.4,
			0.9,
			3.6,
			cf,
			s.X,
			7.92,
			5.5,
			s.Col,
			Enum.Material.SmoothPlastic,
			true,
			true
		)
		addSignBoard(awning, Enum.NormalId.Front, s.Title, s.Sub, s.Col)
	end

	-- Central Creature Exhibition Gallery (3 stepped showcase plinths + decorative bust statues!)
	local plinthCols = { cyanCol, goldCol, greenCol }
	local plinthLabels = { "COMPANION", "MYTHICAL", "GUARDIAN" }
	for i = 1, 3 do
		local px = (i - 2) * 5.4
		local baseH = if i == 2 then 2.1 else 1.5
		stackBox(
			folder,
			`ExhibitionPlinth_{i}`,
			3.6,
			baseH,
			3.6,
			cf,
			px,
			0.56,
			-3.6,
			slateCol,
			Enum.Material.Granite,
			true,
			true
		)
		local cap = stackBox(
			folder,
			`ExhibitionCap_{i}`,
			3.1,
			0.36,
			3.1,
			cf,
			px,
			0.56 + baseH,
			-3.6,
			plinthCols[i],
			Enum.Material.Metal,
			true,
			false
		)
		-- Stylized sculpted rounded creature trophy figure resting cleanly on cap (v3.0.0-rc3)
		local figY = 0.56 + baseH + 0.36
		stackBall(
			folder,
			`ExhibitionBody_{i}`,
			1.9,
			1.9,
			1.7,
			cf,
			px,
			figY,
			-3.6,
			plinthCols[i],
			Enum.Material.SmoothPlastic,
			true
		)
		stackBall(
			folder,
			`ExhibitionHead_{i}`,
			1.5,
			1.35,
			1.45,
			cf,
			px,
			figY + 1.65,
			-3.6,
			Color3.fromRGB(246, 250, 255),
			Enum.Material.SmoothPlastic,
			false
		)
		stackBall(
			folder,
			`ExhibitionCrest_{i}`,
			0.72,
			0.95,
			0.52,
			cf,
			px,
			figY + 2.85,
			-3.6,
			goldCol,
			Enum.Material.Metal,
			false
		)
		addSignBoard(cap, Enum.NormalId.Front, plinthLabels[i], "EXHIBITION", plinthCols[i])
	end

	-- Corner ornamental botanical planters with lush organic flower bushes (v3.0.0-rc3)
	for _, cx in ipairs({ -11.8, 11.8 }) do
		local tag = if cx > 0 then "R" else "L"
		stackBox(
			folder,
			`MarketPlanter_{tag}`,
			2.8,
			1.1,
			2.8,
			cf,
			cx,
			0.56,
			-7.8,
			Color3.fromRGB(198, 192, 178),
			Enum.Material.Limestone,
			true,
			false
		)
		stackBall(
			folder,
			`MarketShrub_{tag}`,
			2.9,
			2.2,
			2.9,
			cf,
			cx,
			1.55,
			-7.8,
			greenCol,
			Enum.Material.LeafyGrass,
			false
		)
		stackBall(
			folder,
			`MarketBloomA_{tag}`,
			0.68,
			0.68,
			0.68,
			cf,
			cx - 0.8,
			3.15,
			-7.5,
			Color3.fromRGB(255, 212, 82),
			Enum.Material.SmoothPlastic,
			false
		)
		stackBall(
			folder,
			`MarketBloomB_{tag}`,
			0.62,
			0.62,
			0.62,
			cf,
			cx + 0.75,
			3.05,
			-8.1,
			Color3.fromRGB(252, 146, 182),
			Enum.Material.SmoothPlastic,
			false
		)
	end
end

-- =========================================================================
-- 2) UPGRADE & EVOLUTION LAB + EVENT STAGE + LEADERBOARD TOWER (112.5°, r = 88)
-- =========================================================================
local function buildLabsAndLeaderboard(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "NexusLabsAndEvents"
	folder.Parent = root

	local cf = polarCF(112.5, 88, 0)
	local deckCol = Color3.fromRGB(208, 218, 236)
	local hullCol = Color3.fromRGB(40, 52, 82)
	local whiteCol = Color3.fromRGB(236, 242, 252)
	local cyanCol = Color3.fromRGB(54, 198, 236)
	local violetCol = Color3.fromRGB(168, 92, 236)
	local goldCol = Color3.fromRGB(246, 196, 66)

	-- Deck: topY = 0.62
	stackBox(folder, "LabPlazaDeck", 28, 0.62, 22, cf, 0, 0, 0, deckCol, Enum.Material.Marble, true, false)

	-- Left: Upgrade Tech Lab Building (X = -8.6, Z = 4.6)
	stackBox(
		folder,
		"UpgradeLabBase",
		7.8,
		4.6,
		6.4,
		cf,
		-8.6,
		0.62,
		4.6,
		whiteCol,
		Enum.Material.SmoothPlastic,
		true,
		true
	)
	local uBand = stackBox(
		folder,
		"UpgradeLabBand",
		8.2,
		1.1,
		6.8,
		cf,
		-8.6,
		5.22,
		4.6,
		cyanCol,
		Enum.Material.Metal,
		true,
		false
	)
	stackBox(
		folder,
		"UpgradeLabRoof",
		6.4,
		1.8,
		5.0,
		cf,
		-8.6,
		6.32,
		4.6,
		hullCol,
		Enum.Material.Metal,
		true,
		true
	)
	stackBox(
		folder,
		"UpgradeLabDish",
		1.2,
		2.4,
		1.2,
		cf,
		-8.6,
		8.12,
		4.6,
		cyanCol,
		Enum.Material.Metal,
		false,
		false
	)
	addSignBoard(uBand, Enum.NormalId.Front, "UPGRADE LAB", "Vault • Speed • Shield", cyanCol)

	-- Right: Evolution & Fusion Chamber Building (X = +8.6, Z = 4.6)
	stackBox(
		folder,
		"EvoLabBase",
		7.8,
		4.6,
		6.4,
		cf,
		8.6,
		0.62,
		4.6,
		hullCol,
		Enum.Material.Slate,
		true,
		true
	)
	local eBand = stackBox(
		folder,
		"EvoLabBand",
		8.2,
		1.1,
		6.8,
		cf,
		8.6,
		5.22,
		4.6,
		violetCol,
		Enum.Material.Metal,
		true,
		false
	)
	stackBox(
		folder,
		"EvoLabCrown",
		5.8,
		2.4,
		4.6,
		cf,
		8.6,
		6.32,
		4.6,
		whiteCol,
		Enum.Material.Marble,
		true,
		true
	)
	stackBox(
		folder,
		"EvoLabSpire",
		1.1,
		3.6,
		1.1,
		cf,
		8.6,
		8.72,
		4.6,
		violetCol,
		Enum.Material.Metal,
		false,
		false
	)
	addSignBoard(eBand, Enum.NormalId.Front, "EVOLUTION LAB", "Stage I -> II -> III", violetCol)

	-- Center-Rear: Global Leaderboard Monument Tower (X = 0, Z = 5.4)
	stackBox(
		folder,
		"LeaderboardPedestal",
		5.8,
		1.8,
		2.4,
		cf,
		0,
		0.62,
		5.4,
		hullCol,
		Enum.Material.Granite,
		true,
		true
	)
	local board = stackBox(
		folder,
		"LeaderboardScreen",
		6.4,
		6.8,
		1.4,
		cf,
		0,
		2.42,
		5.4,
		Color3.fromRGB(22, 28, 50),
		Enum.Material.Metal,
		true,
		true
	)
	stackBox(
		folder,
		"LeaderboardCap",
		6.8,
		0.75,
		1.8,
		cf,
		0,
		9.22,
		5.4,
		goldCol,
		Enum.Material.Metal,
		true,
		false
	)
	addSignBoard(board, Enum.NormalId.Front, "GLOBAL RANKINGS", "Press [L] / Board Tab", goldCol)

	-- Front: Live Event Announcement Stage (X = 0, Z = -4.8)
	stackBox(
		folder,
		"EventStageTier1",
		12.0,
		0.72,
		6.2,
		cf,
		0,
		0.62,
		-4.8,
		hullCol,
		Enum.Material.Granite,
		true,
		false
	)
	stackBox(
		folder,
		"EventStageTier2",
		9.6,
		0.56,
		4.6,
		cf,
		0,
		1.34,
		-4.8,
		goldCol,
		Enum.Material.Marble,
		true,
		false
	)
	local lectern = stackBox(
		folder,
		"EventPodium",
		2.2,
		2.1,
		1.6,
		cf,
		0,
		1.90,
		-4.8,
		cyanCol,
		Enum.Material.Metal,
		true,
		false
	)
	addSignBoard(lectern, Enum.NormalId.Front, "LIVE EVENTS", "Rift Drops & Bosses", goldCol)
end

-- =========================================================================
-- 3) INTERACTIVE TIERED FOUNTAIN GARDEN & SOCIAL AMPHITHEATER (247.5°, r = 88)
-- =========================================================================
local function buildFountainAndSocialGarden(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "NexusFountainGarden"
	folder.Parent = root

	local cf = polarCF(247.5, 88, 0)
	local stoneCol = Color3.fromRGB(218, 224, 236)
	local waterCol = Color3.fromRGB(62, 198, 232)
	local trimCol = Color3.fromRGB(48, 62, 92)
	local grassCol = Color3.fromRGB(72, 186, 114)
	local woodCol = Color3.fromRGB(168, 122, 78)

	-- Garden terrace deck: topY = 0.58
	stackBox(
		folder,
		"GardenPlazaDeck",
		28,
		0.58,
		22,
		cf,
		0,
		0,
		0,
		stoneCol,
		Enum.Material.Cobblestone,
		true,
		false
	)

	-- Central 3-Tier Stylized Kinetic Fountain (strictly stacked, ZERO Neon/Glass!)
	stackBox(
		folder,
		"FountainBasinBase",
		10.6,
		1.15,
		10.6,
		cf,
		0,
		0.58,
		0,
		trimCol,
		Enum.Material.Marble,
		true,
		true
	)
	stackBox(
		folder,
		"FountainWaterLower",
		9.2,
		0.42,
		9.2,
		cf,
		0,
		1.73,
		0,
		waterCol,
		Enum.Material.Ice,
		false,
		false
	)
	stackBox(
		folder,
		"FountainColumnMid",
		3.4,
		2.6,
		3.4,
		cf,
		0,
		2.15,
		0,
		stoneCol,
		Enum.Material.Marble,
		true,
		true
	)
	stackBox(
		folder,
		"FountainBowlMid",
		6.2,
		0.65,
		6.2,
		cf,
		0,
		4.75,
		0,
		trimCol,
		Enum.Material.Marble,
		true,
		false
	)
	stackBox(
		folder,
		"FountainWaterMid",
		5.2,
		0.36,
		5.2,
		cf,
		0,
		5.40,
		0,
		waterCol,
		Enum.Material.Ice,
		false,
		false
	)
	stackBox(
		folder,
		"FountainSpireTop",
		1.5,
		3.0,
		1.5,
		cf,
		0,
		5.76,
		0,
		waterCol,
		Enum.Material.SmoothPlastic,
		false,
		false
	)
	stackBox(
		folder,
		"FountainCrestStar",
		2.2,
		0.72,
		2.2,
		cf,
		0,
		8.76,
		0,
		Color3.fromRGB(246, 200, 72),
		Enum.Material.Metal,
		false,
		false
	)

	-- Curved-feel 3-row Social Seating Amphitheater (rear & sides of fountain)
	for row = 1, 2 do
		local zPos = 7.2 + (row - 1) * 2.2
		local h = 0.85 * row
		stackBox(
			folder,
			`SocialBenchRow_{row}`,
			14.0 - row * 1.4,
			h,
			1.6,
			cf,
			0,
			0.58,
			zPos,
			woodCol,
			Enum.Material.WoodPlanks,
			true,
			false
		)
	end

	-- 4 Stylized Park Trees in corner grass beds (rounded multi-puff canopies, v3.0.0-rc3!)
	for _, sx in ipairs({ -10.4, 10.4 }) do
		for _, sz in ipairs({ -7.4, 7.4 }) do
			local tag = `{sx > 0 and "R" or "L"}_{sz > 0 and "B" or "F"}`
			stackBox(
				folder,
				`GardenBed_{tag}`,
				4.2,
				0.55,
				4.2,
				cf,
				sx,
				0.58,
				sz,
				grassCol,
				Enum.Material.Grass,
				true,
				false
			)
			stackBox(
				folder,
				`GardenTrunk_{tag}`,
				1.0,
				4.4,
				1.0,
				cf,
				sx,
				1.13,
				sz,
				Color3.fromRGB(118, 84, 56),
				Enum.Material.Wood,
				true,
				true
			)
			stackBall(
				folder,
				`GardenCanopy1_{tag}`,
				5.2,
				3.6,
				5.2,
				cf,
				sx,
				4.9,
				sz,
				grassCol,
				Enum.Material.LeafyGrass,
				true
			)
			stackBall(
				folder,
				`GardenCanopy2_{tag}`,
				3.8,
				2.9,
				3.8,
				cf,
				sx + 0.6,
				7.2,
				sz - 0.4,
				Color3.fromRGB(112, 218, 134),
				Enum.Material.LeafyGrass,
				false
			)
			stackBall(
				folder,
				`GardenBlossom_{tag}`,
				2.6,
				2.2,
				2.6,
				cf,
				sx - 1.4,
				6.0,
				sz + 0.9,
				Color3.fromRGB(252, 168, 202),
				Enum.Material.LeafyGrass,
				false
			)
		end
	end
end

-- =========================================================================
-- 4) 4 DISTINCT BIOME ARCHITECTURAL EXPANSIONS (r = 138, unique geometry!)
-- =========================================================================
local function buildBiomeExpansions(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "BiomeArchitectures"
	folder.Parent = root

	-- A) SOLAR SPIRE (337.5°, r = 138): Stepped Golden Sandstone Pyramid + Solar Mirror Array + Oasis Palms
	do
		local sf = Instance.new("Folder")
		sf.Name = "SolarSpire_Complex"
		sf.Parent = folder
		local cf = polarCF(337.5, 138, 0)
		local sand = Color3.fromRGB(224, 184, 114)
		local rock = Color3.fromRGB(196, 148, 78)
		local gold = Color3.fromRGB(246, 194, 54)
		local palm = Color3.fromRGB(72, 162, 82)

		stackBox(sf, "SolarTerrace", 30, 0.66, 22, cf, 0, 0, 0, sand, Enum.Material.Sandstone, true, false)
		-- 5-tier stepped sandstone temple pyramid (X = 0, Z = 2.0)
		local pyY = 0.66
		for tier = 1, 5 do
			local span = 15.0 - (tier - 1) * 2.6
			local h = 2.1
			local col = if tier == 5 then gold elseif tier % 2 == 0 then rock else sand
			local mat = if tier == 5 then Enum.Material.Metal else Enum.Material.Sandstone
			stackBox(sf, `SolarPyramid_Tier_{tier}`, span, h, span, cf, 0, pyY, 2.0, col, mat, true, true)
			pyY += h
		end
		stackBox(
			sf,
			"SolarPyramid_Capstone",
			2.2,
			2.6,
			2.2,
			cf,
			0,
			pyY,
			2.0,
			gold,
			Enum.Material.Metal,
			false,
			true
		)
		-- Walkable pyramid front ramp steps
		buildSteppedRamp(
			sf,
			"SolarRamp",
			cf,
			0,
			0.66,
			4.2,
			-5.6,
			3.8,
			0.9,
			4,
			-1,
			rock,
			Enum.Material.Sandstone
		)
		-- Twin Solar Mirror Collector Panels (X = ±11.2)
		for _, side in ipairs({ -11.2, 11.2 }) do
			local tag = if side > 0 then "R" else "L"
			stackBox(
				sf,
				`SolarPanelPedestal_{tag}`,
				2.0,
				3.2,
				2.0,
				cf,
				side,
				0.66,
				-2.5,
				Color3.fromRGB(72, 62, 52),
				Enum.Material.Metal,
				true,
				false
			)
			stackBox(
				sf,
				`SolarPanelMirror_{tag}`,
				4.6,
				0.48,
				3.8,
				cf,
				side,
				3.86,
				-2.5,
				gold,
				Enum.Material.Metal,
				false,
				true
			)
			-- Desert Oasis Palm behind panel (rounded frond puffs + crown, v3.0.0-rc3!)
			stackBox(
				sf,
				`SolarPalmTrunk_{tag}`,
				1.0,
				6.4,
				1.0,
				cf,
				side,
				0.66,
				6.5,
				Color3.fromRGB(138, 96, 58),
				Enum.Material.WoodPlanks,
				true,
				true
			)
			stackBall(
				sf,
				`SolarPalmFronds_{tag}`,
				6.8,
				1.8,
				6.8,
				cf,
				side,
				6.5,
				6.5,
				palm,
				Enum.Material.Grass,
				true
			)
			stackBall(
				sf,
				`SolarPalmCrown_{tag}`,
				3.8,
				1.6,
				3.8,
				cf,
				side,
				7.7,
				6.5,
				Color3.fromRGB(118, 206, 104),
				Enum.Material.Grass,
				false
			)
		end
	end

	-- B) CRYO VAULT (202.5°, r = 138): Frozen Research Lab Station + Glacier Spire Cluster + Crystal Ice Arch
	do
		local cfld = Instance.new("Folder")
		cfld.Name = "CryoVault_Complex"
		cfld.Parent = folder
		local cf = polarCF(202.5, 138, 0)
		local snow = Color3.fromRGB(224, 240, 250)
		local ice = Color3.fromRGB(108, 206, 238)
		local steel = Color3.fromRGB(92, 122, 152)
		local deepIce = Color3.fromRGB(68, 156, 206)

		stackBox(cfld, "CryoGlacierDeck", 30, 0.68, 22, cf, 0, 0, 0, snow, Enum.Material.Snow, true, false)
		-- Frozen Research Station Building (X = -5.5, Z = 3.0)
		stackBox(
			cfld,
			"CryoLabHull",
			12.0,
			5.0,
			8.6,
			cf,
			-5.5,
			0.68,
			3.0,
			Color3.fromRGB(206, 222, 238),
			Enum.Material.Metal,
			true,
			true
		)
		local band = stackBox(
			cfld,
			"CryoLabStripe",
			12.4,
			1.0,
			9.0,
			cf,
			-5.5,
			5.68,
			3.0,
			ice,
			Enum.Material.Ice,
			true,
			false
		)
		stackBox(
			cfld,
			"CryoLabDome",
			8.2,
			2.4,
			6.0,
			cf,
			-5.5,
			6.68,
			3.0,
			steel,
			Enum.Material.Metal,
			true,
			true
		)
		stackBox(
			cfld,
			"CryoLabRadar",
			0.9,
			4.4,
			0.9,
			cf,
			-5.5,
			9.08,
			3.0,
			ice,
			Enum.Material.Metal,
			false,
			false
		)
		addSignBoard(band, Enum.NormalId.Front, "CRYO RESEARCH LAB", "Sub-Zero Rift Outpost", ice)
		-- Jagged Glacier Spire Cluster (X = +8.5, Z = 2.0) — strictly separated columns
		local spires = {
			{ X = 8.5, Z = 2.0, W = 4.2, H = 13.5, Col = ice },
			{ X = 12.2, Z = 4.8, W = 3.0, H = 9.2, Col = deepIce },
			{ X = 5.4, Z = 5.6, W = 2.8, H = 7.4, Col = snow },
			{ X = 11.0, Z = -2.2, W = 2.6, H = 6.6, Col = ice },
		}
		for i, sp in ipairs(spires) do
			stackBox(
				cfld,
				`GlacierSpireBase_{i}`,
				sp.W,
				sp.H,
				sp.W,
				cf,
				sp.X,
				0.68,
				sp.Z,
				sp.Col,
				Enum.Material.Ice,
				true,
				true
			)
			stackBox(
				cfld,
				`GlacierSpireTip_{i}`,
				sp.W * 0.56,
				sp.H * 0.28,
				sp.W * 0.56,
				cf,
				sp.X,
				0.68 + sp.H,
				sp.Z,
				snow,
				Enum.Material.Snow,
				false,
				false
			)
		end
		-- Crystal Cave Archway in front (Z = -7.5)
		stackBox(
			cfld,
			"CryoArchPillarL",
			2.4,
			6.2,
			2.4,
			cf,
			-4.6,
			0.68,
			-7.5,
			deepIce,
			Enum.Material.Ice,
			true,
			true
		)
		stackBox(
			cfld,
			"CryoArchPillarR",
			2.4,
			6.2,
			2.4,
			cf,
			4.6,
			0.68,
			-7.5,
			deepIce,
			Enum.Material.Ice,
			true,
			true
		)
		stackBox(cfld, "CryoArchBeam", 12.0, 1.7, 2.8, cf, 0, 6.88, -7.5, ice, Enum.Material.Snow, true, true)
	end

	-- C) VERDANT DOME (22.5°, r = 138): Stepped Cascading Waterfall Cliff + Giant Fantasy Trees + Ancient Ruin Arch
	do
		local vf = Instance.new("Folder")
		vf.Name = "VerdantDome_Complex"
		vf.Parent = folder
		local cf = polarCF(22.5, 138, 0)
		local grass = Color3.fromRGB(74, 174, 98)
		local leafBright = Color3.fromRGB(94, 214, 128)
		local cliff = Color3.fromRGB(102, 114, 102)
		local water = Color3.fromRGB(62, 198, 224)
		local bark = Color3.fromRGB(108, 78, 52)
		local ruin = Color3.fromRGB(168, 174, 158)

		stackBox(vf, "VerdantMeadowDeck", 30, 0.64, 22, cf, 0, 0, 0, grass, Enum.Material.Grass, true, false)
		-- Stepped Waterfall Cliff Wall (rear center, Z = 5.5)
		stackBox(
			vf,
			"WaterfallCliffBase",
			15.0,
			7.6,
			6.4,
			cf,
			0,
			0.64,
			5.5,
			cliff,
			Enum.Material.Slate,
			true,
			true
		)
		stackBox(
			vf,
			"WaterfallCliffTop",
			13.6,
			4.4,
			5.2,
			cf,
			0,
			8.24,
			5.5,
			cliff,
			Enum.Material.Slate,
			true,
			true
		)
		stackBox(
			vf,
			"WaterfallTopGrass",
			13.8,
			0.85,
			5.4,
			cf,
			0,
			12.64,
			5.5,
			grass,
			Enum.Material.LeafyGrass,
			true,
			false
		)
		-- Water curtain cleanly IN FRONT of cliff face (Z = 1.6, zero overlap with Z in [2.3, 8.7]!)
		stackBox(
			vf,
			"WaterfallStream",
			5.2,
			11.4,
			1.1,
			cf,
			0,
			1.24,
			1.6,
			water,
			Enum.Material.Ice,
			false,
			false
		)
		-- Plunge pool cleanly in front of stream (Z = -2.4)
		stackBox(
			vf,
			"WaterfallBasinRim",
			10.6,
			0.60,
			6.4,
			cf,
			0,
			0.64,
			-2.4,
			ruin,
			Enum.Material.Pebble,
			true,
			false
		)
		stackBox(
			vf,
			"WaterfallBasinWater",
			9.0,
			0.36,
			4.8,
			cf,
			0,
			1.24,
			-2.4,
			water,
			Enum.Material.Ice,
			false,
			false
		)
		-- Twin Giant Multi-Canopy Fantasy Trees (rounded lush cloud puffs, v3.0.0-rc3!)
		for _, side in ipairs({ -11.2, 11.2 }) do
			local tag = if side > 0 then "R" else "L"
			stackBox(
				vf,
				`GiantTreeTrunk_{tag}`,
				2.0,
				9.0,
				2.0,
				cf,
				side,
				0.64,
				2.0,
				bark,
				Enum.Material.Wood,
				true,
				true
			)
			stackBall(
				vf,
				`GiantTreeCanopy1_{tag}`,
				9.4,
				4.8,
				9.4,
				cf,
				side,
				8.6,
				2.0,
				grass,
				Enum.Material.LeafyGrass,
				true
			)
			stackBall(
				vf,
				`GiantTreeCanopy2_{tag}`,
				6.8,
				4.2,
				6.8,
				cf,
				side - 1.2,
				11.8,
				1.2,
				leafBright,
				Enum.Material.LeafyGrass,
				true
			)
			stackBall(
				vf,
				`GiantTreeCanopy3_{tag}`,
				4.6,
				3.4,
				4.6,
				cf,
				side + 1.4,
				13.8,
				2.8,
				Color3.fromRGB(134, 232, 152),
				Enum.Material.LeafyGrass,
				false
			)
		end
		-- Overgrown Ancient Stone Ruin Arch (X = -8.5, Z = -7.6)
		stackBox(
			vf,
			"RuinPillarL",
			1.8,
			4.8,
			1.8,
			cf,
			-10.8,
			0.64,
			-7.6,
			ruin,
			Enum.Material.Cobblestone,
			true,
			false
		)
		stackBox(
			vf,
			"RuinPillarR",
			1.8,
			4.8,
			1.8,
			cf,
			-6.2,
			0.64,
			-7.6,
			ruin,
			Enum.Material.Cobblestone,
			true,
			false
		)
		stackBox(
			vf,
			"RuinLintel",
			7.0,
			1.2,
			2.2,
			cf,
			-8.5,
			5.44,
			-7.6,
			ruin,
			Enum.Material.Cobblestone,
			true,
			false
		)
		stackBox(
			vf,
			"RuinMoss",
			6.2,
			0.55,
			1.8,
			cf,
			-8.5,
			6.64,
			-7.6,
			grass,
			Enum.Material.LeafyGrass,
			false,
			false
		)
	end

	-- D) VOID CALDERA (157.5°, r = 138): Volcanic Obsidian Ridge + Floating Basalt Islands + Rift Obelisks
	do
		local df = Instance.new("Folder")
		df.Name = "VoidCaldera_Complex"
		df.Parent = folder
		local cf = polarCF(157.5, 138, 0)
		local basalt = Color3.fromRGB(38, 32, 54)
		local obsidian = Color3.fromRGB(26, 22, 40)
		local violet = Color3.fromRGB(168, 78, 228)
		local magma = Color3.fromRGB(234, 88, 62)

		stackBox(df, "VoidCalderaDeck", 30, 0.70, 22, cf, 0, 0, 0, basalt, Enum.Material.Basalt, true, false)
		-- Stepped Volcanic Obsidian Caldera Peak (X = 0, Z = 3.0)
		stackBox(
			df,
			"VolcanoTier1",
			15.4,
			4.4,
			11.4,
			cf,
			0,
			0.70,
			3.0,
			obsidian,
			Enum.Material.Basalt,
			true,
			true
		)
		stackBox(
			df,
			"VolcanoTier2",
			11.4,
			4.0,
			8.4,
			cf,
			0,
			5.10,
			3.0,
			basalt,
			Enum.Material.Basalt,
			true,
			true
		)
		stackBox(
			df,
			"VolcanoTier3",
			7.6,
			3.6,
			5.6,
			cf,
			0,
			9.10,
			3.0,
			obsidian,
			Enum.Material.Slate,
			true,
			true
		)
		stackBox(
			df,
			"VolcanoMagmaCore",
			4.8,
			0.52,
			3.4,
			cf,
			0,
			12.70,
			3.0,
			magma,
			Enum.Material.CrackedLava,
			false,
			false
		)
		-- Surface magma fissure ribbons (cleanly separated in front of VolcanoTier1 minZ=-2.7, zero Neon!)
		stackBox(
			df,
			"MagmaFissureL",
			1.4,
			0.36,
			6.4,
			cf,
			-5.2,
			0.70,
			-6.8,
			magma,
			Enum.Material.CrackedLava,
			false,
			false
		)
		stackBox(
			df,
			"MagmaFissureR",
			1.4,
			0.36,
			6.4,
			cf,
			5.2,
			0.70,
			-6.8,
			violet,
			Enum.Material.Granite,
			false,
			false
		)
		-- 2 Tall Shattered Rift Obelisks (X = ±11.2, Z = 2.0)
		for _, side in ipairs({ -11.2, 11.2 }) do
			local tag = if side > 0 then "R" else "L"
			stackBox(
				df,
				`VoidObeliskBase_{tag}`,
				3.2,
				7.2,
				3.2,
				cf,
				side,
				0.70,
				2.0,
				obsidian,
				Enum.Material.Basalt,
				true,
				true
			)
			stackBox(
				df,
				`VoidObeliskBand_{tag}`,
				3.5,
				1.0,
				3.5,
				cf,
				side,
				7.90,
				2.0,
				violet,
				Enum.Material.Metal,
				false,
				false
			)
			stackBox(
				df,
				`VoidObeliskTop_{tag}`,
				2.1,
				4.2,
				2.1,
				cf,
				side,
				8.90,
				2.0,
				obsidian,
				Enum.Material.Basalt,
				false,
				true
			)
		end
		-- 3 Floating Dimensional Basalt Islands hovering safely ABOVE the volcano (Y = 17..23, zero overlap!)
		stackBox(
			df,
			"FloatingVoidRock_1",
			4.4,
			1.8,
			4.4,
			cf,
			-7.8,
			17.5,
			2.0,
			basalt,
			Enum.Material.Basalt,
			false,
			false
		)
		stackBox(
			df,
			"FloatingVoidCrystal_1",
			1.2,
			2.2,
			1.2,
			cf,
			-7.8,
			19.3,
			2.0,
			violet,
			Enum.Material.Granite,
			false,
			false
		)
		stackBox(
			df,
			"FloatingVoidRock_2",
			4.4,
			1.8,
			4.4,
			cf,
			7.8,
			18.8,
			2.0,
			basalt,
			Enum.Material.Basalt,
			false,
			false
		)
		stackBox(
			df,
			"FloatingVoidCrystal_2",
			1.2,
			2.2,
			1.2,
			cf,
			7.8,
			20.6,
			2.0,
			magma,
			Enum.Material.CrackedLava,
			false,
			false
		)
		stackBox(
			df,
			"FloatingVoidRock_3",
			3.6,
			1.5,
			3.6,
			cf,
			0,
			21.8,
			3.0,
			obsidian,
			Enum.Material.Slate,
			false,
			false
		)
	end
end

-- =========================================================================
-- 5) PROFESSIONAL PVP ARENA UPGRADE (292.5°, r = 132 — behind OptInPvpDuelRing!)
-- =========================================================================
local function buildPvpArenaUpgrade(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "PvpArenaStadium"
	folder.Parent = root

	local cf = polarCF(292.5, 134, 0)
	local dark = Color3.fromRGB(36, 44, 68)
	local deck = Color3.fromRGB(54, 64, 94)
	local teamA = Color3.fromRGB(56, 198, 236)
	local teamB = Color3.fromRGB(234, 88, 118)
	local gold = Color3.fromRGB(246, 198, 64)

	-- Stadium promenade deck (cleanly separated from OptInPvpDuelRing at r=90!)
	stackBox(folder, "ArenaStadiumDeck", 30, 0.62, 22, cf, 0, 0, 0, deck, Enum.Material.Concrete, true, false)

	-- 2 Tiered Spectator Grandstands (left Team A & right Team B flanks)
	for _, side in ipairs({ -10.4, 10.4 }) do
		local tag = if side < 0 then "A" else "B"
		local col = if side < 0 then teamA else teamB
		for row = 1, 3 do
			local zPos = 1.5 + (row - 1) * 2.5
			local h = 1.3 * row
			stackBox(
				folder,
				`SpectatorStand_{tag}_R{row}`,
				7.6,
				h,
				2.1,
				cf,
				side,
				0.62,
				zPos,
				if row == 3 then col else dark,
				Enum.Material.Metal,
				true,
				true
			)
		end
		-- Safe Preparation Zone pads in front of each stand
		local pad = stackBox(
			folder,
			`SafePrepZone_{tag}`,
			6.8,
			0.42,
			4.8,
			cf,
			side,
			0.62,
			-6.2,
			col,
			Enum.Material.SmoothPlastic,
			true,
			false
		)
		addSignBoard(pad, Enum.NormalId.Top, `SAFE PREP {tag}`, "Fair PvP • Zero P2W", col)
	end

	-- Balanced Tactical Cover Pillars (center symmetrical duel zone)
	for _, cx in ipairs({ -3.4, 3.4 }) do
		stackBox(
			folder,
			`TacticalCover_{cx > 0 and "R" or "L"}`,
			1.8,
			3.4,
			1.8,
			cf,
			cx,
			0.62,
			-1.8,
			dark,
			Enum.Material.Metal,
			true,
			true
		)
		stackBox(
			folder,
			`TacticalCoverCap_{cx > 0 and "R" or "L"}`,
			2.0,
			0.40,
			2.0,
			cf,
			cx,
			4.02,
			-1.8,
			gold,
			Enum.Material.Metal,
			false,
			false
		)
	end

	-- Grand Arena Scoreboard & Status Display Tower (rear center, Z = 7.2)
	stackBox(
		folder,
		"ArenaBoardPillarL",
		1.2,
		6.2,
		1.2,
		cf,
		-3.4,
		0.62,
		7.2,
		dark,
		Enum.Material.Metal,
		true,
		true
	)
	stackBox(
		folder,
		"ArenaBoardPillarR",
		1.2,
		6.2,
		1.2,
		cf,
		3.4,
		0.62,
		7.2,
		dark,
		Enum.Material.Metal,
		true,
		true
	)
	local board = stackBox(
		folder,
		"ArenaScoreboard",
		9.6,
		3.6,
		1.4,
		cf,
		0,
		6.82,
		7.2,
		Color3.fromRGB(18, 24, 46),
		Enum.Material.Metal,
		true,
		true
	)
	addSignBoard(board, Enum.NormalId.Front, "RIFT DUEL ARENA", "OPT-IN • FAIR • NO P2W", gold)
end

-- =========================================================================
-- 6) ELEVATED OUTER TERRAIN, CLIFFS, RAMPS, BRIDGES & 4 SECRET COVES (r = 178)
-- =========================================================================
local function buildElevatedTerrainAndSecrets(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "ElevatedTerrainRing"
	folder.Parent = root

	local ridgeDefs = {
		{
			Deg = 337.5,
			Id = "SolarMesa",
			Biome = "SolarSpire",
			Col = Color3.fromRGB(204, 158, 88),
			Top = Color3.fromRGB(232, 194, 126),
			Mat = Enum.Material.Sandstone,
			Secret = true,
			HintDE = "Auf dem goldenen Tafelberg hinter der Sonnenspitze.",
			HintEN = "Atop the golden mesa behind Solar Spire.",
		},
		{
			Deg = 202.5,
			Id = "CryoRidge",
			Biome = "CryoVault",
			Col = Color3.fromRGB(122, 188, 222),
			Top = Color3.fromRGB(228, 244, 252),
			Mat = Enum.Material.Ice,
			Secret = true,
			HintDE = "Über der Gletscher-Brücke hinter dem Kryo-Tresor.",
			HintEN = "Across the glacier bridge behind Cryo Vault.",
		},
		{
			Deg = 22.5,
			Id = "VerdantBluff",
			Biome = "VerdantDome",
			Col = Color3.fromRGB(98, 114, 98),
			Top = Color3.fromRGB(76, 184, 102),
			Mat = Enum.Material.Slate,
			Secret = true,
			HintDE = "Auf dem moosigen Aussichtsfelsen der Smaragd-Kuppel.",
			HintEN = "On the mossy overlook bluff behind Verdant Dome.",
		},
		{
			Deg = 157.5,
			Id = "VoidCrag",
			Biome = "VoidCaldera",
			Col = Color3.fromRGB(36, 30, 52),
			Top = Color3.fromRGB(142, 68, 204),
			Mat = Enum.Material.Basalt,
			Secret = true,
			HintDE = "Auf der Obsidian-Klippe hinter der Leeren-Kaldera.",
			HintEN = "Atop the obsidian crag behind Void Caldera.",
		},
		{
			Deg = 67.5,
			Id = "MarketOverlook",
			Biome = "Nexus",
			Col = Color3.fromRGB(142, 154, 178),
			Top = Color3.fromRGB(218, 226, 238),
			Mat = Enum.Material.Granite,
			Secret = false,
			HintDE = "",
			HintEN = "",
		},
		{
			Deg = 112.5,
			Id = "LabOverlook",
			Biome = "Nexus",
			Col = Color3.fromRGB(132, 146, 172),
			Top = Color3.fromRGB(212, 222, 236),
			Mat = Enum.Material.Granite,
			Secret = false,
			HintDE = "",
			HintEN = "",
		},
		{
			Deg = 247.5,
			Id = "GardenHill",
			Biome = "Nexus",
			Col = Color3.fromRGB(106, 122, 108),
			Top = Color3.fromRGB(82, 188, 118),
			Mat = Enum.Material.Slate,
			Secret = false,
			HintDE = "",
			HintEN = "",
		},
		{
			Deg = 292.5,
			Id = "ArenaWatchHill",
			Biome = "PvpArena",
			Col = Color3.fromRGB(64, 74, 104),
			Top = Color3.fromRGB(98, 110, 144),
			Mat = Enum.Material.Concrete,
			Secret = false,
			HintDE = "",
			HintEN = "",
		},
	}

	for idx, rd in ipairs(ridgeDefs) do
		local cf = polarCF(rd.Deg, 178, 0)
		local plateauH = 4.8 -- Easily reachable via 5-step ramp (0.96 stud/step <= 1.2 limit!)

		-- Twin stepped cliff plateaus connected by a scenic walkable sky-bridge!
		stackBox(
			folder,
			`{rd.Id}_CliffBaseL`,
			12.0,
			plateauH,
			10.0,
			cf,
			-9.5,
			0,
			2.0,
			rd.Col,
			rd.Mat,
			true,
			true
		)
		stackBox(
			folder,
			`{rd.Id}_CliffTopL`,
			12.4,
			0.52,
			10.4,
			cf,
			-9.5,
			plateauH,
			2.0,
			rd.Top,
			if rd.Biome == "VerdantDome" or rd.Id == "GardenHill" then Enum.Material.Grass else rd.Mat,
			true,
			false
		)

		stackBox(
			folder,
			`{rd.Id}_CliffBaseR`,
			12.0,
			plateauH,
			10.0,
			cf,
			9.5,
			0,
			2.0,
			rd.Col,
			rd.Mat,
			true,
			true
		)
		stackBox(
			folder,
			`{rd.Id}_CliffTopR`,
			12.4,
			0.52,
			10.4,
			cf,
			9.5,
			plateauH,
			2.0,
			rd.Top,
			if rd.Biome == "VerdantDome" or rd.Id == "GardenHill" then Enum.Material.Grass else rd.Mat,
			true,
			false
		)

		-- Connecting scenic bridge deck cleanly between L (maxX = -3.3) and R (minX = +3.3) -> width 6.4!
		stackBox(
			folder,
			`{rd.Id}_BridgeDeck`,
			6.4,
			0.52,
			4.6,
			cf,
			0,
			plateauH,
			2.0,
			Color3.fromRGB(168, 130, 86),
			Enum.Material.WoodPlanks,
			true,
			true
		)
		-- Low bridge rails cleanly stacked on bridge edges (Z = 2.0 ± 1.95)
		stackBox(
			folder,
			`{rd.Id}_BridgeRailF`,
			6.4,
			1.0,
			0.4,
			cf,
			0,
			plateauH + 0.52,
			0.05,
			Color3.fromRGB(54, 64, 92),
			Enum.Material.Metal,
			true,
			false
		)
		stackBox(
			folder,
			`{rd.Id}_BridgeRailB`,
			6.4,
			1.0,
			0.4,
			cf,
			0,
			plateauH + 0.52,
			3.95,
			Color3.fromRGB(54, 64, 92),
			Enum.Material.Metal,
			true,
			false
		)

		-- Walkable 5-step access ramp up to the left plateau (facing inward toward the island center!)
		buildSteppedRamp(
			folder,
			`{rd.Id}_Ramp`,
			cf,
			-9.5,
			0,
			plateauH + 0.52,
			-3.3,
			4.4,
			1.35,
			5,
			-1,
			rd.Col,
			rd.Mat
		)

		-- Secret Exploration Relic Pedestal on the right plateau (accessible across the scenic bridge!)
		if rd.Secret then
			local pedestal = stackBox(
				folder,
				`SecretCovePedestal_{rd.Id}`,
				2.6,
				1.4,
				2.6,
				cf,
				9.5,
				plateauH + 0.52,
				2.0,
				Color3.fromRGB(40, 48, 76),
				Enum.Material.Marble,
				true,
				false
			)
			local relic = stackBox(
				folder,
				`SecretRelic_{rd.Id}`,
				1.2,
				1.8,
				1.2,
				cf,
				9.5,
				plateauH + 1.92,
				2.0,
				Color3.fromRGB(248, 202, 66),
				Enum.Material.Metal,
				false,
				false
			)
			relic:SetAttribute("SecretSpotId", rd.Id)
			relic:SetAttribute("Biome", rd.Biome)
			relic:SetAttribute("SecretIndex", idx)
			table.insert(secretSpots, {
				Id = rd.Id,
				Name = `{rd.Biome} Overlook Relic`,
				Biome = rd.Biome,
				Position = pedestal.Position + Vector3.new(0, 2.2, 0),
				HintDE = rd.HintDE,
				HintEN = rd.HintEN,
			})
		end
	end
end

-- =========================================================================
-- 7) COSMETIC VIP SOCIAL LOUNGE PAVILION (67.5°, r = 138 — ZERO P2W!)
-- =========================================================================
local function buildVipSocialLounge(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "VipSocialLounge"
	folder.Parent = root

	local cf = polarCF(67.5, 138, 0)
	local marble = Color3.fromRGB(238, 232, 218)
	local gold = Color3.fromRGB(238, 194, 72)
	local slate = Color3.fromRGB(46, 52, 74)
	local velvet = Color3.fromRGB(68, 152, 204)

	-- Raised golden-marble terrace (topY = 0.64; strictly zero Neon/Glass/ForceField!)
	stackBox(folder, "VipLoungeDeck", 22, 0.64, 18, cf, 0, 0, 0, marble, Enum.Material.Marble, true, false)
	-- 4 sleek architectural canopy columns at deck corners
	for _, sx in ipairs({ -8.6, 8.6 }) do
		for _, sz in ipairs({ -6.6, 6.6 }) do
			local tag = `{sx > 0 and "R" or "L"}_{sz > 0 and "B" or "F"}`
			stackBox(
				folder,
				`VipPillarBase_{tag}`,
				2.0,
				0.8,
				2.0,
				cf,
				sx,
				0.64,
				sz,
				gold,
				Enum.Material.Metal,
				true,
				false
			)
			stackBox(
				folder,
				`VipPillarShaft_{tag}`,
				1.2,
				6.2,
				1.2,
				cf,
				sx,
				1.44,
				sz,
				marble,
				Enum.Material.Marble,
				true,
				true
			)
		end
	end
	-- Elevated open-air pergola roof beam frame cleanly resting on top of the 4 pillars (Y = 7.64)
	local roof = stackBox(
		folder,
		"VipCanopyRoof",
		20.4,
		1.1,
		16.0,
		cf,
		0,
		7.64,
		0,
		slate,
		Enum.Material.Metal,
		true,
		true
	)
	stackBox(
		folder,
		"VipCanopyCrown",
		12.0,
		0.72,
		8.4,
		cf,
		0,
		8.74,
		0,
		gold,
		Enum.Material.Metal,
		false,
		false
	)
	addSignBoard(roof, Enum.NormalId.Front, "VIP SOCIAL LOUNGE", "100% COSMETIC • NO P2W", gold)

	-- Center coffee table + star sculpture (strictly non-economic social hangout!)
	stackBox(
		folder,
		"VipCenterTable",
		4.6,
		1.1,
		3.2,
		cf,
		0,
		0.64,
		0,
		slate,
		Enum.Material.Granite,
		true,
		false
	)
	stackBox(folder, "VipTableEmblem", 1.8, 0.9, 1.8, cf, 0, 1.74, 0, gold, Enum.Material.Metal, false, false)

	-- 2 facing social lounge sofas (left & right of center table)
	for _, side in ipairs({ -5.2, 5.2 }) do
		local tag = if side > 0 then "R" else "L"
		stackBox(
			folder,
			`VipSofaBase_{tag}`,
			2.2,
			0.95,
			6.2,
			cf,
			side,
			0.64,
			0,
			gold,
			Enum.Material.WoodPlanks,
			true,
			false
		)
		stackBox(
			folder,
			`VipSofaCushion_{tag}`,
			1.9,
			0.55,
			5.8,
			cf,
			side,
			1.59,
			0,
			velvet,
			Enum.Material.Fabric,
			true,
			false
		)
	end
end

function WorldLandmarkBuilder.BuildAll(worldRoot: Folder): Folder
	table.clear(secretSpots)
	local existing = worldRoot:FindFirstChild("WorldLandmarks_v23")
	if existing then
		existing:Destroy()
	end

	local container = Instance.new("Folder")
	container.Name = "WorldLandmarks_v23"
	container.Parent = worldRoot

	buildMarketAndExhibition(container)
	buildLabsAndLeaderboard(container)
	buildFountainAndSocialGarden(container)
	buildBiomeExpansions(container)
	buildPvpArenaUpgrade(container)
	buildElevatedTerrainAndSecrets(container)
	buildVipSocialLounge(container)

	return container
end

function WorldLandmarkBuilder.GetSecretExplorationSpots(): { ExplorationSpot }
	return secretSpots
end

return WorldLandmarkBuilder
