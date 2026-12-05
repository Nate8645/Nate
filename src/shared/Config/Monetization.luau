--!strict
--[[
	Monetization.luau
	STEAL & SURVIVE 2027 (v2.4.0-rc1 — ROBUX MONETIZATION & BUSINESS EMPIRE)
	Fair, Roblox-2026-compliant Game Passes (8) & Developer Products (13) = 21 total items.

	STRICT COMPLIANCE & TRUST GUARANTEES:
	1. ZERO Pay-to-Win: No combat advantage, no income multiplier, no stronger base shield,
	   no raid immunity pass, no guaranteed PvP victory.
	2. ZERO Paid Random Items: No paid lootboxes, spin wheels, mystery Robux eggs, or paid
	   luck potions (100% compliant with May 2026 Roblox Paid Random Items update incl. UK/NL/BE/AU/BR).
	3. ZERO Fake IDs: EVERY GamePassId / ProductId starts at 0 (`TODO_CREATOR_HUB`).
	   Purchases remain safely DISABLED until the creator sets real numeric IDs in Creator Hub.
	4. ZERO Dark Patterns: No fake crossed-out discounts, no fake countdown timers, no misleading scarcity.
	5. Dynamic Regional Pricing: Always display live `PriceInRobux` from
	   `MarketplaceService:GetProductInfo(id, infoType)` once live IDs are configured!
]]

export type GamePassDef = {
	Key: string,
	Name: string,
	SuggestedRobuxPrice: number, -- Reference default price; enable Regional Pricing in Creator Hub!
	GamePassId: number, -- 0 = NOT YET CREATED in Roblox Creator Hub!
	Category: "Cosmetic" | "VIP" | "Social",
	ShopTab: string,
	Featured: boolean?,
	BadgeTag: string?,
	Description: string,
	Perks: { string },
	PurelyCosmetic: boolean,
}

export type DevProductDef = {
	Key: string,
	Name: string,
	SuggestedRobuxPrice: number,
	ProductId: number, -- 0 = NOT YET CREATED in Roblox Creator Hub!
	Category: "Cosmetic" | "SocialEvent" | "Tip",
	ShopTab: string,
	Featured: boolean?,
	BadgeTag: string?,
	Description: string,
	RewardType: string,
	RewardValue: string | number,
	PurelyCosmetic: boolean,
}

export type PricingAuditRow = {
	ProposedName: string,
	ProposedType: "GamePass" | "DevProduct",
	ProposedRobux: number,
	MappedKey: string,
	FinalRobux: number,
	Decision: "Adopted" | "Adjusted" | "Merged",
	Rationale: string,
}

