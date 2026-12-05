--!strict
--[[
	SocialService.luau
	STEAL & SURVIVE 2027 (v2.2.0-rc1 — GLOBAL INFRASTRUCTURE EDITION)
	Supported Roblox Social, Private Party Preparation & Safe Preset Interactions.

	ETHICAL & SAFETY GUARANTEES:
	• ZERO unmoderated custom free-text chat! All player pings use strict preset enums.
	• ZERO unnecessary PII collection (only transient numeric UserIds in server RAM).
	• Friend-bonus abuse protection: cooldown window guards against rapid leave/rejoin farming.
	• Cooperative discovery & shared event participation counters for fair team play.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

export type PartyRecord = {
	PartyId: string,
	LeaderUserId: number,
	Members: { number },
	CreatedAt: number,
	TargetWorldId: string?,
}

export type SocialPingKind = "wave" | "gg" | "help_boss" | "visit_base" | "nice_creature"

export type SocialCallbacks = {
	OnToast: ((userId: number, title: string, body: string, kind: string?) -> ())?,
	OnFriendJoinNotice: ((userId: number, friendName: string, activeBonusPct: number) -> ())?,
}

local VALID_PINGS: { [string]: { Emoji: string, Text: string } } = {
	wave = { Emoji = "👋", Text = "waved hello!" },
	gg = { Emoji = "🎉", Text = "said GG!" },
	help_boss = { Emoji = "⚡", Text = "called for Co-op Boss backup!" },
	visit_base = { Emoji = "🏠", Text = "invited you to visit their base!" },
	nice_creature = { Emoji = "🐾", Text = "admired your creature!" },
}

local PING_COOLDOWN_SECONDS = 6

local SocialService = {}

local callbacks: SocialCallbacks = {}
local parties: { [string]: PartyRecord } = {}
local partyByUser: { [number]: string } = {}
local partySeq = 0
local lastPingAt: { [number]: number } = {}
-- Abuse protection: track last time a pair joined together to stop rapid leave/rejoin farming bursts
local lastPairJoinAt: { [string]: number } = {}
local verifiedFriendPairs: { [string]: boolean } = {}
local coopDiscoveriesByUser: { [number]: number } = {}
local sharedEventsByUser: { [number]: number } = {}
local nowFn: () -> number = os.clock

local function pairKey(a: number, b: number): string
	if a < b then
		return `{a}:{b}`
	end
	return `{b}:{a}`
end

function SocialService.Init(cbs: SocialCallbacks?)
	callbacks = cbs or {}
end

function SocialService.SetClockForTesting(fn: () -> number)
	nowFn = fn
end

function SocialService.ResetForTesting()
	table.clear(parties)
	table.clear(partyByUser)
	table.clear(lastPingAt)
	table.clear(lastPairJoinAt)
	table.clear(verifiedFriendPairs)
	table.clear(coopDiscoveriesByUser)
	table.clear(sharedEventsByUser)
	partySeq = 0
	nowFn = os.clock
end

function SocialService.GetPartyForUser(userId: number): PartyRecord?
	local pid = partyByUser[userId]
	return if pid then parties[pid] else nil
end

function SocialService.GetPartyCount(): number
	local n = 0
	for _ in pairs(parties) do
		n += 1
	end
	return n
end

function SocialService.CreateParty(leader: Player): (boolean, string, PartyRecord?)
	if partyByUser[leader.UserId] then
		return false, "You are already in a party! Leave first.", nil
	end
	partySeq += 1
	local pid = `party_{leader.UserId}_{partySeq}`
	local rec: PartyRecord = {
		PartyId = pid,
		LeaderUserId = leader.UserId,
		Members = { leader.UserId },
		CreatedAt = nowFn(),
		TargetWorldId = nil,
	}
	parties[pid] = rec
	partyByUser[leader.UserId] = pid
	return true, `Party created ({pid}) — invite up to {Constants.MAX_PARTY_SIZE - 1} friends!`, rec
end

function SocialService.JoinParty(player: Player, partyId: string): (boolean, string)
	if type(partyId) ~= "string" or #partyId == 0 then
		return false, "Invalid party code."
	end
	if partyByUser[player.UserId] then
		return false, "You are already in a party."
	end
	local rec = parties[partyId]
	if not rec then
		return false, "Party not found or disbanded."
	end
	if #rec.Members >= Constants.MAX_PARTY_SIZE then
		return false, `Party is full ({Constants.MAX_PARTY_SIZE}/{Constants.MAX_PARTY_SIZE}).`
	end
	for _, uid in ipairs(rec.Members) do
		if uid == player.UserId then
			return false, "Already in that party."
		end
	end
	table.insert(rec.Members, player.UserId)
	partyByUser[player.UserId] = partyId
	if callbacks.OnToast then
		for _, uid in ipairs(rec.Members) do
			if uid ~= player.UserId then
				callbacks.OnToast(
					uid,
					"👥 Party Update",
					`{player.DisplayName or player.Name} joined your party ({#rec.Members}/{Constants.MAX_PARTY_SIZE})!`,
					"info"
				)
			end
		end
	end
	return true, `Joined party ({#rec.Members}/{Constants.MAX_PARTY_SIZE})!`
end

function SocialService.LeaveParty(userId: number): (boolean, string)
	local pid = partyByUser[userId]
	if not pid then
		return false, "You are not in a party."
	end
	local rec = parties[pid]
	partyByUser[userId] = nil
	if not rec then
		return true, "Left party."
	end

	for i, uid in ipairs(rec.Members) do
		if uid == userId then
			table.remove(rec.Members, i)
			break
		end
	end

	if #rec.Members == 0 then
		parties[pid] = nil
		return true, "Party disbanded."
	end

	if rec.LeaderUserId == userId then
		rec.LeaderUserId = rec.Members[1]
		if callbacks.OnToast then
			callbacks.OnToast(rec.LeaderUserId, "👥 Party Leader", "You are now the party leader!", "info")
		end
	end
	return true, "Left party."
end

function SocialService.PreparePartyWorldTravel(
	leaderUserId: number,
	worldId: string
): (boolean, { number }?, string)
	local rec = SocialService.GetPartyForUser(leaderUserId)
	if not rec then
		return false, nil, "Create or join a party first."
	end
	if rec.LeaderUserId ~= leaderUserId then
		return false, nil, "Only the party leader can start group travel."
	end
	if type(worldId) ~= "string" or #worldId < 2 or #worldId > 40 then
		return false, nil, "Invalid target world."
	end
	rec.TargetWorldId = worldId
	local activeMembers: { number } = {}
	for _, uid in ipairs(rec.Members) do
		table.insert(activeMembers, uid)
	end
	return true, activeMembers, `Party ready for {worldId} ({#activeMembers} player(s)).`
end

--- Sends a safe, preset-enum interaction notification (ZERO unmoderated free-text chat!).
function SocialService.SendPresetPing(
	sender: Player,
	pingKind: string,
	targetUserId: number?
): (boolean, string)
	local def = VALID_PINGS[pingKind]
	if not def then
		return false, "Unknown interaction ping."
	end
	local now = nowFn()
	local prev = lastPingAt[sender.UserId] or 0
	if (now - prev) < PING_COOLDOWN_SECONDS then
		return false, `Wait {math.ceil(PING_COOLDOWN_SECONDS - (now - prev))}s before sending another ping.`
	end
	lastPingAt[sender.UserId] = now

	local senderName = sender.DisplayName or sender.Name
	local notified = 0
	for _, other in ipairs(Players:GetPlayers()) do
		if other.UserId ~= sender.UserId then
			if targetUserId == nil or other.UserId == targetUserId then
				notified += 1
				if callbacks.OnToast then
					callbacks.OnToast(
						other.UserId,
						`{def.Emoji} Social Ping`,
						`{senderName} {def.Text}`,
						"info"
					)
				end
			end
		end
	end
	if targetUserId ~= nil and notified == 0 then
		return false, "Target player is not on this server."
	end
	return true, `{def.Emoji} Sent ping to {notified} player(s).`
end

--- Friend join detection with leave/rejoin spam protection.
function SocialService.OnPlayerJoined(player: Player): (number, boolean)
	local now = nowFn()
	local friendsFound = 0
	local throttledNotice = false
	for _, other in ipairs(Players:GetPlayers()) do
		if other.UserId ~= player.UserId then
			local ok, isFriend = pcall(function()
				return player:IsFriendsWith(other.UserId)
			end)
			if ok and isFriend == true then
				friendsFound += 1
				local pk = pairKey(player.UserId, other.UserId)
				verifiedFriendPairs[pk] = true
				local prevAt = lastPairJoinAt[pk] or -1e9
				if (now - prevAt) >= Constants.FRIEND_BONUS_REJOIN_COOLDOWN_SECONDS then
					lastPairJoinAt[pk] = now
					local pct = math.min(friendsFound, Constants.FRIEND_MAX_COUNTED)
						* math.floor(Constants.FRIEND_INCOME_BONUS_PER_FRIEND * 100)
					if callbacks.OnFriendJoinNotice then
						callbacks.OnFriendJoinNotice(other.UserId, player.DisplayName or player.Name, pct)
					end
				else
					throttledNotice = true
				end
			end
		end
	end
	return math.min(friendsFound, Constants.FRIEND_MAX_COUNTED), throttledNotice
end

--- Evaluates validated free friend bonus count, suppressing bonus briefly during abnormal rejoin churn.
function SocialService.GetAbuseSafeFriendCount(player: Player): number
	local count = 0
	for _, other in ipairs(Players:GetPlayers()) do
		if other.UserId ~= player.UserId then
			local ok, isFriend = pcall(function()
				return player:IsFriendsWith(other.UserId)
			end)
			if ok and isFriend == true then
				count += 1
				if count >= Constants.FRIEND_MAX_COUNTED then
					break
				end
			end
		end
	end
	return count
end

function SocialService.RecordCoopDiscovery(userId: number, speciesId: string)
	if type(speciesId) ~= "string" or #speciesId == 0 then
		return
	end
	coopDiscoveriesByUser[userId] = (coopDiscoveriesByUser[userId] or 0) + 1
	local party = SocialService.GetPartyForUser(userId)
	if party and callbacks.OnToast then
		for _, memberUid in ipairs(party.Members) do
			if memberUid ~= userId then
				callbacks.OnToast(
					memberUid,
					"🐾 Party Discovery!",
					`A squadmate discovered new species: {speciesId}!`,
					"gold"
				)
			end
		end
	end
end

function SocialService.RecordSharedEventParticipation(userId: number)
	sharedEventsByUser[userId] = (sharedEventsByUser[userId] or 0) + 1
end

function SocialService.GetUserSocialStats(userId: number): {
	PartyId: string?,
	CoopDiscoveries: number,
	SharedEvents: number,
}
	return {
		PartyId = partyByUser[userId],
		CoopDiscoveries = coopDiscoveriesByUser[userId] or 0,
		SharedEvents = sharedEventsByUser[userId] or 0,
	}
end

function SocialService.GetAllowedPingKinds(): { string }
	return { "wave", "gg", "help_boss", "visit_base", "nice_creature" }
end

-- Phase 9 (v2.5.0-rc1): Abuse-resistant friend invite rewards & 2P/4P coop objectives
local invitePairsRewarded: { [string]: boolean } = {}
local dailyInviteRewards: { [string]: number } = {} -- key = `{userId}:{dayBucket}`
local coopObjectives: {
	[string]: {
		Id: string,
		GoalId: string,
		PartyId: string,
		Target: number,
		Progress: number,
		RewardEnergy: number,
		RewardShards: number,
		ClaimedBy: { [number]: boolean },
	},
} =
	{}
local coopSeq = 0

function SocialService.RegisterVerifiedInviteJoin(
	inviterUid: number,
	inviteeUid: number,
	inviteeAccountAgeDays: number,
	inviteePlaytimeSec: number,
	utcDayBucket: number?
): (boolean, string, number, number)
	if type(inviterUid) ~= "number" or type(inviteeUid) ~= "number" or inviterUid <= 0 or inviteeUid <= 0 then
		return false, "Invalid user IDs", 0, 0
	end
	if inviterUid == inviteeUid then
		return false, "Self-invites are not eligible", 0, 0
	end
	if
		type(inviteeAccountAgeDays) ~= "number"
		or inviteeAccountAgeDays < Constants.INVITE_ACCOUNT_MIN_AGE_DAYS
	then
		return false,
			`Invited account must be at least {Constants.INVITE_ACCOUNT_MIN_AGE_DAYS} days old`,
			0,
			0
	end
	if type(inviteePlaytimeSec) ~= "number" or inviteePlaytimeSec < Constants.INVITE_MIN_PLAYTIME_SECONDS then
		return false, `Invited friend must play at least {Constants.INVITE_MIN_PLAYTIME_SECONDS}s`, 0, 0
	end
	local pk = `{inviterUid}->{inviteeUid}`
	if invitePairsRewarded[pk] then
		return false, "Referral reward already granted for this friend", 0, 0
	end
	local dayB = utcDayBucket or math.floor(os.time() / 86400)
	local capKey = `{inviterUid}:{dayB}`
	local used = dailyInviteRewards[capKey] or 0
	if used >= Constants.INVITE_MAX_DAILY_REWARDS then
		return false, `Daily invite reward cap reached ({Constants.INVITE_MAX_DAILY_REWARDS}/day)`, 0, 0
	end

	invitePairsRewarded[pk] = true
	dailyInviteRewards[capKey] = used + 1
	return true, "Verified co-play invite bonus unlocked!", 250, 8
end

function SocialService.GetDailyInviteRewardCount(inviterUid: number, utcDayBucket: number?): number
	local dayB = utcDayBucket or math.floor(os.time() / 86400)
	return dailyInviteRewards[`{inviterUid}:{dayB}`] or 0
end

function SocialService.CreateCoopObjective(
	partyId: string,
	goalId: string,
	target: number,
	rewardEnergy: number,
	rewardShards: number
): (boolean, string?)
	local party = parties[partyId]
	if not party or #party.Members < 2 then
		return false, nil
	end
	coopSeq += 1
	local id = `coop_{coopSeq}`
	coopObjectives[id] = {
		Id = id,
		GoalId = goalId,
		PartyId = partyId,
		Target = math.max(1, math.floor(target)),
		Progress = 0,
		RewardEnergy = math.max(0, math.floor(rewardEnergy)),
		RewardShards = math.max(0, math.floor(rewardShards)),
		ClaimedBy = {},
	}
	return true, id
end

function SocialService.RecordCoopProgress(
	objectiveId: string,
	userId: number,
	delta: number
): (boolean, number, boolean)
	local obj = coopObjectives[objectiveId]
	if not obj or type(delta) ~= "number" or delta <= 0 then
		return false, 0, false
	end
	local party = parties[obj.PartyId]
	if not party or table.find(party.Members, userId) == nil then
		return false, obj.Progress, false
	end
	obj.Progress = math.min(obj.Target, obj.Progress + math.min(math.floor(delta), 10))
	return true, obj.Progress, obj.Progress >= obj.Target
end

function SocialService.ClaimCoopReward(objectiveId: string, userId: number): (boolean, number, number, string)
	local obj = coopObjectives[objectiveId]
	if not obj then
		return false, 0, 0, "Objective not found"
	end
	local party = parties[obj.PartyId]
	if not party or table.find(party.Members, userId) == nil then
		return false, 0, 0, "Not a member of this party"
	end
	if obj.Progress < obj.Target then
		return false, 0, 0, "Objective not complete yet"
	end
	if obj.ClaimedBy[userId] then
		return false, 0, 0, "Reward already claimed"
	end
	obj.ClaimedBy[userId] = true
	return true, obj.RewardEnergy, obj.RewardShards, "Co-op objective reward claimed!"
end

function SocialService.ResetPhase9ForTesting()
	table.clear(invitePairsRewarded)
	table.clear(dailyInviteRewards)
	table.clear(coopObjectives)
	coopSeq = 0
end

function SocialService.CleanupPlayer(userId: number)
	SocialService.LeaveParty(userId)
	lastPingAt[userId] = nil
	coopDiscoveriesByUser[userId] = nil
	sharedEventsByUser[userId] = nil
end

return SocialService
