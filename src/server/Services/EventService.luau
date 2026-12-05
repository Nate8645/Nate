--!strict
--[[
	EventService.luau
	STEAL & SURVIVE 2027 — Viral Gameplay Engine & Dynamic Survival Events.

	Powers memorable, short-form shareable multiplayer moments:
	  • MeteorShower   — Glowing ground rings, falling meteors & Starlight Shard craters
	  • IonStorm       — Race into Dome Shields while vaults run at 2X speed
	  • GoldenSurge    — 4X Golden creature spawn rate across the Central Nexus
	  • GiantTitanWalk — Colossal 4X creature parades around the Nexus dropping shard trails
	  • SecretPortal   — Glowing vortex opens to the elevated Astral Secret Sky Island
	  • VoidBossRaid   — Cooperative server-wide Boss Fight turning rivals into allies!
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Types = require(Shared:WaitForChild("Types"))
local EventsConfig = require(Shared:WaitForChild("Config"):WaitForChild("Events"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))
local EconomyCalc = require(Shared:WaitForChild("Util"):WaitForChild("EconomyCalc"))
local CreatureModelBuilder = require(Shared:WaitForChild("Procedural"):WaitForChild("CreatureModelBuilder"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local SecurityService = require(script.Parent:WaitForChild("SecurityService"))
local BaseService = require(script.Parent:WaitForChild("BaseService"))
local CreatureService = require(script.Parent:WaitForChild("CreatureService"))
local WorldBuilder = require(script.Parent:WaitForChild("WorldBuilder"))
local AnalyticsWrapper = require(script.Parent:WaitForChild("AnalyticsServiceWrapper"))

export type EventCallbacks = {
	OnEventUpdate: ((state: Types.ActiveEventState?) -> ())?,
	OnGlobalAnnounce: ((msg: string, colorRgb: { number }) -> ())?,
	OnToast: ((userId: number, title: string, body: string, kind: string?) -> ())?,
	OnSoundAll: ((soundKey: string) -> ())?,
	OnSoundPlayer: ((userId: number, soundKey: string) -> ())?,
	OnVisualEffectAll: ((effectType: string, payload: any) -> ())?,
	OnBossPhaseChanged: ((eventId: string, phase: number, label: string) -> ())?,
	OnStateChanged: ((userId: number) -> ())?,
}

local EventService = {}

local activeEvent: Types.ActiveEventState? = nil
local eventFolder: Folder? = nil
local bossContributors: { [number]: number } = {}
local bossLastAttackAt: { [number]: number } = {}
local currentBossPhase = 1
local titanModel: Model? = nil

local RESOURCE_POOL_BY_CATEGORY: { [string]: { string } } = {
	CoopBoss = { "void_essence", "solar_amber", "frost_prism" },
	Disaster = { "solar_amber", "frost_prism", "nexus_quartz" },
	Bonus = { "nexus_quartz", "verdant_spore" },
	Portal = { "void_essence", "neon_circuit" },
	Social = { "seasonal_starlight", "nexus_quartz" },
	Seasonal = { "seasonal_starlight", "frost_prism", "verdant_spore" },
}
local titanAngle = 0
local lastSubTickAt = 0
local nextAutoEventAt = 0
local activeInstanceId: string? = nil
local instanceSeq = 0
local claimedEventRewards: { [string]: { [number]: boolean } } = {}
local claimedInstanceOrder: { string } = {}
local callbacks: EventCallbacks = {}
local nowFn: () -> number = os.clock

export type LiveEventTemplate = {
	TemplateKey: string,
	CategoryLabel: string,
	MappedEventId: string,
	SupportsGlobalSync: boolean,
	FreeToPlayOnly: boolean,
	DescriptionDE: string,
}

-- 8 extensible live-event templates ready for synchronized global LiveOps scheduling (CHF 0 / 100% F2P)
local LIVE_EVENT_TEMPLATES: { LiveEventTemplate } = {
	{
		TemplateKey = "INVASION",
		CategoryLabel = "Rift Invasion",
		MappedEventId = "CyberPortalSurge",
		SupportsGlobalSync = true,
		FreeToPlayOnly = true,
		DescriptionDE = "Kooperative Portal-Invasion mit beschleunigten Wild-Spawns.",
	},
	{
		TemplateKey = "METEOR_SHOWER",
		CategoryLabel = "Meteor Shower",
		MappedEventId = "MeteorShower",
		SupportsGlobalSync = true,
		FreeToPlayOnly = true,
		DescriptionDE = "Kometenregen liefert gratis Starlight Shards & Schutzschild-Bonus.",
	},
	{
		TemplateKey = "RARE_SPAWN_SURGE",
		CategoryLabel = "Rare Spawn Wave",
		MappedEventId = "GoldenSpawnWave",
		SupportsGlobalSync = true,
		FreeToPlayOnly = true,
		DescriptionDE = "Erhöhte Chance auf seltene Kreaturen & Mutationen für alle Spieler.",
	},
	{
		TemplateKey = "COOP_BOSS",
		CategoryLabel = "Co-op World Boss",
		MappedEventId = "BossTitan",
		SupportsGlobalSync = true,
		FreeToPlayOnly = true,
		DescriptionDE = "Gemeinsamer 3-Phasen-Titan-Bosskampf mit anteiliger Belohnung.",
	},
	{
		TemplateKey = "TREASURE_HUNT",
		CategoryLabel = "Relic Treasure Hunt",
		MappedEventId = "GiantTitanWalk",
		SupportsGlobalSync = true,
		FreeToPlayOnly = true,
		DescriptionDE = "Schatz- & Reliktjagd rund um den zentralen Nexus-Ring.",
	},
	{
		TemplateKey = "WEEKEND_CHALLENGE",
		CategoryLabel = "Weekend Challenge",
		MappedEventId = "DoubleIncomeRush",
		SupportsGlobalSync = true,
		FreeToPlayOnly = true,
		DescriptionDE = "Wochenend-Energie-Rush mit fairem 2×-Fortschritt für alle.",
	},
	{
		TemplateKey = "SEASONAL_FESTIVAL",
		CategoryLabel = "Seasonal Festival",
		MappedEventId = "AuroraFestival",
		SupportsGlobalSync = true,
		FreeToPlayOnly = true,
		DescriptionDE = "Saisonales Lichtfestival mit kostenlosen Sternenstaub-Ressourcen.",
	},
	{
		TemplateKey = "COMMUNITY_MILESTONE",
		CategoryLabel = "Community Milestone",
		MappedEventId = "RiftStorm",
		SupportsGlobalSync = true,
		FreeToPlayOnly = true,
		DescriptionDE = "Globales 64..2048-Shard-Gemeinschaftsziel über alle Server hinweg.",
	},
}

--- Computes a deterministic instance ID so synchronized servers & restarts never double-reward the same event!
function EventService.ComputeDeterministicEventInstanceId(
	eventId: string,
	unixTimestamp: number?,
	bucketSeconds: number?
): string
	local bSec = math.max(10, math.floor(bucketSeconds or 120))
	local ts = math.floor(unixTimestamp or os.time())
	local bucket = math.floor(ts / bSec)
	return `evt_{eventId}_{bucket}`
end

function EventService.GetActiveInstanceId(): string?
	if activeEvent and not activeInstanceId then
		instanceSeq += 1
		activeInstanceId = `evt_{activeEvent.Id}_{math.floor(nowFn())}_{instanceSeq}`
	end
	return activeInstanceId
end

function EventService.SetActiveInstanceIdForSync(instanceId: string)
	if type(instanceId) == "string" and #instanceId > 0 then
		activeInstanceId = instanceId
	end
end

function EventService.TryClaimEventRewardSlot(instanceId: string, userId: number): boolean
	if type(instanceId) ~= "string" or #instanceId == 0 then
		return false
	end
	local bucket = claimedEventRewards[instanceId]
	if not bucket then
		bucket = {}
		claimedEventRewards[instanceId] = bucket
		table.insert(claimedInstanceOrder, instanceId)
		if #claimedInstanceOrder > 128 then
			local oldest = table.remove(claimedInstanceOrder, 1)
			if oldest then
				claimedEventRewards[oldest] = nil
			end
		end
	end
	if bucket[userId] then
		return false
	end
	bucket[userId] = true
	return true
end

function EventService.GetLiveEventTemplates(): { LiveEventTemplate }
	return LIVE_EVENT_TEMPLATES
end

function EventService.GetServerSyncedNow(): number
	return os.time()
end

function EventService.Init(cbs: EventCallbacks?)
	callbacks = cbs or {}
	local existing = workspace:FindFirstChild("SS27_Events")
	if existing then
		existing:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "SS27_Events"
	f.Parent = workspace
	eventFolder = f
	nextAutoEventAt = nowFn() + 55 -- First exciting viral event happens inside minute 1!
end

function EventService.SetClockForTesting(fn: (() -> number)?)
	nowFn = fn or os.clock
end

function EventService.ResetForTesting()
	if eventFolder then
		eventFolder:ClearAllChildren()
	end
	activeEvent = nil
	activeInstanceId = nil
	instanceSeq = 0
	table.clear(claimedEventRewards)
	table.clear(claimedInstanceOrder)
	titanModel = nil
	titanAngle = 0
	table.clear(bossContributors)
	table.clear(bossLastAttackAt)
	nowFn = os.clock
end

function EventService.GetActiveEvent(): Types.ActiveEventState?
	return activeEvent
end

function EventService.GetActiveEventId(): string?
	return if activeEvent then activeEvent.Id else nil
end

local function spawnShardPickup(pos: Vector3, shardAmount: number)
	if not eventFolder then
		return
	end
	local p = Instance.new("Part")
	p.Name = "StarlightShard"
	p.Size = Vector3.new(2.0, 2.8, 2.0)
	p.CFrame = CFrame.new(pos + Vector3.new(0, 2.4, 0))
		* CFrame.Angles(math.rad(28), math.random() * 6, math.rad(28))
	p.Color = Color3.fromRGB(118, 248, 255)
	p.Material = Enum.Material.Neon
	p.Anchored = true
	p.CanCollide = false
	p:SetAttribute("BaseY", pos.Y + 2.4)
	p:SetAttribute("PhaseOffset", math.random() * 6.28)
	CollectionService:AddTag(p, Constants.TAG_FLOATING_CRYSTAL)
	CollectionService:AddTag(p, Constants.TAG_SHARD_PICKUP)
	p.Parent = eventFolder

	local claimed = false
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = `Grab +{shardAmount} Shards`
	prompt.ObjectText = "Starlight Shard"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.Parent = p
	prompt.Triggered:Connect(function(player: Player)
		if claimed then
			return
		end
		claimed = true
		p:Destroy()
		local data = DataService.GetData(player.UserId)
		if data then
			data.Shards = MathUtil.SafeAdd(data.Shards, shardAmount)
			AnalyticsWrapper.LogEconomy(
				player,
				true,
				"Shards",
				shardAmount,
				data.Shards,
				"Event",
				"ShardPickup"
			)
			if callbacks.OnSoundPlayer then
				callbacks.OnSoundPlayer(player.UserId, "collect_shard")
			end
			if callbacks.OnStateChanged then
				callbacks.OnStateChanged(player.UserId)
			end
		end
	end)

	-- Auto cleanup after 28s so world stays fast
	task.delay(28, function()
		if p.Parent then
			p:Destroy()
		end
	end)
end

local function spawnMeteorImpact()
	if not eventFolder then
		return
	end
	local ang = math.random() * math.pi * 2
	local r = math.random() * 72
	-- Raised cleanly above highest Nexus tier (topY = 1.40) so meteor rings NEVER Z-fight ground slabs!
	local impactPos = Vector3.new(math.cos(ang) * r, 1.65, math.sin(ang) * r)

	-- Warning ring (clear visual telegraph for skill-based dodging!)
	local ring = Instance.new("Part")
	ring.Name = "MeteorWarning"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.35, 16, 16)
	ring.CFrame = CFrame.new(impactPos) * CFrame.Angles(0, 0, math.rad(90))
	ring.Color = Color3.fromRGB(255, 78, 58)
	ring.Material = if Constants.DEFAULT_PULSING_NEON_ENABLED
		then Enum.Material.Neon
		else Enum.Material.SmoothPlastic
	ring.Transparency = 0.35
	ring.CastShadow = false
	ring.Anchored = true
	ring.CanCollide = false
	ring.Parent = eventFolder

	task.delay(1.8, function()
		if ring.Parent then
			ring:Destroy()
		end
		if callbacks.OnSoundAll then
			callbacks.OnSoundAll("meteor_impact")
		end
		if callbacks.OnVisualEffectAll then
			callbacks.OnVisualEffectAll("MeteorBurst", { X = impactPos.X, Y = impactPos.Y, Z = impactPos.Z })
		end
		-- Gentle non-lethal pushback (funny physics moment, never frustrating insta-death!)
		for _, player in ipairs(Players:GetPlayers()) do
			local pos = SecurityService.GetCharacterPosition(player)
			if pos and (pos - impactPos).Magnitude <= 10 then
				local base = BaseService.GetBase(player.UserId)
				local protected = base ~= nil
					and BaseService.IsShieldActive(player.UserId)
					and (pos - base.Anchor.CFrame.Position).Magnitude < 34
				if not protected and player.Character then
					local hum = player.Character:FindFirstChildOfClass("Humanoid")
					local hrp = player.Character:FindFirstChild("HumanoidRootPart")
					if hum and hrp and hrp:IsA("BasePart") then
						SecurityService.GrantTeleportGrace(player.UserId, 1.5)
						local dir = (pos - impactPos + Vector3.new(0, 8, 0)).Unit
						hrp.AssemblyLinearVelocity = dir * 48
					end
				end
			end
		end
		spawnShardPickup(impactPos, 3)
	end)
end

local function spawnSecretPortalVisual()
	if not eventFolder then
		return
	end
	local pos = WorldBuilder.GetPortalAnchor()
	local portal = Instance.new("Part")
	portal.Name = "AstralRiftPortal"
	portal.Shape = Enum.PartType.Cylinder
	portal.Size = Vector3.new(1.4, 14, 14)
	portal.CFrame = CFrame.new(pos + Vector3.new(0, 6, 0)) * CFrame.Angles(0, math.rad(90), 0)
	portal.Color = Color3.fromRGB(118, 255, 246)
	portal.Material = Enum.Material.Neon
	portal.Transparency = 0.12
	portal.Anchored = true
	portal.CanCollide = false
	CollectionService:AddTag(portal, Constants.TAG_SECRET_PORTAL)
	portal.Parent = eventFolder

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Enter Secret Sky Island!"
	prompt.ObjectText = "Astral Rift Portal"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 14
	prompt.Parent = portal
	prompt.Triggered:Connect(function(player: Player)
		local char = player.Character
		if not char then
			return
		end
		local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
		if hrp and hrp:IsA("BasePart") then
			local dest = WorldBuilder.GetSecretIslandSpawn()
			pcall(function()
				local reqFn = (player :: any).RequestStreamAroundAsync
				if type(reqFn) == "function" then
					reqFn(player, dest)
				end
				local anyHrp: any = hrp
				anyHrp.AssemblyLinearVelocity = Vector3.zero
				anyHrp.AssemblyAngularVelocity = Vector3.zero
			end)
			SecurityService.GrantTeleportGrace(player.UserId, 2.5)
			char:PivotTo(CFrame.new(dest))
			if callbacks.OnToast then
				callbacks.OnToast(
					player.UserId,
					"SECRET WORLD!",
					"Boosted Mythic, Divine & SECRET creature spawns!",
					"gold"
				)
			end
		end
	end)

	-- Spawn 3 high-excitement creatures right on the Secret Island!
	for _ = 1, 3 do
		CreatureService.SpawnWildCreature("AstralSecret", nil)
	end
end

local function spawnVoidBossVisual(maxHp: number)
	if not eventFolder then
		return
	end
	local center = WorldBuilder.GetBossAnchor()
	local boss = CreatureModelBuilder.Build("rift_paradox", CFrame.new(center), {
		Stage = 3,
		Variant = "Radiant",
		ScaleMultiplier = 3.2,
		ShowBillboard = false,
	})
	boss.Name = "VoidTitanBoss"
	boss:SetAttribute("BaseY", center.Y)
	boss:SetAttribute("AnchorPos", center)
	boss:SetAttribute("WanderRadius", 0)
	boss:SetAttribute("BossPhase", 1)
	boss:SetAttribute("PhaseOffset", 0)
	CollectionService:AddTag(boss, Constants.TAG_BOSS_ENTITY)
	boss.Parent = eventFolder

	-- 4 glowing Co-op Charge Prisms around the Nexus floor players can tap to blast the Boss!
	for i = 1, 4 do
		local ang = (i / 4) * math.pi * 2
		local pPos = Vector3.new(math.cos(ang) * 24, 3.2, math.sin(ang) * 24)
		local prism = Instance.new("Part")
		prism.Name = `BossChargePrism_{i}`
		prism.Size = Vector3.new(3.6, 6.2, 3.6)
		prism.CFrame = CFrame.new(pPos)
		prism.Color = Color3.fromRGB(255, 208, 64)
		prism.Material = Enum.Material.Neon
		prism.Anchored = true
		prism.CanCollide = true
		prism.Parent = eventFolder

		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Fire Energy Beam!"
		prompt.ObjectText = `Co-op Prism ({maxHp} HP Boss)`
		prompt.HoldDuration = 0.25
		prompt.MaxActivationDistance = 12
		prompt.Parent = prism
		prompt.Triggered:Connect(function(player: Player)
			EventService.AttackBoss(player)
		end)
	end
end

function EventService.PickRandomEventId(roll01: number?): string
	local entries: { MathUtil.WeightedEntry<string> } = {}
	for _, id in ipairs(EventsConfig.Order) do
		local def = EventsConfig.ById[id]
		table.insert(entries, { Item = id, Weight = def.Weight })
	end
	return MathUtil.PickWeighted(entries, roll01) or "GoldenSurge"
end

function EventService.StartEvent(eventId: string, hostName: string?): (boolean, string)
	local def = EventsConfig.ById[eventId]
	if not def then
		return false, `Unknown event: {eventId}`
	end
	if activeEvent ~= nil then
		return false, `Another event ({activeEvent.Name}) is currently active.`
	end

	if eventFolder then
		eventFolder:ClearAllChildren()
	end
	table.clear(bossContributors)
	table.clear(bossLastAttackAt)
	titanModel = nil

	local now = nowFn()
	local playerCount = math.max(1, #Players:GetPlayers())
	local bossMaxHp = if def.Category == "CoopBoss" then 600 + playerCount * 450 else nil

	activeEvent = {
		Id = def.Id,
		Name = if hostName then `{def.Name} (Hosted by {hostName}!)` else def.Name,
		Description = def.Subtitle,
		StartedAt = now,
		EndsAt = now + def.DurationSeconds,
		BossHealth = bossMaxHp,
		BossMaxHealth = bossMaxHp,
		Color = def.Color,
	}
	lastSubTickAt = now

	if eventId == "SecretPortal" then
		spawnSecretPortalVisual()
	elseif def.Category == "CoopBoss" and bossMaxHp then
		currentBossPhase = 1
		spawnVoidBossVisual(bossMaxHp)
		if callbacks.OnBossPhaseChanged then
			callbacks.OnBossPhaseChanged(eventId, 1, "PHASE 1: AWAKENED")
		end
	elseif eventId == "GiantTitanWalk" then
		local m = CreatureModelBuilder.Build("solaris_phoenix", CFrame.new(38, 12, 0), {
			Stage = 3,
			Variant = "Golden",
			ScaleMultiplier = 3.0,
			ShowBillboard = true,
			ShowIncomeText = "TITAN PARADE!",
		})
		m.Name = "GiantTitanParade"
		m:SetAttribute("TitanRadius", 38)
		m:SetAttribute("TitanSpeed", 0.42)
		m:SetAttribute("TitanHeight", 10)
		m:SetAttribute("TitanAngle", 0)
		m:SetAttribute("TargetPos", Vector3.new(38, 10, 0))
		m:SetAttribute("AnimState", "flying")
		m:SetAttribute("ServerNetSeq", 1)
		CollectionService:AddTag(m, Constants.TAG_TITAN_CREATURE)
		if eventFolder then
			m.Parent = eventFolder
		end
		titanModel = m
		titanAngle = 0
	elseif eventId == "GoldenSurge" then
		-- Immediately spawn 2 bonus creatures so excitement begins frame 1!
		CreatureService.SpawnWildCreature("Nexus", nil)
		CreatureService.SpawnWildCreature("Nexus", nil)
	end

	if callbacks.OnGlobalAnnounce then
		callbacks.OnGlobalAnnounce(`🌟 EVENT STARTED: {activeEvent.Name} — {def.Subtitle}`, def.Color)
	end
	if callbacks.OnSoundAll then
		callbacks.OnSoundAll("rare_spawn")
	end
	if callbacks.OnEventUpdate then
		callbacks.OnEventUpdate(activeEvent)
	end

	return true, `Started event {def.Name}!`
end

function EventService.GetBossPhase(): number
	return currentBossPhase
end

function EventService.AttackBoss(player: Player): (boolean, number, boolean)
	if not activeEvent then
		return false, 0, false
	end
	local def = EventsConfig.ById[activeEvent.Id]
	if not def or def.Category ~= "CoopBoss" then
		return false, 0, false
	end
	local hp = activeEvent.BossHealth or 0
	local maxHp = activeEvent.BossMaxHealth or 1
	if hp <= 0 then
		return false, 0, false
	end

	local now = nowFn()
	local prev = bossLastAttackAt[player.UserId]
	if prev and (now - prev) < 0.45 then
		return false, 0, false
	end
	bossLastAttackAt[player.UserId] = now

	local data = DataService.GetData(player.UserId)
	local dmgBonus = if data then EconomyCalc.ComputeActiveAbilities(data.Creatures).BossDamageBonus else 0
	local prestigeBonus = if data then data.Prestige * 0.2 else 0
	local damage = math.floor(65 * (1 + dmgBonus + prestigeBonus))

	local newHp = math.max(0, hp - damage)
	activeEvent.BossHealth = newHp
	bossContributors[player.UserId] = (bossContributors[player.UserId] or 0) + damage

	-- Multi-phase dramatic boss telegraph transitions (Phase 2 @ <=50%, Phase 3 @ <=25%)
	local hpRatio = newHp / math.max(1, maxHp)
	if newHp > 0 and hpRatio <= 0.25 and currentBossPhase < 3 then
		currentBossPhase = 3
		local bossInst = if eventFolder then eventFolder:FindFirstChild("VoidTitanBoss") else nil
		if bossInst then
			bossInst:SetAttribute("BossPhase", 3)
		end
		if callbacks.OnBossPhaseChanged then
			callbacks.OnBossPhaseChanged(activeEvent.Id, 3, "PHASE 3: SUPERNOVA!")
		end
		if callbacks.OnGlobalAnnounce then
			callbacks.OnGlobalAnnounce(
				`🔥 {activeEvent.Name} entered PHASE 3: SUPERNOVA! Finish it together!`,
				{ 255, 86, 118 }
			)
		end
		if callbacks.OnVisualEffectAll then
			callbacks.OnVisualEffectAll("BossPhaseShift", { Phase = 3, EventId = activeEvent.Id })
		end
	elseif newHp > 0 and hpRatio <= 0.50 and currentBossPhase < 2 then
		currentBossPhase = 2
		local bossInst = if eventFolder then eventFolder:FindFirstChild("VoidTitanBoss") else nil
		if bossInst then
			bossInst:SetAttribute("BossPhase", 2)
		end
		if callbacks.OnBossPhaseChanged then
			callbacks.OnBossPhaseChanged(activeEvent.Id, 2, "PHASE 2: OVERCHARGED!")
		end
		if callbacks.OnGlobalAnnounce then
			callbacks.OnGlobalAnnounce(
				`⚡ {activeEvent.Name} entered PHASE 2: OVERCHARGED!`,
				{ 255, 198, 64 }
			)
		end
		if callbacks.OnVisualEffectAll then
			callbacks.OnVisualEffectAll("BossPhaseShift", { Phase = 2, EventId = activeEvent.Id })
		end
	end

	if callbacks.OnEventUpdate then
		callbacks.OnEventUpdate(activeEvent)
	end
	if callbacks.OnVisualEffectAll then
		callbacks.OnVisualEffectAll(
			"BossHit",
			{ UserId = player.UserId, Damage = damage, Phase = currentBossPhase }
		)
	end

	if newHp <= 0 then
		EventService.EndEvent(true)
		return true, damage, true
	end
	return true, damage, false
end

function EventService.EndEvent(bossDefeated: boolean?)
	local current = activeEvent
	if not current then
		return
	end
	local def = EventsConfig.ById[current.Id]
	activeEvent = nil
	titanModel = nil

	if eventFolder then
		eventFolder:ClearAllChildren()
	end

	-- Safely return anyone still on Secret Sky Island to Nexus plaza!
	if current.Id == "SecretPortal" then
		for _, player in ipairs(Players:GetPlayers()) do
			local pos = SecurityService.GetCharacterPosition(player)
			if pos and pos.Y > Constants.SECRET_ISLAND_HEIGHT - 20 then
				local char = player.Character
				local hrp = if char
					then (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
					else nil
				if char and hrp and hrp:IsA("BasePart") then
					pcall(function()
						local anyHrp: any = hrp
						anyHrp.AssemblyLinearVelocity = Vector3.zero
						anyHrp.AssemblyAngularVelocity = Vector3.zero
					end)
					SecurityService.GrantTeleportGrace(player.UserId, 2.5)
					char:PivotTo(WorldBuilder.GetSafeSpawnCFrame())
				end
			end
		end
	end

	-- Distribute cooperative rewards (with v2.2.0-rc1 duplicate-reward guard per deterministic event instance!)
	local instanceId = EventService.GetActiveInstanceId()
	if def then
		for _, player in ipairs(Players:GetPlayers()) do
			local data = DataService.GetData(player.UserId)
			if data then
				local shouldReward = true
				if def.Category == "CoopBoss" then
					shouldReward = bossDefeated == true and (bossContributors[player.UserId] or 0) > 0
				end
				if
					shouldReward
					and instanceId
					and not EventService.TryClaimEventRewardSlot(instanceId, player.UserId)
				then
					shouldReward = false
				end

				if shouldReward then
					local abilities = EconomyCalc.ComputeActiveAbilities(data.Creatures)
					local shardMult = if def.Category == "Disaster" then 1 + abilities.MeteorShardBonus else 1
					local shards = math.max(1, math.floor(def.ShardRewardOnSurvive * shardMult))
					local energy =
						math.floor(def.EnergyRewardBase * EconomyCalc.GetPrestigeMultiplier(data.Prestige))

					data.Shards = MathUtil.SafeAdd(data.Shards, shards)
					data.Energy = MathUtil.SafeAdd(data.Energy, energy)
					data.Stats.TotalEnergyEarned = MathUtil.SafeAdd(data.Stats.TotalEnergyEarned, energy)
					data.Stats.TotalEventsSurvived += 1

					-- Grant deterministic free world crafting resources on every event victory!
					local resPool = RESOURCE_POOL_BY_CATEGORY[def.Category] or { "nexus_quartz" }
					local resId = resPool[((data.Stats.TotalEventsSurvived - 1) % #resPool) + 1]
					local resAmt = if bossDefeated and def.Category == "CoopBoss" then 3 else 1
					if type(data.Resources) == "table" then
						data.Resources[resId] = (data.Resources[resId] or 0) + resAmt
					end

					if bossDefeated and def.Category == "CoopBoss" then
						data.Stats.TotalBossesDefeated += 1
						data.Trophies.boss_slayer = true
					end
					if data.OnboardingStep < 7 then
						data.OnboardingStep = 7
						AnalyticsWrapper.LogOnboardingStep(player, 7)
					end
					AnalyticsWrapper.LogEconomy(
						player,
						true,
						"Shards",
						shards,
						data.Shards,
						"Event",
						`Complete_{def.Id}`
					)
					if callbacks.OnToast then
						local title = if bossDefeated
							then `{string.upper(def.Name)} DEFEATED!`
							else `{def.Name} SURVIVED!`
						callbacks.OnToast(
							player.UserId,
							title,
							`Earned +{MathUtil.FormatCompact(energy)} Energy, +{shards} Shards & +{resAmt} {resId}!`,
							"gold"
						)
					end
					if callbacks.OnStateChanged then
						callbacks.OnStateChanged(player.UserId)
					end
				end
			end
		end
	end

	if callbacks.OnGlobalAnnounce and def then
		local summary = if def.Category == "CoopBoss"
			then (if bossDefeated
				then "🏆 TEAM VICTORY! The Void Titan was shattered!"
				else "The Void Titan retreated into the Rift...")
			else `✅ {def.Name} finished! Survival rewards delivered.`
		callbacks.OnGlobalAnnounce(summary, def.Color)
	end
	if callbacks.OnEventUpdate then
		callbacks.OnEventUpdate(nil)
	end

	activeInstanceId = nil
	nextAutoEventAt = nowFn() + math.random(Constants.EVENT_INTERVAL_MIN, Constants.EVENT_INTERVAL_MAX)
end

function EventService.ClaimEasterEgg(
	player: Player,
	eggId: string,
	shardReward: number,
	eggName: string
): (boolean, string)
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile loading..."
	end
	if data.EasterEggs[eggId] then
		return false, `You already found {eggName}!`
	end
	data.EasterEggs[eggId] = true
	data.Shards = MathUtil.SafeAdd(data.Shards, shardReward)

	local foundCount = 0
	for _, flag in pairs(data.EasterEggs) do
		if flag then
			foundCount += 1
		end
	end
	if foundCount >= #EventsConfig.EasterEggs then
		data.Trophies.egg_hunter = true
		BaseService.RebuildBaseVisual(player.UserId)
	end

	AnalyticsWrapper.LogEconomy(player, true, "Shards", shardReward, data.Shards, "EasterEgg", eggId)
	if callbacks.OnSoundPlayer then
		callbacks.OnSoundPlayer(player.UserId, "prestige_ascend")
	end
	if callbacks.OnToast then
		callbacks.OnToast(
			player.UserId,
			`SECRET RELIC FOUND! ({foundCount}/{#EventsConfig.EasterEggs})`,
			`{eggName}: +{shardReward} Starlight Shards!`,
			"gold"
		)
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	return true, `Found {eggName}! +{shardReward} Shards!`
end

function EventService.Step(dt: number)
	local now = nowFn()
	if not activeEvent then
		if now >= nextAutoEventAt and #Players:GetPlayers() > 0 then
			EventService.StartEvent(EventService.PickRandomEventId())
		end
		return
	end

	if now >= activeEvent.EndsAt then
		EventService.EndEvent(false)
		return
	end

	if activeEvent.Id == "MeteorShower" and (now - lastSubTickAt) >= 2.2 then
		lastSubTickAt = now
		spawnMeteorImpact()
	elseif activeEvent.Id == "GiantTitanWalk" and titanModel then
		titanAngle += dt * 0.42
		local tx = math.cos(titanAngle) * 38
		local tz = math.sin(titanAngle) * 38
		-- Replicate tiny scalar path attributes instead of 4 Hz 35-part PivotTo flood!
		-- Clients interpolate & smoothly clamp-extrapolate at full RenderStepped FPS.
		local prevSeq = titanModel:GetAttribute("ServerNetSeq")
		titanModel:SetAttribute("TitanAngle", titanAngle)
		titanModel:SetAttribute("TargetPos", Vector3.new(tx, 10, tz))
		titanModel:SetAttribute("ServerNetSeq", (if type(prevSeq) == "number" then prevSeq else 0) + 1)
		if (now - lastSubTickAt) >= 3.2 then
			lastSubTickAt = now
			spawnShardPickup(Vector3.new(tx, 0.9, tz), 2)
		end
	end
end

function EventService.CleanupPlayer(userId: number)
	bossLastAttackAt[userId] = nil
end

return EventService
