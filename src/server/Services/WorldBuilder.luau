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
local Seasons = require(Shared:WaitForChild("Config"):WaitForChild("Seasons"))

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

	local season = Seasons.GetCurrent()
	Lighting.ClockTime = season.ClockTime
	Lighting.Brightness = 2.55
	Lighting.Ambient = Color3.fromRGB(48, 58, 92)
	Lighting.OutdoorAmbient = Color3.fromRGB(66, 82, 126)
	Lighting.ColorShift_Top = Color3.fromRGB(season.SkyColor[1], season.SkyColor[2], season.SkyColor[3])
	Lighting.ColorShift_Bottom = Color3.fromRGB(26, 32, 64)
	Lighting.ExposureCompensation = 0.14
	Lighting.GlobalShadows = true

	local atmo = Instance.new("Atmosphere")
	atmo.Name = "SS27_Atmosphere"
	atmo.Density = 0.23
	atmo.Offset = 0.18
	atmo.Color = Color3.fromRGB(season.SkyColor[1], season.SkyColor[2], season.SkyColor[3])
	atmo.Decay = Color3.fromRGB(season.DecayColor[1], season.DecayColor[2], season.DecayColor[3])
	atmo.Glare = 0.42
	atmo.Haze = 1.65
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

	-- Central glowing sky beacon beam (instant visual landmark for first-10-seconds orientation!)
	local beacon = makePart(
		nexus,
		"RiftBeaconBeam",
		Vector3.new(240, 4.6, 4.6),
		CFrame.new(0, 122, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(96, 238, 255),
		Enum.Material.Neon,
		Enum.PartType.Cylinder,
		false,
		0.66
	)
	-- Ambient rising Rift particle plume (mobile-friendly low rate!)
	local riftEmitter = Instance.new("ParticleEmitter")
	riftEmitter.Name = "NexusRiftPlume"
	riftEmitter.Color = ColorSequence.new(Color3.fromRGB(64, 244, 255), Color3.fromRGB(218, 86, 255))
	riftEmitter.LightEmission = 1
	riftEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.4),
		NumberSequenceKeypoint.new(0.5, 1.1),
		NumberSequenceKeypoint.new(1, 0),
	})
	riftEmitter.Lifetime = NumberRange.new(1.8, 3.2)
	riftEmitter.Rate = 16
	riftEmitter.Speed = NumberRange.new(4, 9)
	riftEmitter.SpreadAngle = Vector2.new(28, 28)
	riftEmitter.Parent = beacon

	-- 2027 Grand Lobby Centerpiece: 3 Counter-Rotating Holographic Orbital Astrolabe Rings!
	local orbitalSpecs = {
		{
			name = "AstrolabeOuter",
			d = 52,
			y = 34,
			tiltX = 24,
			tiltZ = 18,
			speed = 0.45,
			color = Color3.fromRGB(56, 232, 255),
		},
		{
			name = "AstrolabeMid",
			d = 38,
			y = 34,
			tiltX = -32,
			tiltZ = 22,
			speed = -0.72,
			color = Color3.fromRGB(216, 86, 255),
		},
		{
			name = "AstrolabeInner",
			d = 24,
			y = 34,
			tiltX = 16,
			tiltZ = -36,
			speed = 1.05,
			color = Color3.fromRGB(255, 224, 96),
		},
	}
	for _, spec in ipairs(orbitalSpecs) do
		local ring = makePart(
			nexus,
			spec.name,
			Vector3.new(0.75, spec.d, spec.d),
			CFrame.new(0, spec.y, 0) * CFrame.Angles(math.rad(spec.tiltX), 0, math.rad(90 + spec.tiltZ)),
			spec.color,
			Enum.Material.ForceField,
			Enum.PartType.Cylinder,
			false,
			0.18
		)
		ring:SetAttribute("SpinSpeed", spec.speed)
		ring:SetAttribute("TiltX", spec.tiltX)
		ring:SetAttribute("TiltZ", spec.tiltZ)
		CollectionService:AddTag(ring, Constants.TAG_SPIN_RING)
	end

	-- 8 Grand Speedway Entry Portal Arches around the Central Nexus Amphitheater!
	for i = 1, 8 do
		local ang = ((i - 1) / 8) * math.pi * 2
		local archPos = Vector3.new(math.cos(ang) * 57, 0.8, math.sin(ang) * 57)
		local archCF = CFrame.lookAt(archPos, Vector3.new(0, 0.8, 0))
		local col = PLOT_ACCENTS[i]
		makePart(
			nexus,
			`ArchPillarL_{i}`,
			Vector3.new(1.8, 12.5, 2.2),
			archCF * CFrame.new(-6.0, 6.2, 0),
			Color3.fromRGB(32, 42, 74),
			Enum.Material.Metal
		)
		makePart(
			nexus,
			`ArchPillarR_{i}`,
			Vector3.new(1.8, 12.5, 2.2),
			archCF * CFrame.new(6.0, 6.2, 0),
			Color3.fromRGB(32, 42, 74),
			Enum.Material.Metal
		)
		makePart(
			nexus,
			`ArchTop_{i}`,
			Vector3.new(14.2, 1.5, 2.2),
			archCF * CFrame.new(0, 12.8, 0),
			col,
			Enum.Material.Neon,
			nil,
			false,
			0.08
		)
		makePart(
			nexus,
			`ArchTrimL_{i}`,
			Vector3.new(0.5, 11.6, 2.45),
			archCF * CFrame.new(-5.1, 6.0, 0),
			col,
			Enum.Material.Neon,
			nil,
			false
		)
		makePart(
			nexus,
			`ArchTrimR_{i}`,
			Vector3.new(0.5, 11.6, 2.45),
			archCF * CFrame.new(5.1, 6.0, 0),
			col,
			Enum.Material.Neon,
			nil,
			false
		)
	end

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
	lobbySpawn.Enabled = true
	lobbySpawn.AllowTeamChangeOnTouch = false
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

		-- Biome-specific Hero Centerpiece Landmark (elevated 2027 stylized architecture!)
		if b.Style == "spire" then
			-- Stepped Golden Solar Sun-Temple + orbiting Plasma Sun Ring
			for tier = 1, 3 do
				local sz = 20 - (tier - 1) * 5.2
				makePart(
					folder,
					`SunTempleTier_{tier}`,
					Vector3.new(sz, 3.2, sz),
					CFrame.new(b.Center + Vector3.new(0, (tier - 0.5) * 3.2, 0)),
					b.Rock,
					Enum.Material.Sandstone
				)
				makePart(
					folder,
					`SunTempleTrim_{tier}`,
					Vector3.new(sz + 0.5, 0.45, sz + 0.5),
					CFrame.new(b.Center + Vector3.new(0, tier * 3.2, 0)),
					b.Neon,
					Enum.Material.Neon,
					nil,
					false
				)
			end
			local sunOrb = makePart(
				folder,
				"SolarCoreOrb",
				Vector3.new(6, 6, 6),
				CFrame.new(b.Center + Vector3.new(0, 15.5, 0)),
				b.Neon,
				Enum.Material.Neon,
				Enum.PartType.Ball,
				false
			)
			sunOrb:SetAttribute("BaseY", 15.5)
			sunOrb:SetAttribute("PhaseOffset", 0.5)
			CollectionService:AddTag(sunOrb, Constants.TAG_FLOATING_CRYSTAL)
		elseif b.Style == "crystal" then
			-- Translucent Cryo Aurora Cathedral Spire + shimmering hovering ring
			makePart(
				folder,
				"CryoCathedral",
				Vector3.new(7.5, 24, 7.5),
				CFrame.new(b.Center + Vector3.new(0, 12, 0)) * CFrame.Angles(0, math.rad(45), 0),
				b.Neon,
				Enum.Material.Glass,
				nil,
				true,
				0.24
			)
			makePart(
				folder,
				"CryoCathedralCore",
				Vector3.new(2.8, 22, 2.8),
				CFrame.new(b.Center + Vector3.new(0, 12, 0)),
				Color3.fromRGB(196, 252, 255),
				Enum.Material.Neon,
				nil,
				false
			)
			local auroraRing = makePart(
				folder,
				"CryoAuroraRing",
				Vector3.new(0.6, 28, 28),
				CFrame.new(b.Center + Vector3.new(0, 21, 0)) * CFrame.Angles(math.rad(14), 0, math.rad(90)),
				Color3.fromRGB(112, 255, 232),
				Enum.Material.ForceField,
				Enum.PartType.Cylinder,
				false,
				0.22
			)
			auroraRing:SetAttribute("SpinSpeed", 0.55)
			auroraRing:SetAttribute("TiltX", 14)
			auroraRing:SetAttribute("TiltZ", 0)
			CollectionService:AddTag(auroraRing, Constants.TAG_SPIN_RING)
		elseif b.Style == "mushroom" then
			-- Geodesic Emerald Bio-Arch + luminous Nectar Pond
			makePart(
				folder,
				"NectarPond",
				Vector3.new(0.4, 22, 22),
				CFrame.new(b.Center + Vector3.new(0, 0.72, 0)) * CFrame.Angles(0, 0, math.rad(90)),
				Color3.fromRGB(72, 255, 198),
				Enum.Material.Neon,
				Enum.PartType.Cylinder,
				false,
				0.28
			)
			for rib = 1, 2 do
				local bioArch = makePart(
					folder,
					`BioDomeRib_{rib}`,
					Vector3.new(1.1, 44, 44),
					CFrame.new(b.Center + Vector3.new(0, 4, 0)) * CFrame.Angles(0, math.rad(rib * 90), 0),
					b.Neon,
					Enum.Material.ForceField,
					Enum.PartType.Cylinder,
					false,
					0.35
				)
				bioArch.CanCollide = false
			end
		elseif b.Style == "caldera" then
			-- Swirling Void Abyss Core + Levitating Fractured Rune Ring
			makePart(
				folder,
				"AbyssPool",
				Vector3.new(0.4, 24, 24),
				CFrame.new(b.Center + Vector3.new(0, 0.74, 0)) * CFrame.Angles(0, 0, math.rad(90)),
				Color3.fromRGB(198, 48, 255),
				Enum.Material.Neon,
				Enum.PartType.Cylinder,
				false,
				0.18
			)
			local voidRing = makePart(
				folder,
				"VoidOrbital",
				Vector3.new(0.65, 24, 24),
				CFrame.new(b.Center + Vector3.new(0, 14, 0)) * CFrame.Angles(math.rad(-22), 0, math.rad(90)),
				Color3.fromRGB(232, 72, 255),
				Enum.Material.ForceField,
				Enum.PartType.Cylinder,
				false,
				0.2
			)
			voidRing:SetAttribute("SpinSpeed", -0.85)
			voidRing:SetAttribute("TiltX", -22)
			voidRing:SetAttribute("TiltZ", 12)
			CollectionService:AddTag(voidRing, Constants.TAG_SPIN_RING)
		end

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
			SpawnPosition = (lookAtCenter * CFrame.new(0, Constants.SAFE_SPAWN_Y_OFFSET, -20)).Position,
			AccentColor = accent,
		})

		-- Visible, solid, anchored base foundation pad for EVERY plot (1..8) so all 8 bases
		-- are clearly visible and walkable even in single-player Studio Play Solo (F5)!
		local padW = Constants.PLOT_SIZE_X + 2
		local padD = Constants.PLOT_SIZE_Z + 2
		makePart(
			roads,
			`PlotPad_{i}`,
			Vector3.new(padW, 0.8, padD),
			lookAtCenter * CFrame.new(0, -0.35, 0),
			Color3.fromRGB(24, 32, 56),
			Enum.Material.Slate
		)
		-- Glowing perimeter frame around each plot pad
		makePart(
			roads,
			`PlotPadTrimF_{i}`,
			Vector3.new(padW + 0.5, 0.3, 0.6),
			lookAtCenter * CFrame.new(0, 0.1, -padD * 0.5),
			accent,
			Enum.Material.Neon,
			nil,
			false,
			0.18
		)
		makePart(
			roads,
			`PlotPadTrimB_{i}`,
			Vector3.new(padW + 0.5, 0.3, 0.6),
			lookAtCenter * CFrame.new(0, 0.1, padD * 0.5),
			accent,
			Enum.Material.Neon,
			nil,
			false,
			0.18
		)
		makePart(
			roads,
			`PlotPadTrimL_{i}`,
			Vector3.new(0.6, 0.3, padD + 0.5),
			lookAtCenter * CFrame.new(-padW * 0.5, 0.1, 0),
			accent,
			Enum.Material.Neon,
			nil,
			false,
			0.18
		)
		makePart(
			roads,
			`PlotPadTrimR_{i}`,
			Vector3.new(0.6, 0.3, padD + 0.5),
			lookAtCenter * CFrame.new(padW * 0.5, 0.1, 0),
			accent,
			Enum.Material.Neon,
			nil,
			false,
			0.18
		)
		-- Subtle corner beacon markers so empty plots are unmistakable landmarks from the Nexus
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				makePart(
					roads,
					`PlotMarker_{i}_{sx}_{sz}`,
					Vector3.new(1.1, 4.2, 1.1),
					lookAtCenter * CFrame.new(sx * (padW * 0.5 - 0.8), 2.1, sz * (padD * 0.5 - 0.8)),
					accent,
					Enum.Material.Neon,
					nil,
					false,
					0.32
				)
			end
		end
		local plotSignAnchor = makePart(
			roads,
			`PlotSignAnchor_{i}`,
			Vector3.new(1, 1, 1),
			lookAtCenter * CFrame.new(0, 7.5, padD * 0.42),
			accent,
			Enum.Material.Neon,
			nil,
			false,
			1
		)
		local pbb = Instance.new("BillboardGui")
		pbb.Size = UDim2.fromOffset(150, 32)
		pbb.MaxDistance = 175
		pbb.Parent = plotSignAnchor
		local plbl = Instance.new("TextLabel")
		plbl.BackgroundTransparency = 1
		plbl.Size = UDim2.fromScale(1, 1)
		plbl.Font = Enum.Font.FredokaOne
		plbl.TextScaled = true
		plbl.Text = `BASE PLOT #{i}`
		plbl.TextColor3 = accent
		plbl.TextStrokeTransparency = 0.25
		plbl.Parent = pbb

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
		-- Floating crystal highway lanterns guiding player eye into Nexus in <2 seconds!
		for ln = 1, 2 do
			local offsetZ = (ln == 1 and -roadLen * 0.26 or roadLen * 0.26)
			for _, side in ipairs({ -6.2, 6.2 }) do
				local lamp = makePart(
					roads,
					`RoadLantern_{i}_{ln}_{side > 0 and "R" or "L"}`,
					Vector3.new(0.95, 2.2, 0.95),
					roadCF * CFrame.new(side, 5.2, offsetZ) * CFrame.Angles(math.rad(15), 0, math.rad(15)),
					accent,
					Enum.Material.Neon,
					nil,
					false,
					0.15
				)
				lamp:SetAttribute("BaseY", (roadCF * CFrame.new(side, 5.2, offsetZ)).Position.Y)
				lamp:SetAttribute("PhaseOffset", i * 0.5 + ln)
				CollectionService:AddTag(lamp, Constants.TAG_FLOATING_CRYSTAL)
			end
		end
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
		if not char then
			return
		end
		local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
		if hrp and hrp:IsA("BasePart") then
			pcall(function()
				local anyPlayer: any = player
				anyPlayer:RequestStreamAroundAsync(Vector3.new(0, Constants.SAFE_LOBBY_SPAWN_Y, 32))
				local anyHrp: any = hrp
				anyHrp.AssemblyLinearVelocity = Vector3.zero
				anyHrp.AssemblyAngularVelocity = Vector3.zero
			end)
			char:PivotTo(CFrame.lookAt(Vector3.new(0, Constants.SAFE_LOBBY_SPAWN_Y, 32), Vector3.new(0, Constants.SAFE_LOBBY_SPAWN_Y, 0)))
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

