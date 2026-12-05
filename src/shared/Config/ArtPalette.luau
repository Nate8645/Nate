--!strict
--[[
	ArtPalette.luau
	STEAL & SURVIVE 2027 (v2.3.0-rc1 — NEXT GENERATION VISUAL EXPERIENCE)
	Pure standalone Art Direction, Material, Biome Atmosphere, Creature Archetype
	& 3-Tier Graphics Profile configuration (--!strict, zero side effects).

	Visual Identity: "Luminous Rift-Futurism 2027"
	• Vibrant, controlled daylight palettes (no blinding neon walls!)
	• Crisp architectural silhouettes with PBR materials (Marble, Slate, Sandstone,
	  Ice, Snow, Grass, Basalt, Metal, WoodPlanks, Granite, SmoothPlastic)
	• Strong figure-ground separation between interactive gameplay & scenic props
]]

export type RGB = { number }

export type BiomePalette = {
	Id: string,
	DisplayName: string,
	DisplayNameDE: string,
	Ground: RGB,
	Trim: RGB,
	Structure: RGB,
	Accent: RGB,
	FoliageOrCrystal: RGB,
	AtmosphereTint: RGB,
	FogDensity: number,
	AmbientSoundKey: string,
	MoodTag: string,
}

export type GraphicsProfileConfig = {
	Id: "LOW" | "MEDIUM" | "HIGH",
	LabelDE: string,
	LabelEN: string,
	GlobalShadows: boolean,
	CreatureCullDistance: number,
	AnimNearRatio: number,
	AnimMidRatio: number,
	ParticleBurstMax: number,
	ParticleRateScale: number,
	DetailVisibilityDistance: number,
	TargetHardware: string,
}

export type CreatureArchetypeDef = {
	Id: string,
	LabelDE: string,
	LabelEN: string,
	PrimaryAccessory: string,
	EvolutionFeatureMk2: string,
	EvolutionFeatureMk3: string,
	DefaultAnimState: string,
	AccentMaterialName: string,
}

local BIOMES: { [string]: BiomePalette } = {
	Nexus = {
		Id = "Nexus",
		DisplayName = "Grand Nexus Plaza",
		DisplayNameDE = "Großer Nexus-Platz",
		Ground = { 218, 226, 238 },
		Trim = { 54, 188, 224 },
		Structure = { 44, 56, 86 },
		Accent = { 244, 198, 72 },
		FoliageOrCrystal = { 62, 198, 138 },
		AtmosphereTint = { 214, 232, 250 },
		FogDensity = 0.14,
		AmbientSoundKey = "ambient_nexus",
		MoodTag = "Bright futuristic social hub",
	},
	SolarSpire = {
		Id = "SolarSpire",
		DisplayName = "Solar Spire",
		DisplayNameDE = "Sonnenspitze",
		Ground = { 226, 188, 118 },
		Trim = { 184, 132, 58 },
		Structure = { 212, 166, 94 },
		Accent = { 248, 196, 56 },
		FoliageOrCrystal = { 74, 156, 84 },
		AtmosphereTint = { 255, 224, 168 },
		FogDensity = 0.18,
		AmbientSoundKey = "ambient_solar_spire",
		MoodTag = "Warm golden desert ruins & solar tech",
	},
	CryoVault = {
		Id = "CryoVault",
		DisplayName = "Cryo Vault",
		DisplayNameDE = "Kryo-Tresor",
		Ground = { 214, 236, 248 },
		Trim = { 104, 192, 228 },
		Structure = { 154, 188, 212 },
		Accent = { 78, 216, 242 },
		FoliageOrCrystal = { 128, 226, 248 },
		AtmosphereTint = { 196, 230, 252 },
		FogDensity = 0.22,
		AmbientSoundKey = "ambient_cryo_vault",
		MoodTag = "Crisp frozen glacier & research station",
	},
	VerdantDome = {
		Id = "VerdantDome",
		DisplayName = "Verdant Dome",
		DisplayNameDE = "Smaragd-Kuppel",
		Ground = { 78, 168, 102 },
		Trim = { 126, 104, 78 },
		Structure = { 96, 116, 102 },
		Accent = { 82, 224, 154 },
		FoliageOrCrystal = { 54, 186, 92 },
		AtmosphereTint = { 200, 242, 214 },
		FogDensity = 0.17,
		AmbientSoundKey = "ambient_verdant_dome",
		MoodTag = "Lush fantasy forest, waterfall & ancient tech",
	},
	VoidCaldera = {
		Id = "VoidCaldera",
		DisplayName = "Void Caldera",
		DisplayNameDE = "Leeren-Kaldera",
		Ground = { 46, 38, 66 },
		Trim = { 148, 68, 206 },
		Structure = { 34, 30, 48 },
		Accent = { 228, 72, 118 },
		FoliageOrCrystal = { 176, 86, 234 },
		AtmosphereTint = { 178, 132, 212 },
		FogDensity = 0.26,
		AmbientSoundKey = "ambient_void_caldera",
		MoodTag = "Dramatic volcanic obsidian & floating rift stones",
	},
	PvpArena = {
		Id = "PvpArena",
		DisplayName = "Rift Duel Arena",
		DisplayNameDE = "Rift-Duellarena",
		Ground = { 52, 60, 88 },
		Trim = { 236, 92, 118 },
		Structure = { 36, 44, 68 },
		Accent = { 56, 208, 240 },
		FoliageOrCrystal = { 248, 198, 64 },
		AtmosphereTint = { 216, 222, 244 },
		FogDensity = 0.14,
		AmbientSoundKey = "ambient_nexus",
		MoodTag = "Balanced competitive stadium",
	},
}

