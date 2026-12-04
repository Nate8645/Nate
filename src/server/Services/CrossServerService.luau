--!strict
--[[
	CrossServerService.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — Sharded Cross-Server Communication Layer.

	Bridges Roblox MessagingService (best-effort fan-out, <= 1 KiB, <= 80-char topic)
	and MemoryStoreService (low-latency ephemeral state, TTL <= 45d) with:
	  • 64-way key sharding for global community goals (avoids ~5,000 W/min per-key throttle!)
	  • Sliding-window BudgetTracker enforcement (unified May 2026 MessagingService limits)
	  • CircuitBreakers for both MessagingService & MemoryStoreService (graceful local fallback)
	  • Inbound message nonce deduplication & strict payload validation
	  • Local memory loopback backend for Studio-offline & headless Luau VM tests
	  • Fault-injection switch for chaos/timeout/throttle unit testing
]]

local HttpService = game:GetService("HttpService")
local MessagingService = game:GetService("MessagingService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Resilience = require(Shared:WaitForChild("Util"):WaitForChild("Resilience"))
local BudgetTracker = require(Shared:WaitForChild("Util"):WaitForChild("BudgetTracker"))

local AuditLogService = require(script.Parent:WaitForChild("AuditLogService"))

export type GlobalAnnouncementMsg = {
	Kind: "RareDrop" | "WorldEvent" | "CommunityGoal" | "LiveOpsSync" | "Maintenance",
	Text: string,
	Color: { number }?,
	Nonce: string,
	ServerId: string,
	SentAt: number,
}

export type CrossServerCallbacks = {
	OnGlobalAnnouncement: ((msg: GlobalAnnouncementMsg) -> ())?,
	OnLiveOpsReload: ((configVersion: number) -> ())?,
	OnMaintenanceNotice: ((enabled: boolean, message: string) -> ())?,
}

local TOPIC_PREFIX = "SS27_V2_"
local TOPIC_ANNOUNCE = `{TOPIC_PREFIX}ANNOUNCE`
local TOPIC_LIVEOPS = `{TOPIC_PREFIX}LIVEOPS`
local COMMUNITY_GOAL_SHARDS = 64 -- keeps per-key writes well under ~5,000 W/min even at 1M CCU!
local DEFAULT_CACHE_TTL = 20
local MAX_NONCES = 256
local BROADCAST_COOLDOWN_SEC = 5

local CrossServerService = {}

local callbacks: CrossServerCallbacks = {}
local nowFn: () -> number = os.clock
local useMemoryBackend = true
local injectMessagingFailure = false
local injectMemoryFailure = false
local serverInstanceId = "local_srv_1"
local lastBroadcastAt = -999

local msgBreaker = Resilience.CreateCircuitBreaker({
	Name = "MessagingService",
	FailureThreshold = 4,
	CooldownSeconds = 30,
	HalfOpenSuccesses = 2,
})
local memBreaker = Resilience.CreateCircuitBreaker({
	Name = "MemoryStoreService",
	FailureThreshold = 4,
	CooldownSeconds = 25,
	HalfOpenSuccesses = 2,
})

local seenNonces = Resilience.CreateTtlCache(MAX_NONCES, 120)
local readCache = Resilience.CreateTtlCache(128, DEFAULT_CACHE_TTL)

-- Local test/fallback stores (sharded identically to real MemoryStore!)
local mockShards: { [string]: number } = {}
local mockSortedMaps: { [string]: { [string]: number } } = {}
local mockSubscribers: { [string]: { (any) -> () } } = {}
local pendingGoalDelta: { [string]: number } = {}
local subscribedCount = 0

local function rebuildBreakers()
	msgBreaker = Resilience.CreateCircuitBreaker({
		Name = "MessagingService",
		FailureThreshold = 4,
		CooldownSeconds = 30,
		HalfOpenSuccesses = 2,
		ClockFn = nowFn,
	})
	memBreaker = Resilience.CreateCircuitBreaker({
		Name = "MemoryStoreService",
		FailureThreshold = 4,
		CooldownSeconds = 25,
		HalfOpenSuccesses = 2,
		ClockFn = nowFn,
	})
	seenNonces = Resilience.CreateTtlCache(MAX_NONCES, 120, nowFn)
	readCache = Resilience.CreateTtlCache(128, DEFAULT_CACHE_TTL, nowFn)
end

local function estimatePayloadBytes(data: any): number
	local ok, encoded = pcall(function()
		return HttpService:JSONEncode(data)
	end)
	if ok and type(encoded) == "string" then
		return #encoded
	end
	if type(data) == "string" then
		return #data
	end
	-- Conservative fallback approximation when JSONEncode isn't mocked
	local size = 32
	if type(data) == "table" then
		for k, v in pairs(data) do
			size += #tostring(k) + #tostring(v) + 8
		end
	end
	return size
end

function CrossServerService.ValidateTopic(topic: string): (boolean, string?)
	if type(topic) ~= "string" or #topic == 0 then
		return false, "Empty topic"
	end
	if #topic > BudgetTracker.LIMITS.MESSAGING_MAX_TOPIC_CHARS then
		return false, `Topic exceeds {BudgetTracker.LIMITS.MESSAGING_MAX_TOPIC_CHARS} chars`
	end
	if string.find(topic, "[%c%s]") then
		return false, "Topic contains invalid whitespace/control chars"
	end
	return true, nil
end

function CrossServerService.ValidatePayload(payload: any): (boolean, number, string?)
	local bytes = estimatePayloadBytes(payload)
	if bytes > BudgetTracker.LIMITS.MESSAGING_MAX_PAYLOAD_BYTES then
		return false,
			bytes,
			`Payload {bytes} B exceeds {BudgetTracker.LIMITS.MESSAGING_MAX_PAYLOAD_BYTES} B limit`
	end
	return true, bytes, nil
end

function CrossServerService.GetShardCount(): number
	return COMMUNITY_GOAL_SHARDS
end

function CrossServerService.SetClockForTesting(clockFn: () -> number)
	nowFn = clockFn
	rebuildBreakers()
end

function CrossServerService.SetFaultInjectionForTesting(failMessaging: boolean, failMemoryStore: boolean)
	injectMessagingFailure = failMessaging == true
	injectMemoryFailure = failMemoryStore == true
end

function CrossServerService.ResetForTesting()
	table.clear(mockShards)
	table.clear(mockSortedMaps)
	table.clear(mockSubscribers)
	table.clear(pendingGoalDelta)
	subscribedCount = 0
	lastBroadcastAt = -999
	injectMessagingFailure = false
	injectMemoryFailure = false
	useMemoryBackend = true
	nowFn = os.clock
	serverInstanceId = "test_srv_1"
	rebuildBreakers()
end

local function handleIncomingAnnouncement(raw: any)
	if type(raw) ~= "table" then
		return
	end
	local data = if type(raw.Data) == "table" then raw.Data else raw
	local nonce = tostring(data.Nonce or "")
	if #nonce == 0 or #nonce > 64 then
		return
	end
	-- Ignore duplicates & echoes from this same server
	if seenNonces:Get(nonce) then
		return
	end
	seenNonces:Set(nonce, true, 120)
	if data.ServerId == serverInstanceId then
		return
	end
	local text = tostring(data.Text or "")
	if #text == 0 or #text > 240 then
		return
	end
	local kind = tostring(data.Kind or "WorldEvent")
	if kind == "Maintenance" and callbacks.OnMaintenanceNotice then
		callbacks.OnMaintenanceNotice(data.Enabled == true, text)
	elseif callbacks.OnGlobalAnnouncement then
		callbacks.OnGlobalAnnouncement({
			Kind = kind :: any,
			Text = text,
			Color = if type(data.Color) == "table" then data.Color else nil,
			Nonce = nonce,
			ServerId = tostring(data.ServerId or ""),
			SentAt = tonumber(data.SentAt) or nowFn(),
		})
	end
end

local function handleIncomingLiveOps(raw: any)
	if type(raw) ~= "table" then
		return
	end
	local data = if type(raw.Data) == "table" then raw.Data else raw
	local nonce = tostring(data.Nonce or "")
	if #nonce > 0 then
		if seenNonces:Get(nonce) then
			return
		end
		seenNonces:Set(nonce, true, 120)
	end
	local ver = tonumber(data.ConfigVersion)
	if ver and callbacks.OnLiveOpsReload then
		callbacks.OnLiveOpsReload(math.floor(ver))
	end
end

function CrossServerService.Subscribe(topic: string, handler: (any) -> ()): (boolean, string?)
	local okTopic, errTopic = CrossServerService.ValidateTopic(topic)
	if not okTopic then
		return false, errTopic
	end
	local budgetOk = BudgetTracker.TryConsume("MessagingSubscribe", 1, false)
	if not budgetOk then
		return false, "MessagingSubscribe budget exceeded"
	end

	local execOk, execRes = msgBreaker:Execute(function()
		if injectMessagingFailure then
			error("Injected MessagingService subscribe failure")
		end
		if useMemoryBackend then
			local list = mockSubscribers[topic]
			if not list then
				list = {}
				mockSubscribers[topic] = list
			end
			table.insert(list, handler)
			return true
		end
		MessagingService:SubscribeAsync(topic, handler)
		return true
	end)

	if execOk then
		subscribedCount += 1
		return true, nil
	end
	return false, tostring(execRes)
end

function CrossServerService.Publish(topic: string, payload: any, isCritical: boolean?): (boolean, string?)
	local okTopic, errTopic = CrossServerService.ValidateTopic(topic)
	if not okTopic then
		return false, errTopic
	end
	local okSize, _, errSize = CrossServerService.ValidatePayload(payload)
	if not okSize then
		return false, errSize
	end
	local budgetOk = BudgetTracker.TryConsume("MessagingPublish", 1, isCritical)
	if not budgetOk then
		return false, "MessagingPublish budget soft-cap reached"
	end

	local execOk, execRes = msgBreaker:Execute(function()
		if injectMessagingFailure then
			error("Injected MessagingService publish failure")
		end
		if useMemoryBackend then
			local subs = mockSubscribers[topic]
			if subs then
				for _, fn in ipairs(subs) do
					pcall(fn, { Data = payload, Sent = nowFn() })
				end
			end
			return true
		end
		MessagingService:PublishAsync(topic, payload)
		return true
	end)

	if not execOk then
		AuditLogService.Record("DATA", "WARN", "MESSAGING_PUBLISH_FAIL", 0, tostring(execRes))
		return false, tostring(execRes)
	end
	return true, nil
end

function CrossServerService.BroadcastRareDrop(
	displayName: string,
	speciesName: string,
	rarityId: string,
	variantId: string
): (boolean, string?)
	local t = nowFn()
	if (t - lastBroadcastAt) < BROADCAST_COOLDOWN_SEC then
		return false, "Server broadcast cooldown active"
	end
	local cleanPlayer = string.sub(tostring(displayName), 1, 28)
	local cleanSpecies = string.sub(tostring(speciesName), 1, 32)
	local nonce = `{serverInstanceId}_{math.floor(t * 1000)}_{math.random(1000, 9999)}`
	local msg: GlobalAnnouncementMsg = {
		Kind = "RareDrop",
		Text = `🌌 GLOBAL: {cleanPlayer} caught a {variantId} {cleanSpecies} ({rarityId})!`,
		Color = { 120, 255, 248 },
		Nonce = nonce,
		ServerId = serverInstanceId,
		SentAt = t,
	}
	local ok, err = CrossServerService.Publish(TOPIC_ANNOUNCE, msg, false)
	if ok then
		lastBroadcastAt = t
	end
	return ok, err
end

--- Buffers community-goal contribution in memory; call `FlushCommunityGoalDeltas()` every 15–30s
--- to batch hundreds of player actions into ONE sharded MemoryStore write!
function CrossServerService.QueueCommunityGoalDelta(goalId: string, amount: number)
	if type(goalId) ~= "string" or #goalId == 0 or type(amount) ~= "number" then
		return
	end
	if amount <= 0 or amount ~= amount or amount == math.huge then
		return
	end
	pendingGoalDelta[goalId] = (pendingGoalDelta[goalId] or 0) + math.floor(amount)
end

function CrossServerService.FlushCommunityGoalDeltas(): (number, number)
	local flushed = 0
	local failed = 0
	for goalId, delta in pairs(pendingGoalDelta) do
		if delta > 0 then
			-- Shard by serverInstanceId across 64 keys to eliminate global hot keys!
			local shardKey =
				Resilience.MakeShardedKey(`goal_{goalId}`, serverInstanceId, COMMUNITY_GOAL_SHARDS)
			local budgetOk = BudgetTracker.TryConsume("MemoryStoreUnits", 2, false)
			if not budgetOk then
				failed += 1
			else
				local ok, err = memBreaker:Execute(function()
					if injectMemoryFailure then
						error("Injected MemoryStore update failure")
					end
					if useMemoryBackend then
						mockShards[shardKey] = (mockShards[shardKey] or 0) + delta
						return mockShards[shardKey]
					end
					local hm = MemoryStoreService:GetHashMap("SS27_CommunityGoals")
					return hm:UpdateAsync(shardKey, function(oldVal: any)
						return (tonumber(oldVal) or 0) + delta
					end, 86400 * 7)
				end)
				if ok then
					pendingGoalDelta[goalId] = nil
					readCache:Delete(`goal_total_{goalId}`)
					flushed += 1
				else
					failed += 1
					AuditLogService.Record("DATA", "WARN", "MEMORYSTORE_FLUSH_FAIL", 0, tostring(err))
				end
			end
		end
	end
	return flushed, failed
end

--- Reads cached sum of all 64 shards (in production, prefer sampling or TTL >= 60s on MemoryStore).
function CrossServerService.GetCommunityGoalTotal(goalId: string): (number, boolean)
	local cacheKey = `goal_total_{goalId}`
	local cached = readCache:Get(cacheKey)
	if cached ~= nil then
		return cached :: number, true
	end

	local total = 0
	local ok = memBreaker:Execute(function()
		if injectMemoryFailure then
			error("Injected MemoryStore read failure")
		end
		if useMemoryBackend then
			for i = 0, COMMUNITY_GOAL_SHARDS - 1 do
				total += mockShards[`goal_{goalId}_s{i}`] or 0
			end
			return total
		end
		local hm = MemoryStoreService:GetHashMap("SS27_CommunityGoals")
		for i = 0, COMMUNITY_GOAL_SHARDS - 1 do
			if not BudgetTracker.TryConsume("MemoryStoreUnits", 1, false) then
				break
			end
			local v = hm:GetAsync(`goal_{goalId}_s{i}`)
			total += tonumber(v) or 0
		end
		return total
	end)

	if ok then
		readCache:Set(cacheKey, total, 45)
		return total, false
	end
	return 0, false
end

--- Submits a score to a seasonal or clan MemoryStoreSortedMap (throttled + TTL).
function CrossServerService.UpdateSortedScore(
	mapName: string,
	key: string,
	score: number,
	ttlSeconds: number?
): (boolean, string?)
	if type(score) ~= "number" or score ~= score or score == math.huge or score < 0 then
		return false, "Invalid score"
	end
	if not BudgetTracker.TryConsume("MemoryStoreUnits", 1, false) then
		return false, "MemoryStore budget soft-cap reached"
	end
	local ttl = math.clamp(math.floor(ttlSeconds or 86400 * 30), 60, 86400 * 45)
	local ok, err = memBreaker:Execute(function()
		if injectMemoryFailure then
			error("Injected MemoryStore sorted-map failure")
		end
		if useMemoryBackend then
			local m = mockSortedMaps[mapName]
			if not m then
				m = {}
				mockSortedMaps[mapName] = m
			end
			m[key] = score
			return true
		end
		local sm = MemoryStoreService:GetSortedMap(mapName)
		sm:SetAsync(key, score, ttl, score)
		return true
	end)
	return ok, if ok then nil else tostring(err)
end

function CrossServerService.GetTopScores(mapName: string, limit: number?): { { Key: string, Score: number } }
	local topN = math.clamp(math.floor(limit or 10), 1, 50)
	local cacheKey = `top_{mapName}_{topN}`
	local cached = readCache:Get(cacheKey)
	if cached ~= nil then
		return cached :: any
	end
	if not BudgetTracker.TryConsume("MemoryStoreUnits", topN, false) then
		return {}
	end
	local out: { { Key: string, Score: number } } = {}
	local ok = memBreaker:Execute(function()
		if injectMemoryFailure then
			error("Injected MemoryStore GetRange failure")
		end
		if useMemoryBackend then
			local m = mockSortedMaps[mapName] or {}
			for k, v in pairs(m) do
				table.insert(out, { Key = k, Score = v })
			end
			table.sort(out, function(a, b)
				return a.Score > b.Score
			end)
			while #out > topN do
				table.remove(out)
			end
			return true
		end
		local sm = MemoryStoreService:GetSortedMap(mapName)
		local items = sm:GetRangeAsync(Enum.SortDirection.Descending, topN)
		for _, item in ipairs(items) do
			table.insert(out, { Key = tostring(item.key), Score = tonumber(item.value) or 0 })
		end
		return true
	end)
	if ok then
		readCache:Set(cacheKey, out, 30)
	end
	return out
end

--- Helper for multi-server unit tests: inject a simulated message from another server.
function CrossServerService.SimulateRemoteMessageForTesting(topic: string, payload: any)
	local subs = mockSubscribers[topic]
	if subs then
		for _, fn in ipairs(subs) do
			fn({ Data = payload, Sent = nowFn() })
		end
	end
end

function CrossServerService.GetHealth()
	return {
		Backend = if useMemoryBackend then "MemoryFallback" else "RobloxCloud",
		ServerId = serverInstanceId,
		Subscriptions = subscribedCount,
		MessagingBreaker = msgBreaker:GetMetrics(),
		MemoryStoreBreaker = memBreaker:GetMetrics(),
		CacheStats = readCache:GetStats(),
	}
end

function CrossServerService.Init(cbs: CrossServerCallbacks?, forceMemoryMode: boolean?)
	callbacks = cbs or {}
	local jobIdOk, jobId = pcall(function()
		return (game :: any).JobId
	end)
	if jobIdOk and type(jobId) == "string" and #jobId > 0 then
		serverInstanceId = string.sub(jobId, 1, 24)
	else
		serverInstanceId = `local_{math.random(10000, 99999)}`
	end

	if forceMemoryMode == true then
		useMemoryBackend = true
	else
		local canCloud = pcall(function()
			return type((MessagingService :: any).SubscribeAsync) == "function"
				and type((MemoryStoreService :: any).GetHashMap) == "function"
				and (game :: any).PlaceId ~= nil
				and (game :: any).PlaceId > 0
		end)
		useMemoryBackend = not canCloud
	end

	CrossServerService.Subscribe(TOPIC_ANNOUNCE, handleIncomingAnnouncement)
	CrossServerService.Subscribe(TOPIC_LIVEOPS, handleIncomingLiveOps)
end

CrossServerService.Topics = table.freeze({
	ANNOUNCE = TOPIC_ANNOUNCE,
	LIVEOPS = TOPIC_LIVEOPS,
})

return CrossServerService