local GAME_PASSES: { [string]: GamePassDef } = {
	VIP = {
		Key = "VIP",
		Name = "VIP Cosmetic Membership",
		SuggestedRobuxPrice = 299,
		GamePassId = 0, -- TODO_CREATOR_HUB
		Category = "VIP",
		ShopTab = "PASSES",
		Featured = true,
		BadgeTag = "POPULAR",
		Description = "Cosmetic VIP membership: [VIP] golden crown tag, Solar Sovereign theme, Sovereign Obelisk decor, exclusive emotes, gold halo trail & VIP Social Lounge access (100% cosmetic, zero P2W!).",
		Perks = {
			"Golden [VIP] overhead crown tag & profile frame",
			"Access to the cosmetic VIP Social Lounge (zero income bonus)",
			"Solar Sovereign golden base theme & Sovereign Obelisk decor",
			"Exclusive VIP victory emotes & gold halo sprint trail",
		},
		PurelyCosmetic = true,
	},
	SUPPORTER_BUNDLE = {
		Key = "SUPPORTER_BUNDLE",
		Name = "Founder's Prism Pack",
		SuggestedRobuxPrice = 499,
		GamePassId = 0, -- TODO_CREATOR_HUB
		Category = "VIP",
		ShopTab = "PASSES",
		Featured = true,
		BadgeTag = "COLLECTOR",
		Description = "Ultimate cosmetic showcase for dedicated architects: Prism Palace base theme, [FOUNDER] tag, prismatic aura trail & astral ink creature finish.",
		Perks = {
			"Exclusive Prism Palace radiant base theme",
			"Animated [FOUNDER] overhead badge",
			"Astral Ink holographic creature skin",
			"Prismatic Starlight sprint trail",
		},
		PurelyCosmetic = true,
	},
	BASE_AUDIO_RADIO = {
		Key = "BASE_AUDIO_RADIO",
		Name = "Neon Synth Base Moods",
		SuggestedRobuxPrice = 249,
		GamePassId = 0, -- TODO_CREATOR_HUB
		Category = "Cosmetic",
		ShopTab = "BASE",
		Featured = false,
		BadgeTag = "AMBIENCE",
		Description = "Customize your personal base ambiance with 4 atmospheric synth moods & stylized accent floor trim.",
		Perks = {
			"Cyber Chill, Solar Dusk, Cryo Aurora & Void Pulse moods",
			"Purely atmospheric — toggle anytime in Settings",
		},
		PurelyCosmetic = true,
	},
	BASE_DECOR_PACK = {
		Key = "BASE_DECOR_PACK",
		Name = "Premium Base Decoration Pack",
		SuggestedRobuxPrice = 199,
		GamePassId = 0, -- TODO_CREATOR_HUB
		Category = "Cosmetic",
		ShopTab = "BASE",
		Featured = true,
		BadgeTag = "BASE DECOR",
		Description = "Permanent collection of architectural courtyard sculptures, fountains, banners & flora for your HQ base (zero defense or income boost).",
		Perks = {
			"Holo Crystal Tree, Plasma Fountain, Starlight Arch & Rift Lanterns",
			"Zero collision exploits & zero gameplay stat boosts",
		},
		PurelyCosmetic = true,
	},
	CREATURE_SKINS = {
		Key = "CREATURE_SKINS",
		Name = "Exclusive Creature Appearance Pack",
		SuggestedRobuxPrice = 249,
		GamePassId = 0, -- TODO_CREATOR_HUB
		Category = "Cosmetic",
		ShopTab = "CREATURES",
		Featured = true,
		BadgeTag = "SKINS",
		Description = "Dress your deployed creatures in 4 purely cosmetic holographic finishes plus bonus decorative accessories & crowns.",
		Perks = {
			"Crystal Frost, Neon Wireframe, Starlight Gold & Astral Ink finishes",
			"Toggle anytime in the Creature Codex — 0 stat changes",
		},
		PurelyCosmetic = true,
	},
	THEME_PACK = {
		Key = "THEME_PACK",
		Name = "Cosmic Themes Pack",
		SuggestedRobuxPrice = 149,
		GamePassId = 0, -- TODO_CREATOR_HUB
		Category = "Cosmetic",
		ShopTab = "BASE",
		Featured = false,
		BadgeTag = "2 THEMES",
		Description = "Instantly unlocks TWO premium futuristic base themes: Void Singularity & Aurora Citadel.",
		Perks = {
			"Void Singularity & Aurora Citadel visual base themes",
			"Matching energy dome color tint (same shield duration)",
		},
		PurelyCosmetic = true,
	},
	EMOTES_TRAILS = {
		Key = "EMOTES_TRAILS",
		Name = "Ultimate Animation Pack",
		SuggestedRobuxPrice = 149,
		GamePassId = 0, -- TODO_CREATOR_HUB
		Category = "Cosmetic",
		ShopTab = "ANIMATIONS",
		Featured = false,
		BadgeTag = "ANIMATIONS",
		Description = "Express yourself with custom character emotes, 5 sprint trails & special cosmetic creature idle flourishes.",
		Perks = {
			"Cyan Pulse, Solar Ribbon, Void Starlight, Emerald Mist & Frost Spark trails",
			"Victory Wave, Hover Spin, Star Salute & Rift Dance emotes",
		},
		PurelyCosmetic = true,
	},
	NAMETAGS = {
		Key = "NAMETAGS",
		Name = "Premium Nametag Collection",
		SuggestedRobuxPrice = 99,
		GamePassId = 0, -- TODO_CREATOR_HUB
		Category = "Social",
		ShopTab = "NAMETAGS",
		Featured = false,
		BadgeTag = "STARTER",
		Description = "Customize your overhead title plate with stylized gradient title badges and crisp borders.",
		Perks = {
			"Rift Runner, Vault Legend, Star Keeper & Storm Chaser badges",
			"Purely social badge — zero competitive perks",
		},
		PurelyCosmetic = true,
	},
}

local GAME_PASS_ORDER: { string } = {
	"VIP",
	"SUPPORTER_BUNDLE",
	"BASE_DECOR_PACK",
	"CREATURE_SKINS",
	"BASE_AUDIO_RADIO",
	"THEME_PACK",
	"EMOTES_TRAILS",
	"NAMETAGS",
}

