--!strict
--[[
	LiveEventCampaignService.luau
	STEAL & SURVIVE 2027 (v2.5.0-rc1 — GLOBAL GROWTH EDITION)
	Server-authoritative Global Live Event Campaign scheduler & reward validator.

	Includes ALL 10 Phase 9 Global Live Event templates:
	  1. legendary_rift_invasion    — Legendary Rift Invasion
	  2. golden_creature_festival   — Golden Creature Festival
	  3. frozen_dimension           — Frozen Dimension
	  4. meteor_storm_global        — Meteor Storm
	  5. community_boss_battle      — Community Boss Battle
	  6. secret_portal_weekend      — Secret Portal Weekend
	  7. mutation_festival          — Mutation Festival
	  8. galactic_treasure_hunt     — Galactic Treasure Hunt
	  9. creator_celebration        — Creator Celebration
	 10. global_collection_challenge — Global Collection Challenge

	GUARANTEES:
	  • Server-authoritative UTC start/end timestamps (NO fake countdowns or false scarcity!).
	  • Strict anti-duplicate reward claim protection (`claimedUsers[campaignId][userId]`).
	  • Performance safeguard: max `Constants.MAX_ACTIVE_LIVE_CAMPAIGNS` (3) active simultaneously.
	  • Graceful failure handling on invalid input, missing profile, or expired windows.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))

local DataService = require(script.Parent:WaitForChild("DataService"))

export type CampaignTemplate = {
	Id: string,
	Name: string,
	Summary: string,
	ObjectiveLabel: string,
	RequiredScore: number,
	RewardEnergy: number,
	RewardShards: number,
	FreeCosmeticBadge: string?,
	DefaultDurationHours: number,
	FakeScarcity: boolean, -- Always false!
}

export type ActiveCampaign = {
	TemplateId: string,
	StartUtc: number,
	EndUtc: number,
	GlobalScore: number,
	PlayerScores: { [number]: number },
	ClaimedUsers: { [number]: boolean },
}

local TEMPLATES: { CampaignTemplate } = {
	{
		Id = "legendary_rift_invasion",
		Name = "Legendary Rift Invasion",
		Summary = "Calmly scheduled rift portals bring rare creatures across all 4 biomes.",
		ObjectiveLabel = "Collect 5 rift creatures",
		RequiredScore = 5,
		RewardEnergy = 1800,
		RewardShards = 30,
		FreeCosmeticBadge = "badge_rift_defender",
		DefaultDurationHours = 72,
		FakeScarcity = false,
	},
	{
		Id = "golden_creature_festival",
		Name = "Golden Creature Festival",
		Summary = "Celebrate gleaming golden spawns across the sunny Central Nexus.",
		ObjectiveLabel = "Deposit 6 creatures during the festival",
		RequiredScore = 6,
		RewardEnergy = 1600,
		RewardShards = 25,
		FreeCosmeticBadge = "badge_golden_fest",
		DefaultDurationHours = 48,
		FakeScarcity = false,
	},
	{
		Id = "frozen_dimension",
		Name = "Frozen Dimension",
		Summary = "Wintery aurora breezes refresh Cryo Vault with frosty cosmetic goals.",
		ObjectiveLabel = "Explore Cryo Vault & gather 4 creatures",
		RequiredScore = 4,
		RewardEnergy = 1500,
		RewardShards = 25,
		FreeCosmeticBadge = "badge_frost_walker",
		DefaultDurationHours = 96,
		FakeScarcity = false,
	},
	{
		Id = "meteor_storm_global",
		Name = "Meteor Storm",
		Summary = "Cooperative starfall event — dodge rings and gather Starlight Shards.",
		ObjectiveLabel = "Survive 3 starfall waves",
		RequiredScore = 3,
		RewardEnergy = 1400,
		RewardShards = 24,
		FreeCosmeticBadge = "badge_starfall",
		DefaultDurationHours = 48,
		FakeScarcity = false,
	},
	{
		Id = "community_boss_battle",
		Name = "Community Boss Battle",
		Summary = "All players team up equally against the Void Titan for shared rewards.",
		ObjectiveLabel = "Land 10 co-op boss hits",
		RequiredScore = 10,
		RewardEnergy = 2200,
		RewardShards = 38,
		FreeCosmeticBadge = "badge_titan_ally",
		DefaultDurationHours = 72,
		FakeScarcity = false,
	},
	{
		Id = "secret_portal_weekend",
		Name = "Secret Portal Weekend",
		Summary = "Elevated sky island portals open regularly throughout the weekend.",
		ObjectiveLabel = "Visit Sky Island & collect 3 creatures",
		RequiredScore = 3,
		RewardEnergy = 1700,
		RewardShards = 28,
		FreeCosmeticBadge = "badge_sky_voyager",
		DefaultDurationHours = 48,
		FakeScarcity = false,
	},
	{
		Id = "mutation_festival",
		Name = "Mutation Festival",
		Summary = "Elevated free in-game mutation chances — 100% earnable by playing.",
		ObjectiveLabel = "Discover 2 mutated creatures",
		RequiredScore = 2,
		RewardEnergy = 1900,
		RewardShards = 32,
		FreeCosmeticBadge = "badge_prism_finder",
		DefaultDurationHours = 72,
		FakeScarcity = false,
	},
	{
		Id = "galactic_treasure_hunt",
		Name = "Galactic Treasure Hunt",
		Summary = "Follow friendly exploration hints across cliffs & skybridges.",
		ObjectiveLabel = "Find 4 hidden festival beacons",
		RequiredScore = 4,
		RewardEnergy = 1600,
		RewardShards = 26,
		FreeCosmeticBadge = "badge_star_scout",
		DefaultDurationHours = 120,
		FakeScarcity = false,
	},
	{
		Id = "creator_celebration",
		Name = "Creator Celebration",
		Summary = "Thank-you community festival showcasing favorite fan-voted creatures.",
		ObjectiveLabel = "Play 1 session & wave to 2 players",
		RequiredScore = 2,
		RewardEnergy = 1200,
		RewardShards = 20,
		FreeCosmeticBadge = "badge_community_star",
		DefaultDurationHours = 168,
		FakeScarcity = false,
	},
	{
		Id = "global_collection_challenge",
		Name = "Global Collection Challenge",
		Summary = "Community-wide shared codex milestone benefiting every participant.",
		ObjectiveLabel = "Contribute 8 collected creatures",
		RequiredScore = 8,
		RewardEnergy = 2500,
		RewardShards = 45,
		FreeCosmeticBadge = "badge_global_keeper",
		DefaultDurationHours = 168,
		FakeScarcity = false,
	},
}

