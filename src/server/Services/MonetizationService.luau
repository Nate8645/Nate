--!strict
--[[
	MonetizationService.luau
	STEAL & SURVIVE 2027 — Fair, Idempotent, Roblox-Compliant Monetization Engine.

	• Server-authoritative MarketplaceService.ProcessReceipt with strict idempotency
	  via DataService's persistent ProcessedReceipts ledger (NEVER grants twice on retry!).
	• Saves player profile BEFORE returning Enum.ProductPurchaseDecision.PurchaseGranted.
	• Returns NotProcessedYet if player profile isn't loaded or save fails, letting Roblox
	  safely retry later without losing the buyer's Robux!
	• Queries PolicyService:GetPolicyInfoForPlayerAsync() per player for regulatory compliance.
	• ZERO fake IDs: gracefully rejects unconfigured ID == 0 items with a clear developer note.
	• ZERO paid random items or Pay-to-Win items in v1.0.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local MonetizationConfig = require(Shared:WaitForChild("Config"):WaitForChild("Monetization"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local BaseService = require(script.Parent:WaitForChild("BaseService"))
local EventService = require(script.Parent:WaitForChild("EventService"))
local AnalyticsWrapper = require(script.Parent:WaitForChild("AnalyticsServiceWrapper"))
local AuditLogService = require(script.Parent:WaitForChild("AuditLogService"))
local LiveOpsService = require(script.Parent:WaitForChild("LiveOpsService"))

export type ReceiptInfo = {
	PurchaseId: string,
	PlayerId: number,
	ProductId: number,
	CurrencySpent: number?,
	PlaceIdWherePurchased: number?,
}

export type MonetizationCallbacks = {
	OnStateChanged: ((userId: number) -> ())?,
	OnToast: ((userId: number, title: string, body: string, kind: string?) -> ())?,
	OnSound: ((userId: number, soundKey: string) -> ())?,
	OnCelebration: ((userId: number, title: string, subtitle: string, colorRgb: { number }) -> ())?,
}

local MonetizationService = {}

local ownedPassesCache: { [number]: { [string]: boolean } } = {}
local trialPassesCache: { [number]: { [string]: boolean } } = {}
local playerPolicyCache: { [number]: { PaidRandomRestricted: boolean, PaidTradingAllowed: boolean } } = {}
local testProductMapOverride: { [number]: MonetizationConfig.DevProductDef }? = nil
local lastPaidServerEventAt = -99999
local paidEventsByPlayer: { [number]: { number } } = {} -- timestamps inside rolling 3600s window
local nowFn: () -> number = os.clock
local callbacks: MonetizationCallbacks = {}

local function ensureInList(list: { string }, value: string)
	for _, item in ipairs(list) do
		if item == value then
			return
		end
	end
	table.insert(list, value)
end

function MonetizationService.SetClockForTesting(clockFn: () -> number)
	nowFn = clockFn
end

function MonetizationService.SetTestProductMap(map: { [number]: MonetizationConfig.DevProductDef }?)
	testProductMapOverride = map
end

function MonetizationService.ResetForTesting()
	table.clear(ownedPassesCache)
	table.clear(trialPassesCache)
	table.clear(playerPolicyCache)
	table.clear(paidEventsByPlayer)
	lastPaidServerEventAt = -99999
	testProductMapOverride = nil
	nowFn = os.clock
end

--- Checks Roblox's Dec 2, 2026 Pass Free Trial rules (Owned vs Active temporary trial).
--- Trial passes grant live session preview perks WITHOUT permanently writing Owned flags to profile!
function MonetizationService.ApplyPassOwnershipState(
	player: Player,
	passKey: string,
	isOwned: boolean,
	isActiveTrial: boolean
)
	local data = DataService.GetData(player.UserId)
	if not data then
		return
	end
	if type(data.ActivePassTrials) ~= "table" then
		data.ActivePassTrials = {}
	end
	if isOwned then
		data.ActivePassTrials[passKey] = nil
		if trialPassesCache[player.UserId] then
			trialPassesCache[player.UserId][passKey] = nil
		end
		MonetizationService.GrantGamePassEntitlement(player, passKey)
	elseif isActiveTrial then
		-- Active temporary trial: record in separate trial table ONLY — NEVER unlock permanent ownership!
		trialPassesCache[player.UserId] = trialPassesCache[player.UserId] or {}
		trialPassesCache[player.UserId][passKey] = true
		data.ActivePassTrials[passKey] = true
		AuditLogService.Record("ECONOMY", "INFO", "PASS_TRIAL_ACTIVE", player.UserId, `pass={passKey}`)
	else
		data.ActivePassTrials[passKey] = nil
		if trialPassesCache[player.UserId] then
			trialPassesCache[player.UserId][passKey] = nil
		end
	end
end

function MonetizationService.HasPassAccess(userId: number, passKey: string): (boolean, boolean)
	local owned = ownedPassesCache[userId] ~= nil and ownedPassesCache[userId][passKey] == true
	local trial = trialPassesCache[userId] ~= nil and trialPassesCache[userId][passKey] == true
	return owned or trial, trial and not owned
end

--- Fair-Play Guard (Phase 3 Audit Fix): enforces 600s server cooldown & 2/hr per-player cap on paid shared events!
function MonetizationService.CanTriggerPaidServerEvent(userId: number): (boolean, string?)
	local t = nowFn()
	local cfg = LiveOpsService.GetSnapshot()
	local serverCd = cfg.PaidEventServerCooldownSec or Constants.PAID_EVENT_SERVER_COOLDOWN_SECONDS
	local perHourCap = cfg.MaxPaidEventsPerPlayerPerHour or Constants.PAID_EVENT_MAX_PER_PLAYER_PER_HOUR

	local sinceLast = t - lastPaidServerEventAt
	if sinceLast < serverCd then
		local waitSec = math.ceil(serverCd - sinceLast)
		return false,
			`Server event cooldown active ({waitSec}s remaining to keep private & public servers fair).`
	end

	local stamps = paidEventsByPlayer[userId]
	if stamps then
		local cutoff = t - 3600
		local kept: { number } = {}
		for _, ts in ipairs(stamps) do
			if ts > cutoff then
				table.insert(kept, ts)
			end
		end
		paidEventsByPlayer[userId] = kept
		if #kept >= perHourCap then
			return false, `Hourly limit reached ({perHourCap} paid shared events/hour per player).`
		end
	end

	return true, nil
end

local function recordPaidServerEvent(userId: number)
	local t = nowFn()
	lastPaidServerEventAt = t
	local list = paidEventsByPlayer[userId]
	if not list then
		list = {}
		paidEventsByPlayer[userId] = list
	end
	table.insert(list, t)
end

function MonetizationService.GrantGamePassEntitlement(player: Player, passKey: string)
	local data = DataService.GetData(player.UserId)
	if not data then
		return
	end

	ownedPassesCache[player.UserId] = ownedPassesCache[player.UserId] or {}
	ownedPassesCache[player.UserId][passKey] = true

	if passKey == "VIP" then
		data.HasVip = true
		ensureInList(data.Cosmetics.UnlockedThemes, "solar_gold")
		ensureInList(data.Cosmetics.UnlockedDecorations, "solar_obelisk")
		ensureInList(data.Cosmetics.UnlockedTrails, "vip_gold")
		ensureInList(data.Cosmetics.UnlockedNametags, "vip_crown")
		ensureInList(data.Cosmetics.UnlockedEmotes, "vip_hologram")
		BaseService.RebuildBaseVisual(player.UserId)
	elseif passKey == "SUPPORTER_BUNDLE" then
		data.HasSupporter = true
		ensureInList(data.Cosmetics.UnlockedThemes, "prism_palace")
		ensureInList(data.Cosmetics.UnlockedNametags, "founder_crown")
		ensureInList(data.Cosmetics.UnlockedSkins, "astral_ink")
		ensureInList(data.Cosmetics.UnlockedTrails, "prismatic_star")
		BaseService.RebuildBaseVisual(player.UserId)
	elseif passKey == "BASE_AUDIO_RADIO" then
		data.HasAudioRadio = true
		ensureInList(data.Cosmetics.UnlockedAudioMoods, "cyber_chill")
		ensureInList(data.Cosmetics.UnlockedAudioMoods, "solar_dusk")
		ensureInList(data.Cosmetics.UnlockedAudioMoods, "cryo_aurora")
		ensureInList(data.Cosmetics.UnlockedAudioMoods, "void_pulse")
	elseif passKey == "THEME_PACK" then
		ensureInList(data.Cosmetics.UnlockedThemes, "void_mythic")
		ensureInList(data.Cosmetics.UnlockedThemes, "aurora_citadel")
	elseif passKey == "EMOTES_TRAILS" then
		ensureInList(data.Cosmetics.UnlockedTrails, "cyan_pulse")
		ensureInList(data.Cosmetics.UnlockedTrails, "solar_ribbon")
		ensureInList(data.Cosmetics.UnlockedTrails, "void_starlight")
		ensureInList(data.Cosmetics.UnlockedTrails, "emerald_mist")
		ensureInList(data.Cosmetics.UnlockedTrails, "frost_spark")
		ensureInList(data.Cosmetics.UnlockedEmotes, "victory_wave")
		ensureInList(data.Cosmetics.UnlockedEmotes, "hover_spin")
		ensureInList(data.Cosmetics.UnlockedEmotes, "star_salute")
		ensureInList(data.Cosmetics.UnlockedEmotes, "rift_dance")
	elseif passKey == "CREATURE_SKINS" then
		ensureInList(data.Cosmetics.UnlockedSkins, "crystal_frost")
		ensureInList(data.Cosmetics.UnlockedSkins, "neon_wire")
		ensureInList(data.Cosmetics.UnlockedSkins, "starlight_gold")
		ensureInList(data.Cosmetics.UnlockedSkins, "astral_ink")
	elseif passKey == "NAMETAGS" then
		ensureInList(data.Cosmetics.UnlockedNametags, "rift_runner")
		ensureInList(data.Cosmetics.UnlockedNametags, "vault_legend")
		ensureInList(data.Cosmetics.UnlockedNametags, "star_keeper")
		ensureInList(data.Cosmetics.UnlockedNametags, "storm_chaser")
	end

	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
end

function MonetizationService.LoadPlayerEntitlementsAndPolicy(player: Player)
	-- Query regional compliance policy via PolicyService
	local restricted = false
	local tradingAllowed = true
	local okPol, polInfo = pcall(function()
		return PolicyService:GetPolicyInfoForPlayerAsync(player)
	end)
	if okPol and type(polInfo) == "table" then
		restricted = polInfo.ArePaidRandomItemsRestricted == true
		tradingAllowed = polInfo.IsPaidItemTradingAllowed ~= false
	end
	playerPolicyCache[player.UserId] = {
		PaidRandomRestricted = restricted,
		PaidTradingAllowed = tradingAllowed,
	}

	-- Sync real Game Pass ownership (+ Dec 2, 2026 Pass Free Trial Owned vs Active distinction!)
	ownedPassesCache[player.UserId] = ownedPassesCache[player.UserId] or {}
	for _, key in ipairs(MonetizationConfig.GamePassOrder) do
		local def = MonetizationConfig.GamePasses[key]
		if def and def.GamePassId > 0 then
			local handledByModernApi = false
			if type((MarketplaceService :: any).GetPassOwnershipAsync) == "function" then
				local okMod, info = pcall(function()
					return (MarketplaceService :: any):GetPassOwnershipAsync(player.UserId, def.GamePassId)
				end)
				if okMod and type(info) == "table" then
					handledByModernApi = true
					local isOwned = info.Owned == true
					local isActiveTrial = (info.Active == true) and not isOwned
					MonetizationService.ApplyPassOwnershipState(player, key, isOwned, isActiveTrial)
				end
			end
			if not handledByModernApi then
				local okOwn, owns = pcall(function()
					return MarketplaceService:UserOwnsGamePassAsync(player.UserId, def.GamePassId)
				end)
				if okOwn and owns then
					MonetizationService.ApplyPassOwnershipState(player, key, true, false)
				end
			end
		end
	end
end

function MonetizationService.IsPaidRandomRestricted(userId: number): boolean
	local p = playerPolicyCache[userId]
	return if p then p.PaidRandomRestricted else false
end

function MonetizationService.PromptGamePass(player: Player, passKey: string): (boolean, string)
	if not LiveOpsService.IsFlagEnabled("PurchasesEnabled", player.UserId) then
		return false, "Purchases are temporarily paused for maintenance."
	end
	local def = MonetizationConfig.GamePasses[passKey]
	if not def then
		return false, "Unknown Game Pass."
	end
	if def.GamePassId <= 0 then
		return false, `{def.Name} is not yet linked to a Creator Dashboard ID (ID = 0). See MONETIZATION.md.`
	end
	local ok, err = pcall(function()
		MarketplaceService:PromptGamePassPurchase(player, def.GamePassId)
	end)
	if not ok then
		warn(`[Monetization] PromptGamePassPurchase error: {tostring(err)}`)
		return false, "Purchase dialog unavailable right now."
	end
	return true, "Prompt opened."
end

function MonetizationService.PromptDevProduct(player: Player, productKey: string): (boolean, string)
	if not LiveOpsService.IsFlagEnabled("PurchasesEnabled", player.UserId) then
		return false, "Purchases are temporarily paused for maintenance."
	end
	local def = MonetizationConfig.DevProducts[productKey]
	if not def then
		return false, "Unknown Developer Product."
	end
	if def.RewardType == "TriggerEvent" then
		local canHost, reason = MonetizationService.CanTriggerPaidServerEvent(player.UserId)
		if not canHost then
			return false, reason or "Shared server event cooldown active."
		end
	end
	if def.ProductId <= 0 then
		return false, `{def.Name} is not yet linked to a Creator Dashboard ID (ID = 0). See MONETIZATION.md.`
	end
	local ok, err = pcall(function()
		MarketplaceService:PromptProductPurchase(player, def.ProductId)
	end)
	if not ok then
		warn(`[Monetization] PromptProductPurchase error: {tostring(err)}`)
		return false, "Purchase dialog unavailable right now."
	end
	return true, "Prompt opened."
end

--[[
	Idempotent server-authoritative receipt processor.
	Exposed directly so automated unit tests can verify replay/crash safety!
]]
function MonetizationService.HandleReceipt(receipt: ReceiptInfo): Enum.ProductPurchaseDecision
	if type(receipt) ~= "table" or type(receipt.PurchaseId) ~= "string" or #receipt.PurchaseId == 0 then
		warn("[Monetization] Rejected malformed receipt.")
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local profile = DataService.GetProfile(receipt.PlayerId)
	if not player or not profile or not profile:IsActive() then
		-- Player left or profile still loading: Roblox will retry safely!
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local data = profile.Data

	-- IDEMPOTENCY CHECK: already granted in this or a prior session -> acknowledge without double-grant!
	if DataService.HasProcessedReceipt(data, receipt.PurchaseId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end

	local productDef: MonetizationConfig.DevProductDef? = nil
	if testProductMapOverride then
		productDef = testProductMapOverride[receipt.ProductId]
	end
	if not productDef then
		productDef = MonetizationConfig.FindProductById(receipt.ProductId)
	end

	if not productDef then
		warn(
			`[Monetization] Unknown ProductId={tostring(receipt.ProductId)} for PurchaseId={receipt.PurchaseId}`
		)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	-- Apply deterministic reward inside pcall
	local grantOk, grantErr = pcall(function()
		if productDef.RewardType == "GrantPrisms" then
			local amt = tonumber(productDef.RewardValue) or 0
			if amt <= 0 then
				error("Invalid cosmetic prism reward amount")
			end
			data.CosmeticPrisms = MathUtil.SafeAdd(data.CosmeticPrisms or 0, amt)
			AnalyticsWrapper.LogEconomy(
				player,
				true,
				"CosmeticPrisms",
				amt,
				data.CosmeticPrisms,
				"IAP",
				productDef.Key
			)
		elseif productDef.RewardType == "GrantShards" then
			-- Legacy receipt fallback (if an old unfulfilled pre-v2.0 receipt ever retries!)
			local amt = tonumber(productDef.RewardValue) or 0
			if amt <= 0 then
				error("Invalid prism conversion amount")
			end
			data.CosmeticPrisms = MathUtil.SafeAdd(data.CosmeticPrisms or 0, amt)
			AnalyticsWrapper.LogEconomy(
				player,
				true,
				"CosmeticPrisms",
				amt,
				data.CosmeticPrisms,
				"IAP_LegacyConvert",
				productDef.Key
			)
		elseif productDef.RewardType == "UnlockShieldSkin" then
			local skinKey = tostring(productDef.RewardValue)
			ensureInList(data.Cosmetics.UnlockedShieldSkins, skinKey)
			data.Cosmetics.ActiveShieldSkin = skinKey
			local rt = BaseService.GetBase(player.UserId)
			if rt then
				BaseService.UpdateShieldVisual(rt)
			end
		elseif productDef.RewardType == "TriggerEvent" then
			local canHost, reason = MonetizationService.CanTriggerPaidServerEvent(player.UserId)
			if not canHost then
				error(reason or "Paid shared event cooldown active")
			end
			local eventId = tostring(productDef.RewardValue)
			local started = EventService.StartEvent(eventId, player.DisplayName or player.Name)
			if not started then
				-- If another event is already running, refuse gently so Roblox retries or queues safely
				error("An event is already running on this server")
			end
			recordPaidServerEvent(player.UserId)
		elseif productDef.RewardType == "TipOnly" then
			-- Voluntary creator appreciation tip: transparently grants nothing in-game
			AnalyticsWrapper.LogCustom(player, "CreatorTip", receipt.CurrencySpent or 25)
		else
			error(`Unsupported RewardType: {productDef.RewardType}`)
		end
	end)

	if not grantOk then
		warn(`[Monetization] Grant failed for PurchaseId={receipt.PurchaseId}: {tostring(grantErr)}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	-- Record receipt + audit history BEFORE saving so even an abrupt crash stays consistent
	DataService.RecordProcessedReceipt(data, receipt.PurchaseId)
	DataService.RecordPurchaseHistory(
		data,
		receipt.PurchaseId,
		productDef.Key,
		receipt.CurrencySpent or productDef.SuggestedRobuxPrice
	)
	AuditLogService.Record(
		"ECONOMY",
		"INFO",
		"RECEIPT_GRANTED",
		player.UserId,
		`key={productDef.Key} robux={receipt.CurrencySpent or productDef.SuggestedRobuxPrice} id={receipt.PurchaseId}`
	)
	local saved = profile:Save()
	if not saved then
		warn(`[Monetization] Profile save failed after granting PurchaseId={receipt.PurchaseId}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	if callbacks.OnSound then
		callbacks.OnSound(player.UserId, "prestige_ascend")
	end
	if callbacks.OnToast then
		callbacks.OnToast(player.UserId, "Thank You!", `Received: {productDef.Name}`, "gold")
	end
	if callbacks.OnCelebration then
		callbacks.OnCelebration(
			player.UserId,
			"PURCHASE COMPLETE!",
			`Thank you! Unlocked: {productDef.Name}`,
			{ 255, 215, 64 }
		)
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end

	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function MonetizationService.Init(cbs: MonetizationCallbacks?)
	callbacks = cbs or {}

	-- Connect official Roblox MarketplaceService callbacks
	MarketplaceService.ProcessReceipt = function(receiptInfo: any)
		return MonetizationService.HandleReceipt(receiptInfo :: ReceiptInfo)
	end

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(
		function(player: Player, gamePassId: number, wasPurchased: boolean)
			if not wasPurchased then
				return
			end
			local def = MonetizationConfig.FindPassById(gamePassId)
			if def then
				MonetizationService.GrantGamePassEntitlement(player, def.Key)
				if callbacks.OnToast then
					callbacks.OnToast(player.UserId, "Pass Unlocked!", `{def.Name} is now active!`, "gold")
				end
				if callbacks.OnCelebration then
					callbacks.OnCelebration(
						player.UserId,
						"GAME PASS UNLOCKED!",
						`{def.Name} is now permanently active!`,
						{ 255, 212, 64 }
					)
				end
				if callbacks.OnSound then
					callbacks.OnSound(player.UserId, "prestige_ascend")
				end
			end
		end
	)
end

--- Returns remaining global server cooldown & player's rolling hourly paid-event count for Shop UI.
function MonetizationService.GetPaidEventStatus(userId: number): (number, number, number)
	local t = nowFn()
	local serverRem =
		math.max(0, math.ceil(Constants.PAID_EVENT_SERVER_COOLDOWN_SECONDS - (t - lastPaidServerEventAt)))
	local list = paidEventsByPlayer[userId]
	local used = 0
	if list then
		for _, ts in ipairs(list) do
			if (t - ts) < 3600 then
				used += 1
			end
		end
	end
	return serverRem, used, Constants.PAID_EVENT_MAX_PER_PLAYER_PER_HOUR
end

function MonetizationService.GetActiveTrials(userId: number): { [string]: boolean }
	local out: { [string]: boolean } = {}
	local trials = trialPassesCache[userId]
	if trials then
		for k, v in pairs(trials) do
			if v then
				out[k] = true
			end
		end
	end
	return out
end

--- Re-verifies all owned Game Passes + permanent DevProduct cosmetic entitlements from profile history.
--- Guarantees players NEVER lose unlocked perks across sessions, devices, or migrations!
function MonetizationService.RestorePlayerPurchases(player: Player): (number, string)
	local data = DataService.GetData(player.UserId)
	if not data then
		return 0, "Profile is still loading — please wait a second."
	end
	local restored = 0

	-- 1. Re-sync permanent profile boolean pass flags back into cosmetic lists
	if data.HasVip then
		MonetizationService.GrantGamePassEntitlement(player, "VIP")
		restored += 1
	end
	if data.HasSupporter then
		MonetizationService.GrantGamePassEntitlement(player, "SUPPORTER_BUNDLE")
		restored += 1
	end
	if data.HasAudioRadio then
		MonetizationService.GrantGamePassEntitlement(player, "BASE_AUDIO_RADIO")
		restored += 1
	end

	-- 2. Re-sync cached session passes
	local cached = ownedPassesCache[player.UserId]
	if cached then
		for passKey, owns in pairs(cached) do
			if owns then
				MonetizationService.GrantGamePassEntitlement(player, passKey)
				restored += 1
			end
		end
	end

	-- 3. Re-query live Roblox MarketplaceService for any configured GamePassId > 0
	MonetizationService.LoadPlayerEntitlementsAndPolicy(player)

	-- 4. Replay permanent one-time DevProduct unlocks from PurchaseHistory (e.g. Shield Skin)
	for _, entry in ipairs(data.PurchaseHistory) do
		if entry.ProductKey == "SHIELD_SKIN_AURORA" then
			ensureInList(data.Cosmetics.UnlockedShieldSkins, "aurora_prism")
			restored += 1
		end
	end

	AuditLogService.Record("ECONOMY", "INFO", "PURCHASES_RESTORED", player.UserId, `count={restored}`)
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	return restored,
		if restored > 0
			then `Verified & restored {restored} active entitlement(s)!`
			else "Checked all Game Passes & history — everything is up to date!"
end

function MonetizationService.CleanupPlayer(userId: number)
	ownedPassesCache[userId] = nil
	trialPassesCache[userId] = nil
	playerPolicyCache[userId] = nil
end

return MonetizationService
