--!strict
--[[
	QuestService.luau
	STEAL & SURVIVE 2027 — Viral Gameplay 2.0 Retention & Co-op Systems:
	  • Voluntary Daily Challenges (UTC date rotation, zero punishing streak reset)
	  • Free Session Playtime Milestone Gifts (2m / 5m / 10m / 20m / 35m)
	  • Shared Cooperative Server Missions + 30s 2x Server Hype Surge
	  • Interactive 5-Step 10-Second Tutorial with instant free rewards
	  • Free Roblox Friend Bonus (+10% income per friend on server, max +40%)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Types = require(Shared:WaitForChild("Types"))
local QuestsConfig = require(Shared:WaitForChild("Config"):WaitForChild("Quests"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local AnalyticsWrapper = require(script.Parent:WaitForChild("AnalyticsServiceWrapper"))

export type QuestCallbacks = {
	OnStateChanged: ((userId: number) -> ())?,
	OnToast: ((userId: number, title: string, body: string, kind: string?) -> ())?,
	OnSound: ((userId: number, soundKey: string) -> ())?,
	OnCelebration: ((userId: number, title: string, subtitle: string, colorRgb: { number }) -> ())?,
	OnGlobalAnnounce: ((message: string, colorRgb: { number }) -> ())?,
	OnMissionUpdate: ((state: Types.ServerMissionState) -> ())?,
}

local QuestService = {}

local callbacks: QuestCallbacks = {}
local nowFn: () -> number = os.clock
local timeFn: () -> number = os.time

-- Per-session playtime tracking (in-memory per server visit)
local sessionJoinedAt: { [number]: number } = {}
local claimedPlaytimeByUser: { [number]: { [string]: boolean } } = {}
local friendCountCache: { [number]: number } = {}

-- Cooperative shared Server Mission state
local missionIndex = 1
local missionProgress = 0
local missionCompletedTotal = 0
local hypeEndsAt = 0

local function getUtcDayKey(ts: number?): string
	local t = ts or timeFn()
	local ok, formatted = pcall(function()
		return os.date("!%Y-%m-%d", t)
	end)
	if ok and type(formatted) == "string" and #formatted == 10 then
		return formatted
	end
	return "2026-12-04"
end

local function ensureInList(list: { string }, val: string)
	for _, v in ipairs(list) do
		if v == val then
			return
		end
	end
	table.insert(list, val)
end

function QuestService.Init(cbs: QuestCallbacks?)
	callbacks = cbs or {}
	missionIndex = 1
	missionProgress = 0
	missionCompletedTotal = 0
	hypeEndsAt = 0
end

function QuestService.SetClockForTesting(clockFn: () -> number, unixTimeFn: (() -> number)?)
	nowFn = clockFn
	if unixTimeFn then
		timeFn = unixTimeFn
	end
end

function QuestService.ResetForTesting()
	table.clear(sessionJoinedAt)
	table.clear(claimedPlaytimeByUser)
	table.clear(friendCountCache)
	missionIndex = 1
	missionProgress = 0
	missionCompletedTotal = 0
	hypeEndsAt = 0
	nowFn = os.clock
	timeFn = os.time
end

function QuestService.GetUtcDayKey(): string
	return getUtcDayKey()
end

-- Ensures player's 3 daily challenges match current UTC date (safe, idempotent)
function QuestService.EnsureDailyQuests(data: Types.PlayerProfileData): boolean
	local today = getUtcDayKey()
	if data.Quests.DayKey == today and #data.Quests.Daily == Constants.DAILY_QUEST_COUNT then
		return false
	end

	local selected = QuestsConfig.SelectDailyForDay(today, Constants.DAILY_QUEST_COUNT)
	local fresh: { Types.DailyQuestEntry } = {}
	for _, def in ipairs(selected) do
		table.insert(fresh, {
			Id = def.Id,
			Progress = 0,
			Target = def.Target,
			Claimed = false,
		})
	end
	data.Quests.DayKey = today
	data.Quests.Daily = fresh
	return true
end

function QuestService.OnPlayerJoined(player: Player)
	local uid = player.UserId
	sessionJoinedAt[uid] = nowFn()
	claimedPlaytimeByUser[uid] = {}
	local data = DataService.GetData(uid)
	if data then
		QuestService.EnsureDailyQuests(data)
	end
	QuestService.RefreshAllFriendBonuses()
end

function QuestService.CleanupPlayer(userId: number)
	sessionJoinedAt[userId] = nil
	claimedPlaytimeByUser[userId] = nil
	friendCountCache[userId] = nil
	QuestService.RefreshAllFriendBonuses()
end

-- Free Friend Bonus (NO purchase required!) — safely checks IsFriendsWith via pcall
function QuestService.RefreshAllFriendBonuses()
	local list = Players:GetPlayers()
	for _, p in ipairs(list) do
		local count = 0
		for _, other in ipairs(list) do
			if other.UserId ~= p.UserId then
				local ok, isFriend = pcall(function()
					return p:IsFriendsWith(other.UserId)
				end)
				if ok and isFriend == true then
					count += 1
				end
			end
		end
		friendCountCache[p.UserId] = math.min(count, Constants.FRIEND_MAX_COUNTED)
	end
end

function QuestService.GetFriendCount(userId: number): number
	return friendCountCache[userId] or 0
end

function QuestService.GetSessionSeconds(userId: number): number
	local joined = sessionJoinedAt[userId]
	if not joined then
		return 0
	end
	return math.max(0, math.floor(nowFn() - joined))
end

function QuestService.GetClaimedPlaytimeIds(userId: number): { string }
	local out: { string } = {}
	local map = claimedPlaytimeByUser[userId]
	if map then
		for id, claimed in pairs(map) do
			if claimed then
				table.insert(out, id)
			end
		end
	end
	table.sort(out)
	return out
end

-- Shared Server Mission state & Hype Surge check
function QuestService.IsServerHypeActive(): boolean
	return nowFn() < hypeEndsAt
end

function QuestService.GetServerHypeRemaining(): number
	return math.max(0, math.ceil(hypeEndsAt - nowFn()))
end

function QuestService.GetServerMissionState(): Types.ServerMissionState
	local pool = QuestsConfig.ServerMissions
	local def = pool[((missionIndex - 1) % #pool) + 1]
	return {
		Id = def.Id,
		Title = def.Title,
		Description = def.Description,
		Metric = def.Metric,
		Progress = math.min(missionProgress, def.Target),
		Target = def.Target,
		RewardShards = def.RewardShards,
		RewardEnergy = def.RewardEnergy,
		CompletedCount = missionCompletedTotal,
		HypeRemaining = QuestService.GetServerHypeRemaining(),
	}
end

function QuestService.ContributeServerMission(metric: string, amount: number)
	if type(amount) ~= "number" or amount <= 0 or amount ~= amount then
		return
	end
	local pool = QuestsConfig.ServerMissions
	local def = pool[((missionIndex - 1) % #pool) + 1]
	if def.Metric ~= metric then
		return
	end

	missionProgress += math.floor(amount)
	if missionProgress >= def.Target then
		missionCompletedTotal += 1
		hypeEndsAt = nowFn() + Constants.SERVER_HYPE_DURATION_SECONDS

		-- Reward EVERY online active player equally!
		for _, p in ipairs(Players:GetPlayers()) do
			local pData = DataService.GetData(p.UserId)
			if pData then
				pData.Energy = MathUtil.SafeAdd(pData.Energy, def.RewardEnergy)
				pData.Stats.TotalEnergyEarned =
					MathUtil.SafeAdd(pData.Stats.TotalEnergyEarned, def.RewardEnergy)
				pData.Shards = MathUtil.SafeAdd(pData.Shards, def.RewardShards)
				pData.Quests.TotalServerMissionsCompleted += 1
				pData.Trophies["mission_hero"] = true
				AnalyticsWrapper.LogEconomy(
					p,
					true,
					"Shards",
					def.RewardShards,
					pData.Shards,
					"ServerMission",
					def.Id
				)
				if callbacks.OnCelebration then
					callbacks.OnCelebration(
						p.UserId,
						"SERVER MISSION COMPLETE!",
						`{def.Title}: +{def.RewardEnergy} ⚡  +{def.RewardShards} 💎  •  2X HYPE (30s)!`,
						{ 255, 198, 56 }
					)
				end
				if callbacks.OnSound then
					callbacks.OnSound(p.UserId, "prestige_ascend")
				end
				if callbacks.OnStateChanged then
					callbacks.OnStateChanged(p.UserId)
				end
			end
		end

		if callbacks.OnGlobalAnnounce then
			callbacks.OnGlobalAnnounce(
				`🎉 SERVER MISSION '{def.Title}' COMPLETE! Everyone earned +{def.RewardShards} 💎 + 2X ENERGY HYPE (30s)!`,
				{ 255, 212, 64 }
			)
		end

		-- Rotate cleanly to next cooperative mission
		missionIndex = (missionIndex % #pool) + 1
		missionProgress = 0
	end

	if callbacks.OnMissionUpdate then
		callbacks.OnMissionUpdate(QuestService.GetServerMissionState())
	end
end

-- Record player action toward voluntary Daily Challenges
function QuestService.RecordProgress(player: Player, metric: string, amount: number?)
	local inc = math.floor(amount or 1)
	if inc <= 0 then
		return
	end
	local data = DataService.GetData(player.UserId)
	if not data then
		return
	end
	QuestService.EnsureDailyQuests(data)

	local newlyReady = false
	for _, entry in ipairs(data.Quests.Daily) do
		if not entry.Claimed then
			local def = QuestsConfig.DailyById[entry.Id]
			if def and def.Metric == metric and entry.Progress < entry.Target then
				entry.Progress = math.min(entry.Target, entry.Progress + inc)
				if entry.Progress >= entry.Target then
					newlyReady = true
					if callbacks.OnToast then
						callbacks.OnToast(
							player.UserId,
							"Challenge Ready!",
							`'{def.Title}' complete! Open [QUESTS] to claim +{def.RewardShards} 💎!`,
							"gold"
						)
					end
				end
			end
		end
	end

	-- Also contribute to matching cooperative Server Mission
	if metric == "CollectCreature" then
		QuestService.ContributeServerMission("ServerCreatures", inc)
	elseif metric == "PurchaseUpgrade" then
		QuestService.ContributeServerMission("ServerUpgrades", inc)
	elseif metric == "SurviveEvent" then
		QuestService.ContributeServerMission("ServerEvents", inc)
	end

	if newlyReady and callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
end

function QuestService.ClaimDailyQuest(player: Player, questId: string): (boolean, string)
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end
	QuestService.EnsureDailyQuests(data)

	for _, entry in ipairs(data.Quests.Daily) do
		if entry.Id == questId then
			if entry.Claimed then
				return false, "Daily challenge already claimed!"
			end
			if entry.Progress < entry.Target then
				return false, `Progress {entry.Progress}/{entry.Target} — keep playing to finish!`
			end
			local def = QuestsConfig.DailyById[questId]
			if not def then
				return false, "Unknown challenge definition."
			end

			entry.Claimed = true
			data.Energy = MathUtil.SafeAdd(data.Energy, def.RewardEnergy)
			data.Stats.TotalEnergyEarned = MathUtil.SafeAdd(data.Stats.TotalEnergyEarned, def.RewardEnergy)
			data.Shards = MathUtil.SafeAdd(data.Shards, def.RewardShards)
			data.Quests.TotalDailyCompleted += 1

			if data.Quests.TotalDailyCompleted >= 3 then
				data.Trophies["daily_champ"] = true
			end

			AnalyticsWrapper.LogEconomy(
				player,
				true,
				"Shards",
				def.RewardShards,
				data.Shards,
				"DailyQuest",
				questId
			)
			if callbacks.OnSound then
				callbacks.OnSound(player.UserId, "upgrade_success")
			end
			if callbacks.OnCelebration then
				callbacks.OnCelebration(
					player.UserId,
					"CHALLENGE CLAIMED!",
					`{def.Title}: +{def.RewardEnergy} ⚡  +{def.RewardShards} 💎`,
					{ 72, 245, 168 }
				)
			end
			if callbacks.OnStateChanged then
				callbacks.OnStateChanged(player.UserId)
			end
			return true, `Claimed +{def.RewardEnergy} ⚡ and +{def.RewardShards} 💎!`
		end
	end

	return false, "Challenge not active today."
end

function QuestService.ClaimPlaytimeReward(player: Player, rewardId: string): (boolean, string)
	local def = QuestsConfig.PlaytimeById[rewardId]
	if not def then
		return false, "Unknown playtime reward."
	end
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end
	local claimedMap = claimedPlaytimeByUser[player.UserId]
	if not claimedMap then
		claimedMap = {}
		claimedPlaytimeByUser[player.UserId] = claimedMap
	end
	if claimedMap[rewardId] then
		return false, "Reward already claimed this session!"
	end

	local elapsed = QuestService.GetSessionSeconds(player.UserId)
	if elapsed < def.RequiredSeconds then
		local remain = def.RequiredSeconds - elapsed
		return false, `Available in {MathUtil.FormatTimer(remain)}!`
	end

	claimedMap[rewardId] = true
	data.Energy = MathUtil.SafeAdd(data.Energy, def.RewardEnergy)
	data.Stats.TotalEnergyEarned = MathUtil.SafeAdd(data.Stats.TotalEnergyEarned, def.RewardEnergy)
	data.Shards = MathUtil.SafeAdd(data.Shards, def.RewardShards)
	if def.BonusBadge then
		ensureInList(data.Cosmetics.UnlockedNametags, def.BonusBadge)
	end

	AnalyticsWrapper.LogEconomy(
		player,
		true,
		"Shards",
		def.RewardShards,
		data.Shards,
		"PlaytimeGift",
		rewardId
	)
	if callbacks.OnSound then
		callbacks.OnSound(player.UserId, "collect_shard")
	end
	if callbacks.OnCelebration then
		callbacks.OnCelebration(
			player.UserId,
			"FREE PLAYTIME GIFT!",
			`{def.Label} Milestone: +{def.RewardEnergy} ⚡  +{def.RewardShards} 💎`,
			{ 56, 224, 255 }
		)
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	return true, `Claimed +{def.RewardEnergy} ⚡ and +{def.RewardShards} 💎!`
end

-- Interactive 5-Step Tutorial completion helper (server-authoritative, anti-replay currency guard!)
function QuestService.CompleteTutorialStep(player: Player, completedStep: number): boolean
	local data = DataService.GetData(player.UserId)
	if not data or data.TutorialCompleted then
		return false
	end
	local def = QuestsConfig.GetTutorialStep(completedStep)
	if not def then
		return false
	end
	-- Enforce strict sequential progression so exploiters cannot skip to step 5 reward
	if completedStep ~= data.OnboardingStep then
		return false
	end

	local stepKey = `step_{completedStep}`
	local isReplay = data.TutorialRewardsClaimed[stepKey] == true
	if not isReplay then
		data.TutorialRewardsClaimed[stepKey] = true
		data.Energy = MathUtil.SafeAdd(data.Energy, def.RewardEnergy)
		data.Stats.TotalEnergyEarned = MathUtil.SafeAdd(data.Stats.TotalEnergyEarned, def.RewardEnergy)
		data.Shards = MathUtil.SafeAdd(data.Shards, def.RewardShards)
		AnalyticsWrapper.LogEconomy(
			player,
			true,
			"Shards",
			def.RewardShards,
			data.Shards,
			"TutorialStep",
			stepKey
		)
	end

	data.OnboardingStep = completedStep + 1
	AnalyticsWrapper.LogOnboardingStep(player, completedStep + 1)

	if completedStep >= #QuestsConfig.TutorialSteps then
		data.TutorialCompleted = true
		if not isReplay then
			data.Trophies["tutorial_graduate"] = true
			ensureInList(data.Cosmetics.UnlockedNametags, Constants.TUTORIAL_GRADUATE_NAMETAG)
		end
		if callbacks.OnSound then
			callbacks.OnSound(player.UserId, "tutorial_complete")
		end
		if callbacks.OnCelebration then
			callbacks.OnCelebration(
				player.UserId,
				if isReplay then "TUTORIAL REPLAY DONE!" else "TUTORIAL COMPLETE!",
				if isReplay
					then "Refresher complete — press [H] anytime for the full guide!"
					else `Unlocked 'Rift Graduate' badge! +{def.RewardEnergy} ⚡  +{def.RewardShards} 💎`,
				{ 255, 220, 72 }
			)
		end
	else
		if callbacks.OnSound then
			callbacks.OnSound(player.UserId, "tutorial_step")
		end
		if callbacks.OnToast then
			callbacks.OnToast(
				player.UserId,
				`Tutorial Step {completedStep}/5 Done!`,
				if isReplay
					then `Replay: {def.Title} (reward already earned)`
					else `+{def.RewardEnergy} ⚡  +{def.RewardShards} 💎 — {def.Title}`,
				"success"
			)
		end
	end

	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	return true
end

function QuestService.SkipTutorial(player: Player): (boolean, string)
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end
	if data.TutorialCompleted then
		return false, "Tutorial already completed."
	end
	-- Skipping hides the banner gracefully WITHOUT granting un-earned step rewards!
	data.TutorialCompleted = true
	data.OnboardingStep = #QuestsConfig.TutorialSteps + 1
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	return true, "Tutorial paused. Press [H] or tap [GUIDE] anytime to reopen or replay!"
end

-- v2.1.0-rc1: Safe Tutorial Replay (preserves TutorialRewardsClaimed so zero duplicate currency exploits!)
function QuestService.RestartTutorial(player: Player): (boolean, string)
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end
	data.TutorialCompleted = false
	data.OnboardingStep = 1
	if callbacks.OnSound then
		callbacks.OnSound(player.UserId, "tutorial_open")
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	local hadRewards = data.TutorialRewardsClaimed["step_1"] == true
	if hadRewards then
		return true, "Tutorial restarted from Step 1 (previously claimed rewards stay locked)."
	end
	return true, "Tutorial started from Step 1 — follow the guide arrow!"
end

-- v2.1.0-rc1: Free permanent Career Milestone progression & claiming (100% free, zero P2W!)
function QuestService.GetMilestoneProgress(
	data: Types.PlayerProfileData,
	def: QuestsConfig.CareerMilestoneDef
): number
	if def.StatKey == "CreaturesCollected" then
		return math.max(data.Stats.TotalCreaturesCollected or 0, #data.Creatures)
	elseif def.StatKey == "TotalEnergyEarned" then
		return math.floor(data.Stats.TotalEnergyEarned or 0)
	elseif def.StatKey == "UpgradesPurchased" then
		local u = data.Upgrades
		local sum = 0
		for _, lvl in pairs(u :: { [string]: number }) do
			if type(lvl) == "number" and lvl > 1 then
				sum += math.floor(lvl - 1)
			end
		end
		return sum
	elseif def.StatKey == "FusionsCompleted" then
		return data.Stats.TotalFusions or 0
	elseif def.StatKey == "CodexCount" then
		local count = 0
		for _, discovered in pairs(data.Codex) do
			if discovered then
				count += 1
			end
		end
		return count
	end
	return 0
end

function QuestService.GetClaimedMilestoneIds(data: Types.PlayerProfileData): { string }
	local out: { string } = {}
	for _, m in ipairs(QuestsConfig.CareerMilestones) do
		if data.Trophies[`ms:{m.Id}`] == true then
			table.insert(out, m.Id)
		end
	end
	table.sort(out)
	return out
end

function QuestService.ClaimMilestone(player: Player, milestoneId: string): (boolean, string)
	local def = QuestsConfig.MilestoneById[milestoneId]
	if not def then
		return false, "Unknown career milestone."
	end
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end
	local key = `ms:{def.Id}`
	if data.Trophies[key] == true then
		return false, "Milestone already claimed!"
	end
	local progress = QuestService.GetMilestoneProgress(data, def)
	if progress < def.Target then
		return false,
			`Progress {MathUtil.FormatCompact(progress)}/{MathUtil.FormatCompact(def.Target)} — keep playing!`
	end

	data.Trophies[key] = true
	data.Energy = MathUtil.SafeAdd(data.Energy, def.RewardEnergy)
	data.Stats.TotalEnergyEarned = MathUtil.SafeAdd(data.Stats.TotalEnergyEarned, def.RewardEnergy)
	data.Shards = MathUtil.SafeAdd(data.Shards, def.RewardShards)
	if def.RewardBadge then
		ensureInList(data.Cosmetics.UnlockedNametags, def.RewardBadge)
	end

	AnalyticsWrapper.LogEconomy(
		player,
		true,
		"Shards",
		def.RewardShards,
		data.Shards,
		"CareerMilestone",
		def.Id
	)
	if callbacks.OnSound then
		callbacks.OnSound(player.UserId, "milestone_claim")
	end
	if callbacks.OnCelebration then
		callbacks.OnCelebration(
			player.UserId,
			"MILESTONE UNLOCKED!",
			`{def.Icon} {def.Title}: +{MathUtil.FormatCompact(def.RewardEnergy)} ⚡  +{def.RewardShards} 💎`,
			{ 255, 206, 58 }
		)
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	return true,
		`Claimed {def.Title}: +{MathUtil.FormatCompact(def.RewardEnergy)} ⚡ & +{def.RewardShards} 💎!`
end

return QuestService
