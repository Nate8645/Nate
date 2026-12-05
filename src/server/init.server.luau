--!strict
--[[
	init.server.luau
	STEAL & SURVIVE 2027 — Authoritative Server Bootstrap & Orchestrator.

	Startup lifecycle:
	  1. Provision ReplicatedStorage RemoteEvents
	  2. Initialize DataService (ProfileStore session locking), Leaderstats, World
	  3. Initialize Base, Creature, Raid, Event & Monetization services
	  4. Bind strictly validated & rate-limited RemoteEvent handlers
	  5. Handle PlayerAdded / PlayerRemoving & existing early players
	  6. Start deterministic simulation loops + BindToClose graceful flush
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Types = require(Shared:WaitForChild("Types"))
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))
local Sanitizer = require(Shared:WaitForChild("Util"):WaitForChild("Sanitizer"))
local EconomyCalc = require(Shared:WaitForChild("Util"):WaitForChild("EconomyCalc"))
local BudgetTracker = require(Shared:WaitForChild("Util"):WaitForChild("BudgetTracker"))
local Seasons = require(Shared:WaitForChild("Config"):WaitForChild("Seasons"))
local Worlds = require(Shared:WaitForChild("Config"):WaitForChild("Worlds"))
local Localization = require(Shared:WaitForChild("Config"):WaitForChild("Localization"))

local Services = script:WaitForChild("Services")
local AuditLogService = require(Services:WaitForChild("AuditLogService"))
local RevenueAnalyticsService = require(Services:WaitForChild("RevenueAnalyticsService"))
local RetentionService = require(Services:WaitForChild("RetentionService"))
local HighlightService = require(Services:WaitForChild("HighlightService"))
local _LiveEventCampaignService = require(Services:WaitForChild("LiveEventCampaignService"))
local SecurityService = require(Services:WaitForChild("SecurityService"))
local DataService = require(Services:WaitForChild("DataService"))
local AnalyticsWrapper = require(Services:WaitForChild("AnalyticsServiceWrapper"))
local LeaderstatsService = require(Services:WaitForChild("LeaderstatsService"))
local FeedbackService = require(Services:WaitForChild("FeedbackService"))
local CrossServerService = require(Services:WaitForChild("CrossServerService"))
local MatchmakingService = require(Services:WaitForChild("MatchmakingService"))
local LiveOpsService = require(Services:WaitForChild("LiveOpsService"))
local CraftingService = require(Services:WaitForChild("CraftingService"))
local ClanService = require(Services:WaitForChild("ClanService"))
local WorldBuilder = require(Services:WaitForChild("WorldBuilder"))
local BaseService = require(Services:WaitForChild("BaseService"))
local CreatureService = require(Services:WaitForChild("CreatureService"))
local RaidService = require(Services:WaitForChild("RaidService"))
local EventService = require(Services:WaitForChild("EventService"))
local MonetizationService = require(Services:WaitForChild("MonetizationService"))
local QuestService = require(Services:WaitForChild("QuestService"))
local EconomyLedgerService = require(Services:WaitForChild("EconomyLedgerService"))
local SocialService = require(Services:WaitForChild("SocialService"))
local ServerHealthService = require(Services:WaitForChild("ServerHealthService"))

local WEATHER_CYCLE = { "ClearAurora", "SunbeamHaze", "AuroraSnow", "PrismSpores", "Starfall" }
local activeWeather = "ClearAurora"
local bootStartedAt = os.clock()
local isWorldReady = false
local bootFailedSteps: { string } = {}
local lastVoidRescueAt: { [number]: number } = {}

local function bootStep(stepName: string, fn: () -> (), isCritical: boolean?): boolean
	local t0 = os.clock()
	print(`[SS27 Boot] [START] {stepName}`)
	local ok, err = pcall(fn)
	local elapsedMs = math.floor((os.clock() - t0) * 1000 + 0.5)
	if ok then
		print(`[SS27 Boot] [OK]    {stepName} ({elapsedMs} ms)`)
		return true
	end
	table.insert(bootFailedSteps, stepName)
	warn(`[SS27 Boot] [ERROR] {stepName} ({elapsedMs} ms): {tostring(err)}`)
	if isCritical then
		warn(`[SS27 Boot] Critical step '{stepName}' failed — emergency fallback guards stay active.`)
	end
	return false
end

--- Hold any player who joins before WorldBuilder finishes safely on the embedded starter floor
local function holdEarlyCharacterOnSafePad(char: Model)
	if isWorldReady then
		return
	end
	local hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
	if hrp and hrp:IsA("BasePart") and not isWorldReady then
		pcall(function()
			hrp.Anchored = true
			local anyHrp: any = hrp
			anyHrp.AssemblyLinearVelocity = Vector3.zero
			anyHrp.AssemblyAngularVelocity = Vector3.zero
		end)
		char:PivotTo(WorldBuilder.GetSafeSpawnCFrame())
		local waitStart = os.clock()
		while not isWorldReady and (os.clock() - waitStart) < 15 do
			task.wait(0.05)
		end
		if hrp.Parent then
			pcall(function()
				hrp.Anchored = false
			end)
		end
	end
end

local function ensureEmergencyFloorIfMissing()
	local hasStarter = workspace:FindFirstChild("SS27_StarterSafeZone") ~= nil
	local worldFolder = workspace:FindFirstChild("SS27_World")
	local hasNexus = worldFolder ~= nil and worldFolder:FindFirstChild("CentralNexus") ~= nil
	if hasStarter or hasNexus then
		return
	end
	warn("[SS27 Boot] Emergency floor triggered: no starter floor or CentralNexus found in Workspace!")
	local fallback = Instance.new("Model")
	fallback.Name = "SS27_EmergencySafeZone"
	fallback.Parent = workspace

	local floor = Instance.new("Part")
	floor.Name = "EmergencyFloor"
	floor.Size = Vector3.new(420, 12, 420)
	floor.CFrame = CFrame.new(0, -6, 0)
	floor.Anchored = true
	floor.CanCollide = true
	floor.Color = Color3.fromRGB(22, 28, 48)
	floor.Material = Enum.Material.Slate
	floor.Parent = fallback

	local spawnLoc = Instance.new("SpawnLocation")
	spawnLoc.Name = "EmergencySpawn"
	spawnLoc.Size = Vector3.new(12, 1, 12)
	spawnLoc.CFrame = CFrame.new(0, 0.5, 34)
	spawnLoc.Anchored = true
	spawnLoc.CanCollide = true
	spawnLoc.Neutral = true
	spawnLoc.Enabled = true
	spawnLoc.Duration = 0
	spawnLoc.Color = Color3.fromRGB(38, 218, 255)
	spawnLoc.Material = Enum.Material.Neon
	spawnLoc.Parent = fallback
end

local serverIdentity = MatchmakingService.DetectServerIdentity(Constants.MAX_PLAYERS_PER_SERVER)

print(
	`[SS27 Server] Booting {Constants.GAME_NAME} v{Constants.GAME_VERSION} (PlaceId={tostring(
		(game :: any).PlaceId or 0
	)}, Type={serverIdentity.ServerType}, Region={serverIdentity.Region})...`
)

-- Immediately verify a solid safety floor exists even BEFORE services initialize
ensureEmergencyFloorIfMissing()

-- Hold any early-spawned player character safely on the starter pad until WorldBuilder completes
local earlyHoldConn = Players.PlayerAdded:Connect(function(p: Player)
	if isWorldReady then
		return
	end
	if p.Character then
		task.spawn(holdEarlyCharacterOnSafePad, p.Character)
	end
	p.CharacterAdded:Connect(function(c: Model)
		if not isWorldReady then
			task.spawn(holdEarlyCharacterOnSafePad, c)
		end
	end)
end)
for _, p in ipairs(Players:GetPlayers()) do
	if p.Character and not isWorldReady then
		task.spawn(holdEarlyCharacterOnSafePad, p.Character)
	end
end

-- 1. Provision Remotes
bootStep("Remotes.EnsureServerRemotes", function()
	Remotes.EnsureServerRemotes()
end, true)
local evStateSync = Remotes.GetServerEvent(Remotes.Names.StateSync)
local evToast = Remotes.GetServerEvent(Remotes.Names.Toast)
local evSound = Remotes.GetServerEvent(Remotes.Names.SoundEvent)
local evVfx = Remotes.GetServerEvent(Remotes.Names.VisualEffect)
local evRaidAlert = Remotes.GetServerEvent(Remotes.Names.RaidAlert)
local evEventUpdate = Remotes.GetServerEvent(Remotes.Names.EventUpdate)
local evGlobalAnnounce = Remotes.GetServerEvent(Remotes.Names.GlobalAnnouncement)
local evCelebration = Remotes.GetServerEvent(Remotes.Names.Celebration)
local evMissionUpdate = Remotes.GetServerEvent(Remotes.Names.ServerMissionUpdate)

local function sendCelebration(userId: number, title: string, subtitle: string, colorRgb: { number })
	local player = Players:GetPlayerByUserId(userId)
	if player then
		evCelebration:FireClient(player, title, subtitle, colorRgb)
	end
end

-- Per-player dash cooldown tracker
local dashCooldownUntil: { [number]: number } = {}
local dashBoostUntil: { [number]: number } = {}

local function sendToast(userId: number, title: string, body: string, kind: string?)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		evToast:FireClient(player, title, body, kind or "info")
	end
end

local function sendSound(userId: number, soundKey: string)
	local player = Players:GetPlayerByUserId(userId)
	if player then
		evSound:FireClient(player, soundKey)
	end
end

local function refreshWalkSpeed(player: Player)
	local char = player.Character
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	local data = DataService.GetData(player.UserId)
	if not data then
		hum.WalkSpeed = Constants.BASE_WALK_SPEED
		return
	end
	local base = EconomyCalc.ComputeWalkSpeed(
		data,
		CreatureService.IsCarrying(player.UserId),
		RaidService.IsCarryingLoot(player.UserId)
	)
	local dashExtra = if (dashBoostUntil[player.UserId] or 0) > os.clock()
		then Constants.DASH_SPEED_BOOST
		else 0
	hum.WalkSpeed = base + dashExtra
end

