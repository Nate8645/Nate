--!strict
--[[
	RevenueAnalyticsService.luau
	STEAL & SURVIVE 2027 (v2.4.0-rc1 — ROBUX MONETIZATION & BUSINESS EMPIRE)
	Privacy-conscious, zero-PII revenue, funnel & retention analytics service.

	Tracks:
	  • Daily Active Users (DAU) & Monthly Active Users (MAU) (hashed / numeric count only)
	  • Returning players (D1 / multi-session cohort tracking)
	  • Average session duration (seconds)
	  • Tutorial completion count & rate
	  • Shop visits (total & unique visitors)
	  • Purchase attempts, verified completions & purchase failures (categorized by reason)
	  • Purchase conversion rate, ARPPU (revenue/paying user), ARPDAU (revenue/active user)
	  • Product popularity leaderboard (Gross Robux & 70% Net Creator-Earned Robux)
	  • Explicit DataOrigin = "REAL_RUNTIME" tag (strictly separated from simulator output!)
	  • Creator / Studio-gated export — never exposes internal revenue telemetry to players!
]]

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

export type ProductStat = {
	Key: string,
	Purchases: number,
	GrossRobux: number,
	NetCreatorRobux: number,
}

export type AnalyticsDashboard = {
	DataOrigin: "REAL_RUNTIME",
	EnvironmentMode: "STUDIO_TEST" | "PRODUCTION",
	UtcDayKey: string,
	UtcMonthKey: string,
	NewPlayers: number,
	DAU: number,
	MAU: number,
	ReturningPlayers: number,
	ReturnRate: number,
	D1Retained: number,
	D7Retained: number,
	D30Retained: number,
	BounceUnder60s: number,
	Bounce61To180s: number,
	BounceRateUnder60s: number,
	CompletedSessions: number,
	AvgSessionDurationSec: number,
	TutorialCompletions: number,
	TutorialCompletionRate: number,
	FirstCreatureCollections: number,
	FirstBaseUpgrades: number,
	FriendInvitesSent: number,
	VerifiedInviteJoins: number,
	CoopObjectivesCompleted: number,
	LiveEventParticipants: number,
	HighlightsTriggered: number,
	TechnicalErrors: number,
	AvgServerFrameMs: number,
	ShopVisitsTotal: number,
	UniqueShopVisitors: number,
	PurchaseAttempts: number,
	VerifiedPurchases: number,
	UniquePayingUsers: number,
	PurchaseConversionRate: number,
	GrossRobuxTotal: number,
	NetCreatorRobuxTotal: number,
	ARPPU_GrossRobux: number,
	ARPDAU_GrossRobux: number,
	EstimatedStandardDevExUSD: number,
	FailureCounts: { [string]: number },
	TopProducts: { ProductStat },
}

local RevenueAnalyticsService = {}

local clockFn: () -> number = os.time
local dauSet: { [string]: { [number]: boolean } } = {}
local mauSet: { [string]: { [number]: boolean } } = {}
local returningSet: { [number]: boolean } = {}
local activeSessionStart: { [number]: number } = {}
local completedSessions = 0
local totalSessionSeconds = 0
local tutorialCompletedSet: { [number]: boolean } = {}
local shopVisitsTotal = 0
local shopVisitorsSet: { [number]: boolean } = {}
local purchaseAttempts = 0
local verifiedPurchases = 0
local payingUsersSet: { [number]: boolean } = {}
local grossRobuxTotal = 0
local productStats: { [string]: ProductStat } = {}
local failureCounts: { [string]: number } = {}
-- Phase 9 (v2.5.0-rc1): Growth, Discovery (June 2026 28-day signals) & Health telemetry
local newPlayersSet: { [number]: boolean } = {}
local d1Set: { [number]: boolean } = {}
local d7Set: { [number]: boolean } = {}
local d30Set: { [number]: boolean } = {}
local firstCreatureSet: { [number]: boolean } = {}
local firstUpgradeSet: { [number]: boolean } = {}
local bounceUnder60s = 0
local bounce61To180s = 0
local friendInvitesSent = 0
local verifiedInviteJoins = 0
local coopObjectivesCompleted = 0
local liveEventParticipantsSet: { [number]: boolean } = {}
local highlightsTriggered = 0
local technicalErrors = 0
local frameSamplesCount = 0
local frameSamplesTotalMs = 0

local function getUtcKeys(): (string, string)
	local t = math.floor(clockFn())
	local dayNum = math.floor(t / 86400)
	local monthNum = math.floor(dayNum / 30)
	return `day_{dayNum}`, `month_{monthNum}`
end

local function countSet(tbl: { [number]: boolean }?): number
	if not tbl then
		return 0
	end
	local n = 0
	for _ in pairs(tbl) do
		n += 1
	end
	return n
end

function RevenueAnalyticsService.SetClockForTesting(fn: () -> number)
	clockFn = fn
end

