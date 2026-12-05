--!strict
--[[
	CosmeticsCatalog.luau
	STEAL & SURVIVE 2027 (v2.4.0-rc1 — ROBUX MONETIZATION & BUSINESS EMPIRE)
	Extensible, 100% pure-cosmetic creature appearance catalog (--!strict standalone).

	Supports ALL 8 requested cosmetic categories:
	  1. Color       (alternative creature palettes)
	  2. Accessory   (glasses, scarves, visors, badges)
	  3. Armor       (decorative pauldrons & plating — ZERO defense stat!)
	  4. Wings       (cosmetic energy/crystal/leaf wings — ZERO speed stat!)
	  5. Crown       (decorative laurels, crowns & diadems)
	  6. Trail       (footstep / hover sparkle trails)
	  7. IdleAnim    (special cosmetic idle animations)
	  8. Celebration (victory / evolution flourish bursts)

	STRICT FAIR-PLAY RULE:
	  • Includes BOTH free earnable F2P cosmetics AND premium cosmetic unlocks.
	  • EVERY item MUST have StatModifier == 0 and PurelyCosmetic == true.
]]

export type CosmeticSlot =
	"Color"
	| "Accessory"
	| "Armor"
	| "Wings"
	| "Crown"
	| "Trail"
	| "IdleAnim"
	| "Celebration"

export type UnlockSource = "FreeGameplay" | "DailyStreak" | "PrismShop" | "GamePass" | "Bundle"

export type CreatureCosmeticDef = {
	Id: string,
	Name: string,
	Slot: CosmeticSlot,
	Source: UnlockSource,
	ShardCost: number, -- Free gameplay earned currency (>0 for FreeGameplay items)
	PrismCost: number, -- Optional CosmeticPrisms price (>0 for PrismShop items)
	RequiredPassOrBundle: string?,
	AccentRgb: { number },
	Description: string,
	PurelyCosmetic: boolean,
	StatModifier: number, -- MUST ALWAYS BE 0!
}

local SLOTS: { CosmeticSlot } = {
	"Color",
	"Accessory",
	"Armor",
	"Wings",
	"Crown",
	"Trail",
	"IdleAnim",
	"Celebration",
}