local function buildStateSnapshot(player: Player): Types.ClientStateSnapshot?
	local data = DataService.GetData(player.UserId)
	if not data then
		return nil
	end
	local base = BaseService.GetBase(player.UserId)
	local activeEvt = EventService.GetActiveEvent()
	local carryText = RaidService.GetCarryLabel(player.UserId) or CreatureService.GetCarryLabel(player.UserId)

	local friendCount = QuestService.GetFriendCount(player.UserId)
	local hypeActive = QuestService.IsServerHypeActive()
	local season = Seasons.GetCurrent()
	local clan = ClanService.GetClanForUser(player.UserId)
	local paidCooldown, paidUsed = MonetizationService.GetPaidEventStatus(player.UserId)
	local activeTrials = MonetizationService.GetActiveTrials(player.UserId)
	local pvpCount = 0
	for _, p in ipairs(Players:GetPlayers()) do
		local pd = DataService.GetData(p.UserId)
		if pd and pd.Settings and pd.Settings.PvpOptIn then
			pvpCount += 1
		end
	end
	local topClansRaw = ClanService.GetTopClans(8)
	local topClans = {}
	for _, c in ipairs(topClansRaw) do
		table.insert(topClans, {
			ClanId = c.ClanId,
			Name = c.Name,
			Tag = c.Tag,
			MemberCount = #c.MemberUserIds,
			Score = c.TournamentScore,
		})
	end
	local activeClanSnap = nil
	if clan then
		activeClanSnap = {
			ClanId = clan.ClanId,
			Name = clan.Name,
			Tag = clan.Tag,
			LeaderUserId = clan.LeaderUserId,
			MemberCount = #clan.MemberUserIds,
			MaxMembers = Constants.CLAN_MAX_MEMBERS,
			TournamentScore = clan.TournamentScore,
		}
	end
	local goalTotal = CrossServerService.GetCommunityGoalTotal("global_creatures_s1")
	local sysHealth = BudgetTracker.GetSystemHealth()
	local shardPolicy = CrossServerService.GetActivePolicy()

	return {
		Energy = math.floor(data.Energy),
		Shards = math.floor(data.Shards),
		CosmeticPrisms = math.floor(data.CosmeticPrisms or 0),
		VaultEnergy = math.floor(data.VaultEnergy),
		VaultCapacity = EconomyCalc.ComputeVaultCapacity(data),
		IncomePerSecond = EconomyCalc.ComputeTotalIncomePerSecond(
			data,
			if activeEvt then activeEvt.Id else nil,
			friendCount,
			hypeActive
		),
		Prestige = data.Prestige,
		PrestigeTitle = EconomyCalc.GetPrestigeTitle(data.Prestige),
		PrestigeCost = EconomyCalc.GetPrestigeCost(data.Prestige),
		FriendCount = friendCount,
		FriendBonusPercent = math.floor((EconomyCalc.GetFriendIncomeMultiplier(friendCount) - 1) * 100 + 0.5),
		MaxSlots = EconomyCalc.ComputeMaxSlots(data),
		ShieldRemaining = math.ceil(BaseService.GetShieldRemaining(player.UserId)),
		ShieldCooldown = math.ceil(BaseService.GetShieldCooldownRemaining(player.UserId)),
		ImmunityRemaining = math.ceil(BaseService.GetImmunityRemaining(player.UserId)),
		GateLevel = data.Upgrades.GateLevel,
		PlotIndex = if base then base.PlotIndex else 0,
		ClanId = if clan then clan.ClanId else data.ClanId,
		ClanTag = if clan then clan.Tag else nil,
		OnboardingStep = data.OnboardingStep,
		TutorialCompleted = data.TutorialCompleted,
		TutorialRewardsClaimed = data.TutorialRewardsClaimed,
		SessionSeconds = QuestService.GetSessionSeconds(player.UserId),
		ClaimedPlaytimeIds = QuestService.GetClaimedPlaytimeIds(player.UserId),
		ClaimedMilestones = QuestService.GetClaimedMilestoneIds(data),
		Quests = data.Quests,
		ServerMission = QuestService.GetServerMissionState(),
		ActiveSeason = season :: any,
		NextGoal = EconomyCalc.ComputeNextGoal(data),
		HasVip = data.HasVip,
		HasSupporter = data.HasSupporter,
		HasAudioRadio = data.HasAudioRadio,
		CarryingText = carryText,
		Creatures = data.Creatures,
		Resources = data.Resources,
		CraftedRecipes = data.CraftedRecipes,
		Codex = data.Codex,
		CodexMutations = data.CodexMutations,
		Trophies = data.Trophies,
		Upgrades = data.Upgrades,
		Cosmetics = data.Cosmetics,
		Settings = data.Settings,
		Accessibility = data.Accessibility,
		Stats = data.Stats,
		PolicyPaidRandomRestricted = MonetizationService.IsPaidRandomRestricted(player.UserId),
		ActiveEvent = activeEvt,
		ActiveWeather = activeWeather,
		ServerRegion = serverIdentity.Region,
		ActivePassTrials = activeTrials,
		PaidEventCooldownRemaining = paidCooldown,
		PaidEventHourlyUsed = paidUsed,
		PvpOptInCount = pvpCount,
		ActiveClan = activeClanSnap,
		TopClans = topClans,
		CommunityGoalProgress = goalTotal,
		CommunityGoalTarget = 100000,
		ServerHealthGrade = sysHealth.Grade,
		ActiveShardTier = shardPolicy.TierName,
		InventorySortMode = data.InventorySortMode or "income",
	}
end

local function pushStateToUser(userId: number)
	local player = Players:GetPlayerByUserId(userId)
	if not player then
		return
	end
	local snap = buildStateSnapshot(player)
	if snap then
		evStateSync:FireClient(player, snap)
		LeaderstatsService.UpdatePlayer(player)
	end
end

-- 2. Initialize Core Data, Distributed Infra, World & Gameplay Services (timed per-service boot logs!)
bootStep("BudgetTracker.Configure", function()
	BudgetTracker.Configure({
		PlayerCountFn = function()
			return #Players:GetPlayers()
		end,
	})
end)

bootStep("DataService.Init", function()
	DataService.Init(false)
end, true)

bootStep("LeaderstatsService.Init", function()
	LeaderstatsService.Init()
end)

bootStep("MatchmakingService.Init", function()
	MatchmakingService.Init()
	MatchmakingService.SetWorldPlaceIds(Worlds.GetPlaceIdMap())
end)

bootStep("CrossServerService.Init", function()
	CrossServerService.Init({
		OnGlobalAnnouncement = function(msg)
			local evGlobal = Remotes.GetServerEvent(Remotes.Names.GlobalAnnouncement)
			evGlobal:FireAllClients(msg.Text, msg.Color or { 120, 255, 248 })
		end,
		OnMaintenanceNotice = function(_enabled, text)
			local evGlobal = Remotes.GetServerEvent(Remotes.Names.GlobalAnnouncement)
			evGlobal:FireAllClients(`🛠️ {text}`, { 255, 212, 64 })
		end,
	})
end)

AuditLogService.Record(
	"LIVEOPS",
	"INFO",
	"SERVER_BOOT",
	0,
	`v{Constants.GAME_VERSION} type={serverIdentity.ServerType} region={serverIdentity.Region} data={DataService.GetBackendMode()}`
)

bootStep("WorldBuilder.Build", function()
	WorldBuilder.Build(function(player: Player, eggId: string, shardReward: number, eggName: string)
		local ok, msg = EventService.ClaimEasterEgg(player, eggId, shardReward, eggName)
		if not ok then
			sendToast(player.UserId, "Secret Relic", msg, "info")
		end
	end)
end, true)

-- Double-verify solid floor exists after WorldBuilder.Build (safety belt against partial failure)
ensureEmergencyFloorIfMissing()

bootStep("BaseService.Init", function()
	BaseService.Init({
		OnVaultPrompt = function(player: Player, ownerUserId: number)
			if player.UserId == ownerUserId then
				local ok, amount, err = BaseService.CollectVault(player)
				if ok then
					QuestService.RecordProgress(player, "CollectVault", 1)
					QuestService.ContributeServerMission("ServerVaultEnergy", amount)
					QuestService.CompleteTutorialStep(player, 3)
					evVfx:FireClient(
						player,
						"FloatingGain",
						{ Text = `+{MathUtil.FormatCompact(amount)} ⚡` }
					)
				elseif err then
					sendToast(player.UserId, "Vault", err, "info")
				end
			else
				if not LiveOpsService.IsFlagEnabled("RaidsEnabled", player.UserId) then
					sendToast(
						player.UserId,
						"Raids Paused",
						"Vault raids are temporarily paused for maintenance.",
						"info"
					)
					return
				end
				local ok, msg = RaidService.TryStealVaultCore(player, ownerUserId)
				sendToast(
					player.UserId,
					if ok then "Vault Heist!" else "Blocked",
					msg,
					if ok then "warning" else "danger"
				)
			end
		end,
		OnGateBreachPrompt = function(raider: Player, ownerUserId: number)
			if raider.UserId == ownerUserId then
				sendToast(raider.UserId, "Your Gate", "You walk right through your own Laser Gate!", "info")
				return
			end
			if not LiveOpsService.IsFlagEnabled("RaidsEnabled", raider.UserId) then
				sendToast(
					raider.UserId,
					"Raids Paused",
					"Base raids are temporarily paused for maintenance.",
					"info"
				)
				return
			end
			local ok, msg = RaidService.TryBreachGate(raider, ownerUserId)
			if not ok then
				sendToast(raider.UserId, "Gate Locked", msg, "danger")
			end
		end,
		OnCreaturePedestalPrompt = function(player: Player, ownerUserId: number, creatureUid: string)
			if player.UserId == ownerUserId then
				local ok, msg = CreatureService.ToggleLock(player, creatureUid)
				sendToast(player.UserId, "Creature Lock", msg, if ok then "info" else "danger")
			else
				if not LiveOpsService.IsFlagEnabled("RaidsEnabled", player.UserId) then
					sendToast(
						player.UserId,
						"Raids Paused",
						"Base raids are temporarily paused for maintenance.",
						"info"
					)
					return
				end
				local ok, msg = RaidService.TryStealCreatureEcho(player, ownerUserId, creatureUid)
				sendToast(
					player.UserId,
					if ok then "Holo-Echo Copied!" else "Blocked",
					msg,
					if ok then "warning" else "danger"
				)
			end
		end,
		OnDepositPrompt = function(player: Player, ownerUserId: number)
			if player.UserId ~= ownerUserId then
				sendToast(player.UserId, "Wrong Base", "Carry your loot back to YOUR own base!", "warning")
				return
			end
			if RaidService.IsCarryingLoot(player.UserId) then
				local ok, msg = RaidService.TryCompleteHeist(player)
				if ok then
					QuestService.RecordProgress(player, "RaidOrDefend", 1)
				else
					sendToast(player.UserId, "Heist", msg, "danger")
				end
			elseif CreatureService.IsCarrying(player.UserId) then
				local ok, msg = CreatureService.TryDepositCarried(player)
				if ok then
					QuestService.RecordProgress(player, "CollectCreature", 1)
					QuestService.ContributeServerMission("ServerCreatures", 1)
					CrossServerService.QueueCommunityGoalDelta("global_creatures_s1", 1)
					QuestService.CompleteTutorialStep(player, 2)
					RevenueAnalyticsService.RecordFirstCreature(player.UserId)
				end
				sendToast(
					player.UserId,
					if ok then "Creature Deposited!" else "Notice",
					msg,
					if ok then "success" else "warning"
				)
			else
				sendToast(
					player.UserId,
					"Home Drop-Pad",
					"Grab a creature in the Central Nexus Rift and bring it here!",
					"info"
				)
			end
		end,
		OnVisitorBell = function(visitor: Player, ownerUserId: number)
			if visitor.UserId == ownerUserId then
				sendToast(visitor.UserId, "Ding-Dong!", "Your Visitor Chime sounds crisp!", "info")
			else
				local ownerData = DataService.GetData(ownerUserId)
				if ownerData and not ownerData.Settings.VisitorsAllowed then
					sendToast(
						visitor.UserId,
						"Do Not Disturb",
						"This player has visitor bells muted.",
						"info"
					)
					return
				end
				sendToast(
					ownerUserId,
					"Visitor at Gate!",
					`{visitor.DisplayName or visitor.Name} waved at your base!`,
					"info"
				)
				sendToast(
					visitor.UserId,
					"Chime Rung!",
					"You sent a friendly wave to the base owner.",
					"success"
				)
				sendSound(ownerUserId, "ui_click")
			end
		end,
		OnStateChanged = pushStateToUser,
		OnToast = sendToast,
		OnSound = sendSound,
	})
end, true)

