--!strict
--[[
	MatchmakingService.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — Global Party Matchmaking & Modern Secure Teleports.

	Strictly uses modern late-2026 Roblox TeleportService APIs:
	  • Server-side `TeleportService:TeleportAsync()` ONLY (never deprecated client `Teleport()`)
	  • Reserved servers via `HttpService:GenerateGUID(false)` + `TeleportOptions.ReservedServerId`
	    (replaces deprecated `ReserveServer`, `ReserveServerAsync`, & `ReservedServerAccessCode`!)
	  • VIP private servers via `TeleportOptions.VipServerId`
	  • `TeleportService.TeleportInitFailed` recovery & exponential backoff retry
	  • `DataModel.ServerRegion` detection (Studio 0.748+, safe fallback if unavailable)
	  • Zero sensitive currency/inventory inside TeleportData (always stored via ProfileStore!)
	  • Safe guard when sub-place `PlaceId == 0` (returns clear message instead of crashing)
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Resilience = require(Shared:WaitForChild("Util"):WaitForChild("Resilience"))
local BudgetTracker = require(Shared:WaitForChild("Util"):WaitForChild("BudgetTracker"))

local AuditLogService = require(script.Parent:WaitForChild("AuditLogService"))

export type PartyRecord = {
	PartyId: string,
	LeaderUserId: number,
	MemberUserIds: { number },
	TargetWorldId: string,
	CreatedAt: number,
	MaxMembers: number,
}

export type TeleportResult = {
	Ok: boolean,
	Reason: string,
	ReservedServerId: string?,
	Attempts: number,
}

export type ServerIdentity = {
	ServerType: "Public" | "VIP" | "Reserved",
	Region: string,
	PrivateServerId: string,
	PrivateServerOwnerId: number,
	MaxPlots: number,
}

local MAX_PARTY_SIZE = 4
local TELEPORT_COOLDOWN_SEC = 5
local MAX_TELEPORT_ATTEMPTS = 4

local MatchmakingService = {}

local partiesById: { [string]: PartyRecord } = {}
local userToPartyId: { [number]: string } = {}
local lastTeleportAt: { [number]: number } = {}
local activeTeleports: { [number]: boolean } = {}
local worldPlaceIds: { [string]: number } = {}
local recoveryTokens: { [number]: { Token: string, WorldId: string, IssuedAt: number, ExpiresAt: number } } =
	{}
local nowFn: () -> number = os.clock
local waitFn: (number) -> () = function(sec: number)
	task.wait(sec)
end
local customTeleportExec: ((number, { Player }, any) -> any)? = nil
local initFailedConnected = false
local failedTeleportRecoveries = 0

local teleportBreaker = Resilience.CreateCircuitBreaker({
	Name = "TeleportService",
	FailureThreshold = 5,
	CooldownSeconds = 30,
	HalfOpenSuccesses = 2,
})

local function makeGuid(): string
	local ok, guid = pcall(function()
		return HttpService:GenerateGUID(false)
	end)
	if ok and type(guid) == "string" and #guid > 0 then
		return guid
	end
	return `guid-{math.floor(nowFn() * 1000)}-{math.random(100000, 999999)}`
end

function MatchmakingService.DetectServerIdentity(maxPlots: number?): ServerIdentity
	local privId = ""
	local ownerId = 0
	local region = "unknown"

	pcall(function()
		local pid = (game :: any).PrivateServerId
		if type(pid) == "string" then
			privId = pid
		end
		local oid = (game :: any).PrivateServerOwnerId
		if type(oid) == "number" then
			ownerId = oid
		end
		-- Studio 0.748+ official property
		local sr = (game :: any).ServerRegion
		if type(sr) == "string" and #sr > 0 then
			region = sr
		end
	end)

	local sType: "Public" | "VIP" | "Reserved" = "Public"
	if privId ~= "" then
		sType = if ownerId > 0 then "VIP" else "Reserved"
	end

	return {
		ServerType = sType,
		Region = region,
		PrivateServerId = privId,
		PrivateServerOwnerId = ownerId,
		MaxPlots = maxPlots or 8,
	}
end

function MatchmakingService.SetWorldPlaceIds(map: { [string]: number })
	table.clear(worldPlaceIds)
	for worldId, placeId in pairs(map) do
		if type(worldId) == "string" and type(placeId) == "number" then
			worldPlaceIds[worldId] = math.max(0, math.floor(placeId))
		end
	end
end

function MatchmakingService.SetClockForTesting(clockFn: () -> number, mockWaitFn: ((number) -> ())?)
	nowFn = clockFn
	if mockWaitFn then
		waitFn = mockWaitFn
	end
	teleportBreaker = Resilience.CreateCircuitBreaker({
		Name = "TeleportService",
		FailureThreshold = 5,
		CooldownSeconds = 30,
		HalfOpenSuccesses = 2,
		ClockFn = nowFn,
	})
end

function MatchmakingService.SetTeleportExecutorForTesting(fn: ((number, { Player }, any) -> any)?)
	customTeleportExec = fn
end

function MatchmakingService.ResetForTesting()
	table.clear(partiesById)
	table.clear(userToPartyId)
	table.clear(lastTeleportAt)
	table.clear(activeTeleports)
	table.clear(worldPlaceIds)
	table.clear(recoveryTokens)
	failedTeleportRecoveries = 0
	customTeleportExec = nil
	nowFn = os.clock
	waitFn = function(_sec: number) end
	teleportBreaker = Resilience.CreateCircuitBreaker({
		Name = "TeleportService",
		FailureThreshold = 5,
		CooldownSeconds = 30,
		HalfOpenSuccesses = 2,
		ClockFn = nowFn,
	})
end

-- ============================================================================
-- Friend Group / Party Management (up to 4 players per party)
-- ============================================================================

function MatchmakingService.CreateParty(
	leader: Player,
	targetWorldId: string?
): (boolean, PartyRecord | string)
	if userToPartyId[leader.UserId] then
		return false, "You are already in a party. Leave your current party first."
	end
	local partyId = `pty_{makeGuid()}`
	local rec: PartyRecord = {
		PartyId = partyId,
		LeaderUserId = leader.UserId,
		MemberUserIds = { leader.UserId },
		TargetWorldId = targetWorldId or "nexus_city",
		CreatedAt = nowFn(),
		MaxMembers = MAX_PARTY_SIZE,
	}
	partiesById[partyId] = rec
	userToPartyId[leader.UserId] = partyId
	return true, rec
end

function MatchmakingService.JoinParty(player: Player, partyId: string): (boolean, string)
	if userToPartyId[player.UserId] then
		return false, "Already in a party."
	end
	local party = partiesById[partyId]
	if not party then
		return false, "Party not found."
	end
	if #party.MemberUserIds >= party.MaxMembers then
		return false, `Party is full ({party.MaxMembers}/{party.MaxMembers}).`
	end
	table.insert(party.MemberUserIds, player.UserId)
	userToPartyId[player.UserId] = partyId
	return true, "Joined party!"
end

function MatchmakingService.LeaveParty(userId: number): boolean
	local partyId = userToPartyId[userId]
	if not partyId then
		return false
	end
	userToPartyId[userId] = nil
	local party = partiesById[partyId]
	if not party then
		return true
	end
	for i, uid in ipairs(party.MemberUserIds) do
		if uid == userId then
			table.remove(party.MemberUserIds, i)
			break
		end
	end
	if #party.MemberUserIds == 0 then
		partiesById[partyId] = nil
	elseif party.LeaderUserId == userId then
		-- Promote next member smoothly so parties never orphan
		party.LeaderUserId = party.MemberUserIds[1]
	end
	return true
end

function MatchmakingService.GetPartyForUser(userId: number): PartyRecord?
	local pid = userToPartyId[userId]
	return if pid then partiesById[pid] else nil
end

function MatchmakingService.CleanupPlayer(userId: number)
	MatchmakingService.LeaveParty(userId)
	activeTeleports[userId] = nil
	lastTeleportAt[userId] = nil
end

-- ============================================================================
-- Modern Secure Server-Side Teleportation (Public, Reserved GUID, VIP)
-- ============================================================================

export type TeleportMode = "Public" | "Reserved" | "VIP"

export type SafeTeleportRequest = {
	PlaceId: number,
	Players: { Player },
	Mode: TeleportMode?,
	ReservedServerId: string?, -- if Mode == "Reserved" and omitted, generates a fresh GUID!
	VipServerId: string?, -- required when Mode == "VIP"
	PublicServerInstanceId: string?, -- optional join-friend public server JobId
	WorldId: string?, -- non-sensitive routing hint ONLY (never currencies/items!)
	OnBeforeTeleportFlush: ((player: Player) -> ())?, -- save ProfileStore BEFORE teleport!
}

function MatchmakingService.TeleportPlayersSafe(req: SafeTeleportRequest): TeleportResult
	local placeId = math.floor(req.PlaceId or 0)
	if placeId <= 0 then
		return {
			Ok = false,
			Reason = "Sub-place PlaceId is not configured yet (ID == 0 in Worlds.luau).",
			ReservedServerId = nil,
			Attempts = 0,
		}
	end
	if #req.Players == 0 then
		return { Ok = false, Reason = "No players specified.", ReservedServerId = nil, Attempts = 0 }
	end

	local mode: TeleportMode = req.Mode or "Public"
	if mode == "VIP" and (not req.VipServerId or #req.VipServerId == 0) then
		return {
			Ok = false,
			Reason = "VIP teleport requires VipServerId.",
			ReservedServerId = nil,
			Attempts = 0,
		}
	end

	local t = nowFn()
	for _, p in ipairs(req.Players) do
		if activeTeleports[p.UserId] then
			return {
				Ok = false,
				Reason = `Player {p.UserId} already has a teleport in flight.`,
				ReservedServerId = nil,
				Attempts = 0,
			}
		end
		if (t - (lastTeleportAt[p.UserId] or -999)) < TELEPORT_COOLDOWN_SEC then
			return {
				Ok = false,
				Reason = "Please wait a few seconds before teleporting again.",
				ReservedServerId = nil,
				Attempts = 0,
			}
		end
	end

	if not BudgetTracker.TryConsume("Teleport", #req.Players, true) then
		return {
			Ok = false,
			Reason = "Teleport rate budget temporarily full; please retry.",
			ReservedServerId = nil,
			Attempts = 0,
		}
	end

	-- Build modern TeleportOptions (NEVER uses deprecated ReserveServerAsync / access codes!)
	local options: any = Instance.new("TeleportOptions")
	local reservedGuid: string? = nil
	if mode == "Reserved" then
		reservedGuid = if req.ReservedServerId and #req.ReservedServerId > 0
			then req.ReservedServerId
			else makeGuid()
		options.ReservedServerId = reservedGuid
	elseif mode == "VIP" then
		options.VipServerId = req.VipServerId
	elseif req.PublicServerInstanceId and #req.PublicServerInstanceId > 0 then
		options.ServerInstanceId = req.PublicServerInstanceId
	end

	-- Pass ONLY non-sensitive UI/routing hints in TeleportData (client can inspect TeleportData!)
	if req.WorldId and type(options.SetTeleportData) == "function" then
		pcall(function()
			options:SetTeleportData({
				TargetWorldId = tostring(req.WorldId),
				SchemaHint = 3,
			})
		end)
	end

	-- Mark in-flight & flush ProfileStore BEFORE leaving server
	for _, p in ipairs(req.Players) do
		activeTeleports[p.UserId] = true
		if req.OnBeforeTeleportFlush then
			pcall(req.OnBeforeTeleportFlush, p)
		end
	end

	local ok, errOrRes, attempts = Resilience.RetryWithBackoff(function()
		local cbOk, cbRes = teleportBreaker:Execute(function()
			if customTeleportExec then
				return customTeleportExec(placeId, req.Players, options)
			end
			return TeleportService:TeleportAsync(placeId, req.Players, options)
		end)
		if not cbOk then
			error(tostring(cbRes))
		end
		return cbRes
	end, {
		MaxAttempts = MAX_TELEPORT_ATTEMPTS,
		BaseDelaySeconds = 1.0,
		MaxDelaySeconds = 12.0,
		JitterRatio = 0.2,
		WaitFn = waitFn,
		ShouldRetry = function(errMsg: string): boolean
			-- Do not retry hard circuit-open or unauthorized failures
			return not string.find(errMsg, "CircuitBreaker", 1, true)
				and not string.find(errMsg, "Unauthorized", 1, true)
		end,
	})

	for _, p in ipairs(req.Players) do
		activeTeleports[p.UserId] = nil
		if ok then
			lastTeleportAt[p.UserId] = nowFn()
		end
	end

	if ok then
		AuditLogService.Record(
			"TELEPORT",
			"INFO",
			"TELEPORT_OK",
			req.Players[1].UserId,
			`mode={mode} place={placeId} count={#req.Players} world={req.WorldId or "main"}`
		)
		return {
			Ok = true,
			Reason = "Teleport initiated",
			ReservedServerId = reservedGuid,
			Attempts = attempts,
		}
	end

	AuditLogService.Record(
		"TELEPORT",
		"WARN",
		"TELEPORT_FAIL",
		req.Players[1].UserId,
		`mode={mode} place={placeId} err={tostring(errOrRes)}`
	)
	return {
		Ok = false,
		Reason = tostring(errOrRes),
		ReservedServerId = reservedGuid,
		Attempts = attempts,
	}
end

function MatchmakingService.TeleportPartyToWorld(
	leader: Player,
	worldId: string,
	mode: TeleportMode?,
	onBeforeFlush: ((Player) -> ())?
): TeleportResult
	local placeId = worldPlaceIds[worldId] or 0
	local party = MatchmakingService.GetPartyForUser(leader.UserId)
	local group: { Player } = {}
	if party then
		if party.LeaderUserId ~= leader.UserId then
			return {
				Ok = false,
				Reason = "Only the party leader can teleport the group.",
				ReservedServerId = nil,
				Attempts = 0,
			}
		end
		for _, uid in ipairs(party.MemberUserIds) do
			local p = Players:GetPlayerByUserId(uid)
			if p then
				table.insert(group, p)
			end
		end
	else
		table.insert(group, leader)
	end

	return MatchmakingService.TeleportPlayersSafe({
		PlaceId = placeId,
		Players = group,
		Mode = mode or "Public",
		WorldId = worldId,
		OnBeforeTeleportFlush = onBeforeFlush,
	})
end

--- Issues a short-lived non-sensitive reconnect/server-recovery token before cross-place hops.
function MatchmakingService.IssueRecoveryToken(userId: number, worldId: string, ttlSeconds: number?): string
	local t = nowFn()
	local ttl = math.clamp(math.floor(ttlSeconds or 300), 30, 900)
	local tok = `rec_{makeGuid()}`
	recoveryTokens[userId] = {
		Token = tok,
		WorldId = tostring(worldId or "nexus_city"),
		IssuedAt = t,
		ExpiresAt = t + ttl,
	}
	return tok
end

function MatchmakingService.ConsumeRecoveryToken(userId: number, token: string): (boolean, string?)
	local rec = recoveryTokens[userId]
	if not rec then
		return false, nil
	end
	recoveryTokens[userId] = nil
	if rec.Token ~= token or nowFn() > rec.ExpiresAt then
		return false, nil
	end
	return true, rec.WorldId
end

function MatchmakingService.GetHealth()
	local partyCount = 0
	for _ in pairs(partiesById) do
		partyCount += 1
	end
	local tokenCount = 0
	for _ in pairs(recoveryTokens) do
		tokenCount += 1
	end
	return {
		ActiveParties = partyCount,
		PendingRecoveryTokens = tokenCount,
		FailedTeleportRecoveries = failedTeleportRecoveries,
		Breaker = teleportBreaker:GetMetrics(),
	}
end

function MatchmakingService.Init()
	if initFailedConnected then
		return
	end
	pcall(function()
		local sig = (TeleportService :: any).TeleportInitFailed
		if sig and type(sig.Connect) == "function" then
			initFailedConnected = true
			sig:Connect(function(player: Player, teleportResult: any, errorMessage: string)
				activeTeleports[player.UserId] = nil
				failedTeleportRecoveries += 1
				AuditLogService.Record(
					"TELEPORT",
					"WARN",
					"TELEPORT_INIT_FAILED",
					player.UserId,
					`result={tostring(teleportResult)} msg={tostring(errorMessage)}`
				)
			end)
		end
	end)
end

return MatchmakingService