local ITEMS: { CreatureCosmeticDef } = {
	-- 1) COLOR (Alternative creature colors)
	{
		Id = "col_sunset_amber",
		Name = "Sunset Amber Tint",
		Slot = "Color",
		Source = "FreeGameplay",
		ShardCost = 20,
		PrismCost = 0,
		AccentRgb = { 248, 174, 68 },
		Description = "Warm desert-dusk color finish earned purely through gameplay.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "col_mint_aurora",
		Name = "Mint Aurora Tint",
		Slot = "Color",
		Source = "FreeGameplay",
		ShardCost = 35,
		PrismCost = 0,
		AccentRgb = { 84, 232, 186 },
		Description = "Cool emerald-mint finish unlocked via earned Shards.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "col_astral_ink",
		Name = "Astral Ink Finish",
		Slot = "Color",
		Source = "GamePass",
		ShardCost = 0,
		PrismCost = 90,
		RequiredPassOrBundle = "CREATURE_SKINS",
		AccentRgb = { 136, 98, 248 },
		Description = "Deep starlight cosmetic coat.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},

	-- 2) ACCESSORY
	{
		Id = "acc_explorer_scarf",
		Name = "Rift Explorer Scarf",
		Slot = "Accessory",
		Source = "DailyStreak",
		ShardCost = 0,
		PrismCost = 0,
		AccentRgb = { 62, 198, 236 },
		Description = "Free Day-7 comeback streak scarf cosmetic!",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "acc_cyber_visor",
		Name = "Holo Cyber Visor",
		Slot = "Accessory",
		Source = "FreeGameplay",
		ShardCost = 40,
		PrismCost = 0,
		AccentRgb = { 76, 236, 255 },
		Description = "Sleek futuristic visor unlocked with Shards.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "acc_star_ribbon",
		Name = "Starlight Bow & Scarf",
		Slot = "Accessory",
		Source = "Bundle",
		ShardCost = 0,
		PrismCost = 75,
		RequiredPassOrBundle = "CREATURE_APPEARANCE_BUNDLE",
		AccentRgb = { 255, 214, 96 },
		Description = "Decorative silk ribbon for companions.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},

	-- 3) ARMOR (purely decorative!)
	{
		Id = "arm_moss_plate",
		Name = "Verdant Bark Pauldrons",
		Slot = "Armor",
		Source = "FreeGameplay",
		ShardCost = 45,
		PrismCost = 0,
		AccentRgb = { 78, 184, 102 },
		Description = "Decorative woodland shoulder plates (0 defense bonus).",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "arm_gilded_crest",
		Name = "Solar Sovereign Plating",
		Slot = "Armor",
		Source = "PrismShop",
		ShardCost = 0,
		PrismCost = 110,
		AccentRgb = { 248, 198, 62 },
		Description = "Ornate golden trim armor (purely visual).",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "arm_cryo_aegis",
		Name = "Glacier Crystal Mantle",
		Slot = "Armor",
		Source = "PrismShop",
		ShardCost = 0,
		PrismCost = 120,
		AccentRgb = { 112, 214, 246 },
		Description = "Frosted decorative mantle (0 stat change).",
		PurelyCosmetic = true,
		StatModifier = 0,
	},

	-- 4) WINGS (purely decorative!)
	{
		Id = "wng_leaf_gliders",
		Name = "Botanical Leaf Wings",
		Slot = "Wings",
		Source = "FreeGameplay",
		ShardCost = 60,
		PrismCost = 0,
		AccentRgb = { 82, 212, 122 },
		Description = "Earnable leafy cosmetic wing ornaments.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "wng_celestial_halo",
		Name = "Celestial Halo Wings",
		Slot = "Wings",
		Source = "Bundle",
		ShardCost = 0,
		PrismCost = 160,
		RequiredPassOrBundle = "CREATURE_APPEARANCE_BUNDLE",
		AccentRgb = { 148, 232, 255 },
		Description = "Radiant holographic decorative wings.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "wng_void_moth",
		Name = "Void Prism Wings",
		Slot = "Wings",
		Source = "PrismShop",
		ShardCost = 0,
		PrismCost = 140,
		AccentRgb = { 178, 86, 236 },
		Description = "Stylized violet geometric wings.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},

	-- 5) CROWN
	{
		Id = "crn_meadow_laurel",
		Name = "Meadow Laurel Wreath",
		Slot = "Crown",
		Source = "FreeGameplay",
		ShardCost = 30,
		PrismCost = 0,
		AccentRgb = { 98, 218, 134 },
		Description = "Classic F2P botanical crown earned via Shards.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "crn_starlight_diadem",
		Name = "Starlight Diadem",
		Slot = "Crown",
		Source = "Bundle",
		ShardCost = 0,
		PrismCost = 120,
		RequiredPassOrBundle = "CREATURE_APPEARANCE_BUNDLE",
		AccentRgb = { 255, 224, 108 },
		Description = "Delicate gilded crown with star motif.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "crn_frost_tiara",
		Name = "Winter Frost Crown",
		Slot = "Crown",
		Source = "Bundle",
		ShardCost = 0,
		PrismCost = 130,
		RequiredPassOrBundle = "SEASONAL_COSMETIC_BUNDLE",
		AccentRgb = { 132, 234, 255 },
		Description = "Seasonal crystalline ice crown.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},

	-- 6) TRAIL
	{
		Id = "trl_clover_spark",
		Name = "Clover Spark Trail",
		Slot = "Trail",
		Source = "FreeGameplay",
		ShardCost = 25,
		PrismCost = 0,
		AccentRgb = { 86, 224, 146 },
		Description = "Gentle earnable meadow sparkle trail.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "trl_vip_gold_halo",
		Name = "VIP Gold Halo Trail",
		Slot = "Trail",
		Source = "GamePass",
		ShardCost = 0,
		PrismCost = 0,
		RequiredPassOrBundle = "VIP",
		AccentRgb = { 255, 212, 68 },
		Description = "Warm golden trail included with VIP Cosmetic Membership.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "trl_aurora_ribbon",
		Name = "Aurora Ribbon Trail",
		Slot = "Trail",
		Source = "Bundle",
		ShardCost = 0,
		PrismCost = 85,
		RequiredPassOrBundle = "SEASONAL_COSMETIC_BUNDLE",
		AccentRgb = { 92, 238, 226 },
		Description = "Flowing northern-lights cosmetic trail.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},

	-- 7) IDLE ANIMATION
	{
		Id = "idl_playful_hop",
		Name = "Playful Hop Idle",
		Slot = "IdleAnim",
		Source = "FreeGameplay",
		ShardCost = 30,
		PrismCost = 0,
		AccentRgb = { 94, 212, 255 },
		Description = "Cheerful bounce idle pose earned with Shards.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "idl_hover_spin",
		Name = "Orbit Hover Spin",
		Slot = "IdleAnim",
		Source = "GamePass",
		ShardCost = 0,
		PrismCost = 80,
		RequiredPassOrBundle = "EMOTES_TRAILS",
		AccentRgb = { 184, 118, 255 },
		Description = "Gentle levitating twirl idle pose.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "idl_royal_bow",
		Name = "Regal Guardian Stance",
		Slot = "IdleAnim",
		Source = "GamePass",
		ShardCost = 0,
		PrismCost = 0,
		RequiredPassOrBundle = "VIP",
		AccentRgb = { 255, 206, 64 },
		Description = "Proud poised stance for companion display.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},

	-- 8) CELEBRATION EFFECT
	{
		Id = "cel_star_pop",
		Name = "Starburst Pop",
		Slot = "Celebration",
		Source = "FreeGameplay",
		ShardCost = 25,
		PrismCost = 0,
		AccentRgb = { 255, 218, 92 },
		Description = "Short joyful starburst burst earned for free.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "cel_supernova_bloom",
		Name = "Supernova Bloom",
		Slot = "Celebration",
		Source = "Bundle",
		ShardCost = 0,
		PrismCost = 65,
		RequiredPassOrBundle = "CELEBRATION_EFFECTS_PACK",
		AccentRgb = { 238, 112, 255 },
		Description = "Crisp, reduced-motion-safe victory bloom.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
	{
		Id = "cel_prism_confetti",
		Name = "Prism Confetti",
		Slot = "Celebration",
		Source = "Bundle",
		ShardCost = 0,
		PrismCost = 65,
		RequiredPassOrBundle = "CELEBRATION_EFFECTS_PACK",
		AccentRgb = { 76, 236, 248 },
		Description = "Short geometric confetti flourish on wins.",
		PurelyCosmetic = true,
		StatModifier = 0,
	},
}