bootStep("HighlightService.Init", function()
	HighlightService.Init(function(rec)
		sendSound(rec.UserId, rec.SoundKey)
		if rec.ServerBroadcast then
			local meta = HighlightService.GetCatalog()[rec.Kind]
			local rgb = if meta then meta.ColorRgb else { 255, 214, 68 }
			evGlobalAnnounce:FireAllClients(`✨ {rec.DisplayName}: {rec.Detail}`, rgb)
		end
	end)
end)

bootStep("CreatureService.Init", function()
	CreatureService.Init({
		OnStateChanged = pushStateToUser,
		OnToast = sendToast,
		OnSound = sendSound,
		OnGlobalAnnounce = function(msg: string, colorRgb: { number })
			evGlobalAnnounce:FireAllClients(msg, colorRgb)
			evSound:FireAllClients("rare_spawn")
		end,
		OnWalkSpeedRefresh = refreshWalkSpeed,
		OnCreaturePickedUp = function(player: Player, _speciesId: string)
			QuestService.CompleteTutorialStep(player, 1)
		end,
		OnCreatureDiscovered = function(
			player: Player,
			_speciesId: string,
			displayName: string,
			rarityId: string,
			rarityOrder: number,
			variant: Types.VariantId,
			isFirstCodex: boolean,
			shardReward: number
		)
			local isRareMut = variant == "Prismatic" or variant == "Voidtouched"
			if isFirstCodex or rarityOrder >= 3 or isRareMut then
				local cardKind = if rarityOrder >= 5
					then "LegendaryDiscovery"
					elseif isFirstCodex then "FirstDiscovery"
					else "RareDiscovery"
				local sub = if isFirstCodex and shardReward > 0
					then `New Codex entry! +{shardReward} Shards`
					elseif isRareMut then `Rare {variant} mutation captured!`
					else `{rarityId} creature added to your sanctuary!`
				evVfx:FireClient(player, "CreatureDiscovery", {
					Kind = cardKind,
					Name = displayName,
					Rarity = string.upper(rarityId),
					Subtitle = sub,
				})
				if isFirstCodex or rarityOrder >= 4 or isRareMut then
					sendSound(player.UserId, "rare_discovery_fanfare")
				end
			end
			if LiveOpsService.IsFlagEnabled("HighlightCapturesEnabled", player.UserId) then
				if rarityOrder >= 5 then
					if
						HighlightService.RecordHighlight(
							player.UserId,
							player.DisplayName,
							"LegendaryDiscovery",
							`Discovered {displayName} ({rarityId})!`
						)
					then
						RevenueAnalyticsService.RecordHighlightTriggered()
					end
				elseif isRareMut then
					if
						HighlightService.RecordHighlight(
							player.UserId,
							player.DisplayName,
							"RareMutation",
							`Found {variant} {displayName}!`
						)
					then
						RevenueAnalyticsService.RecordHighlightTriggered()
					end
				end
			end
		end,
		GetActiveEventId = EventService.GetActiveEventId,
		IsCarryingRaidLoot = RaidService.IsCarryingLoot,
	})
end, true)

bootStep("RaidService.Init", function()
	RaidService.Init({
		OnStateChanged = pushStateToUser,
		OnToast = sendToast,
		OnSound = sendSound,
		OnRaidAlert = function(victimUserId: number, raiderName: string, message: string, active: boolean)
			local p = Players:GetPlayerByUserId(victimUserId)
			if p then
				evRaidAlert:FireClient(p, raiderName, message, active)
			end
		end,
		OnWalkSpeedRefresh = refreshWalkSpeed,
		IsCarryingWild = CreatureService.IsCarrying,
	})
end)

bootStep("EventService.Init", function()
	EventService.Init({
		OnEventUpdate = function(state: Types.ActiveEventState?)
			evEventUpdate:FireAllClients(state)
		end,
		OnGlobalAnnounce = function(msg: string, colorRgb: { number })
			evGlobalAnnounce:FireAllClients(msg, colorRgb)
		end,
		OnToast = sendToast,
		OnSoundAll = function(soundKey: string)
			evSound:FireAllClients(soundKey)
		end,
		OnSoundPlayer = sendSound,
		OnVisualEffectAll = function(effectType: string, payload: any)
			evVfx:FireAllClients(effectType, payload)
		end,
		OnBossPhaseChanged = function(eventId: string, phase: number, label: string)
			local evBossPhase = Remotes.GetServerEvent(Remotes.Names.BossPhaseUpdate)
			evBossPhase:FireAllClients({ EventId = eventId, Phase = phase, Label = label })
			evSound:FireAllClients("boss_phase")
		end,
		OnStateChanged = pushStateToUser,
	})

	CrossServerService.SetOnGlobalEventSync(function(payload)
		local evSync = Remotes.GetServerEvent(Remotes.Names.GlobalEventSync)
		evSync:FireAllClients(payload)
	end)
end)

bootStep("MonetizationService.Init", function()
	MonetizationService.Init({
		OnStateChanged = pushStateToUser,
		OnToast = sendToast,
		OnSound = sendSound,
		OnCelebration = sendCelebration,
	})
end)

bootStep("QuestService.Init", function()
	QuestService.Init({
		OnStateChanged = pushStateToUser,
		OnToast = sendToast,
		OnSound = sendSound,
		OnCelebration = sendCelebration,
		OnGlobalAnnounce = function(msg: string, colorRgb: { number })
			evGlobalAnnounce:FireAllClients(msg, colorRgb)
		end,
		OnMissionUpdate = function(state: Types.ServerMissionState)
			evMissionUpdate:FireAllClients(state)
		end,
	})
end)

-- Seed the Nexus & Biomes immediately so the very first player sees vibrant creatures within 1 second!
bootStep("CreatureService.SeedInitialSpawns", function()
	for _ = 1, 10 do
		CreatureService.SpawnWildCreature("Nexus", nil)
	end
	for _, biome in ipairs({ "SolarSpire", "CryoVault", "VerdantDome", "VoidCaldera" }) do
		CreatureService.SpawnWildCreature(biome, nil)
		CreatureService.SpawnWildCreature(biome, nil)
	end
end)

-- Mark world ready ONLY after floor, bases, remotes & initial creature spawns are complete!
isWorldReady = true
if earlyHoldConn then
	earlyHoldConn:Disconnect()
end
print(
	`[SS27 Boot] World gate OPEN (WorldBuilt={tostring(WorldBuilder.IsBuilt())}, StarterSafeZoneRetired={tostring(
		WorldBuilder.IsStarterSafeZoneRetired()
	)}, Plots={#WorldBuilder.GetPlotAnchors()}, FailedSteps={#bootFailedSteps}, VisualStability={tostring(
		Constants.VISUAL_STABILITY_MODE
	)}, Bloom={tostring(Constants.DEFAULT_BLOOM_ENABLED)}, DynamicWeather={tostring(
		Constants.DEFAULT_DYNAMIC_WEATHER_ENABLED
	)}, CameraShake={tostring(Constants.DEFAULT_CAMERA_SHAKE_ENABLED)}, PulsingNeon={tostring(
		Constants.DEFAULT_PULSING_NEON_ENABLED
	)}, LightingAnim={tostring(Constants.DEFAULT_LIGHTING_ANIMATIONS_ENABLED)}).`
)

-- Pre-allocated frozen dictionary allowlists for Sanitizer.ExpectEnum (O(1) lookup, zero per-call alloc!)
local ALLOWED_GRAPHICS_PROFILES: { [string]: boolean } =
	table.freeze({ LOW = true, MEDIUM = true, HIGH = true })
local ALLOWED_EMOTES: { [string]: boolean } = table.freeze({
	wave = true,
	cheer = true,
	dance = true,
	sparkle = true,
	flex = true,
	sit = true,
	gg = true,
})
local ALLOWED_AUDIO_MOODS: { [string]: boolean } =
	table.freeze({ cyber_chill = true, solar_dusk = true, cryo_aurora = true, void_pulse = true })
local ALLOWED_CLAN_ACTIONS: { [string]: boolean } = table.freeze({ create = true, join = true, leave = true })
local ALLOWED_TELEPORT_MODES: { [string]: boolean } = table.freeze({ Public = true, Reserved = true })
local ALLOWED_COLORBLIND_MODES: { [string]: boolean } =
	table.freeze({ None = true, Deuteranopia = true, Protanopia = true, Tritanopia = true })