local GRAPHICS_PROFILES: { [string]: GraphicsProfileConfig } = {
	LOW = {
		Id = "LOW",
		LabelDE = "NIEDRIG (Leicht / Mobil)",
		LabelEN = "LOW (Performance / Mobile)",
		GlobalShadows = false,
		CreatureCullDistance = 105,
		AnimNearRatio = 0.35,
		AnimMidRatio = 0.70,
		ParticleBurstMax = 12,
		ParticleRateScale = 0.35,
		DetailVisibilityDistance = 120,
		TargetHardware = "Athlon 3000G / GT 1030 / Low-End Android / Older Phones",
	},
	MEDIUM = {
		Id = "MEDIUM",
		LabelDE = "MITTEL (Ausgewogen)",
		LabelEN = "MEDIUM (Balanced)",
		GlobalShadows = true,
		CreatureCullDistance = 165,
		AnimNearRatio = 0.42,
		AnimMidRatio = 0.75,
		ParticleBurstMax = 28,
		ParticleRateScale = 0.75,
		DetailVisibilityDistance = 210,
		TargetHardware = "GT 1030 / Integrated GPU / Modern Tablets & Phones",
	},
	HIGH = {
		Id = "HIGH",
		LabelDE = "HOCH (Premium)",
		LabelEN = "HIGH (Premium)",
		GlobalShadows = true,
		CreatureCullDistance = 235,
		AnimNearRatio = 0.50,
		AnimMidRatio = 0.80,
		ParticleBurstMax = 48,
		ParticleRateScale = 1.0,
		DetailVisibilityDistance = 360,
		TargetHardware = "Dedicated Gaming PCs / Flagship Devices",
	},
}

local CREATURE_ARCHETYPES: { CreatureArchetypeDef } = {
	{
		Id = "Companion",
		LabelDE = "Begleiter",
		LabelEN = "Small Companion",
		PrimaryAccessory = "TuftedEars",
		EvolutionFeatureMk2 = "ShoulderPadsAndTailPlume",
		EvolutionFeatureMk3 = "HeroicScarfCrestAndHalo",
		DefaultAnimState = "idle",
		AccentMaterialName = "SmoothPlastic",
	},
	{
		Id = "Flying",
		LabelDE = "Flugwesen",
		LabelEN = "Flying Creature",
		PrimaryAccessory = "FeatherCrest",
		EvolutionFeatureMk2 = "TwinWingFins",
		EvolutionFeatureMk3 = "RegalQuadWingSpans",
		DefaultAnimState = "flying",
		AccentMaterialName = "SmoothPlastic",
	},
	{
		Id = "Mechanical",
		LabelDE = "Mechanisch",
		LabelEN = "Mechanical Construct",
		PrimaryAccessory = "TwinAntennaVisor",
		EvolutionFeatureMk2 = "TitaniumPauldrons",
		EvolutionFeatureMk3 = "ReactorGyroRing",
		DefaultAnimState = "idle",
		AccentMaterialName = "Metal",
	},
	{
		Id = "Forest",
		LabelDE = "Waldwesen",
		LabelEN = "Forest Creature",
		PrimaryAccessory = "LeafSproutCrown",
		EvolutionFeatureMk2 = "MossyBarkMantle",
		EvolutionFeatureMk3 = "BlossomCanopyAntlers",
		DefaultAnimState = "walking",
		AccentMaterialName = "Grass",
	},
	{
		Id = "Aquatic",
		LabelDE = "Aquatisch",
		LabelEN = "Aquatic Creature",
		PrimaryAccessory = "DorsalRibbonFin",
		EvolutionFeatureMk2 = "CoralGillsAndSideFins",
		EvolutionFeatureMk3 = "TidalPearlCrest",
		DefaultAnimState = "flying",
		AccentMaterialName = "Ice",
	},
	{
		Id = "Crystal",
		LabelDE = "Kristallwesen",
		LabelEN = "Crystal Creature",
		PrimaryAccessory = "FacetedPrismShard",
		EvolutionFeatureMk2 = "TwinGeodeSpikes",
		EvolutionFeatureMk3 = "OrbitalDiamondCluster",
		DefaultAnimState = "idle",
		AccentMaterialName = "Granite",
	},
	{
		Id = "Elemental",
		LabelDE = "Elementar",
		LabelEN = "Elemental Spirit",
		PrimaryAccessory = "ElementalCoreFlanks",
		EvolutionFeatureMk2 = "TwinElementHorns",
		EvolutionFeatureMk3 = "RadiantElementWings",
		DefaultAnimState = "flying",
		AccentMaterialName = "Marble",
	},
	{
		Id = "Mythical",
		LabelDE = "Mythisch",
		LabelEN = "Mythical Beast",
		PrimaryAccessory = "SweptManeOrHorns",
		EvolutionFeatureMk2 = "GildedArmorPlates",
		EvolutionFeatureMk3 = "SovereignCrestWings",
		DefaultAnimState = "idle",
		AccentMaterialName = "Metal",
	},
	{
		Id = "Dimensional",
		LabelDE = "Dimensional",
		LabelEN = "Dimensional Anomaly",
		PrimaryAccessory = "FloatingRiftShards",
		EvolutionFeatureMk2 = "DualOrbitNodes",
		EvolutionFeatureMk3 = "SingularityArchCrown",
		DefaultAnimState = "flying",
		AccentMaterialName = "Slate",
	},
	{
		Id = "Guardian",
		LabelDE = "Wächter",
		LabelEN = "Legendary Guardian",
		PrimaryAccessory = "AegisShoulderShields",
		EvolutionFeatureMk2 = "TwinAegisHornsAndMantle",
		EvolutionFeatureMk3 = "CitadelCapeAndCrown",
		DefaultAnimState = "idle",
		AccentMaterialName = "Metal",
	},
}

