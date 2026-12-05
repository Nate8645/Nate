--!strict
--[[
	RaidService.luau
	STEAL & SURVIVE 2027 — Fair, Exciting Multiplayer Base Heist & Defense Engine.

	DESIGNED TO SOLVE THE #1 PLAYER PAIN POINT OF 2025/2026 STEAL GAMES:
	• Excitement of infiltrating bases, breaching laser gates & sprinting loot home!
	• ZERO permanent griefing or wiping of long-term player progress:
	    1. 120s Newcomer Shield protects new joins from spawn-camping.
	    2. Manual Dome Shield blocks all raids completely.
	    3. Vault-Locked & Evolved creatures can NEVER be stolen or targeted.
	    4. Vault Heist takes max 22% of UNCOLLECTED vault energy (banked Energy is 100% safe!).
	    5. Creature Heist grabs a glowing HOLO-ECHO copy (bounty payout), leaving the owner's
	       hard-earned original intact!
	    6. Base Owner gets an instant Raid Alert + "RETURN HOME" button; tagging the thief
	       before escape snaps the loot back + awards a +50% Defender Bounty!
	    7. After any completed heist, victim gains 90s Post-Raid Immunity Shield AND the
	       attacker has a 120s per-target cooldown (prevents bullying/harassment!).
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Types = require(Shared:WaitForChild("Types"))
local Creatures = require(Shared:WaitForChild("Config"):WaitForChild("Creatures"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))
local EconomyCalc = require(Shared:WaitForChild("Util"):WaitForChild("EconomyCalc"))
local CreatureModelBuilder = require(Shared:WaitForChild("Procedural"):WaitForChild("CreatureModelBuilder"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local SecurityService = require(script.Parent:WaitForChild("SecurityService"))
local BaseService = require(script.Parent:WaitForChild("BaseService"))
local AnalyticsWrapper = require(script.Parent:WaitForChild("AnalyticsServiceWrapper"))
local EconomyLedgerService = require(script.Parent:WaitForChild("EconomyLedgerService"))

export type RaidCallbacks = {
	OnStateChanged: ((userId: number) -> ())?,
	OnToast: ((userId: number, title: string, body: string, kind: string?) -> ())?,
	OnSound: ((userId: number, soundKey: string) -> ())?,
	OnRaidAlert: ((victimUserId: number, raiderName: string, message: string, active: boolean) -> ())?,
	OnWalkSpeedRefresh: ((player: Player) -> ())?,
	IsCarryingWild: ((userId: number) -> boolean)?,
}

local RaidService = {}

local activeCarries: { [number]: Types.ActiveRaidCarry } = {}
local carryVisuals: { [number]: Model } = {}
-- Atomic concurrent-raid locks (v2.2.0-rc1): prevents two raiders stealing the same vault or creature pedestal at once!
local vaultLocks: { [number]: number } = {} -- [victimUserId] = thiefUserId
local echoLocks: { [string]: number } = {} -- [creatureUid] = thiefUserId
local carryEchoUids: { [number]: string } = {} -- [thiefUserId] = creatureUid
local carryTxIds: { [number]: string } = {} -- [thiefUserId] = txId
-- [attackerUserId][victimUserId] = cooldownEndTime
local targetCooldowns: { [number]: { [number]: number } } = {}
local callbacks: RaidCallbacks = {}
local nowFn: () -> number = os.clock

local function releaseLocksForThief(thiefUserId: number, carry: Types.ActiveRaidCarry?)
	if carry and carry.LootType == "VaultCore" and vaultLocks[carry.VictimUserId] == thiefUserId then
		vaultLocks[carry.VictimUserId] = nil
	end
	local uid = carryEchoUids[thiefUserId]
	if uid and echoLocks[uid] == thiefUserId then
		echoLocks[uid] = nil
	end
	carryEchoUids[thiefUserId] = nil
	local txId = carryTxIds[thiefUserId]
	if txId then
		EconomyLedgerService.EndPending(txId, false)
		carryTxIds[thiefUserId] = nil
	end
end

function RaidService.Init(cbs: RaidCallbacks?)
	callbacks = cbs or {}
end

function RaidService.SetClockForTesting(fn: () -> number)
	nowFn = fn
end

function RaidService.ResetForTesting()
	for _, m in pairs(carryVisuals) do
		m:Destroy()
	end
	table.clear(carryVisuals)
	table.clear(activeCarries)
	table.clear(vaultLocks)
	table.clear(echoLocks)
	table.clear(carryEchoUids)
	table.clear(carryTxIds)
	table.clear(targetCooldowns)
	nowFn = os.clock
end

function RaidService.IsVaultLockedByActiveRaid(victimUserId: number): boolean
	return vaultLocks[victimUserId] ~= nil
end

function RaidService.IsCreatureEchoLocked(creatureUid: string): boolean
	return echoLocks[creatureUid] ~= nil
end

function RaidService.IsCarryingLoot(userId: number): boolean
	return activeCarries[userId] ~= nil
end

function RaidService.GetCarry(userId: number): Types.ActiveRaidCarry?
	return activeCarries[userId]
end

function RaidService.GetCarryLabel(userId: number): string?
	local carry = activeCarries[userId]
	if not carry then
		return nil
	end
	local rem = math.max(0, math.ceil(carry.ExpiresAt - nowFn()))
	if carry.LootType == "VaultCore" then
		return `HEIST: {MathUtil.FormatCompact(carry.EnergyAmount)} Vault Core — Escape to Base! ({rem}s)`
	else
		local def = if carry.SpeciesId then Creatures.Get(carry.SpeciesId) else nil
		local name = if def then def.Name else "Holo-Echo"
		return `HEIST: {name} Holo-Echo (+{MathUtil.FormatCompact(carry.EnergyAmount)}) — Escape! ({rem}s)`
	end
end

local function clearCarryVisual(thiefUserId: number)
	local m = carryVisuals[thiefUserId]
	if m then
		m:Destroy()
		carryVisuals[thiefUserId] = nil
	end
end

local function checkCommonRaidEligibility(raider: Player, victimUserId: number): (boolean, string?)
	if raider.UserId == victimUserId then
		return false, "You cannot raid your own base."
	end
	if activeCarries[raider.UserId] then
		return false, "You are already carrying heist loot! Escape to your base."
	end
	if callbacks.IsCarryingWild and callbacks.IsCarryingWild(raider.UserId) then
		return false, "Deposit your carried wild creature first."
	end
	if not BaseService.GetBase(raider.UserId) then
		return false, "Your base is still initializing."
	end
	if not BaseService.GetBase(victimUserId) then
		return false, "Target base is not active."
	end
	if BaseService.IsShieldActive(victimUserId) then
		local rem = math.ceil(
			math.max(
				BaseService.GetShieldRemaining(victimUserId),
				BaseService.GetImmunityRemaining(victimUserId)
			)
		)
		return false, `Base protected by Energy Shield ({rem}s remaining)!`
	end

	local now = nowFn()
	local attackerMap = targetCooldowns[raider.UserId]
	if attackerMap and attackerMap[victimUserId] and now < attackerMap[victimUserId] then
		local rem = math.ceil(attackerMap[victimUserId] - now)
		return false, `Anti-harassment cooldown: wait {rem}s before raiding this player again.`
	end

	return true, nil
end

function RaidService.TryBreachGate(raider: Player, victimUserId: number): (boolean, string)
	local ok, err = checkCommonRaidEligibility(raider, victimUserId)
	if not ok then
		return false, err or "Cannot raid right now."
	end

	local victimBase = BaseService.GetBase(victimUserId)
	if not victimBase then
		return false, "Target base unavailable."
	end

	-- Distance verification against gate position (also rejects missing HRP on spawned characters)
	local raiderPos = SecurityService.GetCharacterPosition(raider)
	if raider.Character ~= nil and not raiderPos then
		SecurityService.RecordStrike(raider, raider.UserId, "Gate breach missing HumanoidRootPart", 2)
		return false, "Wait for your character to finish spawning."
	end
	local gatePos = (victimBase.Anchor.CFrame * CFrame.new(0, 4, -Constants.PLOT_SIZE_Z * 0.5 + 1.2)).Position
	if raiderPos and not SecurityService.IsWithinDistance(raiderPos, gatePos, 15) then
		SecurityService.RecordStrike(raider, raider.UserId, "Gate breach out of range", 2)
		return false, "Move closer to the security gate."
	end

	BaseService.OpenGateTemporarily(victimUserId, 20)

	if callbacks.OnRaidAlert then
		callbacks.OnRaidAlert(
			victimUserId,
			raider.DisplayName or raider.Name,
			`🚨 {raider.DisplayName or raider.Name} breached your Laser Gate! Press B to defend!`,
			true
		)
	end
	if callbacks.OnSound then
		callbacks.OnSound(victimUserId, "raid_alarm")
	end
	if callbacks.OnToast then
		callbacks.OnToast(
			raider.UserId,
			"Gate Breached!",
			"Grab the Energy Vault Core or an unlocked Holo-Echo!",
			"warning"
		)
	end

	return true, "Security gate breached for 20s!"
end

local function spawnCarryVisual(raider: Player, speciesId: string?, variant: Types.VariantId?)
	clearCarryVisual(raider.UserId)
	local char = raider.Character
	if not char or not char.PrimaryPart then
		return
	end
	local hrp = char.PrimaryPart
	if speciesId then
		local m = CreatureModelBuilder.Build(speciesId, hrp.CFrame * CFrame.new(0, 4.4, 2.2), {
			Stage = 1,
			Variant = variant or "Normal",
			ScaleMultiplier = 0.65,
			ShowBillboard = false,
			IsEcho = true,
		})
		m.Name = `HeistEcho_{raider.UserId}`
		m:SetAttribute("FollowUserId", raider.UserId)
		m:SetAttribute("FollowKind", "HeistEcho")
		m:SetAttribute("FollowOffsetY", 4.3)
		m:SetAttribute("FollowOffsetZ", 2.2)
		m:SetAttribute("AnimState", "following")
		m:SetAttribute("TargetPos", hrp.Position)
		m:SetAttribute("ServerNetSeq", 1)
		CollectionService:AddTag(m, Constants.TAG_CARRIED_CREATURE)
		m.Parent = workspace
		carryVisuals[raider.UserId] = m
	else
		local m = Instance.new("Model")
		m.Name = `HeistCore_{raider.UserId}`
		local orb = Instance.new("Part")
		orb.Name = "CoreOrb"
		orb.Shape = Enum.PartType.Ball
		orb.Size = Vector3.new(2.2, 2.2, 2.2)
		orb.Color = Color3.fromRGB(255, 86, 162)
		orb.Material = if Constants.DEFAULT_PULSING_NEON_ENABLED
			then Enum.Material.Neon
			else Enum.Material.SmoothPlastic
		orb.Anchored = true
		orb.CanCollide = false
		orb.CanQuery = false
		orb.CanTouch = false
		orb.CastShadow = false
		orb.Massless = true
		orb.CFrame = hrp.CFrame * CFrame.new(0, 4.2, 2.0)
		orb.Parent = m
		m.PrimaryPart = orb
		m:SetAttribute("FollowUserId", raider.UserId)
		m:SetAttribute("FollowKind", "HeistCore")
		m:SetAttribute("FollowOffsetY", 4.2)
		m:SetAttribute("FollowOffsetZ", 2.0)
		m:SetAttribute("AnimStyle", "orbit")
		m:SetAttribute("AnimState", "following")
		m:SetAttribute("TargetPos", hrp.Position)
		m:SetAttribute("ServerNetSeq", 1)
		CollectionService:AddTag(m, Constants.TAG_CARRIED_CREATURE)
		m.Parent = workspace
		carryVisuals[raider.UserId] = m
	end
end

function RaidService.TryStealVaultCore(raider: Player, victimUserId: number): (boolean, string)
	local ok, err = checkCommonRaidEligibility(raider, victimUserId)
	if not ok then
		return false, err or "Cannot heist right now."
	end
	if not BaseService.IsGateBreached(victimUserId) then
		return false, "Breach the Laser Security Gate first!"
	end

	local victimData = DataService.GetData(victimUserId)
	if not victimData then
		return false, "Target player left."
	end

	-- Distance verification against target vault (also blocks deleted-HRP exploits on spawned rigs)
	local victimBase = BaseService.GetBase(victimUserId)
	if victimBase then
		local raiderPos = SecurityService.GetCharacterPosition(raider)
		if raider.Character ~= nil and not raiderPos then
			SecurityService.RecordStrike(raider, raider.UserId, "Vault heist missing HumanoidRootPart", 2)
			return false, "Wait for your character to finish spawning."
		end
		local baseCenter = victimBase.Anchor.CFrame.Position + Vector3.new(0, 6, 0)
		if raiderPos and not SecurityService.IsWithinDistance(raiderPos, baseCenter, 46) then
			SecurityService.RecordStrike(raider, raider.UserId, "Vault heist out of range", 2)
			return false, "Move closer to the Energy Vault."
		end
	end

	-- Atomic vault lock: blocks simultaneous double-raids against the exact same vault!
	if vaultLocks[victimUserId] ~= nil then
		return false, "Another raider is already draining this vault!"
	end

	local stealAmt = EconomyCalc.ComputeFairRaidVaultLoot(victimData.VaultEnergy)
	if stealAmt <= 0 then
		return false, "Target Energy Vault doesn't have enough uncollected energy (min 20)."
	end

	local txId = EconomyLedgerService.GenerateTxId("raid_vault", raider.UserId)
	if not EconomyLedgerService.BeginPending(txId, raider.UserId, "VaultCore") then
		return false, "Transaction busy — try again."
	end
	vaultLocks[victimUserId] = raider.UserId
	carryTxIds[raider.UserId] = txId

	-- Temporarily hold loot in transit (returned automatically if thief is tagged, dies, or disconnects!)
	victimData.VaultEnergy = math.max(0, victimData.VaultEnergy - stealAmt)
	BaseService.UpdateVaultVisual(victimUserId)

	local now = nowFn()
	activeCarries[raider.UserId] = {
		ThiefUserId = raider.UserId,
		VictimUserId = victimUserId,
		LootType = "VaultCore",
		EnergyAmount = stealAmt,
		SpeciesId = nil,
		Variant = nil,
		StartedAt = now,
		ExpiresAt = now + Constants.RAID_CARRY_TIMEOUT_SECONDS,
	}

	spawnCarryVisual(raider, nil, nil)

	if callbacks.OnWalkSpeedRefresh then
		callbacks.OnWalkSpeedRefresh(raider)
	end
	if callbacks.OnRaidAlert then
		callbacks.OnRaidAlert(
			victimUserId,
			raider.DisplayName or raider.Name,
			`⚡ {raider.DisplayName or raider.Name} grabbed {MathUtil.FormatCompact(stealAmt)} Vault Energy! Tag them!`,
			true
		)
	end
	if callbacks.OnSound then
		callbacks.OnSound(victimUserId, "raid_alarm")
		callbacks.OnSound(raider.UserId, "creature_pickup")
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(raider.UserId)
		callbacks.OnStateChanged(victimUserId)
	end

	return true, `Stole {MathUtil.FormatCompact(stealAmt)} Vault Core! Run to your Home Drop-Pad!`
end

function RaidService.TryStealCreatureEcho(
	raider: Player,
	victimUserId: number,
	creatureUid: string
): (boolean, string)
	local ok, err = checkCommonRaidEligibility(raider, victimUserId)
	if not ok then
		return false, err or "Cannot heist right now."
	end
	if not BaseService.IsGateBreached(victimUserId) then
		return false, "Breach the Laser Security Gate first!"
	end

	local victimData = DataService.GetData(victimUserId)
	if not victimData then
		return false, "Target player left."
	end

	-- Distance verification against target base perimeter (blocks remote pedestal echoing!)
	local victimBase = BaseService.GetBase(victimUserId)
	if victimBase then
		local raiderPos = SecurityService.GetCharacterPosition(raider)
		if raider.Character ~= nil and not raiderPos then
			SecurityService.RecordStrike(raider, raider.UserId, "Echo heist missing HumanoidRootPart", 2)
			return false, "Wait for your character to finish spawning."
		end
		local baseCenter = victimBase.Anchor.CFrame.Position + Vector3.new(0, 12, 0)
		if raiderPos and not SecurityService.IsWithinDistance(raiderPos, baseCenter, 46) then
			SecurityService.RecordStrike(raider, raider.UserId, "Echo heist out of range", 2)
			return false, "Move inside the base to copy that Holo-Echo."
		end
	end

	local target: Types.CreatureInstance? = nil
	for _, c in ipairs(victimData.Creatures) do
		if c.Uid == creatureUid and c.SlotIndex ~= nil then
			target = c
			break
		end
	end
	if not target then
		return false, "Creature is not on that pedestal."
	end
	if target.Locked then
		return false, "That creature is Vault-Locked and immune to Echo-Raids!"
	end

	-- Atomic pedestal lock: prevents two raiders grabbing duplicate simultaneous echoes of the same pedestal!
	if echoLocks[creatureUid] ~= nil then
		return false, "Another raider is already copying that creature's Holo-Echo!"
	end
	local txId = EconomyLedgerService.GenerateTxId("raid_echo", raider.UserId)
	if not EconomyLedgerService.BeginPending(txId, raider.UserId, "CreatureEcho") then
		return false, "Transaction busy — try again."
	end
	echoLocks[creatureUid] = raider.UserId
	carryEchoUids[raider.UserId] = creatureUid
	carryTxIds[raider.UserId] = txId

	-- Compute fair Holo-Echo energy bounty WITHOUT erasing the owner's original creature!
	local bounty = EconomyCalc.ComputeEchoHeistBounty(target)
	local now = nowFn()
	activeCarries[raider.UserId] = {
		ThiefUserId = raider.UserId,
		VictimUserId = victimUserId,
		LootType = "CreatureEcho",
		EnergyAmount = bounty,
		SpeciesId = target.SpeciesId,
		Variant = target.Variant,
		StartedAt = now,
		ExpiresAt = now + Constants.RAID_CARRY_TIMEOUT_SECONDS,
	}

	spawnCarryVisual(raider, target.SpeciesId, target.Variant)

	if callbacks.OnWalkSpeedRefresh then
		callbacks.OnWalkSpeedRefresh(raider)
	end
	local def = Creatures.Get(target.SpeciesId)
	local cName = if def then def.Name else target.SpeciesId
	if callbacks.OnRaidAlert then
		callbacks.OnRaidAlert(
			victimUserId,
			raider.DisplayName or raider.Name,
			`👾 {raider.DisplayName or raider.Name} copied a Holo-Echo of your {cName}! Intercept for bonus bounty!`,
			true
		)
	end
	if callbacks.OnSound then
		callbacks.OnSound(victimUserId, "raid_alarm")
		callbacks.OnSound(raider.UserId, "creature_pickup")
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(raider.UserId)
	end

	return true, `Copied {cName} Holo-Echo (+{MathUtil.FormatCompact(bounty)} Energy)! Sprint home!`
end

local function returnLootToVictim(carry: Types.ActiveRaidCarry, reason: string)
	if carry.LootType == "VaultCore" then
		local victimData = DataService.GetData(carry.VictimUserId)
		if victimData then
			local cap = EconomyCalc.ComputeVaultCapacity(victimData)
			local room = math.max(0, cap - victimData.VaultEnergy)
			local toVault = math.min(carry.EnergyAmount, room)
			local overflow = carry.EnergyAmount - toVault
			victimData.VaultEnergy += toVault
			if overflow > 0 then
				-- Never discard recovered energy if the vault refilled during the chase!
				victimData.Energy = MathUtil.SafeAdd(victimData.Energy, overflow)
			end
			BaseService.UpdateVaultVisual(carry.VictimUserId)
		end
	end
	if callbacks.OnRaidAlert then
		callbacks.OnRaidAlert(carry.VictimUserId, "", reason, false)
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(carry.VictimUserId)
	end
end

function RaidService.TryIntercept(defender: Player, thiefUserId: number): (boolean, string)
	local carry = activeCarries[thiefUserId]
	if not carry then
		return false, "That player isn't carrying raid loot."
	end
	if carry.VictimUserId ~= defender.UserId then
		return false, "Only the targeted base owner can intercept their loot."
	end

	local thiefPlayer = Players:GetPlayerByUserId(thiefUserId)
	if thiefPlayer then
		local dPos = SecurityService.GetCharacterPosition(defender)
		local tPos = SecurityService.GetCharacterPosition(thiefPlayer)
		if defender.Character ~= nil and not dPos then
			return false, "Wait for your character to respawn before intercepting!"
		end
		if
			dPos
			and tPos
			and not SecurityService.IsWithinDistance(dPos, tPos, Constants.RAID_INTERCEPT_RADIUS)
		then
			return false, "Get closer to tag the raider!"
		end
	end

	activeCarries[thiefUserId] = nil
	releaseLocksForThief(thiefUserId, carry)
	clearCarryVisual(thiefUserId)
	returnLootToVictim(carry, "Loot recovered!")

	local defenderData = DataService.GetData(defender.UserId)
	local bonus = math.max(25, math.floor(carry.EnergyAmount * Constants.RAID_DEFENDER_BOUNTY_MULT))
	if defenderData then
		defenderData.Energy = MathUtil.SafeAdd(defenderData.Energy, bonus)
		defenderData.Stats.TotalEnergyEarned = MathUtil.SafeAdd(defenderData.Stats.TotalEnergyEarned, bonus)
		defenderData.Stats.TotalRaidsDefended += 1
		defenderData.Shards = MathUtil.SafeAdd(defenderData.Shards, 3)
		defenderData.Trophies.defender_hero = true
		AnalyticsWrapper.LogEconomy(
			defender,
			true,
			"Energy",
			bonus,
			defenderData.Energy,
			"Gameplay",
			"RaidDefendBounty"
		)
	end

	-- Apply short anti-harassment cooldown even on failed raid
	local now = nowFn()
	targetCooldowns[thiefUserId] = targetCooldowns[thiefUserId] or {}
	targetCooldowns[thiefUserId][defender.UserId] = now
		+ math.floor(Constants.SAME_TARGET_COOLDOWN_SECONDS * 0.5)

	if thiefPlayer and callbacks.OnWalkSpeedRefresh then
		callbacks.OnWalkSpeedRefresh(thiefPlayer)
	end
	if callbacks.OnToast then
		callbacks.OnToast(
			defender.UserId,
			"RAIDER INTERCEPTED!",
			`Loot recovered + {MathUtil.FormatCompact(bonus)} Energy & +3 Shards!`,
			"success"
		)
		callbacks.OnToast(
			thiefUserId,
			"Intercepted!",
			`You were tagged by {defender.DisplayName or defender.Name}! Loot returned.`,
			"danger"
		)
	end
	if callbacks.OnSound then
		callbacks.OnSound(defender.UserId, "upgrade_success")
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(defender.UserId)
		callbacks.OnStateChanged(thiefUserId)
	end
	return true, `Intercepted! Earned +{MathUtil.FormatCompact(bonus)} Energy bounty!`
end

function RaidService.TryCompleteHeist(raider: Player): (boolean, string)
	local carry = activeCarries[raider.UserId]
	if not carry then
		return false, "Not carrying heist loot."
	end

	local raiderData = DataService.GetData(raider.UserId)
	if not raiderData then
		return false, "Profile missing."
	end

	local completedTxId = carryTxIds[raider.UserId]
		or EconomyLedgerService.GenerateTxId("raid_done", raider.UserId)
	activeCarries[raider.UserId] = nil
	releaseLocksForThief(raider.UserId, carry)
	clearCarryVisual(raider.UserId)

	raiderData.Energy = MathUtil.SafeAdd(raiderData.Energy, carry.EnergyAmount)
	raiderData.Stats.TotalEnergyEarned =
		MathUtil.SafeAdd(raiderData.Stats.TotalEnergyEarned, carry.EnergyAmount)
	raiderData.Stats.TotalRaidsWon += 1
	raiderData.Shards = MathUtil.SafeAdd(raiderData.Shards, 4)
	EconomyLedgerService.Record(
		completedTxId,
		raider.UserId,
		"Energy",
		"CREDIT",
		carry.EnergyAmount,
		raiderData.Energy,
		`RaidComplete_{carry.LootType}`,
		`victim={carry.VictimUserId}`
	)

	-- Grant victim automatic Post-Raid Immunity Shield + attacker per-target cooldown!
	BaseService.GrantImmunity(carry.VictimUserId, Constants.POST_RAID_IMMUNITY_SECONDS)
	local now = nowFn()
	targetCooldowns[raider.UserId] = targetCooldowns[raider.UserId] or {}
	targetCooldowns[raider.UserId][carry.VictimUserId] = now + Constants.SAME_TARGET_COOLDOWN_SECONDS

	AnalyticsWrapper.LogEconomy(
		raider,
		true,
		"Energy",
		carry.EnergyAmount,
		raiderData.Energy,
		"Gameplay",
		`RaidComplete_{carry.LootType}`
	)

	if callbacks.OnWalkSpeedRefresh then
		callbacks.OnWalkSpeedRefresh(raider)
	end
	if callbacks.OnRaidAlert then
		callbacks.OnRaidAlert(carry.VictimUserId, "", "Post-raid immunity shield activated (90s)!", false)
	end
	if callbacks.OnToast then
		callbacks.OnToast(
			raider.UserId,
			"HEIST COMPLETE!",
			`Banked +{MathUtil.FormatCompact(carry.EnergyAmount)} Energy & +4 Shards!`,
			"gold"
		)
		callbacks.OnToast(
			carry.VictimUserId,
			"Shield Activated (90s)",
			`Heist ended — your original creatures are safe & Immunity Shield is ONLINE.`,
			"info"
		)
	end
	if callbacks.OnSound then
		callbacks.OnSound(raider.UserId, "collect_shard")
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(raider.UserId)
		callbacks.OnStateChanged(carry.VictimUserId)
	end

	return true, `Heist secured! +{MathUtil.FormatCompact(carry.EnergyAmount)} Energy & +4 Shards!`
end

function RaidService.StepActiveRaids(players: { Player })
	local now = nowFn()
	local byId: { [number]: Player } = {}
	for _, p in ipairs(players) do
		byId[p.UserId] = p
	end

	local toExpire: { number } = {}
	for thiefId, carry in pairs(activeCarries) do
		local thief = byId[thiefId]
		if not thief or now >= carry.ExpiresAt then
			table.insert(toExpire, thiefId)
		else
			local tPos = SecurityService.GetCharacterPosition(thief)
			if tPos then
				-- Lightweight fallback TargetPos replication only (client smoothly interpolates
				-- around thief.Character.PrimaryPart at full RenderStepped FPS — ZERO 4 Hz PivotTo!).
				local vis = carryVisuals[thiefId]
				if vis and thief.Character and thief.Character.PrimaryPart then
					local prevPos = vis:GetAttribute("TargetPos")
					if typeof(prevPos) ~= "Vector3" or ((tPos - (prevPos :: Vector3)).Magnitude >= 2.0) then
						local prevSeq = vis:GetAttribute("ServerNetSeq")
						vis:SetAttribute("TargetPos", tPos)
						vis:SetAttribute(
							"ServerNetSeq",
							(if type(prevSeq) == "number" then prevSeq else 0) + 1
						)
					end
				end

				-- Check automatic escape deposit on thief's home pad
				local homeBase = BaseService.GetBase(thiefId)
				if homeBase then
					local padPos = (homeBase.Anchor.CFrame * CFrame.new(0, 1.5, -14)).Position
					if (tPos - padPos).Magnitude <= 9.5 then
						RaidService.TryCompleteHeist(thief)
						continue
					end
				end

				-- Check automatic proximity intercept by victim!
				local victim = byId[carry.VictimUserId]
				if victim then
					local vPos = SecurityService.GetCharacterPosition(victim)
					if vPos and (vPos - tPos).Magnitude <= Constants.RAID_INTERCEPT_RADIUS - 2 then
						RaidService.TryIntercept(victim, thiefId)
					end
				end
			end
		end
	end

	for _, thiefId in ipairs(toExpire) do
		local carry = activeCarries[thiefId]
		if carry then
			activeCarries[thiefId] = nil
			releaseLocksForThief(thiefId, carry)
			clearCarryVisual(thiefId)
			returnLootToVictim(carry, "Heist timed out — loot returned safely!")
			local thief = byId[thiefId]
			if thief and callbacks.OnWalkSpeedRefresh then
				callbacks.OnWalkSpeedRefresh(thief)
			end
			if callbacks.OnToast then
				callbacks.OnToast(
					thiefId,
					"Heist Expired",
					"Time ran out — loot returned to owner.",
					"warning"
				)
			end
			if callbacks.OnStateChanged then
				callbacks.OnStateChanged(thiefId)
			end
		end
	end
end

--- Safe rollback when a carrying raider dies or respawns mid-heist (zero stuck loot!).
function RaidService.OnPlayerDied(userId: number): boolean
	local carry = activeCarries[userId]
	if not carry then
		return false
	end
	activeCarries[userId] = nil
	releaseLocksForThief(userId, carry)
	clearCarryVisual(userId)
	returnLootToVictim(carry, "Raider defeated — loot returned safely!")
	local thief = Players:GetPlayerByUserId(userId)
	if thief and callbacks.OnWalkSpeedRefresh then
		callbacks.OnWalkSpeedRefresh(thief)
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(userId)
	end
	return true
end

--- Aborts any active raid targeting a victim who just activated Dome Shield or left the server.
function RaidService.AbortRaidsAgainstVictim(victimUserId: number, reason: string?): number
	local aborted = 0
	local toAbort: { number } = {}
	for thiefId, carry in pairs(activeCarries) do
		if carry.VictimUserId == victimUserId then
			table.insert(toAbort, thiefId)
		end
	end
	for _, thiefId in ipairs(toAbort) do
		local carry = activeCarries[thiefId]
		if carry then
			activeCarries[thiefId] = nil
			releaseLocksForThief(thiefId, carry)
			clearCarryVisual(thiefId)
			returnLootToVictim(carry, reason or "Shield activated — heist aborted!")
			aborted += 1
			local thief = Players:GetPlayerByUserId(thiefId)
			if thief and callbacks.OnWalkSpeedRefresh then
				callbacks.OnWalkSpeedRefresh(thief)
			end
			if callbacks.OnToast then
				callbacks.OnToast(
					thiefId,
					"Heist Aborted",
					reason or "Target base is no longer raidable.",
					"warning"
				)
			end
			if callbacks.OnStateChanged then
				callbacks.OnStateChanged(thiefId)
			end
		end
	end
	vaultLocks[victimUserId] = nil
	return aborted
end

function RaidService.CleanupPlayer(userId: number)
	-- If a thief disconnects mid-heist, return vault energy & release atomic locks cleanly!
	local carry = activeCarries[userId]
	if carry then
		activeCarries[userId] = nil
		releaseLocksForThief(userId, carry)
		clearCarryVisual(userId)
		returnLootToVictim(carry, "Raider disconnected — loot returned!")
	end
	-- Also clean up any raid that targeted the disconnecting victim so no stale vault lock lingers
	RaidService.AbortRaidsAgainstVictim(userId, "Target player left server — heist ended.")
	targetCooldowns[userId] = nil
end

return RaidService