local ALLOWED_SORT_MODES: { [string]: boolean } =
	table.freeze({ income = true, rarity = true, stage = true, name = true, newest = true })
local ALLOWED_PARTY_ACTIONS: { [string]: boolean } =
	table.freeze({ create = true, join = true, leave = true, prep_travel = true })
local ALLOWED_SOCIAL_PINGS: { [string]: boolean } =
	table.freeze({ wave = true, gg = true, help_boss = true, visit_base = true, nice_creature = true })

local lastFastTravelAt: { [number]: number } = {}

-- 3. Bind Rate-Limited, Strictly Validated RemoteEvent Handlers
local function bindRemote(eventName: string, handler: (Player, ...any) -> ())
	local remote = Remotes.GetServerEvent(eventName)
	remote.OnServerEvent:Connect(function(player: Player, ...: any)
		if not SecurityService.CheckRateLimit(player.UserId, eventName) then
			return
		end
		local ok, err = pcall(handler, player, ...)
		if not ok then
			warn(`[SS27 Server] Error in remote {eventName} for UserId={player.UserId}: {tostring(err)}`)
		end
	end)
end

bindRemote(Remotes.Names.RequestState, function(player: Player)
	pushStateToUser(player.UserId)
end)

bindRemote(Remotes.Names.CollectVault, function(player: Player)
	local base = BaseService.GetBase(player.UserId)
	if not base then
		return
	end
	local pos = SecurityService.GetCharacterPosition(player)
	local vaultPos = (base.Anchor.CFrame * CFrame.new(0, 4, 17)).Position
	-- Require valid loaded character within own base footprint (blocks nil-character remote exploits)
	if not pos or (pos - vaultPos).Magnitude > 44 then
		sendToast(
			player.UserId,
			"Too Far",
			"Return to your base (B) to collect your Energy Vault!",
			"warning"
		)
		return
	end
	local ok, amount, err = BaseService.CollectVault(player)
	if ok then
		QuestService.RecordProgress(player, "CollectVault", 1)
		QuestService.ContributeServerMission("ServerVaultEnergy", amount)
		QuestService.CompleteTutorialStep(player, 3)
		local gainText = `+{MathUtil.FormatCompact(amount)} ⚡`
		evVfx:FireClient(player, "FloatingGain", { Text = gainText })
		evVfx:FireClient(player, "CurrencyPopup", { Text = gainText, ColorRgb = { 248, 206, 68 } })
	elseif err then
		sendToast(player.UserId, "Vault", err, "info")
	end
end)

bindRemote(Remotes.Names.PurchaseUpgrade, function(player: Player, rawTrackId: any)
	local trackId = Sanitizer.ExpectString(rawTrackId, 32, 2)
	if not trackId then
		SecurityService.RecordStrike(player, player.UserId, "Invalid PurchaseUpgrade payload", 1)
		return
	end
	local ok, msg = BaseService.PurchaseUpgrade(player, trackId)
	if ok then
		refreshWalkSpeed(player)
		QuestService.RecordProgress(player, "PurchaseUpgrade", 1)
		QuestService.ContributeServerMission("ServerUpgrades", 1)
		QuestService.CompleteTutorialStep(player, 4)
		RevenueAnalyticsService.RecordFirstUpgrade(player.UserId)
		evVfx:FireClient(player, "NamedEffect", { EffectName = "upgrade" })
		if trackId == "FloorLevel" or trackId == "SlotsLevel" then
			sendSound(player.UserId, "base_tier_upgrade")
		end
		sendToast(player.UserId, "Upgraded!", msg, "success")
	else
		sendToast(player.UserId, "Upgrade", msg, "warning")
	end
end)

bindRemote(Remotes.Names.ActivateShield, function(player: Player)
	local ok, msg = BaseService.ActivateManualShield(player)
	if ok then
		RaidService.AbortRaidsAgainstVictim(player.UserId, "Dome Shield activated — heist aborted!")
		QuestService.CompleteTutorialStep(player, 5)
	end
	sendToast(
		player.UserId,
		if ok then "Shield Active!" else "Shield",
		msg,
		if ok then "success" else "warning"
	)
end)

bindRemote(Remotes.Names.ToggleCreatureLock, function(player: Player, rawUid: any)
	local uid = Sanitizer.ExpectString(rawUid, 64, 4)
	if not uid then
		return
	end
	local ok, msg = CreatureService.ToggleLock(player, uid)
	sendToast(player.UserId, "Vault Lock", msg, if ok then "info" else "warning")
end)

bindRemote(Remotes.Names.DeployCreature, function(player: Player, rawUid: any)
	local uid = Sanitizer.ExpectString(rawUid, 64, 4)
	if not uid then
		return
	end
	local ok, msg = CreatureService.DeployCreature(player, uid)
	sendToast(
		player.UserId,
		if ok then "Deployed!" else "Pedestals",
		msg,
		if ok then "success" else "warning"
	)
end)

bindRemote(Remotes.Names.UnequipCreature, function(player: Player, rawUid: any)
	local uid = Sanitizer.ExpectString(rawUid, 64, 4)
	if not uid then
		return
	end
	if RaidService.IsCreatureEchoLocked(player.UserId, uid) then
		sendToast(
			player.UserId,
			"Echo Heist Active",
			"This creature is locked until the active Holo-Echo heist ends!",
			"warning"
		)
		return
	end
	local ok, msg = CreatureService.UnequipCreature(player, uid)
	sendToast(player.UserId, "Storage", msg, if ok then "info" else "warning")
end)

bindRemote(Remotes.Names.FuseCreatures, function(player: Player, rawUids: any)
	local uids = Sanitizer.ExpectStringArray(rawUids, Constants.FUSION_REQUIRED_COUNT, 64)
	if not uids or #uids ~= Constants.FUSION_REQUIRED_COUNT then
		SecurityService.RecordStrike(player, player.UserId, "Malformed FuseCreatures payload", 1)
		return
	end
	for _, uid in ipairs(uids) do
		if RaidService.IsCreatureEchoLocked(uid) then
			sendToast(
				player.UserId,
				"Fusion Locked",
				"One of those creatures is locked by an active raid — wait until it ends!",
				"warning"
			)
			return
		end
	end
	local ok, msg = CreatureService.FuseCreatures(player, uids)
	if ok then
		QuestService.RecordProgress(player, "FuseCreature", 1)
		if LiveOpsService.IsFlagEnabled("HighlightCapturesEnabled", player.UserId) then
			if
				HighlightService.RecordHighlight(
					player.UserId,
					player.DisplayName,
					"SpectacularEvolution",
					msg
				)
			then
				RevenueAnalyticsService.RecordHighlightTriggered()
			end
		end
		sendCelebration(player.UserId, "EVOLUTION COMPLETE!", msg, { 196, 98, 255 })
		evVfx:FireClient(player, "EvolutionCinematic", {
			Name = "EVOLUTION COMPLETE",
			Rarity = "EVOLVED",
			Subtitle = msg,
		})
	end
	sendToast(
		player.UserId,
		if ok then "EVOLUTION COMPLETE!" else "Fusion Lab",
		msg,
		if ok then "gold" else "warning"
	)
end)

bindRemote(Remotes.Names.ApplyTheme, function(player: Player, rawThemeId: any)
	local themeId = Sanitizer.ExpectString(rawThemeId, 32, 2)
	if not themeId then
		return
	end
	local ok, msg = BaseService.ApplyOrBuyTheme(player, themeId)
	sendToast(
		player.UserId,
		if ok then "Theme Equipped!" else "Themes",
		msg,
		if ok then "success" else "warning"
	)
end)

bindRemote(Remotes.Names.ToggleDecoration, function(player: Player, rawDecorId: any)
	local decorId = Sanitizer.ExpectString(rawDecorId, 32, 2)
	if not decorId then
		return
	end
	local ok, msg = BaseService.ToggleOrBuyDecoration(player, decorId)
	sendToast(player.UserId, if ok then "Decoration" else "Shop", msg, if ok then "success" else "warning")
end)

bindRemote(Remotes.Names.ApplyCreatureSkin, function(player: Player, rawUid: any, rawSkinId: any)
	local uid = Sanitizer.ExpectString(rawUid, 64, 4)
	local skinId = Sanitizer.ExpectString(rawSkinId, 32, 2)
	if not uid or not skinId then
		return
	end
	local ok, msg = CreatureService.ApplySkin(player, uid, skinId)
	sendToast(player.UserId, "Creature Skin", msg, if ok then "success" else "warning")
end)

bindRemote(Remotes.Names.TriggerPrestige, function(player: Player)
	if RaidService.IsCarryingLoot(player.UserId) or CreatureService.IsCarrying(player.UserId) then
		sendToast(
			player.UserId,
			"Prestige Blocked",
			"Deposit what you're carrying before ascending in Prestige!",
			"warning"
		)
		return
	end
	local ok, msg = BaseService.TriggerPrestige(player)
	if ok then
		RaidService.AbortRaidsAgainstVictim(
			player.UserId,
			"Owner ascended in Prestige — loot returned safely!"
		)
		refreshWalkSpeed(player)
		evVfx:FireClient(player, "PrestigeBurst", {})
		sendCelebration(player.UserId, "PRESTIGE ASCENSION!", msg, { 255, 215, 64 })
		evGlobalAnnounce:FireAllClients(
			`👑 {player.DisplayName or player.Name} just ASCENDED in Prestige!`,
			{ 255, 215, 64 }
		)
	end
	sendToast(
		player.UserId,
		if ok then "PRESTIGE ASCENSION!" else "Prestige",
		msg,
		if ok then "gold" else "warning"
	)
end)

bindRemote(Remotes.Names.TeleportHome, function(player: Player)
	-- Fair rule: players CANNOT teleport home while carrying heist loot or a wild creature (must sprint!)
	if RaidService.IsCarryingLoot(player.UserId) or CreatureService.IsCarrying(player.UserId) then
		sendToast(
			player.UserId,
			"Cannot Teleport!",
			"Sprint back to your base to secure what you're carrying!",
			"warning"
		)
		return
	end
	BaseService.TeleportPlayerHome(player)
	sendSound(player.UserId, "ui_click")
end)

