--!strict
--[[
	RetentionGoals.luau
	STEAL & SURVIVE 2027 (v2.5.0-rc1 — GLOBAL GROWTH EDITION)
	Sustainable, 100% Free-to-Play long-term retention goals & First-Session 30-Minute Blueprint
	(--!strict standalone).

	Covers:
	  • Weekly Challenges (fair 7-day window, zero spending requirement)
	  • Monthly Collection Objectives (seasonal exploration & codex goals)
	  • Career Milestones, Exploration Achievements, Evolution & Base Goals
	  • Cooperative Missions (2-Player & 4-Player optional — solo players never blocked!)
	  • First-Session 30-Minute Funnel (10s / 60s / 5m / 15m / 30m — aligned with Roblox
	    June 2026 Discovery bounce-rate & 28-day retention signals!)
]]

export type GoalCadence =
	"Weekly"
	| "Monthly"
	| "Career"
	| "Exploration"
	| "Evolution"
	| "Base"
	| "Coop2P"
	| "Coop4P"

export type RetentionGoalDef = {
	Id: string,
	Cadence: GoalCadence,
	Title: string,
	Description: string,
	TargetCount: number,
	RewardEnergy: number,
	RewardShards: number,
	RequiresRobux: boolean, -- MUST always be false!
	SoloCompletable: boolean,
}

export type FunnelStageDef = {
	Id: string,
	WindowLabel: string,
	TargetMaxSeconds: number,
	Objective: string,
	TelemetryKey: string,
}

local GOALS: { RetentionGoalDef } = {
	-- Weekly challenges
	{
		Id = "wk_collect_15",
		Cadence = "Weekly",
		Title = "Weekly Collector",
		Description = "Bring 15 wild creatures back to your base this week.",
		TargetCount = 15,
		RewardEnergy = 1800,
		RewardShards = 25,
		RequiresRobux = false,
		SoloCompletable = true,
	},
	{
		Id = "wk_evolve_2",
		Cadence = "Weekly",
		Title = "Weekly Evolutionist",
		Description = "Complete 2 deterministic 3-to-1 evolutions.",
		TargetCount = 2,
		RewardEnergy = 2400,
		RewardShards = 35,
		RequiresRobux = false,
		SoloCompletable = true,
	},
	{
		Id = "wk_events_3",
		Cadence = "Weekly",
		Title = "Storm Survivor",
		Description = "Participate in 3 server live events.",
		TargetCount = 3,
		RewardEnergy = 2000,
		RewardShards = 30,
		RequiresRobux = false,
		SoloCompletable = true,
	},

	-- Monthly collection objectives
	{
		Id = "mo_codex_20",
		Cadence = "Monthly",
		Title = "Monthly Codex Scholar",
		Description = "Register 20 unique creature species in your Codex.",
		TargetCount = 20,
		RewardEnergy = 5000,
		RewardShards = 70,
		RequiresRobux = false,
		SoloCompletable = true,
	},
	{
		Id = "mo_biomes_all",
		Cadence = "Monthly",
		Title = "Four-Biome Explorer",
		Description = "Collect creatures across all 4 main biomes.",
		TargetCount = 4,
		RewardEnergy = 4000,
		RewardShards = 55,
		RequiresRobux = false,
		SoloCompletable = true,
	},

	-- Career milestones
	{
		Id = "car_codex_50",
		Cadence = "Career",
		Title = "Halfway Legend (50/100)",
		Description = "Discover 50 of the 100 original creature species.",
		TargetCount = 50,
		RewardEnergy = 12000,
		RewardShards = 120,
		RequiresRobux = false,
		SoloCompletable = true,
	},
	{
		Id = "car_codex_100",
		Cadence = "Career",
		Title = "Grand Archivist (100/100)",
		Description = "Complete the entire 100-species Creature Codex.",
		TargetCount = 100,
		RewardEnergy = 35000,
		RewardShards = 300,
		RequiresRobux = false,
		SoloCompletable = true,
	},

	-- Exploration achievements
	{
		Id = "exp_relics_4",
		Cadence = "Exploration",
		Title = "Relic Seeker",
		Description = "Find all 4 hidden cliffside exploration relics.",
		TargetCount = 4,
		RewardEnergy = 3200,
		RewardShards = 45,
		RequiresRobux = false,
		SoloCompletable = true,
	},
	{
		Id = "exp_skybridges",
		Cadence = "Exploration",
		Title = "Skybridge Runner",
		Description = "Cross elevated skybridges connecting biome ridges.",
		TargetCount = 4,
		RewardEnergy = 1500,
		RewardShards = 20,
		RequiresRobux = false,
		SoloCompletable = true,
	},

	-- Evolution & Base customization goals
	{
		Id = "evo_mk3_first",
		Cadence = "Evolution",
		Title = "Apex Awakening",
		Description = "Evolve any creature all the way to Stage 3 (Mk.III).",
		TargetCount = 1,
		RewardEnergy = 4500,
		RewardShards = 60,
		RequiresRobux = false,
		SoloCompletable = true,
	},
	{
		Id = "base_floor_3",
		Cadence = "Base",
		Title = "Citadel Architect",
		Description = "Expand your HQ base to Floor 3 (Citadel tier).",
		TargetCount = 3,
		RewardEnergy = 6000,
		RewardShards = 75,
		RequiresRobux = false,
		SoloCompletable = true,
	},
	{
		Id = "base_theme_swap",
		Cadence = "Base",
		Title = "Fresh Coat of Paint",
		Description = "Unlock & equip any earnable visual base theme.",
		TargetCount = 1,
		RewardEnergy = 1200,
		RewardShards = 15,
		RequiresRobux = false,
		SoloCompletable = true,
	},

	-- Optional Cooperative Missions (2-Player & 4-Player — bonus fun, never blocks solo!)
	{
		Id = "coop2_duo_hunt",
		Cadence = "Coop2P",
		Title = "Duo Creature Hunt",
		Description = "Team up with 1 friend to deposit 6 creatures together.",
		TargetCount = 6,
		RewardEnergy = 1600,
		RewardShards = 22,
		RequiresRobux = false,
		SoloCompletable = false,
	},
	{
		Id = "coop2_shield_watch",
		Cadence = "Coop2P",
		Title = "Neighborhood Watch",
		Description = "Defend bases during a shared server storm together.",
		TargetCount = 2,
		RewardEnergy = 1400,
		RewardShards = 18,
		RequiresRobux = false,
		SoloCompletable = false,
	},
	{
		Id = "coop4_squad_boss",
		Cadence = "Coop4P",
		Title = "Four-Player Titan Takedown",
		Description = "Clear a co-op Void Titan encounter in a 4-player party.",
		TargetCount = 4,
		RewardEnergy = 3500,
		RewardShards = 48,
		RequiresRobux = false,
		SoloCompletable = false,
	},
	{
		Id = "coop4_biome_rally",
		Cadence = "Coop4P",
		Title = "Grand Biome Rally",
		Description = "Party members visit 4 distinct biomes in one session.",
		TargetCount = 4,
		RewardEnergy = 2800,
		RewardShards = 36,
		RequiresRobux = false,
		SoloCompletable = false,
	},
}

