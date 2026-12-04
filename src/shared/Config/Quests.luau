--!strict
--[[
	Quests.luau
	STEAL & SURVIVE 2027 — Voluntary Daily Challenges, Free Playtime Rewards,
	Cooperative Shared Server Missions & Interactive 10-Second Tutorial Steps.

	ETHICAL DESIGN GUARANTEE:
	• No punishing login-streak resets or guilt timers.
	• Every reward is 100% free & earnable through fun core gameplay.
	• Zero purchase prompts tied to quests or tutorial steps.
]]

export type DailyQuestDef = {
	Id: string,
	Title: string,
	Description: string,
	Metric: string, -- "CollectCreature" | "CollectVault" | "PurchaseUpgrade" | "SurviveEvent" | "FuseCreature" | "RaidOrDefend"
	Target: number,
	RewardEnergy: number,
	RewardShards: number,
}

export type PlaytimeRewardDef = {
	Id: string,
	Label: string,
	RequiredSeconds: number,
	RewardEnergy: number,
	RewardShards: number,
	BonusBadge: string?,
}

export type ServerMissionDef = {
	Id: string,
	Title: string,
	Description: string,
	Metric: string, -- "ServerCreatures" | "ServerVaultEnergy" | "ServerUpgrades" | "ServerEvents"
	Target: number,
	RewardShards: number,
	RewardEnergy: number,
}

export type TutorialStepDef = {
	Step: number,
	Title: string,
	Hint: string,
	RewardEnergy: number,
	RewardShards: number,
}

local DAILY_POOL: { DailyQuestDef } = {
	{
		Id = "dq_collect_3",
		Title = "Rift Explorer",
		Description = "Catch & bring home 3 wild creatures.",
		Metric = "CollectCreature",
		Target = 3,
		RewardEnergy = 350,
		RewardShards = 12,
	},
	{
		Id = "dq_vault_3",
		Title = "Vault Harvester",
		Description = "Collect Energy from your Vault 3 times.",
		Metric = "CollectVault",
		Target = 3,
		RewardEnergy = 250,
		RewardShards = 8,
	},
	{
		Id = "dq_upgrade_2",
		Title = "Neon Architect",
		Description = "Upgrade any base system 2 times.",
		Metric = "PurchaseUpgrade",
		Target = 2,
		RewardEnergy = 450,
		RewardShards = 14,
	},
	{
		Id = "dq_event_1",
		Title = "Storm Survivor",
		Description = "Survive or join 1 server-wide event.",
		Metric = "SurviveEvent",
		Target = 1,
		RewardEnergy = 500,
		RewardShards = 18,
	},
	{
		Id = "dq_fuse_1",
		Title = "Evolution Lab",
		Description = "Fuse 3 matching creatures into Mk.II or Mk.III.",
		Metric = "FuseCreature",
		Target = 1,
		RewardEnergy = 650,
		RewardShards = 22,
	},
	{
		Id = "dq_raid_defend_1",
		Title = "Rift Tactician",
		Description = "Complete 1 fair heist OR intercept 1 raider.",
		Metric = "RaidOrDefend",
		Target = 1,
		RewardEnergy = 550,
		RewardShards = 16,
	},
}

local DAILY_BY_ID: { [string]: DailyQuestDef } = {}
for _, q in ipairs(DAILY_POOL) do
	DAILY_BY_ID[q.Id] = q
end

-- Free session gift milestones (zero purchase required!)
local PLAYTIME_REWARDS: { PlaytimeRewardDef } = {
	{
		Id = "pt_2m",
		Label = "2 Min",
		RequiredSeconds = 120,
		RewardEnergy = 200,
		RewardShards = 6,
		BonusBadge = nil,
	},
	{
		Id = "pt_5m",
		Label = "5 Min",
		RequiredSeconds = 300,
		RewardEnergy = 500,
		RewardShards = 12,
		BonusBadge = nil,
	},
	{
		Id = "pt_10m",
		Label = "10 Min",
		RequiredSeconds = 600,
		RewardEnergy = 1200,
		RewardShards = 20,
		BonusBadge = nil,
	},
	{
		Id = "pt_20m",
		Label = "20 Min",
		RequiredSeconds = 1200,
		RewardEnergy = 3000,
		RewardShards = 35,
		BonusBadge = nil,
	},
	{
		Id = "pt_35m",
		Label = "35 Min",
		RequiredSeconds = 2100,
		RewardEnergy = 7500,
		RewardShards = 60,
		BonusBadge = "aurora_spark",
	},
}

local PLAYTIME_BY_ID: { [string]: PlaytimeRewardDef } = {}
for _, r in ipairs(PLAYTIME_REWARDS) do
	PLAYTIME_BY_ID[r.Id] = r