bindRemote(Remotes.Names.RequestDash, function(player: Player)
	local now = os.clock()
	if (dashCooldownUntil[player.UserId] or 0) > now then
		return
	end
	dashCooldownUntil[player.UserId] = now + Constants.DASH_COOLDOWN
	dashBoostUntil[player.UserId] = now + Constants.DASH_DURATION
	SecurityService.GrantTeleportGrace(player.UserId, Constants.DASH_DURATION + 0.5)
	refreshWalkSpeed(player)
	evVfx:FireClient(player, "DashBurst", {})
	task.delay(Constants.DASH_DURATION, function()
		if player.Parent then
			refreshWalkSpeed(player)
		end
	end)
end)

bindRemote(Remotes.Names.RequestPurchasePass, function(player: Player, rawKey: any)
	local key = Sanitizer.ExpectString(rawKey, 32, 2)
	if not key then
		return
	end
	local ok, msg = MonetizationService.PromptGamePass(player, key)
	if not ok then
		sendToast(player.UserId, "Shop Setup Notice", msg, "info")
	end
end)

bindRemote(Remotes.Names.RequestPurchaseProduct, function(player: Player, rawKey: any)
	local key = Sanitizer.ExpectString(rawKey, 32, 2)
	if not key then
		return
	end
	local ok, msg = MonetizationService.PromptDevProduct(player, key)
	if not ok then
		sendToast(player.UserId, "Shop Setup Notice", msg, "info")
	end
end)

bindRemote(Remotes.Names.UpdateSettings, function(player: Player, rawKey: any, rawVal: any)
	local data = DataService.GetData(player.UserId)
	if not data then
		return
	end
	local key = Sanitizer.ExpectString(rawKey, 32, 2)
	if key == "SfxVolume" then
		local v = Sanitizer.ExpectNumber(rawVal, 0, 1)
		if v ~= nil then
			data.Settings.SfxVolume = v
		end
	elseif key == "MusicVolume" then
		local v = Sanitizer.ExpectNumber(rawVal, 0, 1)
		if v ~= nil then
			data.Settings.MusicVolume = v
		end
	elseif key == "UiVolume" then
		local v = Sanitizer.ExpectNumber(rawVal, 0, 1)
		if v ~= nil then
			data.Settings.UiVolume = v
		end
	elseif key == "EnvVolume" then
		local v = Sanitizer.ExpectNumber(rawVal, 0, 1)
		if v ~= nil then
			data.Settings.EnvVolume = v
		end
	elseif key == "MusicEnabled" then
		local b = Sanitizer.ExpectBool(rawVal)
		if b ~= nil then
			data.Settings.MusicEnabled = b
		end
	elseif key == "LowGraphicsMode" then
		local b = Sanitizer.ExpectBool(rawVal)
		if b ~= nil then
			data.Settings.LowGraphicsMode = b
			if b then
				data.Settings.GraphicsProfile = "LOW"
			elseif data.Settings.GraphicsProfile == "LOW" or data.Settings.GraphicsProfile == nil then
				data.Settings.GraphicsProfile = "MEDIUM"
			end
		end
	elseif key == "GraphicsProfile" then
		local prof = Sanitizer.ExpectEnum(rawVal, ALLOWED_GRAPHICS_PROFILES)
		if prof then
			data.Settings.GraphicsProfile = prof :: "LOW" | "MEDIUM" | "HIGH"
			data.Settings.LowGraphicsMode = (prof == "LOW")
		end
	elseif key == "CameraShakeEnabled" then
		local b = Sanitizer.ExpectBool(rawVal)
		if b ~= nil then
			data.Settings.CameraShakeEnabled = b
		end
	elseif key == "VisitorsAllowed" then
		local b = Sanitizer.ExpectBool(rawVal)
		if b ~= nil then
			data.Settings.VisitorsAllowed = b
		end
	else
		return
	end
	pushStateToUser(player.UserId)
end)

bindRemote(Remotes.Names.SubmitFeedback, function(player: Player, cat: any, rating: any, note: any)
	local ok, msg = FeedbackService.Submit(player, cat, rating, note)
	sendToast(
		player.UserId,
		if ok then "Feedback Sent!" else "Feedback",
		msg,
		if ok then "success" else "warning"
	)
end)

bindRemote(Remotes.Names.AttackBoss, function(player: Player)
	local pos = SecurityService.GetCharacterPosition(player)
	if not pos or (pos - Vector3.new(0, 4, 0)).Magnitude > 75 then
		sendToast(
			player.UserId,
			"Move Closer",
			"Step into the Central Nexus to fire at the Void Titan!",
			"warning"
		)
		return
	end
	local ok, dmg, defeated = EventService.AttackBoss(player)
	if ok and dmg > 0 then
		Remotes.GetServerEvent(Remotes.Names.BossDamageFeedback):FireClient(player, {
			Damage = dmg,
			Defeated = defeated == true,
		})
	end
	if defeated and LiveOpsService.IsFlagEnabled("HighlightCapturesEnabled", player.UserId) then
		if
			HighlightService.RecordHighlight(
				player.UserId,
				player.DisplayName,
				"CoopBossVictory",
				"Co-op Boss defeated!"
			)
		then
			RevenueAnalyticsService.RecordHighlightTriggered()
		end
	end
end)

bindRemote(Remotes.Names.InterceptRaider, function(player: Player, rawThiefId: any)
	local thiefId = Sanitizer.ExpectInt(rawThiefId, 1, 1e12)
	if not thiefId then
		return
	end
	if not SecurityService.GetCharacterPosition(player) then
		sendToast(player.UserId, "Intercept", "Wait until your character spawns to tag a raider!", "warning")
		return
	end
	local intercepted = RaidService.TryIntercept(player, thiefId)
	if intercepted and LiveOpsService.IsFlagEnabled("HighlightCapturesEnabled", player.UserId) then
		if
			HighlightService.RecordHighlight(
				player.UserId,
				player.DisplayName,
				"BaseDefenseVictory",
				"Base defended!"
			)
		then
			RevenueAnalyticsService.RecordHighlightTriggered()
		end
	end
end)

bindRemote(Remotes.Names.TriggerEmote, function(player: Player, rawEmote: any)
	-- Strict allowlist prevents broadcasting arbitrary unmoderated client strings
	local emote = Sanitizer.ExpectEnum(rawEmote, ALLOWED_EMOTES)
	if not emote then
		return
	end
	evVfx:FireAllClients("PlayerEmoteSparkle", { UserId = player.UserId, Emote = emote })
end)

bindRemote(Remotes.Names.ClaimDailyQuest, function(player: Player, rawQuestId: any)
	local questId = Sanitizer.ExpectString(rawQuestId, 32, 2)
	if not questId then
		return
	end
	local ok, msg = QuestService.ClaimDailyQuest(player, questId)
	if ok then
		QuestService.CompleteTutorialStep(player, 5)
	end
	sendToast(
		player.UserId,
		if ok then "Challenge Claimed!" else "Quests",
		msg,
		if ok then "gold" else "warning"
	)
end)

bindRemote(Remotes.Names.ClaimPlaytimeReward, function(player: Player, rawRewardId: any)
	local rewardId = Sanitizer.ExpectString(rawRewardId, 32, 2)
	if not rewardId then
		return
	end
	local ok, msg = QuestService.ClaimPlaytimeReward(player, rewardId)
	if ok then
		QuestService.CompleteTutorialStep(player, 5)
	end
	sendToast(
		player.UserId,
		if ok then "Free Gift!" else "Playtime Rewards",
		msg,
		if ok then "gold" else "warning"
	)
end)

bindRemote(Remotes.Names.SkipTutorial, function(player: Player)
	local ok, msg = QuestService.SkipTutorial(player)
	if ok then
		sendToast(player.UserId, "Tutorial", msg, "info")
	end
end)

bindRemote(Remotes.Names.RestartTutorial, function(player: Player)
	local ok, msg = QuestService.RestartTutorial(player)
	sendToast(player.UserId, "Tutorial", msg, if ok then "gold" else "warning")
end)

bindRemote(Remotes.Names.ClaimMilestone, function(player: Player, rawMilestoneId: any)
	local milestoneId = Sanitizer.ExpectString(rawMilestoneId, 32, 2)
	if not milestoneId then
		return
	end
	local ok, msg = QuestService.ClaimMilestone(player, milestoneId)
	sendToast(
		player.UserId,
		if ok then "Milestone Claimed!" else "Career Milestone",
		msg,
		if ok then "gold" else "warning"
	)
end)

bindRemote(Remotes.Names.EquipAudioMood, function(player: Player, rawMood: any)
	local mood = Sanitizer.ExpectEnum(rawMood, ALLOWED_AUDIO_MOODS)
	if not mood then
		return
	end
	local data = DataService.GetData(player.UserId)
	if not data then
		return
	end
	if mood ~= "cyber_chill" and not data.HasAudioRadio then
		sendToast(player.UserId, "Base Moods", "Unlock Neon Synth Base Moods pass in the Shop!", "info")
		return
	end
	data.Cosmetics.ActiveAudioMood = mood
	pushStateToUser(player.UserId)
	sendToast(player.UserId, "Base Mood", `Equipped ambiance: {mood}`, "success")
end)

-- v2.0.0-rc1: Deterministic World-Resource Crafting
bindRemote(Remotes.Names.CraftItem, function(player: Player, rawRecipeId: any)
	if not LiveOpsService.IsFlagEnabled("CraftingEnabled", player.UserId) then
		sendToast(player.UserId, "Crafting", "Crafting forge is temporarily paused.", "info")
		return
	end
	local recipeId = Sanitizer.ExpectString(rawRecipeId, 48, 2)
	if not recipeId then
		return
	end
	local data = DataService.GetData(player.UserId)
	if not data then
		return
	end
	local ok, msg = CraftingService.Craft(player.UserId, data, recipeId)
	sendToast(player.UserId, if ok then "Crafted!" else "Crafting", msg, if ok then "gold" else "warning")
	if ok then
		QuestService.RecordProgress(player, "CraftItem", 1)
		ClanService.AddTournamentScore(player.UserId, 25)
		sendSound(player.UserId, "craft_success")
		pushStateToUser(player.UserId)
	end
end)

