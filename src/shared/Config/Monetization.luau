--!strict
--[[
	Monetization.luau
	STEAL & SURVIVE 2027 — Fair, Roblox-compliant Game Passes & Developer Products.

	COMPLIANCE & TRANSPARENCY RULES:
	1. ZERO Pay-to-Win: No combat advantage, no bypass of defender shields, no forced loss.
	2. ZERO Paid Random Items in v1.0: No paid lootboxes, spin wheels, paid luck potions,
	   or mystery Robux eggs (avoids regulatory restrictions in UK/NL/BE/AU/BR & keeps game fair).
	3. ZERO Fake IDs: All GamePassId / ProductId entries start at 0 (`TODO_CREATOR_HUB_ID`).
	   Before publishing, create each item in Roblox Creator Hub -> Monetization, then
	   replace the `0` with your real numeric ID.

	See MONETIZATION.md and docs/PUBLISHING_GUIDE.md for exact pricing rationale & DevEx 2026 rules.
]]

export type GamePassDef = {
	Key: string,
	Name: string,
	SuggestedRobuxPrice: number, -- Guide for Creator Dashboard setup (enable Regional Pricing!)
	GamePassId: number, -- 0 = NOT YET CREATED in Roblox Creator Hub!
	Category: "Cosmetic" | "VIP" | "Social",
	Description: string,
	Perks: { string },
}

export type DevProductDef = {
	Key: string,
	Name: string,
	SuggestedRobuxPrice: number,
	ProductId: number, -- 0 = NOT YET CREATED in Roblox Creator Hub!
	Category: "Cosmetic" | "SocialEvent" | "Tip",
	Description: string,
	RewardType: string,
	RewardValue: string | number,
}

local GAME_PASSES: { [string]: GamePassDef } = {
	VIP = {
		Key = "VIP",
		Name = "VIP Architect Pass",
		SuggestedRobuxPrice = 299,
		GamePassId = 0, -- TODO_CREATOR_HUB: Replace with real Game Pass ID after publishing
		Category = "VIP",
		Description = "Signature golden style, chat crown, Solar Sovereign base theme, Sovereign Obelisk decor & sparkle aura.",
		Perks = {
			"Solar Sovereign golden base theme",
			"Exclusive Sovereign Obelisk decoration",
			"Golden [VIP] overhead nametag & halo trail",
			"+2 cosmetic decoration display slots",
		},
	},
	THEME_PACK = {
		Key = "THEME_PACK",
		Name = "Cosmic Themes Pack",
		SuggestedRobuxPrice = 149,
		GamePassId = 0, -- TODO_CREATOR_HUB: Replace with real Game Pass ID after publishing
		Category = "Cosmetic",
		Description = "Unlocks the Void Singularity base theme plus luminous dual-color lighting trim.",
		Perks = {
			"Instant Void Singularity base theme",
			"Matching holographic shield tint",
		},
	},
	EMOTES_TRAILS = {
		Key = "EMOTES_TRAILS",
		Name = "Neon Trails & Emotes",
		SuggestedRobuxPrice = 119,
		GamePassId = 0, -- TODO_CREATOR_HUB: Replace with real Game Pass ID after publishing
		Category = "Cosmetic",
		Description = "Celebrate victories with 3 vibrant neon sprint trails and victory sparkle bursts.",
		Perks = {
			"Cyan Pulse, Solar Ribbon & Void Starlight trails",
			"Holographic Victory Wave & Hover Spin emotes",
		},
	},
	CREATURE_SKINS = {
		Key = "CREATURE_SKINS",
		Name = "Holo-Prism Creature Skins",
		SuggestedRobuxPrice = 199,
		GamePassId = 0, -- TODO_CREATOR_HUB: Replace with real Game Pass ID after publishing
		Category = "Cosmetic",
		Description = "Dress your deployed creatures in purely cosmetic holographic cyber-prism finishes.",
		Perks = {
			"Crystal Frost, Neon Wireframe & Starlight Gold finishes",
			"Toggle anytime in the Creature Codex",
		},
	},
	NAMETAGS = {
		Key = "NAMETAGS",
		Name = "Designer Nametags",
		SuggestedRobuxPrice = 79,
		GamePassId = 0, -- TODO_CREATOR_HUB: Replace with real Game Pass ID after publishing
		Category = "Social",
		Description = "Customize your overhead title plate with stylized animated gradient badges.",
		Perks = {
			"Rift Runner, Vault Legend & Star Keeper badges",
		},
	},
}

