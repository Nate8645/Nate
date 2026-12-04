--!strict
--[[
	AuditLogService.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — Structured Security & Transaction Audit Log.

	Privacy-compliant, bounded ring buffer recording auditable server events:
	  • PURCHASE, RECEIPT_REPLAY, ENTITLEMENT_SYNC
	  • ECONOMY_MUTATION, CRAFT, FUSION, PRESTIGE
	  • SECURITY_STRIKE, AUTOFARM_ANOMALY, REPLAY_NONCE_BLOCK
	  • ADMIN_ACTION, LIVEOPS_FLAG, ROLLBACK
	  • DATA_RECOVERY, FAULT_CIRCUIT_OPEN, GDPR_RTBF

	Stores numeric UserId only (never real names, IPs, chat text, or PII).
]]

export type AuditCategory =
	"PURCHASE"
	| "ECONOMY"
	| "SECURITY"
	| "ADMIN"
	| "DATA"
	| "LIVEOPS"
	| "CLAN"
	| "TELEPORT"

export type AuditSeverity = "INFO" | "WARN" | "CRITICAL"

export type AuditEntry = {
	Seq: number,
	Timestamp: number,
	Category: AuditCategory,
	Severity: AuditSeverity,
	Action: string,
	UserId: number, -- 0 = system event
	Detail: string,
}

local MAX_RING_ENTRIES = 500
local MAX_DETAIL_LEN = 180

local AuditLogService = {}

local ring: { AuditEntry } = {}
local seq = 0
local totalDropped = 0
local nowFn: () -> number = os.clock
local categoryCounts: { [string]: number } = {}

function AuditLogService.SetClockForTesting(clockFn: () -> number)
	nowFn = clockFn
end

function AuditLogService.ResetForTesting()
	table.clear(ring)
	table.clear(categoryCounts)
	seq = 0
	totalDropped = 0
	nowFn = os.clock
end

function AuditLogService.Record(
	category: AuditCategory,
	severity: AuditSeverity,
	action: string,
	userId: number?,
	detail: string?
): AuditEntry
	seq += 1
	local cleanDetail = string.sub(tostring(detail or ""), 1, MAX_DETAIL_LEN)
	-- Strip control characters so log lines remain single-line structured records
	cleanDetail = string.gsub(cleanDetail, "[%c]", " ")
	local entry: AuditEntry = {
		Seq = seq,
		Timestamp = nowFn(),
		Category = category,
		Severity = severity,
		Action = string.sub(tostring(action), 1, 64),
		UserId = math.floor(userId or 0),
		Detail = cleanDetail,
	}
	if #ring >= MAX_RING_ENTRIES then
		table.remove(ring, 1)
		totalDropped += 1
	end
	table.insert(ring, entry)
	categoryCounts[category] = (categoryCounts[category] or 0) + 1
	return entry
end

function AuditLogService.GetRecent(limit: number?, categoryFilter: AuditCategory?): { AuditEntry }
	local maxCount = math.clamp(math.floor(limit or 50), 1, MAX_RING_ENTRIES)
	local out: { AuditEntry } = {}
	for i = #ring, 1, -1 do
		local e = ring[i]
		if categoryFilter == nil or e.Category == categoryFilter then
			table.insert(out, e)
			if #out >= maxCount then
				break
			end
		end
	end
	return out
end

function AuditLogService.GetForUser(userId: number, limit: number?): { AuditEntry }
	local target = math.floor(userId)
	local maxCount = math.clamp(math.floor(limit or 50), 1, MAX_RING_ENTRIES)
	local out: { AuditEntry } = {}
	for i = #ring, 1, -1 do
		if ring[i].UserId == target then
			table.insert(out, ring[i])
			if #out >= maxCount then
				break
			end
		end
	end
	return out
end

--- GDPR Right-To-Be-Forgotten helper: scrubs all entries linked to `userId` from active server ring.
function AuditLogService.PurgeUserEntries(userId: number): number
	local target = math.floor(userId)
	local removed = 0
	local writeIdx = 1
	for i = 1, #ring do
		if ring[i].UserId == target then
			removed += 1
		else
			if writeIdx ~= i then
				ring[writeIdx] = ring[i]
			end
			writeIdx += 1
		end
	end
	for i = writeIdx, #ring do
		ring[i] = nil :: any
	end
	return removed
end

function AuditLogService.GetStats(): {
	TotalRecorded: number,
	BufferedCount: number,
	DroppedCount: number,
	ByCategory: { [string]: number },
}
	local copy: { [string]: number } = {}
	for k, v in pairs(categoryCounts) do
		copy[k] = v
	end
	return {
		TotalRecorded = seq,
		BufferedCount = #ring,
		DroppedCount = totalDropped,
		ByCategory = copy,
	}
end

return AuditLogService