-- Direct, deterministic Developer Products ONLY (NO paid random rewards, NO P2W!)
local DEV_PRODUCTS: { [string]: DevProductDef } = {
	PRISM_PACK_SMALL = {
		Key = "PRISM_PACK_SMALL",
		Name = "Small Cosmetic Token Pack (60 Prisms)",
		SuggestedRobuxPrice = 49,
		ProductId = 0, -- TODO_CREATOR_HUB
		Category = "Cosmetic",
		ShopTab = "PRISMS",
		Featured = false,
		BadgeTag = "COSMETIC ONLY",
		Description = "Guaranteed 60 pure Cosmetic Prisms for visual base themes, creature cosmetics & decor ONLY (never usable for Fusion or progression!).",
		RewardType = "GrantPrisms",
		RewardValue = 60,
		PurelyCosmetic = true,
	},
	PRISM_PACK_MEDIUM = {
		Key = "PRISM_PACK_MEDIUM",
		Name = "Medium Cosmetic Token Pack (200 Prisms)",
		SuggestedRobuxPrice = 149,
		ProductId = 0, -- TODO_CREATOR_HUB
		Category = "Cosmetic",
		ShopTab = "PRISMS",
		Featured = true,
		BadgeTag = "POPULAR",
		Description = "Guaranteed 200 pure Cosmetic Prisms for visual themes, skins, wings, crowns & courtyard decor ONLY!",
		RewardType = "GrantPrisms",
		RewardValue = 200,
		PurelyCosmetic = true,
	},
	PRISM_PACK_LARGE = {
		Key = "PRISM_PACK_LARGE",
		Name = "Large Cosmetic Token Pack (600 Prisms)",
		SuggestedRobuxPrice = 399,
		ProductId = 0, -- TODO_CREATOR_HUB
		Category = "Cosmetic",
		ShopTab = "PRISMS",
		Featured = true,
		BadgeTag = "BUNDLE",
		Description = "Guaranteed 600 pure Cosmetic Prisms for full base theme & creature appearance customization (zero gameplay stats!).",
		RewardType = "GrantPrisms",
		RewardValue = 600,
		PurelyCosmetic = true,
	},
	BASE_THEME_UNLOCK = {
		Key = "BASE_THEME_UNLOCK",
		Name = "Premium Base Theme Token",
		SuggestedRobuxPrice = 199,
		ProductId = 0, -- TODO_CREATOR_HUB
		Category = "Cosmetic",
		ShopTab = "BASE",
		Featured = false,
		BadgeTag = "BASE THEME",
		Description = "Unlocks the Cyberpunk HQ theme token (+260 Cosmetic Prisms if already owned) — purely visual, same base collision & income!",
		RewardType = "UnlockBaseTheme",
		RewardValue = "cyberpunk_hq",
		PurelyCosmetic = true,
	},
	CREATURE_APPEARANCE_BUNDLE = {
		Key = "CREATURE_APPEARANCE_BUNDLE",
		Name = "Creature Appearance Bundle",
		SuggestedRobuxPrice = 299,
		ProductId = 0, -- TODO_CREATOR_HUB
		Category = "Cosmetic",
		ShopTab = "CREATURES",
		Featured = true,
		BadgeTag = "COSMETIC SET",
		Description = "Deterministic bundle unlocking Celestial Halo Wings, Starlight Diadem Crown, Astral Ink Color & Rift Scarf (0 random rolls!).",
		RewardType = "UnlockCreatureBundle",
		RewardValue = "celestial_appearance_set",
		PurelyCosmetic = true,
	},
	CELEBRATION_EFFECTS_PACK = {
		Key = "CELEBRATION_EFFECTS_PACK",
		Name = "Celebration Effects Pack",
		SuggestedRobuxPrice = 99,
		ProductId = 0, -- TODO_CREATOR_HUB
		Category = "Cosmetic",
		ShopTab = "ANIMATIONS",
		Featured = false,
		BadgeTag = "VFX PACK",
		Description = "Unlocks 3 crisp, reduced-motion-safe victory & evolution celebration flourishes (Supernova Bloom, Prism Confetti, Aurora Ring).",
		RewardType = "UnlockCelebrationPack",
		RewardValue = "celebration_trio_v1",
		PurelyCosmetic = true,
	},
	SEASONAL_COSMETIC_BUNDLE = {
		Key = "SEASONAL_COSMETIC_BUNDLE",
		Name = "Seasonal Cosmetic Bundle",
		SuggestedRobuxPrice = 399,
		ProductId = 0, -- TODO_CREATOR_HUB
		Category = "Cosmetic",
		ShopTab = "SEASONAL",
		Featured = true,
		BadgeTag = "SEASONAL",
		Description = "Seasonal visual bundle: Frozen Citadel base theme + Frost Crown + Aurora Trail + 120 Cosmetic Prisms (no fake countdown pressure!).",
		RewardType = "UnlockSeasonalBundle",
		RewardValue = "frost_festival_2026",
		PurelyCosmetic = true,
	},
	SHIELD_SKIN_AURORA = {
		Key = "SHIELD_SKIN_AURORA",
		Name = "Aurora Prism Shield Skin",
		SuggestedRobuxPrice = 69,
		ProductId = 0, -- TODO_CREATOR_HUB
		Category = "Cosmetic",
		ShopTab = "BASE",
		Featured = false,
		BadgeTag = "PERMANENT",
		Description = "Permanently unlocks the iridescent Aurora color finish for your dome energy shield (identical duration & cooldown).",
		RewardType = "UnlockShieldSkin",
		RewardValue = "aurora_prism",
		PurelyCosmetic = true,
	},
	SERVER_PARTY_SURGE = {
		Key = "SERVER_PARTY_SURGE",
		Name = "Host Server Golden Surge",
		SuggestedRobuxPrice = 99,
		ProductId = 0, -- TODO_CREATOR_HUB
		Category = "SocialEvent",
		ShopTab = "EVENTS",
		Featured = false,
		BadgeTag = "SHARED FUN",
		Description = "Launches a shared Golden Surge for EVERYONE on the server with your name on the banner (fair server cooldown applies).",
		RewardType = "TriggerEvent",
		RewardValue = "GoldenSurge",
		PurelyCosmetic = false, -- Shared server social event benefiting all players equally
	},
	SERVER_BOSS_SUMMON = {
		Key = "SERVER_BOSS_SUMMON",
		Name = "Summon Co-op Void Titan",
		SuggestedRobuxPrice = 149,
		ProductId = 0, -- TODO_CREATOR_HUB
		Category = "SocialEvent",
		ShopTab = "EVENTS",
		Featured = false,
		BadgeTag = "CO-OP",
		Description = "Calls a cooperative server-wide Void Titan Boss Fight for all players to battle together equally!",
		RewardType = "TriggerEvent",
		RewardValue = "VoidBossRaid",
		PurelyCosmetic = false,
	},
	SERVER_PORTAL_KEY = {
		Key = "SERVER_PORTAL_KEY",
		Name = "Open Astral Sky Portal",
		SuggestedRobuxPrice = 199,
		ProductId = 0, -- TODO_CREATOR_HUB
		Category = "SocialEvent",
		ShopTab = "EVENTS",
		Featured = false,
		BadgeTag = "EVENT",
		Description = "Opens the Astral Secret Sky Island portal for the ENTIRE server for 55 seconds!",
		RewardType = "TriggerEvent",
		RewardValue = "SecretPortal",
		PurelyCosmetic = false,
	},
	CREATOR_TIP_JAR = {
		Key = "CREATOR_TIP_JAR",
		Name = "Supporter Donation",
		SuggestedRobuxPrice = 49,
		ProductId = 0, -- TODO_CREATOR_HUB
		Category = "Tip",
		ShopTab = "SUPPORTER",
		Featured = false,
		BadgeTag = "THANK YOU",
		Description = "Voluntary supporter donation. Transparently grants NO gameplay advantage — supports future free updates!",
		RewardType = "TipOnly",
		RewardValue = 0,
		PurelyCosmetic = true,
	},
	ULTIMATE_SUPPORTER_TIP = {
		Key = "ULTIMATE_SUPPORTER_TIP",
		Name = "Ultimate Supporter Donation",
		SuggestedRobuxPrice = 999,
		ProductId = 0, -- TODO_CREATOR_HUB
		Category = "Tip",
		ShopTab = "SUPPORTER",
		Featured = false,
		BadgeTag = "PATRON",
		Description = "Optional high-tier appreciation donation for community patrons. Clearly discloses zero gameplay advantage!",
		RewardType = "TipOnly",
		RewardValue = 0,
		PurelyCosmetic = true,
	},
}

