--!strict
--[[
	Crafting.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — Deterministic World-Resource Crafting Catalog.

	100% ZERO-RNG, 100% FREE GAMEPLAY-EARNED RESOURCES.
	Acts as a healthy long-term economic resource sink (prevents 90–365 day inflation!)
	while giving explorers exciting rewards across all 12 worlds & 4 seasons.
]]

export type ResourceDef = {
	Id: string,
	Name: string,
	SourceWorld: string,
	Color: { number },
	IsSeasonal: boolean,
}

export type CraftRecipeDef = {
	Id: string,
	Name: string,
	Category: "CosmeticDecor" | "CosmeticTrail" | "CosmeticTag" | "Trophy" | "Utility" | "Seasonal",
	Description: string,
	RequiredEnergy: number,
	RequiredShards: number,
	RequiredResources: { [string]: number },
	RewardType: "UnlockDecor"
		| "UnlockTrail"
		| "UnlockNametag"
		| "UnlockTrophy"
		| "UnlockSkin"
		| "GrantShards",
	RewardValue: string | number,
	OneTime: boolean,
}

local RESOURCE_ORDER: { string } = {
	"nexus_quartz",
	"solar_amber",
	"frost_prism",
	"verdant_spore",
	"neon_circuit",
	"void_essence",
	"seasonal_starlight",
}

local RESOURCES: { [string]: ResourceDef } = {
	nexus_quartz = {
		Id = "nexus_quartz",
		Name = "Nexus Quartz",
		SourceWorld = "nexus_city",
		Color = { 76, 218, 255 },
		IsSeasonal = false,
	},
	solar_amber = {
		Id = "solar_amber",
		Name = "Solar Amber",
		SourceWorld = "solar_kingdom",
		Color = { 255, 192, 54 },
		IsSeasonal = false,
	},
	frost_prism = {
		Id = "frost_prism",
		Name = "Frost Prism",
		SourceWorld = "frozen_empire",
		Color = { 142, 244, 255 },
		IsSeasonal = false,
	},
	verdant_spore = {
		Id = "verdant_spore",
		Name = "Verdant Spore",
		SourceWorld = "crystal_forest",
		Color = { 82, 246, 162 },
		IsSeasonal = false,
	},
	neon_circuit = {
		Id = "neon_circuit",
		Name = "Neon Circuit",
		SourceWorld = "neon_tokyo",
		Color = { 255, 76, 198 },
		IsSeasonal = false,
	},
	void_essence = {
		Id = "void_essence",
		Name = "Void Essence",
		SourceWorld = "secret_void_dimension",
		Color = { 188, 76, 255 },
		IsSeasonal = false,
	},
	seasonal_starlight = {
		Id = "seasonal_starlight",
		Name = "Seasonal Starlight",
		SourceWorld = "nexus_city",
		Color = { 255, 244, 166 },
		IsSeasonal = true,
	},
}

local RECIPE_ORDER: { string } = {
	"craft_shard_bundle",
	"craft_prism_fountain",
	"craft_solar_obelisk",
	"craft_cryo_arch",
	"craft_verdant_bonsai",
	"craft_cyber_lantern",
	"craft_void_mirror",
	"craft_trail_aurora",
	"craft_trail_ember",
	"craft_skin_glacier_glass",
	"craft_tag_master_crafter",
	"craft_trophy_world_forger",
}