-- First-Session 30-Minute Optimization Blueprint (measured server-side; zero fabricated retention!)
local FIRST_SESSION_FUNNEL: { FunnelStageDef } = {
	{
		Id = "fs_10s",
		WindowLabel = "First 10 Seconds",
		TargetMaxSeconds = 10,
		Objective = "Attractive daylight spawn, safe movement, clear sightline to starter creature & base.",
		TelemetryKey = "spawn_ready",
	},
	{
		Id = "fs_60s",
		WindowLabel = "First 60 Seconds",
		TargetMaxSeconds = 60,
		Objective = "Pick up glowing starter Golden Glowfin, first meaningful reward, tutorial step 1.",
		TelemetryKey = "first_creature_collected",
	},
	{
		Id = "fs_5m",
		WindowLabel = "First 5 Minutes",
		TargetMaxSeconds = 300,
		Objective = "Collect vault income, buy first base upgrade, deploy 2nd creature, discover first biome.",
		TelemetryKey = "first_base_upgrade",
	},
	{
		Id = "fs_15m",
		WindowLabel = "First 15 Minutes",
		TargetMaxSeconds = 900,
		Objective = "Multiple new species, first live event or 10-min Explorer Milestone, optional wave/party.",
		TelemetryKey = "session_10m_milestone",
	},
	{
		Id = "fs_30m",
		WindowLabel = "First 30 Minutes",
		TargetMaxSeconds = 1800,
		Objective = "Visible base progression, first 3-to-1 evolution preview, clear weekly/codex goals.",
		TelemetryKey = "session_30m_engaged",
	},
}

local BY_ID: { [string]: RetentionGoalDef } = {}
for _, g in ipairs(GOALS) do
	BY_ID[g.Id] = g
end

local RetentionGoals = {
	All = GOALS,
	FirstSessionFunnel = FIRST_SESSION_FUNNEL,
}

function RetentionGoals.Get(id: string): RetentionGoalDef?
	return BY_ID[id]
end

function RetentionGoals.GetByCadence(cadence: GoalCadence): { RetentionGoalDef }
	local out: { RetentionGoalDef } = {}
	for _, g in ipairs(GOALS) do
		if g.Cadence == cadence then
			table.insert(out, g)
		end
	end
	return out
end

function RetentionGoals.ValidateAllFreeAndFair(): (boolean, string?)
	local soloCount = 0
	for _, g in ipairs(GOALS) do
		if g.RequiresRobux then
			return false, `Goal {g.Id} must NEVER require Robux`
		end
		if g.TargetCount <= 0 or g.RewardEnergy <= 0 or g.RewardShards <= 0 then
			return false, `Goal {g.Id} has invalid target or reward`
		end
		if g.SoloCompletable then
			soloCount += 1
		end
	end
	if soloCount < 10 then
		return false, "Solo players must have full core progression goals"
	end
	return true, nil
end

return table.freeze(RetentionGoals)