function RevenueAnalyticsService.ResetForTesting()
	table.clear(dauSet)
	table.clear(mauSet)
	table.clear(returningSet)
	table.clear(activeSessionStart)
	completedSessions = 0
	totalSessionSeconds = 0
	table.clear(tutorialCompletedSet)
	shopVisitsTotal = 0
	table.clear(shopVisitorsSet)
	purchaseAttempts = 0
	verifiedPurchases = 0
	table.clear(payingUsersSet)
	grossRobuxTotal = 0
	table.clear(productStats)
	table.clear(failureCounts)
	table.clear(newPlayersSet)
	table.clear(d1Set)
	table.clear(d7Set)
	table.clear(d30Set)
	table.clear(firstCreatureSet)
	table.clear(firstUpgradeSet)
	bounceUnder60s = 0
	bounce61To180s = 0
	friendInvitesSent = 0
	verifiedInviteJoins = 0
	coopObjectivesCompleted = 0
	table.clear(liveEventParticipantsSet)
	highlightsTriggered = 0
	technicalErrors = 0
	frameSamplesCount = 0
	frameSamplesTotalMs = 0
	clockFn = os.time
end

function RevenueAnalyticsService.IsAuthorized(requesterUserId: number?): boolean
	if RunService:IsStudio() then
		return true
	end
	if type(requesterUserId) == "number" and requesterUserId > 0 and game.CreatorId > 0 then
		return requesterUserId == game.CreatorId
	end
	return false
end

local function pruneBucketMap(map: { [string]: { [number]: boolean } }, maxKeys: number)
	local keys: { string } = {}
	for k in pairs(map) do
		table.insert(keys, k)
	end
	if #keys <= maxKeys then
		return
	end
	table.sort(keys)
	for i = 1, #keys - maxKeys do
		map[keys[i]] = nil
	end
end

function RevenueAnalyticsService.RecordPlayerJoin(userId: number, isReturning: boolean)
	if type(userId) ~= "number" or userId <= 0 then
		return
	end
	local dayKey, monthKey = getUtcKeys()
	if not dauSet[dayKey] then
		dauSet[dayKey] = {}
		pruneBucketMap(dauSet, 31)
	end
	dauSet[dayKey][userId] = true
	if not mauSet[monthKey] then
		mauSet[monthKey] = {}
		pruneBucketMap(mauSet, 12)
	end
	mauSet[monthKey][userId] = true
	if isReturning then
		returningSet[userId] = true
	else
		newPlayersSet[userId] = true
	end
	activeSessionStart[userId] = clockFn()
end

function RevenueAnalyticsService.RecordPlayerLeave(userId: number)
	local startT = activeSessionStart[userId]
	if startT then
		local dur = math.max(0, clockFn() - startT)
		if dur < 60 then
			bounceUnder60s += 1
		elseif dur <= 180 then
			bounce61To180s += 1
		end
		totalSessionSeconds += math.min(dur, 43200) -- Clamp aberrant >12h timers
		completedSessions += 1
		activeSessionStart[userId] = nil
	end
end

function RevenueAnalyticsService.RecordRetentionCohort(userId: number, daysSinceFirstJoin: number)
	if type(userId) ~= "number" or userId <= 0 or type(daysSinceFirstJoin) ~= "number" then
		return
	end
	if daysSinceFirstJoin >= 1 then
		d1Set[userId] = true
	end
	if daysSinceFirstJoin >= 7 then
		d7Set[userId] = true
	end
	if daysSinceFirstJoin >= 30 then
		d30Set[userId] = true
	end
end

function RevenueAnalyticsService.RecordFirstCreature(userId: number)
	if type(userId) == "number" and userId > 0 then
		firstCreatureSet[userId] = true
	end
end

function RevenueAnalyticsService.RecordFirstUpgrade(userId: number)
	if type(userId) == "number" and userId > 0 then
		firstUpgradeSet[userId] = true
	end
end

function RevenueAnalyticsService.RecordFriendInviteSent()
	friendInvitesSent += 1
end

function RevenueAnalyticsService.RecordVerifiedInviteJoin()
	verifiedInviteJoins += 1
end

function RevenueAnalyticsService.RecordCoopObjectiveCompleted()
	coopObjectivesCompleted += 1
end

function RevenueAnalyticsService.RecordLiveEventParticipant(userId: number)
	if type(userId) == "number" and userId > 0 then
		liveEventParticipantsSet[userId] = true
	end
end

function RevenueAnalyticsService.RecordHighlightTriggered()
	highlightsTriggered += 1
end

function RevenueAnalyticsService.RecordTechnicalError()
	technicalErrors += 1
end

function RevenueAnalyticsService.RecordServerFrameMs(ms: number)
	if type(ms) == "number" and ms >= 0 and ms == ms and ms <= 5000 then
		frameSamplesCount += 1
		frameSamplesTotalMs += ms
	end
end

function RevenueAnalyticsService.RecordTutorialComplete(userId: number)
	if type(userId) == "number" and userId > 0 then
		tutorialCompletedSet[userId] = true
	end
end

function RevenueAnalyticsService.RecordShopVisit(userId: number)
	if type(userId) ~= "number" or userId <= 0 then
		return
	end
	shopVisitsTotal += 1
	shopVisitorsSet[userId] = true
end

function RevenueAnalyticsService.RecordPurchaseAttempt(userId: number, _productKey: string)
	if type(userId) ~= "number" or userId <= 0 then
		return
	end
	purchaseAttempts += 1
