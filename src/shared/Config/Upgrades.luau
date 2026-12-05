--!strict
--[[
	Upgrades.luau
	STEAL & SURVIVE 2027 — Base upgrades, floors, themes, decorations, trophies & prestige config.
]]

export type UpgradeTrack = {
	Id: string,
	Name: string,
	Description: string,
	MaxLevel: number,
	BaseCost: number,
	CostGrowth: number,
	Currency: "Energy" | "Shards",
	ValueAtLevel: (level: number) -> number,
	FormatValue: (level: number) -> string,
}

export type ThemeDefinition = {
	Id: string,
	Name: string,
	FloorColor: { number },
	WallColor: { number },
	NeonColor: { number },
	SecondaryNeon: { number },
	ShardCost: number, -- 0 = free starter or Pass-only
	RequiresVip: boolean,
	RequiresPassKey: string?,
}

export type DecorationDefinition = {
	Id: string,
	Name: string,
	Description: string,
	ShardCost: number,
	RequiresVip: boolean,
	Color: { number },
	Style: string,
}

export type TrophyDefinition = {
	Id: string,
	Name: string,
	RequirementText: string,
	Color: { number },
}

local TRACKS: { [string]: UpgradeTrack } = {
	SlotsLevel = {
		Id = "SlotsLevel",
		Name = "Creature Pedestals",
		Description = "Adds glowing display slots to deploy more earning creatures.",
		MaxLevel = 9, -- Level 1 = 4 slots ... Level 9 = 12 slots (4 per floor across 3 floors)
		BaseCost = 100,
		CostGrowth = 2.05,
		Currency = "Energy",
		ValueAtLevel = function(lvl: number): number
			return 3 + math.clamp(lvl, 1, 9)
		end,
		FormatValue = function(lvl: number): string
			return `{3 + math.clamp(lvl, 1, 9)} Slots`
		end,
	},
	ShieldLevel = {
		Id = "ShieldLevel",
		Name = "Dome Energy Shield",
		Description = "Extends shield duration and shortens recharge cooldown.",
		MaxLevel = 8,
		BaseCost = 140,
		CostGrowth = 1.9,
		Currency = "Energy",
		ValueAtLevel = function(lvl: number): number
			return 30 + math.clamp(lvl, 1, 8) * 6 -- 36s -> 78s
		end,
		FormatValue = function(lvl: number): string
			return `{30 + math.clamp(lvl, 1, 8) * 6}s Shield`
		end,
	},
	GateLevel = {
		Id = "GateLevel",
		Name = "Laser Security Gate",
		Description = "Slows raiding intruders and gives earlier alarm warnings.",
		MaxLevel = 8,
		BaseCost = 160,
		CostGrowth = 1.95,
		Currency = "Energy",
		ValueAtLevel = function(lvl: number): number
			return 2.0 + math.clamp(lvl, 1, 8) * 0.7 -- 2.7s -> 7.6s breach time
		end,
		FormatValue = function(lvl: number): string
			return string.format("%.1fs Lock", 2.0 + math.clamp(lvl, 1, 8) * 0.7)
		end,
	},
	VaultLevel = {
		Id = "VaultLevel",
		Name = "Energy Vault Silo",
		Description = "Expands uncollected resource capacity for bigger payouts.",
		MaxLevel = 10,
		BaseCost = 90,
		CostGrowth = 2.15,
		Currency = "Energy",
		ValueAtLevel = function(lvl: number): number
			return math.floor(400 * (2.2 ^ (math.clamp(lvl, 1, 10) - 1)))
		end,
		FormatValue = function(lvl: number): string
			local v = math.floor(400 * (2.2 ^ (math.clamp(lvl, 1, 10) - 1)))
			if v >= 1_000_000 then
				return string.format("%.1fM Cap", v / 1_000_000)
			elseif v >= 1_000 then
				return string.format("%.1fK Cap", v / 1_000)
			end
			return `{v} Cap`
		end,
	},
	FloorLevel = {
		Id = "FloorLevel",
		Name = "Expandable Floors",
		Description = "Builds towering upper decks with neon jump-pads and panoramic glow.",
		MaxLevel = 3,
		BaseCost = 1800,
		CostGrowth = 5.5,
		Currency = "Energy",
		ValueAtLevel = function(lvl: number): number
			return math.clamp(lvl, 1, 3)
		end,
		FormatValue = function(lvl: number): string
			return `{math.clamp(lvl, 1, 3)} / 3 Floors`
		end,
	},
	SpeedLevel = {
		Id = "SpeedLevel",
		Name = "Hyper-Stride Boots",
		Description = "Run faster carrying creatures home and intercepting raiders.",
		MaxLevel = 8,
		BaseCost = 120,
		CostGrowth = 1.85,
		Currency = "Energy",
		ValueAtLevel = function(lvl: number): number
			return 20 + (math.clamp(lvl, 1, 8) - 1) * 2.2 -- 20 -> 35.4 walkspeed
		end,
		FormatValue = function(lvl: number): string
			return string.format("%.0f SPD", 20 + (math.clamp(lvl, 1, 8) - 1) * 2.2)
		end,
	},
}

