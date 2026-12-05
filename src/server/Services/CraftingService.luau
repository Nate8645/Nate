--!strict
--[[
	CraftingService.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — Deterministic World-Resource Crafting Service.

	100% ZERO-RNG, 100% FREE GAMEPLAY RESOURCES.
	Server-authoritative atomic deduction & grant:
	  • Rejects NaN / Inf / negative / duplicate one-time recipes
	  • Never deducts Energy/Shards/Resources unless ALL requirements are satisfied first
	  • Supports repeatable Energy->Shard sink (`craft_shard_bundle`) to prevent late-game inflation
	  • Records audit trail entries for high-value milestone crafts
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Crafting = require(Shared:WaitForChild("Config"):WaitForChild("Crafting"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))
local Types = require(Shared:WaitForChild("Types"))

local AuditLogService = require(script.Parent:WaitForChild("AuditLogService"))

type PlayerProfileData = Types.PlayerProfileData

local CraftingService = {}

local function ensureTables(data: PlayerProfileData)
	if type(data.Resources) ~= "table" then
		data.Resources = {}
	end
	if type(data.CraftedRecipes) ~= "table" then
		data.CraftedRecipes = {}
	end
end

local function appendUnique(list: { string }, value: string)
	for _, item in ipairs(list) do
		if item == value then
			return
		end
	end
	table.insert(list, value)
end

function CraftingService.GrantResource(
	data: PlayerProfileData,
	resourceId: string,
	amount: number
): (boolean, number)
	if not Crafting.GetResource(resourceId) then
		return false, 0
	end
	if type(amount) ~= "number" or amount <= 0 or amount ~= amount or amount == math.huge then
		return false, 0
	end
	ensureTables(data)
	local clean = math.clamp(math.floor(amount), 1, 10000)
	local nextVal = math.min((data.Resources[resourceId] or 0) + clean, 999999)
	data.Resources[resourceId] = nextVal
	return true, nextVal
end

function CraftingService.CanCraft(data: PlayerProfileData, recipeId: string): (boolean, string?)
	local recipe = Crafting.GetRecipe(recipeId)
	if not recipe then
		return false, "Unknown crafting recipe."
	end
	ensureTables(data)

	if recipe.OneTime and data.CraftedRecipes[recipeId] then
		return false, "Already crafted this unique item!"
	end
	if (data.Energy or 0) < recipe.RequiredEnergy then
		return false, `Need {recipe.RequiredEnergy} Energy.`
	end
	if (data.Shards or 0) < recipe.RequiredShards then
		return false, `Need {recipe.RequiredShards} Starlight Shards.`
	end
	for resId, reqAmt in pairs(recipe.RequiredResources) do
		local have = data.Resources[resId] or 0
		if have < reqAmt then
			local resDef = Crafting.GetResource(resId)
			local label = if resDef then resDef.Name else resId
			return false, `Need {reqAmt} {label} (have {have}).`
		end
	end
	return true, nil
end

--- Atomically validates, deducts all materials, and grants the deterministic reward.
function CraftingService.Craft(userId: number, data: PlayerProfileData, recipeId: string): (boolean, string)
	local ok, reason = CraftingService.CanCraft(data, recipeId)
	if not ok then
		return false, reason or "Cannot craft recipe."
	end
	local recipe = Crafting.GetRecipe(recipeId) :: Crafting.CraftRecipeDef

	-- Atomic deduction (only after ALL checks succeeded!)
	data.Energy = math.max(0, data.Energy - recipe.RequiredEnergy)
	data.Shards = math.max(0, data.Shards - recipe.RequiredShards)
	for resId, reqAmt in pairs(recipe.RequiredResources) do
		data.Resources[resId] = math.max(0, (data.Resources[resId] or 0) - reqAmt)
	end

	-- Deterministic reward application
	local rv = recipe.RewardValue
	if recipe.RewardType == "GrantShards" then
		local shardGain = tonumber(rv)
		if MathUtil.IsNonNegativeFinite(shardGain) then
			data.Shards = MathUtil.SafeAdd(data.Shards, math.floor(shardGain :: number))
		end
	elseif recipe.RewardType == "UnlockDecor" then
		appendUnique(data.Cosmetics.UnlockedDecorations, tostring(rv))
	elseif recipe.RewardType == "UnlockTrail" then
		appendUnique(data.Cosmetics.UnlockedTrails, tostring(rv))
	elseif recipe.RewardType == "UnlockNametag" then
		appendUnique(data.Cosmetics.UnlockedNametags, tostring(rv))
	elseif recipe.RewardType == "UnlockSkin" then
		appendUnique(data.Cosmetics.UnlockedSkins, tostring(rv))
	elseif recipe.RewardType == "UnlockTrophy" then
		data.Trophies[tostring(rv)] = true
	end

	if recipe.OneTime then
		data.CraftedRecipes[recipeId] = true
	end
	data.Stats.TotalCrafts = (data.Stats.TotalCrafts or 0) + 1

	AuditLogService.Record(
		"ECONOMY",
		"INFO",
		"CRAFT_COMPLETE",
		userId,
		`recipe={recipeId} energy={recipe.RequiredEnergy} shards={recipe.RequiredShards}`
	)
	return true, `Crafted {recipe.Name}!`
end

return CraftingService