-- v2.0.0-rc1: Social Clans (100% TextService-filtered!)
bindRemote(Remotes.Names.ClanAction, function(player: Player, rawAction: any, rawArg1: any, rawArg2: any)
	if not LiveOpsService.IsFlagEnabled("ClansEnabled", player.UserId) then
		sendToast(player.UserId, "Clans", "Clans are temporarily paused.", "info")
		return
	end
	local action = Sanitizer.ExpectEnum(rawAction, ALLOWED_CLAN_ACTIONS)
	if not action then
		return
	end
	local data = DataService.GetData(player.UserId)
	if not data then
		return
	end
	if action == "create" then
		local name = Sanitizer.ExpectString(rawArg1, Constants.CLAN_NAME_MAX_LEN, Constants.CLAN_NAME_MIN_LEN)
		local tag = Sanitizer.ExpectString(rawArg2, Constants.CLAN_TAG_MAX_LEN, Constants.CLAN_TAG_MIN_LEN)
		if not name or not tag then
			sendToast(player.UserId, "Clans", "Enter a valid clan name (3-20) and tag (2-5).", "warning")
			return
		end
		local ok, res, cost = ClanService.CreateClan(player.UserId, name, tag, data.Energy)
		if ok and type(res) == "table" then
			if cost > 0 then
				local txId = EconomyLedgerService.GenerateTxId("clan_create", player.UserId)
				local debOk = EconomyLedgerService.ApplyDebit(
					txId,
					player.UserId,
					data :: any,
					"Energy",
					cost,
					"ClanCreate",
					res.ClanId
				)
				if not debOk then
					ClanService.LeaveClan(player.UserId)
					sendToast(player.UserId, "Clans", "Insufficient Energy to found clan.", "warning")
					return
				end
			end
			data.ClanId = res.ClanId
			sendSound(player.UserId, "clan_fanfare")
			sendToast(player.UserId, "Clan Founded!", `Welcome to [{res.Tag}] {res.Name}!`, "gold")
		else
			sendToast(player.UserId, "Clans", tostring(res), "warning")
		end
	elseif action == "join" then
		local target = Sanitizer.ExpectString(rawArg1, 48, 2)
		if not target then
			return
		end
		local ok, res = ClanService.JoinClan(player.UserId, target)
		if ok and type(res) == "table" then
			data.ClanId = res.ClanId
			sendToast(player.UserId, "Clan Joined!", `Joined [{res.Tag}] {res.Name}!`, "success")
		else
			sendToast(player.UserId, "Clans", tostring(res), "warning")
		end
	elseif action == "leave" then
		local ok, msg = ClanService.LeaveClan(player.UserId)
		if ok then
			data.ClanId = nil
		end
		sendToast(player.UserId, "Clans", msg, if ok then "info" else "warning")
	end
	pushStateToUser(player.UserId)
end)

-- v2.0.0-rc1: Multi-Place World Travel (modern TeleportAsync + safe PlaceId==0 guard)
bindRemote(Remotes.Names.WorldTeleport, function(player: Player, rawWorldId: any, rawMode: any)
	if RaidService.IsCarryingLoot(player.UserId) or CreatureService.IsCarrying(player.UserId) then
		sendToast(
			player.UserId,
			"Carrying Loot",
			"Deposit what you're carrying before traveling to another world!",
			"warning"
		)
		return
	end
	local worldId = Sanitizer.ExpectString(rawWorldId, 48, 2)
	if not worldId then
		return
	end
	local data = DataService.GetData(player.UserId)
	if not data then
		return
	end
	local canEnter, msgOrName = Worlds.CanEnter(worldId, data.Prestige)
	if not canEnter then
		sendToast(player.UserId, "World Locked", msgOrName, "warning")
		return
	end
	local w = Worlds.Get(worldId)
	if w and w.Status == "ActiveInStartPlace" then
		sendToast(player.UserId, w.Name, "This flagship world is right here in the Start Place!", "info")
		return
	end
	local mode = Sanitizer.ExpectEnum(rawMode, ALLOWED_TELEPORT_MODES) or "Public"
	local res = MatchmakingService.TeleportPartyToWorld(player, worldId, mode :: any, function(p: Player)
		local prof = DataService.GetProfile(p.UserId)
		if prof and prof:IsActive() then
			prof:Save()
		end
	end)
	sendToast(
		player.UserId,
		if res.Ok then "Teleporting..." else "World Travel",
		res.Reason,
		if res.Ok then "success" else "info"
	)
end)

-- v2.0.0-rc1: Accessibility & Localization preferences (12 languages incl. Arabic RTL)
bindRemote(Remotes.Names.UpdateAccessibility, function(player: Player, rawKey: any, rawVal: any)
	local key = Sanitizer.ExpectString(rawKey, 32, 2)
	local data = DataService.GetData(player.UserId)
	if not key or not data then
		return
	end
	if key == "ColorblindMode" then
		local mode = Sanitizer.ExpectEnum(rawVal, ALLOWED_COLORBLIND_MODES)
		if mode then
			data.Accessibility.ColorblindMode = mode :: any
		end
	elseif key == "ReducedMotion" then
		local b = Sanitizer.ExpectBool(rawVal)
		if b ~= nil then
			data.Accessibility.ReducedMotion = b
		end
	elseif key == "HighContrastHud" then
		local b = Sanitizer.ExpectBool(rawVal)
		if b ~= nil then
			data.Accessibility.HighContrastHud = b
		end
	elseif key == "TextSubtitles" then
		local b = Sanitizer.ExpectBool(rawVal)
		if b ~= nil then
			data.Accessibility.TextSubtitles = b
		end
	elseif key == "UiScale" then
		local n = Sanitizer.ExpectNumber(rawVal, 0.85, 1.30)
		if n then
			data.Accessibility.UiScale = n
		end
	elseif key == "PreferredLocale" then
		local loc = Sanitizer.ExpectString(rawVal, 8, 2)
		if loc and (loc == "auto" or Localization.IsSupported(loc)) then
			data.Settings.PreferredLocale = loc
		end
	end
	pushStateToUser(player.UserId)
end)

-- v2.0.0-rc1: Optional Opt-In PvP Arena toggle (OFF by default — zero forced PvP!)
bindRemote(Remotes.Names.TogglePvpOptIn, function(player: Player, rawEnabled: any)
	if not LiveOpsService.IsFlagEnabled("PvpArenaEnabled", player.UserId) then
		sendToast(player.UserId, "PvP Arena", "Optional PvP Arena is currently paused.", "info")
		return
	end
	local b = Sanitizer.ExpectBool(rawEnabled)
	local data = DataService.GetData(player.UserId)
	if b == nil or not data then
		return
	end
	data.Settings.PvpOptIn = b
	sendToast(
		player.UserId,
		"Optional PvP Arena",
		if b then "PvP Arena Opt-In ENABLED. Toggle off anytime!" else "Safe Peace Mode ENABLED.",
		"info"
	)
	pushStateToUser(player.UserId)
end)

-- v2.0.0-rc2: Professional Inventory Management (Favorites, Bulk-Lock, Sort)
bindRemote(Remotes.Names.ToggleCreatureFavorite, function(player: Player, rawUid: any)
	local uid = Sanitizer.ExpectString(rawUid, 80, 3)
	if not uid then
		return
	end
	local ok, msg = CreatureService.ToggleFavorite(player, uid)
	sendToast(player.UserId, "Inventory", msg, if ok then "gold" else "warning")
	pushStateToUser(player.UserId)
end)

bindRemote(Remotes.Names.BulkLockRarity, function(player: Player, rawMinOrder: any)
	local minOrder = Sanitizer.ExpectInt(rawMinOrder, 1, 10)
	if not minOrder then
		return
	end
	local ok, _cnt, msg = CreatureService.BulkLockByMinRarity(player, minOrder)
	sendToast(player.UserId, "Vault-Lock", msg, if ok then "success" else "warning")
	pushStateToUser(player.UserId)
end)

bindRemote(Remotes.Names.SetInventorySort, function(player: Player, rawMode: any)
	local mode = Sanitizer.ExpectEnum(rawMode, ALLOWED_SORT_MODES)
	local data = DataService.GetData(player.UserId)
	if mode and data then
		data.InventorySortMode = mode
		pushStateToUser(player.UserId)
	end
end)

-- v2.0.0-rc2: Purchase Restoration & Entitlement Recovery
bindRemote(Remotes.Names.RestorePurchases, function(player: Player)
	local count, msg = MonetizationService.RestorePlayerPurchases(player)
	sendToast(player.UserId, "Restore Purchases", msg, if count > 0 then "gold" else "info")
	sendSound(player.UserId, "ui_click")
	pushStateToUser(player.UserId)
end)

-- v2.0.0-rc2: Safe Start-Place Biome & Arena Fast Travel
local BIOME_DISPLAY_NAMES: { [string]: string } = {
	nexus_city = "Central Nexus",
	solar_kingdom = "Solar Spire",
	frozen_empire = "Cryo Vault",
	crystal_forest = "Verdant Dome",
	verdant_dome = "Verdant Dome",
	void_caldera = "Void Caldera",
	pvp_arena = "Opt-In PvP Arena",
}
local visitedVoidBiome: { [number]: boolean } = {}
bindRemote(Remotes.Names.FastTravelBiome, function(player: Player, rawWorldId: any)
	local worldId = Sanitizer.ExpectString(rawWorldId, 48, 2)
	if not worldId then
		return
	end
	local destCF = WorldBuilder.GetBiomeFastTravelCFrame(worldId)
	if not destCF then
		sendToast(player.UserId, "World Travel", "That realm opens as a dedicated Sub-Place!", "info")
		return
	end
	if RaidService.IsCarryingLoot(player.UserId) or CreatureService.IsCarrying(player.UserId) then
		sendToast(
			player.UserId,
			"Carrying Loot",
			"Deposit what you're carrying before fast-traveling!",
			"warning"
		)
		return
	end
	local nowFt = os.clock()
	if (nowFt - (lastFastTravelAt[player.UserId] or -1e9)) < 2.0 then
		sendToast(player.UserId, "Portal Cooldown", "Hold on a moment before jumping again!", "info")
		return
	end
	if not SecurityService.GetCharacterPosition(player) then
		sendToast(player.UserId, "Portal Jump", "Wait for your character to spawn first!", "warning")
		return
	end
	if BaseService.SafeTeleportCharacter(player, destCF, 2.5) then
		lastFastTravelAt[player.UserId] = nowFt
		sendSound(player.UserId, "portal_whoosh")
		local label = BIOME_DISPLAY_NAMES[worldId] or worldId
		sendToast(player.UserId, "Portal Jump!", `Arrived at {label}!`, "success")
		local data = DataService.GetData(player.UserId)
		if data then
			data.LastVisitedWorld = worldId
		end
		if
			worldId == "void_caldera"
			and not visitedVoidBiome[player.UserId]
			and LiveOpsService.IsFlagEnabled("HighlightCapturesEnabled", player.UserId)
		then
			visitedVoidBiome[player.UserId] = true
			if
				HighlightService.RecordHighlight(
					player.UserId,
					player.DisplayName,
					"HiddenBiomeDiscovery",
					"Discovered the Void Caldera!"
				)
			then
				RevenueAnalyticsService.RecordHighlightTriggered()
			end
		end
	end
end)

