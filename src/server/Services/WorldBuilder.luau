--!strict
--[[
	WorldBuilder.luau
	STEAL & SURVIVE 2027 — Procedural Stylized 3D World Generator.
	Creates a vibrant, futuristic, mobile-performant world at server boot:
	  • Central Nexus Rift Plaza (glowing concentric rings, beacon spire, boss pad)
	  • 4 Distinct Biomes: Solar Spire, Cryo Vault, Verdant Bio-Dome, Void Caldera
	  • 8 Symmetrical Player Base Plots linked by illuminated neon speedways
	  • Elevated Astral Secret Sky Island (accessed via the viral Secret Portal event!)
	  • 3 Hidden Easter Egg Shrines
	  • Rich 2027 atmospheric lighting (Atmosphere, Bloom, ColorCorrection, SunRays)
]]

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local EventsConfig = require(Shared:WaitForChild("Config"):WaitForChild("Events"))

export type PlotAnchor = {
	Index: number,
	CFrame: CFrame, -- Oriented facing INWARD toward the Central Nexus!
	SpawnPosition: Vector3,
	AccentColor: Color3,
}

local WorldBuilder = {}

local plotAnchors: { PlotAnchor } = {}
local worldRoot: Folder? = nil
local secretIslandSpawn: Vector3 = Vector3.new(0, Constants.SECRET_ISLAND_HEIGHT + 5, 0)
local portalAnchorPos: Vector3 = Vector3.new(0, 5, -36)
local bossAnchorPos: Vector3 = Vector3.new(0, 26, 0)

local PLOT_ACCENTS = {
	Color3.fromRGB(38, 224, 255),
	Color3.fromRGB(255, 198, 52),
	Color3.fromRGB(62, 242, 152),
	Color3.fromRGB(204, 88, 255),
	Color3.fromRGB(255, 96, 156),
	Color3.fromRGB(92, 168, 255),
	Color3.fromRGB(255, 134, 58),
	Color3.fromRGB(120, 255, 242),
}

local function makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?,
	shape: Enum.PartType?,
	canCollide: boolean?,
	transparency: number?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Shape = shape or Enum.PartType.Block
	p.Anchored = true
	p.CanCollide = if canCollide ~= nil then canCollide else true
	p.Transparency = transparency or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = material ~= Enum.Material.Neon
	p.Parent = parent
	return p
end

local function setupAtmosphere()
	-- Clean existing post-processing to avoid duplicates
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:GetAttribute("SS27_Generated") then
			child:Destroy()
		end
	end

	Lighting.ClockTime = 17.6
	Lighting.Brightness = 2.4
	Lighting.Ambient = Color3.fromRGB(46, 54, 86)
	Lighting.OutdoorAmbient = Color3.fromRGB(62, 76, 118)
	Lighting.ColorShift_Top = Color3.fromRGB(82, 132, 212)
	Lighting.ColorShift_Bottom = Color3.fromRGB(26, 32, 64)
	Lighting.ExposureCompensation = 0.12
	Lighting.GlobalShadows = true

	local atmo = Instance.new("Atmosphere")
	atmo.Name = "SS27_Atmosphere"
	atmo.Density = 0.24
	atmo.Offset = 0.18
	atmo.Color = Color3.fromRGB(92, 134, 214)
	atmo.Decay = Color3.fromRGB(34, 24, 68)
	atmo.Glare = 0.35
	atmo.Haze = 1.6
	atmo:SetAttribute("SS27_Generated", true)
	atmo.Parent = Lighting

	local bloom = Instance.new("BloomEffect")
	bloom.Name = "SS27_Bloom"
	bloom.Intensity = 0.52
	bloom.Size = 22
	bloom.Threshold = 0.95
	bloom:SetAttribute("SS27_Generated", true)
	bloom.Parent = Lighting

	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "SS27_ColorCorrection"
	cc.Brightness = 0.03
	cc.Contrast = 0.12
	cc.Saturation = 0.22
	cc:SetAttribute("SS27_Generated", true)
	cc.Parent = Lighting

	local rays = Instance.new("SunRaysEffect")
	rays.Name = "SS27_SunRays"
	rays.Intensity = 0.08
	rays.Spread = 0.65
	rays:SetAttribute("SS27_Generated", true)
	rays.Parent = Lighting
