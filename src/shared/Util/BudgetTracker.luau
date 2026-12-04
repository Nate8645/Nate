--!strict
--[[
	BudgetTracker.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — Official 2026 Roblox Service Budget Monitor.

	Tracks sliding-window (60 s) API consumption against verified official Roblox
	limits (updated May 11, 2026 for MessagingService & July 29, 2026 for DataStores)
	so a single server self-throttles BEFORE hitting engine errors (e.g. 301–306,
	PartitionRequestsOverLimit, DataStructureRequestsOverLimit).

	Sources:
	  • DataStoreService (July 29, 2026 unified Open Cloud + Engine limits):
	    - Experience reads/min : 300 + 40 * CCU
	    - Experience writes/min: 300 + 20 * CCU
	    - Server default R/W   : 60 + 40 * players
	    - Ordered writes/server: 30 + 5 * players
	    - Storage quota        : 500 MB + 1 MB * lifetimePlayers
	    - Max value size       : 4 MB; pending queue cap: 30/type
	  • MemoryStoreService (2026):
	    - Request units/min    : 1,000 + 120 * CCU (game-level)
	    - Memory quota         : 64 KB + 1.2 KB * CCU
	    - Single map/queue cap : 100,000 RU/min, 100 MB, 1,000,000 items
	    - Per-partition soft   : ~30,000 RU/min
	    - HashMap per-key soft : ~5,000 writes/min, ~15,000 reads/min
	  • MessagingService (May 11, 2026 unified Open Cloud + Engine limits):
	    - Sent per server/min  : 600 + 240 * players
	    - Recv per topic/min   : 40 + 80 * servers
	    - Recv entire game/min : 400 + 200 * servers
	    - Subscriptions/server : 20 + 8 * players
	    - Max payload / topic  : 1,024 chars (1 KiB) / 80 chars
]]

export type BucketKind =
	"DataStoreRead"
	| "DataStoreWrite"
	| "OrderedWrite"
	| "MemoryStoreUnits"
	| "MessagingPublish"
	| "MessagingSubscribe"
	| "Teleport"

export type BudgetSnapshot = {
	Kind: BucketKind,
	UsedInWindow: number,
	LimitPerMinute: number,
	SoftCapPerMinute: number,
	Utilization: number,
	Overloaded: boolean,
}

local BudgetTracker = {}

-- Exported official 2026 Roblox platform constants (single source of truth!)
BudgetTracker.LIMITS = table.freeze({
	DATASTORE_EXP_READ_BASE = 300,
	DATASTORE_EXP_READ_PER_CCU = 40,
	DATASTORE_EXP_WRITE_BASE = 300,
	DATASTORE_EXP_WRITE_PER_CCU = 20,
	DATASTORE_SERVER_BASE = 60,
	DATASTORE_SERVER_PER_PLAYER = 40,
	ORDERED_WRITE_BASE = 30,
	ORDERED_WRITE_PER_PLAYER = 5,
	DATASTORE_STORAGE_BASE_MB = 500,
	DATASTORE_STORAGE_PER_USER_MB = 1,
	DATASTORE_MAX_VALUE_BYTES = 4 * 1024 * 1024,
	DATASTORE_MAX_QUEUE_PENDING = 30,

	MEMORYSTORE_RU_BASE = 1000,
	MEMORYSTORE_RU_PER_CCU = 120,
	MEMORYSTORE_MEM_BASE_KB = 64,
	MEMORYSTORE_MEM_PER_CCU_KB = 1.2,
	MEMORYSTORE_SINGLE_STRUCT_RU_PER_MIN = 100000,
	MEMORYSTORE_PARTITION_SOFT_RU_PER_MIN = 30000,
	MEMORYSTORE_HASHMAP_KEY_WRITE_PER_MIN = 5000,
	MEMORYSTORE_HASHMAP_KEY_READ_PER_MIN = 15000,

	MESSAGING_SEND_BASE = 600,
	MESSAGING_SEND_PER_PLAYER = 240,
	MESSAGING_RECV_TOPIC_BASE = 40,
	MESSAGING_RECV_TOPIC_PER_SERVER = 80,
	MESSAGING_RECV_GAME_BASE = 400,
	MESSAGING_RECV_GAME_PER_SERVER = 200,
	MESSAGING_SUBS_BASE = 20,
	MESSAGING_SUBS_PER_PLAYER = 8,
	MESSAGING_SUB_REQ_PER_MIN = 240,
	MESSAGING_MAX_PAYLOAD_BYTES = 1024,
	MESSAGING_MAX_TOPIC_CHARS = 80,

	-- Safety margin: self-throttle non-critical work at 75%, shed medium-priority at 90%
	SOFT_CAP_RATIO = 0.75,
	HARD_SHED_RATIO = 0.90,
	WINDOW_SECONDS = 60,
})