local TRACK_ORDER: { string } = {
	"SlotsLevel",
	"VaultLevel",
	"ShieldLevel",
	"GateLevel",
	"SpeedLevel",
	"FloorLevel",
}

local THEMES: { [string]: ThemeDefinition } = {
	neon_cyber = {
		Id = "neon_cyber",
		Name = "Sunlit Sanctuary",
		FloorColor = { 232, 228, 218 },
		WallColor = { 244, 241, 234 },
		NeonColor = { 46, 198, 232 },
		SecondaryNeon = { 246, 198, 72 },
		ShardCost = 0,
		RequiresVip = false,
		RequiresPassKey = nil,
	},
	emerald_bio = {
		Id = "emerald_bio",
		Name = "Verdant Bio-Lab",
		FloorColor = { 20, 42, 36 },
		WallColor = { 30, 66, 54 },
		NeonColor = { 58, 245, 152 },
		SecondaryNeon = { 172, 255, 108 },
		ShardCost = 35,
		RequiresVip = false,
		RequiresPassKey = nil,
	},
	cryo_crystal = {
		Id = "cryo_crystal",
		Name = "Cryo Prism",
		FloorColor = { 26, 46, 68 },
		WallColor = { 48, 86, 124 },
		NeonColor = { 142, 244, 255 },
		SecondaryNeon = { 98, 178, 255 },
		ShardCost = 55,
		RequiresVip = false,
		RequiresPassKey = nil,
	},
	solar_gold = {
		Id = "solar_gold",
		Name = "Solar Sovereign",
		FloorColor = { 44, 34, 26 },
		WallColor = { 76, 56, 36 },
		NeonColor = { 255, 206, 58 },
		SecondaryNeon = { 255, 128, 42 },
		ShardCost = 0,
		RequiresVip = true,
		RequiresPassKey = "VIP",
	},
	void_mythic = {
		Id = "void_mythic",
		Name = "Void Singularity",
		FloorColor = { 18, 14, 34 },
		WallColor = { 38, 24, 74 },
		NeonColor = { 186, 76, 255 },
		SecondaryNeon = { 98, 255, 244 },
		ShardCost = 120,
		RequiresVip = false,
		RequiresPassKey = "THEME_PACK",
	},
	aurora_citadel = {
		Id = "aurora_citadel",
		Name = "Aurora Citadel",
		FloorColor = { 20, 34, 52 },
		WallColor = { 34, 68, 92 },
		NeonColor = { 84, 255, 214 },
		SecondaryNeon = { 148, 128, 255 },
		ShardCost = 140,
		RequiresVip = false,
		RequiresPassKey = "THEME_PACK",
	},
	prism_palace = {
		Id = "prism_palace",
		Name = "Prism Palace",
		FloorColor = { 34, 28, 56 },
		WallColor = { 62, 52, 98 },
		NeonColor = { 255, 232, 134 },
		SecondaryNeon = { 118, 252, 255 },
		ShardCost = 0,
		RequiresVip = false,
		RequiresPassKey = "SUPPORTER_BUNDLE",
	},
	-- v2.4.0-rc1: 8 Iconic Purely-Visual Base Themes (ZERO defense or income boost!)
	cyberpunk_hq = {
		Id = "cyberpunk_hq",
		Name = "Cyberpunk Headquarters",
		FloorColor = { 24, 28, 48 },
		WallColor = { 42, 48, 78 },
		NeonColor = { 54, 218, 244 },
		SecondaryNeon = { 236, 78, 168 },
		ShardCost = 160,
		RequiresVip = false,
		RequiresPassKey = nil,
	},
	golden_palace = {
		Id = "golden_palace",
		Name = "Golden Palace",
		FloorColor = { 218, 206, 178 },
		WallColor = { 188, 152, 82 },
		NeonColor = { 248, 204, 68 },
		SecondaryNeon = { 238, 224, 172 },
		ShardCost = 200,
		RequiresVip = true,
		RequiresPassKey = "VIP",
	},
	crystal_fortress = {
		Id = "crystal_fortress",
		Name = "Crystal Fortress",
		FloorColor = { 196, 224, 242 },
		WallColor = { 116, 172, 214 },
		NeonColor = { 88, 224, 246 },
		SecondaryNeon = { 172, 198, 252 },
		ShardCost = 150,
		RequiresVip = false,
		RequiresPassKey = nil,
	},
	ancient_temple = {
		Id = "ancient_temple",
		Name = "Ancient Temple",
		FloorColor = { 198, 168, 118 },
		WallColor = { 154, 126, 84 },
		NeonColor = { 232, 178, 66 },
		SecondaryNeon = { 92, 178, 116 },
		ShardCost = 110,
		RequiresVip = false,
		RequiresPassKey = nil,
	},
	space_station = {
		Id = "space_station",
		Name = "Space Station",
		FloorColor = { 214, 222, 234 },
		WallColor = { 62, 74, 102 },
		NeonColor = { 66, 194, 246 },
		SecondaryNeon = { 244, 164, 62 },
		ShardCost = 140,
		RequiresVip = false,
		RequiresPassKey = nil,
	},
	tropical_paradise = {
		Id = "tropical_paradise",
		Name = "Tropical Paradise",
		FloorColor = { 226, 204, 148 },
		WallColor = { 142, 102, 66 },
		NeonColor = { 64, 212, 186 },
		SecondaryNeon = { 88, 198, 104 },
		ShardCost = 95,
		RequiresVip = false,
		RequiresPassKey = nil,
	},
	frozen_citadel = {
		Id = "frozen_citadel",
		Name = "Frozen Citadel",
		FloorColor = { 218, 238, 250 },
		WallColor = { 102, 152, 194 },
		NeonColor = { 108, 226, 252 },
		SecondaryNeon = { 232, 246, 255 },
		ShardCost = 165,
		RequiresVip = false,
		RequiresPassKey = nil,
	},
	void_sanctuary = {
		Id = "void_sanctuary",
		Name = "Void Sanctuary",
		FloorColor = { 34, 28, 52 },
		WallColor = { 56, 42, 86 },
		NeonColor = { 174, 84, 236 },
		SecondaryNeon = { 228, 86, 134 },
		ShardCost = 180,
		RequiresVip = false,
		RequiresPassKey = nil,
	},
}