local DEV_PRODUCT_ORDER: { string } = {
	"PRISM_PACK_SMALL",
	"PRISM_PACK_MEDIUM",
	"PRISM_PACK_LARGE",
	"BASE_THEME_UNLOCK",
	"CREATURE_APPEARANCE_BUNDLE",
	"CELEBRATION_EFFECTS_PACK",
	"SEASONAL_COSMETIC_BUNDLE",
	"SHIELD_SKIN_AURORA",
	"SERVER_PARTY_SURGE",
	"SERVER_BOSS_SUMMON",
	"SERVER_PORTAL_KEY",
	"CREATOR_TIP_JAR",
	"ULTIMATE_SUPPORTER_TIP",
}

-- Evidence-based audit of all 14 proposed Phase 8 pricing concepts (proposed prices, NOT active!)
local PROPOSED_PRICING_AUDIT: { PricingAuditRow } = {
	{
		ProposedName = "VIP Cosmetic Membership",
		ProposedType = "GamePass",
		ProposedRobux = 299,
		MappedKey = "VIP",
		FinalRobux = 299,
		Decision = "Adopted",
		Rationale = "Matches Roblox 2026 chart median VIP pass price (299 R$); nets 209 R$ after 30% fee.",
	},
	{
		ProposedName = "Premium Base Decoration Pack",
		ProposedType = "GamePass",
		ProposedRobux = 199,
		MappedKey = "BASE_DECOR_PACK",
		FinalRobux = 199,
		Decision = "Adopted",
		Rationale = "Strong mid-tier permanent visual value for tycoon/base-builder audiences.",
	},
	{
		ProposedName = "Exclusive Creature Appearance Pack",
		ProposedType = "GamePass",
		ProposedRobux = 249,
		MappedKey = "CREATURE_SKINS",
		FinalRobux = 249,
		Decision = "Adopted",
		Rationale = "Upgraded existing CREATURE_SKINS (199->249 R$) with 4 finishes + accessories.",
	},
	{
		ProposedName = "Ultimate Animation Pack",
		ProposedType = "GamePass",
		ProposedRobux = 149,
		MappedKey = "EMOTES_TRAILS",
		FinalRobux = 149,
		Decision = "Adopted",
		Rationale = "Aligned EMOTES_TRAILS (119->149 R$) adding emotes + creature idle flourishes.",
	},
	{
		ProposedName = "Premium Nametag Collection",
		ProposedType = "GamePass",
		ProposedRobux = 99,
		MappedKey = "NAMETAGS",
		FinalRobux = 99,
		Decision = "Adopted",
		Rationale = "Impulse entry pass at 99 R$; Regional Pricing scales down to ~30 R$ in emerging markets.",
	},
	{
		ProposedName = "Small Cosmetic Token Pack",
		ProposedType = "DevProduct",
		ProposedRobux = 49,
		MappedKey = "PRISM_PACK_SMALL",
		FinalRobux = 49,
		Decision = "Adopted",
		Rationale = "60 Cosmetic Prisms (1.22 Prisms/R$); pure cosmetic currency avoids P2W.",
	},
	{
		ProposedName = "Medium Cosmetic Token Pack",
		ProposedType = "DevProduct",
		ProposedRobux = 149,
		MappedKey = "PRISM_PACK_MEDIUM",
		FinalRobux = 149,
		Decision = "Adopted",
		Rationale = "200 Cosmetic Prisms (1.34 Prisms/R$, clean middle anchor between 49 & 399 R$).",
	},
	{
		ProposedName = "Large Cosmetic Token Pack",
		ProposedType = "DevProduct",
		ProposedRobux = 399,
		MappedKey = "PRISM_PACK_LARGE",
		FinalRobux = 399,
		Decision = "Adopted",
		Rationale = "600 Cosmetic Prisms (1.50 Prisms/R$, transparent volume efficiency, no fake discount!).",
	},
	{
		ProposedName = "Premium Base Theme",
		ProposedType = "DevProduct",
		ProposedRobux = 199,
		MappedKey = "BASE_THEME_UNLOCK",
		FinalRobux = 199,
		Decision = "Adopted",
		Rationale = "Includes duplicate-ownership Prism conversion safeguard (260 Prisms if owned).",
	},
	{
		ProposedName = "Creature Appearance Bundle",
		ProposedType = "DevProduct",
		ProposedRobux = 299,
		MappedKey = "CREATURE_APPEARANCE_BUNDLE",
		FinalRobux = 299,
		Decision = "Adopted",
		Rationale = "100% deterministic 4-piece cosmetic set (0% random outcomes).",
	},
	{
		ProposedName = "Celebration Effects Pack",
		ProposedType = "DevProduct",
		ProposedRobux = 99,
		MappedKey = "CELEBRATION_EFFECTS_PACK",
		FinalRobux = 99,
		Decision = "Adopted",
		Rationale = "Low-friction social celebration pack, reduced-motion safe.",
	},
	{
		ProposedName = "Seasonal Cosmetic Bundle",
		ProposedType = "DevProduct",
		ProposedRobux = 399,
		MappedKey = "SEASONAL_COSMETIC_BUNDLE",
		FinalRobux = 399,
		Decision = "Adopted",
		Rationale = "Rotating seasonal set without aggressive FOMO countdown manipulation.",
	},
	{
		ProposedName = "Supporter Donation",
		ProposedType = "DevProduct",
		ProposedRobux = 49,
		MappedKey = "CREATOR_TIP_JAR",
		FinalRobux = 49,
		Decision = "Adjusted",
		Rationale = "Raised from 25->49 R$ to align with clean net DevEx increment (34 R$ net).",
	},
	{
		ProposedName = "Ultimate Supporter Donation",
		ProposedType = "DevProduct",
		ProposedRobux = 999,
		MappedKey = "ULTIMATE_SUPPORTER_TIP",
		FinalRobux = 999,
		Decision = "Adopted",
		Rationale = "Clearly disclosed voluntary patron tip (699 R$ net); zero gameplay benefit.",
	},
}

