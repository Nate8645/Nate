--!strict
--[[
	AnalyticsServiceWrapper.luau
	STEAL & SURVIVE 2027 — Safe wrapper around Roblox's official AnalyticsService.
	Tracks the 30-second onboarding funnel, economy sources/sinks & live viral events.
]]

local AnalyticsService = game:GetService("AnalyticsService")
local RunService = game:GetService("RunService")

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

local recordedLogForTests: { { Kind: string, UserId: number, Detail: string } } = {}

function AnalyticsWrapper.LogOnboardingStep(player: Player, step: number)
	local stepName = ONBOARDING_STEPS[step] or `Step_{step}`
	table.insert(recordedLogForTests, {
		Kind = "Onboarding",
		UserId = player.UserId,
		Detail = `{step}:{stepName}`,
	})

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
	currency: "Energy" | "Shards",
	amount: number,
	endingBalance: number,
	transactionType: string,
	itemSku: string
)
	if amount <= 0 then
		return
	end

	table.insert(recordedLogForTests, {
		Kind = if isSource then "EconomySource" else "EconomySink",
		UserId = player.UserId,
		Detail = `{currency}:{amount}:{transactionType}:{itemSku}`,
	})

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

function AnalyticsWrapper.LogCustom(player: Player, eventName: string, value: number?)
	table.insert(recordedLogForTests, {
		Kind = "Custom",
		UserId = player.UserId,
		Detail = `{eventName}={tostring(value or 1)}`,
	})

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