-- v2.0.0-rc2: Fair Mutual-Consent Opt-In PvP Friendly Duel (zero item/currency loss!)
local lastDuelAt: { [number]: number } = {}
bindRemote(Remotes.Names.ChallengePvpDuel, function(player: Player, rawTargetUserId: any)
	if not LiveOpsService.IsFlagEnabled("PvpArenaEnabled", player.UserId) then
		sendToast(player.UserId, "PvP Arena", "Optional PvP Arena is temporarily paused.", "info")
		return
	end
	local myData = DataService.GetData(player.UserId)
	if not myData or not myData.Settings.PvpOptIn then
		sendToast(player.UserId, "PvP Opt-In Required", "Enable PvP Arena Opt-In first!", "warning")
		return
	end
	local now = os.clock()
	if (now - (lastDuelAt[player.UserId] or -1e9)) < 20 then
		sendToast(player.UserId, "Duel Cooldown", "Wait a few seconds between friendly duels.", "info")
		return
	end
	local target: Player? = nil
	local requestedUid = Sanitizer.ExpectInt(rawTargetUserId, 1, 1e12)
	if requestedUid and requestedUid ~= player.UserId then
		local cand = Players:GetPlayerByUserId(requestedUid)
		local cd = if cand then DataService.GetData(cand.UserId) else nil
		if cand and cd and cd.Settings.PvpOptIn then
			target = cand
		end
	else
		-- Auto-match any other opted-in player on the server
		for _, p in ipairs(Players:GetPlayers()) do
			if p.UserId ~= player.UserId then
				local pd = DataService.GetData(p.UserId)
				if pd and pd.Settings.PvpOptIn then
					target = p
					break
				end
			end
		end
	end
	if not target then
		sendToast(
			player.UserId,
			"Friendly Duel",
			"No other PvP Opt-In rival online right now. Invite a friend!",
			"info"
		)
		return
	end
	local tData = DataService.GetData(target.UserId)
	if not tData then
		return
	end
	lastDuelAt[player.UserId] = now
	-- Pure fair power-score spar (zero P2W, zero lost Energy/creatures — winner gets small free Shards & pride!)
	local function countTrue(tbl: { [string]: boolean }): number
		local cnt = 0
		for _, flag in pairs(tbl) do
			if flag then
				cnt += 1
			end
		end
		return cnt
	end
	local myPower = math.max(10, countTrue(myData.Codex) * 2)
		+ EconomyCalc.ComputeTotalIncomePerSecond(myData, nil, 0, false) * 0.01
	local rivalPower = math.max(10, countTrue(tData.Codex) * 2)
		+ EconomyCalc.ComputeTotalIncomePerSecond(tData, nil, 0, false) * 0.01
	local myRoll = myPower * (0.85 + math.random() * 0.30)
	local rivalRoll = rivalPower * (0.85 + math.random() * 0.30)
	local iWon = myRoll >= rivalRoll
	local winner = if iWon then player else target
	local loser = if iWon then target else player
	local wData = if iWon then myData else tData
	local lData = if iWon then tData else myData
	wData.Stats.TotalPvpWins += 1
	local winTx = EconomyLedgerService.GenerateTxId("pvp_win", winner.UserId)
	EconomyLedgerService.ApplyCredit(
		winTx,
		winner.UserId,
		wData :: any,
		"Shards",
		3,
		"PvpDuelWin",
		tostring(loser.UserId)
	)
	lData.Stats.TotalPvpLosses = (lData.Stats.TotalPvpLosses or 0) + 1
	local partTx = EconomyLedgerService.GenerateTxId("pvp_part", loser.UserId)
	EconomyLedgerService.ApplyCredit(
		partTx,
		loser.UserId,
		lData :: any,
		"Shards",
		1,
		"PvpDuelParticipate",
		tostring(winner.UserId)
	)
	ClanService.AddTournamentScore(winner.UserId, 15)
	sendSound(winner.UserId, "pvp_duel")
	sendSound(loser.UserId, "pvp_duel")
	sendToast(
		winner.UserId,
		"Friendly Duel WON!",
		`Outscored {loser.DisplayName or loser.Name}! +3 Shards!`,
		"gold"
	)
	sendToast(
		loser.UserId,
		"Good Match!",
		`{winner.DisplayName or winner.Name} edged you out! +1 Shard!`,
		"info"
	)
	pushStateToUser(winner.UserId)
	pushStateToUser(loser.UserId)
end)

-- Cleanup duel cooldown on disconnect via PlayerRemoving hook below

-- 4. Player Lifecycle
local function onPlayerAdded(player: Player)
	local inMaint, maintMsg = LiveOpsService.IsMaintenanceMode()
	if inMaint and not RunService:IsStudio() and player.UserId ~= game.CreatorId then
		player:Kick(maintMsg)
		return
	end

	local profile, loadErr = DataService.LoadPlayerProfile(player)
	if not profile then
		warn(`[SS27 Server] Failed to load profile for {player.Name}: {tostring(loadErr)}`)
		player:Kick("We couldn't load your save data safely. Please rejoin in a moment.")
		return
	end
	-- Guard async disconnect during slow DataStore load (prevents ghost plots & stuck session locks!)
	if not player.Parent then
		DataService.ReleasePlayerProfile(player.UserId)
		return
	end

	local data = profile.Data

	-- Calculate fair offline earnings cap (25% rate, up to 2h)
	local offlineGain, elapsedSec = EconomyCalc.ComputeOfflineEarnings(data, os.time())
	if offlineGain > 0 then
		data.VaultEnergy =
			MathUtil.SafeAdd(data.VaultEnergy, offlineGain, EconomyCalc.ComputeVaultCapacity(data))
	end

	-- First-time player starter welcome creature? Let them grab their first creature in <10s,
	-- OR gift a friendly starter Voltpup on Slot 1 so income visibly ticks immediately at second 1!
	local isBrandNew = (#data.Creatures == 0 and data.Stats.TotalCreaturesCollected == 0)
	RevenueAnalyticsService.RecordPlayerJoin(player.UserId, not isBrandNew)
	RetentionService.OnPlayerJoin(player.UserId, data.LastSeenAt)
	if isBrandNew then
		CreatureService.GrantCreatureToPlayer(player, "volt_pup", 1, "Normal", true)
	end

	local assignedBase = BaseService.AssignPlot(player)
	if isBrandNew and assignedBase then
		-- 10-Second Opening Hook: spawn a sparkling Golden Glowfin right outside the newcomer's highway!
		CreatureService.SpawnWelcomeCreatureNearPlot(assignedBase.Anchor)
	end
	LeaderstatsService.SetupPlayer(player)
	MonetizationService.LoadPlayerEntitlementsAndPolicy(player)
	QuestService.OnPlayerJoined(player)
	AnalyticsWrapper.LogOnboardingStep(player, 1)

	local function placeCharacterSafely(char: Model)
		if not isWorldReady then
			holdEarlyCharacterOnSafePad(char)
		end
		local hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 8)
		if hrp and hrp:IsA("BasePart") then
			task.wait(0.08)
			pcall(function()
				hrp.Anchored = false
			end)
			local placed = BaseService.TeleportPlayerHome(player)
			if not placed then
				BaseService.SafeTeleportCharacter(player, WorldBuilder.GetSafeSpawnCFrame(), 2.5)
			end
			refreshWalkSpeed(player)
			-- Anti-exploit: dropping stolen raid loot & wild carry if player dies or resets character
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum and (hum :: any).Died ~= nil then
				pcall(function()
					hum.Died:Connect(function()
						local droppedLoot = RaidService.OnPlayerDied(player.UserId)
						local hadWild = CreatureService.IsCarrying(player.UserId)
						if hadWild then
							CreatureService.CleanupPlayer(player.UserId)
							sendToast(
								player.UserId,
								"Creature Escaped",
								"Your carried wild creature escaped when you fell!",
								"warning"
							)
						end
						if droppedLoot or hadWild then
							pushStateToUser(player.UserId)
						end
					end)
				end)
			end
			-- Safety re-check after physics settle in case Studio's initial frame pushed the rig below Y=0
			task.delay(0.45, function()
				if player.Parent and player.Character == char and hrp.Parent then
					if hrp.Position.Y < -2 then
						local reok = BaseService.TeleportPlayerHome(player)
						if not reok then
							BaseService.SafeTeleportCharacter(player, WorldBuilder.GetSafeSpawnCFrame(), 2.5)
						end
					end
				end
			end)
		end
	end

	if player.Character then
		task.spawn(placeCharacterSafely, player.Character)
	end
	player.CharacterAdded:Connect(placeCharacterSafely)

	print(
		`[SS27 Server] Player joined: {player.Name} (UserId={player.UserId}, Plot={if assignedBase
			then assignedBase.PlotIndex
			else 0}, New={tostring(isBrandNew)}, Backend={DataService.GetBackendMode()})`
	)

	SocialService.OnPlayerJoined(player)
	pushStateToUser(player.UserId)

	if offlineGain > 0 then
		sendToast(
			player.UserId,
			"Welcome Back!",
			`Your creatures generated +{MathUtil.FormatCompact(offlineGain)} offline Energy ({MathUtil.FormatTimer(
				elapsedSec
			)})!`,
			"gold"
		)
	else
		sendToast(
			player.UserId,
			"Welcome to STEAL & SURVIVE 2027!",
			"Your Newcomer Shield (2m) is ON! Follow the sunlit path to the Central Rift!",
			"info"
		)
	end
end

local function onPlayerRemoving(player: Player)
	local uid = player.UserId
	dashCooldownUntil[uid] = nil
	dashBoostUntil[uid] = nil
	lastDuelAt[uid] = nil
	lastFastTravelAt[uid] = nil
	lastVoidRescueAt[uid] = nil
	visitedVoidBiome[uid] = nil
	SocialService.CleanupPlayer(uid)
	EventService.CleanupPlayer(uid)
	RaidService.CleanupPlayer(uid)
	CreatureService.CleanupPlayer(uid)
	BaseService.ReleasePlot(uid)
	MonetizationService.CleanupPlayer(uid)
	RevenueAnalyticsService.RecordPlayerLeave(uid)
	RetentionService.CleanupPlayer(uid)
	HighlightService.CleanupPlayer(uid)
	QuestService.CleanupPlayer(uid)
	FeedbackService.CleanupPlayer(uid)
	MatchmakingService.CleanupPlayer(uid)
	LeaderstatsService.CleanupPlayer(uid)
	DataService.ReleasePlayerProfile(uid)
	SecurityService.CleanupPlayer(uid)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)