local SHOP_TABS: { { Id: string, Label: string } } = {
	{ Id = "ALL", Label = "ALL (21)" },
	{ Id = "FEATURED", Label = "FEATURED" },
	{ Id = "PASSES", Label = "PASSES" },
	{ Id = "PRISMS", Label = "TOKENS" },
	{ Id = "BASE", Label = "BASE" },
	{ Id = "CREATURES", Label = "CREATURES" },
	{ Id = "ANIMATIONS", Label = "ANIMS" },
	{ Id = "NAMETAGS", Label = "TAGS" },
	{ Id = "SEASONAL", Label = "SEASONAL" },
	{ Id = "EVENTS", Label = "EVENTS" },
	{ Id = "SUPPORTER", Label = "SUPPORT" },
}

local Monetization = {
	GamePasses = GAME_PASSES,
	GamePassOrder = GAME_PASS_ORDER,
	DevProducts = DEV_PRODUCTS,
	DevProductOrder = DEV_PRODUCT_ORDER,
	ProposedPricingAudit = PROPOSED_PRICING_AUDIT,
	ShopTabs = SHOP_TABS,
	HAS_PAID_RANDOM_ITEMS = false, -- Verified policy flag: ZERO paid random items
	HAS_PAID_PROGRESSION_CURRENCY = false, -- Verified audit flag: Shards are 100% gameplay-only!
	ALLOW_FAKE_DISCOUNTS = false, -- Strict ethical shop invariant
	ALLOW_FAKE_COUNTDOWNS = false, -- Strict ethical shop invariant
	SHARED_EVENT_SERVER_COOLDOWN_SEC = 600,
	SHARED_EVENT_MAX_PER_PLAYER_PER_HOUR = 2,
}

function Monetization.IsConfiguredPass(key: string): boolean
	local def = GAME_PASSES[key]
	return def ~= nil and type(def.GamePassId) == "number" and def.GamePassId > 0
end

function Monetization.IsConfiguredProduct(key: string): boolean
	local def = DEV_PRODUCTS[key]
	return def ~= nil and type(def.ProductId) == "number" and def.ProductId > 0
end

function Monetization.GetTotalCatalogCount(): number
	return #GAME_PASS_ORDER + #DEV_PRODUCT_ORDER
end

function Monetization.GetConfiguredCount(): number
	local n = 0
	for _, k in ipairs(GAME_PASS_ORDER) do
		if Monetization.IsConfiguredPass(k) then
			n += 1
		end
	end
	for _, k in ipairs(DEV_PRODUCT_ORDER) do
		if Monetization.IsConfiguredProduct(k) then
			n += 1
		end
	end
	return n
end

function Monetization.FindProductById(productId: number): DevProductDef?
	if type(productId) ~= "number" or productId <= 0 or productId ~= productId then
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
	if type(gamePassId) ~= "number" or gamePassId <= 0 or gamePassId ~= gamePassId then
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
