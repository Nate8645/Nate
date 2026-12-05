--!strict
--[[
	HighlightService.luau
	STEAL & SURVIVE 2027 (v2.5.0-rc1 — GLOBAL GROWTH EDITION)
	Server-authoritative Viral Gameplay Moment & Shareable Highlight Engine.

	Tracks memorable organic gameplay events across 9 categories:
	  1. LegendaryDiscovery     2. RareMutation          3. SpectacularEvolution
	  4. BaseDefenseVictory     5. CoopBossVictory       6. HiddenBiomeDiscovery
	  7. CollectionMilestone    8. SeasonalReward        9. BaseUpgradeMilestone

	ETHICS & PERFORMANCE GUARANTEES:
	  • Rate-limited per player (`Constants.HIGHLIGHT_COOLDOWN_SECONDS = 8s`) — zero spam or network flood!
	  • Ring-buffered history (max 40 recent server highlights) — bounded O(1) memory.
	  • NEVER records players or publishes screenshots automatically! Only sets
	    `CaptureSuggested = true` so the client may show an optional screenshot button.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

export type HighlightKind =
	"LegendaryDiscovery"
	| "RareMutation"
	| "SpectacularEvolution"
	| "BaseDefenseVictory"
	| "CoopBossVictory"
	| "HiddenBiomeDiscovery"
	| "CollectionMilestone"
	| "SeasonalReward"
	| "BaseUpgradeMilestone"

export type HighlightMeta = {
	Kind: HighlightKind,
	Title: string,
	SoundKey: string,
	VfxKey: string,
	ServerBroadcast: boolean,
	CaptureSuggested: boolean,
	ColorRgb: { number },
}

export type HighlightEventRecord = {
	Id: string,
	Kind: HighlightKind,
	UserId: number,
	DisplayName: string,
	Detail: string,
	Timestamp: number,
	SoundKey: string,
	VfxKey: string,
	ServerBroadcast: boolean,
	CaptureSuggested: boolean,
}

local CATALOG: { [string]: HighlightMeta } = {
	LegendaryDiscovery = {
		Kind = "LegendaryDiscovery",
		Title = "LEGENDARY DISCOVERY!",
		SoundKey = "rare_discovery_fanfare",
		VfxKey = "rare_discovery",
		ServerBroadcast = true,
		CaptureSuggested = true,
		ColorRgb = { 255, 214, 68 },
	},
	RareMutation = {
		Kind = "RareMutation",
		Title = "RARE MUTATION FOUND!",
		SoundKey = "rare_discovery_fanfare",
		VfxKey = "mutation_flash",
		ServerBroadcast = true,
		CaptureSuggested = true,
		ColorRgb = { 188, 108, 255 },
	},
	SpectacularEvolution = {
		Kind = "SpectacularEvolution",
		Title = "APEX EVOLUTION!",
		SoundKey = "evolution_cinematic",
		VfxKey = "evolution_burst",
		ServerBroadcast = true,
		CaptureSuggested = true,
		ColorRgb = { 84, 232, 255 },
	},
	BaseDefenseVictory = {
		Kind = "BaseDefenseVictory",
		Title = "VAULT DEFENDED!",
		SoundKey = "event_victory_fanfare",
		VfxKey = "shield_pulse",
		ServerBroadcast = false,
		CaptureSuggested = true,
		ColorRgb = { 76, 224, 152 },
	},
	CoopBossVictory = {
		Kind = "CoopBossVictory",
		Title = "CO-OP TITAN DEFEATED!",
		SoundKey = "event_victory_fanfare",
		VfxKey = "boss_victory",
		ServerBroadcast = true,
		CaptureSuggested = true,
		ColorRgb = { 255, 156, 62 },
	},
	HiddenBiomeDiscovery = {
		Kind = "HiddenBiomeDiscovery",
		Title = "SECRET RELIC DISCOVERED!",
		SoundKey = "rare_discovery_fanfare",
		VfxKey = "relic_sparkle",
		ServerBroadcast = false,
		CaptureSuggested = true,
		ColorRgb = { 98, 218, 246 },
	},
	CollectionMilestone = {
		Kind = "CollectionMilestone",
		Title = "CODEX MILESTONE!",
		SoundKey = "milestone_claim",
		VfxKey = "confetti_burst",
		ServerBroadcast = true,
		CaptureSuggested = true,
		ColorRgb = { 255, 224, 102 },
	},
	SeasonalReward = {
		Kind = "SeasonalReward",
		Title = "SEASONAL REWARD UNLOCKED!",
		SoundKey = "milestone_claim",
		VfxKey = "aurora_ring",
		ServerBroadcast = false,
		CaptureSuggested = true,
		ColorRgb = { 124, 238, 232 },
	},
	BaseUpgradeMilestone = {
		Kind = "BaseUpgradeMilestone",
		Title = "CITADEL BASE UPGRADED!",
		SoundKey = "base_tier_upgrade",
		VfxKey = "upgrade_spark",
		ServerBroadcast = false,
		CaptureSuggested = true,
		ColorRgb = { 248, 198, 72 },
	},
}

local MAX_FEED_SIZE = 40

local HighlightService = {}

local nowFn: () -> number = os.clock
local seq = 0
local lastByUser: { [number]: number } = {}
local feed: { HighlightEventRecord } = {}
local countByUser: { [number]: number } = {}
local onEmitCallback: ((HighlightEventRecord) -> ())? = nil

function HighlightService.Init(onEmit: ((HighlightEventRecord) -> ())?)
	onEmitCallback = onEmit
end

function HighlightService.SetClockForTesting(fn: () -> number)
	nowFn = fn
end

function HighlightService.ResetForTesting()
	seq = 0
	table.clear(lastByUser)
	table.clear(feed)
	table.clear(countByUser)
	onEmitCallback = nil
	nowFn = os.clock
end

function HighlightService.GetCatalog(): { [string]: HighlightMeta }
	return CATALOG
end

function HighlightService.GetSupportedKinds(): { HighlightKind }
	local out: { HighlightKind } = {}
	for _, meta in pairs(CATALOG) do
		table.insert(out, meta.Kind)
	end
	table.sort(out)
	return out
end

function HighlightService.RecordHighlight(
	userId: number,
	displayName: string,
	kind: string,
	detail: string
): (boolean, HighlightEventRecord?, string?)
	if type(userId) ~= "number" or userId <= 0 then
		return false, nil, "Invalid userId"
	end
	local meta = CATALOG[kind]
	if not meta then
		return false, nil, `Unknown highlight kind: {tostring(kind)}`
	end
	local t = nowFn()
	local prev = lastByUser[userId]
	if prev and (t - prev) < Constants.HIGHLIGHT_COOLDOWN_SECONDS then
		return false, nil, "Highlight rate limit active"
	end
	lastByUser[userId] = t
	seq += 1

	local safeName = if type(displayName) == "string" and #displayName > 0
		then string.sub(displayName, 1, 32)
		else "Explorer"
	local safeDetail = if type(detail) == "string" then string.sub(detail, 1, 96) else ""

	local rec: HighlightEventRecord = {
		Id = `hl_{seq}`,
		Kind = meta.Kind,
		UserId = userId,
		DisplayName = safeName,
		Detail = safeDetail,
		Timestamp = t,
		SoundKey = meta.SoundKey,
		VfxKey = meta.VfxKey,
		ServerBroadcast = meta.ServerBroadcast,
		CaptureSuggested = meta.CaptureSuggested,
	}

	table.insert(feed, rec)
	while #feed > MAX_FEED_SIZE do
		table.remove(feed, 1)
	end
	countByUser[userId] = (countByUser[userId] or 0) + 1

	if onEmitCallback then
		pcall(onEmitCallback, rec)
	end
	return true, rec, nil
end

function HighlightService.GetRecentHighlights(limit: number?): { HighlightEventRecord }
	local cap = if type(limit) == "number" and limit > 0 then math.min(math.floor(limit), #feed) else #feed
	local out: { HighlightEventRecord } = {}
	for i = #feed - cap + 1, #feed do
		table.insert(out, feed[i])
	end
	return out
end

function HighlightService.GetUserHighlightCount(userId: number): number
	return countByUser[userId] or 0
end

function HighlightService.CleanupPlayer(userId: number)
	lastByUser[userId] = nil
	countByUser[userId] = nil
end

return HighlightService
