--!strict
--[[
	EconomyCalc.luau
	STEAL & SURVIVE 2027 — Pure, deterministic economy & gameplay calculations.
	Zero Roblox engine side effects — shared cleanly between Server authority,
	Client UI previews, and automated headless Luau tests.
]]

local Constants = require(script.Parent.Parent.Constants)
local Types = require(script.Parent.Parent.Types)
local Rarities = require(script.Parent.Parent.Config.Rarities)
local Creatures = require(script.Parent.Parent.Config.Creatures)
local Upgrades = require(script.Parent.Parent.Config.Upgrades)

local EconomyCalc = {}

local STAGE_MULTIPLIERS = {
	[1] = 1.0,
	[2] = 2.6, -- Fusing 3x Mk.I (3.0 total -> 1 slot at 2.6x frees 2 valuable pedestals!)
	[3] = 7.2, -- Fusing 3x Mk.II -> powerhouse pedestal efficiency
}

function EconomyCalc.GetStageMultiplier(stage: number): number
	local clamped = math.clamp(math.floor(stage), 1, Constants.MAX_EVOLUTION_STAGE)
	return STAGE_MULTIPLIERS[clamped] or 1.0
end

function EconomyCalc.GetVariantMultiplier(variant: string): number
	return Rarities.VariantMultipliers[variant] or 1.0
end

function EconomyCalc.GetCreatureSingleIncome(creature: Types.CreatureInstance): number
	local def = Creatures.Get(creature.SpeciesId)
	if not def then
		return 0
	end
	local stageMult = EconomyCalc.GetStageMultiplier(creature.Stage)
	local variantMult = EconomyCalc.GetVariantMultiplier(creature.Variant)
	return def.BaseIncome * stageMult * variantMult
end

export type AbilitySummary = {
	IncomeBonus: number,
	ShieldCooldownReduction: number,
	SpeedBonus: number,
	VaultCapacityBonus: number,
	MeteorShardBonus: number,
	BossDamageBonus: number,
	ShardMagnetBonus: number,
	GateBreachBonus: number,
}

function EconomyCalc.ComputeActiveAbilities(creatures: { Types.CreatureInstance }): AbilitySummary
	local summary: AbilitySummary = {
		IncomeBonus = 0,
		ShieldCooldownReduction = 0,
		SpeedBonus = 0,
		VaultCapacityBonus = 0,
		MeteorShardBonus = 0,
		BossDamageBonus = 0,
		ShardMagnetBonus = 0,
		GateBreachBonus = 0,
	}

	for _, inst in ipairs(creatures) do
		if inst.SlotIndex ~= nil then
			local def = Creatures.Get(inst.SpeciesId)
			if def then
				local stageScale = 1 + (math.clamp(inst.Stage, 1, 3) - 1) * 0.35
				local val = def.AbilityValue * stageScale
				if def.Ability == "IncomeBoost" then
					summary.IncomeBonus += val
				elseif def.Ability == "ShieldRegen" then
					summary.ShieldCooldownReduction += val
				elseif def.Ability == "SpeedAura" then
					summary.SpeedBonus += val
				elseif def.Ability == "VaultGuard" then
					summary.VaultCapacityBonus += val
				elseif def.Ability == "MeteorShield" then
					summary.MeteorShardBonus += val
				elseif def.Ability == "BossCrit" then
					summary.BossDamageBonus += val
				elseif def.Ability == "ShardMagnet" then
					summary.ShardMagnetBonus += val
				elseif def.Ability == "EchoWard" then
					summary.GateBreachBonus += val
				end
			end
		end
	end

	-- Healthy diminishing caps to avoid runaway speed or zero-cooldown exploits
	summary.IncomeBonus = math.min(summary.IncomeBonus, 3.0)
	summary.ShieldCooldownReduction = math.min(summary.ShieldCooldownReduction, 0.45)
	summary.SpeedBonus = math.min(summary.SpeedBonus, 0.45)
	summary.VaultCapacityBonus = math.min(summary.VaultCapacityBonus, 2.0)
	summary.MeteorShardBonus = math.min(summary.MeteorShardBonus, 1.5)
	summary.BossDamageBonus = math.min(summary.BossDamageBonus, 2.5)
	summary.ShardMagnetBonus = math.min(summary.ShardMagnetBonus, 1.5)
	summary.GateBreachBonus = math.min(summary.GateBreachBonus, 1.5)

	return summary
end

function EconomyCalc.GetPrestigeMultiplier(prestige: number): number
	local p = math.max(0, math.floor(prestige))
	return 1 + p * Constants.PRESTIGE_INCOME_BONUS
end

function EconomyCalc.GetPrestigeCost(currentPrestige: number): number
	local p = math.max(0, math.floor(currentPrestige))
	return math.floor(Constants.PRESTIGE_REQUIRED_ENERGY * (Constants.PRESTIGE_COST_GROWTH ^ p) + 0.5)
end

function EconomyCalc.ComputeTotalIncomePerSecond(
	data: Types.PlayerProfileData,
	activeEventId: string?
): number
	local baseSum = 0
	for _, inst in ipairs(data.Creatures) do
		if inst.SlotIndex ~= nil then
			baseSum += EconomyCalc.GetCreatureSingleIncome(inst)
		end
	end
	if baseSum <= 0 then
		return 0
	end

	local abilities = EconomyCalc.ComputeActiveAbilities(data.Creatures)
	local prestigeMult = EconomyCalc.GetPrestigeMultiplier(data.Prestige)
	local abilityMult = 1 + abilities.IncomeBonus
	local eventMult = if activeEventId == "IonStorm" then 2.0 else 1.0

	-- NOTE: VIP is purely cosmetic (no Pay-to-Win income multiplier!)
	return math.floor(baseSum * prestigeMult * abilityMult * eventMult * 10 + 0.5) / 10