local TEMPLATE_BY_ID: { [string]: CampaignTemplate } = {}
for _, tpl in ipairs(TEMPLATES) do
	TEMPLATE_BY_ID[tpl.Id] = tpl
end

local LiveEventCampaignService = {}

local clockFn: () -> number = os.time
local active: { [string]: ActiveCampaign } = {}

function LiveEventCampaignService.SetClockForTesting(fn: () -> number)
	clockFn = fn
end

function LiveEventCampaignService.ResetForTesting()
	table.clear(active)
	clockFn = os.time
end

function LiveEventCampaignService.GetTemplates(): { CampaignTemplate }
	return TEMPLATES
end

function LiveEventCampaignService.GetTemplate(templateId: string): CampaignTemplate?
	return TEMPLATE_BY_ID[templateId]
end

local function countCurrentlyActive(t: number): number
	local n = 0
	for _, c in pairs(active) do
		if t >= c.StartUtc and t <= c.EndUtc then
			n += 1
		end
	end
	return n
end

function LiveEventCampaignService.ScheduleCampaign(
	templateId: string,
	startUtc: number,
	endUtc: number
): (boolean, string)
	local tpl = TEMPLATE_BY_ID[templateId]
	if not tpl then
		return false, `Unknown event template: {tostring(templateId)}`
	end
	if type(startUtc) ~= "number" or type(endUtc) ~= "number" or endUtc <= startUtc then
		return false, "Invalid start/end UTC window"
	end
	local t = clockFn()
	if not active[templateId] and countCurrentlyActive(t) >= Constants.MAX_ACTIVE_LIVE_CAMPAIGNS then
		return false, `Performance cap: max {Constants.MAX_ACTIVE_LIVE_CAMPAIGNS} concurrent live campaigns`
	end
	active[templateId] = {
		TemplateId = templateId,
		StartUtc = math.floor(startUtc),
		EndUtc = math.floor(endUtc),
		GlobalScore = 0,
		PlayerScores = {},
		ClaimedUsers = {},
	}
	return true, `Scheduled {tpl.Name}`
end

function LiveEventCampaignService.IsActive(templateId: string): boolean
	local c = active[templateId]
	if not c then
		return false
	end
	local t = clockFn()
	return t >= c.StartUtc and t <= c.EndUtc
end

function LiveEventCampaignService.GetActiveCampaigns(): { ActiveCampaign }
	local out: { ActiveCampaign } = {}
	local t = clockFn()
	for _, c in pairs(active) do
		if t >= c.StartUtc and t <= c.EndUtc then
			table.insert(out, c)
		end
	end
	return out
end

function LiveEventCampaignService.RecordProgress(
	userId: number,
	templateId: string,
	delta: number
): (boolean, number, string?)
	if type(userId) ~= "number" or userId <= 0 then
		return false, 0, "Invalid userId"
	end
	if type(delta) ~= "number" or delta ~= delta or delta <= 0 then
		return false, 0, "Invalid progress delta"
	end
	if not LiveEventCampaignService.IsActive(templateId) then
		return false, 0, "Campaign is not currently active"
	end
	local c = active[templateId]
	local safeDelta = math.min(math.floor(delta), 25) -- Anti-exploit single-call clamp
	local nextScore = (c.PlayerScores[userId] or 0) + safeDelta
	c.PlayerScores[userId] = nextScore
	c.GlobalScore += safeDelta
	return true, nextScore, nil
end

function LiveEventCampaignService.ClaimReward(userId: number, templateId: string): (boolean, string)
	local tpl = TEMPLATE_BY_ID[templateId]
	local c = active[templateId]
	if not tpl or not c then
		return false, "Campaign not found"
	end
	if not LiveEventCampaignService.IsActive(templateId) then
		return false, "Campaign window has closed"
	end
	if c.ClaimedUsers[userId] then
		return false, "Campaign reward already claimed"
	end
	local score = c.PlayerScores[userId] or 0
	if score < tpl.RequiredScore then
		return false, `Progress {score}/{tpl.RequiredScore} — keep playing to unlock!`
	end
	local data = DataService.GetData(userId)
	if not data then
		return false, "Player profile not loaded"
	end

	-- Mark claimed BEFORE crediting to stay duplicate-safe
	c.ClaimedUsers[userId] = true
	data.Energy = MathUtil.SafeAdd(data.Energy, tpl.RewardEnergy)
	data.Shards = MathUtil.SafeAdd(data.Shards, tpl.RewardShards)
	return true, `Claimed {tpl.Name} reward! (+{tpl.RewardEnergy} Energy, +{tpl.RewardShards} Shards)`
end

function LiveEventCampaignService.EndCampaign(templateId: string)
	active[templateId] = nil
end

return LiveEventCampaignService
