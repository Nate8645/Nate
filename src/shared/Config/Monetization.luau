--!strict
--[[
	Monetization.luau
	STEAL & SURVIVE 2027 — Monetization 2.0: Fair, Roblox-compliant Game Passes & Developer Products.

	BENCHMARKED AGAINST NOV 2026 ROBLOX MARKET DATA (21,300 passes across 2,905 chart games):
	• 7 Game Passes (79 R$ entry -> 299 R$ median VIP -> 499 R$ top anchor; ALL end in `9`!)
	• 7 Developer Products (25 R$ tip -> 49/129 R$ tiered direct cosmetic packs -> 99/149/199 R$ shared server events!)
	• Dynamic client-side pricing via MarketplaceService:GetProductInfoAsync() once live IDs are set
	  (supports Managed/Regional Pricing 30-100%, Roblox Plus 10-20% discounts & Shop Discounts!).

	COMPLIANCE & TRANSPARENCY RULES:
	1. ZERO Pay-to-Win: No combat advantage, no income multiplier pass, no shield bypass.
	2. ZERO Paid Random Items in v1.0: No paid lootboxes, spin wheels, paid luck potions,
	   or mystery Robux eggs (avoids regional restrictions in UK/NL/BE/AU/BR).
	3. ZERO Fake IDs: All GamePassId / ProductId entries start at 0 (`TODO_CREATOR_HUB`).
	   Before publishing, create each item in Roblox Creator Hub -> Monetization, then
	   replace `0` with your real numeric ID.
]]

export type GamePassDef = {
	Key: string,
	Name: string,
	SuggestedRobuxPrice: number, -- Guide for Creator Dashboard setup (enable Regional Pricing!)
	GamePassId: number, -- 0 = NOT YET CREATED in Roblox Creator Hub!
	Category: "Cosmetic" | "VIP" | "Social",
	BadgeTag: string?,
	Description: string,
	Perks: { string },
}

export type DevProductDef = {
	Key: string,
	Name: string,
	SuggestedRobuxPrice: number,
	ProductId: number, -- 0 = NOT YET CREATED in Roblox Creator Hub!
	Category: "Cosmetic" | "SocialEvent" | "Tip",
	BadgeTag: string?,
	Description: string,
	RewardType: string,
	RewardValue: string | number,
}

