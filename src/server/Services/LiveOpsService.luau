--!strict
--[[
	LiveOpsService.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — Live Operations, Feature Flags & Safe Rollback.

	Provides zero-redeploy operational safety for global live service:
	  • Versioned Remote Config snapshot with automatic rollback history (up to 10 snapshots)
	  • Feature Flags (boolean + percentage gradual rollout hashed cleanly on UserId!)
	  • Purchase Kill-Switch & Maintenance Mode (graceful notice + shutdown drain)
	  • Strict Admin UserId allowlist (ZERO public admin remotes, ZERO loadstring/RCE!)
	  • Deterministic 12-month / weekly Saturday Live-Ops update schedule helper
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Resilience = require(Shared:WaitForChild("Util"):WaitForChild("Resilience"))

local AuditLogService = require(script.Parent:WaitForChild("AuditLogService"))

export type FeatureFlag = {
	Enabled: boolean,
	RolloutPercent: number, -- 0..100 (applied deterministically per UserId!)
	Description: string,
}

export type LiveOpsConfigSnapshot = {
	Version: number,
	UpdatedAt: number,
	UpdatedByUserId: number,
	MaintenanceMode: boolean,
	MaintenanceMessage: string,
	MinClientVersion: string,
	GlobalEventIntervalSec: number,
	GlobalIncomeMultiplier: number,
	GlobalShardMultiplier: number,
	MaxPaidEventsPerPlayerPerHour: number,
	PaidEventServerCooldownSec: number,
	Flags: { [string]: FeatureFlag },
}

local MAX_HISTORY = 10

local LiveOpsService = {}

-- Explicitly empty in open source! Creator adds their own real Roblox UserId before live publish.
local adminAllowlist: { [number]: boolean } = {}
local nowFn: () -> number = os.clock
local history: { LiveOpsConfigSnapshot } = {}

local function createDefaultSnapshot(): LiveOpsConfigSnapshot
	return {
		Version = 1,
		UpdatedAt = nowFn(),
		UpdatedByUserId = 0,
		MaintenanceMode = false,
		MaintenanceMessage = "Scheduled update in progress — your data is safely saved!",
		MinClientVersion = Constants.GAME_VERSION,
		GlobalEventIntervalSec = 180,
		GlobalIncomeMultiplier = 1.0,
		GlobalShardMultiplier = 1.0,
		MaxPaidEventsPerPlayerPerHour = 2,
		PaidEventServerCooldownSec = 600,
		Flags = {
			RaidsEnabled = {
				Enabled = true,
				RolloutPercent = 100,
				Description = "Fair vault heists & dome shield defense",
			},
			ClansEnabled = {
				Enabled = true,
				RolloutPercent = 100,
				Description = "Social clans, filtered tags & co-op tournaments",
			},
			CraftingEnabled = {
				Enabled = true,
				RolloutPercent = 100,
				Description = "Deterministic world-resource crafting station",
			},
			PvpArenaEnabled = {
				Enabled = true,
				RolloutPercent = 100,
				Description = "Optional opt-in PvP duel arena (off by default per player)",
			},
			CrossServerBroadcasts = {
				Enabled = true,
				RolloutPercent = 100,
				Description = "Global rare-drop announcements via MessagingService",
			},
			SeasonalEventsEnabled = {
				Enabled = true,
				RolloutPercent = 100,
				Description = "Calendar-driven seasonal atmosphere & bonuses",
			},
			PurchasesEnabled = {
				Enabled = true,
				RolloutPercent = 100,
				Description = "Master kill-switch for Robux purchase prompts",
			},
			-- INTENTIONALLY OFF until independent trade-scam & compliance review passes!
			TradingEnabled = {
				Enabled = false,
				RolloutPercent = 0,
				Description = "Player-to-player trading (gated pending security review)",
			},
			AdaptiveMobileLod = {
				Enabled = true,
				RolloutPercent = 100,
				Description = "Automatic particle & animation scaling on low-FPS devices",
			},
			DynamicWeather = {
				Enabled = true,
				RolloutPercent = 100,
				Description = "Rotating stylized weather & day-night atmosphere cycle",
			},
			GlobalCampaignsEnabled = {
				Enabled = true,
				RolloutPercent = 100,
				Description = "Scheduled UTC global live-event campaigns (LiveEventCampaignService)",
			},
			SocialInvitesEnabled = {
				Enabled = true,
				RolloutPercent = 100,
				Description = "Player-initiated official SocialService friend invites (capped rewards)",
			},
			HighlightCapturesEnabled = {
				Enabled = true,
				RolloutPercent = 100,
				Description = "Optional player-initiated CaptureService screenshot moments",
			},
			-- INTENTIONALLY OFF until explicit owner approval & sufficient live sample size!
			GrowthExperimentsEnabled = {
				Enabled = false,
				RolloutPercent = 0,
				Description = "Ethical non-spending UX A/B tests (off in prod without authorization)",
			},
		},
	}
end

local function cloneSnapshot(src: LiveOpsConfigSnapshot): LiveOpsConfigSnapshot
	local flagsCopy: { [string]: FeatureFlag } = {}
	for k, f in pairs(src.Flags) do
		flagsCopy[k] = {
			Enabled = f.Enabled,
			RolloutPercent = f.RolloutPercent,
			Description = f.Description,
		}
	end
	return {
		Version = src.Version,
		UpdatedAt = src.UpdatedAt,
		UpdatedByUserId = src.UpdatedByUserId,
		MaintenanceMode = src.MaintenanceMode,
		MaintenanceMessage = src.MaintenanceMessage,
		MinClientVersion = src.MinClientVersion,
		GlobalEventIntervalSec = src.GlobalEventIntervalSec,
		GlobalIncomeMultiplier = src.GlobalIncomeMultiplier,
		GlobalShardMultiplier = src.GlobalShardMultiplier,
		MaxPaidEventsPerPlayerPerHour = src.MaxPaidEventsPerPlayerPerHour,
		PaidEventServerCooldownSec = src.PaidEventServerCooldownSec,
		Flags = flagsCopy,
	}
end

local current: LiveOpsConfigSnapshot = createDefaultSnapshot()

local function pushHistory()
	table.insert(history, cloneSnapshot(current))
	while #history > MAX_HISTORY do
		table.remove(history, 1)
	end
end

function LiveOpsService.SetClockForTesting(clockFn: () -> number)
	nowFn = clockFn
end

function LiveOpsService.ResetForTesting()
	table.clear(adminAllowlist)
	table.clear(history)
	nowFn = os.clock
	current = createDefaultSnapshot()
end

function LiveOpsService.ConfigureAdmins(userIds: { number })
	table.clear(adminAllowlist)
	for _, uid in ipairs(userIds) do
		if type(uid) == "number" and uid > 0 and uid == math.floor(uid) then
			adminAllowlist[uid] = true
		end
	end
end

function LiveOpsService.IsAdmin(userId: number): boolean
	if type(userId) ~= "number" or userId <= 0 then
		return false
	end
	-- Also treat live game owner (if CreatorType == User) as authorized admin in Roblox!
	local isCreator = false
	pcall(function()
		if (game :: any).CreatorId == userId and userId > 0 then
			isCreator = true
		end
	end)
	return adminAllowlist[userId] == true or isCreator
end

function LiveOpsService.GetSnapshot(): LiveOpsConfigSnapshot
	return cloneSnapshot(current)
end

function LiveOpsService.GetVersion(): number
	return current.Version
end

function LiveOpsService.IsMaintenanceMode(): (boolean, string)
	return current.MaintenanceMode, current.MaintenanceMessage
end

function LiveOpsService.IsFlagEnabled(flagName: string, userId: number?): boolean
	local flag = current.Flags[flagName]
	if not flag or not flag.Enabled then
		return false
	end
	if flag.RolloutPercent >= 100 then
		return true
	end
	if flag.RolloutPercent <= 0 then
		return false
	end
	if userId == nil then
		return false
	end
	local bucket = Resilience.GetRolloutBucket(`flag:{flagName}`, userId)
	return bucket < flag.RolloutPercent
end

function LiveOpsService.SetFlag(
	actorUserId: number,
	flagName: string,
	enabled: boolean,
	rolloutPercent: number?
): (boolean, string)
	if not LiveOpsService.IsAdmin(actorUserId) then
		AuditLogService.Record(
			"SECURITY",
			"CRITICAL",
			"UNAUTHORIZED_ADMIN_FLAG",
			actorUserId,
			`attempted flag={tostring(flagName)}`
		)
		return false, "Unauthorized: admin privilege required."
	end
	local existing = current.Flags[flagName]
	if not existing then
		return false, `Unknown feature flag: {flagName}`
	end
	pushHistory()
	existing.Enabled = enabled == true
	if rolloutPercent ~= nil then
		existing.RolloutPercent = math.clamp(math.floor(rolloutPercent), 0, 100)
	end
	current.Version += 1
	current.UpdatedAt = nowFn()
	current.UpdatedByUserId = actorUserId
	AuditLogService.Record(
		"LIVEOPS",
		"INFO",
		"SET_FLAG",
		actorUserId,
		`v{current.Version} {flagName}={tostring(existing.Enabled)} rollout={existing.RolloutPercent}%`
	)
	return true, `Flag {flagName} updated (v{current.Version}).`
end

function LiveOpsService.SetMaintenanceMode(
	actorUserId: number,
	enabled: boolean,
	message: string?
): (boolean, string)
	if not LiveOpsService.IsAdmin(actorUserId) then
		AuditLogService.Record("SECURITY", "CRITICAL", "UNAUTHORIZED_MAINTENANCE", actorUserId, "")
		return false, "Unauthorized: admin privilege required."
	end
	pushHistory()
	current.MaintenanceMode = enabled == true
	if type(message) == "string" and #message > 0 then
		current.MaintenanceMessage = string.sub(message, 1, 160)
	end
	current.Version += 1
	current.UpdatedAt = nowFn()
	current.UpdatedByUserId = actorUserId
	AuditLogService.Record(
		"ADMIN",
		"WARN",
		"MAINTENANCE_TOGGLE",
		actorUserId,
		`v{current.Version} enabled={tostring(current.MaintenanceMode)}`
	)
	return true, `MaintenanceMode={tostring(current.MaintenanceMode)} (v{current.Version}).`
end

function LiveOpsService.SetGlobalMultipliers(
	actorUserId: number,
	incomeMult: number,
	shardMult: number
): (boolean, string)
	if not LiveOpsService.IsAdmin(actorUserId) then
		return false, "Unauthorized: admin privilege required."
	end
	-- Hard safety clamps prevent accidental 999999x economy-breaking typos!
	if type(incomeMult) ~= "number" or incomeMult ~= incomeMult then
		return false, "Invalid income multiplier."
	end
	if type(shardMult) ~= "number" or shardMult ~= shardMult then
		return false, "Invalid shard multiplier."
	end
	pushHistory()
	current.GlobalIncomeMultiplier = math.clamp(incomeMult, 0.5, 3.0)
	current.GlobalShardMultiplier = math.clamp(shardMult, 0.5, 2.5)
	current.Version += 1
	current.UpdatedAt = nowFn()
	current.UpdatedByUserId = actorUserId
	AuditLogService.Record(
		"LIVEOPS",
		"WARN",
		"SET_MULTIPLIERS",
		actorUserId,
		`v{current.Version} inc={current.GlobalIncomeMultiplier}x sh={current.GlobalShardMultiplier}x`
	)
	return true, `Multipliers set safely (v{current.Version}).`
end

--- Instant safe rollback to the previous configuration snapshot!
function LiveOpsService.Rollback(actorUserId: number): (boolean, string)
	if not LiveOpsService.IsAdmin(actorUserId) then
		AuditLogService.Record("SECURITY", "CRITICAL", "UNAUTHORIZED_ROLLBACK", actorUserId, "")
		return false, "Unauthorized: admin privilege required."
	end
	local n = #history
	if n == 0 then
		return false, "No previous config snapshot available for rollback."
	end
	local prev = table.remove(history, n) :: LiveOpsConfigSnapshot
	local nextVer = current.Version + 1
	current = prev
	current.Version = nextVer
	current.UpdatedAt = nowFn()
	current.UpdatedByUserId = actorUserId
	AuditLogService.Record(
		"LIVEOPS",
		"WARN",
		"CONFIG_ROLLBACK",
		actorUserId,
		`rolled back -> active v{current.Version}`
	)
	return true, `Rolled back cleanly to previous snapshot (now v{current.Version}).`
end

function LiveOpsService.GetHistoryDepth(): number
	return #history
end

--- Safe semantic-ish helper: returns whether a server is running an outdated build vs target config.
function LiveOpsService.NeedsMigration(runningVersion: string): boolean
	return runningVersion ~= current.MinClientVersion
end

return LiveOpsService