-- Official 2026 Roblox Creator Hub branding upload specifications (verified 2026-12-05)
local ROBLOX_BRANDING_SPECS = {
	GameIcon = { Width = 512, Height = 512, Aspect = "1:1", SafeCirclePct = 100 },
	Thumbnail = { Width = 1920, Height = 1080, Aspect = "16:9", MaxBytes = 3_000_000, MaxCount = 10 },
	BadgeIcon = { Width = 512, Height = 512, Aspect = "1:1", SafeCirclePct = 90 },
	GamePassIcon = { Width = 512, Height = 512, Aspect = "1:1", SafeCirclePct = 90 },
	DecalMaxEdge = 1024,
}

local SHAPE_TO_ARCHETYPE: { [string]: string } = {
	fox = "Companion",
	cat = "Companion",
	pup = "Companion",
	rabbit = "Companion",
	bear = "Companion",
	owl = "Flying",
	moth = "Flying",
	phoenix = "Flying",
	bat = "Flying",
	bird = "Flying",
	beetle = "Mechanical",
	crab = "Mechanical",
	mech = "Mechanical",
	drone = "Mechanical",
	golem = "Guardian",
	tortoise = "Forest",
	stag = "Forest",
	sprout = "Forest",
	koi = "Aquatic",
	jelly = "Aquatic",
	shark = "Aquatic",
	whale = "Aquatic",
	geode = "Crystal",
	crystal = "Crystal",
	prism = "Crystal",
	serpent = "Elemental",
	sprite = "Elemental",
	flame = "Elemental",
	dragon = "Mythical",
	lion = "Mythical",
	griffin = "Mythical",
	singularity = "Dimensional",
	wraith = "Dimensional",
	void = "Dimensional",
	titan = "Guardian",
	sentinel = "Guardian",
}

local ArtPalette = {
	ThemeName = "Luminous Rift-Futurism 2027",
	Biomes = BIOMES,
	GraphicsProfiles = GRAPHICS_PROFILES,
	CreatureArchetypes = CREATURE_ARCHETYPES,
	RobloxBrandingSpecs = ROBLOX_BRANDING_SPECS,
	MinVerticalSeparationStuds = 0.14,
	MaxAllowedTerrainStepStuds = 1.6,
}

function ArtPalette.GetBiome(biomeId: string): BiomePalette
	return BIOMES[biomeId] or BIOMES.Nexus
end

function ArtPalette.GetGraphicsProfile(profileId: string): GraphicsProfileConfig
	return GRAPHICS_PROFILES[profileId] or GRAPHICS_PROFILES.MEDIUM
end

function ArtPalette.ResolveArchetypeForShape(
	shape: string,
	rarityId: string?,
	indexHash: number?
): CreatureArchetypeDef
	local key = SHAPE_TO_ARCHETYPE[string.lower(shape or "")]
	if not key then
		if rarityId == "Mythic" or rarityId == "Celestial" or rarityId == "Omega" then
			key = "Guardian"
		elseif rarityId == "Legendary" then
			key = "Mythical"
		else
			local idx = ((indexHash or 1) % #CREATURE_ARCHETYPES) + 1
			return CREATURE_ARCHETYPES[idx]
		end
	end
	for _, a in ipairs(CREATURE_ARCHETYPES) do
		if a.Id == key then
			return a
		end
	end
	return CREATURE_ARCHETYPES[1]
end

return table.freeze(ArtPalette)