end

local function buildCentralNexus(parent: Folder)
	local nexus = Instance.new("Folder")
	nexus.Name = "CentralNexus"
	nexus.Parent = parent

	-- Outer main island ground platform (rich deep slate cyber-stone)
	makePart(
		nexus,
		"MainIslandSlab",
		Vector3.new(12, 390, 390),
		CFrame.new(0, -6, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(22, 28, 48),
		Enum.Material.Slate,
		Enum.PartType.Cylinder
	)

	-- Outer glowing horizon ring rim
	makePart(
		nexus,
		"OuterHorizonRim",
		Vector3.new(2, 396, 396),
		CFrame.new(0, -1, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(38, 198, 255),
		Enum.Material.Neon,
		Enum.PartType.Cylinder,
		false,
		0.15
	)

	-- Concentric glowing Nexus Rift rings
	local rings = {
		{ r = 122, y = 0.2, color = Color3.fromRGB(36, 48, 82), mat = Enum.Material.SmoothPlastic },
		{ r = 114, y = 0.35, color = Color3.fromRGB(48, 212, 255), mat = Enum.Material.Neon },
		{ r = 108, y = 0.48, color = Color3.fromRGB(26, 36, 66), mat = Enum.Material.SmoothPlastic },
		{ r = 56, y = 0.65, color = Color3.fromRGB(192, 74, 255), mat = Enum.Material.Neon },
		{ r = 51, y = 0.78, color = Color3.fromRGB(28, 24, 58), mat = Enum.Material.Glass },
		{ r = 24, y = 0.96, color = Color3.fromRGB(64, 244, 255), mat = Enum.Material.Neon },
		{ r = 18, y = 1.12, color = Color3.fromRGB(22, 30, 56), mat = Enum.Material.SmoothPlastic },
	}
	for i, ring in ipairs(rings) do
		makePart(
			nexus,
			`NexusRing_{i}`,
			Vector3.new(0.45, ring.r, ring.r),
			CFrame.new(0, ring.y, 0) * CFrame.Angles(0, 0, math.rad(90)),
			ring.color,
			ring.mat,
			Enum.PartType.Cylinder,
			true,
			if ring.mat == Enum.Material.Glass then 0.2 else 0
		)
	end

	-- Central glowing sky beacon beam (instant visual landmark for first-30-seconds orientation!)
	makePart(
		nexus,
		"RiftBeaconBeam",
		Vector3.new(220, 4.2, 4.2),
		CFrame.new(0, 112, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(96, 232, 255),
		Enum.Material.Neon,
		Enum.PartType.Cylinder,
		false,
		0.72
	)

	-- Floating Nexus Obelisk Crystals around the Rift perimeter
	for i = 1, 8 do
		local angle = ((i - 0.5) / 8) * math.pi * 2
		local cx = math.cos(angle) * 44
		local cz = math.sin(angle) * 44
		local pillarBase = makePart(
			nexus,
			`NexusPylon_{i}`,
			Vector3.new(4.5, 9, 4.5),
			CFrame.new(cx, 4.5, cz) * CFrame.Angles(0, -angle, 0),
			Color3.fromRGB(34, 42, 74),
			Enum.Material.Metal
		)
		makePart(
			nexus,
			`NexusPylonTrim_{i}`,
			Vector3.new(4.9, 1.0, 4.9),
			pillarBase.CFrame * CFrame.new(0, 3.6, 0),
			if i % 2 == 0 then Color3.fromRGB(56, 224, 255) else Color3.fromRGB(214, 84, 255),
			Enum.Material.Neon,
			nil,
			false
		)
		local crystal = makePart(
			nexus,
			`FloatingCrystal_{i}`,
			Vector3.new(2.8, 6.2, 2.8),
			CFrame.new(cx, 15.5, cz) * CFrame.Angles(math.rad(18), angle, math.rad(18)),
			if i % 2 == 0 then Color3.fromRGB(72, 238, 255) else Color3.fromRGB(228, 96, 255),
			Enum.Material.Neon,
			nil,
			false,
			0.12
		)
		crystal:SetAttribute("BaseY", 15.5)
		crystal:SetAttribute("PhaseOffset", i * 0.8)
		CollectionService:AddTag(crystal, Constants.TAG_FLOATING_CRYSTAL)
	end

	-- Default safe lobby SpawnLocation at edge of Nexus plaza (players move to their assigned base on load)
	local lobbySpawn = Instance.new("SpawnLocation")
	lobbySpawn.Name = "LobbySpawn"
	lobbySpawn.Size = Vector3.new(10, 1, 10)
	lobbySpawn.CFrame = CFrame.new(0, 1.2, 34)
	lobbySpawn.Anchored = true
	lobbySpawn.CanCollide = true
	lobbySpawn.Color = Color3.fromRGB(38, 218, 255)
	lobbySpawn.Material = Enum.Material.Neon
	lobbySpawn.Duration = 0
	lobbySpawn.Neutral = true
	lobbySpawn.Transparency = 0.25
	lobbySpawn.Parent = nexus

	-- Floating welcome holographic sign facing lobby spawn
	local signPart = makePart(
		nexus,
		"RiftSign",
		Vector3.new(22, 6, 0.5),
		CFrame.new(0, 16, 0),
		Color3.fromRGB(16, 22, 42),
		Enum.Material.Glass,
		nil,
		false,
		1
	)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(300, 74)
	bb.MaxDistance = 160
	bb.Parent = signPart

	local t1 = Instance.new("TextLabel")
	t1.BackgroundTransparency = 1
	t1.Size = UDim2.new(1, 0, 0.56, 0)
	t1.Font = Enum.Font.FredokaOne
	t1.Text = "NEXUS RIFT ZONE"
	t1.TextColor3 = Color3.fromRGB(112, 244, 255)
	t1.TextStrokeTransparency = 0.15
	t1.TextScaled = true
	t1.Parent = bb

	local t2 = Instance.new("TextLabel")
	t2.BackgroundTransparency = 1
	t2.Position = UDim2.new(0, 0, 0.56, 0)
	t2.Size = UDim2.new(1, 0, 0.42, 0)
	t2.Font = Enum.Font.GothamBold
	t2.Text = "Grab Creatures • Carry Home • Earn Energy!"
	t2.TextColor3 = Color3.fromRGB(255, 224, 96)
	t2.TextStrokeTransparency = 0.2
	t2.TextScaled = true
	t2.Parent = bb
end

local function buildBiomes(parent: Folder)
	local biomes = Instance.new("Folder")
	biomes.Name = "Biomes"
	biomes.Parent = parent

	local configs = {
		{
			Name = "SolarSpire",
			Center = Vector3.new(84, 0.4, -84),
			Ground = Color3.fromRGB(168, 112, 48),
			Rock = Color3.fromRGB(118, 72, 34),
			Neon = Color3.fromRGB(255, 198, 52),
			Style = "spire",
		},
		{
			Name = "CryoVault",
			Center = Vector3.new(-84, 0.4, -84),
			Ground = Color3.fromRGB(72, 134, 178),
			Rock = Color3.fromRGB(122, 206, 242),
			Neon = Color3.fromRGB(148, 248, 255),
			Style = "crystal",
		},
		{
			Name = "VerdantDome",
			Center = Vector3.new(84, 0.4, 84),
			Ground = Color3.fromRGB(34, 98, 68),
			Rock = Color3.fromRGB(26, 68, 48),
			Neon = Color3.fromRGB(64, 248, 152),
			Style = "mushroom",
		},
		{
			Name = "VoidCaldera",
			Center = Vector3.new(-84, 0.4, 84),
			Ground = Color3.fromRGB(40, 24, 68),
			Rock = Color3.fromRGB(26, 16, 46),
			Neon = Color3.fromRGB(218, 74, 255),
			Style = "caldera",
		},
	}

	for _, b in ipairs(configs) do
		local folder = Instance.new("Folder")
		folder.Name = b.Name
		folder.Parent = biomes

		-- Biome ground disc
		makePart(
			folder,
			"GroundPad",
			Vector3.new(1.2, 64, 64),
			CFrame.new(b.Center) * CFrame.Angles(0, 0, math.rad(90)),
			b.Ground,
			Enum.Material.SmoothPlastic,
			Enum.PartType.Cylinder
		)
		makePart(
			folder,
			"RimGlow",
			Vector3.new(0.6, 66.5, 66.5),
			CFrame.new(b.Center + Vector3.new(0, 0.25, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			b.Neon,
			Enum.Material.Neon,
			Enum.PartType.Cylinder,
			false,
			0.18
		)

		-- Biome-specific landmarks (sculptural, colorful, low draw-call for mobile!)
		for i = 1, 5 do
			local ang = (i / 5) * math.pi * 2 + 0.4
			local dist = 19 + (i % 2) * 7
			local pos = b.Center + Vector3.new(math.cos(ang) * dist, 0, math.sin(ang) * dist)
			local height = 10 + (i * 3.8) % 14

			if b.Style == "mushroom" then
				makePart(
					folder,
					`Stem_{i}`,
					Vector3.new(height * 0.72, 2.4, 2.4),
					CFrame.new(pos + Vector3.new(0, height * 0.36, 0)) * CFrame.Angles(0, 0, math.rad(90)),
					Color3.fromRGB(186, 232, 206),
					Enum.Material.SmoothPlastic,
					Enum.PartType.Cylinder
				)
				makePart(
					folder,
					`Cap_{i}`,
					Vector3.new(7.5 + (i % 3) * 2.2, 3.2, 7.5 + (i % 3) * 2.2),
					CFrame.new(pos + Vector3.new(0, height * 0.72, 0)),
					b.Neon,
					Enum.Material.Neon,
					Enum.PartType.Ball,
					false,
					0.12
				)
			elseif b.Style == "crystal" then
				local c = makePart(
					folder,
					`IceShard_{i}`,
					Vector3.new(3.6, height, 3.6),
					CFrame.new(pos + Vector3.new(0, height * 0.42, 0))
						* CFrame.Angles(math.rad((i - 3) * 7), ang, math.rad((i % 2 == 0 and 12 or -12))),
					b.Neon,
					Enum.Material.Glass,
					nil,
					true,
					0.16
				)
				makePart(
					folder,
					`IceCore_{i}`,
					Vector3.new(1.5, height * 0.85, 1.5),
					c.CFrame,
					b.Neon,
					Enum.Material.Neon,
					nil,
					false
				)
			else
				makePart(
					folder,
					`Monolith_{i}`,
					Vector3.new(5.2, height, 5.2),
					CFrame.new(pos + Vector3.new(0, height * 0.48, 0))
						* CFrame.Angles(0, ang, math.rad(if b.Style == "caldera" then 10 else 0)),
					b.Rock,
					Enum.Material.Slate
				)
				makePart(
					folder,
					`MonolithBand_{i}`,
					Vector3.new(5.6, 1.2, 5.6),
					CFrame.new(pos + Vector3.new(0, height * 0.78, 0)) * CFrame.Angles(0, ang, 0),
					b.Neon,
					Enum.Material.Neon,
					nil,
					false
				)
			end
		end

		-- Biome nameplate
		local lblAnchor = makePart(
			folder,
			"SignAnchor",
			Vector3.new(1, 1, 1),
			CFrame.new(b.Center + Vector3.new(0, 15, 0)),
			b.Neon,
			Enum.Material.Neon,
			nil,
			false,
			1
		)
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(180, 40)
		bb.MaxDistance = 120
		bb.Parent = lblAnchor
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.Font = Enum.Font.FredokaOne
		lbl.TextScaled = true
		lbl.Text = string.upper(string.gsub(b.Name, "(%l)(%u)", "%1 %2"))
		lbl.TextColor3 = b.Neon
		lbl.TextStrokeTransparency = 0.2
		lbl.Parent = bb
	end
end

local function buildPlotSpeedwaysAndAnchors(parent: Folder)
	local roads = Instance.new("Folder")
	roads.Name = "Speedways"
	roads.Parent = parent

	table.clear(plotAnchors)
	for i = 1, Constants.MAX_PLAYERS_PER_SERVER do
		local angle = ((i - 1) / Constants.MAX_PLAYERS_PER_SERVER) * math.pi * 2
		local px = math.cos(angle) * Constants.PLOT_RING_RADIUS
		local pz = math.sin(angle) * Constants.PLOT_RING_RADIUS
		local pos = Vector3.new(px, 0.5, pz)
		local lookAtCenter = CFrame.lookAt(pos, Vector3.new(0, 0.5, 0))
		local accent = PLOT_ACCENTS[((i - 1) % #PLOT_ACCENTS) + 1]

		table.insert(plotAnchors, {
			Index = i,
			CFrame = lookAtCenter,
			SpawnPosition = (lookAtCenter * CFrame.new(0, 4, -20)).Position,
			AccentColor = accent,
		})

		-- Illuminated neon speedway straight from plot gate to Central Nexus!
		local roadStart = (lookAtCenter * CFrame.new(0, 0.15, -26)).Position
		local roadEnd = Vector3.new(math.cos(angle) * 56, 0.65, math.sin(angle) * 56)
		local roadMid = (roadStart + roadEnd) * 0.5
		local roadLen = (roadStart - roadEnd).Magnitude
		local roadCF = CFrame.lookAt(roadMid, roadEnd)

		makePart(
			roads,
			`Road_{i}`,
			Vector3.new(10, 0.45, roadLen),
			roadCF,
			Color3.fromRGB(28, 36, 62),
			Enum.Material.SmoothPlastic
		)
		makePart(
			roads,
			`RoadStripL_{i}`,
			Vector3.new(0.55, 0.55, roadLen),
			roadCF * CFrame.new(-4.8, 0.08, 0),
			accent,
			Enum.Material.Neon,
			nil,
			false
		)
		makePart(
			roads,
			`RoadStripR_{i}`,
			Vector3.new(0.55, 0.55, roadLen),
			roadCF * CFrame.new(4.8, 0.08, 0),
			accent,
			Enum.Material.Neon,
			nil,
			false
		)
		makePart(
			roads,
			`RoadCenter_{i}`,
			Vector3.new(0.7, 0.52, roadLen * 0.88),
			roadCF * CFrame.new(0, 0.06, 0),
			Color3.fromRGB(255, 255, 255),
			Enum.Material.Neon,
			nil,
			false,
			0.55
		)
	end
end

local function buildSecretSkyIsland(parent: Folder)
	local sky = Instance.new("Folder")
	sky.Name = "AstralSecretIsland"
	sky.Parent = parent

	local center = Vector3.new(
		Constants.SECRET_ISLAND_POS_X,
		Constants.SECRET_ISLAND_HEIGHT,
		Constants.SECRET_ISLAND_POS_Z
	)
	secretIslandSpawn = center + Vector3.new(0, 4, 14)

	makePart(
		sky,
		"AstralFloor",
		Vector3.new(5, 86, 86),
		CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(28, 18, 66),
		Enum.Material.Glass,
		Enum.PartType.Cylinder,
		true,
		0.08
	)
	makePart(
		sky,
		"AstralRim",
		Vector3.new(1.5, 90, 90),
		CFrame.new(center + Vector3.new(0, 2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(118, 255, 246),
		Enum.Material.Neon,
		Enum.PartType.Cylinder,
		false
	)

	-- Floating pillars & return pad
	for i = 1, 6 do
		local ang = (i / 6) * math.pi * 2
		local p = makePart(
			sky,
			`AstralCrystal_{i}`,
			Vector3.new(3.2, 12, 3.2),
			CFrame.new(center + Vector3.new(math.cos(ang) * 34, 9, math.sin(ang) * 34))
				* CFrame.Angles(math.rad(14), ang, 0),
			Color3.fromRGB(168, 92, 255),
			Enum.Material.Neon,
			nil,
			false,
			0.15
		)
		p:SetAttribute("BaseY", center.Y + 9)
		p:SetAttribute("PhaseOffset", i)
		CollectionService:AddTag(p, Constants.TAG_FLOATING_CRYSTAL)
	end

	-- Return teleport pad
	local retPad = makePart(
		sky,
		"ReturnPortalPad",
		Vector3.new(1.2, 10, 10),
		CFrame.new(center + Vector3.new(0, 3, -24)) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(64, 242, 255),
		Enum.Material.Neon,
		Enum.PartType.Cylinder
	)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Return to Nexus"
	prompt.ObjectText = "Exit Portal"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.Parent = retPad
	prompt.Triggered:Connect(function(player: Player)
		local char = player.Character
		if char and char.PrimaryPart then
			char:PivotTo(CFrame.new(0, 5, 32))
		end
	end)
end

local function buildEasterEggs(parent: Folder, onFound: ((Player, string, number, string) -> ())?)
	local eggsFolder = Instance.new("Folder")
	eggsFolder.Name = "EasterEggs"
	eggsFolder.Parent = parent

	for _, egg in ipairs(EventsConfig.EasterEggs) do
		local pos = Vector3.new(egg.Position[1], egg.Position[2], egg.Position[3])
		local relic = makePart(
			eggsFolder,
			egg.Id,
			Vector3.new(2.6, 3.2, 2.6),
			CFrame.new(pos) * CFrame.Angles(math.rad(25), 0, math.rad(25)),
			Color3.fromRGB(120, 255, 248),
			Enum.Material.Neon,
			Enum.PartType.Ball,
			false,
			0.08
		)
		relic:SetAttribute("BaseY", pos.Y)
		relic:SetAttribute("PhaseOffset", pos.X * 0.1)
		CollectionService:AddTag(relic, Constants.TAG_FLOATING_CRYSTAL)
		CollectionService:AddTag(relic, Constants.TAG_EASTER_EGG)

		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(120, 255, 248)
		light.Range = 12
		light.Brightness = 2
		light.Parent = relic

		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Inspect Relic"
		prompt.ObjectText = `Secret: {egg.Name}`
		prompt.HoldDuration = 0.5
		prompt.MaxActivationDistance = 10
		prompt.Parent = relic
		prompt.Triggered:Connect(function(player: Player)
			if onFound then
				onFound(player, egg.Id, egg.ShardReward, egg.Name)
			end
		end)
	end
end

function WorldBuilder.Build(onEasterEggFound: ((Player, string, number, string) -> ())?): Folder
	local existing = workspace:FindFirstChild("SS27_World")
	if existing then
		existing:Destroy()
	end
	-- Hide/remove default empty Baseplate if present in Studio template
	local defaultBaseplate = workspace:FindFirstChild("Baseplate")
	if defaultBaseplate then
		defaultBaseplate:Destroy()
	end

	setupAtmosphere()

	local root = Instance.new("Folder")
	root.Name = "SS27_World"
	root.Parent = workspace
	worldRoot = root

	buildCentralNexus(root)
	buildBiomes(root)
	buildPlotSpeedwaysAndAnchors(root)
	buildSecretSkyIsland(root)
	buildEasterEggs(root, onEasterEggFound)

	return root
end

function WorldBuilder.GetPlotAnchors(): { PlotAnchor }
	return plotAnchors
end

function WorldBuilder.GetPlotAnchor(index: number): PlotAnchor?
	return plotAnchors[index]
end

function WorldBuilder.GetSecretIslandSpawn(): Vector3
	return secretIslandSpawn
end

function WorldBuilder.GetPortalAnchor(): Vector3
	return portalAnchorPos
end

function WorldBuilder.GetBossAnchor(): Vector3
	return bossAnchorPos
end

function WorldBuilder.GetWorldRoot(): Folder?
	return worldRoot
end

function WorldBuilder.GetRandomBiomeSpawnPoint(biomeId: string): Vector3
	if biomeId == "AstralSecret" then
		local ang = math.random() * math.pi * 2
		local r = math.random() * 24
		return Vector3.new(
			Constants.SECRET_ISLAND_POS_X + math.cos(ang) * r,
			Constants.SECRET_ISLAND_HEIGHT + 5.2,
			Constants.SECRET_ISLAND_POS_Z + math.sin(ang) * r
		)
	end

	local centers: { [string]: { Vector3 | number } } = {
		Nexus = { Vector3.new(0, 3.6, 0), 42 },
		SolarSpire = { Vector3.new(84, 3.6, -84), 22 },
		CryoVault = { Vector3.new(-84, 3.6, -84), 22 },
		VerdantDome = { Vector3.new(84, 3.6, 84), 22 },
		VoidCaldera = { Vector3.new(-84, 3.6, 84), 22 },
	}
	local entry = centers[biomeId] or centers.Nexus
	local center = entry[1] :: Vector3
	local radius = entry[2] :: number
	local ang = math.random() * math.pi * 2
	local dist = 6 + math.sqrt(math.random()) * (radius - 6)
	return center + Vector3.new(math.cos(ang) * dist, 0, math.sin(ang) * dist)
end

return WorldBuilder
