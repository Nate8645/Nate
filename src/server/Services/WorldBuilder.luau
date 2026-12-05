--!strict
--[[
	WorldBuilder.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc4) — Clean, Zero-Z-Fighting Stylized 3D World Generator.

	Architectural guarantees (v2.0.0-rc4 visual stability overhaul):
	  • SINGLE visible base ground slab: MainIslandSlab (420 x 12 x 420 Block, topY = 0.0).
	  • Safe StarterSafeZone handoff: SS27_StarterSafeZone stays anchored & collidable while
	    SS27_World builds; ONLY AFTER VerifyFinalGroundReady() confirms MainIslandSlab,
	    LobbySpawn, all 8 PlotPads, and the deep invisible SafetyCatchFloor (topY = -25) are
	    mounted does RetireStarterSafeZone() lift early characters and destroy the temporary
	    starter floor — eliminating duplicate overlapping ground layers with ZERO void window.
	  • Disjoint (X, Z) zones: 8 Player Plots sit at 0°,45°,...,315° (r=138); 4 Biomes sit in
	    dedicated open mid-sectors at 337.5°, 202.5°, 22.5°, 157.5° (r=90); Opt-In PvP Duel
	    Ring sits in open sector 292.5° (r=90); World Portals sit at r=63.5 facing each biome.
	  • Strict non-overlapping Y stack (>= 0.22–0.70 studs vertical separation; ZERO solid
	    buried Neon cylinders; ZERO coplanar horizontal rims; ZERO Glass-over-Neon glitches).
	  • Static crisp lighting & muted materials by default via Constants.DEFAULT_* flags
	    (Bloom, SunRays, ColorCorrection, pulsing Neon, dynamic weather & clock drift OFF).
]]

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local EventsConfig = require(Shared:WaitForChild("Config"):WaitForChild("Events"))
local MeshAssetCatalog = require(Shared:WaitForChild("Config"):WaitForChild("MeshAssetCatalog"))
local Seasons = require(Shared:WaitForChild("Config"):WaitForChild("Seasons"))
local WorldLandmarkBuilder = require(script.Parent:WaitForChild("WorldLandmarkBuilder"))
local WorldVisualRebuild = require(script.Parent:WaitForChild("WorldVisualRebuild"))

export type PlotAnchor = {
	Index: number,
	CFrame: CFrame, -- Oriented facing INWARD toward the Central Nexus!
	SpawnPosition: Vector3,
	AccentColor: Color3,
}

local WorldBuilder = {}

local plotAnchors: { PlotAnchor } = {}
local worldRoot: Folder? = nil
local starterSafeZoneRetired = false
local secretIslandSpawn: Vector3 = Vector3.new(0, Constants.SECRET_ISLAND_HEIGHT + 5, 14)
local portalAnchorPos: Vector3 = Vector3.new(0, 5.5, -20)
local bossAnchorPos: Vector3 = Vector3.new(0, 26, 0)

-- Clean disjoint mid-sector coordinates (r = 90, bisecting adjacent 45° plot speedways!)
local BIOME_RING_RADIUS = 90
local function polarXZ(deg: number, r: number, y: number?): Vector3
	local rad = math.rad(deg)
	return Vector3.new(
		math.floor(math.cos(rad) * r * 10 + 0.5) / 10,
		y or 0,
		math.floor(math.sin(rad) * r * 10 + 0.5) / 10
	)
end

local BIOME_ANGLES = {
	SolarSpire = 337.5, -- (+83.1, -34.4)
	CryoVault = 202.5, -- (-83.1, -34.4)
	VerdantDome = 22.5, -- (+83.1, +34.4)
	VoidCaldera = 157.5, -- (-83.1, +34.4)
}
local PVP_RING_ANGLE = 292.5 -- (+34.4, -83.1)

local BIOME_CENTERS: { [string]: Vector3 } = {
	SolarSpire = polarXZ(BIOME_ANGLES.SolarSpire, BIOME_RING_RADIUS, 0),
	CryoVault = polarXZ(BIOME_ANGLES.CryoVault, BIOME_RING_RADIUS, 0),
	VerdantDome = polarXZ(BIOME_ANGLES.VerdantDome, BIOME_RING_RADIUS, 0),
	VoidCaldera = polarXZ(BIOME_ANGLES.VoidCaldera, BIOME_RING_RADIUS, 0),
}
local PVP_CENTER = polarXZ(PVP_RING_ANGLE, BIOME_RING_RADIUS, 0)

local PLOT_ACCENTS = {
	Color3.fromRGB(48, 198, 232),
	Color3.fromRGB(238, 186, 62),
	Color3.fromRGB(64, 212, 144),
	Color3.fromRGB(184, 98, 234),
	Color3.fromRGB(232, 96, 148),
	Color3.fromRGB(92, 158, 238),
	Color3.fromRGB(238, 134, 68),
	Color3.fromRGB(96, 224, 212),
}

local function accentMat(): Enum.Material
	return if Constants.DEFAULT_PULSING_NEON_ENABLED then Enum.Material.Neon else Enum.Material.SmoothPlastic
end

local function makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?,
	shape: Enum.PartType?,
	canCollide: boolean?,
	transparency: number?,
	castShadow: boolean?
): Part
	local mat = material or Enum.Material.SmoothPlastic
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat
	p.Shape = shape or Enum.PartType.Block
	p.Anchored = true
	p.CanCollide = if canCollide ~= nil then canCollide else true
	p.Transparency = transparency or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if castShadow ~= nil then
		p.CastShadow = castShadow
	else
		p.CastShadow = mat ~= Enum.Material.Neon and (transparency or 0) < 0.5
	end
	p.Parent = parent
	return p
end

