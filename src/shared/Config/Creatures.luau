--!strict
--[[
	Creatures.luau
	STEAL & SURVIVE 2027 — 15 original launch creatures spanning all 8 rarities.
	Designed with RegisterCreature() & validation helpers so post-launch updates
	can scale seamlessly to 100+ creatures without touching core engine code.

	100% original intellectual property — zero copyrighted characters or memes.
]]

local Types = require(script.Parent.Parent.Types)
local Rarities = require(script.Parent.Rarities)

export type CreatureDefinition = Types.CreatureDefinition

local INITIAL_CREATURES: { CreatureDefinition } = {
	-- COMMON (3)
	{
		Id = "volt_pup",
		Name = "Voltpup",
		Rarity = "Common",
		Biome = "Nexus",
		BaseIncome = 4,
		Ability = "SpeedAura",
		AbilityValue = 0.03,
		AbilityDescription = "+3% base owner movement speed",
		AnimStyle = "bounce",
		BodyShape = "fox",
		PrimaryColor = { 34, 212, 238 },
		SecondaryColor = { 24, 42, 74 },
		AccentColor = { 255, 212, 64 },
		Scale = 1.0,
		StealWeight = 1.0,
		CodexLore = "A playful cyber-fox cub born from stray Nexus sparks. Always first to dash after energy shards.",
		EvolutionNames = { "Voltpup", "Arcfox", "Stormfang" },
	},
	{
		Id = "moss_hopper",
		Name = "Mosshopper",
		Rarity = "Common",
		Biome = "VerdantDome",
		BaseIncome = 5,
		Ability = "IncomeBoost",
		AbilityValue = 0.02,
		AbilityDescription = "+2% total base energy generation",
		AnimStyle = "bounce",
		BodyShape = "beetle",
		PrimaryColor = { 62, 218, 128 },
		SecondaryColor = { 28, 86, 58 },
		AccentColor = { 188, 255, 110 },
		Scale = 0.95,
		StealWeight = 0.95,
		CodexLore = "Bioluminescent canopy beetle whose leaf-plates photosynthesize neon light into clean energy.",
		EvolutionNames = { "Mosshopper", "Fernstride", "Canopyrex" },
	},
	{
		Id = "pebble_core",
		Name = "Pebblecore",
		Rarity = "Common",
		Biome = "SolarSpire",
		BaseIncome = 5,
		Ability = "VaultGuard",
		AbilityValue = 0.03,
		AbilityDescription = "+3% extra vault energy capacity",
		AnimStyle = "hover",
		BodyShape = "geode",
		PrimaryColor = { 142, 162, 186 },
		SecondaryColor = { 64, 74, 96 },
		AccentColor = { 255, 178, 72 },
		Scale = 1.0,
		StealWeight = 1.08,
		CodexLore = "A humming desert geode that levitates using a warm solar core hidden between its stone plates.",
		EvolutionNames = { "Pebblecore", "Quartzling", "Monolithon" },
	},

	-- UNCOMMON (3)
	{
		Id = "glow_fin",
		Name = "Glowfin",
		Rarity = "Uncommon",
		Biome = "CryoVault",
		BaseIncome = 10,
		Ability = "ShardMagnet",
		AbilityValue = 0.08,
		AbilityDescription = "+8% wider shard pickup magnet range",
		AnimStyle = "slither",
		BodyShape = "koi",
		PrimaryColor = { 64, 232, 255 },
		SecondaryColor = { 22, 92, 148 },
		AccentColor = { 255, 128, 212 },
		Scale = 1.05,
		StealWeight = 1.0,
		CodexLore = "Swims smoothly through thin air leaving ripples of pastel plasma behind its ribbon fins.",
		EvolutionNames = { "Glowfin", "Aetherkoi", "Tideprism" },
	},
	{
		Id = "spark_owl",
		Name = "Sparkowl",
		Rarity = "Uncommon",
		Biome = "Nexus",
		BaseIncome = 11,
		Ability = "EchoWard",
		AbilityValue = 0.05,
		AbilityDescription = "+5% longer gate breach time for raiders",
		AnimStyle = "flap",
		BodyShape = "owl",
		PrimaryColor = { 126, 172, 255 },
		SecondaryColor = { 42, 54, 108 },
		AccentColor = { 255, 224, 96 },
		Scale = 1.05,
		StealWeight = 1.02,
		CodexLore = "Watchful sentinel whose holographic lenses detect approaching raiders from across the plaza.",
		EvolutionNames = { "Sparkowl", "Prismhoot", "Astralbeak" },
	},
	{
		Id = "frost_mite",
		Name = "Frostmite",
		Rarity = "Uncommon",
		Biome = "CryoVault",
		BaseIncome = 12,
		Ability = "ShieldRegen",
		AbilityValue = 0.04,
		AbilityDescription = "-4% manual shield cooldown time",
		AnimStyle = "bounce",
		BodyShape = "crab",
		PrimaryColor = { 148, 240, 255 },
		SecondaryColor = { 54, 122, 168 },
		AccentColor = { 224, 252, 255 },
		Scale = 1.0,
		StealWeight = 1.1,
		CodexLore = "A cheerful crystalline crab that reinforces dome shields with microscopic frost hexagons.",
		EvolutionNames = { "Frostmite", "Glacioclaw", "Cryotitan" },
	},

	-- RARE (3)
	{
		Id = "amber_lynx",
		Name = "Amberlynx",
		Rarity = "Rare",
		Biome = "SolarSpire",
		BaseIncome = 24,
		Ability = "SpeedAura",
		AbilityValue = 0.06,
		AbilityDescription = "+6% base owner movement speed",
		AnimStyle = "bounce",
		BodyShape = "fox",
		PrimaryColor = { 255, 172, 48 },
		SecondaryColor = { 112, 54, 18 },
		AccentColor = { 255, 242, 142 },
		Scale = 1.15,
		StealWeight = 1.05,
		CodexLore = "Crowned with floating solar shards, this swift lynx hunts stray starlight across golden mesas.",
		EvolutionNames = { "Amberlynx", "Sunstalker", "Heliopard" },
	},
	{
		Id = "vine_drake",
		Name = "Vinedrake",
		Rarity = "Rare",
		Biome = "VerdantDome",
		BaseIncome = 26,
		Ability = "IncomeBoost",
		AbilityValue = 0.05,
		AbilityDescription = "+5% total base energy generation",
		AnimStyle = "flap",
		BodyShape = "dragon",
		PrimaryColor = { 38, 244, 152 },
		SecondaryColor = { 18, 92, 68 },
		AccentColor = { 148, 255, 214 },
		Scale = 1.2,
		StealWeight = 1.15,
		CodexLore = "A miniature emerald wyvern whose holographic wings scatter nourishing spores over energy vaults.",
		EvolutionNames = { "Vinedrake", "Florawyrm", "Sylvanlord" },
	},
	{
		Id = "prism_jelly",
		Name = "Prismjelly",
		Rarity = "Rare",
		Biome = "CryoVault",
		BaseIncome = 25,
		Ability = "MeteorShield",
		AbilityValue = 0.1,
		AbilityDescription = "+10% bonus shards survived during disasters",
		AnimStyle = "pulse",
		BodyShape = "jelly",
		PrimaryColor = { 96, 206, 255 },
		SecondaryColor = { 156, 98, 255 },
		AccentColor = { 255, 184, 246 },
		Scale = 1.18,
		StealWeight = 1.0,
		CodexLore = "Drifts gracefully beneath storm clouds, turning dangerous ion surges into shimmering rainbows.",
		EvolutionNames = { "Prismjelly", "Lucidusa", "Aurorabell" },
	},

	-- EPIC (3)
	{
		Id = "prism_fox",
		Name = "Prismfox",
		Rarity = "Epic",
		Biome = "CryoVault",
		BaseIncome = 66,
		Ability = "ShardMagnet",
		AbilityValue = 0.16,
		AbilityDescription = "+16% wider shard pickup magnet range",
		AnimStyle = "glide",
		BodyShape = "fox",
		PrimaryColor = { 120, 238, 255 },
		SecondaryColor = { 148, 92, 255 },
		AccentColor = { 255, 255, 255 },
		Scale = 1.28,
		StealWeight = 1.12,
		CodexLore = "Refracts aurora beams across its crystalline tails, drawing loose starlight shards straight to its owner.",
		EvolutionNames = { "Prismfox", "Miragekit", "Auroravulp" },
	},
	{
		Id = "magma_tortoise",
		Name = "Magmashell",
		Rarity = "Epic",
		Biome = "SolarSpire",
		BaseIncome = 58,
		Ability = "VaultGuard",
		AbilityValue = 0.12,
		AbilityDescription = "+12% vault capacity & +8% slower raider escape",
		AnimStyle = "pulse",
		BodyShape = "tortoise",
		PrimaryColor = { 48, 38, 52 },
		SecondaryColor = { 255, 118, 28 },
		AccentColor = { 255, 208, 62 },
		Scale = 1.35,
		StealWeight = 1.35,
		CodexLore = "Volcanic obsidian carapace studded with molten amber crystals. Rumored to sleep through meteors.",
		EvolutionNames = { "Magmashell", "Calderadon", "Pyrobastion" },
	},
	{
		Id = "chrono_moth",
		Name = "Chronomoth",
		Rarity = "Epic",
		Biome = "VoidCaldera",
		BaseIncome = 62,
		Ability = "ShieldRegen",
		AbilityValue = 0.08,
		AbilityDescription = "-8% manual shield cooldown time",
		AnimStyle = "flap",
		BodyShape = "moth",
		PrimaryColor = { 174, 96, 255 },
		SecondaryColor = { 54, 34, 98 },
		AccentColor = { 112, 246, 255 },
		Scale = 1.25,
		StealWeight = 1.1,
		CodexLore = "Each wingbeat leaves luminous clock-rings in the air, quietly accelerating base recharge cycles.",
		EvolutionNames = { "Chronomoth", "Tempawing", "Aeonflutter" },
	},

	-- LEGENDARY (2)
	{
		Id = "aegis_lion",
		Name = "Aegislion",
		Rarity = "Legendary",
		Biome = "SolarSpire",
		BaseIncome = 140,
		Ability = "EchoWard",
		AbilityValue = 0.18,
		AbilityDescription = "+18% gate breach resistance & radiant mane shield",
		AnimStyle = "hover",
		BodyShape = "lion",
		PrimaryColor = { 255, 204, 58 },
		SecondaryColor = { 62, 76, 128 },
		AccentColor = { 82, 236, 255 },
		Scale = 1.45,
		StealWeight = 1.3,
		CodexLore = "Noble guardian of the first Nexus Vaults. Its holographic mane doubles as a barrier relay.",
		EvolutionNames = { "Aegislion", "Bastionmane", "Sovereign Aegis" },
	},
	{
		Id = "void_stalker",
		Name = "Voidstalker",
		Rarity = "Legendary",
		Biome = "VoidCaldera",
		BaseIncome = 165,
		Ability = "SpeedAura",
		AbilityValue = 0.11,
		AbilityDescription = "+11% movement speed & nimble heist escapes",
		AnimStyle = "phase",
		BodyShape = "fox",
		PrimaryColor = { 42, 24, 78 },
		SecondaryColor = { 196, 66, 255 },
		AccentColor = { 98, 255, 238 },
		Scale = 1.42,
		StealWeight = 1.18,
		CodexLore = "Blinks softly between basalt shadows in Void Caldera, leaving twin turquoise spark trails.",
		EvolutionNames = { "Voidstalker", "Riftpanther", "Eclipsehound" },
	},

	-- MYTHIC (2)
	{
		Id = "nebula_serpent",
		Name = "Nebulacoil",
		Rarity = "Mythic",
		Biome = "VoidCaldera",
		BaseIncome = 340,
		Ability = "BossCrit",
		AbilityValue = 0.25,
		AbilityDescription = "+25% damage dealt to Co-op Void Bosses",
		AnimStyle = "orbit",
		BodyShape = "serpent",
		PrimaryColor = { 96, 62, 198 },
		SecondaryColor = { 248, 72, 168 },
		AccentColor = { 76, 238, 255 },
		Scale = 1.55,
		StealWeight = 1.35,
		CodexLore = "Encircled by twin glowing orbital rings, this star-serpent weaves constellations across Void Caldera.",
		EvolutionNames = { "Nebulacoil", "Quasarwyrm", "Galaxor" },
	},
	{
		Id = "glimmer_stag",
		Name = "Glimmerstag",
		Rarity = "Mythic",
		Biome = "VerdantDome",
		BaseIncome = 385,
		Ability = "MeteorShield",
		AbilityValue = 0.24,
		AbilityDescription = "+24% bonus event & disaster shards",
		AnimStyle = "glide",
		BodyShape = "stag",
		PrimaryColor = { 46, 238, 174 },
		SecondaryColor = { 22, 86, 78 },
		AccentColor = { 236, 255, 146 },
		Scale = 1.58,
		StealWeight = 1.32,
		CodexLore = "Crowned with branching crystal antlers that bloom whenever a server storm rolls across Verdant Dome.",
		EvolutionNames = { "Glimmerstag", "Verdantcrown", "Sylvan Sovereign" },
	},

	-- DIVINE (1)
	{
		Id = "solaris_phoenix",
		Name = "Solaris Prime",
		Rarity = "Divine",
		Biome = "Nexus",
		BaseIncome = 820,
		Ability = "IncomeBoost",
		AbilityValue = 0.2,
		AbilityDescription = "+20% total base energy generation",
		AnimStyle = "flap",
		BodyShape = "phoenix",
		PrimaryColor = { 255, 230, 108 },
		SecondaryColor = { 255, 118, 42 },
		AccentColor = { 140, 248, 255 },
		Scale = 1.7,
		StealWeight = 1.4,
		CodexLore = "Crowned in solar fire and pure photon feathers, Solaris Prime ignites the sky whenever it manifests.",
		EvolutionNames = { "Solaris Prime", "Helios Ascendant", "Dawn Eternal" },
	},

	-- SECRET (3)
	{
		Id = "rift_paradox",
		Name = "Paradox Echo",
		Rarity = "Secret",
		Biome = "AstralSecret",
		BaseIncome = 2100,
		Ability = "IncomeBoost",
		AbilityValue = 0.35,
		AbilityDescription = "+35% total base energy & +20% shard bonus",
		AnimStyle = "orbit",
		BodyShape = "singularity",
		PrimaryColor = { 28, 18, 62 },
		SecondaryColor = { 164, 68, 255 },
		AccentColor = { 114, 255, 246 },
		Scale = 1.65,
		StealWeight = 1.45,
		CodexLore = "A serene miniature singularity ringed by a glitch-halo. Only spotted inside Astral Rift Portals and rarest Nexus surges.",
		EvolutionNames = { "Paradox Echo", "Horizon Shift", "Omega Rift" },
	},
	{
		Id = "astral_leviathan",
		Name = "Astral Leviathan",
		Rarity = "Secret",
		Biome = "AstralSecret",
		BaseIncome = 2450,
		Ability = "BossCrit",
		AbilityValue = 0.45,
		AbilityDescription = "+45% Co-op Void Boss damage & shimmering aurora wake",
		AnimStyle = "slither",
		BodyShape = "serpent",
		PrimaryColor = { 52, 232, 255 },
		SecondaryColor = { 128, 72, 255 },
		AccentColor = { 255, 244, 168 },
		Scale = 1.82,
		StealWeight = 1.48,
		CodexLore = "Ancient sky-serpent that dives through opening Astral Portals carrying comet dust along its twin crystal rings.",
		EvolutionNames = { "Astral Leviathan", "Starwhale Prime", "Celestial Infinite" },
	},
	{
		Id = "chrono_seraph",
		Name = "Chrono Seraph",
		Rarity = "Secret",
		Biome = "Nexus",
		BaseIncome = 2800,
		Ability = "ShieldRegen",
		AbilityValue = 0.22,
		AbilityDescription = "-22% dome shield cooldown & prismatic halo wings",
		AnimStyle = "phase",
		BodyShape = "phoenix",
		PrimaryColor = { 244, 248, 255 },
		SecondaryColor = { 96, 242, 255 },
		AccentColor = { 255, 214, 92 },
		Scale = 1.78,
		StealWeight = 1.45,
		CodexLore = "Rarest keeper of Nexus time. Legends say it appears once in a thousand rifts when the server unites.",
		EvolutionNames = { "Chrono Seraph", "Aether Archon", "Eternity Prime" },
	},
}

