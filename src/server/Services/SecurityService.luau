--!strict
--[[
	SecurityService.luau
	STEAL & SURVIVE 2027 — Server-authoritative Anti-Cheat, Rate Limiter,
	Speed/Teleport Sanity Checker & Item Duplication Ledger.

	Zero trust on client inputs: every RemoteEvent flows through CheckRateLimit(),
	Sanitizer validation, and distance verification before mutating state.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))

export type BucketRule = {
	MaxTokens: number,
	RefillPerSecond: number,
}

type TokenBucket = {
	Tokens: number,
	LastRefill: number,
}

type MovementTrack = {
	LastX: number,
	LastY: number,
	LastZ: number,
	LastTime: number,
	TeleportGraceUntil: number,
}

local DEFAULT_RULES: { [string]: BucketRule } = {
	RequestState = { MaxTokens = 4, RefillPerSecond = 1.0 },
	CollectVault = { MaxTokens = 6, RefillPerSecond = 2.0 },
	PurchaseUpgrade = { MaxTokens = 8, RefillPerSecond = 2.5 },
	ActivateShield = { MaxTokens = 4, RefillPerSecond = 0.5 },
	ToggleCreatureLock = { MaxTokens = 10, RefillPerSecond = 4.0 },
	DeployCreature = { MaxTokens = 10, RefillPerSecond = 4.0 },
	UnequipCreature = { MaxTokens = 10, RefillPerSecond = 4.0 },
	FuseCreatures = { MaxTokens = 5, RefillPerSecond = 1.0 },
	ApplyTheme = { MaxTokens = 6, RefillPerSecond = 1.5 },
	ToggleDecoration = { MaxTokens = 8, RefillPerSecond = 2.0 },
	ApplyCreatureSkin = { MaxTokens = 8, RefillPerSecond = 2.0 },
	TriggerPrestige = { MaxTokens = 2, RefillPerSecond = 0.2 },
	TeleportHome = { MaxTokens = 4, RefillPerSecond = 0.5 },
	RequestDash = { MaxTokens = 3, RefillPerSecond = 0.5 },
	RequestPurchasePass = { MaxTokens = 4, RefillPerSecond = 0.6 },
	RequestPurchaseProduct = { MaxTokens = 4, RefillPerSecond = 0.6 },
	UpdateSettings = { MaxTokens = 10, RefillPerSecond = 3.0 },
	SubmitFeedback = { MaxTokens = 2, RefillPerSecond = 0.05 },
	AttackBoss = { MaxTokens = 6, RefillPerSecond = 2.5 },
	TriggerEmote = { MaxTokens = 5, RefillPerSecond = 1.0 },
	InterceptRaider = { MaxTokens = 8, RefillPerSecond = 3.0 },
}

local SecurityService = {}

-- Per-user rate limit buckets: [userId][actionName] = TokenBucket
local buckets: { [number]: { [string]: TokenBucket } } = {}
-- Exploit strike counter per userId
local strikes: { [number]: number } = {}
-- Recent security audit events (in-memory ring buffer)
local auditLog: { { Time: number, UserId: number, Reason: string, Severity: number } } = {}
-- Global creature UID ledger: [uid] = ownerUserId (prevents item duplication!)
local uidLedger: { [string]: number } = {}
-- Movement tracker per userId
local movementTracks: { [number]: MovementTrack } = {}
-- Clock source overrideable for deterministic tests
local nowFn: () -> number = os.clock

function SecurityService.SetClockForTesting(fn: () -> number)
	nowFn = fn
end

function SecurityService.ResetForTesting()
	table.clear(buckets)
	table.clear(strikes)
	table.clear(auditLog)
	table.clear(uidLedger)
	table.clear(movementTracks)
	nowFn = os.clock
end

function SecurityService.CheckRateLimit(userId: number, action: string, customRule: BucketRule?): boolean
	local rule = customRule or DEFAULT_RULES[action] or { MaxTokens = 6, RefillPerSecond = 2 }
	local now = nowFn()

	local userBuckets = buckets[userId]
	if not userBuckets then
		userBuckets = {}
		buckets[userId] = userBuckets
	end

	local bucket = userBuckets[action]
	if not bucket then
		bucket = {
			Tokens = rule.MaxTokens - 1,
			LastRefill = now,
		}
		userBuckets[action] = bucket
		return true
	end

	local elapsed = math.max(0, now - bucket.LastRefill)
	bucket.Tokens = math.min(rule.MaxTokens, bucket.Tokens + elapsed * rule.RefillPerSecond)
	bucket.LastRefill = now

	if bucket.Tokens >= 1 then
		bucket.Tokens -= 1
		return true
	end

	return false
end

function SecurityService.RecordStrike(
	player: Player?,
	userId: number,
	reason: string,
	severity: number?
): number
	local weight = severity or 1
	local nextCount = (strikes[userId] or 0) + weight
	strikes[userId] = nextCount

	table.insert(auditLog, {
		Time = nowFn(),
		UserId = userId,
		Reason = reason,
		Severity = weight,
	})
	if #auditLog > 250 then
		table.remove(auditLog, 1)
	end

	warn(`[Security] UserId={userId} strike +{weight} (total={nextCount}): {reason}`)

	if player and nextCount >= Constants.MAX_EXPLOIT_STRIKES_BEFORE_KICK then
		player:Kick("Disconnected due to suspicious client activity. Please rejoin normally.")
	end

	return nextCount
end

function SecurityService.GetStrikes(userId: number): number
	return strikes[userId] or 0
end

function SecurityService.GetAuditLog(): { { Time: number, UserId: number, Reason: string, Severity: number } }
	return auditLog