export type HealthGrade = "HEALTHY" | "DEGRADED" | "CRITICAL"

local ALL_BUCKETS: { BucketKind } = {
	"DataStoreRead",
	"DataStoreWrite",
	"OrderedWrite",
	"MemoryStoreUnits",
	"MessagingPublish",
	"MessagingSubscribe",
	"Teleport",
}

local nowFn: () -> number = os.clock
local playerCountFn: () -> number = function()
	return 1
end

type EventStamp = { At: number, Cost: number }
local windows: { [string]: { EventStamp } } = {}

local function getServerLimit(kind: BucketKind, playerCount: number): number
	local p = math.max(0, math.floor(playerCount))
	local L = BudgetTracker.LIMITS
	if kind == "DataStoreRead" then
		-- Reserve headroom against experience-wide 40/CCU when server runs full
		return math.min(L.DATASTORE_SERVER_BASE + L.DATASTORE_SERVER_PER_PLAYER * p, 300 + 36 * p)
	elseif kind == "DataStoreWrite" then
		-- Experience-wide write budget is 20 * CCU/min; stay inside safe per-server share!
		return math.max(15, 18 * math.max(1, p))
	elseif kind == "OrderedWrite" then
		return L.ORDERED_WRITE_BASE + L.ORDERED_WRITE_PER_PLAYER * p
	elseif kind == "MemoryStoreUnits" then
		-- Per-server safe share of 120 * CCU/min game quota
		return math.max(60, 100 * math.max(1, p))
	elseif kind == "MessagingPublish" then
		return L.MESSAGING_SEND_BASE + L.MESSAGING_SEND_PER_PLAYER * p
	elseif kind == "MessagingSubscribe" then
		return L.MESSAGING_SUB_REQ_PER_MIN
	elseif kind == "Teleport" then
		return 40 + 10 * p
	end
	return 60
end

local function pruneAndSum(kind: BucketKind): number
	local list = windows[kind]
	if not list then
		return 0
	end
	local cutoff = nowFn() - BudgetTracker.LIMITS.WINDOW_SECONDS
	local writeIdx = 1
	local sum = 0
	for i = 1, #list do
		local entry = list[i]
		if entry.At > cutoff then
			if writeIdx ~= i then
				list[writeIdx] = entry
			end
			writeIdx += 1
			sum += entry.Cost
		end
	end
	for i = writeIdx, #list do
		list[i] = nil :: any
	end
	return sum
end

function BudgetTracker.Configure(opts: { ClockFn: (() -> number)?, PlayerCountFn: (() -> number)? })
	if opts.ClockFn then
		nowFn = opts.ClockFn
	end
	if opts.PlayerCountFn then
		playerCountFn = opts.PlayerCountFn
	end
end

function BudgetTracker.ResetForTesting()
	table.clear(windows)
	nowFn = os.clock
	playerCountFn = function()
		return 1
	end
end