local byId: { [string]: CreatureDefinition } = {}
local byRarity: { [string]: { CreatureDefinition } } = {}
local byBiome: { [string]: { CreatureDefinition } } = {}
local orderedList: { CreatureDefinition } = {}

local Creatures = {}

function Creatures.ValidateDefinition(def: CreatureDefinition): (boolean, string?)
	if type(def.Id) ~= "string" or #def.Id < 2 then
		return false, "Invalid creature Id"
	end
	if type(def.Name) ~= "string" or #def.Name < 2 then
		return false, "Invalid creature Name"
	end
	if not Rarities.Get(def.Rarity) then
		return false, `Unknown rarity: {tostring(def.Rarity)}`
	end
	if type(def.BaseIncome) ~= "number" or def.BaseIncome <= 0 or def.BaseIncome ~= def.BaseIncome then
		return false, `Invalid BaseIncome for {def.Id}`
	end
	if type(def.EvolutionNames) ~= "table" or #def.EvolutionNames < 3 then
		return false, `Creature {def.Id} requires 3 EvolutionNames`
	end
	return true, nil
end

--[[
	Extensible registry API — enables clean scaling to 100+ creatures via modular
	content packs (e.g. CreaturePack_02.luau .. CreaturePack_10.luau).
]]
function Creatures.RegisterCreature(def: CreatureDefinition): boolean
	local ok, err = Creatures.ValidateDefinition(def)
	if not ok then
		error(`[Creatures] Failed to register creature: {tostring(err)}`)
	end
	if byId[def.Id] then
		error(`[Creatures] Duplicate creature Id: {def.Id}`)
	end

	byId[def.Id] = def
	table.insert(orderedList, def)

	local rarityBucket = byRarity[def.Rarity]
	if not rarityBucket then
		rarityBucket = {}
		byRarity[def.Rarity] = rarityBucket
	end
	table.insert(rarityBucket, def)

	local biomeBucket = byBiome[def.Biome]
	if not biomeBucket then
		biomeBucket = {}
		byBiome[def.Biome] = biomeBucket
	end
	table.insert(biomeBucket, def)

	return true