local GAME_PASS_ORDER: { string } = {
	"VIP",
	"THEME_PACK",
	"CREATURE_SKINS",
	"EMOTES_TRAILS",
	"NAMETAGS",
}

-- Direct, deterministic Developer Products ONLY (NO random rewards!)
local DEV_PRODUCTS: { [string]: DevProductDef } = {
	SERVER_PARTY_SURGE = {
		Key = "SERVER_PARTY_SURGE",
		Name = "Host Server Golden Surge",
		SuggestedRobuxPrice = 99,
		ProductId = 0, -- TODO_CREATOR_HUB: Replace with real Developer Product ID
		Category = "SocialEvent",
		Description = "Launches a shared Golden Surge event for EVERYONE on the server with your name on the banner!",
		RewardType = "TriggerEvent",
		RewardValue = "GoldenSurge",
	},
	SERVER_BOSS_SUMMON = {
		Key = "SERVER_BOSS_SUMMON",
		Name = "Summon Co-op Void Titan",
		SuggestedRobuxPrice = 149,
		ProductId = 0, -- TODO_CREATOR_HUB: Replace with real Developer Product ID
		Category = "SocialEvent",
		Description = "Calls a cooperative server-wide Boss Fight for all players to battle together!",
		RewardType = "TriggerEvent",
		RewardValue = "VoidBossRaid",
	},
	SHIELD_SKIN_AURORA = {
		Key = "SHIELD_SKIN_AURORA",
		Name = "Aurora Prism Shield Skin",
		SuggestedRobuxPrice = 69,
		ProductId = 0, -- TODO_CREATOR_HUB: Replace with real Developer Product ID
		Category = "Cosmetic",
		Description = "Permanently unlocks the shimmering iridescent Aurora color finish for your dome shield.",
		RewardType = "UnlockShieldSkin",
		RewardValue = "aurora_prism",
	},
	SHARD_PACK_SMALL = {
		Key = "SHARD_PACK_SMALL",
		Name = "60 Cosmetic Shards",
		SuggestedRobuxPrice = 49,
		ProductId = 0, -- TODO_CREATOR_HUB: Replace with real Developer Product ID
		Category = "Cosmetic",
		Description = "Guaranteed 60 Starlight Shards for direct purchase of base themes, decorations & deterministic fusion.",
		RewardType = "GrantShards",
		RewardValue = 60,
	},
	CREATOR_TIP_JAR = {
		Key = "CREATOR_TIP_JAR",
		Name = "Support the Creator (Tip)",
		SuggestedRobuxPrice = 25,
		ProductId = 0, -- TODO_CREATOR_HUB: Replace with real Developer Product ID
		Category = "Tip",
		Description = "Voluntary appreciation tip. Grants NO in-game item or gameplay bonus — thank you for playing!",
		RewardType = "TipOnly",
		RewardValue = 0,
	},
}

local DEV_PRODUCT_ORDER: { string } = {
	"SERVER_PARTY_SURGE",
	"SERVER_BOSS_SUMMON",
	"SHIELD_SKIN_AURORA",
	"SHARD_PACK_SMALL",
	"CREATOR_TIP_JAR",
}

local Monetization = {
	GamePasses = GAME_PASSES,
	GamePassOrder = GAME_PASS_ORDER,
	DevProducts = DEV_PRODUCTS,
	DevProductOrder = DEV_PRODUCT_ORDER,
	HAS_PAID_RANDOM_ITEMS = false, -- Verified policy flag: v1.0 has ZERO paid random items
}

function Monetization.IsConfiguredPass(key: string): boolean
	local def = GAME_PASSES[key]
	return def ~= nil and type(def.GamePassId) == "number" and def.GamePassId > 0
end

function Monetization.IsConfiguredProduct(key: string): boolean
	local def = DEV_PRODUCTS[key]
	return def ~= nil and type(def.ProductId) == "number" and def.ProductId > 0
end

function Monetization.FindProductById(productId: number): DevProductDef?
	if type(productId) ~= "number" or productId <= 0 then
		return nil
	end
	for _, def in pairs(DEV_PRODUCTS) do
		if def.ProductId == productId then
			return def
		end
	end
	return nil
end

function Monetization.FindPassById(gamePassId: number): GamePassDef?
	if type(gamePassId) ~= "number" or gamePassId <= 0 then
		return nil
	end
	for _, def in pairs(GAME_PASSES) do
		if def.GamePassId == gamePassId then
			return def
		end
	end
	return nil
end

return table.freeze(Monetization)
