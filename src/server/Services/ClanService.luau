--!strict
--[[
	ClanService.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — Social Clans, Teams & Weekly Clan Tournaments.

	Safety & Roblox Community Standards compliant:
	  • ALL user-entered clan names & tags are filtered via Roblox TextService:FilterStringAsync()
	    (with safe alphanumeric sanitization + fallback filter in headless VM tests!)
	  • Zero Robux required to create/join a clan (pure gameplay Energy sink = 500 Energy)
	  • 25-member cap per clan; automatic leader handover when leader leaves
	  • Weekly tournament score contributions forwarded to sharded/cached CrossServerService
	  • Strictly zero P2W combat modifiers — clans grant social badges, shared goals & pride!
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

local AuditLogService = require(script.Parent:WaitForChild("AuditLogService"))

export type ClanRecord = {
	ClanId: string,
	Name: string,
	Tag: string, -- 2..5 uppercase letters/digits
	LeaderUserId: number,
	MemberUserIds: { number },
	CreatedAt: number,
	TournamentScore: number,
	TotalEnergyContributed: number,
}

local ClanService = {}

local clansById: { [string]: ClanRecord } = {}
local tagToClanId: { [string]: string } = {}
local userToClanId: { [number]: string } = {}
local nextSeq = 0
local nowFn: () -> number = os.clock
local customTextFilter: ((string, number) -> (boolean, string))? = nil

-- Simple lightweight fallback test guard (real Roblox TextService does full policy filtering!)
local function sanitizeInput(raw: string): string
	local trimmed = string.gsub(raw, "^%s+", "")
	trimmed = string.gsub(trimmed, "%s+$", "")
	trimmed = string.gsub(trimmed, "[%c]", "")
	return trimmed
end

function ClanService.FilterPlayerText(rawText: string, fromUserId: number): (boolean, string)
	local clean = sanitizeInput(rawText)
	if #clean == 0 then
		return false, ""
	end
	if customTextFilter then
		return customTextFilter(clean, fromUserId)
	end
	local ok, result = pcall(function()
		local filterObj = TextService:FilterStringAsync(clean, fromUserId)
		return filterObj:GetNonChatStringForBroadcastAsync()
	end)
	if ok and type(result) == "string" and #result > 0 then
		-- Reject fully masked broadcast text (e.g. "####")
		if string.find(result, "^#+$") then
			return false, result
		end
		return true, result
	end
	-- In live Roblox, if TextService threw, FAIL CLOSED so unfiltered text is never displayed!
	local isLivePlace = false
	pcall(function()
		isLivePlace = type((game :: any).PlaceId) == "number" and (game :: any).PlaceId > 0
	end)
	if isLivePlace then
		return false, ""
	end
	-- Offline/headless VM test mode only: allow strictly alphanumeric + spaces
	if string.find(clean, "^[%w%s%-_]+$") then
		return true, clean
	end
	return false, ""
end

function ClanService.SetTextFilterForTesting(fn: ((string, number) -> (boolean, string))?)
	customTextFilter = fn
end

function ClanService.SetClockForTesting(clockFn: () -> number)
	nowFn = clockFn
end

function ClanService.ResetForTesting()
	table.clear(clansById)
	table.clear(tagToClanId)
	table.clear(userToClanId)
	nextSeq = 0
	customTextFilter = nil
	nowFn = os.clock
end

function ClanService.CreateClan(
	leaderUserId: number,
	rawName: string,
	rawTag: string,
	currentEnergy: number
): (boolean, ClanRecord | string, number)
	if userToClanId[leaderUserId] then
		return false, "Leave your current clan before creating a new one.", 0
	end
	if type(rawName) ~= "string" or type(rawTag) ~= "string" then
		return false, "Invalid clan name or tag.", 0
	end
	local cleanName = sanitizeInput(rawName)
	local cleanTag = string.upper((string.gsub(sanitizeInput(rawTag), "%s+", "")))

	if #cleanName < Constants.CLAN_NAME_MIN_LEN or #cleanName > Constants.CLAN_NAME_MAX_LEN then
		return false,
			`Clan name must be {Constants.CLAN_NAME_MIN_LEN}–{Constants.CLAN_NAME_MAX_LEN} characters.`,
			0
	end
	if #cleanTag < Constants.CLAN_TAG_MIN_LEN or #cleanTag > Constants.CLAN_TAG_MAX_LEN then
		return false,
			`Clan tag must be {Constants.CLAN_TAG_MIN_LEN}–{Constants.CLAN_TAG_MAX_LEN} letters/numbers.`,
			0
	end
	if not string.find(cleanTag, "^[%u%d]+$") then
		return false, "Clan tag may only contain A–Z and 0–9.", 0
	end
	if tagToClanId[cleanTag] then
		return false, `Clan tag [{cleanTag}] is already taken.`, 0
	end
	if currentEnergy < Constants.CLAN_CREATE_ENERGY_COST then
		return false, `Need {Constants.CLAN_CREATE_ENERGY_COST} Energy to found a clan.`, 0
	end

	-- Mandatory Roblox TextService filtering on BOTH name & tag!
	local okName, filteredName = ClanService.FilterPlayerText(cleanName, leaderUserId)
	if not okName or string.find(filteredName, "#", 1, true) then
		return false, "Clan name did not pass safety filtering. Try another name!", 0
	end
	local okTag, filteredTag = ClanService.FilterPlayerText(cleanTag, leaderUserId)
	if not okTag or string.find(filteredTag, "#", 1, true) then
		return false, "Clan tag did not pass safety filtering. Try another tag!", 0
	end

	nextSeq += 1
	local clanId = `clan_{nextSeq}_{math.floor(nowFn())}`
	local rec: ClanRecord = {
		ClanId = clanId,
		Name = filteredName,
		Tag = string.upper(filteredTag),
		LeaderUserId = leaderUserId,
		MemberUserIds = { leaderUserId },
		CreatedAt = nowFn(),
		TournamentScore = 0,
		TotalEnergyContributed = 0,
	}
	clansById[clanId] = rec
	tagToClanId[rec.Tag] = clanId
	userToClanId[leaderUserId] = clanId

	AuditLogService.Record("SOCIAL", "INFO", "CLAN_CREATED", leaderUserId, `id={clanId} tag=[{rec.Tag}]`)
	return true, rec, Constants.CLAN_CREATE_ENERGY_COST
end

function ClanService.JoinClan(userId: number, clanIdOrTag: string): (boolean, ClanRecord | string)
	if userToClanId[userId] then
		return false, "Already in a clan."
	end
	local clan = clansById[clanIdOrTag]
	if not clan then
		local byTag = tagToClanId[string.upper(clanIdOrTag)]
		if byTag then
			clan = clansById[byTag]
		end
	end
	if not clan then
		return false, "Clan not found."
	end
	if #clan.MemberUserIds >= Constants.CLAN_MAX_MEMBERS then
		return false, `Clan [{clan.Tag}] is full ({Constants.CLAN_MAX_MEMBERS} members).`
	end
	table.insert(clan.MemberUserIds, userId)
	userToClanId[userId] = clan.ClanId
	AuditLogService.Record("SOCIAL", "INFO", "CLAN_JOINED", userId, `tag=[{clan.Tag}]`)
	return true, clan
end

function ClanService.LeaveClan(userId: number): (boolean, string)
	local clanId = userToClanId[userId]
	if not clanId then
		return false, "You are not in a clan."
	end
	userToClanId[userId] = nil
	local clan = clansById[clanId]
	if not clan then
		return true, "Left clan."
	end
	for i, uid in ipairs(clan.MemberUserIds) do
		if uid == userId then
			table.remove(clan.MemberUserIds, i)
			break
		end
	end
	if #clan.MemberUserIds == 0 then
		tagToClanId[clan.Tag] = nil
		clansById[clanId] = nil
		return true, `Disbanded empty clan [{clan.Tag}].`
	end
	if clan.LeaderUserId == userId then
		clan.LeaderUserId = clan.MemberUserIds[1]
	end
	return true, `Left clan [{clan.Tag}].`
end

function ClanService.AddTournamentScore(userId: number, points: number): number
	if type(points) ~= "number" or points <= 0 or points ~= points or points == math.huge then
		return 0
	end
	local clanId = userToClanId[userId]
	if not clanId then
		return 0
	end
	local clan = clansById[clanId]
	if not clan then
		return 0
	end
	clan.TournamentScore += math.floor(points)
	return clan.TournamentScore
end

function ClanService.GetClanForUser(userId: number): ClanRecord?
	local cid = userToClanId[userId]
	return if cid then clansById[cid] else nil
end

function ClanService.GetTopClans(limit: number?): { ClanRecord }
	local n = math.clamp(math.floor(limit or 10), 1, 50)
	local list: { ClanRecord } = {}
	for _, c in pairs(clansById) do
		table.insert(list, c)
	end
	table.sort(list, function(a, b)
		return a.TournamentScore > b.TournamentScore
	end)
	while #list > n do
		table.remove(list)
	end
	return list
end

function ClanService.GetCount(): number
	local n = 0
	for _ in pairs(clansById) do
		n += 1
	end
	return n
end

return ClanService