end

function RevenueAnalyticsService.RecordVerifiedPurchase(
	userId: number,
	productKey: string,
	grossRobux: number
)
	if type(userId) ~= "number" or userId <= 0 or type(grossRobux) ~= "number" or grossRobux < 0 then
		return
	end
	local safeGross = math.floor(grossRobux)
	local netCreator = math.floor(safeGross * Constants.ROBLOX_CREATOR_NET_SHARE)
	verifiedPurchases += 1
	payingUsersSet[userId] = true
	grossRobuxTotal += safeGross

	local st = productStats[productKey]
	if not st then
		st = { Key = productKey, Purchases = 0, GrossRobux = 0, NetCreatorRobux = 0 }
		productStats[productKey] = st
	end
	st.Purchases += 1
	st.GrossRobux += safeGross
	st.NetCreatorRobux += netCreator
end

function RevenueAnalyticsService.RecordPurchaseFailure(reasonCode: string)
	local key = if type(reasonCode) == "string" and #reasonCode > 0 then reasonCode else "Unknown"
	failureCounts[key] = (failureCounts[key] or 0) + 1
end

function RevenueAnalyticsService.GetDashboardSnapshot(requesterUserId: number?): AnalyticsDashboard?
	if requesterUserId ~= nil and not RevenueAnalyticsService.IsAuthorized(requesterUserId) then
		return nil
	end
	local dayKey, monthKey = getUtcKeys()
	local dau = countSet(dauSet[dayKey])
	local mau = countSet(mauSet[monthKey])
	local retCount = countSet(returningSet)
	local tutCount = countSet(tutorialCompletedSet)
	local shopUniq = countSet(shopVisitorsSet)
	local payers = countSet(payingUsersSet)
	local netTotal = math.floor(grossRobuxTotal * Constants.ROBLOX_CREATOR_NET_SHARE)

	local top: { ProductStat } = {}
	for _, st in pairs(productStats) do
		table.insert(top, {
			Key = st.Key,
			Purchases = st.Purchases,
			GrossRobux = st.GrossRobux,
			NetCreatorRobux = st.NetCreatorRobux,
		})
	end
	table.sort(top, function(a, b)
		if a.GrossRobux ~= b.GrossRobux then
			return a.GrossRobux > b.GrossRobux
		end
		return a.Purchases > b.Purchases
	end)

	local failsCopy: { [string]: number } = {}
	for k, v in pairs(failureCounts) do
		failsCopy[k] = v
	end

	return {
		DataOrigin = "REAL_RUNTIME",
		EnvironmentMode = if RunService:IsStudio() then "STUDIO_TEST" else "PRODUCTION",
		UtcDayKey = dayKey,
		UtcMonthKey = monthKey,
		NewPlayers = countSet(newPlayersSet),
		DAU = dau,
		MAU = mau,
		ReturningPlayers = retCount,
		ReturnRate = if dau > 0 then retCount / dau else 0,
		D1Retained = countSet(d1Set),
		D7Retained = countSet(d7Set),
		D30Retained = countSet(d30Set),
		BounceUnder60s = bounceUnder60s,
		Bounce61To180s = bounce61To180s,
		BounceRateUnder60s = if completedSessions > 0 then bounceUnder60s / completedSessions else 0,
		CompletedSessions = completedSessions,
		AvgSessionDurationSec = if completedSessions > 0 then totalSessionSeconds / completedSessions else 0,
		TutorialCompletions = tutCount,
		TutorialCompletionRate = if dau > 0 then tutCount / dau else 0,
		FirstCreatureCollections = countSet(firstCreatureSet),
		FirstBaseUpgrades = countSet(firstUpgradeSet),
		FriendInvitesSent = friendInvitesSent,
		VerifiedInviteJoins = verifiedInviteJoins,
		CoopObjectivesCompleted = coopObjectivesCompleted,
		LiveEventParticipants = countSet(liveEventParticipantsSet),
		HighlightsTriggered = highlightsTriggered,
		TechnicalErrors = technicalErrors,
		AvgServerFrameMs = if frameSamplesCount > 0 then frameSamplesTotalMs / frameSamplesCount else 0,
		ShopVisitsTotal = shopVisitsTotal,
		UniqueShopVisitors = shopUniq,
		PurchaseAttempts = purchaseAttempts,
		VerifiedPurchases = verifiedPurchases,
		UniquePayingUsers = payers,
		PurchaseConversionRate = if dau > 0 then payers / dau else 0,
		GrossRobuxTotal = grossRobuxTotal,
		NetCreatorRobuxTotal = netTotal,
		ARPPU_GrossRobux = if payers > 0 then grossRobuxTotal / payers else 0,
		ARPDAU_GrossRobux = if dau > 0 then grossRobuxTotal / dau else 0,
		EstimatedStandardDevExUSD = math.floor(netTotal * Constants.DEVEX_RATE_STANDARD_USD * 100 + 0.5)
			/ 100,
		FailureCounts = failsCopy,
		TopProducts = top,
	}
end

return RevenueAnalyticsService
