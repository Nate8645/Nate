--!strict
--[[
	Rarities.luau
	STEAL & SURVIVE 2027 — 8 Rarity Tiers (Common -> Secret) + 6 Spectacular Free
	World Mutations (Normal, Giant, Golden, Radiant, Prismatic, Voidtouched).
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
	"Secret",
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
		Weight = 26.0,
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
		Weight = 15.0,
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
		Weight = 4.0,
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
		Weight = 1.8,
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
		Weight = 0.75,
		Color = { 255, 245, 158 },
		GlowIntensity = 3.0,
		IncomeMultiplier = 75.0,
		FusionShardCost = 80,
		CodexShardReward = 100,
		AnnounceGlobally = true,
	},
	Secret = {
		Id = "Secret",
		DisplayName = "SECRET",
		Order = 8,
		Weight = 0.25,
		Color = { 120, 255, 248 },
		GlowIntensity = 3.5,
		IncomeMultiplier = 180.0,
		FusionShardCost = 140,
		CodexShardReward = 200,
		AnnounceGlobally = true,
	},
}

local VARIANT_ORDER: { Types.VariantId } = {
	"Normal",
	"Giant",
	"Golden",
	"Radiant",
	"Prismatic",
	"Voidtouched",
}

local VARIANT_MULTIPLIERS: { [string]: number } = {
	Normal = 1.0,
	Giant = 2.0,
	Golden = 2.5,
	Radiant = 4.0,
	Prismatic = 5.0,
	Voidtouched = 6.0,
}

local VARIANT_COLORS: { [string]: { number } } = {
	Normal = { 255, 255, 255 },
	Giant = { 145, 225, 255 },
	Golden = { 255, 215, 64 },
	Radiant = { 255, 140, 255 },
	Prismatic = { 112, 255, 236 },
	Voidtouched = { 196, 68, 255 },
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
