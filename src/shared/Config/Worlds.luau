--!strict
--[[
	Worlds.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — 12-World Expansion & Multi-Place Registry.

	Defines the full 12-world universe with multi-place scaling metadata:
	  • Wave 1 (Flagship Active in Start Place — Quality First!):
	      1. Nexus City          (Central Hub + 8 Player Bases)
	      2. Solar Kingdom       (Sun-forged spires & golden ruins)
	      3. Frozen Empire       (Cryo aurora cathedral & glacier ridges)
	    (Plus legacy biome wings Verdant Crystal & Void Rift active in Start Place!)
	  • Wave 2–4 (Dedicated Sub-Places via TeleportAsync, PlaceId = 0 until published):
	      4. Neon Tokyo          5. Crystal Forest      6. Lava Underworld
	      7. Ocean Atlantis      8. Sky Islands         9. Cyber Metropolis
	     10. Ancient Temple     11. Lunar Colony       12. Secret Void Dimension
]]

export type WorldStatus = "ActiveInStartPlace" | "SubPlaceReady" | "PlannedWave"

export type WorldDef = {
	Id: string,
	Order: number,
	Name: string,
	Subtitle: string,
	Status: WorldStatus,
	ReleaseWave: number,
	PlaceId: number, -- 0 = not yet published as separate sub-place in Creator Hub
	RequiredPrestige: number,
	RecommendedPlayersPerServer: number,
	StreamingMinRadius: number,
	StreamingTargetRadius: number,
	PrimaryColor: { number },
	AccentColor: { number },
	AmbientColor: { number },
	ClockTime: number,
	MusicMoodKey: string,
	NativeResourceId: string,
	SignatureBossId: string,
	SignatureEventId: string,
	SecretHint: string,
	NativeCreatures: { string },
	DefaultWeather: string,
}

local ORDER: { string } = {
	"nexus_city",
	"solar_kingdom",
	"frozen_empire",
	"neon_tokyo",
	"crystal_forest",
	"lava_underworld",
	"ocean_atlantis",
	"sky_islands",
	"cyber_metropolis",
	"ancient_temple",
	"lunar_colony",
	"secret_void_dimension",
}