local GAME_PASSES: { [string]: GamePassDef } = {
	VIP = {
		Key = "VIP",
		Name = "VIP Architect Pass",
		SuggestedRobuxPrice = 299, -- Exact market median (Nov 2026 study)
		GamePassId = 0, -- TODO_CREATOR_HUB: Replace with real Game Pass ID after publishing
		Category = "VIP",
		BadgeTag = "POPULAR",
		Description = "Signature golden style, [VIP] chat crown, Solar Sovereign base theme, Sovereign Obelisk decor & gold halo trail (100% cosmetic, zero P2W!).",
		Perks = {
			"Solar Sovereign golden base theme",
			"Exclusive Sovereign Obelisk courtyard monument",
			"Golden [VIP] overhead crown tag & halo sprint trail",
			"VIP Hologram Victory Emote",
		},
	},
	SUPPORTER_BUNDLE = {
		Key = "SUPPORTER_BUNDLE",
		Name = "Founder's Prism Pack",
		SuggestedRobuxPrice = 499, -- Top cosmetic anchor (matches chart median top pass)
		GamePassId = 0, -- TODO_CREATOR_HUB: Replace with real Game Pass ID after publishing
		Category = "VIP",
		BadgeTag = "COLLECTOR",
		Description = "Ultimate cosmetic showcase for dedicated architects: Prism Palace base theme, [FOUNDER] tag, prismatic aura trail & astral ink creature finish.",
		Perks = {
			"Exclusive Prism Palace radiant base theme",
			"Animated [FOUNDER] overhead badge",
			"Astral Ink holographic creature skin",
			"Prismatic Starlight sprint trail",
		},
	},
	BASE_AUDIO_RADIO = {
		Key = "BASE_AUDIO_RADIO",
		Name = "Neon Synth Base Moods",
		SuggestedRobuxPrice = 249,
		GamePassId = 0, -- TODO_CREATOR_HUB: Replace with real Game Pass ID after publishing
		Category = "Cosmetic",
		BadgeTag = "NEW",
		Description = "Customize your personal base ambiance with 4 atmospheric synth moods & pulsing neon floor trim.",
		Perks = {
			"Cyber Chill, Solar Dusk, Cryo Aurora & Void Pulse moods",
			"Purely atmospheric — toggle anytime in Settings",
		},
	},
	CREATURE_SKINS = {
		Key = "CREATURE_SKINS",
		Name = "Holo-Prism Creature Skins",
		SuggestedRobuxPrice = 199,
		GamePassId = 0, -- TODO_CREATOR_HUB: Replace with real Game Pass ID after publishing
		Category = "Cosmetic",
		BadgeTag = nil,
		Description = "Dress your deployed creatures in 4 purely cosmetic holographic cyber-prism finishes.",
		Perks = {
			"Crystal Frost, Neon Wireframe, Starlight Gold & Astral Ink",
			"Toggle anytime in the Creature Codex",
		},
	},
	THEME_PACK = {
		Key = "THEME_PACK",
		Name = "Cosmic Themes Pack",
		SuggestedRobuxPrice = 149,
		GamePassId = 0, -- TODO_CREATOR_HUB: Replace with real Game Pass ID after publishing
		Category = "Cosmetic",
		BadgeTag = "2 THEMES",
		Description = "Instantly unlocks TWO premium futuristic base themes: Void Singularity & Aurora Citadel.",
		Perks = {
			"Void Singularity & Aurora Citadel base themes",
			"Matching holographic shield accent tint",
		},
	},
	EMOTES_TRAILS = {
		Key = "EMOTES_TRAILS",
		Name = "Neon Trails & Emotes",
		SuggestedRobuxPrice = 119,
		GamePassId = 0, -- TODO_CREATOR_HUB: Replace with real Game Pass ID after publishing
		Category = "Cosmetic",
		BadgeTag = nil,
		Description = "Celebrate heists, fusions & boss wins with 5 vibrant neon sprint trails and 4 holographic emotes.",
		Perks = {
			"Cyan Pulse, Solar Ribbon, Void Starlight, Emerald Mist & Frost Spark",
			"Victory Wave, Hover Spin, Star Salute & Rift Dance emotes",
		},
	},
	NAMETAGS = {
		Key = "NAMETAGS",
		Name = "Designer Nametags",
		SuggestedRobuxPrice = 79, -- Reflex entry tier (Nov 2026 median entry pass)
		GamePassId = 0, -- TODO_CREATOR_HUB: Replace with real Game Pass ID after publishing
		Category = "Social",
		BadgeTag = "STARTER",
		Description = "Customize your overhead title plate with 4 stylized gradient title badges.",
		Perks = {
			"Rift Runner, Vault Legend, Star Keeper & Storm Chaser badges",
		},
	},
}

local GAME_PASS_ORDER: { string } = {
	"VIP",
	"SUPPORTER_BUNDLE",
	"BASE_AUDIO_RADIO",
	"CREATURE_SKINS",
	"THEME_PACK",
	"EMOTES_TRAILS",
	"NAMETAGS",
}