--- Builds segmented non-overlapping exterior curb blocks around a circular disc (NO solid buried cylinder!)
local function buildExteriorCurbSegments(
	parent: Instance,
	prefix: string,
	centerXZ: Vector3,
	outerRadius: number,
	bottomY: number,
	height: number,
	thickness: number,
	segmentCount: number,
	color: Color3,
	skipAnglePredicate: ((number) -> boolean)?
)
	local arcLen = (2 * math.pi * outerRadius / segmentCount) * 0.84
	local midY = bottomY + height * 0.5
	local midR = outerRadius + thickness * 0.5 + 0.08
	for i = 1, segmentCount do
		local ang = ((i - 0.5) / segmentCount) * math.pi * 2
		if skipAnglePredicate and skipAnglePredicate(ang) then
			continue
		end
		local px = centerXZ.X + math.cos(ang) * midR
		local pz = centerXZ.Z + math.sin(ang) * midR
		local segCF = CFrame.lookAt(Vector3.new(px, midY, pz), Vector3.new(centerXZ.X, midY, centerXZ.Z))
		makePart(
			parent,
			`{prefix}_{i}`,
			Vector3.new(arcLen, height, thickness),
			segCF,
			color,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
	end
end

local function setupAtmosphere()
	-- Clean existing post-processing to avoid duplicates
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:GetAttribute("SS27_Generated") then
			child:Destroy()
		end
	end

	local season = Seasons.GetCurrent()
	local bloomOn = Constants.DEFAULT_BLOOM_ENABLED
	local animLightOn = Constants.DEFAULT_LIGHTING_ANIMATIONS_ENABLED

	if Constants.VISUAL_STABILITY_MODE and not animLightOn then
		-- v3.0.0-rc3: Bright, warm-kissed sunlit daylight (Adopt Me / Pet Sim 99 feel!)
		-- Static ClockTime = 14.0 eliminates grazing-angle shadow acne & preserves RC4-10.
		Lighting.ClockTime = 14.0
		Lighting.Brightness = 2.65
		Lighting.Ambient = Color3.fromRGB(144, 158, 176)
		Lighting.OutdoorAmbient = Color3.fromRGB(160, 178, 204)
		Lighting.ColorShift_Top = Color3.fromRGB(255, 246, 226)
		Lighting.ColorShift_Bottom = Color3.fromRGB(182, 206, 228)
		Lighting.EnvironmentDiffuseScale = 0.85
		Lighting.EnvironmentSpecularScale = 0.65
		Lighting.ExposureCompensation = 0.08
		Lighting.GlobalShadows = true
	else
		Lighting.ClockTime = season.ClockTime
		Lighting.Brightness = 2.55
		Lighting.Ambient = Color3.fromRGB(48, 58, 92)
		Lighting.OutdoorAmbient = Color3.fromRGB(66, 82, 126)
		Lighting.ColorShift_Top = Color3.fromRGB(season.SkyColor[1], season.SkyColor[2], season.SkyColor[3])
		Lighting.ColorShift_Bottom = Color3.fromRGB(26, 32, 64)
		Lighting.ExposureCompensation = 0.14
		Lighting.GlobalShadows = true
	end

	local atmo = Instance.new("Atmosphere")
	atmo.Name = "SS27_Atmosphere"
	if Constants.VISUAL_STABILITY_MODE and not animLightOn then
		atmo.Density = 0.14
		atmo.Offset = 0.22
		atmo.Color = Color3.fromRGB(198, 226, 255)
		atmo.Decay = Color3.fromRGB(118, 168, 234)
		atmo.Glare = 0.25
		atmo.Haze = 1.35
	else
		atmo.Density = 0.23
		atmo.Offset = 0.18
		atmo.Color = Color3.fromRGB(season.SkyColor[1], season.SkyColor[2], season.SkyColor[3])
		atmo.Decay = Color3.fromRGB(season.DecayColor[1], season.DecayColor[2], season.DecayColor[3])
		atmo.Glare = 0.42
		atmo.Haze = 1.65
	end
	atmo:SetAttribute("SS27_Generated", true)
	atmo.Parent = Lighting

	local bloom = Instance.new("BloomEffect")
	bloom.Name = "SS27_Bloom"
	bloom.Enabled = bloomOn
	bloom.Intensity = if bloomOn then 0.52 else 0
	bloom.Size = 22
	bloom.Threshold = 0.95
	bloom:SetAttribute("SS27_Generated", true)
	bloom.Parent = Lighting

	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "SS27_ColorCorrection"
	cc.Enabled = animLightOn
	cc.Brightness = if animLightOn then 0.03 else 0
	cc.Contrast = if animLightOn then 0.12 else 0
	cc.Saturation = if animLightOn then 0.22 else 0
	cc:SetAttribute("SS27_Generated", true)
	cc.Parent = Lighting

	local rays = Instance.new("SunRaysEffect")
	rays.Name = "SS27_SunRays"
	rays.Enabled = animLightOn
	rays.Intensity = if animLightOn then 0.08 else 0
	rays.Spread = 0.65
	rays:SetAttribute("SS27_Generated", true)
	rays.Parent = Lighting
end

local function buildCentralNexus(parent: Folder)
	local nexus = Instance.new("Folder")
	nexus.Name = "CentralNexus"
	nexus.Parent = parent

	-- SINGLE solid flat arena ground slab (420 x 12 x 420 lush sunlit Grass, bottomY=-12, topY=0.0).
	-- v3.0.0-rc3: Upgraded from cold dark-navy SmoothPlastic to vibrant sunlit meadow Grass!
	makePart(
		nexus,
		"MainIslandSlab",
		Vector3.new(420, 12, 420),
		CFrame.new(0, -6, 0),
		Color3.fromRGB(92, 178, 92),
		Enum.Material.Grass,
		Enum.PartType.Block,
		true,
		0,
		false
	)

	-- 4 strictly exterior vertical side-edge limestone cliff-wall coping beams (topY=-0.30, NEVER coplanar!)
	local rimColor = Color3.fromRGB(198, 190, 174)
	makePart(
		nexus,
		"OuterRimNorth",
		Vector3.new(420, 2.2, 1.8),
		CFrame.new(0, -1.4, -210.95),
		rimColor,
		Enum.Material.Limestone,
		Enum.PartType.Block,
		false,
		0,
		false
	)
	makePart(
		nexus,
		"OuterRimSouth",
		Vector3.new(420, 2.2, 1.8),
		CFrame.new(0, -1.4, 210.95),
		rimColor,
		Enum.Material.Limestone,
		Enum.PartType.Block,
		false,
		0,
		false
	)
	makePart(
		nexus,
		"OuterRimEast",
		Vector3.new(1.8, 2.2, 420),
		CFrame.new(210.95, -1.4, 0),
		rimColor,
		Enum.Material.Limestone,
		Enum.PartType.Block,
		false,
		0,
		false
	)
	makePart(
		nexus,
		"OuterRimWest",
		Vector3.new(1.8, 2.2, 420),
		CFrame.new(-210.95, -1.4, 0),
		rimColor,
		Enum.Material.Limestone,
		Enum.PartType.Block,
		false,
		0,
		false
	)

	-- 3 cleanly stepped concentric Nexus plaza tiers in warm ivory Marble & Cobblestone (>= 0.45 studs separation!)
	local tiers = {
		{
			d = 112,
			bottomY = 0.00,
			h = 0.50,
			color = Color3.fromRGB(234, 228, 216),
			mat = Enum.Material.Cobblestone,
			curb = Color3.fromRGB(240, 194, 68),
			segs = 24,
			skipRoads = true,
		},
		{
			d = 54,
			bottomY = 0.50,
			h = 0.45,
			color = Color3.fromRGB(242, 238, 228),
			mat = Enum.Material.Marble,
			curb = Color3.fromRGB(48, 192, 224),
			segs = 16,
			skipRoads = false,
		},
		{
			d = 24,
			bottomY = 0.95,
			h = 0.45,
			color = Color3.fromRGB(248, 246, 238),
			mat = Enum.Material.Marble,
			curb = Color3.fromRGB(244, 198, 72),
			segs = 12,
			skipRoads = false,
		},
	}
	for i, tier in ipairs(tiers) do
		makePart(
			nexus,
			`NexusRing_{i}`,
			Vector3.new(tier.h, tier.d, tier.d),
			CFrame.new(0, tier.bottomY + tier.h * 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)),
			tier.color,
			tier.mat,
			Enum.PartType.Cylinder,
			true,
			0,
			false
		)
		local skipFn: ((number) -> boolean)? = nil
		if tier.skipRoads then
			skipFn = function(ang: number): boolean
				for rIdx = 0, 7 do
					local roadAng = (rIdx / 8) * math.pi * 2
					local diff = math.abs(math.atan2(math.sin(ang - roadAng), math.cos(ang - roadAng)))
					if diff < math.rad(9.5) then
						return true
					end
				end
				return false
			end
		end
		buildExteriorCurbSegments(
			nexus,
			`NexusCurb_{i}`,
			Vector3.zero,
			tier.d * 0.5,
			tier.bottomY,
			tier.h - 0.14,
			0.45,
			tier.segs,
			tier.curb,
			skipFn
		)
	end

	-- Central sky landmark column resting cleanly ON TOP of NexusRing_3 (topY = 1.40) and ending below AstrolabeOuter (35)
	local beacon = makePart(
		nexus,
		"RiftBeaconBeam",
		Vector3.new(30, 2.8, 2.8),
		CFrame.new(0, 1.40 + 15, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(88, 216, 242),
		accentMat(),
		Enum.PartType.Cylinder,
		false,
		0.72,
		false
	)
	local riftEmitter = Instance.new("ParticleEmitter")
	riftEmitter.Name = "NexusRiftPlume"
	riftEmitter.Enabled = Constants.DEFAULT_LIGHTING_ANIMATIONS_ENABLED
	riftEmitter.Color = ColorSequence.new(Color3.fromRGB(64, 244, 255), Color3.fromRGB(218, 86, 255))
	riftEmitter.LightEmission = 1
	riftEmitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.4),
		NumberSequenceKeypoint.new(0.5, 1.1),
		NumberSequenceKeypoint.new(1, 0),
	})
	riftEmitter.Lifetime = NumberRange.new(1.8, 3.2)
	riftEmitter.Rate = 12
	riftEmitter.Speed = NumberRange.new(4, 9)
	riftEmitter.SpreadAngle = Vector2.new(28, 28)
	riftEmitter.Parent = beacon

	-- Elevated Nexus orbital centerpiece accents (clean opaque/matte markers; NO giant ForceField scanline discs!)
	local orbitalSpecs = {
		{
			name = "AstrolabeOuter",
			w = 18,
			y = 38,
			tiltX = 18,
			tiltZ = 14,
			speed = 0.45,
			color = Color3.fromRGB(56, 212, 242),
		},
		{
			name = "AstrolabeMid",
			w = 13,
			y = 44,
			tiltX = -24,
			tiltZ = 18,
			speed = -0.72,
			color = Color3.fromRGB(196, 98, 238),
		},
		{
			name = "AstrolabeInner",
			w = 8,
			y = 49,
			tiltX = 14,
			tiltZ = -28,
			speed = 1.05,
			color = Color3.fromRGB(242, 206, 92),
		},
	}
	for _, spec in ipairs(orbitalSpecs) do
		local ring = makePart(
			nexus,
			spec.name,
			Vector3.new(0.75, spec.w, 1.4),
			CFrame.new(0, spec.y, 0) * CFrame.Angles(math.rad(spec.tiltX), 0, math.rad(90 + spec.tiltZ)),
			spec.color,
			accentMat(),
			Enum.PartType.Block,
			false,
			0.15,
			false
		)
		ring:SetAttribute("SpinSpeed", spec.speed)
		ring:SetAttribute("TiltX", spec.tiltX)
		ring:SetAttribute("TiltZ", spec.tiltZ)
		CollectionService:AddTag(ring, Constants.TAG_SPIN_RING)
	end

	-- 8 Grand Speedway Entry Portal Arches standing cleanly outside NexusRing_1 (r = 58.2) & road curbs (±6.8)
	for i = 1, 8 do
		local ang = ((i - 1) / 8) * math.pi * 2
		local archPos = Vector3.new(math.cos(ang) * 58.2, 0, math.sin(ang) * 58.2)
		local archCF = CFrame.lookAt(archPos, Vector3.zero)
		local col = PLOT_ACCENTS[i]
		makePart(
			nexus,
			`ArchPillarL_{i}`,
			Vector3.new(1.8, 12.0, 2.0),
			archCF * CFrame.new(-7.1, 6.0, 0),
			Color3.fromRGB(40, 52, 84),
			Enum.Material.Metal
		)
		makePart(
			nexus,
			`ArchPillarR_{i}`,
			Vector3.new(1.8, 12.0, 2.0),
			archCF * CFrame.new(7.1, 6.0, 0),
			Color3.fromRGB(40, 52, 84),
			Enum.Material.Metal
		)
		makePart(
			nexus,
			`ArchTop_{i}`,
			Vector3.new(16.0, 1.4, 2.0),
			archCF * CFrame.new(0, 12.7, 0),
			col,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
		makePart(
			nexus,
			`ArchTrimL_{i}`,
			Vector3.new(0.32, 10.8, 1.4),
			archCF * CFrame.new(-6.04, 6.2, 0),
			col,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
		makePart(
			nexus,
			`ArchTrimR_{i}`,
			Vector3.new(0.32, 10.8, 1.4),
			archCF * CFrame.new(6.04, 6.2, 0),
			col,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
	end

	-- 8 Nexus Obelisk Pylons sitting cleanly ON TOP of NexusRing_1 (bottomY = 0.50, r = 43)
	for i = 1, 8 do
		local angle = ((i - 0.5) / 8) * math.pi * 2
		local cx = math.cos(angle) * 43
		local cz = math.sin(angle) * 43
		local col = if i % 2 == 0 then Color3.fromRGB(56, 208, 240) else Color3.fromRGB(196, 92, 238)
		makePart(
			nexus,
			`NexusPylon_{i}`,
			Vector3.new(4.2, 8.0, 4.2),
			CFrame.new(cx, 0.50 + 4.0, cz) * CFrame.Angles(0, -angle, 0),
			Color3.fromRGB(42, 52, 84),
			Enum.Material.Metal
		)
		makePart(
			nexus,
			`NexusPylonTrim_{i}`,
			Vector3.new(4.6, 0.7, 4.6),
			CFrame.new(cx, 0.50 + 8.35, cz) * CFrame.Angles(0, -angle, 0),
			col,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
		local crystal = makePart(
			nexus,
			`FloatingCrystal_{i}`,
			Vector3.new(2.4, 5.2, 2.4),
			CFrame.new(cx, 15.0, cz) * CFrame.Angles(math.rad(16), angle, math.rad(16)),
			col,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
		crystal:SetAttribute("BaseY", 15.0)
		crystal:SetAttribute("PhaseOffset", i * 0.8)
		CollectionService:AddTag(crystal, Constants.TAG_FLOATING_CRYSTAL)
	end

	-- Default safe lobby SpawnLocation resting squarely on NexusRing_1 (bottomY = 0.50, topY = 1.00; Z in [29,39], clear of NexusRing_2 r=27!)
	local lobbySpawn = Instance.new("SpawnLocation")
	lobbySpawn.Name = "LobbySpawn"
	lobbySpawn.Size = Vector3.new(10, 0.5, 10)
	lobbySpawn.CFrame = CFrame.new(0, 0.75, Constants.SAFE_LOBBY_SPAWN_Z)
	lobbySpawn.Anchored = true
	lobbySpawn.CanCollide = true
	lobbySpawn.CastShadow = false
	lobbySpawn.Color = Color3.fromRGB(52, 186, 224)
	lobbySpawn.Material = accentMat()
	lobbySpawn.Duration = 0
	lobbySpawn.Neutral = true
	lobbySpawn.Enabled = true
	lobbySpawn.AllowTeamChangeOnTouch = false
	lobbySpawn.Transparency = 0
	lobbySpawn.Parent = nexus

	-- Floating welcome sign above center plaza
	local signPart = makePart(
		nexus,
		"RiftSign",
		Vector3.new(1, 1, 1),
		CFrame.new(0, 17, 0),
		Color3.fromRGB(16, 22, 42),
		Enum.Material.SmoothPlastic,
		Enum.PartType.Block,
		false,
		1,
		false
	)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(230, 56)
	bb.MaxDistance = 68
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
			Center = BIOME_CENTERS.SolarSpire,
			Ground = Color3.fromRGB(234, 190, 116),
			GroundMat = Enum.Material.Sandstone,
			Rock = Color3.fromRGB(184, 130, 66),
			Accent = Color3.fromRGB(246, 196, 58),
			Style = "spire",
		},
		{
			Name = "CryoVault",
			Center = BIOME_CENTERS.CryoVault,
			Ground = Color3.fromRGB(218, 238, 250),
			GroundMat = Enum.Material.Snow,
			Rock = Color3.fromRGB(122, 198, 236),
			Accent = Color3.fromRGB(98, 218, 246),
			Style = "crystal",
		},
		{
			Name = "VerdantDome",
			Center = BIOME_CENTERS.VerdantDome,
			Ground = Color3.fromRGB(72, 174, 102),
			GroundMat = Enum.Material.LeafyGrass,
			Rock = Color3.fromRGB(124, 138, 126),
			Accent = Color3.fromRGB(82, 228, 148),
			Style = "mushroom",
		},
		{
			Name = "VoidCaldera",
			Center = BIOME_CENTERS.VoidCaldera,
			Ground = Color3.fromRGB(72, 52, 108),
			GroundMat = Enum.Material.Basalt,
			Rock = Color3.fromRGB(52, 38, 82),
			Accent = Color3.fromRGB(204, 102, 244),
			Style = "caldera",
		},
	}

	local padDiameter = 36
	local padHeight = 0.60 -- rests cleanly on MainIslandSlab topY=0.0 -> topY=0.60

	for _, b in ipairs(configs) do
		local folder = Instance.new("Folder")
		folder.Name = b.Name
		folder.Parent = biomes

		-- Single solid PBR biome disc (Sandstone / Snow / LeafyGrass / Basalt — not flat plastic!)
		local groundPad = makePart(
			folder,
			"GroundPad",
			Vector3.new(padHeight, padDiameter, padDiameter),
			CFrame.new(b.Center.X, padHeight * 0.5, b.Center.Z) * CFrame.Angles(0, 0, math.rad(90)),
			b.Ground,
			b.GroundMat,
			Enum.PartType.Cylinder,
			true,
			0,
			false
		)
		local pbrSet = MeshAssetCatalog.GetPbrSetByBiome(b.Name)
		if pbrSet then
			groundPad:SetAttribute("PbrTextureSetId", pbrSet.Id)
			if groundPad:IsA("MeshPart") and MeshAssetCatalog.IsValidAssetId(pbrSet.ColorMapId) then
				local sa = Instance.new("SurfaceAppearance")
				sa.Name = "BiomePbr"
				sa.ColorMap = pbrSet.ColorMapId :: string
				if MeshAssetCatalog.IsValidAssetId(pbrSet.NormalMapId) then
					sa.NormalMap = pbrSet.NormalMapId :: string
				end
				if MeshAssetCatalog.IsValidAssetId(pbrSet.RoughnessMapId) then
					sa.RoughnessMap = pbrSet.RoughnessMapId :: string
				end
				if MeshAssetCatalog.IsValidAssetId(pbrSet.MetalnessMapId) then
					sa.MetalnessMap = pbrSet.MetalnessMapId :: string
				end
				sa.Parent = groundPad
			end
		end
		buildExteriorCurbSegments(
			folder,
			"RimCurb",
			b.Center,
			padDiameter * 0.5,
			0.0,
			0.42,
			0.55,
			14,
			b.Accent
		)

		local baseTop = padHeight

		-- Cleanly stacked Biome Hero Centerpiece (every bottomY >= baseTop, zero overlap!)
		if b.Style == "spire" then
			local curY = baseTop
			for tier = 1, 3 do
				local sz = 14 - (tier - 1) * 3.8
				local th = 2.6
				makePart(
					folder,
					`SunTempleTier_{tier}`,
					Vector3.new(sz, th, sz),
					CFrame.new(b.Center.X, curY + th * 0.5, b.Center.Z),
					b.Rock,
					Enum.Material.SmoothPlastic
				)
				curY += th
				makePart(
					folder,
					`SunTempleTrim_{tier}`,
					Vector3.new(sz - 0.4, 0.35, sz - 0.4),
					CFrame.new(b.Center.X, curY + 0.175, b.Center.Z),
					b.Accent,
					accentMat(),
					Enum.PartType.Block,
					false,
					0,
					false
				)
				curY += 0.35
			end
			local sunOrb = makePart(
				folder,
				"SolarCoreOrb",
				Vector3.new(4.6, 4.6, 4.6),
				CFrame.new(b.Center.X, curY + 4.2, b.Center.Z),
				b.Accent,
				accentMat(),
				Enum.PartType.Ball,
				false,
				0,
				false
			)
			sunOrb:SetAttribute("BaseY", curY + 4.2)
			sunOrb:SetAttribute("PhaseOffset", 0.5)
			CollectionService:AddTag(sunOrb, Constants.TAG_FLOATING_CRYSTAL)
		elseif b.Style == "crystal" then
			makePart(
				folder,
				"CryoCathedralBase",
				Vector3.new(8.2, 1.8, 8.2),
				CFrame.new(b.Center.X, baseTop + 0.9, b.Center.Z),
				b.Rock,
				Enum.Material.SmoothPlastic
			)
			makePart(
				folder,
				"CryoCathedral",
				Vector3.new(5.4, 16.0, 5.4),
				CFrame.new(b.Center.X, baseTop + 1.8 + 8.0, b.Center.Z) * CFrame.Angles(0, math.rad(45), 0),
				b.Accent,
				Enum.Material.SmoothPlastic,
				Enum.PartType.Block,
				true,
				0.12
			)
			local auroraBar = makePart(
				folder,
				"CryoAuroraRing",
				Vector3.new(0.65, 11.0, 1.2),
				CFrame.new(b.Center.X, baseTop + 21.5, b.Center.Z)
					* CFrame.Angles(math.rad(12), 0, math.rad(90)),
				Color3.fromRGB(112, 232, 224),
				accentMat(),
				Enum.PartType.Block,
				false,
				0,
				false
			)
			auroraBar:SetAttribute("SpinSpeed", 0.55)
			auroraBar:SetAttribute("TiltX", 12)
			auroraBar:SetAttribute("TiltZ", 0)
			CollectionService:AddTag(auroraBar, Constants.TAG_SPIN_RING)
		elseif b.Style == "mushroom" then
			-- Nectar Pond sitting cleanly ON TOP of GroundPad ([0.60, 0.92])
			makePart(
				folder,
				"NectarPond",
				Vector3.new(0.32, 13.0, 13.0),
				CFrame.new(b.Center.X, baseTop + 0.16, b.Center.Z) * CFrame.Angles(0, 0, math.rad(90)),
				Color3.fromRGB(76, 224, 184),
				accentMat(),
				Enum.PartType.Cylinder,
				false,
				0,
				false
			)
			-- Clean elevated canopy gazebo pillars (NO underground-slicing ForceField cylinders!)
			for rib = 1, 4 do
				local a = (rib / 4) * math.pi * 2
				local px = b.Center.X + math.cos(a) * 8.2
				local pz = b.Center.Z + math.sin(a) * 8.2
				makePart(
					folder,
					`BioCanopyPost_{rib}`,
					Vector3.new(1.1, 11.0, 1.1),
					CFrame.new(px, baseTop + 5.5, pz),
					b.Rock,
					Enum.Material.SmoothPlastic
				)
			end
			makePart(
				folder,
				"BioCanopyTop",
				Vector3.new(0.9, 18.0, 18.0),
				CFrame.new(b.Center.X, baseTop + 11.45, b.Center.Z) * CFrame.Angles(0, 0, math.rad(90)),
				b.Accent,
				Enum.Material.SmoothPlastic,
				Enum.PartType.Cylinder,
				false,
				0.28,
				false
			)
		elseif b.Style == "caldera" then
			-- Abyss Pool sitting cleanly ON TOP of GroundPad ([0.60, 0.92])
			makePart(
				folder,
				"AbyssPool",
				Vector3.new(0.32, 13.5, 13.5),
				CFrame.new(b.Center.X, baseTop + 0.16, b.Center.Z) * CFrame.Angles(0, 0, math.rad(90)),
				Color3.fromRGB(168, 66, 224),
				accentMat(),
				Enum.PartType.Cylinder,
				false,
				0,
				false
			)
			local voidBar = makePart(
				folder,
				"VoidOrbital",
				Vector3.new(0.65, 11.0, 1.2),
				CFrame.new(b.Center.X, baseTop + 12.5, b.Center.Z)
					* CFrame.Angles(math.rad(-18), 0, math.rad(90)),
				Color3.fromRGB(208, 96, 240),
				accentMat(),
				Enum.PartType.Block,
				false,
				0,
				false
			)
			voidBar:SetAttribute("SpinSpeed", -0.85)
			voidBar:SetAttribute("TiltX", -18)
			voidBar:SetAttribute("TiltZ", 12)
			CollectionService:AddTag(voidBar, Constants.TAG_SPIN_RING)
		end

		-- 5 cleanly grounded perimeter landmarks inside pad radius (r = 13.2 < 18.0)
		for i = 1, 5 do
			local ang = (i / 5) * math.pi * 2 + 0.35
			local dist = 13.2
			local px = b.Center.X + math.cos(ang) * dist
			local pz = b.Center.Z + math.sin(ang) * dist
			local height = 6.8 + (i * 2.1) % 6.2

			if b.Style == "mushroom" then
				local stemH = height * 0.72
				makePart(
					folder,
					`Stem_{i}`,
					Vector3.new(stemH, 1.9, 1.9),
					CFrame.new(px, baseTop + stemH * 0.5, pz) * CFrame.Angles(0, 0, math.rad(90)),
					Color3.fromRGB(196, 228, 210),
					Enum.Material.SmoothPlastic,
					Enum.PartType.Cylinder
				)
				makePart(
					folder,
					`Cap_{i}`,
					Vector3.new(5.2 + (i % 2) * 1.4, 2.2, 5.2 + (i % 2) * 1.4),
					CFrame.new(px, baseTop + stemH + 1.1, pz),
					b.Accent,
					accentMat(),
					Enum.PartType.Ball,
					false,
					0,
					false
				)
			elseif b.Style == "crystal" then
				makePart(
					folder,
					`IceShard_{i}`,
					Vector3.new(2.8, height, 2.8),
					CFrame.new(px, baseTop + height * 0.5, pz) * CFrame.Angles(0, ang, 0),
					b.Rock,
					Enum.Material.SmoothPlastic
				)
				makePart(
					folder,
					`IceCap_{i}`,
					Vector3.new(2.0, 1.2, 2.0),
					CFrame.new(px, baseTop + height + 0.6, pz) * CFrame.Angles(0, ang, 0),
					b.Accent,
					accentMat(),
					Enum.PartType.Block,
					false,
					0,
					false
				)
			else
				makePart(
					folder,
					`Monolith_{i}`,
					Vector3.new(3.4, height, 3.4),
					CFrame.new(px, baseTop + height * 0.5, pz) * CFrame.Angles(0, ang, 0),
					b.Rock,
					Enum.Material.SmoothPlastic
				)
				makePart(
					folder,
					`MonolithBand_{i}`,
					Vector3.new(3.6, 0.7, 3.6),
					CFrame.new(px, baseTop + height + 0.35, pz) * CFrame.Angles(0, ang, 0),
					b.Accent,
					accentMat(),
					Enum.PartType.Block,
					false,
					0,
					false
				)
			end
		end

		-- Biome nameplate
		local lblAnchor = makePart(
			folder,
			"SignAnchor",
			Vector3.new(1, 1, 1),
			CFrame.new(b.Center.X, 16, b.Center.Z),
			b.Accent,
			Enum.Material.SmoothPlastic,
			Enum.PartType.Block,
			false,
			1,
			false
		)
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(150, 32)
		bb.MaxDistance = 58
		bb.Parent = lblAnchor
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.Font = Enum.Font.FredokaOne
		lbl.TextScaled = true
		lbl.Text = string.upper((string.gsub(b.Name, "(%l)(%u)", "%1 %2")))
		lbl.TextColor3 = b.Accent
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
		-- anchor.Position.Y = 0.50 aligns exactly with PlotPad top surface (Y = 0.50)!
		local pos = Vector3.new(px, 0.5, pz)
		local lookAtCenter = CFrame.lookAt(pos, Vector3.new(0, 0.5, 0))
		local accent = PLOT_ACCENTS[((i - 1) % #PLOT_ACCENTS) + 1]

		table.insert(plotAnchors, {
			Index = i,
			CFrame = lookAtCenter,
			SpawnPosition = (lookAtCenter * CFrame.new(0, Constants.SAFE_SPAWN_Y_OFFSET, -20)).Position,
			AccentColor = accent,
		})

		-- Visible, solid, anchored base foundation plinth for EVERY plot (1..8): world Y in [0.00, 0.50]
		local padW = Constants.PLOT_SIZE_X + 2 -- 50
		local padD = Constants.PLOT_SIZE_Z + 2 -- 54
		makePart(
			roads,
			`PlotPad_{i}`,
			Vector3.new(padW, 0.50, padD),
			lookAtCenter * CFrame.new(0, -0.25, 0),
			Color3.fromRGB(224, 218, 204),
			Enum.Material.Limestone,
			Enum.PartType.Block,
			true,
			0,
			false
		)
		-- 4 strictly exterior perimeter curb bars (ZERO corner overlap, ZERO top overlap!)
		makePart(
			roads,
			`PlotPadTrimF_{i}`,
			Vector3.new(padW, 0.55, 0.55),
			lookAtCenter * CFrame.new(0, -0.225, -(padD * 0.5 + 0.275)),
			accent,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
		makePart(
			roads,
			`PlotPadTrimB_{i}`,
			Vector3.new(padW, 0.55, 0.55),
			lookAtCenter * CFrame.new(0, -0.225, padD * 0.5 + 0.275),
			accent,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
		makePart(
			roads,
			`PlotPadTrimL_{i}`,
			Vector3.new(0.55, 0.55, padD),
			lookAtCenter * CFrame.new(-(padW * 0.5 + 0.275), -0.225, 0),
			accent,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
		makePart(
			roads,
			`PlotPadTrimR_{i}`,
			Vector3.new(0.55, 0.55, padD),
			lookAtCenter * CFrame.new(padW * 0.5 + 0.275, -0.225, 0),
			accent,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
		-- 4 corner beacon posts occupying the exact outer corner squares (zero overlap with F/B/L/R curbs!)
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				makePart(
					roads,
					`PlotMarker_{i}_{sx}_{sz}`,
					Vector3.new(0.75, 4.0, 0.75),
					lookAtCenter * CFrame.new(sx * (padW * 0.5 + 0.375), 1.5, sz * (padD * 0.5 + 0.375)),
					accent,
					accentMat(),
					Enum.PartType.Block,
					false,
					0,
					false
				)
			end
		end
		local plotSignAnchor = makePart(
			roads,
			`PlotSignAnchor_{i}`,
			Vector3.new(1, 1, 1),
			lookAtCenter * CFrame.new(0, 7.5, padD * 0.42),
			accent,
			Enum.Material.SmoothPlastic,
			Enum.PartType.Block,
			false,
			1,
			false
		)
		local pbb = Instance.new("BillboardGui")
		pbb.Size = UDim2.fromOffset(128, 28)
		pbb.MaxDistance = 64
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

		-- Clean flat horizontal speedway stopping strictly OUTSIDE NexusRing_1 (r=56) and PlotPad (r=111)
		local rInner = 57.0
		local rOuter = 109.6
		local roadLen = rOuter - rInner
		local rMid = (rInner + rOuter) * 0.5
		local roadMid = Vector3.new(math.cos(angle) * rMid, 0.20, math.sin(angle) * rMid)
		local roadEnd = Vector3.new(math.cos(angle) * rInner, 0.20, math.sin(angle) * rInner)
		local roadCF = CFrame.lookAt(roadMid, roadEnd)

		-- Road surface: sunlit warm Cobblestone boulevard, world Y in [0.00, 0.40] (+0.40 above meadow Grass)
		makePart(
			roads,
			`Road_{i}`,
			Vector3.new(10.0, 0.40, roadLen),
			roadCF,
			Color3.fromRGB(218, 210, 194),
			Enum.Material.Cobblestone,
			Enum.PartType.Block,
			true,
			0,
			false
		)
		-- Side curbs mounted strictly OUTSIDE road width (X = ±5.35, world Y in [0.00, 0.56])
		makePart(
			roads,
			`RoadStripL_{i}`,
			Vector3.new(0.65, 0.56, roadLen),
			roadCF * CFrame.new(-5.35, 0.08, 0),
			accent,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
		makePart(
			roads,
			`RoadStripR_{i}`,
			Vector3.new(0.65, 0.56, roadLen),
			roadCF * CFrame.new(5.35, 0.08, 0),
			accent,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
		-- 4 cleanly raised ivory marble stepping pavers resting ON TOP of Road (world Y in [0.40, 0.64])
		for dIdx = 1, 4 do
			local zOff = -roadLen * 0.36 + (dIdx - 1) * (roadLen * 0.24)
			makePart(
				roads,
				`RoadCenter_{i}_{dIdx}`,
				Vector3.new(1.15, 0.24, 4.8),
				roadCF * CFrame.new(0, 0.32, zOff),
				Color3.fromRGB(246, 242, 232),
				Enum.Material.Marble,
				Enum.PartType.Block,
				false,
				0,
				false
			)
		end

		-- Elevated highway lantern posts strictly outside curbs (X = ±6.9)
		for ln = 1, 2 do
			local offsetZ = if ln == 1 then -roadLen * 0.26 else roadLen * 0.26
			for _, side in ipairs({ -6.9, 6.9 }) do
				local tag = if side > 0 then "R" else "L"
				local lampPos = (roadCF * CFrame.new(side, 5.2, offsetZ)).Position
				local lamp = makePart(
					roads,
					`RoadLantern_{i}_{ln}_{tag}`,
					Vector3.new(0.95, 2.0, 0.95),
					CFrame.new(lampPos) * CFrame.Angles(math.rad(14), angle, math.rad(14)),
					accent,
					accentMat(),
					Enum.PartType.Block,
					false,
					0,
					false
				)
				lamp:SetAttribute("BaseY", lampPos.Y)
				lamp:SetAttribute("PhaseOffset", i * 0.5 + ln)
				CollectionService:AddTag(lamp, Constants.TAG_FLOATING_CRYSTAL)
			end
		end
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
	secretIslandSpawn = center + Vector3.new(0, 5.5, 14)

	-- Solid AstralFloor: Y in [173.0, 177.0] (NO coplanar solid Neon cylinder slicing through it!)
	makePart(
		sky,
		"AstralFloor",
		Vector3.new(4.0, 84, 84),
		CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(46, 36, 92),
		Enum.Material.SmoothPlastic,
		Enum.PartType.Cylinder,
		true,
		0,
		false
	)
	buildExteriorCurbSegments(
		sky,
		"AstralRim",
		Vector3.new(center.X, 0, center.Z),
		42.0,
		center.Y - 0.8,
		2.2,
		1.0,
		16,
		Color3.fromRGB(108, 224, 232)
	)

	for i = 1, 6 do
		local ang = (i / 6) * math.pi * 2
		local p = makePart(
			sky,
			`AstralCrystal_{i}`,
			Vector3.new(3.0, 10.0, 3.0),
			CFrame.new(center + Vector3.new(math.cos(ang) * 34, 9.5, math.sin(ang) * 34))
				* CFrame.Angles(math.rad(12), ang, 0),
			Color3.fromRGB(168, 104, 238),
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
		p:SetAttribute("BaseY", center.Y + 9.5)
		p:SetAttribute("PhaseOffset", i)
		CollectionService:AddTag(p, Constants.TAG_FLOATING_CRYSTAL)
	end

	-- Return teleport pad resting cleanly ON TOP of AstralFloor ([177.0, 177.60])
	local retPad = makePart(
		sky,
		"ReturnPortalPad",
		Vector3.new(0.60, 10, 10),
		CFrame.new(center.X, center.Y + 2.30, center.Z - 24) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(64, 214, 238),
		accentMat(),
		Enum.PartType.Cylinder,
		true,
		0,
		false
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
				anyPlayer:RequestStreamAroundAsync(Vector3.new(0, Constants.SAFE_LOBBY_SPAWN_Y, 34))
				local anyHrp: any = hrp
				anyHrp.AssemblyLinearVelocity = Vector3.zero
				anyHrp.AssemblyAngularVelocity = Vector3.zero
			end)
			char:PivotTo(WorldBuilder.GetSafeSpawnCFrame())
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
			Vector3.new(2.6, 3.0, 2.6),
			CFrame.new(pos) * CFrame.Angles(math.rad(20), 0, math.rad(20)),
			Color3.fromRGB(112, 232, 224),
			accentMat(),
			Enum.PartType.Ball,
			false,
			0,
			false
		)
		relic:SetAttribute("BaseY", pos.Y)
		relic:SetAttribute("PhaseOffset", pos.X * 0.1)
		CollectionService:AddTag(relic, Constants.TAG_FLOATING_CRYSTAL)
		CollectionService:AddTag(relic, Constants.TAG_EASTER_EGG)

		local light = Instance.new("PointLight")
		light.Enabled = Constants.DEFAULT_LIGHTING_ANIMATIONS_ENABLED
		light.Color = Color3.fromRGB(120, 255, 248)
		light.Range = 12
		light.Brightness = 1.6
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

	-- 4 Clean Rectangular World Gateway Portals placed at r = 63.5 facing each mid-sector Biome
	-- (7.5 studs outside NexusRing_1 r=56, 8.5 studs inside Biome pad edge r=72 -> ZERO overlap!)
	local portalR = 63.5
	local portals = {
		{
			Id = "solar_kingdom",
			Label = "SOLAR KINGDOM",
			Angle = BIOME_ANGLES.SolarSpire,
			Color = Color3.fromRGB(242, 186, 56),
		},
		{
			Id = "frozen_empire",
			Label = "FROZEN EMPIRE",
			Angle = BIOME_ANGLES.CryoVault,
			Color = Color3.fromRGB(118, 222, 242),
		},
		{
			Id = "crystal_forest",
			Label = "CRYSTAL FOREST",
			Angle = BIOME_ANGLES.VerdantDome,
			Color = Color3.fromRGB(76, 220, 152),
		},
		{
			Id = "secret_void_dimension",
			Label = "VOID & WORLDS",
			Angle = BIOME_ANGLES.VoidCaldera,
			Color = Color3.fromRGB(184, 88, 238),
		},
	}
	for _, p in ipairs(portals) do
		local pos = polarXZ(p.Angle, portalR, 0)
		local gateCF = CFrame.lookAt(pos, Vector3.zero)

		makePart(
			folder,
			`WorldPortalPostL_{p.Id}`,
			Vector3.new(1.2, 10.0, 1.4),
			gateCF * CFrame.new(-4.2, 5.0, 0),
			Color3.fromRGB(38, 48, 78),
			Enum.Material.Metal
		)
		makePart(
			folder,
			`WorldPortalPostR_{p.Id}`,
			Vector3.new(1.2, 10.0, 1.4),
			gateCF * CFrame.new(4.2, 5.0, 0),
			Color3.fromRGB(38, 48, 78),
			Enum.Material.Metal
		)
		makePart(
			folder,
			`WorldPortalTop_{p.Id}`,
			Vector3.new(9.6, 1.2, 1.4),
			gateCF * CFrame.new(0, 10.6, 0),
			p.Color,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)

		-- Single thin inner portal pane (NO intersecting Vortex cylinder!)
		local frame = makePart(
			folder,
			`WorldPortalFrame_{p.Id}`,
			Vector3.new(7.0, 9.4, 0.35),
			gateCF * CFrame.new(0, 5.1, 0),
			p.Color,
			accentMat(),
			Enum.PartType.Block,
			false,
			0.38,
			false
		)
		frame:SetAttribute("WorldId", p.Id)
		CollectionService:AddTag(frame, Constants.TAG_WORLD_PORTAL)

		local bb = Instance.new("BillboardGui")
		bb.Name = "PortalSign"
		bb.Size = UDim2.fromOffset(148, 32)
		bb.StudsOffset = Vector3.new(0, 7.2, 0)
		bb.MaxDistance = 54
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

	-- Optional Opt-In PvP Duel Ring in open mid-sector 292.5° (ZERO overlap with Road_7!)
	local ringDia = 30
	local ringH = 0.70 -- world Y in [0.00, 0.70]
	makePart(
		folder,
		"OptInPvpDuelRing",
		Vector3.new(ringH, ringDia, ringDia),
		CFrame.new(PVP_CENTER.X, ringH * 0.5, PVP_CENTER.Z) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(46, 38, 66),
		Enum.Material.SmoothPlastic,
		Enum.PartType.Cylinder,
		true,
		0,
		false
	)
	buildExteriorCurbSegments(
		folder,
		"OptInPvpCurb",
		PVP_CENTER,
		ringDia * 0.5,
		0.0,
		0.48,
		0.55,
		12,
		Color3.fromRGB(232, 96, 138)
	)

	for i = 1, 6 do
		local ang = (i / 6) * math.pi * 2
		makePart(
			folder,
			`ArenaPylon_{i}`,
			Vector3.new(1.3, 7.4, 1.3),
			CFrame.new(PVP_CENTER.X + math.cos(ang) * 16.8, 3.7, PVP_CENTER.Z + math.sin(ang) * 16.8),
			Color3.fromRGB(76, 206, 232),
			accentMat(),
			Enum.PartType.Block,
			true,
			0,
			false
		)
	end
end

--- Deep, completely invisible collision-only catch net (topY = -25, 13 studs below MainIslandSlab bottom -12).
--- Zero draw calls, zero shadows, zero Z-fighting — catches physics tunneling so the 4 Hz watchdog saves players.
local function buildInvisibleCatchNet(root: Folder)
	local safetyModel = Instance.new("Model")
	safetyModel.Name = "SafetySubFloor"
	pcall(function()
		local anyModel: any = safetyModel
		anyModel.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	end)
	safetyModel.Parent = root

	local net = makePart(
		safetyModel,
		"BackupArenaFloor",
		Vector3.new(520, 4, 520),
		CFrame.new(0, -27, 0),
		Color3.fromRGB(20, 26, 46),
		Enum.Material.SmoothPlastic,
		Enum.PartType.Block,
		true,
		1.0, -- 100% invisible so it can NEVER visually fight MainIslandSlab!
		false
	)
	pcall(function()
		local anyNet: any = net
		anyNet.CanQuery = false
		anyNet.Locked = true
	end)
end

function WorldBuilder.GetBiomeCenters(): { [string]: Vector3 }
	return BIOME_CENTERS
end

function WorldBuilder.GetBiomeFastTravelCFrame(worldId: string): CFrame?
	local s = BIOME_CENTERS.SolarSpire
	local c = BIOME_CENTERS.CryoVault
	local v = BIOME_CENTERS.VerdantDome
	local d = BIOME_CENTERS.VoidCaldera
	local map: { [string]: CFrame } = {
		nexus_city = CFrame.new(0, 6.0, 22),
		-- Positioned inside wide open inter-monolith arrival gaps (verified 0 solid overlaps!)
		solar_kingdom = CFrame.lookAt(Vector3.new(s.X - 7.5, 5.5, s.Z + 11.5), Vector3.new(s.X, 5.5, s.Z)),
		frozen_empire = CFrame.lookAt(Vector3.new(c.X + 7.5, 5.5, c.Z + 11.5), Vector3.new(c.X, 5.5, c.Z)),
		crystal_forest = CFrame.lookAt(Vector3.new(v.X, 5.5, v.Z - 12.5), Vector3.new(v.X, 5.5, v.Z)),
		verdant_dome = CFrame.lookAt(Vector3.new(v.X, 5.5, v.Z - 12.5), Vector3.new(v.X, 5.5, v.Z)),
		void_caldera = CFrame.lookAt(Vector3.new(d.X, 5.5, d.Z - 11.0), Vector3.new(d.X, 5.5, d.Z)),
		pvp_arena = CFrame.new(PVP_CENTER.X, 5.5, PVP_CENTER.Z + 10),
	}
	return map[worldId]
end

--- Verifies every critical structural requirement of SS27_World before retiring SS27_StarterSafeZone.
function WorldBuilder.VerifyFinalGroundReady(): (boolean, string)
	if not worldRoot or worldRoot.Parent ~= workspace then
		return false, "SS27_World is not parented to Workspace"
	end
	local nexus = worldRoot:FindFirstChild("CentralNexus")
	if not nexus then
		return false, "CentralNexus missing"
	end
	local slab = nexus:FindFirstChild("MainIslandSlab")
	if not slab or not slab:IsA("BasePart") then
		return false, "MainIslandSlab missing"
	end
	if not slab.Anchored or not slab.CanCollide then
		return false, "MainIslandSlab not Anchored+CanCollide"
	end
	if slab.Size.X < 400 or slab.Size.Z < 400 then
		return false, `MainIslandSlab too small ({slab.Size.X}x{slab.Size.Z})`
	end
	if slab.Transparency >= 1 then
		return false, "MainIslandSlab is invisible"
	end
	local lobby = nexus:FindFirstChild("LobbySpawn")
	if not lobby or not lobby:IsA("SpawnLocation") or not lobby.Anchored or not lobby.CanCollide then
		return false, "LobbySpawn missing or unanchored"
	end
	if not (lobby :: any).Enabled then
		return false, "LobbySpawn not enabled"
	end
	local roads = worldRoot:FindFirstChild("Speedways")
	if not roads then
		return false, "Speedways missing"
	end
	for i = 1, Constants.MAX_PLAYERS_PER_SERVER do
		local pad = roads:FindFirstChild(`PlotPad_{i}`)
		if not pad or not pad:IsA("BasePart") or not pad.Anchored or not pad.CanCollide then
			return false, `PlotPad_{i} missing or unsafe`
		end
	end
	local catchFolder = worldRoot:FindFirstChild("SafetySubFloor")
	local catchNet = if catchFolder then catchFolder:FindFirstChild("BackupArenaFloor") else nil
	if not catchNet or not catchNet:IsA("BasePart") or not catchNet.Anchored or not catchNet.CanCollide then
		return false, "Deep invisible BackupArenaFloor missing"
	end
	return true, "ok"
end

--- Safe atomic handoff from the .rbxlx-embedded SS27_StarterSafeZone to SS27_World.
--- Keeps SS27_StarterSafeZone intact if ANY verification check fails so players can NEVER fall!
function WorldBuilder.RetireStarterSafeZone(): boolean
	local existingSafe = workspace:FindFirstChild("SS27_StarterSafeZone")
	local ok, reason = WorldBuilder.VerifyFinalGroundReady()
	if not ok then
		warn(`[SS27 World] Keeping SS27_StarterSafeZone active — final ground check failed: {reason}`)
		starterSafeZoneRetired = false
		return false
	end

	-- Safeguard any already-spawned early players before destroying the temporary starter floor
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if char then
			local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
			if hrp and hrp:IsA("BasePart") and hrp.Position.Y < 3.5 then
				pcall(function()
					local anyHrp: any = hrp
					anyHrp.AssemblyLinearVelocity = Vector3.zero
					anyHrp.AssemblyAngularVelocity = Vector3.zero
				end)
				char:PivotTo(WorldBuilder.GetSafeSpawnCFrame())
			end
		end
	end

	if existingSafe then
		local starterSpawn = existingSafe:FindFirstChild("StarterSpawnLocation")
		if starterSpawn and starterSpawn:IsA("SpawnLocation") then
			local anySpawn: any = starterSpawn
			anySpawn.Enabled = false
		end
		existingSafe:Destroy()
		print(
			"[SS27 World] StarterSafeZone handoff COMPLETE: retired duplicate starter floor after verifying MainIslandSlab (420x12x420) + LobbySpawn + 8 PlotPads + invisible SafetyCatchFloor (topY=-25)."
		)
	end
	starterSafeZoneRetired = true
	return true
end

function WorldBuilder.IsStarterSafeZoneRetired(): boolean
	return starterSafeZoneRetired
end

function WorldBuilder.GetSafeSpawnCFrame(): CFrame
	local pos = Vector3.new(0, Constants.SAFE_LOBBY_SPAWN_Y, Constants.SAFE_LOBBY_SPAWN_Z)
	return CFrame.lookAt(pos, Vector3.new(0, Constants.SAFE_LOBBY_SPAWN_Y, 0))
end

function WorldBuilder.IsBuilt(): boolean
	return worldRoot ~= nil
		and worldRoot.Parent == workspace
		and #plotAnchors == Constants.MAX_PLAYERS_PER_SERVER
end

function WorldBuilder.Build(onEasterEggFound: ((Player, string, number, string) -> ())?): Folder
	starterSafeZoneRetired = false
	local existing = workspace:FindFirstChild("SS27_World")
	if existing then
		existing:Destroy()
	end
	-- Remove default Studio template Baseplate if present (never overlap our 420x12x420 MainIslandSlab!)
	local defaultBaseplate = workspace:FindFirstChild("Baseplate")
	if defaultBaseplate then
		defaultBaseplate:Destroy()
	end

	setupAtmosphere()

	local root = Instance.new("Folder")
	root.Name = "SS27_World"
	-- Keep SS27_StarterSafeZone untouched until ALL final world ground parts are parented & verified!
	root.Parent = workspace
	worldRoot = root

	buildCentralNexus(root)
	buildBiomes(root)
	buildPlotSpeedwaysAndAnchors(root)
	buildSecretSkyIsland(root)
	buildEasterEggs(root, onEasterEggFound)
	buildAnimatedWorldPortalsAndPvpRing(root)
	-- v2.1.0-rc1: Premium 2027 Wayfinders, Tutorial Welcome Kiosk & Stylized Plaza Details
	-- All parts strictly vertically stacked on NexusRing_1 (topY = 0.50), ZERO Z-fighting, ZERO Neon!
	local wayFolder = Instance.new("Folder")
	wayFolder.Name = "Wayfinders"
	wayFolder.Parent = root

	-- 1) Tutorial Welcome Kiosk right next to LobbySpawn (0, 0.75, 34) — visible on Frame 1!
	local kPos = Vector3.new(10.5, 0.50, 31.5)
	local kLook = CFrame.lookAt(kPos, Vector3.new(0, 0.50, Constants.SAFE_LOBBY_SPAWN_Z))
	local kBase = makePart(
		wayFolder,
		"TutorialKioskBase",
		Vector3.new(4.2, 0.80, 2.4),
		kLook * CFrame.new(0, 0.40, 0),
		Color3.fromRGB(36, 46, 76),
		Enum.Material.SmoothPlastic,
		Enum.PartType.Block,
		true,
		0,
		false
	)
	kBase.CanQuery = false
	makePart(
		wayFolder,
		"TutorialKioskStem",
		Vector3.new(1.1, 4.40, 0.9),
		kLook * CFrame.new(0, 0.80 + 2.20, 0),
		Color3.fromRGB(52, 66, 104),
		Enum.Material.Metal,
		Enum.PartType.Block,
		true,
		0,
		false
	)
	local kBoard = makePart(
		wayFolder,
		"TutorialKioskBoard",
		Vector3.new(6.8, 3.20, 0.70),
		kLook * CFrame.new(0, 5.20 + 1.60, 0),
		Color3.fromRGB(22, 30, 56),
		Enum.Material.SmoothPlastic,
		Enum.PartType.Block,
		true,
		0,
		false
	)
	makePart(
		wayFolder,
		"TutorialKioskCap",
		Vector3.new(7.2, 0.48, 0.96),
		kLook * CFrame.new(0, 8.40 + 0.24, 0),
		Color3.fromRGB(255, 202, 48),
		accentMat(),
		Enum.PartType.Block,
		false,
		0,
		false
	)
	local kGui = Instance.new("BillboardGui")
	kGui.Name = "TutorialKioskGui"
	kGui.Size = UDim2.fromOffset(192, 56)
	kGui.StudsOffset = Vector3.new(0, 3.3, 0)
	kGui.MaxDistance = 42
	kGui.Parent = kBoard
	local kTitle = Instance.new("TextLabel")
	kTitle.BackgroundColor3 = Color3.fromRGB(14, 19, 36)
	kTitle.BackgroundTransparency = 0.14
	kTitle.Size = UDim2.fromScale(1, 1)
	kTitle.Font = Enum.Font.FredokaOne
	kTitle.TextScaled = true
	kTitle.Text = "📖 TUTORIAL & GUIDE\nDrücke [H] • Sammeln • Bauen • Raiden!"
	kTitle.TextColor3 = Color3.fromRGB(255, 212, 68)
	kTitle.TextStrokeTransparency = 0.25
	kTitle.Parent = kGui
	local kCorner = Instance.new("UICorner")
	kCorner.CornerRadius = UDim.new(0, 12)
	kCorner.Parent = kTitle

	-- 2) 5 Directional Biome & PvP Wayfinder Signposts at r = 51.2 (clear of NexusPylons r=43 & edge r=56!)
	local signDefs = {
		{ Id = "Solar", Deg = 337.5, Label = "☀ SOLAR SPIRE ➜", Col = Color3.fromRGB(246, 178, 72) },
		{ Id = "Cryo", Deg = 202.5, Label = "❄ CRYO VAULT ➜", Col = Color3.fromRGB(98, 216, 250) },
		{ Id = "Verdant", Deg = 22.5, Label = "🌿 VERDANT DOME ➜", Col = Color3.fromRGB(78, 224, 146) },
		{ Id = "Void", Deg = 157.5, Label = "🌌 VOID CALDERA ➜", Col = Color3.fromRGB(178, 114, 246) },
		{ Id = "Pvp", Deg = 292.5, Label = "⚔ PVP ARENA ➜", Col = Color3.fromRGB(246, 102, 138) },
	}
	for _, sd in ipairs(signDefs) do
		local rad = math.rad(sd.Deg)
		local r = 51.2
		local px, pz = math.cos(rad) * r, math.sin(rad) * r
		local outward = CFrame.lookAt(Vector3.new(px, 0.50, pz), Vector3.new(px * 1.4, 0.50, pz * 1.4))
		makePart(
			wayFolder,
			`WayfinderBase_{sd.Id}`,
			Vector3.new(2.2, 0.60, 2.2),
			outward * CFrame.new(0, 0.30, 0),
			Color3.fromRGB(40, 50, 82),
			Enum.Material.SmoothPlastic,
			Enum.PartType.Block,
			true,
			0,
			false
		)
		makePart(
			wayFolder,
			`WayfinderPole_{sd.Id}`,
			Vector3.new(0.65, 5.40, 0.65),
			outward * CFrame.new(0, 0.60 + 2.70, 0),
			Color3.fromRGB(58, 72, 112),
			Enum.Material.Metal,
			Enum.PartType.Block,
			true,
			0,
			false
		)
		local blade = makePart(
			wayFolder,
			`WayfinderArrow_{sd.Id}`,
			Vector3.new(0.60, 1.00, 3.60),
			outward * CFrame.new(0, 6.00 + 0.50, 0),
			sd.Col,
			accentMat(),
			Enum.PartType.Block,
			false,
			0,
			false
		)
		makePart(
			wayFolder,
			`WayfinderFinial_{sd.Id}`,
			Vector3.new(1.10, 0.55, 1.10),
			outward * CFrame.new(0, 7.00 + 0.275, 0),
			Color3.fromRGB(238, 246, 255),
			Enum.Material.SmoothPlastic,
			Enum.PartType.Block,
			false,
			0,
			false
		)
		local sbb = Instance.new("BillboardGui")
		sbb.Name = "WayfinderTag"
		sbb.Size = UDim2.fromOffset(145, 28)
		sbb.StudsOffset = Vector3.new(0, 2.2, 0)
		sbb.MaxDistance = 52
		sbb.Parent = blade
		local slbl = Instance.new("TextLabel")
		slbl.BackgroundColor3 = Color3.fromRGB(16, 22, 42)
		slbl.BackgroundTransparency = 0.2
		slbl.Size = UDim2.fromScale(1, 1)
		slbl.Font = Enum.Font.GothamBlack
		slbl.TextScaled = true
		slbl.Text = sd.Label
		slbl.TextColor3 = sd.Col
		slbl.TextStrokeTransparency = 0.25
		slbl.Parent = sbb
	end

	-- 3) 3 Stylized Low-Poly Plaza Planter Trees on remaining mid-sectors (67.5°, 112.5°, 247.5°, r = 51.2)
	local planterDefs = {
		{ Id = "East", Deg = 67.5, Leaf = Color3.fromRGB(72, 198, 146) },
		{ Id = "West", Deg = 112.5, Leaf = Color3.fromRGB(86, 188, 224) },
		{ Id = "North", Deg = 247.5, Leaf = Color3.fromRGB(142, 138, 232) },
	}
	for _, pd in ipairs(planterDefs) do
		local rad = math.rad(pd.Deg)
		local px, pz = math.cos(rad) * 51.2, math.sin(rad) * 51.2
		local baseCF = CFrame.new(px, 0.50, pz) * CFrame.Angles(0, -rad, 0)
		makePart(
			wayFolder,
			`PlanterBox_{pd.Id}`,
			Vector3.new(3.4, 0.90, 3.4),
			baseCF * CFrame.new(0, 0.45, 0),
			Color3.fromRGB(48, 58, 92),
			Enum.Material.SmoothPlastic,
			Enum.PartType.Block,
			true,
			0,
			false
		)
		makePart(
			wayFolder,
			`PlanterSoil_{pd.Id}`,
			Vector3.new(2.8, 0.30, 2.8),
			baseCF * CFrame.new(0, 0.90 + 0.15, 0),
			Color3.fromRGB(68, 54, 46),
			Enum.Material.SmoothPlastic,
			Enum.PartType.Block,
			false,
			0,
			false
		)
		makePart(
			wayFolder,
			`PlanterTrunk_{pd.Id}`,
			Vector3.new(0.95, 3.80, 0.95),
			baseCF * CFrame.new(0, 1.20 + 1.90, 0),
			Color3.fromRGB(98, 74, 58),
			Enum.Material.SmoothPlastic,
			Enum.PartType.Block,
			true,
			0,
			false
		)
		makePart(
			wayFolder,
			`PlanterCrownLow_{pd.Id}`,
			Vector3.new(4.2, 2.10, 4.2),
			baseCF * CFrame.new(0, 5.00 + 1.05, 0),
			pd.Leaf,
			Enum.Material.SmoothPlastic,
			Enum.PartType.Block,
			false,
			0,
			false
		)
		makePart(
			wayFolder,
			`PlanterCrownTop_{pd.Id}`,
			Vector3.new(2.6, 1.70, 2.6),
			baseCF * CFrame.new(0, 7.10 + 0.85, 0),
			Color3.fromRGB(
				math.min(255, math.floor(pd.Leaf.R * 255) + 28),
				math.min(255, math.floor(pd.Leaf.G * 255) + 24),
				math.min(255, math.floor(pd.Leaf.B * 255) + 20)
			),
			Enum.Material.SmoothPlastic,
			Enum.PartType.Block,
			false,
			0,
			false
		)
	end

	-- 4) 4 Sleek Plaza Seating Benches on open inner ring r = 34.0 (clear of NexusRing_2 r=27 & Pylons r=43!)
	local benchDegs = { 22.5, 157.5, 202.5, 337.5 }
	for bi, deg in ipairs(benchDegs) do
		local rad = math.rad(deg)
		local bx, bz = math.cos(rad) * 34.0, math.sin(rad) * 34.0
		local bCF = CFrame.lookAt(Vector3.new(bx, 0.50, bz), Vector3.new(0, 0.50, 0))
		makePart(
			wayFolder,
			`PlazaBenchBase_{bi}`,
			Vector3.new(4.8, 0.62, 1.6),
			bCF * CFrame.new(0, 0.31, 0),
			Color3.fromRGB(40, 50, 80),
			Enum.Material.Metal,
			Enum.PartType.Block,
			true,
			0,
			false
		)
		makePart(
			wayFolder,
			`PlazaBenchSeat_{bi}`,
			Vector3.new(5.2, 0.42, 2.0),
			bCF * CFrame.new(0, 0.62 + 0.21, 0),
			Color3.fromRGB(68, 178, 214),
			Enum.Material.SmoothPlastic,
			Enum.PartType.Block,
			true,
			0,
			false
		)
	end

	-- v2.3.0-rc1: AAA Next-Gen World Expansion (Market District, Labs & Leaderboard,
	-- Fountain Garden, 4 Distinct Biome Complexes, PvP Stadium, Elevated Terrain & Bridges)
	WorldLandmarkBuilder.BuildAll(root)

	-- v3.0.0-rc3: Ultimate Visual Rebuild (Surrounding sculpted Roblox Terrain ocean &
	-- 4 biome horizon mountain ranges, volumetric Clouds, non-blocky multi-puff forests,
	-- 3 WedgePart pitched-roof cozy buildings, 5 dedicated creature habitats, koi ponds,
	-- arched timber bridges, streetlamps, flowerbeds, Welcome Entry Pergola & sky islands)
	WorldVisualRebuild.BuildAll(root)

	-- Deep, completely invisible catch net (topY = -25)
	buildInvisibleCatchNet(root)

	-- Same-frame atomic handoff: retire duplicate SS27_StarterSafeZone only after ground verification succeeds
	WorldBuilder.RetireStarterSafeZone()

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

	local s = BIOME_CENTERS.SolarSpire
	local c = BIOME_CENTERS.CryoVault
	local v = BIOME_CENTERS.VerdantDome
	local d = BIOME_CENTERS.VoidCaldera
	local centers: { [string]: { Vector3 | number } } = {
		Nexus = { Vector3.new(0, 3.8, 0), 38 },
		SolarSpire = { Vector3.new(s.X, 3.8, s.Z), 14 },
		CryoVault = { Vector3.new(c.X, 3.8, c.Z), 14 },
		VerdantDome = { Vector3.new(v.X, 3.8, v.Z), 14 },
		VoidCaldera = { Vector3.new(d.X, 3.8, d.Z), 14 },
	}
	local entry = centers[biomeId] or centers.Nexus
	local center = entry[1] :: Vector3
	local radius = entry[2] :: number
	local ang = math.random() * math.pi * 2
	local dist = 5 + math.sqrt(math.random()) * math.max(1, radius - 5)
	return center + Vector3.new(math.cos(ang) * dist, 0, math.sin(ang) * dist)
end

return WorldBuilder