local BY_ID: { [string]: WorldDef } = {
	nexus_city = {
		Id = "nexus_city",
		Order = 1,
		Name = "Nexus City",
		Subtitle = "The shimmering astral capital linking every rift.",
		Status = "ActiveInStartPlace",
		ReleaseWave = 1,
		PlaceId = 0,
		RequiredPrestige = 0,
		RecommendedPlayersPerServer = 8,
		StreamingMinRadius = 96,
		StreamingTargetRadius = 512,
		PrimaryColor = { 34, 198, 255 },
		AccentColor = { 255, 215, 64 },
		AmbientColor = { 42, 52, 84 },
		ClockTime = 17.6,
		MusicMoodKey = "cyber_chill",
		NativeResourceId = "nexus_quartz",
		SignatureBossId = "VoidBossRaid",
		SignatureEventId = "GoldenSurge",
		SecretHint = "Look beneath the northern astrolabe ring during a meteor shower.",
		NativeCreatures = { "volt_pup", "glow_fin", "prism_fox", "pulse_hawk", "rift_paradox" },
		DefaultWeather = "ClearAurora",
	},
	solar_kingdom = {
		Id = "solar_kingdom",
		Order = 2,
		Name = "Solar Kingdom",
		Subtitle = "Floating gilded obelisks fueled by perpetual dusk.",
		Status = "ActiveInStartPlace",
		ReleaseWave = 1,
		PlaceId = 0,
		RequiredPrestige = 0,
		RecommendedPlayersPerServer = 8,
		StreamingMinRadius = 96,
		StreamingTargetRadius = 512,
		PrimaryColor = { 255, 186, 46 },
		AccentColor = { 255, 96, 48 },
		AmbientColor = { 82, 54, 38 },
		ClockTime = 16.8,
		MusicMoodKey = "solar_dusk",
		NativeResourceId = "solar_amber",
		SignatureBossId = "SolarTitanRaid",
		SignatureEventId = "SolarFlare",
		SecretHint = "Align all three sundial beacons at the golden courtyard.",
		NativeCreatures = { "spark_beetle", "ember_kit", "aegis_lion", "solaris_phoenix", "sun_emperor" },
		DefaultWeather = "SunbeamHaze",
	},
	frozen_empire = {
		Id = "frozen_empire",
		Order = 3,
		Name = "Frozen Empire",
		Subtitle = "Translucent glacier cathedrals beneath dancing auroras.",
		Status = "ActiveInStartPlace",
		ReleaseWave = 1,
		PlaceId = 0,
		RequiredPrestige = 0,
		RecommendedPlayersPerServer = 8,
		StreamingMinRadius = 96,
		StreamingTargetRadius = 512,
		PrimaryColor = { 126, 238, 255 },
		AccentColor = { 112, 168, 255 },
		AmbientColor = { 34, 56, 88 },
		ClockTime = 19.2,
		MusicMoodKey = "cryo_aurora",
		NativeResourceId = "frost_prism",
		SignatureBossId = "GlacierWyrmRaid",
		SignatureEventId = "FrozenWorld",
		SecretHint = "Stand beside the hollow Cryo Spire when aurora snow falls.",
		NativeCreatures = { "frost_wisp", "glacier_owl", "cryo_mammoth", "aurora_fox", "borealis_dragon" },
		DefaultWeather = "AuroraSnow",
	},
	neon_tokyo = {
		Id = "neon_tokyo",
		Order = 4,
		Name = "Neon Tokyo",
		Subtitle = "Rain-slick holographic rooftops & synth-arcade alleys.",
		Status = "SubPlaceReady",
		ReleaseWave = 2,
		PlaceId = 0, -- TODO_CREATOR_HUB: Sub-place PlaceId
		RequiredPrestige = 1,
		RecommendedPlayersPerServer = 12,
		StreamingMinRadius = 80,
		StreamingTargetRadius = 420,
		PrimaryColor = { 255, 64, 178 },
		AccentColor = { 56, 246, 255 },
		AmbientColor = { 40, 26, 72 },
		ClockTime = 21.5,
		MusicMoodKey = "cyber_chill",
		NativeResourceId = "neon_circuit",
		SignatureBossId = "MechaOniRaid",
		SignatureEventId = "NeonMonsoon",
		SecretHint = "Follow the flickering ramen lantern symbols up the spire.",
		NativeCreatures = { "holo_kitsune", "arcade_slime", "cyber_crane", "katana_mantis" },
		DefaultWeather = "NeonRain",
	},
	crystal_forest = {
		Id = "crystal_forest",
		Order = 5,
		Name = "Crystal Forest",
		Subtitle = "Bioluminescent canopy of singing prism trees.",
		Status = "SubPlaceReady",
		ReleaseWave = 2,
		PlaceId = 0,
		RequiredPrestige = 1,
		RecommendedPlayersPerServer = 12,
		StreamingMinRadius = 88,
		StreamingTargetRadius = 460,
		PrimaryColor = { 74, 244, 168 },
		AccentColor = { 166, 255, 118 },
		AmbientColor = { 28, 62, 54 },
		ClockTime = 15.8,
		MusicMoodKey = "cryo_aurora",
		NativeResourceId = "verdant_spore",
		SignatureBossId = "ElderCanopyRaid",
		SignatureEventId = "CrystalRain",
		SecretHint = "Chime the moss-covered quartz mushrooms in rising pitch.",
		NativeCreatures = { "moss_hopper", "vine_drake", "glimmer_stag", "spore_moth", "emerald_dryad" },
		DefaultWeather = "PrismSpores",
	},
	lava_underworld = {
		Id = "lava_underworld",
		Order = 6,
		Name = "Lava Underworld",
		Subtitle = "Obsidian forge bridges above roaring magma rivers.",
		Status = "SubPlaceReady",
		ReleaseWave = 2,
		PlaceId = 0,
		RequiredPrestige = 2,
		RecommendedPlayersPerServer = 12,
		StreamingMinRadius = 80,
		StreamingTargetRadius = 420,
		PrimaryColor = { 255, 86, 38 },
		AccentColor = { 255, 212, 74 },
		AmbientColor = { 76, 28, 22 },
		ClockTime = 20.0,
		MusicMoodKey = "solar_dusk",
		NativeResourceId = "solar_amber",
		SignatureBossId = "ObsidianColossusRaid",
		SignatureEventId = "LavaFlood",
		SecretHint = "Cross the cooled basalt chain during an ash calm.",
		NativeCreatures = { "magma_tortoise", "cinder_hound", "obsidian_golem", "inferno_wyvern" },
		DefaultWeather = "EmberAsh",
	},
	ocean_atlantis = {
		Id = "ocean_atlantis",
		Order = 7,
		Name = "Ocean Atlantis",
		Subtitle = "Sunken pearl domes & luminescent coral highways.",
		Status = "PlannedWave",
		ReleaseWave = 3,
		PlaceId = 0,
		RequiredPrestige = 3,
		RecommendedPlayersPerServer = 12,
		StreamingMinRadius = 88,
		StreamingTargetRadius = 450,
		PrimaryColor = { 38, 186, 238 },
		AccentColor = { 114, 255, 226 },
		AmbientColor = { 22, 58, 86 },
		ClockTime = 13.5,
		MusicMoodKey = "cryo_aurora",
		NativeResourceId = "frost_prism",
		SignatureBossId = "AbyssalKrakenRaid",
		SignatureEventId = "TidalSurge",
		SecretHint = "Enter the kelp arch when bioluminescent jellyfish ascend.",
		NativeCreatures = { "coral_crab", "pearl_ray", "tide_kraken", "poseidon_serpent" },
		DefaultWeather = "BubbleCurrent",
	},
	sky_islands = {
		Id = "sky_islands",
		Order = 8,
		Name = "Sky Islands",
		Subtitle = "Cloud-borne sanctuaries linked by wind-stream rings.",
		Status = "PlannedWave",
		ReleaseWave = 3,
		PlaceId = 0,
		RequiredPrestige = 4,
		RecommendedPlayersPerServer = 12,
		StreamingMinRadius = 110,
		StreamingTargetRadius = 560,
		PrimaryColor = { 166, 222, 255 },
		AccentColor = { 255, 236, 148 },
		AmbientColor = { 72, 92, 126 },
		ClockTime = 10.5,
		MusicMoodKey = "solar_dusk",
		NativeResourceId = "nexus_quartz",
		SignatureBossId = "TempestRocRaid",
		SignatureEventId = "TailwindGale",
		SecretHint = "Glide behind the highest rainbow waterfall.",
		NativeCreatures = { "cloud_puff", "zephyr_griffin", "thunder_valkyrie", "sky_sovereign" },
		DefaultWeather = "HighClouds",
	},
	cyber_metropolis = {
		Id = "cyber_metropolis",
		Order = 9,
		Name = "Cyber Metropolis",
		Subtitle = "Hyper-vertical quantum towers & maglev energy loops.",
		Status = "PlannedWave",
		ReleaseWave = 3,
		PlaceId = 0,
		RequiredPrestige = 5,
		RecommendedPlayersPerServer = 12,
		StreamingMinRadius = 72,
		StreamingTargetRadius = 400,
		PrimaryColor = { 54, 255, 212 },
		AccentColor = { 148, 92, 255 },
		AmbientColor = { 26, 38, 66 },
		ClockTime = 22.0,
		MusicMoodKey = "void_pulse",
		NativeResourceId = "neon_circuit",
		SignatureBossId = "OvermindCoreRaid",
		SignatureEventId = "DataOverclock",
		SecretHint = "Read the binary skyline sequence on Tower 07.",
		NativeCreatures = { "nano_drone", "matrix_panther", "quantum_warden" },
		DefaultWeather = "DigitalMist",
	},
	ancient_temple = {
		Id = "ancient_temple",
		Order = 10,
		Name = "Ancient Temple",
		Subtitle = "Star-carved monoliths guarding forgotten relics.",
		Status = "PlannedWave",
		ReleaseWave = 4,
		PlaceId = 0,
		RequiredPrestige = 6,
		RecommendedPlayersPerServer = 12,
		StreamingMinRadius = 88,
		StreamingTargetRadius = 460,
		PrimaryColor = { 232, 194, 108 },
		AccentColor = { 78, 236, 192 },
		AmbientColor = { 62, 52, 42 },
		ClockTime = 16.2,
		MusicMoodKey = "solar_dusk",
		NativeResourceId = "verdant_spore",
		SignatureBossId = "RelicSphinxRaid",
		SignatureEventId = "GlobalTreasureHunt",
		SecretHint = "Step only on lotus glyphs across the sunken hall.",
		NativeCreatures = { "jade_scarab", "sand_sphinx", "relic_sentinel" },
		DefaultWeather = "GoldenDust",
	},
	lunar_colony = {
		Id = "lunar_colony",
		Order = 11,
		Name = "Lunar Colony",
		Subtitle = "Low-gravity glass domes gazing across ringed planets.",
		Status = "PlannedWave",
		ReleaseWave = 4,
		PlaceId = 0,
		RequiredPrestige = 8,
		RecommendedPlayersPerServer = 12,
		StreamingMinRadius = 96,
		StreamingTargetRadius = 520,
		PrimaryColor = { 196, 214, 255 },
		AccentColor = { 132, 255, 244 },
		AmbientColor = { 30, 36, 58 },
		ClockTime = 23.0,
		MusicMoodKey = "void_pulse",
		NativeResourceId = "void_essence",
		SignatureBossId = "CosmicBossAttack",
		SignatureEventId = "GravityGlitch",
		SecretHint = "Bounce across three crater relays during an eclipse.",
		NativeCreatures = { "moon_hare", "crater_mech", "starlight_pegasus", "nebula_whale" },
		DefaultWeather = "Starfall",
	},
	secret_void_dimension = {
		Id = "secret_void_dimension",
		Order = 12,
		Name = "Secret Void Dimension",
		Subtitle = "A fractured horizon beyond time where anomalies awaken.",
		Status = "PlannedWave",
		ReleaseWave = 4,
		PlaceId = 0,
		RequiredPrestige = 10,
		RecommendedPlayersPerServer = 8,
		StreamingMinRadius = 96,
		StreamingTargetRadius = 520,
		PrimaryColor = { 188, 68, 255 },
		AccentColor = { 120, 255, 248 },
		AmbientColor = { 24, 14, 44 },
		ClockTime = 0.0,
		MusicMoodKey = "void_pulse",
		NativeResourceId = "void_essence",
		SignatureBossId = "VoidBossRaid",
		SignatureEventId = "SecretPortal",
		SecretHint = "Only opens when a server completes a Void Resonance Portal.",
		NativeCreatures = {
			"void_fox",
			"nebula_wyrm",
			"eclipse_hydra",
			"astral_leviathan",
			"chrono_seraph",
			"eternity_archon",
			"omega_singularity",
		},
		DefaultWeather = "VoidRift",
	},
}

local Worlds = {
	Order = ORDER,
	ById = BY_ID,
}

function Worlds.Get(id: string): WorldDef?
	return BY_ID[id]
end

function Worlds.GetCount(): number
	return #ORDER
end

function Worlds.GetActiveFlagships(): { WorldDef }
	local out: { WorldDef } = {}
	for _, id in ipairs(ORDER) do
		local w = BY_ID[id]
		if w.Status == "ActiveInStartPlace" then
			table.insert(out, w)
		end
	end
	return out
end

function Worlds.CanEnter(worldId: string, playerPrestige: number): (boolean, string)
	local w = BY_ID[worldId]
	if not w then
		return false, "Unknown world."
	end
	if playerPrestige < w.RequiredPrestige then
		return false, `Requires Prestige {w.RequiredPrestige} to enter {w.Name}.`
	end
	return true, w.Name
end

function Worlds.GetPlaceIdMap(): { [string]: number }
	local map: { [string]: number } = {}
	for _, id in ipairs(ORDER) do
		map[id] = BY_ID[id].PlaceId
	end
	return map
end

return table.freeze(Worlds)
