--!strict
--[[
	Remotes.luau
	STEAL & SURVIVE 2027 — Centralized RemoteEvent & RemoteFunction registry.
	Server creates the folder and instances deterministically at boot; client waits safely.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FOLDER_NAME = "SS27_Remotes"

local EVENT_NAMES = {
	-- Server -> Client notifications & snapshots
	StateSync = "StateSync",
	Toast = "Toast",
	SoundEvent = "SoundEvent",
	VisualEffect = "VisualEffect",
	RaidAlert = "RaidAlert",
	EventUpdate = "EventUpdate",
	GlobalAnnouncement = "GlobalAnnouncement",
	BossDamageFeedback = "BossDamageFeedback",
	Celebration = "Celebration",
	ServerMissionUpdate = "ServerMissionUpdate",
	WeatherChanged = "WeatherChanged",
	GlobalEventSync = "GlobalEventSync",
	BossPhaseUpdate = "BossPhaseUpdate",

	-- Client -> Server intents (NEVER carry trusted amounts, prices, or rewards!)
	RequestState = "RequestState",
	CollectVault = "CollectVault",
	PurchaseUpgrade = "PurchaseUpgrade",
	ActivateShield = "ActivateShield",
	ToggleCreatureLock = "ToggleCreatureLock",
	DeployCreature = "DeployCreature",
	UnequipCreature = "UnequipCreature",
	FuseCreatures = "FuseCreatures",
	ApplyTheme = "ApplyTheme",
	ToggleDecoration = "ToggleDecoration",
	ApplyCreatureSkin = "ApplyCreatureSkin",
	TriggerPrestige = "TriggerPrestige",
	TeleportHome = "TeleportHome",
	RequestDash = "RequestDash",
	RequestPurchasePass = "RequestPurchasePass",
	RequestPurchaseProduct = "RequestPurchaseProduct",
	UpdateSettings = "UpdateSettings",
	SubmitFeedback = "SubmitFeedback",
	AttackBoss = "AttackBoss",
	TriggerEmote = "TriggerEmote",
	InterceptRaider = "InterceptRaider",
	ClaimDailyQuest = "ClaimDailyQuest",
	ClaimPlaytimeReward = "ClaimPlaytimeReward",
	SkipTutorial = "SkipTutorial",
	EquipAudioMood = "EquipAudioMood",
	-- v2.0.0-rc1 social, crafting, accessibility & world travel intents
	CraftItem = "CraftItem",
	ClanAction = "ClanAction",
	WorldTeleport = "WorldTeleport",
	UpdateAccessibility = "UpdateAccessibility",
	TogglePvpOptIn = "TogglePvpOptIn",
	-- v2.0.0-rc2 inventory, purchase restoration, biome fast-travel & opt-in PvP duel intents
	ToggleCreatureFavorite = "ToggleCreatureFavorite",
	BulkLockRarity = "BulkLockRarity",
	SetInventorySort = "SetInventorySort",
	RestorePurchases = "RestorePurchases",
	FastTravelBiome = "FastTravelBiome",
	ChallengePvpDuel = "ChallengePvpDuel",
	-- v2.1.0-rc1 interactive tutorial replay & free career milestone rewards
	RestartTutorial = "RestartTutorial",
	ClaimMilestone = "ClaimMilestone",
	-- v2.2.0-rc1 global infrastructure: dev-only health diagnostics, private parties & preset social pings
	RequestServerHealth = "RequestServerHealth",
	ServerHealthSnapshot = "ServerHealthSnapshot",
	PartyAction = "PartyAction",
	SocialPing = "SocialPing",
}

local Remotes = {
	FolderName = FOLDER_NAME,
	Names = table.freeze(EVENT_NAMES),
}

function Remotes.EnsureServerRemotes(): Folder
	local existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
	local folder: Folder
	if existing and existing:IsA("Folder") then
		folder = existing
	else
		folder = Instance.new("Folder")
		folder.Name = FOLDER_NAME
		folder.Parent = ReplicatedStorage
	end

	for _, name in pairs(EVENT_NAMES) do
		if not folder:FindFirstChild(name) then
			local ev = Instance.new("RemoteEvent")
			ev.Name = name
			ev.Parent = folder
		end
	end

	return folder
end

function Remotes.GetServerEvent(name: string): RemoteEvent
	local folder = Remotes.EnsureServerRemotes()
	local inst = folder:FindFirstChild(name)
	if not inst or not inst:IsA("RemoteEvent") then
		error(`[Remotes] Missing server RemoteEvent: {name}`)
	end
	return inst
end

function Remotes.WaitForClientEvent(name: string, timeoutSeconds: number?): RemoteEvent
	local waitLimit = timeoutSeconds or 15
	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME, waitLimit)
	if not folder then
		error(`[Remotes] Timed out waiting for folder {FOLDER_NAME}`)
	end
	local inst = folder:WaitForChild(name, waitLimit)
	if not inst or not inst:IsA("RemoteEvent") then
		error(`[Remotes] Missing client RemoteEvent: {name}`)
	end
	return inst
end

return Remotes