local RECIPES: { [string]: CraftRecipeDef } = {
	craft_shard_bundle = {
		Id = "craft_shard_bundle",
		Name = "Refine 25 Starlight Shards",
		Category = "Utility",
		Description = "Repeatable sink: distill excess Energy & world ore into 25 guaranteed Shards.",
		RequiredEnergy = 2500,
		RequiredShards = 0,
		RequiredResources = { nexus_quartz = 5, solar_amber = 2 },
		RewardType = "GrantShards",
		RewardValue = 25,
		OneTime = false,
	},
	craft_prism_fountain = {
		Id = "craft_prism_fountain",
		Name = "Prism Resonance Fountain",
		Category = "CosmeticDecor",
		Description = "A glowing courtyard centerpiece forged from Nexus Quartz & Frost Prisms.",
		RequiredEnergy = 4000,
		RequiredShards = 15,
		RequiredResources = { nexus_quartz = 8, frost_prism = 4 },
		RewardType = "UnlockDecor",
		RewardValue = "prism_fountain",
		OneTime = true,
	},
	craft_solar_obelisk = {
		Id = "craft_solar_obelisk",
		Name = "Solar Kingdom Obelisk",
		Category = "CosmeticDecor",
		Description = "Miniature golden sundial monument for your base courtyard.",
		RequiredEnergy = 8500,
		RequiredShards = 20,
		RequiredResources = { solar_amber = 10, nexus_quartz = 4 },
		RewardType = "UnlockDecor",
		RewardValue = "solar_obelisk",
		OneTime = true,
	},
	craft_cryo_arch = {
		Id = "craft_cryo_arch",
		Name = "Frozen Empire Arch",
		Category = "CosmeticDecor",
		Description = "Sculpted aurora ice archway pulsing softly at your gate.",
		RequiredEnergy = 8500,
		RequiredShards = 20,
		RequiredResources = { frost_prism = 10, nexus_quartz = 4 },
		RewardType = "UnlockDecor",
		RewardValue = "cryo_arch",
		OneTime = true,
	},
	craft_verdant_bonsai = {
		Id = "craft_verdant_bonsai",
		Name = "Crystal Canopy Bonsai",
		Category = "CosmeticDecor",
		Description = "Floating crystalline bonsai tree radiating calm emerald motes.",
		RequiredEnergy = 12000,
		RequiredShards = 25,
		RequiredResources = { verdant_spore = 12, nexus_quartz = 5 },
		RewardType = "UnlockDecor",
		RewardValue = "verdant_bonsai",
		OneTime = true,
	},
	craft_cyber_lantern = {
		Id = "craft_cyber_lantern",
		Name = "Synth-Arcade Lantern Pair",
		Category = "CosmeticDecor",
		Description = "Neon Tokyo holographic lanterns floating beside your vault.",
		RequiredEnergy = 18000,
		RequiredShards = 30,
		RequiredResources = { neon_circuit = 10, solar_amber = 6 },
		RewardType = "UnlockDecor",
		RewardValue = "cyber_lantern",
		OneTime = true,
	},
	craft_void_mirror = {
		Id = "craft_void_mirror",
		Name = "Astral Rift Mirror",
		Category = "CosmeticDecor",
		Description = "A swirling decorative nebula frame forged from rare Void Essence.",
		RequiredEnergy = 45000,
		RequiredShards = 60,
		RequiredResources = { void_essence = 8, frost_prism = 8 },
		RewardType = "UnlockDecor",
		RewardValue = "void_mirror",
		OneTime = true,
	},
	craft_trail_aurora = {
		Id = "craft_trail_aurora",
		Name = "Aurora Ribbon Trail",
		Category = "CosmeticTrail",
		Description = "Free earnable glacial aurora streak while sprinting or dashing.",
		RequiredEnergy = 15000,
		RequiredShards = 25,
		RequiredResources = { frost_prism = 8, seasonal_starlight = 4 },
		RewardType = "UnlockTrail",
		RewardValue = "aurora_ribbon",
		OneTime = true,
	},
	craft_trail_ember = {
		Id = "craft_trail_ember",
		Name = "Solar Comet Trail",
		Category = "CosmeticTrail",
		Description = "Free earnable golden-ember streak leaving warm sparks behind you.",
		RequiredEnergy = 15000,
		RequiredShards = 25,
		RequiredResources = { solar_amber = 8, seasonal_starlight = 4 },
		RewardType = "UnlockTrail",
		RewardValue = "solar_comet",
		OneTime = true,
	},
	craft_skin_glacier_glass = {
		Id = "craft_skin_glacier_glass",
		Name = "Glacier Glass Creature Skin",
		Category = "Seasonal",
		Description = "Free seasonal earnable crystalline skin for any creature you own!",
		RequiredEnergy = 32000,
		RequiredShards = 45,
		RequiredResources = { frost_prism = 12, seasonal_starlight = 10 },
		RewardType = "UnlockSkin",
		RewardValue = "glacier_glass",
		OneTime = true,
	},
	craft_tag_master_crafter = {
		Id = "craft_tag_master_crafter",
		Name = "[FORGEMASTER] Nametag",
		Category = "CosmeticTag",
		Description = "Prestige-free crafting title proving mastery of world resources.",
		RequiredEnergy = 60000,
		RequiredShards = 50,
		RequiredResources = { nexus_quartz = 15, solar_amber = 10, frost_prism = 10, verdant_spore = 10 },
		RewardType = "UnlockNametag",
		RewardValue = "forgemaster",
		OneTime = true,
	},
	craft_trophy_world_forger = {
		Id = "craft_trophy_world_forger",
		Name = "World Forger Monument Trophy",
		Category = "Trophy",
		Description = "Long-term prestige sink honoring explorers across every biome.",
		RequiredEnergy = 250000,
		RequiredShards = 120,
		RequiredResources = {
			nexus_quartz = 25,
			solar_amber = 20,
			frost_prism = 20,
			verdant_spore = 20,
			neon_circuit = 15,
			void_essence = 15,
		},
		RewardType = "UnlockTrophy",
		RewardValue = "world_forger",
		OneTime = true,
	},
}

local Crafting = {
	ResourceOrder = RESOURCE_ORDER,
	Resources = RESOURCES,
	RecipeOrder = RECIPE_ORDER,
	Recipes = RECIPES,
}

function Crafting.GetResource(id: string): ResourceDef?
	return RESOURCES[id]
end

function Crafting.GetRecipe(id: string): CraftRecipeDef?
	return RECIPES[id]
end

return table.freeze(Crafting)