end

-- Anti-Duplication Creature UID Ledger
function SecurityService.RegisterCreatureUid(uid: string, ownerUserId: number): (boolean, string?)
	if type(uid) ~= "string" or #uid < 4 then
		return false, "Invalid creature UID"
	end
	local existingOwner = uidLedger[uid]
	if existingOwner ~= nil then
		return false, `Duplicate UID detected ({uid}) already owned by {existingOwner}`
	end
	uidLedger[uid] = ownerUserId
	return true, nil
end

function SecurityService.UnregisterCreatureUid(uid: string, expectedOwnerUserId: number?): boolean
	local existingOwner = uidLedger[uid]
	if existingOwner == nil then
		return false
	end
	if expectedOwnerUserId ~= nil and existingOwner ~= expectedOwnerUserId then
		return false
	end
	uidLedger[uid] = nil
	return true
end

function SecurityService.IsUidRegistered(uid: string): boolean
	return uidLedger[uid] ~= nil
end

function SecurityService.GetUidOwner(uid: string): number?
	return uidLedger[uid]
end

function SecurityService.AuditAndDeduplicatePlayerCreatures(
	userId: number,
	creatures: { { Uid: string } }
): { string }
	local removedUids: { string } = {}
	local kept: { any } = {}
	local seenLocal: { [string]: boolean } = {}

	for _, c in ipairs(creatures) do
		local uid = c.Uid
		if type(uid) ~= "string" or #uid < 4 or seenLocal[uid] then
			table.insert(removedUids, tostring(uid))
		else
			local ledgerOwner = uidLedger[uid]
			if ledgerOwner ~= nil and ledgerOwner ~= userId then
				table.insert(removedUids, uid)
			else
				seenLocal[uid] = true
				uidLedger[uid] = userId
				table.insert(kept, c)
			end
		end
	end

	if #removedUids > 0 then
		table.clear(creatures)
		for i, item in ipairs(kept) do
			creatures[i] = item
		end
		SecurityService.RecordStrike(nil, userId, `Removed {#removedUids} duplicate creature UID(s)`, 3)
	end

	return removedUids
end

function SecurityService.ReleasePlayerUids(userId: number)
	local toDelete: { string } = {}
	for uid, owner in pairs(uidLedger) do
		if owner == userId then
			table.insert(toDelete, uid)
		end
	end
	for _, uid in ipairs(toDelete) do
		uidLedger[uid] = nil
	end
end

-- Server-side distance check with network latency allowance
function SecurityService.IsWithinDistance(
	playerPos: Vector3,
	targetPos: Vector3,
	maxDistance: number?
): boolean
	local limit = (maxDistance or Constants.MAX_INTERACT_DISTANCE) + Constants.INTERACT_TOLERANCE
	local dist = (playerPos - targetPos).Magnitude
	return MathUtil.IsFiniteNumber(dist) and dist <= limit
end

function SecurityService.GetCharacterPosition(player: Player): Vector3?
	local char = player.Character
	if not char then
		return nil
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then
		return hrp.Position
	end
	return nil
end

function SecurityService.GrantTeleportGrace(userId: number, durationSeconds: number?)
	local now = nowFn()
	local grace = durationSeconds or Constants.TELEPORT_GRACE_SECONDS
	local track = movementTracks[userId]
	if not track then
		movementTracks[userId] = {
			LastX = 0,
			LastY = 0,
			LastZ = 0,
			LastTime = now,
			TeleportGraceUntil = now + grace,
		}
	else
		track.TeleportGraceUntil = math.max(track.TeleportGraceUntil, now + grace)
	end
end

function SecurityService.CheckMovementStep(
	userId: number,
	x: number,
	y: number,
	z: number,
	expectedMaxWalkSpeed: number
): (boolean, number)
	local now = nowFn()
	local track = movementTracks[userId]
	if not track then
		movementTracks[userId] = {
			LastX = x,
			LastY = y,
			LastZ = z,
			LastTime = now,
			TeleportGraceUntil = now + Constants.TELEPORT_GRACE_SECONDS,
		}
		return true, 0
	end

	local dt = now - track.LastTime
	if dt <= 0.05 then
		return true, 0
	end

	local horizDist = MathUtil.DistanceXZ(track.LastX, track.LastZ, x, z)
	local speed = horizDist / dt
	track.LastX = x
	track.LastY = y
	track.LastZ = z
	track.LastTime = now

	if now <= track.TeleportGraceUntil then
		return true, speed
	end

	local allowed = math.max(24, expectedMaxWalkSpeed) * Constants.MAX_ALLOWED_SPEED_FACTOR + 12
	if speed > allowed then
		return false, speed
	end
	return true, speed
end

function SecurityService.CleanupPlayer(userId: number)
	buckets[userId] = nil
	strikes[userId] = nil
	movementTracks[userId] = nil
	SecurityService.ReleasePlayerUids(userId)
end

function SecurityService.StartSpeedMonitor(getExpectedSpeed: (Player) -> number)
	task.spawn(function()
		while true do
			task.wait(1.0)
			for _, player in ipairs(Players:GetPlayers()) do
				local pos = SecurityService.GetCharacterPosition(player)
				if pos then
					local expected = getExpectedSpeed(player)
					local ok, measured =
						SecurityService.CheckMovementStep(player.UserId, pos.X, pos.Y, pos.Z, expected)
					if not ok then
						SecurityService.RecordStrike(
							player,
							player.UserId,
							string.format(
								"Horizontal speed anomaly: %.1f vs allowed %.1f",
								measured,
								expected
							),
							1
						)
					end
				end
			end
		end
	end)
end

return SecurityService