end

function EconomyCalc.ComputeVaultCapacity(data: Types.PlayerProfileData): number
	local baseCap = Upgrades.Tracks.VaultLevel.ValueAtLevel(data.Upgrades.VaultLevel)
	local abilities = EconomyCalc.ComputeActiveAbilities(data.Creatures)
	local prestigeScale = 1 + math.max(0, data.Prestige) * 0.35
	return math.floor(baseCap * (1 + abilities.VaultCapacityBonus) * prestigeScale)
end

function EconomyCalc.ComputeMaxSlots(data: Types.PlayerProfileData): number
	return Upgrades.Tracks.SlotsLevel.ValueAtLevel(data.Upgrades.SlotsLevel)
end

function EconomyCalc.ComputeShieldDuration(data: Types.PlayerProfileData): number
	return Upgrades.Tracks.ShieldLevel.ValueAtLevel(data.Upgrades.ShieldLevel)
end

function EconomyCalc.ComputeShieldCooldown(data: Types.PlayerProfileData): number
	local abilities = EconomyCalc.ComputeActiveAbilities(data.Creatures)
	local levelBonus = (math.clamp(data.Upgrades.ShieldLevel, 1, 8) - 1) * 3
	local raw = math.max(42, Constants.BASE_MANUAL_SHIELD_COOLDOWN - levelBonus)
	return math.floor(raw * (1 - abilities.ShieldCooldownReduction))
end

function EconomyCalc.ComputeGateBreachSeconds(data: Types.PlayerProfileData): number
	local baseTime = Upgrades.Tracks.GateLevel.ValueAtLevel(data.Upgrades.GateLevel)
	local abilities = EconomyCalc.ComputeActiveAbilities(data.Creatures)
	return math.floor(baseTime * (1 + abilities.GateBreachBonus) * 10 + 0.5) / 10
end

function EconomyCalc.ComputeWalkSpeed(
	data: Types.PlayerProfileData,
	isCarryingWild: boolean,
	isCarryingRaid: boolean
): number
	local baseSpeed = Upgrades.Tracks.SpeedLevel.ValueAtLevel(data.Upgrades.SpeedLevel)
	local abilities = EconomyCalc.ComputeActiveAbilities(data.Creatures)
	local speed = baseSpeed * (1 + abilities.SpeedBonus)
	if isCarryingRaid then
		speed *= Constants.RAID_CARRY_WALK_SPEED_MULT
	elseif isCarryingWild then
		speed *= Constants.CARRY_WALK_SPEED_MULT
	end
	return math.clamp(speed, 10, 56)
end

function EconomyCalc.ComputeFairRaidVaultLoot(victimVaultEnergy: number): number
	if victimVaultEnergy < 20 then
		return 0
	end
	local raw = math.floor(victimVaultEnergy * Constants.RAID_VAULT_STEAL_RATIO)
	return math.clamp(raw, 5, Constants.RAID_MAX_VAULT_STEAL_ENERGY)
end

function EconomyCalc.ComputeEchoHeistBounty(creature: Types.CreatureInstance): number
	local perSec = EconomyCalc.GetCreatureSingleIncome(creature)
	-- Equivalent to ~35 seconds of that creature's output, rewarding exciting raids
	-- WITHOUT permanently deleting the defender's hard-earned creature!
	return math.max(40, math.floor(perSec * 35))
end

function EconomyCalc.ComputeOfflineEarnings(
	data: Types.PlayerProfileData,
	nowTimestamp: number
): (number, number)
	local lastLogout = data.Stats.LastLogoutTime
	if type(lastLogout) ~= "number" or lastLogout <= 0 or nowTimestamp <= lastLogout then
		return 0, 0
	end
	local elapsed = math.min(nowTimestamp - lastLogout, Constants.OFFLINE_EARNINGS_MAX_SECONDS)
	if elapsed < 60 then
		return 0, 0
	end
	local ips = EconomyCalc.ComputeTotalIncomePerSecond(data, nil)
	if ips <= 0 then
		return 0, elapsed
	end
	local cap = EconomyCalc.ComputeVaultCapacity(data)
	local earned = math.floor(ips * elapsed * Constants.OFFLINE_EARNINGS_RATE)
	local room = math.max(0, cap - data.VaultEnergy)
	return math.min(earned, room), elapsed
end

function EconomyCalc.GetFusionShardCost(speciesId: string, currentStage: number): number?
	local def = Creatures.Get(speciesId)
	if not def then
		return nil
	end
	local rarity = Rarities.Get(def.Rarity)
	if not rarity then
		return nil
	end
	if currentStage < 1 or currentStage >= Constants.MAX_EVOLUTION_STAGE then
		return nil
	end
	return rarity.FusionShardCost * currentStage
end

function EconomyCalc.PromoteVariant(variants: { Types.VariantId }): Types.VariantId
	local rank: { [string]: number } = {
		Normal = 1,
		Giant = 2,
		Golden = 3,
		Radiant = 4,
	}
	local best: Types.VariantId = "Normal"
	local bestRank = 1
	for _, v in ipairs(variants) do
		local r = rank[v] or 1
		if r > bestRank then
			bestRank = r
			best = v
		end
	end
	return best
end

return EconomyCalc