local BY_ID: { [string]: CreatureCosmeticDef } = {}
for _, it in ipairs(ITEMS) do
	BY_ID[it.Id] = it
end

local CosmeticsCatalog = {
	Slots = SLOTS,
	Items = ITEMS,
}

function CosmeticsCatalog.Get(id: string): CreatureCosmeticDef?
	return BY_ID[id]
end

function CosmeticsCatalog.GetBySlot(slot: CosmeticSlot): { CreatureCosmeticDef }
	local out: { CreatureCosmeticDef } = {}
	for _, it in ipairs(ITEMS) do
		if it.Slot == slot then
			table.insert(out, it)
		end
	end
	return out
end

function CosmeticsCatalog.GetFreeUnlockables(): { CreatureCosmeticDef }
	local out: { CreatureCosmeticDef } = {}
	for _, it in ipairs(ITEMS) do
		if it.Source == "FreeGameplay" or it.Source == "DailyStreak" then
			table.insert(out, it)
		end
	end
	return out
end

function CosmeticsCatalog.GetPremiumItems(): { CreatureCosmeticDef }
	local out: { CreatureCosmeticDef } = {}
	for _, it in ipairs(ITEMS) do
		if it.Source ~= "FreeGameplay" and it.Source ~= "DailyStreak" then
			table.insert(out, it)
		end
	end
	return out
end

function CosmeticsCatalog.ValidateNoGameplayStats(): (boolean, string?)
	for _, it in ipairs(ITEMS) do
		if it.PurelyCosmetic ~= true or it.StatModifier ~= 0 then
			return false, `Cosmetic {it.Id} violates zero-stat fair-play invariant`
		end
	end
	return true, nil
end

return table.freeze(CosmeticsCatalog)
