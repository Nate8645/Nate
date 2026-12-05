--!strict
--[[
	ServerHealthService.luau
	STEAL & SURVIVE 2027 (v2.2.0-rc1 — GLOBAL INFRASTRUCTURE EDITION)
	Structured, Privacy-Safe Server Diagnostics & Health Grading.

	SECURITY:
	• Strictly restricts remote health telemetry to authorized Studio/Creator users.
	• Normal players receive rejection and zero internal diagnostics.
	• NEVER emits API keys, DataStore tokens, receipts, IP addresses, or player PII.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local BudgetTracker = require(Shared:WaitForChild("Util"):WaitForChild("BudgetTracker"))

export type HealthGrade = "HEALTHY" | "DEGRADED" | "CRITICAL"

export type HealthProviders = {
	GetActiveBaseCount: (() -> number)?,
	GetActiveCreatureCount: (() -> number)?,
	GetPendingTxCount: (() -> number)?,
	GetFailedSaveCount: (() -> number)?,
	GetEmergencySnapshotCount: (() -> number)?,
	GetRemoteVolume: (() -> { Total: number, Throttled: number, TopAction: string? })?,
	GetCrossServerFailures: (() -> number)?,
	GetActivePartyCount: (() -> number)?,
	GetActiveEventId: (() -> string?)?,
	GetDataBackendMode: (() -> string)?,
	GetCrossServerBackendMode: (() -> string)?,
}

export type ServerHealthSnapshot = {
	Version: string,
	Grade: HealthGrade,
	UptimeSeconds: number,
	Initialized: boolean,
	BootDurationMs: number,
	FailedBootSteps: number,
	ActivePlayers: number,
	MaxPlayers: number,
	ActiveBases: number,
	ActiveWildCreatures: number,
	ActiveParties: number,
	PendingTransactions: number,
	FailedSaves: number,
	EmergencySnapshots: number,
	RemoteCallsTotal: number,
	RemoteCallsThrottled: number,
	TopRemoteAction: string,
	CrossServerFailures: number,
	ActiveEventId: string,
	DataBackend: string,
	CrossServerBackend: string,
	LuaHeapKb: number,
	TotalMemoryMb: number,
	DataStoreBudgetHealth: string,
	MemoryStoreBudgetHealth: string,
	MessagingBudgetHealth: string,
}

local ServerHealthService = {}

local providers: HealthProviders = {}
local startedAt = os.clock()
local initialized = false
local bootDurationMs = 0
local failedBootSteps = 0
local explicitAdmins: { [number]: boolean } = {}
local nowFn: () -> number = os.clock

function ServerHealthService.Init(p: HealthProviders?)
	providers = p or {}
	startedAt = nowFn()
end

function ServerHealthService.SetClockForTesting(fn: () -> number)
	nowFn = fn
	startedAt = fn()
end

function ServerHealthService.ResetForTesting()
	providers = {}
	initialized = false
	bootDurationMs = 0
	failedBootSteps = 0
	table.clear(explicitAdmins)
	nowFn = os.clock
	startedAt = nowFn()
end

function ServerHealthService.MarkInitialized(durationMs: number, failedSteps: number)
	initialized = true
	bootDurationMs = math.max(0, math.floor(durationMs))
	failedBootSteps = math.max(0, math.floor(failedSteps))
end

function ServerHealthService.SetAuthorizedAdminForTesting(userId: number, allowed: boolean)
	if allowed then
		explicitAdmins[userId] = true
	else
		explicitAdmins[userId] = nil
	end
end

--- Strict authorization check: Studio local playtest owner OR live experience CreatorId OR explicit admin.
function ServerHealthService.IsAuthorizedDeveloper(player: Player): boolean
	if not player then
		return false
	end
	if explicitAdmins[player.UserId] == true then
		return true
	end
	local okCreator, creatorId = pcall(function()
		return (game :: any).CreatorId
	end)
	if okCreator and type(creatorId) == "number" and creatorId > 0 and player.UserId == creatorId then
		return true
	end
	-- In unpublished Roblox Studio Play Solo (PlaceId == 0, local UserId <= 0 or negative test clients), allow Studio host only when explicitly creator or singleplayer test
	local okStudio, isUnpubStudio = pcall(function()
		return RunService:IsStudio() and ((game :: any).PlaceId or 0) <= 0
	end)
	if okStudio and isUnpubStudio == true and player.UserId <= 0 then
		return true
	end
	return false
end

local function readMemoryStats(): (number, number)
	local heapKb = 0
	local okGc, valGc = pcall(function()
		return (gcinfo :: any)()
	end)
	if okGc and type(valGc) == "number" then
		heapKb = math.floor(valGc)
	end
	local totalMb = 0
	local okStats, valMb = pcall(function()
		local statsSvc = game:GetService("Stats")
		return (statsSvc :: any):GetTotalMemoryUsageMb()
	end)
	if okStats and type(valMb) == "number" then
		totalMb = math.floor(valMb * 10 + 0.5) / 10
	end
	return heapKb, totalMb
end

local function readBudgetStatus(serviceKey: string): string
	local ok, status = pcall(function()
		if type((BudgetTracker :: any).GetHealth) == "function" then
			return (BudgetTracker :: any).GetHealth(serviceKey)
		end
		if type((BudgetTracker :: any).GetSummary) == "function" then
			local s = (BudgetTracker :: any).GetSummary()
			if type(s) == "table" and s[serviceKey] then
				return tostring(s[serviceKey].Status or "HEALTHY")
			end
		end
		return "HEALTHY"
	end)
	if ok and type(status) == "string" and #status > 0 then
		return status
	end
	return "HEALTHY"
end

function ServerHealthService.CollectSnapshot(): ServerHealthSnapshot
	local activePlayers = #Players:GetPlayers()
	local activeBases = if providers.GetActiveBaseCount then providers.GetActiveBaseCount() else 0
	local activeCreatures = if providers.GetActiveCreatureCount then providers.GetActiveCreatureCount() else 0
	local activeParties = if providers.GetActivePartyCount then providers.GetActivePartyCount() else 0
	local pendingTx = if providers.GetPendingTxCount then providers.GetPendingTxCount() else 0
	local failedSaves = if providers.GetFailedSaveCount then providers.GetFailedSaveCount() else 0
	local emergencySnaps = if providers.GetEmergencySnapshotCount
		then providers.GetEmergencySnapshotCount()
		else 0
	local csFailures = if providers.GetCrossServerFailures then providers.GetCrossServerFailures() else 0
	local remVol = if providers.GetRemoteVolume
		then providers.GetRemoteVolume()
		else { Total = 0, Throttled = 0, TopAction = "none" }
	local dsHealth = readBudgetStatus("DataStore")
	local msHealth = readBudgetStatus("MemoryStore")
	local msgHealth = readBudgetStatus("Messaging")
	local heapKb, totalMb = readMemoryStats()

	local grade: HealthGrade = "HEALTHY"
	if not initialized or failedBootSteps > 0 or failedSaves >= 5 or dsHealth == "CRITICAL" then
		grade = "CRITICAL"
	elseif
		failedSaves > 0
		or emergencySnaps > 0
		or csFailures >= 3
		or dsHealth == "DEGRADED"
		or msHealth == "CRITICAL"
	then
		grade = "DEGRADED"
	end

	return {
		Version = Constants.GAME_VERSION,
		Grade = grade,
		UptimeSeconds = math.max(0, math.floor(nowFn() - startedAt)),
		Initialized = initialized,
		BootDurationMs = bootDurationMs,
		FailedBootSteps = failedBootSteps,
		ActivePlayers = activePlayers,
		MaxPlayers = Constants.MAX_PLAYERS_PER_SERVER,
		ActiveBases = activeBases,
		ActiveWildCreatures = activeCreatures,
		ActiveParties = activeParties,
		PendingTransactions = pendingTx,
		FailedSaves = failedSaves,
		EmergencySnapshots = emergencySnaps,
		RemoteCallsTotal = remVol.Total or 0,
		RemoteCallsThrottled = remVol.Throttled or 0,
		TopRemoteAction = tostring(remVol.TopAction or "none"),
		CrossServerFailures = csFailures,
		ActiveEventId = tostring(
			(if providers.GetActiveEventId then providers.GetActiveEventId() else nil) or "none"
		),
		DataBackend = if providers.GetDataBackendMode then providers.GetDataBackendMode() else "unknown",
		CrossServerBackend = if providers.GetCrossServerBackendMode
			then providers.GetCrossServerBackendMode()
			else "unknown",
		LuaHeapKb = heapKb,
		TotalMemoryMb = totalMb,
		DataStoreBudgetHealth = dsHealth,
		MemoryStoreBudgetHealth = msHealth,
		MessagingBudgetHealth = msgHealth,
	}
end

return ServerHealthService
