--!strict
--[[
	Seasons.luau
	STEAL & SURVIVE 2027 — Automatic Calendar-Driven Seasonal World Overlays.
	Adds subtle seasonal atmosphere, shard bonus biome & free celebratory flavor
	year-round without forcing FOMO or paid battle passes.
]]

export type SeasonConfig = {
	Id: string,
	Name: string,
	Badge: string,
	Description: string,
	BonusBiome: string,
	ShardBonusMult: number,
	AccentColor: { number },
	SkyColor: { number },
	DecayColor: { number },
	ClockTime: number,
}

local SEASONS: { [string]: SeasonConfig } = {
	winter_frost = {
		Id = "winter_frost",
		Name = "Winter Frost Rift",
		Badge = "❄ FROST SEASON",
		Description = "Aurora skies shimmer above the Nexus! +20% bonus Shards during events & Cryo Vault surges.",
		BonusBiome = "CryoVault",
		ShardBonusMult = 1.2,
		AccentColor = { 136, 244, 255 },
		SkyColor = { 82, 148, 224 },
		DecayColor = { 28, 34, 78 },
		ClockTime = 17.8,
	},
	spring_bloom = {
		Id = "spring_bloom",
		Name = "Spring Bloom Surge",
		Badge = "🌿 BLOOM SEASON",
		Description = "Bioluminescent spores light up the plaza! +20% bonus Shards around Verdant Dome.",
		BonusBiome = "VerdantDome",
		ShardBonusMult = 1.2,
		AccentColor = { 76, 248, 164 },
		SkyColor = { 96, 174, 212 },
		DecayColor = { 34, 62, 78 },
		ClockTime = 16.9,
	},
	solar_solstice = {
		Id = "solar_solstice",
		Name = "Solar Solstice Festival",
		Badge = "☀ SOLSTICE",
		Description = "Golden dusk bathes every spire! +20% bonus Shards around Solar Spire.",
		BonusBiome = "SolarSpire",
		ShardBonusMult = 1.2,
		AccentColor = { 255, 212, 68 },
		SkyColor = { 218, 152, 98 },
		DecayColor = { 86, 42, 68 },
		ClockTime = 17.4,
	},
	astral_eclipse = {
		Id = "astral_eclipse",
		Name = "Astral Eclipse Gala",
		Badge = "🌑 ECLIPSE",
		Description = "Twilight constellations awaken Void Caldera! +20% bonus Shards across the Rift.",
		BonusBiome = "VoidCaldera",
		ShardBonusMult = 1.2,
		AccentColor = { 206, 92, 255 },
		SkyColor = { 108, 84, 198 },
		DecayColor = { 36, 18, 66 },
		ClockTime = 18.2,
	},
}

local Seasons = {
	ById = SEASONS,
}

function Seasons.GetForMonth(month: number): SeasonConfig
	local m = math.clamp(math.floor(month), 1, 12)
	if m == 12 or m == 1 or m == 2 then
		return SEASONS.winter_frost
	elseif m >= 3 and m <= 5 then
		return SEASONS.spring_bloom
	elseif m >= 6 and m <= 8 then
		return SEASONS.solar_solstice
	else
		return SEASONS.astral_eclipse
	end
end

function Seasons.GetCurrent(unixTimestamp: number?): SeasonConfig
	local ts = unixTimestamp or os.time()
	local ok, tbl = pcall(function()
		return os.date("!*t", ts)
	end)
	if ok and type(tbl) == "table" and type((tbl :: any).month) == "number" then
		return Seasons.GetForMonth((tbl :: any).month)
	end
	return SEASONS.winter_frost
end

return table.freeze(Seasons)