for _, existingPlayer in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, existingPlayer)
end

-- 5. Start Deterministic Simulation Loops
DataService.StartAutoSaveLoop()
LeaderstatsService.StartGlobalSyncLoop()
SecurityService.StartSpeedMonitor(function(player: Player): number
	local data = DataService.GetData(player.UserId)
	if not data then
		return Constants.BASE_WALK_SPEED + Constants.DASH_SPEED_BOOST
	end
	return EconomyCalc.ComputeWalkSpeed(data, false, false) + Constants.DASH_SPEED_BOOST
end)

-- 1 Hz economy, budget-scale & shield update loop
task.spawn(function()
	local weatherTick = 0
	local weatherIdx = 1
	local flushTick = 0
	local evWeather = Remotes.GetServerEvent(Remotes.Names.WeatherChanged)
	while true do
		task.wait(Constants.INCOME_TICK_INTERVAL)
		local playersNow = Players:GetPlayers()
		BaseService.StepIncomeTick(
			Constants.INCOME_TICK_INTERVAL,
			EventService.GetActiveEventId(),
			QuestService.GetFriendCount,
			QuestService.IsServerHypeActive()
		)
		for _, p in ipairs(playersNow) do
			pushStateToUser(p.UserId)
		end

		flushTick += 1
		local dynamicFlush = CrossServerService.GetEffectiveFlushInterval()
		if flushTick >= dynamicFlush then
			flushTick = 0
			CrossServerService.FlushCommunityGoalDeltas()
			DataService.RetryEmergencySnapshots()
		end

		weatherTick += 1
		if
			Constants.DEFAULT_DYNAMIC_WEATHER_ENABLED
			and weatherTick >= 240
			and LiveOpsService.IsFlagEnabled("DynamicWeather")
		then
			weatherTick = 0
			weatherIdx = (weatherIdx % #WEATHER_CYCLE) + 1
			activeWeather = WEATHER_CYCLE[weatherIdx]
			evWeather:FireAllClients(activeWeather)
		end
	end
end)

-- Fast 4 Hz active carry, deposit, raid intercept, event animation & UNDER-MAP VOID RESCUE tick
local function stepVoidRescueWatchdog(playerList: { Player })
	local now = os.clock()
	for _, player in ipairs(playerList) do
		local char = player.Character
		if not char then
			continue
		end
		local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
		if not hrp or not hrp:IsA("BasePart") then
			continue
		end
		local pos = hrp.Position
		local radialDist = MathUtil.DistanceXZ(pos.X, pos.Z, 0, 0)
		local fellUnderMap = pos.Y < Constants.VOID_RESCUE_Y
		local driftedOutOfArena = (pos.Y < 100) and (radialDist > Constants.VOID_MAX_RADIAL_DISTANCE)
		if fellUnderMap or driftedOutOfArena then
			local uid = player.UserId
			local rescued = BaseService.TeleportPlayerHome(player)
			if not rescued then
				BaseService.SafeTeleportCharacter(player, WorldBuilder.GetSafeSpawnCFrame(), 2.5)
			end
			if (now - (lastVoidRescueAt[uid] or 0)) >= 3.0 then
				lastVoidRescueAt[uid] = now
				AuditLogService.Record(
					"LIVEOPS",
					"INFO",
					"VOID_RESCUE",
					uid,
					string.format("y=%.1f r=%.1f", pos.Y, radialDist)
				)
				sendToast(
					uid,
					"Safe Respawn",
					"You slipped off the arena — returned safely to solid ground!",
					"info"
				)
			end
		end
	end
end

task.spawn(function()
	local spawnAccum = 0
	while true do
		local dt = task.wait(0.25)
		local playerList = Players:GetPlayers()
		stepVoidRescueWatchdog(playerList)
		spawnAccum += dt
		if spawnAccum >= Constants.CREATURE_SPAWN_INTERVAL then
			spawnAccum = 0
			CreatureService.SpawnWildCreature(nil, nil)
		end
		CreatureService.StepWildSpawns(playerList)
		RaidService.StepActiveRaids(playerList)
		EventService.Step(dt)
	end
end)

-- v2.2.0-rc1: Initialize SocialService, ServerHealthService & guarded infrastructure remotes
bootStep("SocialService.Init", function()
	SocialService.Init({
		OnToast = function(uid, title, body, kind)
			sendToast(uid, title, body, kind)
		end,
		OnFriendJoinNotice = function(uid, friendName, pct)
			sendToast(uid, "🤝 Freund beigetreten!", `{friendName} spielt mit dir! (+{pct}% Bonus)`, "gold")
		end,
	})
end)

bootStep("ServerHealthService.Init", function()
	ServerHealthService.Init({
		GetActiveBaseCount = BaseService.GetActiveBaseCount,
		GetActiveCreatureCount = function()
			local n = 0
			for _ in pairs(CreatureService.GetWildSpawns()) do
				n += 1
			end
			return n
		end,
		GetPendingTxCount = EconomyLedgerService.GetPendingCount,
		GetFailedSaveCount = DataService.GetFailedSaveCount,
		GetEmergencySnapshotCount = DataService.GetEmergencySnapshotCount,
		GetRemoteVolume = SecurityService.GetRemoteVolume,
		GetCrossServerFailures = CrossServerService.GetCrossServerFailureCount,
		GetActivePartyCount = SocialService.GetPartyCount,
		GetActiveEventId = function()
			local ev = EventService.GetActiveEvent()
			return if ev then ev.Id else nil
		end,
		GetDataBackendMode = DataService.GetBackendMode,
		GetCrossServerBackendMode = CrossServerService.GetBackendMode,
	})
end)

-- Dev-only Server Health Diagnostics remote (strictly creator/Studio gated — zero PII/secrets!)
bindRemote(Remotes.Names.RequestServerHealth, function(player: Player)
	if not ServerHealthService.IsAuthorizedDeveloper(player) then
		SecurityService.RecordStrike(player, player.UserId, "Unauthorized RequestServerHealth attempt", 1)
		return
	end
	local snap = ServerHealthService.CollectSnapshot()
	Remotes.GetServerEvent(Remotes.Names.ServerHealthSnapshot):FireClient(player, snap)
end)

-- Safe private party actions (create / join / leave / prep_travel)
bindRemote(Remotes.Names.PartyAction, function(player: Player, rawAction: any, rawArg: any)
	local act = Sanitizer.ExpectEnum(rawAction, ALLOWED_PARTY_ACTIONS)
	if not act then
		return
	end
	if act == "create" then
		local ok, msg = SocialService.CreateParty(player)
		sendToast(player.UserId, "👥 Party", msg, if ok then "success" else "warning")
	elseif act == "join" then
		local code = Sanitizer.ExpectString(rawArg, 48, 3)
		if not code then
			return
		end
		local ok, msg = SocialService.JoinParty(player, code)
		sendToast(player.UserId, "👥 Party", msg, if ok then "success" else "warning")
	elseif act == "leave" then
		local ok, msg = SocialService.LeaveParty(player.UserId)
		sendToast(player.UserId, "👥 Party", msg, if ok then "info" else "warning")
	elseif act == "prep_travel" then
		local worldId = Sanitizer.ExpectString(rawArg, 40, 2) or "nexus_city"
		local ok, _, msg = SocialService.PreparePartyWorldTravel(player.UserId, worldId)
		sendToast(player.UserId, "🌍 Party Travel", msg, if ok then "success" else "warning")
	end
end)

-- Preset social interaction pings (ZERO unmoderated custom free-text chat!)
bindRemote(Remotes.Names.SocialPing, function(player: Player, rawKind: any, rawTargetUid: any)
	local kind = Sanitizer.ExpectEnum(rawKind, ALLOWED_SOCIAL_PINGS)
	if not kind then
		return
	end
	local targetUid: number? = nil
	if rawTargetUid ~= nil then
		targetUid = Sanitizer.ExpectInt(rawTargetUid, 1, 1e12)
	end
	local ok, msg = SocialService.SendPresetPing(player, kind, targetUid)
	if not ok then
		sendToast(player.UserId, "Social Ping", msg, "info")
	end
end)

-- Periodic server heartbeat publication into TTL-bounded discovery directory
task.spawn(function()
	while true do
		local plist = Players:GetPlayers()
		local uids: { number } = {}
		for _, p in ipairs(plist) do
			table.insert(uids, p.UserId)
		end
		local snap = ServerHealthService.CollectSnapshot()
		local jobId = if type((game :: any).JobId) == "string" and #(game :: any).JobId > 0
			then (game :: any).JobId
			else "local_studio"
		CrossServerService.PublishServerHeartbeat(
			jobId,
			"eu-central",
			#plist,
			Constants.MAX_PLAYERS_PER_SERVER,
			if snap.ActiveEventId ~= "none" then snap.ActiveEventId else nil,
			uids,
			snap.Grade,
			false
		)
		task.wait(Constants.SERVER_HEARTBEAT_INTERVAL_SECONDS)
	end
end)

-- 6. Graceful Server Shutdown Persistence (Flush sharded community deltas + all profiles!)
game:BindToClose(function()
	print("[SS27 Server] BindToClose: flushing cross-server deltas & all active player profiles...")
	pcall(CrossServerService.FlushCommunityGoalDeltas)
	DataService.FlushAllOnShutdown()
	AuditLogService.Record("LIVEOPS", "INFO", "SERVER_SHUTDOWN_FLUSH", 0, "clean flush complete")
	print("[SS27 Server] All profiles & deltas flushed cleanly.")
end)

local totalBootMs = math.floor((os.clock() - bootStartedAt) * 1000 + 0.5)
ServerHealthService.MarkInitialized(totalBootMs, #bootFailedSteps)
print(
	`[SS27 Server] {Constants.GAME_NAME} v{Constants.GAME_VERSION} is LIVE and ready in {totalBootMs} ms (Data={DataService.GetBackendMode()}, CrossServer={CrossServerService.GetHealth().Backend}, Plots={#WorldBuilder.GetPlotAnchors()}, FailedSteps={#bootFailedSteps})!`
)
