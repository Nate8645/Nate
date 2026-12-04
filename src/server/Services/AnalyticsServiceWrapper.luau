--!strict
--[[
	AnalyticsServiceWrapper.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — Privacy-Safe Roblox AnalyticsService Wrapper.

	Tracks:
	  • 7-step 30-second onboarding funnel
	  • Economy sources & sinks (Energy, Shards, CosmeticPrisms)
	  • Progression milestones (Prestige, Codex, Crafting, Clans)
	  • Deterministic, privacy-safe A/B experiment bucketing (UserId hash — zero PII,
	    zero minor-unsafe profiling, compliant with Roblox Community Standards)
]]

local AnalyticsService = game:GetService("AnalyticsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Resilience = require(Shared:WaitForChild("Util"):WaitForChild("Resilience"))

local AnalyticsWrapper = {}

local ONBOARDING_STEPS: { [number]: string } = {
	[1] = "JoinedExperience",
	[2] = "CollectedFirstCreature",
	[3] = "DeployedFirstCreature",
	[4] = "CollectedFirstVaultEnergy",
	[5] = "FirstBaseUpgrade",
	[6] = "ActivatedBaseShield",
	[7] = "CompletedFirstFusionOrEvent",
}

local MAX_TEST_LOG = 500
local recordedLogForTests: { { Kind: string, UserId: number, Detail: string } } = {}

local function pushTestLog(kind: string, userId: number, detail: string)
	table.insert(recordedLogForTests, {
		Kind = kind,
		UserId = userId,
		Detail = detail,
	})
	if #recordedLogForTests > MAX_TEST_LOG then
		table.remove(recordedLogForTests, 1)
	end
end

--- Deterministic, privacy-safe A/B test cohort assignment (e.g., {"control", "variant_b"}).
--- Never stores personal data; same user always receives consistent cohort across servers.
function AnalyticsWrapper.GetExperimentVariant(
	experimentKey: string,
	userId: number,
	variants: { string }?
): string
	local list = if variants and #variants > 0 then variants else { "control", "treatment" }
	local bucket = Resilience.GetRolloutBucket(`exp:{experimentKey}`, userId) -- 0..99
	local idx = math.floor((bucket / 100) * #list) + 1
	return list[math.clamp(idx, 1, #list)]
end

function AnalyticsWrapper.LogOnboardingStep(player: Player, step: number)
	local stepName = ONBOARDING_STEPS[step] or `Step_{step}`
	pushTestLog("Onboarding", player.UserId, `{step}:{stepName}`)

	if RunService:IsStudio() then
		return
	end

	pcall(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, step, stepName)
	end)
end

function AnalyticsWrapper.LogEconomy(
	player: Player,
	isSource: boolean,
	currency: "Energy" | "Shards" | "CosmeticPrisms",
	amount: number,
	endingBalance: number,
	transactionType: string,
	itemSku: string
)
	if type(amount) ~= "number" or amount <= 0 or amount ~= amount then
		return
	end

	pushTestLog(
		if isSource then "EconomySource" else "EconomySink",
		player.UserId,
		`{currency}:{math.floor(amount)}:{transactionType}:{itemSku}`
	)

	if RunService:IsStudio() then
		return
	end

	pcall(function()
		local flow = if isSource
			then Enum.AnalyticsEconomyFlowType.Source
			else Enum.AnalyticsEconomyFlowType.Sink
		AnalyticsService:LogEconomyEvent(
			player,
			flow,
			currency,
			math.floor(amount),
			math.floor(endingBalance),
			transactionType,
			itemSku
		)
	end)
end

function AnalyticsWrapper.LogProgression(
	player: Player,
	pathName: string,
	level: number,
	status: "Start" | "Complete" | "Fail"
)
	pushTestLog("Progression", player.UserId, `{pathName}:{level}:{status}`)

	if RunService:IsStudio() then
		return
	end

	pcall(function()
		local svc = AnalyticsService :: any
		if status == "Complete" and type(svc.LogProgressionCompleteEvent) == "function" then
			svc:LogProgressionCompleteEvent(player, pathName, level, `Level_{level}`)
		elseif status == "Start" and type(svc.LogProgressionStartEvent) == "function" then
			svc:LogProgressionStartEvent(player, pathName, level, `Level_{level}`)
		elseif type(svc.LogCustomEvent) == "function" then
			svc:LogCustomEvent(player, `Prog_{pathName}_{status}`, level)
		end
	end)
end

function AnalyticsWrapper.LogCustom(player: Player, eventName: string, value: number?)
	pushTestLog("Custom", player.UserId, `{eventName}={tostring(value or 1)}`)

	if RunService:IsStudio() then
		return
	end

	pcall(function()
		(AnalyticsService :: any):LogCustomEvent(player, eventName, value or 1)
	end)
end

function AnalyticsWrapper.GetRecordedEventsForTesting()
	return recordedLogForTests
end

function AnalyticsWrapper.ResetForTesting()
	table.clear(recordedLogForTests)
end

return AnalyticsWrapper