--- Attempts to reserve `cost` request units in the 60s window.
--- When `isCritical == true` (e.g. purchase save or player leave flush), permits up to 100% hard limit;
--- non-critical work (e.g. leaderboard poll, routine cache refresh) stops at SOFT_CAP_RATIO (75%).
function BudgetTracker.TryConsume(
	kind: BucketKind,
	cost: number?,
	isCritical: boolean?
): (boolean, BudgetSnapshot)
	if cost ~= nil and (type(cost) ~= "number" or cost <= 0 or cost ~= cost or cost == math.huge) then
		local used = pruneAndSum(kind)
		local hardLimit = getServerLimit(kind, playerCountFn())
		local softCap = math.max(1, math.floor(hardLimit * BudgetTracker.LIMITS.SOFT_CAP_RATIO))
		return false,
			{
				Kind = kind,
				UsedInWindow = used,
				LimitPerMinute = hardLimit,
				SoftCapPerMinute = softCap,
				Utilization = used / math.max(1, hardLimit),
				Overloaded = false,
			}
	end
	local units = math.max(1, math.floor(cost or 1))
	local used = pruneAndSum(kind)
	local hardLimit = getServerLimit(kind, playerCountFn())
	local softCap = math.max(1, math.floor(hardLimit * BudgetTracker.LIMITS.SOFT_CAP_RATIO))
	local ceiling = if isCritical then hardLimit else softCap

	if (used + units) > ceiling then
		return false,
			{
				Kind = kind,
				UsedInWindow = used,
				LimitPerMinute = hardLimit,
				SoftCapPerMinute = softCap,
				Utilization = used / math.max(1, hardLimit),
				Overloaded = true,
			}
	end

	local list = windows[kind]
	if not list then
		list = {}
		windows[kind] = list
	end
	table.insert(list, { At = nowFn(), Cost = units })

	local newUsed = used + units
	return true,
		{
			Kind = kind,
			UsedInWindow = newUsed,
			LimitPerMinute = hardLimit,
			SoftCapPerMinute = softCap,
			Utilization = newUsed / math.max(1, hardLimit),
			Overloaded = newUsed >= softCap,
		}
end

function BudgetTracker.GetSnapshot(kind: BucketKind): BudgetSnapshot
	local used = pruneAndSum(kind)
	local hardLimit = getServerLimit(kind, playerCountFn())
	local softCap = math.max(1, math.floor(hardLimit * BudgetTracker.LIMITS.SOFT_CAP_RATIO))
	return {
		Kind = kind,
		UsedInWindow = used,
		LimitPerMinute = hardLimit,
		SoftCapPerMinute = softCap,
		Utilization = used / math.max(1, hardLimit),
		Overloaded = used >= softCap,
	}
end

--- Pure helper: computes experience-wide official 2026 platform quotas for any CCU target.
function BudgetTracker.ComputeExperienceQuotas(ccu: number, playersPerServer: number, lifetimeUsers: number?)
	local c = math.max(0, math.floor(ccu))
	local pps = math.max(1, math.floor(playersPerServer))
	local servers = math.ceil(c / pps)
	local ltu = math.max(c, math.floor(lifetimeUsers or c * 15))
	local L = BudgetTracker.LIMITS
	return {
		CCU = c,
		PlayersPerServer = pps,
		EstimatedServers = servers,
		DataStoreReadsPerMin = L.DATASTORE_EXP_READ_BASE + L.DATASTORE_EXP_READ_PER_CCU * c,
		DataStoreWritesPerMin = L.DATASTORE_EXP_WRITE_BASE + L.DATASTORE_EXP_WRITE_PER_CCU * c,
		DataStoreStorageMB = L.DATASTORE_STORAGE_BASE_MB + L.DATASTORE_STORAGE_PER_USER_MB * ltu,
		MemoryStoreUnitsPerMin = L.MEMORYSTORE_RU_BASE + L.MEMORYSTORE_RU_PER_CCU * c,
		MemoryStoreMemoryKB = L.MEMORYSTORE_MEM_BASE_KB + L.MEMORYSTORE_MEM_PER_CCU_KB * c,
		MessagingRecvPerTopicPerMin = L.MESSAGING_RECV_TOPIC_BASE
			+ L.MESSAGING_RECV_TOPIC_PER_SERVER * servers,
		MessagingRecvGamePerMin = L.MESSAGING_RECV_GAME_BASE + L.MESSAGING_RECV_GAME_PER_SERVER * servers,
	}