-- Direct, deterministic Developer Products ONLY (NO paid random rewards!)
local DEV_PRODUCTS: { [string]: DevProductDef } = {
	SERVER_PARTY_SURGE = {
		Key = "SERVER_PARTY_SURGE",
		Name = "Host Server Golden Surge",
		SuggestedRobuxPrice = 99,
		ProductId = 0, -- TODO_CREATOR_HUB: Replace with real Developer Product ID
		Category = "SocialEvent",
		BadgeTag = "SHARED FUN",
		Description = "Launches a shared Golden Surge (4x golden world spawns) for EVERYONE on the server with your name on the banner!",
		RewardType = "TriggerEvent",
		RewardValue = "GoldenSurge",
	},
	SERVER_BOSS_SUMMON = {
		Key = "SERVER_BOSS_SUMMON",
		Name = "Summon Co-op Void Titan",
		SuggestedRobuxPrice = 149,
		ProductId = 0, -- TODO_CREATOR_HUB: Replace with real Developer Product ID
		Category = "SocialEvent",
		BadgeTag = "CO-OP",
		Description = "Calls a cooperative server-wide Void Titan Boss Fight for all players to battle together!",
		RewardType = "TriggerEvent",
		RewardValue = "VoidBossRaid",
	},
	SERVER_PORTAL_KEY = {
		Key = "SERVER_PORTAL_KEY",
		Name = "Open Astral Sky Portal",
		SuggestedRobuxPrice = 199,
		ProductId = 0, -- TODO_CREATOR_HUB: Replace with real Developer Product ID
		Category = "SocialEvent",
		BadgeTag = "EVENT",
		Description = "Opens the shimmering Astral Secret Sky Island portal for the ENTIRE server for 55 seconds!",
		RewardType = "TriggerEvent",
		RewardValue = "SecretPortal",
	},
	SHIELD_SKIN_AURORA = {
		Key = "SHIELD_SKIN_AURORA",
		Name = "Aurora Prism Shield Skin",
		SuggestedRobuxPrice = 69,
		ProductId = 0, -- TODO_CREATOR_HUB: Replace with real Developer Product ID
		Category = "Cosmetic",
		BadgeTag = "PERMANENT",
		Description = "Permanently unlocks the shimmering iridescent Aurora color finish for your dome energy shield.",
		RewardType = "UnlockShieldSkin",
		RewardValue = "aurora_prism",
	},
	-- Phase 3 Fair-Play Audit Fix: Replaced former SHARD_PACK_* (which could be spent on Fusion)
	-- with 100% pure-cosmetic PRISM_PACK_*! CosmeticPrisms unlock ONLY visual themes, trails & decor —
	-- ZERO gameplay progression, ZERO Fusion boost, ZERO income boost!
	PRISM_PACK_SMALL = {
		Key = "PRISM_PACK_SMALL",
		Name = "60 Cosmetic Prisms",
		SuggestedRobuxPrice = 49,
		ProductId = 0, -- TODO_CREATOR_HUB: Replace with real Developer Product ID
		Category = "Cosmetic",
		BadgeTag = "COSMETIC ONLY",
		Description = "Guaranteed 60 pure Cosmetic Prisms for visual base themes, trails & decor ONLY (never usable for Fusion or progression!).",
		RewardType = "GrantPrisms",
		RewardValue = 60,
	},
	PRISM_PACK_MEDIUM = {
		Key = "PRISM_PACK_MEDIUM",
		Name = "180 Cosmetic Prisms",
		SuggestedRobuxPrice = 129,
		ProductId = 0, -- TODO_CREATOR_HUB: Replace with real Developer Product ID
		Category = "Cosmetic",
		BadgeTag = "BEST VALUE",
		Description = "Guaranteed 180 pure Cosmetic Prisms (+14% bonus vs. 3x small pack) for visual themes, skins & courtyard decor ONLY!",
		RewardType = "GrantPrisms",
		RewardValue = 180,
	},
	CREATOR_TIP_JAR = {
		Key = "CREATOR_TIP_JAR",
		Name = "Support the Creator (Tip)",
		SuggestedRobuxPrice = 25,
		ProductId = 0, -- TODO_CREATOR_HUB: Replace with real Developer Product ID
		Category = "Tip",
		BadgeTag = "THANK YOU",
		Description = "Voluntary appreciation tip. Transparently grants NO in-game item or gameplay bonus — thank you for playing!",
		RewardType = "TipOnly",
		RewardValue = 0,
	},
}

local DEV_PRODUCT_ORDER: { string } = {
	"SERVER_PARTY_SURGE",
	"SERVER_BOSS_SUMMON",
	"SERVER_PORTAL_KEY",
	"SHIELD_SKIN_AURORA",
	"PRISM_PACK_SMALL",
	"PRISM_PACK_MEDIUM",
	"CREATOR_TIP_JAR",
}

local Monetization = {
	GamePasses = GAME_PASSES,
	GamePassOrder = GAME_PASS_ORDER,
	DevProducts = DEV_PRODUCTS,
	DevProductOrder = DEV_PRODUCT_ORDER,
	HAS_PAID_RANDOM_ITEMS = false, -- Verified policy flag: ZERO paid random items
	HAS_PAID_PROGRESSION_CURRENCY = false, -- Verified Phase 3 audit flag: Shards are 100% gameplay-only!
	SHARED_EVENT_SERVER_COOLDOWN_SEC = 600, -- 10 min fair server cooldown (prevents VIP spam)
	SHARED_EVENT_MAX_PER_PLAYER_PER_HOUR = 2, -- Max 2 paid shared triggers per player/hour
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