end

function Creatures.Get(id: string): CreatureDefinition?
	return byId[id]
end

function Creatures.GetAll(): { CreatureDefinition }
	return table.clone(orderedList)
end

function Creatures.GetCount(): number
	return #orderedList
end

function Creatures.GetByRarity(rarityId: string): { CreatureDefinition }
	return byRarity[rarityId] or {}
end

function Creatures.GetByBiome(biomeId: string): { CreatureDefinition }
	return byBiome[biomeId] or {}
end

function Creatures.GetDisplayName(speciesId: string, stage: number): string
	local def = byId[speciesId]
	if not def then
		return speciesId
	end
	local clamped = math.clamp(math.floor(stage), 1, #def.EvolutionNames)
	return def.EvolutionNames[clamped] or def.Name
end

function Creatures.RegisterPack(packName: string, list: { CreatureDefinition }): number
	local added = 0
	for _, def in ipairs(list) do
		if def.PackId == nil then
			def.PackId = packName
		end
		Creatures.RegisterCreature(def)
		added += 1
	end
	return added
end

function Creatures.GetByWorld(worldId: string): { CreatureDefinition }
	local out: { CreatureDefinition } = {}
	for _, def in ipairs(orderedList) do
		if def.WorldId == worldId then
			table.insert(out, def)
		end
	end
	return out
end

function Creatures.GetPackCounts(): { [string]: number }
	local counts: { [string]: number } = {}
	for _, def in ipairs(orderedList) do
		local p = def.PackId or "pack01_core"
		counts[p] = (counts[p] or 0) + 1
	end
	return counts
end

-- Register all 20 core launch creatures (Pack 01)
for _, def in ipairs(INITIAL_CREATURES) do
	if def.PackId == nil then
		def.PackId = "pack01_core"
	end
	Creatures.RegisterCreature(def)
end

-- Auto-load modular expansion packs (20 + 15 + 15 + 16 + 17 + 17 = 100 unique species across Packs 01–06!)
local packsFolder = script.Parent:FindFirstChild("CreaturePacks")
if packsFolder then
	local children = packsFolder:GetChildren()
	table.sort(children, function(a, b)
		return a.Name < b.Name
	end)
	for _, mod in ipairs(children) do
		if mod:IsA("ModuleScript") then
			local packList = require(mod) :: { CreatureDefinition }
			Creatures.RegisterPack(mod.Name, packList)
		end
	end
end

return Creatures