end

-- Rotating cooperative Server Missions — everyone contributes, everyone gets 2x Hype Surge!
local SERVER_MISSIONS: { ServerMissionDef } = {
	{
		Id = "sm_creatures_10",
		Title = "Rift Roundup",
		Description = "Together, catch 10 wild creatures across the map!",
		Metric = "ServerCreatures",
		Target = 10,
		RewardShards = 15,
		RewardEnergy = 600,
	},
	{
		Id = "sm_energy_15k",
		Title = "Power Grid Charge",
		Description = "Together, collect 15,000 Vault Energy!",
		Metric = "ServerVaultEnergy",
		Target = 15000,
		RewardShards = 18,
		RewardEnergy = 1000,
	},
	{
		Id = "sm_upgrades_8",
		Title = "Skyline Builders",
		Description = "Together, complete 8 base upgrades!",
		Metric = "ServerUpgrades",
		Target = 8,
		RewardShards = 16,
		RewardEnergy = 850,
	},
	{
		Id = "sm_events_2",
		Title = "Storm Squad",
		Description = "Together, record 2 event survivals or boss victories!",
		Metric = "ServerEvents",
		Target = 2,
		RewardShards = 25,
		RewardEnergy = 1500,
	},
}

-- 10-Second Fun Opening + Interactive 5-Step Tutorial (auto-hides on completion or skip!)
local TUTORIAL_STEPS: { TutorialStepDef } = {
	{
		Step = 1,
		Title = "Grab Your Welcome Creature!",
		Hint = "STEP 1/5: A glowing creature is waiting right down your neon road — tap [E] to grab it! (+75 ⚡)",
		RewardEnergy = 75,
		RewardShards = 3,
	},
	{
		Step = 2,
		Title = "Carry It Home!",
		Hint = "STEP 2/5: Follow the glowing green guide beam onto your Home Drop-Pad! (+100 ⚡ +4 💎)",
		RewardEnergy = 100,
		RewardShards = 4,
	},
	{
		Step = 3,
		Title = "Collect Vault Energy!",
		Hint = "STEP 3/5: Tap [VAULT] above (or walk to your glowing silo) to bank your Energy! (+120 ⚡)",
		RewardEnergy = 120,
		RewardShards = 3,
	},
	{
		Step = 4,
		Title = "Upgrade Your Base!",
		Hint = "STEP 4/5: Open [BASE] below and buy your first upgrade! (+180 ⚡ +5 💎)",
		RewardEnergy = 180,
		RewardShards = 5,
	},
	{
		Step = 5,
		Title = "Raise Your Shield or Claim a Quest!",
		Hint = "STEP 5/5: Press [F] to test your Dome Shield OR open [QUESTS] for free rewards! (+250 ⚡ +8 💎)",
		RewardEnergy = 250,
		RewardShards = 8,
	},
}

local Quests = {
	DailyPool = DAILY_POOL,
	DailyById = DAILY_BY_ID,
	PlaytimeRewards = PLAYTIME_REWARDS,
	PlaytimeById = PLAYTIME_BY_ID,
	ServerMissions = SERVER_MISSIONS,
	TutorialSteps = TUTORIAL_STEPS,
}

-- Deterministically selects 3 distinct daily challenges for a given UTC YYYY-MM-DD key
function Quests.SelectDailyForDay(dayKey: string, count: number?): { DailyQuestDef }
	local want = math.clamp(count or 3, 1, #DAILY_POOL)
	local hash = 0
	for i = 1, #dayKey do
		hash = (hash * 31 + string.byte(dayKey, i)) % 1_000_003
	end
	local startIdx = (hash % #DAILY_POOL) + 1
	local picked: { DailyQuestDef } = {}
	for i = 0, want - 1 do
		local idx = ((startIdx - 1 + i * 2) % #DAILY_POOL) + 1
		-- Ensure no duplicates if pool length and stride share a factor
		local candidate = DAILY_POOL[idx]
		local dup = false
		for _, p in ipairs(picked) do
			if p.Id == candidate.Id then
				dup = true
				break
			end
		end
		if dup then
			for _, fallback in ipairs(DAILY_POOL) do
				local exists = false
				for _, p in ipairs(picked) do
					if p.Id == fallback.Id then
						exists = true
						break
					end
				end
				if not exists then
					candidate = fallback
					break
				end
			end
		end
		table.insert(picked, candidate)
	end
	return picked
end

function Quests.GetTutorialStep(step: number): TutorialStepDef?
	return TUTORIAL_STEPS[step]
end

return table.freeze(Quests)