local DECORATIONS: { [string]: DecorationDefinition } = {
	holo_palm = {
		Id = "holo_palm",
		Name = "Holo Crystal Tree",
		Description = "A softly glowing futuristic courtyard tree.",
		ShardCost = 15,
		RequiresVip = false,
		Color = { 62, 240, 178 },
		Style = "tree",
	},
	neon_fountain = {
		Id = "neon_fountain",
		Name = "Plasma Fountain",
		Description = "Floating rings spraying sparkling light particles.",
		ShardCost = 30,
		RequiresVip = false,
		Color = { 68, 214, 255 },
		Style = "fountain",
	},
	star_arch = {
		Id = "star_arch",
		Name = "Starlight Archway",
		Description = "Heroic welcome arch above your front speedway.",
		ShardCost = 45,
		RequiresVip = false,
		Color = { 214, 96, 255 },
		Style = "arch",
	},
	solar_obelisk = {
		Id = "solar_obelisk",
		Name = "Sovereign Obelisk",
		Description = "Golden VIP courtyard monument with rotating apex.",
		ShardCost = 0,
		RequiresVip = true,
		Color = { 255, 212, 68 },
		Style = "obelisk",
	},
}

local TROPHIES: { [string]: TrophyDefinition } = {
	first_capture = {
		Id = "first_capture",
		Name = "First Spark",
		RequirementText = "Collect your first creature from the Rift.",
		Color = { 64, 224, 255 },
	},
	first_fusion = {
		Id = "first_fusion",
		Name = "Alchemist",
		RequirementText = "Fuse 3 identical creatures into Mk.II.",
		Color = { 188, 92, 255 },
	},
	defender_hero = {
		Id = "defender_hero",
		Name = "Vault Guardian",
		RequirementText = "Intercept a raider before they escape.",
		Color = { 72, 235, 145 },
	},
	boss_slayer = {
		Id = "boss_slayer",
		Name = "Rift Vanquisher",
		RequirementText = "Help the server defeat a Co-op Void Boss.",
		Color = { 255, 92, 168 },
	},
	prestige_crown = {
		Id = "prestige_crown",
		Name = "Ascended Architect",
		RequirementText = "Reach Prestige Level 1.",
		Color = { 255, 215, 64 },
	},
	egg_hunter = {
		Id = "egg_hunter",
		Name = "Secret Seeker",
		RequirementText = "Discover all 3 hidden Biome Easter Eggs.",
		Color = { 120, 255, 248 },
	},
	codex_master = {
		Id = "codex_master",
		Name = "Nexus Master",
		RequirementText = "Discover all 20 launch creatures in the Codex.",
		Color = { 255, 242, 150 },
	},
	daily_champ = {
		Id = "daily_champ",
		Name = "Daily Spark",
		RequirementText = "Complete 3 voluntary daily challenges.",
		Color = { 98, 248, 198 },
	},
	mission_hero = {
		Id = "mission_hero",
		Name = "Server Uniter",
		RequirementText = "Help finish a cooperative Server Mission.",
		Color = { 255, 168, 86 },
	},
}

local PRESTIGE_TITLES: { string } = {
	"Rift Rookie",
	"Neon Architect",
	"Vault Vanguard",
	"Starlight Luminary",
	"Nexus Sovereign",
	"Cosmic Mythmaker",
	"Rift Eternal",
}

local Upgrades = {
	Tracks = TRACKS,
	TrackOrder = TRACK_ORDER,
	Themes = THEMES,
	Decorations = DECORATIONS,
	Trophies = TROPHIES,
	PrestigeTitles = PRESTIGE_TITLES,
}

function Upgrades.GetCost(trackId: string, currentLevel: number): number?
	local track = TRACKS[trackId]
	if not track then
		return nil
	end
	if currentLevel >= track.MaxLevel then
		return nil
	end
	local safeLevel = math.max(1, math.floor(currentLevel))
	return math.floor(track.BaseCost * (track.CostGrowth ^ (safeLevel - 1)) + 0.5)
end

function Upgrades.RequiredFloorForSlots(slotsLevel: number): number
	local slots = TRACKS.SlotsLevel.ValueAtLevel(slotsLevel)
	if slots <= 4 then
		return 1
	elseif slots <= 8 then
		return 2
	else
		return 3
	end
end

return table.freeze(Upgrades)