end

--- Detects official March/July 2026 Roblox DataStore / MemoryStore throttle error codes.
function BudgetTracker.IsThrottleError(errText: any): boolean
	if type(errText) ~= "string" then
		return false
	end
	local lower = string.lower(errText)
	return string.find(lower, "gameserverthrottled", 1, true) ~= nil
		or string.find(lower, "experiencethrottled", 1, true) ~= nil
		or string.find(lower, "partitionrequestsoverlimit", 1, true) ~= nil
		or string.find(lower, "datastructurerequestsoverlimit", 1, true) ~= nil
		or string.find(lower, "throttl", 1, true) ~= nil
		or string.find(lower, "ratelimit", 1, true) ~= nil
		or string.find(lower, "429", 1, true) ~= nil
		or string.find(lower, "503", 1, true) ~= nil
end

--- Returns backpressure multiplier (>= 1.0) so callers dynamically stretch flush/sync intervals.
function BudgetTracker.GetBackpressureMultiplier(kind: BucketKind): number
	local snap = BudgetTracker.GetSnapshot(kind)
	if snap.Utilization >= BudgetTracker.LIMITS.HARD_SHED_RATIO then
		return 4.0
	elseif snap.Utilization >= BudgetTracker.LIMITS.SOFT_CAP_RATIO then
		return 2.0
	elseif snap.Utilization >= 0.50 then
		return 1.35
	end
	return 1.0
end

--- Aggregated health snapshot across all 7 official 2026 platform buckets.
function BudgetTracker.GetSystemHealth(): {
	Grade: HealthGrade,
	MaxUtilization: number,
	ThrottledBuckets: { string },
	Snapshots: { [string]: BudgetSnapshot },
}
	local snapshots: { [string]: BudgetSnapshot } = {}
	local throttled: { string } = {}
	local maxUtil = 0
	for _, kind in ipairs(ALL_BUCKETS) do
		local snap = BudgetTracker.GetSnapshot(kind)
		snapshots[kind] = snap
		if snap.Utilization > maxUtil then
			maxUtil = snap.Utilization
		end
		if snap.Overloaded then
			table.insert(throttled, kind)
		end
	end
	local grade: HealthGrade = "HEALTHY"
	if maxUtil >= BudgetTracker.LIMITS.HARD_SHED_RATIO then
		grade = "CRITICAL"
	elseif #throttled > 0 or maxUtil >= BudgetTracker.LIMITS.SOFT_CAP_RATIO then
		grade = "DEGRADED"
	end
	return {
		Grade = grade,
		MaxUtilization = maxUtil,
		ThrottledBuckets = throttled,
		Snapshots = snapshots,
	}
end

--- Estimates storage overage risk (July 2026: 500 MB + 1 MB * lifetime users; 2-week grace before Robux fee!).
function BudgetTracker.EvaluateStorageQuota(lifetimeUsers: number, avgProfileKB: number)
	local ltu = math.max(1, math.floor(lifetimeUsers))
	local kb = math.max(0, avgProfileKB)
	local limitMB = BudgetTracker.LIMITS.DATASTORE_STORAGE_BASE_MB
		+ BudgetTracker.LIMITS.DATASTORE_STORAGE_PER_USER_MB * ltu
	local usedMB = (ltu * kb) / 1024
	local ratio = usedMB / math.max(1, limitMB)
	return {
		UsedMB = usedMB,
		LimitMB = limitMB,
		Utilization = ratio,
		InOverage = usedMB > limitMB,
	}
end

return BudgetTracker
