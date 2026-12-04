--!strict
--[[
	FeedbackService.luau
	STEAL & SURVIVE 2027 — Privacy-safe, rate-limited in-game player feedback loop.
	Uses structured categories & TextService filtering (no unmoderated PII leakage).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Sanitizer = require(Shared:WaitForChild("Util"):WaitForChild("Sanitizer"))
local SecurityService = require(script.Parent:WaitForChild("SecurityService"))
local AnalyticsWrapper = require(script.Parent:WaitForChild("AnalyticsServiceWrapper"))

local ALLOWED_CATEGORIES: { [string]: boolean } = {
	LoveIt = true,
	BugReport = true,
	CreatureIdea = true,
	BalanceNote = true,
	MobileUX = true,
}

local FeedbackService = {}

local lastSubmittedAt: { [number]: number } = {}
local recentEntries: { { Time: number, UserId: number, Category: string, Rating: number, Note: string } } = {}

function FeedbackService.Submit(
	player: Player,
	rawCategory: any,
	rawRating: any,
	rawNote: any
): (boolean, string)
	if not SecurityService.CheckRateLimit(player.UserId, "SubmitFeedback") then
		return false, "Please wait before sending more feedback."
	end

	local now = os.clock()
	local prev = lastSubmittedAt[player.UserId]
	if prev and (now - prev) < Constants.FEEDBACK_COOLDOWN_SECONDS then
		return false, "Feedback cooldown active. Thank you for helping!"
	end

	local category = Sanitizer.ExpectEnum(rawCategory, ALLOWED_CATEGORIES)
	if not category then
		return false, "Invalid feedback category."
	end

	local rating = Sanitizer.ExpectInt(rawRating, 1, 5)
	if not rating then
		return false, "Rating must be between 1 and 5."
	end

	local note = ""
	if rawNote ~= nil and rawNote ~= "" then
		local cleanStr = Sanitizer.ExpectString(rawNote, Constants.MAX_FEEDBACK_LENGTH, 0)
		if not cleanStr then
			return false, "Note is too long or invalid."
		end
		note = Sanitizer.TrimWhitespace(cleanStr)
		-- Filter free text via Roblox TextService in live environments
		if #note > 0 and not RunService:IsStudio() then
			local ok, filtered = pcall(function()
				local res = TextService:FilterStringAsync(note, player.UserId)
				return res:GetNonChatStringForBroadcastAsync()
			end)
			note = if ok and type(filtered) == "string" then filtered else "[filtered]"
		end
	end

	lastSubmittedAt[player.UserId] = now
	table.insert(recentEntries, {
		Time = os.time(),
		UserId = player.UserId,
		Category = category,
		Rating = rating,
		Note = note,
	})
	if #recentEntries > 100 then
		table.remove(recentEntries, 1)
	end

	AnalyticsWrapper.LogCustom(player, `Feedback_{category}`, rating)
	return true, "Thank you! Your feedback was recorded for the next Saturday update."
end

function FeedbackService.CleanupPlayer(userId: number)
	lastSubmittedAt[userId] = nil
end

function FeedbackService.GetRecentForTesting()
	return recentEntries
end

return FeedbackService
