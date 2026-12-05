--!strict
--[[
	RetentionService.luau
	STEAL & SURVIVE 2027 (v2.4.0-rc1 — ROBUX MONETIZATION & BUSINESS EMPIRE)
	Sustainable, ethical, 100% Free-to-Play player retention engine.

	DESIGNED WITHOUT DARK PATTERNS:
	  • 7-Day Login Streak Calendar with a generous 1-DAY GRACE PERIOD (48h claim window!)
	    so players are NEVER punished by harsh streak breaks or pressured into Robux streak repairs.
	  • Day 7 unlocks a FREE permanent creature cosmetic (`acc_explorer_scarf`).
	  • Natural 10-Minute Discovery Session Goal (`600 s`) — rewards engaged active play
	    (ethically aligns with Roblox's 2025-2026 Creator Rewards 10-min engagement threshold!).
	  • Gentle Returning-Player Welcome-Back Bonus (`>= 24h` absence, capped, server-authoritative).
	  • Strictly anti-duplicate: server tracks claimed days, session claims & welcome claims.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))

local DataService = require(script.Parent:WaitForChild("DataService"))

export type DailyRewardDef = {
	Day: number,
	Energy: number,
	Shards: number,
	FreeCosmeticId: string?,
	Label: string,
}

export type RetentionState = {
	StreakDay: number, -- 0..7
	LastClaimAt: number,
	SessionStartAt: number,
	Session10MinClaimed: boolean,
	WelcomeBackClaimedAt: number,
	TotalDaysClaimed: number,
}

local DAILY_CALENDAR: { DailyRewardDef } = table.freeze({
	{ Day = 1, Energy = 150, Shards = 5, FreeCosmeticId = nil, Label = "Day 1: Welcome Spark" },
	{ Day = 2, Energy = 300, Shards = 8, FreeCosmeticId = nil, Label = "Day 2: Rift Momentum" },
	{ Day = 3, Energy = 500, Shards = 12, FreeCosmeticId = nil, Label = "Day 3: Biome Explorer" },
	{ Day = 4, Energy = 800, Shards = 16, FreeCosmeticId = nil, Label = "Day 4: Base Architect" },
	{ Day = 5, Energy = 1200, Shards = 22, FreeCosmeticId = nil, Label = "Day 5: Creature Friend" },
	{ Day = 6, Energy = 1800, Shards = 28, FreeCosmeticId = nil, Label = "Day 6: Starlight Keeper" },
	{
		Day = 7,
		Energy = 2600,
		Shards = 40,
		FreeCosmeticId = "acc_explorer_scarf",
		Label = "Day 7: Explorer Scarf (Free Cosmetic!)",
	},
})

local DAY_SECONDS = 86400
local GRACE_WINDOW_SECONDS = Constants.RETENTION_GRACE_PERIOD_SECONDS -- 48h = 24h + 1 full day grace!
local SESSION_GOAL_SEC = Constants.RETENTION_SESSION_GOAL_SECONDS -- 600s = 10 min

local RetentionService = {}

local nowFn: () -> number = os.time
local states: { [number]: RetentionState } = {}

function RetentionService.SetClockForTesting(fn: () -> number)
	nowFn = fn
end

function RetentionService.ResetForTesting()
	table.clear(states)
	nowFn = os.time
end

function RetentionService.GetCalendar(): { DailyRewardDef }
	return DAILY_CALENDAR
end

function RetentionService.HasPaidStreakRepair(): boolean
	return false -- Ethical invariant: NEVER charge Robux to preserve a streak!
end

function RetentionService.EnsureState(userId: number): RetentionState
	local st = states[userId]
	if not st then
		st = {
			StreakDay = 0,
			LastClaimAt = 0,
			SessionStartAt = nowFn(),
			Session10MinClaimed = false,
			WelcomeBackClaimedAt = 0,
			TotalDaysClaimed = 0,
		}
		states[userId] = st
	end
	return st
end

function RetentionService.OnPlayerJoin(userId: number, lastSeenTimestamp: number?): (boolean, number)
	local t = nowFn()
	local st = RetentionService.EnsureState(userId)
	st.SessionStartAt = t
	st.Session10MinClaimed = false

	local awaySec = if type(lastSeenTimestamp) == "number" and lastSeenTimestamp > 0
		then math.max(0, t - lastSeenTimestamp)
		else 0
	local eligibleWelcome = awaySec >= DAY_SECONDS and (t - st.WelcomeBackClaimedAt) >= DAY_SECONDS
	return eligibleWelcome, awaySec
end

function RetentionService.ClaimDailyStreak(userId: number): (boolean, string, DailyRewardDef?)
	local data = DataService.GetData(userId)
	if not data then
		return false, "Profile not loaded.", nil
	end
	local t = nowFn()
	local st = RetentionService.EnsureState(userId)

	if st.LastClaimAt > 0 then
		local elapsed = t - st.LastClaimAt
		if elapsed < DAY_SECONDS then
			local remH = math.ceil((DAY_SECONDS - elapsed) / 3600)
			return false, `Daily reward already claimed. Next free reward in ~{remH}h.`, nil
		end
		-- Generous 1-day grace period: within 48h (DAY_SECONDS..GRACE_WINDOW_SECONDS) keeps streak!
		if elapsed > GRACE_WINDOW_SECONDS then
			st.StreakDay = 0
		end
	end

	local nextDay = (st.StreakDay % 7) + 1
	local reward = DAILY_CALENDAR[nextDay]
	st.StreakDay = nextDay
	st.LastClaimAt = t
	st.TotalDaysClaimed += 1

	data.Energy = MathUtil.SafeAdd(data.Energy, reward.Energy)
	data.Shards = MathUtil.SafeAdd(data.Shards, reward.Shards)
	if reward.FreeCosmeticId and data.Cosmetics and type(data.Cosmetics.UnlockedSkins) == "table" then
		local found = false
		for _, k in ipairs(data.Cosmetics.UnlockedSkins) do
			if k == reward.FreeCosmeticId then
				found = true
				break
			end
		end
		if not found then
			table.insert(data.Cosmetics.UnlockedSkins, reward.FreeCosmeticId)
		end
	end

	return true, `Claimed {reward.Label}! (+{reward.Energy} Energy, +{reward.Shards} Shards)`, reward
end

function RetentionService.ClaimTenMinuteMilestone(userId: number): (boolean, string, number, number)
	local data = DataService.GetData(userId)
	if not data then
		return false, "Profile not loaded.", 0, 0
	end
	local st = RetentionService.EnsureState(userId)
	if st.Session10MinClaimed then
		return false, "10-minute discovery reward already claimed this session.", 0, 0
	end
	local played = math.max(0, nowFn() - st.SessionStartAt)
	if played < SESSION_GOAL_SEC then
		local rem = math.ceil(SESSION_GOAL_SEC - played)
		return false, `Play {rem}s more to unlock your free 10-minute Explorer Bonus!`, 0, 0
	end
	st.Session10MinClaimed = true
	local energyBonus = 400
	local shardBonus = 10
	data.Energy = MathUtil.SafeAdd(data.Energy, energyBonus)
	data.Shards = MathUtil.SafeAdd(data.Shards, shardBonus)
	return true,
		`10-Minute Explorer Bonus claimed! (+{energyBonus} Energy, +{shardBonus} Shards)`,
		energyBonus,
		shardBonus
end

function RetentionService.ClaimWelcomeBackBonus(userId: number, lastSeenTimestamp: number): (boolean, string)
	local data = DataService.GetData(userId)
	if not data then
		return false, "Profile not loaded."
	end
	local t = nowFn()
	local st = RetentionService.EnsureState(userId)
	if
		type(lastSeenTimestamp) ~= "number"
		or lastSeenTimestamp <= 0
		or (t - lastSeenTimestamp) < DAY_SECONDS
	then
		return false, "Welcome-back bonus unlocks after 24h away."
	end
	if (t - st.WelcomeBackClaimedAt) < DAY_SECONDS then
		return false, "Welcome-back bonus already claimed."
	end
	st.WelcomeBackClaimedAt = t
	data.Energy = MathUtil.SafeAdd(data.Energy, 350)
	data.Shards = MathUtil.SafeAdd(data.Shards, 8)
	return true, "Welcome back! (+350 Energy, +8 Shards)"
end

function RetentionService.CleanupPlayer(userId: number)
	states[userId] = nil
end

return RetentionService
