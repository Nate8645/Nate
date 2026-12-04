--!strict
--[[
	Rarities.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — 10 Rarity Tiers (Common -> Transcendent,
	exact weight sum = 100.0) + 12 Spectacular Free World Mutations (1.0x -> 10.0x).
	ZERO paid luck or lootboxes — every drop is 100% free gameplay-earned!
]]

local Types = require(script.Parent.Parent.Types)

export type RarityConfig = Types.RarityConfig
export type RarityId = Types.RarityId

local ORDER: { RarityId } = {
	"Common",
	"Uncommon",
	"Rare",
	"Epic",
	"Legendary",
	"Mythic",
	"Divine",
	"Celestial",
	"Secret",
	"Transcendent",
}

local BY_ID: { [RarityId]: RarityConfig } = {
	Common = {
		Id = "Common",
		DisplayName = "Common",
		Order = 1,
		Weight = 44.0,
		Color = { 165, 185, 205 },
		GlowIntensity = 0.6,
		IncomeMultiplier = 1.0,
		FusionShardCost = 2,
		CodexShardReward = 3,
		AnnounceGlobally = false,
	},
	Uncommon = {
		Id = "Uncommon",
		DisplayName = "Uncommon",
		Order = 2,
		Weight = 25.0,
		Color = { 72, 235, 145 },
		GlowIntensity = 0.9,
		IncomeMultiplier = 1.75,
		FusionShardCost = 4,
		CodexShardReward = 5,
		AnnounceGlobally = false,
	},
	Rare = {
		Id = "Rare",
		DisplayName = "Rare",
		Order = 3,
		Weight = 14.5,
		Color = { 56, 182, 255 },
		GlowIntensity = 1.25,
		IncomeMultiplier = 3.2,
		FusionShardCost = 8,
		CodexShardReward = 10,
		AnnounceGlobally = false,
	},
	Epic = {
		Id = "Epic",
		DisplayName = "Epic",
		Order = 4,
		Weight = 8.2,
		Color = { 188, 92, 255 },
		GlowIntensity = 1.6,
		IncomeMultiplier = 6.5,
		FusionShardCost = 14,
		CodexShardReward = 18,
		AnnounceGlobally = true,
	},
	Legendary = {
		Id = "Legendary",
		DisplayName = "Legendary",
		Order = 5,
		Weight = 4.2,
		Color = { 255, 196, 48 },
		GlowIntensity = 2.0,
		IncomeMultiplier = 14.0,
		FusionShardCost = 25,
		CodexShardReward = 30,
		AnnounceGlobally = true,
	},
	Mythic = {
		Id = "Mythic",
		DisplayName = "Mythic",
		Order = 6,
		Weight = 2.1,
		Color = { 255, 68, 152 },
		GlowIntensity = 2.4,
		IncomeMultiplier = 32.0,
		FusionShardCost = 45,
		CodexShardReward = 55,
		AnnounceGlobally = true,
	},
	Divine = {
		Id = "Divine",
		DisplayName = "Divine",
		Order = 7,
		Weight = 1.0,
		Color = { 255, 245, 158 },
		GlowIntensity = 2.9,
		IncomeMultiplier = 75.0,
		FusionShardCost = 80,
		CodexShardReward = 95,
		AnnounceGlobally = true,
	},
	Celestial = {
		Id = "Celestial",
		DisplayName = "Celestial",
		Order = 8,
		Weight = 0.55,
		Color = { 142, 206, 255 },
		GlowIntensity = 3.3,
		IncomeMultiplier = 125.0,
		FusionShardCost = 110,
		CodexShardReward = 140,
		AnnounceGlobally = true,
	},
	Secret = {
		Id = "Secret",
		DisplayName = "SECRET",
		Order = 9,
		Weight = 0.35,
		Color = { 120, 255, 248 },
		GlowIntensity = 3.7,
		IncomeMultiplier = 200.0,
		FusionShardCost = 150,
		CodexShardReward = 210,
		AnnounceGlobally = true,
	},
	Transcendent = {
		Id = "Transcendent",
		DisplayName = "TRANSCENDENT",
		Order = 10,
		Weight = 0.10,
		Color = { 255, 134, 246 },
		GlowIntensity = 4.2,
		IncomeMultiplier = 360.0,
		FusionShardCost = 240,
		CodexShardReward = 350,
		AnnounceGlobally = true,
	},
}

-- 12 Free World Mutations (ordered gently from Normal -> Celestial)
local VARIANT_ORDER: { Types.VariantId } = {
	"Normal",
	"Giant",
	"Golden",
	"Frozen",
	"Shadow",
	"Radiant",
	"Infernal",
	"Prismatic",
	"Diamond",
	"Voidtouched",
	"Cosmic",
	"Celestial",
}

local VARIANT_MULTIPLIERS: { [string]: number } = {
	Normal = 1.0,
	Giant = 2.0,
	Golden = 2.5,
	Frozen = 2.8,
	Shadow = 3.2,
	Radiant = 4.0,
	Infernal = 4.5,
	Prismatic = 5.0,
	Diamond = 5.8,
	Voidtouched = 6.5,
	Cosmic = 8.0,
	Celestial = 10.0,
}

local VARIANT_COLORS: { [string]: { number } } = {
	Normal = { 255, 255, 255 },
	Giant = { 145, 225, 255 },
	Golden = { 255, 215, 64 },
	Frozen = { 128, 242, 255 },
	Shadow = { 108, 86, 156 },
	Radiant = { 255, 140, 255 },
	Infernal = { 255, 92, 38 },
	Prismatic = { 112, 255, 236 },
	Diamond = { 196, 244, 255 },
	Voidtouched = { 196, 68, 255 },
	Cosmic = { 98, 134, 255 },
	Celestial = { 255, 236, 148 },
}

-- Accessible symbol markers for Colorblind players (WCAG-friendly non-color distinction!)
local RARITY_SYMBOLS: { [RarityId]: string } = {
	Common = "●",
	Uncommon = "◆",
	Rare = "▲",
	Epic = "★",
	Legendary = "♛",
	Mythic = "✦",
	Divine = "☀",
	Celestial = "☄",
	Secret = "◈",
	Transcendent = "✧",
}

local function getTotalWeight(): number
	local total = 0
	for _, id in ipairs(ORDER) do
		total += BY_ID[id].Weight
	end
	return total
end

local Rarities = {
	Order = ORDER,
	ById = BY_ID,
	Symbols = RARITY_SYMBOLS,
	VariantOrder = VARIANT_ORDER,
	VariantMultipliers = VARIANT_MULTIPLIERS,
	VariantColors = VARIANT_COLORS,
	TotalWeight = getTotalWeight(),
}

function Rarities.Get(id: string): RarityConfig?
	return BY_ID[id :: RarityId]
end

function Rarities.IsValidVariant(variant: string): boolean
	return VARIANT_MULTIPLIERS[variant] ~= nil
end

function Rarities.GetExactPercentage(id: RarityId): number
	local cfg = BY_ID[id]
	if not cfg then
		return 0
	end
	return (cfg.Weight / Rarities.TotalWeight) * 100
end

return table.freeze(Rarities)