local function buildAnimatedWorldPortalsAndPvpRing(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "WorldPortalsAndArena"
	folder.Parent = root

	-- 4 Animated World Gateway Portals arranged around the outer Nexus plaza
	local portals = {
		{
			Id = "solar_kingdom",
			Label = "SOLAR KINGDOM",
			Pos = Vector3.new(44, 0, -44),
			Color = Color3.fromRGB(255, 186, 46),
		},
		{
			Id = "frozen_empire",
			Label = "FROZEN EMPIRE",
			Pos = Vector3.new(-44, 0, -44),
			Color = Color3.fromRGB(126, 238, 255),
		},
		{
			Id = "crystal_forest",
			Label = "CRYSTAL FOREST",
			Pos = Vector3.new(44, 0, 44),
			Color = Color3.fromRGB(74, 244, 168),
		},
		{
			Id = "secret_void_dimension",
			Label = "VOID & WORLDS",
			Pos = Vector3.new(-44, 0, 44),
			Color = Color3.fromRGB(188, 68, 255),
		},
	}
	for _, p in ipairs(portals) do
		local frame = Instance.new("Part")
		frame.Name = `WorldPortalFrame_{p.Id}`
		frame.Anchored = true
		frame.CanCollide = false
		frame.Shape = Enum.PartType.Cylinder
		frame.Size = Vector3.new(1.2, 13.5, 13.5)
		frame.CFrame = CFrame.lookAt(p.Pos + Vector3.new(0, 7.2, 0), Vector3.new(0, 7.2, 0))
			* CFrame.Angles(0, math.rad(90), 0)
		frame.Material = Enum.Material.Neon
		frame.Color = p.Color
		frame.Transparency = 0.25
		frame:SetAttribute("WorldId", p.Id)
		CollectionService:AddTag(frame, Constants.TAG_WORLD_PORTAL)
		frame.Parent = folder

		local vortex = Instance.new("Part")
		vortex.Name = `WorldPortalVortex_{p.Id}`
		vortex.Anchored = true
		vortex.CanCollide = false
		vortex.Shape = Enum.PartType.Cylinder
		vortex.Size = Vector3.new(0.4, 10.6, 10.6)
		vortex.CFrame = frame.CFrame
		vortex.Material = Enum.Material.ForceField
		vortex.Color = p.Color
		vortex.Transparency = 0.15
		vortex.Parent = folder

		local bb = Instance.new("BillboardGui")
		bb.Name = "PortalSign"
		bb.Size = UDim2.fromOffset(180, 38)
		bb.StudsOffset = Vector3.new(0, 8.5, 0)
		bb.MaxDistance = 95
		bb.Parent = frame
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.Font = Enum.Font.FredokaOne
		lbl.TextScaled = true
		lbl.Text = `🌀 {p.Label}`
		lbl.TextColor3 = p.Color
		lbl.TextStrokeTransparency = 0.2
		lbl.Parent = bb
	end

	-- Optional Opt-In PvP Neon Duel Ring (north-east terrace — ZERO forced combat!)
	local arenaCenter = Vector3.new(0, 1.2, -96)
	local ring = Instance.new("Part")
	ring.Name = "OptInPvpDuelRing"
	ring.Anchored = true
	ring.CanCollide = true
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(1.2, 34, 34)
	ring.CFrame = CFrame.new(arenaCenter) * CFrame.Angles(0, 0, math.rad(90))
	ring.Material = Enum.Material.SmoothPlastic
	ring.Color = Color3.fromRGB(22, 28, 52)
	ring.Parent = folder

	local trim = Instance.new("Part")
	trim.Name = "OptInPvpRingTrim"
	trim.Anchored = true
	trim.CanCollide = false
	trim.Shape = Enum.PartType.Cylinder
	trim.Size = Vector3.new(0.5, 36.2, 36.2)
	trim.CFrame = CFrame.new(arenaCenter + Vector3.new(0, 0.35, 0)) * CFrame.Angles(0, 0, math.rad(90))
	trim.Material = Enum.Material.Neon
	trim.Color = Color3.fromRGB(255, 92, 138)
	trim.Transparency = 0.3
	trim.Parent = folder

	for i = 1, 6 do
		local ang = (i / 6) * math.pi * 2
		local post = Instance.new("Part")
		post.Name = `ArenaPylon_{i}`
		post.Anchored = true
		post.Size = Vector3.new(1.4, 8, 1.4)
		post.CFrame = CFrame.new(arenaCenter + Vector3.new(math.cos(ang) * 17.5, 4.2, math.sin(ang) * 17.5))
		post.Material = Enum.Material.Neon
		post.Color = Color3.fromRGB(82, 232, 255)
		post.Parent = folder
	end
end

function WorldBuilder.GetBiomeFastTravelCFrame(worldId: string): CFrame?
	local map: { [string]: CFrame } = {
		nexus_city = CFrame.new(0, 5.5, 22),
		solar_kingdom = CFrame.new(76, 5.5, -76),
		frozen_empire = CFrame.new(-76, 5.5, -76),
		crystal_forest = CFrame.new(76, 5.5, 76),
		verdant_dome = CFrame.new(76, 5.5, 76),
		void_caldera = CFrame.new(-76, 5.5, 76),
		pvp_arena = CFrame.new(0, 5.5, -88),
	}
	return map[worldId]
end

local function ensurePersistentSafetySubFloor(root: Folder)
	-- Keep the .rbxlx-embedded SS27_StarterSafeZone INTACT as a permanent backup sub-floor (top Y = -0.25)
	-- so there is never a single frame without solid anchored ground beneath the entire 420x420 arena!
	local existingSafe = workspace:FindFirstChild("SS27_StarterSafeZone")
	if existingSafe then
		-- Once LobbySpawn is built inside SS27_World (Y=1.2), keep StarterSafeFloor solid & disable duplicate spawn
		local starterSpawn = existingSafe:FindFirstChild("StarterSpawnLocation")
		if starterSpawn and starterSpawn:IsA("SpawnLocation") then
			(starterSpawn :: any).Enabled = false
			starterSpawn.Transparency = 1
		end
		return
	end

	-- When running via Rojo serve on a blank place (no embedded SS27_StarterSafeZone), create a solid
	-- backup rectangular sub-floor underneath the circular MainIslandSlab so zero void-gaps exist.
	local safetyModel = Instance.new("Model")
	safetyModel.Name = "SafetySubFloor"
	pcall(function()
		(safetyModel :: any).ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	end)
	safetyModel.Parent = root

	makePart(
		safetyModel,
		"BackupArenaFloor",
		Vector3.new(420, 12, 420),
		CFrame.new(0, -6.25, 0),
		Color3.fromRGB(20, 26, 46),
		Enum.Material.Slate,
		Enum.PartType.Block,
		true,
		0
	)
end

function WorldBuilder.GetSafeSpawnCFrame(): CFrame
	local pos = Vector3.new(0, Constants.SAFE_LOBBY_SPAWN_Y, Constants.SAFE_LOBBY_SPAWN_Z)
	return CFrame.lookAt(pos, Vector3.new(0, Constants.SAFE_LOBBY_SPAWN_Y, 0))
end

function WorldBuilder.IsBuilt(): boolean
	return worldRoot ~= nil and worldRoot.Parent == workspace and #plotAnchors == Constants.MAX_PLAYERS_PER_SERVER
end

function WorldBuilder.Build(onEasterEggFound: ((Player, string, number, string) -> ())?): Folder
	local existing = workspace:FindFirstChild("SS27_World")
	if existing then
		existing:Destroy()
	end
	-- Hide/remove default empty Baseplate if present in Studio template (NEVER touch SS27_StarterSafeZone!)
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
	buildAnimatedWorldPortalsAndPvpRing(root)
	ensurePersistentSafetySubFloor(root)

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
