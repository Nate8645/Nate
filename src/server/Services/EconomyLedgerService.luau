--!strict
--[[
	EconomyLedgerService.luau
	STEAL & SURVIVE 2027 (v2.2.0-rc1 — GLOBAL INFRASTRUCTURE EDITION)
	Server-authoritative Economy Transaction Ledger & Duplicate-Transaction Guard.

	Audits every source and sink of:
	  • Energy, Shards (Gems), CosmeticPrisms, Resources, Creatures, Cosmetics
	Guarantees:
	  • Unique Transaction IDs (txId) with bounded dedup cache (blocks replay/double-spend)
	  • Rejects NaN, ±Inf, negative deltas, non-finite amounts & balances over MAX_CURRENCY_BALANCE
	  • Pending in-flight transaction tracking for ServerHealthService & disconnect rollback
	  • Source / sink rollups for live economy balancing diagnostics
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

export type AssetKind =
	"Energy"
	| "Shards"
	| "CosmeticPrisms"
	| "VaultEnergy"
	| "Resource"
	| "Creature"
	| "Cosmetic"
export type Direction = "CREDIT" | "DEBIT" | "TRANSFER" | "ROLLBACK"

export type LedgerEntry = {
	TxId: string,
	Timestamp: number,
	UserId: number,
	Asset: AssetKind,
	Direction: Direction,
	Amount: number,
	BalanceAfter: number,
	Reason: string,
	Meta: string?,
}

export type SourceSinkSummary = {
	TotalCredited: number,
	TotalDebited: number,
	NetFlow: number,
	TxCount: number,
	ByReason: { [string]: { In: number, Out: number, Count: number } },
}

local MAX_LEDGER_ENTRIES = 500
local MAX_DEDUP_IDS = 1024

local EconomyLedgerService = {}

local ledger: { LedgerEntry } = {}
local seenTx: { [string]: number } = {}
local seenOrder: { string } = {}
local pendingTx: { [string]: { UserId: number, Kind: string, StartedAt: number } } = {}
local totalsByAsset: { [string]: SourceSinkSummary } = {}
local txSeq = 0
local duplicateBlockedCount = 0
local rejectedInvalidCount = 0
local nowFn: () -> number = os.clock

local function isValidPositiveAmount(amount: any): boolean
	if type(amount) ~= "number" then
		return false
	end
	if amount ~= amount or amount == math.huge or amount == -math.huge then
		return false
	end
	if amount <= 0 then
		return false
	end
	if amount > Constants.MAX_CURRENCY_BALANCE then
		return false
	end
	return true
end

local function isValidBalance(val: any): boolean
	if type(val) ~= "number" then
		return false
	end
	if val ~= val or val == math.huge or val == -math.huge then
		return false
	end
	return val >= 0 and val <= Constants.MAX_CURRENCY_BALANCE
end

local function getOrInitSummary(asset: string): SourceSinkSummary
	local s = totalsByAsset[asset]
	if not s then
		s = {
			TotalCredited = 0,
			TotalDebited = 0,
			NetFlow = 0,
			TxCount = 0,
			ByReason = {},
		}
		totalsByAsset[asset] = s
	end
	return s
end

local function markTxSeen(txId: string)
	if seenTx[txId] ~= nil then
		return
	end
	seenTx[txId] = nowFn()
	table.insert(seenOrder, txId)
	if #seenOrder > MAX_DEDUP_IDS then
		local oldest = table.remove(seenOrder, 1)
		if oldest then
			seenTx[oldest] = nil
		end
	end
end

function EconomyLedgerService.SetClockForTesting(fn: () -> number)
	nowFn = fn
end

function EconomyLedgerService.ResetForTesting()
	table.clear(ledger)
	table.clear(seenTx)
	table.clear(seenOrder)
	table.clear(pendingTx)
	table.clear(totalsByAsset)
	txSeq = 0
	duplicateBlockedCount = 0
	rejectedInvalidCount = 0
	nowFn = os.clock
end

function EconomyLedgerService.GenerateTxId(prefix: string, userId: number?): string
	txSeq += 1
	local uid = if type(userId) == "number" then math.floor(userId) else 0
	return `{prefix}_{uid}_{math.floor(nowFn() * 1000)}_{txSeq}`
end

function EconomyLedgerService.HasTransaction(txId: string): boolean
	return seenTx[txId] ~= nil
end

function EconomyLedgerService.BeginPending(txId: string, userId: number, kind: string): boolean
	if type(txId) ~= "string" or #txId == 0 then
		return false
	end
	if seenTx[txId] ~= nil or pendingTx[txId] ~= nil then
		duplicateBlockedCount += 1
		return false
	end
	pendingTx[txId] = {
		UserId = userId,
		Kind = kind,
		StartedAt = nowFn(),
	}
	return true
end

function EconomyLedgerService.EndPending(txId: string, commitSeen: boolean?)
	pendingTx[txId] = nil
	if commitSeen == true then
		markTxSeen(txId)
	end
end

function EconomyLedgerService.GetPendingCount(): number
	local n = 0
	for _ in pairs(pendingTx) do
		n += 1
	end
	return n
end

function EconomyLedgerService.Record(
	txId: string,
	userId: number,
	asset: AssetKind,
	direction: Direction,
	amount: number,
	balanceAfter: number,
	reason: string,
	meta: string?
): (boolean, string?)
	if type(txId) ~= "string" or #txId < 3 then
		rejectedInvalidCount += 1
		return false, "Invalid txId"
	end
	if seenTx[txId] ~= nil then
		duplicateBlockedCount += 1
		return false, `Duplicate transaction blocked: {txId}`
	end
	if not isValidPositiveAmount(amount) then
		rejectedInvalidCount += 1
		return false, "Invalid transaction amount (must be finite & > 0)"
	end
	if not isValidBalance(balanceAfter) then
		rejectedInvalidCount += 1
		return false, "Invalid post-transaction balance (negative or overflow)"
	end

	markTxSeen(txId)
	pendingTx[txId] = nil

	local entry: LedgerEntry = {
		TxId = txId,
		Timestamp = nowFn(),
		UserId = userId,
		Asset = asset,
		Direction = direction,
		Amount = amount,
		BalanceAfter = balanceAfter,
		Reason = reason,
		Meta = meta,
	}
	table.insert(ledger, entry)
	if #ledger > MAX_LEDGER_ENTRIES then
		table.remove(ledger, 1)
	end

	local s = getOrInitSummary(asset)
	s.TxCount += 1
	local rBucket = s.ByReason[reason]
	if not rBucket then
		rBucket = { In = 0, Out = 0, Count = 0 }
		s.ByReason[reason] = rBucket
	end
	rBucket.Count += 1
	if direction == "CREDIT" or direction == "ROLLBACK" then
		s.TotalCredited += amount
		s.NetFlow += amount
		rBucket.In += amount
	elseif direction == "DEBIT" then
		s.TotalDebited += amount
		s.NetFlow -= amount
		rBucket.Out += amount
	end

	return true, nil
end

--- Safe atomic server-side currency credit with idempotency txId & anti-overflow clamping.
function EconomyLedgerService.ApplyCredit(
	txId: string,
	userId: number,
	container: { [string]: any },
	fieldName: "Energy" | "Shards" | "CosmeticPrisms" | "VaultEnergy",
	amount: number,
	reason: string,
	meta: string?
): (boolean, number, string?)
	if seenTx[txId] ~= nil then
		duplicateBlockedCount += 1
		return false, tonumber(container[fieldName]) or 0, "Duplicate credit transaction blocked"
	end
	if not isValidPositiveAmount(amount) then
		rejectedInvalidCount += 1
		return false, tonumber(container[fieldName]) or 0, "Invalid credit amount"
	end
	local current = container[fieldName]
	if not isValidBalance(current) then
		rejectedInvalidCount += 1
		return false, 0, "Corrupt source balance"
	end
	local whole = math.floor(amount)
	if whole <= 0 then
		rejectedInvalidCount += 1
		return false, current, "Credit rounds to zero"
	end
	local nextBal = math.min(Constants.MAX_CURRENCY_BALANCE, current + whole)
	local actualDelta = nextBal - current
	if actualDelta <= 0 then
		rejectedInvalidCount += 1
		return false, current, "Balance at maximum ceiling"
	end
	container[fieldName] = nextBal
	local ok, err =
		EconomyLedgerService.Record(txId, userId, fieldName, "CREDIT", actualDelta, nextBal, reason, meta)
	if not ok then
		container[fieldName] = current
		return false, current, err
	end
	return true, nextBal, nil
end

--- Safe atomic server-side currency debit (rejects overdraft, negative amounts & replay!).
function EconomyLedgerService.ApplyDebit(
	txId: string,
	userId: number,
	container: { [string]: any },
	fieldName: "Energy" | "Shards" | "CosmeticPrisms" | "VaultEnergy",
	amount: number,
	reason: string,
	meta: string?
): (boolean, number, string?)
	if seenTx[txId] ~= nil then
		duplicateBlockedCount += 1
		return false, tonumber(container[fieldName]) or 0, "Duplicate debit transaction blocked"
	end
	if not isValidPositiveAmount(amount) then
		rejectedInvalidCount += 1
		return false, tonumber(container[fieldName]) or 0, "Invalid debit amount"
	end
	local current = container[fieldName]
	if not isValidBalance(current) then
		rejectedInvalidCount += 1
		return false, 0, "Corrupt source balance"
	end
	local whole = math.floor(amount)
	if whole <= 0 then
		rejectedInvalidCount += 1
		return false, current, "Debit rounds to zero"
	end
	if current < whole then
		rejectedInvalidCount += 1
		return false, current, "Insufficient balance"
	end
	local nextBal = current - whole
	container[fieldName] = nextBal
	local ok, err =
		EconomyLedgerService.Record(txId, userId, fieldName, "DEBIT", whole, nextBal, reason, meta)
	if not ok then
		container[fieldName] = current
		return false, current, err
	end
	return true, nextBal, nil
end

function EconomyLedgerService.GetRecentEntries(limit: number?): { LedgerEntry }
	local want = math.clamp(limit or 25, 1, MAX_LEDGER_ENTRIES)
	local out: { LedgerEntry } = {}
	local startIdx = math.max(1, #ledger - want + 1)
	for i = startIdx, #ledger do
		table.insert(out, ledger[i])
	end
	return out
end

function EconomyLedgerService.GetSummary(asset: AssetKind?): any
	if asset then
		return getOrInitSummary(asset)
	end
	return totalsByAsset
end

function EconomyLedgerService.GetDiagnostics(): {
	LedgerSize: number,
	SeenTxCount: number,
	PendingCount: number,
	DuplicatesBlocked: number,
	InvalidRejected: number,
}
	return {
		LedgerSize = #ledger,
		SeenTxCount = #seenOrder,
		PendingCount = EconomyLedgerService.GetPendingCount(),
		DuplicatesBlocked = duplicateBlockedCount,
		InvalidRejected = rejectedInvalidCount,
	}
end

return EconomyLedgerService
