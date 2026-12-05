--!strict
--[[
	CaptureAndInviteController.luau
	STEAL & SURVIVE 2027 (v2.5.0-rc1 — GLOBAL GROWTH EDITION)
	Player-initiated, consent-strict Roblox SocialService Invite & CaptureService Screenshot helper.

	COMPLIANCE & PRIVACY GUARANTEES:
	  • NEVER sends friend invitations automatically — strictly triggered by player click!
	  • NEVER records video or publishes screenshots without explicit player confirmation!
	  • Enforces cooldown windows (`Constants.INVITE_PROMPT_COOLDOWN_SECONDS`,
	    `Constants.CAPTURE_COOLDOWN_SECONDS`) to prevent accidental spam.
	  • Caps `ExperienceInviteOptions.LaunchData` strictly to 200 characters (official Roblox limit).
	  • Honors player opt-out (`userRejectedGallerySave`) so players are never nagged.
]]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

local CaptureAndInviteController = {}

local clockFn: () -> number = os.clock
local lastInvitePromptAt = -9999
local lastCaptureAt = -9999
local userRejectedGallerySave = false
local invitesPromptedCount = 0
local capturesRequestedCount = 0

function CaptureAndInviteController.Init()
	-- Passive helper controller: zero unsolicited popups on spawn!
end

function CaptureAndInviteController.SetClockForTesting(fn: () -> number)
	clockFn = fn
end

function CaptureAndInviteController.ResetForTesting()
	clockFn = os.clock
	lastInvitePromptAt = -9999
	lastCaptureAt = -9999
	userRejectedGallerySave = false
	invitesPromptedCount = 0
	capturesRequestedCount = 0
end

--- Builds safe JSON launch data (strictly <= 200 characters per Roblox docs).
function CaptureAndInviteController.BuildSafeLaunchData(inviterUserId: number, contextTag: string?): string
	local payload = {
		ref = math.floor(inviterUserId),
		src = string.sub(contextTag or "invite", 1, 24),
	}
	local ok, encoded = pcall(function()
		return HttpService:JSONEncode(payload)
	end)
	local out = if ok and type(encoded) == "string" then encoded else `ref={math.floor(inviterUserId)}`
	if #out > Constants.INVITE_LAUNCH_DATA_MAX_CHARS then
		out = string.sub(out, 1, Constants.INVITE_LAUNCH_DATA_MAX_CHARS)
	end
	return out
end

--- Official Roblox friend invitation prompt — MUST only be called from an explicit button click!
function CaptureAndInviteController.RequestFriendInvite(
	playerInitiated: boolean,
	promptMessage: string?
): (boolean, string)
	if playerInitiated ~= true then
		return false, "Blocked: friend invites must be explicitly player-initiated."
	end
	local t = clockFn()
	if (t - lastInvitePromptAt) < Constants.INVITE_PROMPT_COOLDOWN_SECONDS then
		local rem = math.ceil(Constants.INVITE_PROMPT_COOLDOWN_SECONDS - (t - lastInvitePromptAt))
		return false, `Please wait {rem}s before opening the invite prompt again.`
	end
	local lp = Players.LocalPlayer
	if not lp then
		return false, "LocalPlayer unavailable."
	end

	local okSvc, socialSvc = pcall(function()
		return game:GetService("SocialService")
	end)
	if not okSvc or not socialSvc then
		return false, "SocialService unavailable on this platform."
	end

	local okCan, canSend = pcall(function()
		return (socialSvc :: any):CanSendGameInviteAsync(lp)
	end)
	if not okCan or canSend ~= true then
		return false, "Friend invites are currently unavailable for this account/region."
	end

	lastInvitePromptAt = t
	invitesPromptedCount += 1

	local okPrompt = pcall(function()
		local optsAny: any = Instance.new("ExperienceInviteOptions")
		local socialAny: any = socialSvc
		optsAny.PromptMessage = string.sub(
			promptMessage or "Invite friends to explore & collect creatures together!",
			1,
			100
		)
		optsAny.LaunchData = CaptureAndInviteController.BuildSafeLaunchData(lp.UserId, "party_btn")
		socialAny:PromptGameInvite(lp, optsAny)
	end)
	if not okPrompt then
		return false, "Invite dialog could not be displayed."
	end
	return true, "Opened Roblox invite dialog."
end

--- Optional, player-initiated screenshot capture via official Roblox CaptureService.
--- NEVER saves or shares without explicit player confirmation inside Roblox's native dialog!
function CaptureAndInviteController.RequestOptionalScreenshot(
	playerInitiated: boolean,
	onReady: ((contentId: any) -> ())?
): (boolean, string)
	if playerInitiated ~= true then
		return false, "Blocked: screenshots must be explicitly player-initiated."
	end
	if userRejectedGallerySave then
		return false, "Player previously declined gallery saves this session."
	end
	local t = clockFn()
	if (t - lastCaptureAt) < Constants.CAPTURE_COOLDOWN_SECONDS then
		local rem = math.ceil(Constants.CAPTURE_COOLDOWN_SECONDS - (t - lastCaptureAt))
		return false, `Please wait {rem}s before taking another capture.`
	end

	local okSvc, capSvc = pcall(function()
		return game:GetService("CaptureService")
	end)
	if not okSvc or not capSvc or type((capSvc :: any).CaptureScreenshot) ~= "function" then
		return false, "CaptureService not supported in this environment."
	end

	lastCaptureAt = t
	capturesRequestedCount += 1

	local okCap = pcall(function()
		local capAny: any = capSvc
		capAny:CaptureScreenshot(function(contentId: any)
			if onReady then
				onReady(contentId)
			end
			if type(capAny.PromptSaveCapturesToGallery) == "function" then
				capAny:PromptSaveCapturesToGallery({ contentId }, function(results: { [any]: boolean })
					local acceptedAny = false
					if type(results) == "table" then
						for _, accepted in pairs(results) do
							if accepted then
								acceptedAny = true
							end
						end
					end
					if not acceptedAny then
						userRejectedGallerySave = true
					end
				end)
			end
		end)
	end)
	if not okCap then
		return false, "Screenshot capture unavailable."
	end
	return true, "Capture requested — awaiting player confirmation."
end

function CaptureAndInviteController.GetStats()
	return {
		InvitesPrompted = invitesPromptedCount,
		CapturesRequested = capturesRequestedCount,
		UserRejectedGallerySave = userRejectedGallerySave,
	}
end

return CaptureAndInviteController
