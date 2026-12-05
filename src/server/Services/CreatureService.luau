--!strict
--[[
	CreatureService.luau
	STEAL & SURVIVE 2027 — Wild Creature Spawner, Carry-Home Mechanic,
	Auto/Manual Pedestal Deployment, Vault-Lock Protection, Codex Discovery
	& Deterministic 3-to-1 Creature Fusion (Mk.I -> Mk.II -> Mk.III).
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Types = require(Shared:WaitForChild("Types"))
local Rarities = require(Shared:WaitForChild("Config"):WaitForChild("Rarities"))
local Creatures = require(Shared:WaitForChild("Config"):WaitForChild("Creatures"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))
local EconomyCalc = require(Shared:WaitForChild("Util"):WaitForChild("EconomyCalc"))
local CreatureModelBuilder = require(Shared:WaitForChild("Procedural"):WaitForChild("CreatureModelBuilder"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local SecurityService = require(script.Parent:WaitForChild("SecurityService"))
local BaseService = require(script.Parent:WaitForChild("BaseService"))
local WorldBuilder = require(script.Parent:WaitForChild("WorldBuilder"))
local AnalyticsWrapper = require(script.Parent:WaitForChild("AnalyticsServiceWrapper"))

export type WildSpawn = {
	SpawnId: string,
	SpeciesId: string,
	Variant: Types.VariantId,
	Biome: string,
	Position: Vector3,
	ExpiresAt: number,
	Model: Model?,
}

export type CarriedWild = {
	SpeciesId: string,
	Variant: Types.VariantId,
	PickedAt: number,
	TrailModel: Model?,
}

export type CreatureCallbacks = {
	OnStateChanged: ((userId: number) -> ())?,
	OnToast: ((userId: number, title: string, body: string, kind: string?) -> ())?,
	OnSound: ((userId: number, soundKey: string) -> ())?,
	OnGlobalAnnounce: ((message: string, colorRgb: { number }) -> ())?,
	OnWalkSpeedRefresh: ((player: Player) -> ())?,
	OnCreaturePickedUp: ((player: Player, speciesId: string) -> ())?,
	OnCreatureDiscovered: ((
		player: Player,
		speciesId: string,
		displayName: string,
		rarityId: string,
		rarityOrder: number,
		variant: Types.VariantId,
		isFirstCodex: boolean,
		shardReward: number
	) -> ())?,
	GetActiveEventId: (() -> string?)?,
	IsCarryingRaidLoot: ((userId: number) -> boolean)?,
}

local CreatureService = {}

local wildSpawns: { [string]: WildSpawn } = {}
local wildCount = 0
local carryingByUser: { [number]: CarriedWild } = {}
local wildFolder: Folder? = nil
local callbacks: CreatureCallbacks = {}
local nowFn: () -> number = os.clock

function CreatureService.Init(cbs: CreatureCallbacks?)
	callbacks = cbs or {}
	local existing = workspace:FindFirstChild("SS27_WildCreatures")
	if existing then
		existing:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "SS27_WildCreatures"
	f.Parent = workspace
	wildFolder = f
end

function CreatureService.SetClockForTesting(fn: () -> number)
	nowFn = fn
end

function CreatureService.ResetForTesting()
	for _, w in pairs(wildSpawns) do
		if w.Model then
			w.Model:Destroy()
		end
	end
	table.clear(wildSpawns)
	wildCount = 0
	for _, c in pairs(carryingByUser) do
		if c.TrailModel then
			c.TrailModel:Destroy()
		end
	end
	table.clear(carryingByUser)
	nowFn = os.clock
end

function CreatureService.RollRarity(
	pityCounter: number?,
	inSecretIsland: boolean?,
	roll01: number?
): Types.RarityId
	local pity = pityCounter or 0
	if pity >= Constants.PITY_EPIC_THRESHOLD then
		return "Epic"
	elseif pity >= Constants.PITY_RARE_THRESHOLD then
		return "Rare"
	end

	local entries: { MathUtil.WeightedEntry<Types.RarityId> } = {}
	for _, id in ipairs(Rarities.Order) do
		local cfg = Rarities.ById[id]
		local weight = cfg.Weight
		if inSecretIsland then
			-- Boost high-rarity discovery inside the free Astral Secret Island event!
			if id == "Secret" then
				weight *= 14
			elseif id == "Divine" or id == "Mythic" then
				weight *= 5
			elseif id == "Legendary" or id == "Epic" then
				weight *= 2.5
			elseif id == "Common" then
				weight *= 0.25
			end
		end
		table.insert(entries, { Item = id, Weight = weight })
	end

	return MathUtil.PickWeighted(entries, roll01) or "Common"
end

function CreatureService.RollVariant(activeEventId: string?, roll01: number?): Types.VariantId
	local r = if roll01 ~= nil then roll01 else math.random()
	local mutMult = if activeEventId == "DoubleMutationHour" then 2.0 else 1.0
	local goldChance = Constants.VARIANT_CHANCE_GOLDEN * mutMult
	if activeEventId == "GoldenSurge" then
		goldChance *= Constants.GOLDEN_SURGE_MULTIPLIER
	end
	local celestialChance = Constants.VARIANT_CHANCE_CELESTIAL
		* mutMult
		* (if activeEventId == "CelestialConvergence" then 4.0 else 1.0)
	local cosmicChance = Constants.VARIANT_CHANCE_COSMIC
		* mutMult
		* (if activeEventId == "AlienInvasion" or activeEventId == "CosmicBossAttack" then 3.0 else 1.0)
	local voidChance = Constants.VARIANT_CHANCE_VOIDTOUCHED
		* mutMult
		* (if activeEventId == "SecretPortal" then 2.5 else 1.0)
	local diamondChance = Constants.VARIANT_CHANCE_DIAMOND
		* mutMult
		* (if activeEventId == "DiamondDust" then 3.5 else 1.0)
	local prismaticChance = Constants.VARIANT_CHANCE_PRISMATIC
		* mutMult
		* (if activeEventId == "CrystalRain" or activeEventId == "RainbowStorm" then 2.5 else 1.0)
	local infernalChance = Constants.VARIANT_CHANCE_INFERNAL
		* mutMult
		* (if activeEventId == "LavaFlood" or activeEventId == "MeteorShower" then 2.5 else 1.0)
	local radiantChance = Constants.VARIANT_CHANCE_RADIANT
		* mutMult
		* (if activeEventId == "MythicMeteor" or activeEventId == "SaturdayLiveFinale" then 2.5 else 1.0)
	local shadowChance = Constants.VARIANT_CHANCE_SHADOW
		* mutMult
		* (if activeEventId == "SolarEclipse" or activeEventId == "ShadowMasquerade" then 3.0 else 1.0)
	local frozenChance = Constants.VARIANT_CHANCE_FROZEN
		* mutMult
		* (if activeEventId == "FrozenWorld" then 3.0 else 1.0)
	local giantChance = Constants.VARIANT_CHANCE_GIANT
		* mutMult
		* (if activeEventId == "GiantTitanWalk" then 2.5 else 1.0)

	-- Ordered rarest -> most common (12 total free mutations, ZERO paid luck!)
	local cursor = celestialChance
	if r < cursor then
		return "Celestial"
	end
	cursor += cosmicChance
	if r < cursor then
		return "Cosmic"
	end
	cursor += voidChance
	if r < cursor then
		return "Voidtouched"
	end
	cursor += diamondChance
	if r < cursor then
		return "Diamond"
	end
	cursor += prismaticChance
	if r < cursor then
		return "Prismatic"
	end
	cursor += infernalChance
	if r < cursor then
		return "Infernal"
	end
	cursor += radiantChance
	if r < cursor then
		return "Radiant"
	end
	cursor += shadowChance
	if r < cursor then
		return "Shadow"
	end
	cursor += frozenChance
	if r < cursor then
		return "Frozen"
	end
	cursor += goldChance
	if r < cursor then
		return "Golden"
	end
	cursor += giantChance
	if r < cursor then
		return "Giant"
	end
	return "Normal"
end

function CreatureService.PickSpeciesForRarity(rarityId: Types.RarityId): Types.CreatureDefinition
	local bucket = Creatures.GetByRarity(rarityId)
	if #bucket == 0 then
		return Creatures.GetAll()[1]
	end
	return bucket[math.random(1, #bucket)]
end

function CreatureService.DespawnWild(spawnId: string)
	local w = wildSpawns[spawnId]
	if not w then
		return
	end
	if w.Model then
		w.Model:Destroy()
	end
	wildSpawns[spawnId] = nil
	wildCount = math.max(0, wildCount - 1)
end

function CreatureService.SpawnWildCreature(forcedBiome: string?, forcedRarity: Types.RarityId?): WildSpawn?
	if wildCount >= Constants.MAX_WILD_CREATURES and forcedBiome ~= "AstralSecret" then
		return nil
	end

	local inSecret = forcedBiome == "AstralSecret"
	local activeEvent = if callbacks.GetActiveEventId then callbacks.GetActiveEventId() else nil
	local rarityId = forcedRarity or CreatureService.RollRarity(0, inSecret)
	local def = CreatureService.PickSpeciesForRarity(rarityId)
	local variant = CreatureService.RollVariant(activeEvent)

	local biome = forcedBiome or (if def.Biome == "AstralSecret" and not inSecret then "Nexus" else def.Biome)
	local spawnPos = WorldBuilder.GetRandomBiomeSpawnPoint(biome)
	local spawnId = DataService.GenerateUniqueId("wild")

	local rarityCfg = Rarities.ById[def.Rarity]
	local perSec = def.BaseIncome * EconomyCalc.GetVariantMultiplier(variant)

	local model = CreatureModelBuilder.Build(def.Id, CFrame.new(spawnPos), {
		Stage = 1,
		Variant = variant,
		ShowBillboard = true,
		ShowIncomeText = `+{MathUtil.FormatCompact(perSec)}/s`,
	})
	model:SetAttribute("SpawnId", spawnId)
	model:SetAttribute("WanderRadius", Constants.CREATURE_WANDER_RADIUS_DEFAULT)
	model:SetAttribute("AnchorPos", spawnPos)
	model:SetAttribute("ServerNetSeq", 1)
	CollectionService:AddTag(model, Constants.TAG_WILD_CREATURE)
	if wildFolder then
		model.Parent = wildFolder
	end

	local record: WildSpawn = {
		SpawnId = spawnId,
		SpeciesId = def.Id,
		Variant = variant,
		Biome = biome,
		Position = spawnPos,
		ExpiresAt = nowFn() + Constants.WILD_CREATURE_LIFETIME,
		Model = model,
	}
	wildSpawns[spawnId] = record
	wildCount += 1

	if model.PrimaryPart then
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "PickupPrompt"
		prompt.ActionText = "Grab & Carry Home"
		local vTag = if variant ~= "Normal" then `[{variant}] ` else ""
		prompt.ObjectText = `{vTag}{def.Name} ({rarityCfg.DisplayName})`
		prompt.HoldDuration = 0.18
		prompt.MaxActivationDistance = 12
		prompt.Parent = model.PrimaryPart
		prompt.Triggered:Connect(function(player: Player)
			CreatureService.TryPickupWild(player, spawnId)
		end)
	end

	-- Viral global announcement for Epic+ or rare mutation spawns!
	if
		(
			rarityCfg.AnnounceGlobally
			or variant == "Radiant"
			or variant == "Prismatic"
			or variant == "Voidtouched"
		) and callbacks.OnGlobalAnnounce
	then
		local vTag = if variant ~= "Normal" then `{string.upper(variant)} ` else ""
		callbacks.OnGlobalAnnounce(
			`✨ A {vTag}{rarityCfg.DisplayName} {def.Name} manifested in {biome}!`,
			rarityCfg.Color
		)
	end

	return record
end

--[[
	10-Second Opening Guarantee: Spawns a welcoming glowing Uncommon/Common creature
	right down the new player's neon highway (~28 studs from gate) so their very first
	grab-and-carry loop feels thrilling within 10 seconds of joining!
]]
function CreatureService.SpawnWelcomeCreatureNearPlot(anchor: WorldBuilder.PlotAnchor): WildSpawn?
	local def = Creatures.Get("glow_fin") or Creatures.GetAll()[1]
	if not def then
		return nil
	end
	local spawnPos = (anchor.CFrame * CFrame.new(0, 3.0, -40)).Position
	local spawnId = DataService.GenerateUniqueId("welcome")
	local rarityCfg = Rarities.ById[def.Rarity]

	local model = CreatureModelBuilder.Build(def.Id, CFrame.new(spawnPos), {
		Stage = 1,
		Variant = "Golden",
		ShowBillboard = true,
		ShowIncomeText = `WELCOME • +{MathUtil.FormatCompact(def.BaseIncome * 2.5)}/s`,
	})
	model:SetAttribute("SpawnId", spawnId)
	model:SetAttribute("WanderRadius", Constants.CREATURE_WANDER_RADIUS_WELCOME)
	model:SetAttribute("AnchorPos", spawnPos)
	model:SetAttribute("ServerNetSeq", 1)
	CollectionService:AddTag(model, Constants.TAG_WILD_CREATURE)
	if wildFolder then
		model.Parent = wildFolder
	end

	local record: WildSpawn = {
		SpawnId = spawnId,
		SpeciesId = def.Id,
		Variant = "Golden",
		Biome = "Nexus",
		Position = spawnPos,
		ExpiresAt = nowFn() + 180,
		Model = model,
	}
	wildSpawns[spawnId] = record
	wildCount += 1

	if model.PrimaryPart then
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "PickupPrompt"
		prompt.ActionText = "Grab First Creature!"
		prompt.ObjectText = `[Golden] {def.Name} ({rarityCfg.DisplayName})`
		prompt.HoldDuration = 0.1
		prompt.MaxActivationDistance = 14
		prompt.Parent = model.PrimaryPart
		prompt.Triggered:Connect(function(player: Player)
			CreatureService.TryPickupWild(player, spawnId)
		end)
	end

	return record
end

function CreatureService.IsCarrying(userId: number): boolean
	return carryingByUser[userId] ~= nil
end

function CreatureService.GetCarryLabel(userId: number): string?
	local c = carryingByUser[userId]
	if not c then
		return nil
	end
	local def = Creatures.Get(c.SpeciesId)
	local name = if def then def.Name else c.SpeciesId
	local vTag = if c.Variant ~= "Normal" then `[{c.Variant}] ` else ""
	return `Carrying {vTag}{name} — Return to your Home Pad!`
end

function CreatureService.TryPickupWild(player: Player, spawnId: string): (boolean, string)
	local w = wildSpawns[spawnId]
	if not w then
		return false, "Someone already grabbed that creature!"
	end
	if carryingByUser[player.UserId] then
		return false, "Drop your current creature at your base first!"
	end
	if callbacks.IsCarryingRaidLoot and callbacks.IsCarryingRaidLoot(player.UserId) then
		return false, "Return your heist loot to base first!"
	end

	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile loading..."
	end
	if #data.Creatures >= Constants.MAX_INVENTORY_CREATURES then
		return false, "Inventory full! Fuse 3 duplicates in the Fusion Lab."
	end

	local playerPos = SecurityService.GetCharacterPosition(player)
	if playerPos and not SecurityService.IsWithinDistance(playerPos, w.Position, 16) then
		SecurityService.RecordStrike(player, player.UserId, "Wild creature pickup out of range", 1)
		return false, "Move closer to pick up that creature!"
	end

	-- Remove wild spawn atomically so two players can never duplicate the same wild creature
	local speciesId = w.SpeciesId
	local variant = w.Variant
	CreatureService.DespawnWild(spawnId)

	-- Track pity upgrades transparently for free gameplay satisfaction
	local def = Creatures.Get(speciesId)
	if def then
		local rarity = Rarities.ById[def.Rarity]
		if rarity and rarity.Order >= 3 then
			data.Stats.PityCounter = 0
		else
			data.Stats.PityCounter += 1
		end
	end

	-- Small floating companion indicator orbiting player
	local trailModel: Model? = nil
	if player.Character and player.Character.PrimaryPart then
		local m = CreatureModelBuilder.Build(
			speciesId,
			player.Character.PrimaryPart.CFrame * CFrame.new(0, 4.2, 2.5),
			{
				Stage = 1,
				Variant = variant,
				ScaleMultiplier = 0.62,
				ShowBillboard = false,
			}
		)
		m.Name = `Carried_{player.UserId}`
		m:SetAttribute("FollowUserId", player.UserId)
		m:SetAttribute("FollowKind", "CarriedWild")
		m:SetAttribute("FollowOffsetY", 4.0)
		m:SetAttribute("FollowOffsetZ", 2.8)
		m:SetAttribute("AnimState", "following")
		m:SetAttribute("TargetPos", player.Character.PrimaryPart.Position)
		m:SetAttribute("ServerNetSeq", 1)
		CollectionService:AddTag(m, Constants.TAG_CARRIED_CREATURE)
		m.Parent = workspace
		trailModel = m
	end

	carryingByUser[player.UserId] = {
		SpeciesId = speciesId,
		Variant = variant,
		PickedAt = nowFn(),
		TrailModel = trailModel,
	}

	if callbacks.OnCreaturePickedUp then
		callbacks.OnCreaturePickedUp(player, speciesId)
	elseif data.OnboardingStep < 2 then
		data.OnboardingStep = 2
		AnalyticsWrapper.LogOnboardingStep(player, 2)
	end

	if callbacks.OnWalkSpeedRefresh then
		callbacks.OnWalkSpeedRefresh(player)
	end
	if callbacks.OnSound then
		callbacks.OnSound(player.UserId, "creature_pickup")
	end
	if callbacks.OnToast then
		local name = if def then def.Name else speciesId
		callbacks.OnToast(
			player.UserId,
			"Creature Grabbed!",
			`Sprint back to your Home Drop-Pad with {name}!`,
			"info"
		)
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	return true, "Picked up creature."
end

--[[
	Directly creates and registers a server-authoritative CreatureInstance
	with a unique GUID registered in SecurityService's anti-duplication ledger.
]]
function CreatureService.GrantCreatureToPlayer(
	player: Player,
	speciesId: string,
	stage: number?,
	variant: Types.VariantId?,
	autoDeploy: boolean?
): (Types.CreatureInstance?, string?)
	local def = Creatures.Get(speciesId)
	if not def then
		return nil, "Unknown creature species."
	end
	local data = DataService.GetData(player.UserId)
	if not data then
		return nil, "Profile not loaded."
	end
	if #data.Creatures >= Constants.MAX_INVENTORY_CREATURES then
		return nil, "Creature storage full."
	end

	local uid = DataService.GenerateUniqueId("crt")
	local regOk, regErr = SecurityService.RegisterCreatureUid(uid, player.UserId)
	if not regOk then
		return nil, regErr or "UID collision"
	end

	local assignedSlot: number? = nil
	if autoDeploy ~= false then
		local maxSlots = EconomyCalc.ComputeMaxSlots(data)
		local occupied: { [number]: boolean } = {}
		for _, c in ipairs(data.Creatures) do
			if c.SlotIndex ~= nil then
				occupied[c.SlotIndex] = true
			end
		end
		for s = 1, maxSlots do
			if not occupied[s] then
				assignedSlot = s
				break
			end
		end
	end

	local rarityCfg = Rarities.ById[def.Rarity]
	local instance: Types.CreatureInstance = {
		Uid = uid,
		SpeciesId = speciesId,
		Stage = math.clamp(math.floor(stage or 1), 1, Constants.MAX_EVOLUTION_STAGE),
		Variant = variant or "Normal",
		SlotIndex = assignedSlot,
		Locked = rarityCfg.Order >= 5, -- Auto-protect Legendary+ creatures from accidental loss!
		AcquiredAt = os.time(),
		SkinId = nil,
	}

	table.insert(data.Creatures, instance)
	data.Stats.TotalCreaturesCollected += 1
	data.Trophies.first_capture = true

	-- Track unlocked mutation in CodexMutations
	local mutKey = `{speciesId}:{instance.Variant}`
	if data.CodexMutations and not data.CodexMutations[mutKey] then
		data.CodexMutations[mutKey] = true
		if instance.Variant == "Prismatic" or instance.Variant == "Voidtouched" then
			local bonusShards = if instance.Variant == "Voidtouched" then 45 else 30
			data.Shards = MathUtil.SafeAdd(data.Shards, bonusShards)
			if callbacks.OnToast then
				callbacks.OnToast(
					player.UserId,
					`RARE MUTATION!`,
					`First {instance.Variant} {def.Name}! +{bonusShards} 💎`,
					"gold"
				)
			end
		end
	end

	-- New Codex discovery bonus Shards!
	local isFirstCodex = false
	local codexReward = 0
	if not data.Codex[speciesId] then
		isFirstCodex = true
		data.Codex[speciesId] = true
		local reward = rarityCfg.CodexShardReward
		codexReward = reward
		data.Shards = MathUtil.SafeAdd(data.Shards, reward)
		AnalyticsWrapper.LogEconomy(
			player,
			true,
			"Shards",
			reward,
			data.Shards,
			"Codex",
			`Discover_{speciesId}`
		)
		if callbacks.OnToast then
			callbacks.OnToast(
				player.UserId,
				"NEW CODEX ENTRY!",
				`Discovered {def.Name} ({rarityCfg.DisplayName})! +{reward} Shards`,
				"gold"
			)
		end

		-- Check if all launch creatures discovered
		local discoveredCount = 0
		for _, flag in pairs(data.Codex) do
			if flag then
				discoveredCount += 1
			end
		end
		if discoveredCount >= Creatures.GetCount() then
			data.Trophies.codex_master = true
		end
	end

	if callbacks.OnCreatureDiscovered then
		callbacks.OnCreatureDiscovered(
			player,
			speciesId,
			def.Name,
			def.Rarity,
			rarityCfg.Order,
			instance.Variant,
			isFirstCodex,
			codexReward
		)
	end

	-- Do NOT silently bump OnboardingStep on starter creature grant; QuestService tracks deposit step 2 authoritatively!
	BaseService.RefreshDeployedCreatures(player.UserId)
	return instance, nil
end

function CreatureService.TryDepositCarried(player: Player): (boolean, string)
	local carried = carryingByUser[player.UserId]
	if not carried then
		return false, "You are not carrying a creature."
	end

	local inst, err =
		CreatureService.GrantCreatureToPlayer(player, carried.SpeciesId, 1, carried.Variant, true)
	if not inst then
		return false, err or "Could not deposit creature."
	end

	if carried.TrailModel then
		carried.TrailModel:Destroy()
	end
	carryingByUser[player.UserId] = nil

	if callbacks.OnWalkSpeedRefresh then
		callbacks.OnWalkSpeedRefresh(player)
	end
	if callbacks.OnSound then
		callbacks.OnSound(player.UserId, "creature_deploy")
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end

	local def = Creatures.Get(inst.SpeciesId)
	local name = if def then def.Name else inst.SpeciesId
	local where = if inst.SlotIndex then `deployed to Slot #{inst.SlotIndex}` else "stored in your Codex"
	return true, `{name} {where}!`
end

function CreatureService.ToggleLock(player: Player, creatureUid: string): (boolean, string)
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end
	for _, c in ipairs(data.Creatures) do
		if c.Uid == creatureUid then
			c.Locked = not c.Locked
			BaseService.RefreshDeployedCreatures(player.UserId)
			if callbacks.OnStateChanged then
				callbacks.OnStateChanged(player.UserId)
			end
			return true,
				if c.Locked
					then "Creature Vault-Locked (protected from Echo-Raids & Fusion)."
					else "Creature unlocked."
		end
	end
	return false, "Creature not found."
end

function CreatureService.DeployCreature(player: Player, creatureUid: string): (boolean, string)
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end

	local target: Types.CreatureInstance? = nil
	local occupied: { [number]: boolean } = {}
	for _, c in ipairs(data.Creatures) do
		if c.Uid == creatureUid then
			target = c
		end
		if c.SlotIndex ~= nil then
			occupied[c.SlotIndex] = true
		end
	end

	if not target then
		return false, "Creature not found."
	end
	if target.SlotIndex ~= nil then
		return false, "Creature is already deployed."
	end

	local maxSlots = EconomyCalc.ComputeMaxSlots(data)
	for s = 1, maxSlots do
		if not occupied[s] then
			target.SlotIndex = s
			BaseService.RefreshDeployedCreatures(player.UserId)
			if callbacks.OnWalkSpeedRefresh then
				callbacks.OnWalkSpeedRefresh(player)
			end
			if callbacks.OnStateChanged then
				callbacks.OnStateChanged(player.UserId)
			end
			return true, `Deployed to Slot #{s}!`
		end
	end

	return false, `All {maxSlots} pedestals are full! Upgrade Pedestals or unequip one.`
end

function CreatureService.UnequipCreature(player: Player, creatureUid: string): (boolean, string)
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end
	for _, c in ipairs(data.Creatures) do
		if c.Uid == creatureUid then
			if c.SlotIndex == nil then
				return false, "Creature is already in storage."
			end
			c.SlotIndex = nil
			BaseService.RefreshDeployedCreatures(player.UserId)
			if callbacks.OnWalkSpeedRefresh then
				callbacks.OnWalkSpeedRefresh(player)
			end
			if callbacks.OnStateChanged then
				callbacks.OnStateChanged(player.UserId)
			end
			return true, "Moved creature to storage."
		end
	end
	return false, "Creature not found."
end

function CreatureService.ApplySkin(player: Player, creatureUid: string, skinId: string): (boolean, string)
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end
	if skinId ~= "none" then
		local owned = false
		for _, s in ipairs(data.Cosmetics.UnlockedSkins) do
			if s == skinId then
				owned = true
				break
			end
		end
		if not owned then
			return false, "Unlock Holo-Prism Creature Skins in the Shop first."
		end
	end
	for _, c in ipairs(data.Creatures) do
		if c.Uid == creatureUid then
			c.SkinId = if skinId == "none" then nil else skinId
			BaseService.RefreshDeployedCreatures(player.UserId)
			if callbacks.OnStateChanged then
				callbacks.OnStateChanged(player.UserId)
			end
			return true, "Updated creature cosmetic skin!"
		end
	end
	return false, "Creature not found."
end

function CreatureService.ToggleFavorite(player: Player, creatureUid: string): (boolean, string)
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end
	for _, c in ipairs(data.Creatures) do
		if c.Uid == creatureUid then
			c.Favorite = not (c.Favorite == true)
			if c.Favorite then
				c.Locked = true -- Favorited creatures are auto-protected by Vault-Lock!
			end
			if callbacks.OnStateChanged then
				callbacks.OnStateChanged(player.UserId)
			end
			return true, if c.Favorite then "Starred & Vault-Locked!" else "Removed favorite star."
		end
	end
	return false, "Creature not found."
end

--- Bulk-locks every creature whose rarity order >= minRarityOrder (e.g. 3 = Rare+, 5 = Legendary+).
function CreatureService.BulkLockByMinRarity(
	player: Player,
	minRarityOrder: number
): (boolean, number, string)
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, 0, "Profile not loaded."
	end
	local threshold = math.clamp(math.floor(minRarityOrder), 1, 10)
	local newlyLocked = 0
	for _, c in ipairs(data.Creatures) do
		local def = Creatures.Get(c.SpeciesId)
		local rCfg = if def then Rarities.ById[def.Rarity] else nil
		if rCfg and rCfg.Order >= threshold and not c.Locked then
			c.Locked = true
			newlyLocked += 1
		end
	end
	if newlyLocked > 0 and callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	return true,
		newlyLocked,
		if newlyLocked > 0
			then `Vault-Locked {newlyLocked} creature(s)!`
			else "All matching creatures are already locked."
end

--[[
	Deterministic 3-to-1 Creature Fusion (100% fair, ZERO RNG failure, ZERO paid gambling!).
	Consumes 3 UNLOCKED copies of the same SpeciesId & Stage (1 or 2) + Shards
	-> Produces 1 evolved creature at Stage+1 preserving the HIGHEST variant!
]]
function CreatureService.FuseCreatures(
	player: Player,
	uidList: { string }
): (boolean, string, Types.CreatureInstance?)
	if #uidList ~= Constants.FUSION_REQUIRED_COUNT then
		return false, `Select exactly {Constants.FUSION_REQUIRED_COUNT} identical creatures to fuse.`, nil
	end

	-- Reject duplicate UIDs in the same request (critical anti-duplication / self-fusion guard!)
	local seen: { [string]: boolean } = {}
	for _, uid in ipairs(uidList) do
		if seen[uid] then
			SecurityService.RecordStrike(player, player.UserId, "Attempted duplicate-UID creature fusion", 3)
			return false, "Duplicate creature selection rejected.", nil
		end
		seen[uid] = true
	end

	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded.", nil
	end

	local found: { Types.CreatureInstance } = {}
	local indices: { number } = {}
	for i, c in ipairs(data.Creatures) do
		if seen[c.Uid] then
			table.insert(found, c)
			table.insert(indices, i)
		end
	end

	if #found ~= Constants.FUSION_REQUIRED_COUNT then
		return false, "One or more selected creatures no longer exist.", nil
	end

	local baseSpecies = found[1].SpeciesId
	local baseStage = found[1].Stage
	local variants: { Types.VariantId } = {}
	local preservedSlot: number? = nil

	for _, c in ipairs(found) do
		if c.Locked then
			return false, "Unlock creatures before fusing them.", nil
		end
		if c.SpeciesId ~= baseSpecies or c.Stage ~= baseStage then
			return false, "All 3 creatures must be the same species and evolution stage.", nil
		end
		if c.SlotIndex ~= nil and preservedSlot == nil then
			preservedSlot = c.SlotIndex
		end
		table.insert(variants, c.Variant)
	end

	if baseStage >= Constants.MAX_EVOLUTION_STAGE then
		return false, "These creatures are already at MAX evolution (Mk.III)!", nil
	end

	local shardCost = EconomyCalc.GetFusionShardCost(baseSpecies, baseStage)
	if not shardCost then
		return false, "Invalid fusion target.", nil
	end
	if data.Shards < shardCost then
		return false, `Need {shardCost} Starlight Shards to fuse.`, nil
	end

	-- Pre-register evolved UID BEFORE mutating Shards or removing consumed creatures (100% atomic!)
	local nextStage = baseStage + 1
	local bestVariant = EconomyCalc.PromoteVariant(variants)
	local newUid = DataService.GenerateUniqueId("crt")
	local okReg, errReg = SecurityService.RegisterCreatureUid(newUid, player.UserId)
	if not okReg then
		return false, errReg or "Ledger error during fusion.", nil
	end

	-- Deduct cost & remove consumed creatures (reverse order to keep array indices valid!)
	data.Shards -= shardCost
	table.sort(indices, function(a, b)
		return a > b
	end)
	for _, idx in ipairs(indices) do
		local removed = table.remove(data.Creatures, idx)
		if removed then
			SecurityService.UnregisterCreatureUid(removed.Uid, player.UserId)
		end
	end

	local evolved: Types.CreatureInstance = {
		Uid = newUid,
		SpeciesId = baseSpecies,
		Stage = nextStage,
		Variant = bestVariant,
		SlotIndex = preservedSlot,
		Locked = true, -- Automatically vault-lock newly evolved creatures!
		AcquiredAt = os.time(),
		SkinId = found[1].SkinId,
	}
	table.insert(data.Creatures, evolved)
	data.Stats.TotalFusions += 1
	data.Trophies.first_fusion = true

	if data.OnboardingStep < 7 then
		data.OnboardingStep = 7
		AnalyticsWrapper.LogOnboardingStep(player, 7)
	end
	AnalyticsWrapper.LogEconomy(
		player,
		false,
		"Shards",
		shardCost,
		data.Shards,
		"Fusion",
		`Fuse_{baseSpecies}_Mk{nextStage}`
	)

	BaseService.RefreshDeployedCreatures(player.UserId)
	if callbacks.OnSound then
		callbacks.OnSound(player.UserId, "fusion_evolve")
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end

	local displayName = Creatures.GetDisplayName(baseSpecies, nextStage)
	return true, `FUSED into {displayName} (Mk.{nextStage})! Auto-locked for safety.`, evolved
end

function CreatureService.StepWildSpawns(players: { Player })
	local now = nowFn()
	-- Clean expired wild creatures
	local expired: { string } = {}
	for id, w in pairs(wildSpawns) do
		if now >= w.ExpiresAt then
			table.insert(expired, id)
		end
	end
	for _, id in ipairs(expired) do
		CreatureService.DespawnWild(id)
	end

	-- Keep the Nexus lively for first-30-second satisfaction!
	if wildCount < Constants.MAX_WILD_CREATURES then
		CreatureService.SpawnWildCreature(nil, nil)
	end

	-- Replicate lightweight TargetPos attribute only on significant motion (clients smoothly
	-- follow player.Character.PrimaryPart at full RenderStepped FPS — ZERO 4 Hz PivotTo stutter!).
	-- Auto-deposit remains 100% server-authoritative against hrp.Position.
	for _, player in ipairs(players) do
		local carried = carryingByUser[player.UserId]
		if carried and player.Character and player.Character.PrimaryPart then
			local hrp = player.Character.PrimaryPart
			if carried.TrailModel then
				local prevPos = carried.TrailModel:GetAttribute("TargetPos")
				local curPos = hrp.Position
				local movedFar = typeof(prevPos) ~= "Vector3"
					or ((curPos - (prevPos :: Vector3)).Magnitude >= 2.0)
				if movedFar then
					local prevSeq = carried.TrailModel:GetAttribute("ServerNetSeq")
					carried.TrailModel:SetAttribute("TargetPos", curPos)
					carried.TrailModel:SetAttribute(
						"ServerNetSeq",
						(if type(prevSeq) == "number" then prevSeq else 0) + 1
					)
				end
			end
			local base = BaseService.GetBase(player.UserId)
			if base then
				local padPos = (base.Anchor.CFrame * CFrame.new(0, 1.5, -14)).Position
				if (hrp.Position - padPos).Magnitude <= 9.5 then
					local ok, msg = CreatureService.TryDepositCarried(player)
					if ok and callbacks.OnToast then
						callbacks.OnToast(player.UserId, "Creature Deposited!", msg, "success")
					end
				end
			end
		end
	end
end

function CreatureService.GetWildCount(): number
	return wildCount
end

function CreatureService.GetWildSpawns(): { [string]: WildSpawn }
	return wildSpawns
end

function CreatureService.CleanupPlayer(userId: number)
	local carried = carryingByUser[userId]
	if carried and carried.TrailModel then
		carried.TrailModel:Destroy()
	end
	carryingByUser[userId] = nil
end

return CreatureService
