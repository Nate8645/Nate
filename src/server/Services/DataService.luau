--!strict
--[[
	DataService.luau
	STEAL & SURVIVE 2027 — Session-Locked DataStore Persistence Layer.

	- Uses official Apache-2.0 MadStudioRoblox/ProfileStore when running live on Roblox
	  (session locking via UpdateAsync + MessagingService, auto-save, GDPR AddUserId, BindToClose).
	- Automatically provides an isolated session-locked memory/fallback store when running
	  in Roblox Studio with "Studio Access to API Services" disabled or inside headless Luau tests!
	- Implements explicit schema versioning, deterministic migration pipeline, deep reconciliation,
	  exponential-backoff retry logic, and reconnect-safe session handoff.
]]

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Types = require(Shared:WaitForChild("Types"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))
local Resilience = require(Shared:WaitForChild("Util"):WaitForChild("Resilience"))
local BudgetTracker = require(Shared:WaitForChild("Util"):WaitForChild("BudgetTracker"))
local SecurityService = require(script.Parent:WaitForChild("SecurityService"))
local AuditLogService = require(script.Parent:WaitForChild("AuditLogService"))

export type ProfileHandle = {
	Data: Types.PlayerProfileData,
	UserId: number,
	IsMock: boolean,
	SessionId: string,
	IsActive: (self: ProfileHandle) -> boolean,
	Save: (self: ProfileHandle) -> boolean,
	EndSession: (self: ProfileHandle) -> (),
	_raw: any?,
}

local DataService = {}

local activeProfiles: { [number]: ProfileHandle } = {}
local memoryBackend: { [string]: { Data: any, LockOwner: string?, SavedAt: number } } = {}
local profileStoreInstance: any = nil
local useMemoryFallback = false
local serverSessionTag = ""
local guidCounter = 0
local faultInjectSaveFail = false
local faultInjectLoadFail = false
local dsBreaker = Resilience.CreateCircuitBreaker({
	Name = "DataStore_Profile",
	FailureThreshold = 5,
	CooldownSeconds = 30,
	HalfOpenSuccesses = 2,
})

local function deepCopy(val: any): any
	if type(val) ~= "table" then
		return val
	end
	local copy = {}
	for k, v in pairs(val) do
		copy[k] = deepCopy(v)
	end
	return copy
end

function DataService.CreateDefaultProfile(): Types.PlayerProfileData
	return {
		SchemaVersion = Constants.DATA_SCHEMA_VERSION,
		Energy = Constants.STARTING_ENERGY,
		Shards = Constants.STARTING_SHARDS,
		CosmeticPrisms = Constants.STARTING_COSMETIC_PRISMS,
		VaultEnergy = 0,
		Prestige = 0,
		Creatures = {},
		Resources = {
			nexus_quartz = 0,
			solar_amber = 0,
			frost_prism = 0,
			verdant_spore = 0,
			neon_circuit = 0,
			void_essence = 0,
			seasonal_starlight = 0,
		},
		CraftedRecipes = {},
		Codex = {},
		CodexMutations = {},
		Trophies = {},
		EasterEggs = {},
		ClanId = nil,
		Upgrades = {
			SlotsLevel = 1,
			ShieldLevel = 1,
			GateLevel = 1,
			VaultLevel = 1,
			FloorLevel = 1,
			SpeedLevel = 1,
		},
		Cosmetics = {
			ActiveTheme = "neon_cyber",
			UnlockedThemes = { "neon_cyber" },
			ActiveTrail = "none",
			UnlockedTrails = {},
			ActiveNametag = "none",
			UnlockedNametags = {},
			UnlockedDecorations = {},
			PlacedDecorations = {},
			UnlockedEmotes = {},
			UnlockedSkins = {},
			ActiveShieldSkin = "default",
			UnlockedShieldSkins = { "default" },
			ActiveAudioMood = "cyber_chill",
			UnlockedAudioMoods = { "cyber_chill" },
		},
		Stats = {
			TotalEnergyEarned = Constants.STARTING_ENERGY,
			TotalCreaturesCollected = 0,
			TotalFusions = 0,
			TotalCrafts = 0,
			TotalRaidsWon = 0,
			TotalRaidsDefended = 0,
			TotalPvpLosses = 0,
			TotalEventsSurvived = 0,
			TotalBossesDefeated = 0,
			TotalPvpWins = 0,
			PlayTimeSeconds = 0,
			LastLogoutTime = 0,
			PityCounter = 0,
		},
		Settings = {
			SfxVolume = 0.8,
			MusicVolume = 0.65,
			UiVolume = 0.80,
			EnvVolume = 0.70,
			MusicEnabled = true,
			LowGraphicsMode = false,
			GraphicsProfile = Constants.DEFAULT_GRAPHICS_PROFILE :: "LOW" | "MEDIUM" | "HIGH",
			CameraShakeEnabled = Constants.DEFAULT_CAMERA_SHAKE_ENABLED,
			VisitorsAllowed = true,
			PvpOptIn = false,
			PreferredLocale = "auto",
		},
		Accessibility = {
			ColorblindMode = "None",
			ReducedMotion = false,
			UiScale = 1.0,
			HighContrastHud = false,
			TextSubtitles = true,
		},
		Quests = {
			DayKey = "",
			Daily = {},
			TotalDailyCompleted = 0,
			TotalServerMissionsCompleted = 0,
		},
		TutorialRewardsClaimed = {},
		TutorialCompleted = false,
		OnboardingStep = 1,
		HasVip = false,
		HasSupporter = false,
		HasAudioRadio = false,
		ActivePassTrials = {},
		InventorySortMode = "income",
		LastVisitedWorld = "nexus_city",
		ProcessedReceipts = {},
		PurchaseHistory = {},
	}
end

local function reconcileTable(target: { [any]: any }, template: { [any]: any })
	for k, defaultVal in pairs(template) do
		local existing = target[k]
		if existing == nil then
			target[k] = deepCopy(defaultVal)
		elseif type(defaultVal) == "table" and type(existing) == "table" then
			-- Only recurse into dictionary tables (preserve player arrays like Creatures/UnlockedThemes)
			if #defaultVal == 0 and next(defaultVal) ~= nil then
				reconcileTable(existing, defaultVal)
			end
		elseif type(defaultVal) ~= type(existing) then
			target[k] = deepCopy(defaultVal)
		end
	end
end

--[[
	Runs ordered forward migrations when loading older player profiles.
]]
function DataService.MigrateData(raw: { [string]: any }): Types.PlayerProfileData
	local version = if type(raw.SchemaVersion) == "number" then math.floor(raw.SchemaVersion) else 0

	-- Example migration from pre-v1 prototype data
	if version < 1 then
		if type(raw.Coins) == "number" and raw.Energy == nil then
			raw.Energy = raw.Coins
			raw.Coins = nil
		end
		if type(raw.Gems) == "number" and raw.Shards == nil then
			raw.Shards = raw.Gems
			raw.Gems = nil
		end
		raw.SchemaVersion = 1
	end

	-- v1 -> v2 migration (Phase 2: CodexMutations, Quests, Tutorial, Supporter/AudioRadio cosmetics)
	if version < 2 then
		if type(raw.CodexMutations) ~= "table" then
			raw.CodexMutations = {}
		end
		if type(raw.TutorialRewardsClaimed) ~= "table" then
			raw.TutorialRewardsClaimed = {}
		end
		if type(raw.OnboardingStep) == "number" and raw.OnboardingStep >= 6 then
			raw.TutorialCompleted = true
		end
		raw.SchemaVersion = 2
	end

	-- v2 -> v3 migration (Phase 3 Million Player Edition: CosmeticPrisms, Crafting Resources,
	-- ClanId, Accessibility, PreferredLocale, PvpOptIn, ActivePassTrials, PurchaseHistory)
	if version < 3 then
		if type(raw.CosmeticPrisms) ~= "number" then
			raw.CosmeticPrisms = Constants.STARTING_COSMETIC_PRISMS
		end
		if type(raw.Resources) ~= "table" then
			raw.Resources = {}
		end
		if type(raw.CraftedRecipes) ~= "table" then
			raw.CraftedRecipes = {}
		end
		if type(raw.ActivePassTrials) ~= "table" then
			raw.ActivePassTrials = {}
		end
		if type(raw.PurchaseHistory) ~= "table" then
			raw.PurchaseHistory = {}
		end
		raw.SchemaVersion = 3
	end

	-- v3 -> v4 (Phase 4 — Global Production rc2): Inventory favorites/sort, PvP losses, world breadcrumb
	if version < 4 then
		if type(raw.InventorySortMode) ~= "string" then
			raw.InventorySortMode = "income"
		end
		if type(raw.LastVisitedWorld) ~= "string" then
			raw.LastVisitedWorld = "nexus_city"
		end
		if type(raw.Stats) == "table" and raw.Stats.TotalPvpLosses == nil then
			raw.Stats.TotalPvpLosses = 0
		end
		if type(raw.Creatures) == "table" then
			for _, inst in ipairs(raw.Creatures) do
				if type(inst) == "table" and inst.Favorite == nil then
					inst.Favorite = false
				end
			end
		end
		raw.SchemaVersion = 4
	end

	local template = DataService.CreateDefaultProfile()
	reconcileTable(raw, template :: any)

	-- Sanitize critical numeric fields against corrupted NaN/Inf/negatives
	local data = raw :: Types.PlayerProfileData
	if not MathUtil.IsNonNegativeFinite(data.Energy) then
		data.Energy = 0
	end
	if not MathUtil.IsNonNegativeFinite(data.Shards) then
		data.Shards = 0
	end
	if not MathUtil.IsNonNegativeFinite(data.CosmeticPrisms) then
		data.CosmeticPrisms = 0
	end
	if not MathUtil.IsNonNegativeFinite(data.VaultEnergy) then
		data.VaultEnergy = 0
	end
	if not MathUtil.IsNonNegativeFinite(data.Prestige) then
		data.Prestige = 0
	else
		data.Prestige = math.floor(data.Prestige)
	end
	local function sanitizeFiniteClamp(
		rawVal: any,
		defaultVal: number,
		minVal: number,
		maxVal: number,
		floorInt: boolean
	): number
		local n = tonumber(rawVal)
		if not MathUtil.IsFiniteNumber(n) then
			return defaultVal
		end
		local v = n :: number
		if floorInt then
			v = math.floor(v)
		end
		return math.clamp(v, minVal, maxVal)
	end

	data.Accessibility.UiScale = sanitizeFiniteClamp(data.Accessibility.UiScale, 1.0, 0.85, 1.30, false)

	-- Sanitize audio volume settings strictly against NaN/Inf/out-of-range corruption
	data.Settings.SfxVolume = sanitizeFiniteClamp(data.Settings.SfxVolume, 0.85, 0, 1, false)
	data.Settings.MusicVolume = sanitizeFiniteClamp(data.Settings.MusicVolume, 0.65, 0, 1, false)
	data.Settings.UiVolume = sanitizeFiniteClamp(data.Settings.UiVolume, 0.80, 0, 1, false)
	data.Settings.EnvVolume = sanitizeFiniteClamp(data.Settings.EnvVolume, 0.70, 0, 1, false)

	-- Clamp upgrade levels strictly to valid finite integer bounds (guards against NaN/Inf!)
	data.Upgrades.SlotsLevel = sanitizeFiniteClamp(data.Upgrades.SlotsLevel, 1, 1, 9, true)
	data.Upgrades.ShieldLevel = sanitizeFiniteClamp(data.Upgrades.ShieldLevel, 1, 1, 8, true)
	data.Upgrades.GateLevel = sanitizeFiniteClamp(data.Upgrades.GateLevel, 1, 1, 8, true)
	data.Upgrades.VaultLevel = sanitizeFiniteClamp(data.Upgrades.VaultLevel, 1, 1, 10, true)
	data.Upgrades.FloorLevel = sanitizeFiniteClamp(data.Upgrades.FloorLevel, 1, 1, 3, true)
	data.Upgrades.SpeedLevel = sanitizeFiniteClamp(data.Upgrades.SpeedLevel, 1, 1, 8, true)

	data.SchemaVersion = Constants.DATA_SCHEMA_VERSION
	return data
end

function DataService.GenerateUniqueId(prefix: string?): string
	guidCounter += 1
	local ok, guid = pcall(function()
		return HttpService:GenerateGUID(false)
	end)
	local tag = if ok
			and type(guid) == "string"
			and #guid >= 8
		then string.sub(guid, 1, 12)
		else `{os.time()}_{guidCounter}_{math.random(100000, 999999)}`
	return `{prefix or "uid"}_{guidCounter}_{tag}`
end

function DataService.Init(forceMemoryMode: boolean?)
	serverSessionTag = DataService.GenerateUniqueId("srv")
	if forceMemoryMode == true then
		useMemoryFallback = true
		profileStoreInstance = nil
		return
	end

	-- v2.0.0-rc3: Unpublished local .rbxlx / Studio files (PlaceId == 0) cannot access live DataStores.
	-- Switch immediately to instant, zero-latency session-locked local Studio mock storage so F5 playtesting
	-- works offline with zero DataStore probe delay or API-access errors.
	local okStudioCheck, isUnpublishedStudio = pcall(function()
		local placeId = (game :: any).PlaceId
		return RunService:IsStudio() and (type(placeId) ~= "number" or placeId <= 0)
	end)
	if okStudioCheck and isUnpublishedStudio == true then
		useMemoryFallback = true
		profileStoreInstance = nil
		print(
			"[DataService] Unpublished Studio place (PlaceId=0) — using instant local session-locked mock storage (no DataStore API needed for F5 testing)."
		)
		return
	end

	local vendorFolder = script.Parent.Parent:FindFirstChild("Vendor")
	local psModule = if vendorFolder then vendorFolder:FindFirstChild("ProfileStore") else nil
	if psModule and psModule:IsA("ModuleScript") then
		local ok, modOrErr = pcall(require, psModule)
		if ok and type(modOrErr) == "table" and type(modOrErr.New) == "function" then
			local targetStoreName = DataService.ResolveDataStoreName()
			local createOk, storeOrErr = pcall(function()
				return modOrErr.New(targetStoreName, DataService.CreateDefaultProfile())
			end)
			if createOk and storeOrErr then
				profileStoreInstance = storeOrErr
				useMemoryFallback = false
				if RunService:IsStudio() then
					print(
						`[DataService] Initialized with ProfileStore Studio-isolated store '{targetStoreName}'.`
					)
				else
					print(
						`[DataService] Initialized with live ProfileStore session locking ('{targetStoreName}').`
					)
				end
				return
			else
				local isLiveProd = (not RunService:IsStudio())
					and type((game :: any).PlaceId) == "number"
					and (game :: any).PlaceId > 0
				if isLiveProd then
					AuditLogService.Record(
						"DATA",
						"CRITICAL",
						"LIVE_PROFILESTORE_INIT_FAILED",
						0,
						tostring(storeOrErr)
					)
					warn(
						`[DataService][CRITICAL] ProfileStore.New FAILED on live PlaceId={(game :: any).PlaceId} — refusing silent memory overwrite; inspect DataStore API quota/health! Error: {tostring(
							storeOrErr
						)}`
					)
				else
					warn(
						`[DataService] ProfileStore.New failed, using session-locked memory fallback: {tostring(
							storeOrErr
						)}`
					)
				end
			end
		else
			warn(`[DataService] Failed to load ProfileStore vendor module: {tostring(modOrErr)}`)
		end
	end

	useMemoryFallback = true
	warn("[DataService] Running in session-locked in-memory fallback mode (no live DataStore persistence).")
end

function DataService.GetBackendMode(): string
	if useMemoryFallback or profileStoreInstance == nil then
		return "LocalStudioMock"
	end
	return "ProfileStore"
end

function DataService.IsUsingMemoryFallback(): boolean
	return useMemoryFallback
end

local emergencySnapshots: { [number]: { SavedAt: number, Reason: string?, Data: Types.PlayerProfileData } } =
	{}
local failedSaveLog: { { Time: number, UserId: number, Reason: string, Recovered: boolean } } = {}
local sessionEpochs: { [number]: number } = {}
local faultInjectMode: string? = nil -- nil | "THROTTLE" | "TIMEOUT" | "UNAVAILABLE"

--- Separates Roblox Studio test saves from live Production saves so QA never pollutes real players!
function DataService.ResolveDataStoreName(isStudioOverride: boolean?): string
	local isStudio = if isStudioOverride ~= nil
		then isStudioOverride
		else (pcall(function()
			return RunService:IsStudio()
		end) and RunService:IsStudio())
	if isStudio then
		return Constants.DATASTORE_STUDIO_NAME
	end
	return Constants.DATASTORE_NAME
end

local function recordFailedSave(userId: number, reason: string)
	table.insert(failedSaveLog, {
		Time = os.time(),
		UserId = userId,
		Reason = reason,
		Recovered = false,
	})
	if #failedSaveLog > 200 then
		table.remove(failedSaveLog, 1)
	end
end

function DataService.ResetMemoryBackendForTesting()
	table.clear(activeProfiles)
	table.clear(memoryBackend)
	table.clear(emergencySnapshots)
	table.clear(failedSaveLog)
	table.clear(sessionEpochs)
	faultInjectMode = nil
	guidCounter = 0
	serverSessionTag = DataService.GenerateUniqueId("srv")
end

-- Allows unit tests to simulate another server holding a session lock
function DataService.SetMemoryLockForTesting(userId: number, foreignServerTag: string?, seedData: any?)
	local key = `Player_{userId}`
	local entry = memoryBackend[key]
	if not entry then
		entry = {
			Data = seedData or DataService.CreateDefaultProfile(),
			LockOwner = foreignServerTag,
			SavedAt = os.time(),
		}
		memoryBackend[key] = entry
	else
		entry.LockOwner = foreignServerTag
		if seedData ~= nil then
			entry.Data = seedData
		end
	end
end

local function loadWithMemoryBackend(
	userId: number,
	maxRetries: number,
	stealLock: boolean
): (ProfileHandle?, string?)
	local key = `Player_{userId}`
	local attempt = 0
	while attempt < maxRetries do
		attempt += 1
		local record = memoryBackend[key]
		if record and record.LockOwner ~= nil and record.LockOwner ~= serverSessionTag then
			if stealLock and attempt >= maxRetries then
				-- Graceful lock handoff after retrying
				record.LockOwner = serverSessionTag
			else
				-- Simulate brief backoff wait during conflict resolution
				if attempt < maxRetries then
					task.wait(0.01)
				end
				continue
			end
		end

		if not record then
			record = {
				Data = DataService.CreateDefaultProfile(),
				LockOwner = serverSessionTag,
				SavedAt = os.time(),
			}
			memoryBackend[key] = record
		else
			record.LockOwner = serverSessionTag
		end

		local workingCopy = deepCopy(record.Data)
		local migrated = DataService.MigrateData(workingCopy)
		SecurityService.AuditAndDeduplicatePlayerCreatures(userId, migrated.Creatures :: any)

		local isActive = true
		local mySessionId = DataService.GenerateUniqueId("sess")

		local handle: ProfileHandle = {
			Data = migrated,
			UserId = userId,
			IsMock = true,
			SessionId = mySessionId,
			IsActive = function(self: ProfileHandle): boolean
				local currentRec = memoryBackend[key]
				return isActive
					and activeProfiles[userId] == self
					and currentRec ~= nil
					and currentRec.LockOwner == serverSessionTag
			end,
			Save = function(self: ProfileHandle): boolean
				if not self:IsActive() then
					return false
				end
				if not BudgetTracker.TryConsume("DataStoreWrite", 1, true) then
					AuditLogService.Record("DATA", "WARN", "SAVE_BUDGET_SKIP", userId, "soft cap")
					return false
				end
				local ok = dsBreaker:Execute(function()
					if faultInjectSaveFail then
						error("Injected DataStore save failure")
					end
					memoryBackend[key] = {
						Data = deepCopy(self.Data),
						LockOwner = serverSessionTag,
						SavedAt = os.time(),
					}
					return true
				end)
				if not ok then
					recordFailedSave(userId, faultInjectMode or "breaker/fault")
					AuditLogService.Record("DATA", "WARN", "SAVE_FAILED", userId, "breaker/fault")
				end
				return ok
			end,
			EndSession = function(self: ProfileHandle)
				if not isActive then
					return
				end
				self.Data.Stats.LastLogoutTime = os.time()
				memoryBackend[key] = {
					Data = deepCopy(self.Data),
					LockOwner = nil,
					SavedAt = os.time(),
				}
				isActive = false
				if activeProfiles[userId] == self then
					activeProfiles[userId] = nil
				end
			end,
			_raw = nil,
		}

		activeProfiles[userId] = handle
		return handle, nil
	end

	return nil, "Session locked by another server"
end

function DataService.LoadPlayerProfile(
	player: Player,
	onSessionLost: (() -> ())?,
	forceStealOnTest: boolean?
): (ProfileHandle?, string?)
	local userId = player.UserId
	if activeProfiles[userId] and activeProfiles[userId]:IsActive() then
		return activeProfiles[userId], nil
	end

	if useMemoryFallback or profileStoreInstance == nil then
		if faultInjectLoadFail then
			dsBreaker:RecordFailure()
			AuditLogService.Record("DATA", "WARN", "LOAD_FAULT_INJECTED", userId, "")
			return nil, "Injected DataStore load failure"
		end
		local steal = if forceStealOnTest ~= nil then forceStealOnTest else true
		return loadWithMemoryBackend(userId, 3, steal)
	end

	local key = `Player_{userId}`
	local maxAttempts = 3
	local rawProfile: any = nil
	local lastErr: string = "Unknown load failure"

	for attempt = 1, maxAttempts do
		local ok, res = pcall(function()
			return profileStoreInstance:StartSessionAsync(key, {
				Cancel = function()
					return player.Parent == nil
				end,
			})
		end)
		if ok and res ~= nil then
			rawProfile = res
			break
		end
		lastErr = if ok then "ProfileStore returned nil (session lock or shutdown)" else tostring(res)
		warn(`[DataService] Load attempt {attempt}/{maxAttempts} failed for {userId}: {lastErr}`)
		if attempt < maxAttempts then
			task.wait(0.75 * (2 ^ (attempt - 1))) -- Exponential backoff
		end
	end

	if not rawProfile then
		-- In Roblox Studio without API services enabled, seamlessly fall back to mock session
		if RunService:IsStudio() then
			warn(
				`[DataService] Falling back to local Studio mock profile for UserId={userId}. Enable Studio Access to API Services for real saves.`
			)
			return loadWithMemoryBackend(userId, 2, true)
		end
		return nil, lastErr
	end

	rawProfile:AddUserId(userId) -- GDPR compliance helper
	rawProfile:Reconcile()
	rawProfile.Data = DataService.MigrateData(rawProfile.Data)
	SecurityService.AuditAndDeduplicatePlayerCreatures(userId, rawProfile.Data.Creatures :: any)

	local handle: ProfileHandle = {
		Data = rawProfile.Data,
		UserId = userId,
		IsMock = rawProfile.is_mock == true,
		SessionId = DataService.GenerateUniqueId("ps"),
		IsActive = function(): boolean
			return rawProfile:IsActive() == true
		end,
		Save = function(): boolean
			if not rawProfile:IsActive() then
				return false
			end
			local okSave, errSave = pcall(function()
				rawProfile:Save()
			end)
			if not okSave then
				warn(`[DataService] Save error for {userId}: {tostring(errSave)}`)
			end
			return okSave
		end,
		EndSession = function()
			rawProfile.Data.Stats.LastLogoutTime = os.time()
			pcall(function()
				rawProfile:EndSession()
			end)
			activeProfiles[userId] = nil
		end,
		_raw = rawProfile,
	}

	rawProfile.OnSessionEnd:Connect(function()
		activeProfiles[userId] = nil
		if onSessionLost then
			onSessionLost()
		elseif player.Parent ~= nil then
			player:Kick("Your save session was transferred to another server. Please rejoin.")
		end
	end)

	if player.Parent == nil then
		handle:EndSession()
		return nil, "Player disconnected before profile load completed"
	end

	activeProfiles[userId] = handle
	return handle, nil
end

function DataService.GetProfile(userId: number): ProfileHandle?
	local handle = activeProfiles[userId]
	if handle and handle:IsActive() then
		return handle
	end
	return nil
end

function DataService.GetData(userId: number): Types.PlayerProfileData?
	local handle = DataService.GetProfile(userId)
	return if handle then handle.Data else nil
end

function DataService.ReleasePlayerProfile(userId: number)
	local handle = activeProfiles[userId]
	if handle then
		handle:EndSession()
	end
	SecurityService.ReleasePlayerUids(userId)
end

function DataService.SaveAllActive(): number
	local saved = 0
	for _, handle in pairs(activeProfiles) do
		if handle:IsActive() and handle:Save() then
			saved += 1
		end
	end
	return saved
end

function DataService.IsProductionDataStoreHealthy(): boolean
	local okStudio, isStudio = pcall(function()
		return RunService:IsStudio()
	end)
	local placeId = (game :: any).PlaceId
	local isLiveProd = okStudio and not isStudio and type(placeId) == "number" and placeId > 0
	if not isLiveProd then
		return true
	end
	return (not useMemoryFallback) and (profileStoreInstance ~= nil)
end

function DataService.FlushAllOnShutdown(budgetSeconds: number?): (number, number)
	local handles: { ProfileHandle } = {}
	for _, h in pairs(activeProfiles) do
		table.insert(handles, h)
	end
	local total = #handles
	if total == 0 then
		return 0, 0
	end
	local completed = 0
	-- Fan out EndSession concurrently so 8 players save well within Roblox's hard 30s BindToClose budget!
	if useMemoryFallback then
		for _, h in ipairs(handles) do
			local ok = pcall(function()
				h:EndSession()
			end)
			if ok then
				completed += 1
			end
		end
		return completed, total
	end

	local remaining = total
	for _, h in ipairs(handles) do
		task.spawn(function()
			local ok = pcall(function()
				h:EndSession()
			end)
			if ok then
				completed += 1
			end
			remaining -= 1
		end)
	end
	local cap = math.clamp(budgetSeconds or 25, 1, 28)
	local deadline = os.clock() + cap
	while remaining > 0 and os.clock() < deadline do
		task.wait(0.05)
	end
	if remaining > 0 then
		warn(
			`[DataService] BindToClose flush hit {cap}s budget with {remaining}/{total} profiles still flushing.`
		)
	end
	return completed, total
end

function DataService.HasProcessedReceipt(data: Types.PlayerProfileData, purchaseId: string): boolean
	for _, id in ipairs(data.ProcessedReceipts) do
		if id == purchaseId then
			return true
		end
	end
	return false
end

function DataService.RecordProcessedReceipt(data: Types.PlayerProfileData, purchaseId: string)
	if DataService.HasProcessedReceipt(data, purchaseId) then
		return
	end
	table.insert(data.ProcessedReceipts, purchaseId)
	while #data.ProcessedReceipts > Constants.MAX_PROCESSED_RECEIPTS do
		table.remove(data.ProcessedReceipts, 1)
	end
end

--- v2.4.0-rc1: Atomic rollback helper when profile:Save() fails inside ProcessReceipt.
--- Prevents a failed DataStore write from falsely blocking Roblox's automatic retry!
function DataService.UnrecordProcessedReceipt(data: Types.PlayerProfileData, purchaseId: string)
	for i = #data.ProcessedReceipts, 1, -1 do
		if data.ProcessedReceipts[i] == purchaseId then
			table.remove(data.ProcessedReceipts, i)
		end
	end
	if type(data.PurchaseHistory) == "table" then
		for i = #data.PurchaseHistory, 1, -1 do
			local row = data.PurchaseHistory[i]
			if row and row.ReceiptId == purchaseId then
				table.remove(data.PurchaseHistory, i)
			end
		end
	end
end

function DataService.RecordPurchaseHistory(
	data: Types.PlayerProfileData,
	receiptId: string,
	productKey: string,
	robuxSpent: number
)
	if type(data.PurchaseHistory) ~= "table" then
		data.PurchaseHistory = {}
	end
	table.insert(data.PurchaseHistory, {
		ReceiptId = receiptId,
		ProductKey = productKey,
		RobuxSpent = math.max(0, math.floor(robuxSpent)),
		GrantedAt = os.time(),
	})
	while #data.PurchaseHistory > Constants.MAX_PURCHASE_HISTORY do
		table.remove(data.PurchaseHistory, 1)
	end
end

local MAX_EMERGENCY_SNAPSHOTS = 128

--- Emergency local snapshot buffer for DataStore outage graceful degradation (bounded per userId & total count).
-- emergencySnapshots declared at top of module scope for ResetMemoryBackendForTesting()
function DataService.CaptureEmergencySnapshot(userId: number, reason: string?): boolean
	local handle = activeProfiles[userId]
	if not handle then
		return false
	end
	if not emergencySnapshots[userId] then
		local count = 0
		local oldestUid: number? = nil
		local oldestAt = math.huge
		for uid, entry in pairs(emergencySnapshots) do
			count += 1
			if entry.SavedAt < oldestAt then
				oldestAt = entry.SavedAt
				oldestUid = uid
			end
		end
		if count >= MAX_EMERGENCY_SNAPSHOTS and oldestUid ~= nil then
			emergencySnapshots[oldestUid] = nil
		end
	end
	emergencySnapshots[userId] = {
		SavedAt = os.time(),
		Reason = reason or "outage_recovery",
		Data = deepCopy(handle.Data),
	}
	AuditLogService.Record(
		"DATA",
		"INFO",
		"EMERGENCY_SNAPSHOT_CAPTURED",
		userId,
		reason or "outage recovery buffer"
	)
	return true
end

function DataService.GetEmergencySnapshot(userId: number): { SavedAt: number, Data: Types.PlayerProfileData }?
	return emergencySnapshots[userId]
end

function DataService.ClearEmergencySnapshot(userId: number)
	emergencySnapshots[userId] = nil
end

--- Attempts to recover failed saves when the DataStore circuit breaker closes again.
function DataService.RetryEmergencySnapshots(): (number, number)
	local recovered = 0
	local remaining = 0
	for uid, snap in pairs(emergencySnapshots) do
		local handle = activeProfiles[uid]
		if handle and handle:IsActive() then
			if handle:Save() then
				emergencySnapshots[uid] = nil
				recovered += 1
			else
				remaining += 1
			end
		elseif useMemoryFallback then
			local key = `Player_{uid}`
			if not faultInjectSaveFail then
				memoryBackend[key] = {
					Data = deepCopy(snap.Data),
					LockOwner = nil,
					SavedAt = os.time(),
				}
				emergencySnapshots[uid] = nil
				recovered += 1
			else
				remaining += 1
			end
		else
			remaining += 1
		end
	end
	return recovered, remaining
end

--- Fault-injection toggle for chaos / resilience tests (only active on memory backend).
function DataService.SetFaultInjectionForTesting(failLoad: boolean, failSave: boolean)
	faultInjectLoadFail = failLoad == true
	faultInjectSaveFail = failSave == true
end

function DataService.GetBreakerMetrics()
	return dsBreaker:GetMetrics()
end

function DataService.ResetBreakerForTesting()
	dsBreaker:Reset()
	faultInjectLoadFail = false
	faultInjectSaveFail = false
	faultInjectMode = nil
end

--- Extended failure simulator ("THROTTLE" | "TIMEOUT" | "UNAVAILABLE" | nil) for disaster-recovery testing.
function DataService.SetFailureModeForTesting(mode: string?)
	faultInjectMode = mode
	if mode == "UNAVAILABLE" or mode == "TIMEOUT" then
		faultInjectLoadFail = true
		faultInjectSaveFail = true
	elseif mode == "THROTTLE" then
		faultInjectSaveFail = true
		faultInjectLoadFail = false
	else
		faultInjectLoadFail = false
		faultInjectSaveFail = false
	end
end

function DataService.GetFailureMode(): string?
	return faultInjectMode
end

--- Records a failed save into the bounded diagnostic buffer (used for ops dashboards & recovery).
function DataService.RecordFailedSaveDiagnostic(userId: number, reason: string)
	recordFailedSave(userId, reason)
end

function DataService.GetFailedSaveLog(): { { Time: number, UserId: number, Reason: string, Recovered: boolean } }
	return failedSaveLog
end

function DataService.GetFailedSaveCount(): number
	local n = 0
	for _, entry in ipairs(failedSaveLog) do
		if not entry.Recovered then
			n += 1
		end
	end
	return n
end

function DataService.GetEmergencySnapshotCount(): number
	local n = 0
	for _ in pairs(emergencySnapshots) do
		n += 1
	end
	return n
end

--- Deterministic FNV-1a-style integrity checksum across core progression fields (detects silent corruption!).
function DataService.ComputeProfileChecksum(data: any): string
	if type(data) ~= "table" then
		return "INVALID"
	end
	local payload = table.concat({
		tostring(math.floor(tonumber(data.SchemaVersion) or 0)),
		tostring(math.floor(tonumber(data.Energy) or 0)),
		tostring(math.floor(tonumber(data.Shards) or 0)),
		tostring(math.floor(tonumber(data.CosmeticPrisms) or 0)),
		tostring(math.floor(tonumber(data.VaultEnergy) or 0)),
		tostring(math.floor(tonumber(data.Prestige) or 0)),
		tostring(if type(data.Creatures) == "table" then #data.Creatures else -1),
	}, "|")
	local hash = 2166136261
	for i = 1, #payload do
		hash = bit32.bxor(hash, string.byte(payload, i))
		hash = (hash * 16777619) % 4294967296
	end
	return string.format("%08x", hash)
end

--- Validates a profile table for corruption (NaN, ±Inf, negative balances, missing subtables) and repairs safely.
function DataService.ValidateAndRepairProfile(raw: any): (boolean, { string }, Types.PlayerProfileData)
	local issues: { string } = {}
	if type(raw) ~= "table" then
		table.insert(issues, "Root profile was not a table; reconstructed defaults safely.")
		return false, issues, DataService.CreateDefaultProfile()
	end
	local copy: any = deepCopy(raw)
	local numericFields = { "Energy", "Shards", "CosmeticPrisms", "VaultEnergy", "Prestige" }
	for _, field in ipairs(numericFields) do
		local v = copy[field]
		if type(v) ~= "number" or v ~= v or v == math.huge or v == -math.huge then
			table.insert(issues, `Corrupt non-finite field '{field}' reset to 0.`)
			copy[field] = 0
		elseif v < 0 then
			table.insert(issues, `Negative field '{field}' clamped to 0.`)
			copy[field] = 0
		elseif v > Constants.MAX_CURRENCY_BALANCE then
			table.insert(issues, `Overflow field '{field}' clamped to ceiling.`)
			copy[field] = Constants.MAX_CURRENCY_BALANCE
		end
	end
	local prestigeVal = copy.Prestige
	if type(prestigeVal) == "number" and (prestigeVal > 1000 or prestigeVal ~= math.floor(prestigeVal)) then
		table.insert(issues, "Out-of-range or fractional Prestige normalized.")
		copy.Prestige = math.clamp(math.floor(prestigeVal), 0, 1000)
	end
	if type(copy.Creatures) ~= "table" then
		table.insert(issues, "Missing/invalid Creatures table repaired.")
		copy.Creatures = {}
	end
	if type(copy.Upgrades) ~= "table" then
		table.insert(issues, "Missing/invalid Upgrades table repaired.")
		copy.Upgrades = DataService.CreateDefaultProfile().Upgrades
	end
	if type(copy.Stats) ~= "table" then
		table.insert(issues, "Missing/invalid Stats table repaired.")
		copy.Stats = DataService.CreateDefaultProfile().Stats
	end
	if type(copy.SchemaVersion) ~= "number" or copy.SchemaVersion < 1 then
		table.insert(issues, "Missing/invalid SchemaVersion normalized.")
		copy.SchemaVersion = Constants.DATA_SCHEMA_VERSION
	end
	if type(copy.Settings) == "table" then
		local defaults = { SfxVolume = 0.8, MusicVolume = 0.65, UiVolume = 0.80, EnvVolume = 0.70 }
		for k, defVal in pairs(defaults) do
			local sv = copy.Settings[k]
			if sv ~= nil then
				if type(sv) ~= "number" or sv ~= sv or sv == math.huge or sv == -math.huge then
					table.insert(issues, `Invalid audio setting '{k}' reset to default.`)
					copy.Settings[k] = defVal
				else
					copy.Settings[k] = math.clamp(sv, 0, 1)
				end
			end
		end
	end
	return #issues == 0, issues, copy :: Types.PlayerProfileData
end

--- Stale-session fencing: increments monotonic epoch on each load & validates active writer ownership.
function DataService.BumpSessionEpoch(userId: number): number
	local nextEpoch = (sessionEpochs[userId] or 0) + 1
	sessionEpochs[userId] = nextEpoch
	return nextEpoch
end

function DataService.GetSessionEpoch(userId: number): number
	return sessionEpochs[userId] or 0
end

function DataService.IsSessionFencedValid(userId: number, sessionId: string): boolean
	local handle = activeProfiles[userId]
	if not handle or not handle:IsActive() then
		return false
	end
	return handle.SessionId == sessionId
end

--- Saves only if the provided sessionId still owns the live session lock (blocks stale overwrites!).
function DataService.FencedSave(userId: number, expectedSessionId: string): (boolean, string?)
	if not DataService.IsSessionFencedValid(userId, expectedSessionId) then
		AuditLogService.Record("DATA", "WARN", "STALE_SESSION_WRITE_BLOCKED", userId, expectedSessionId)
		return false, "Stale session fenced — write rejected to protect newer session"
	end
	local handle = activeProfiles[userId]
	if not handle then
		return false, "No active profile"
	end
	local ok = handle:Save()
	if not ok then
		recordFailedSave(userId, faultInjectMode or "SAVE_FAILED")
		return false, `Save failed ({faultInjectMode or "SAVE_FAILED"})`
	end
	return true, nil
end

export type ProfileBackupSnapshot = {
	UserId: number,
	SchemaVersion: number,
	CreatedAt: number,
	Checksum: string,
	StoreNamespace: string,
	Data: Types.PlayerProfileData,
}

--- Exports a checksum-verified snapshot of an active or memory-stored profile for rollback/recovery.
function DataService.CreateBackupSnapshot(userId: number): (ProfileBackupSnapshot?, string?)
	local data = DataService.GetData(userId)
	if not data then
		local rec = memoryBackend[`Player_{userId}`]
		if rec and type(rec.Data) == "table" then
			data = rec.Data
		end
	end
	if not data then
		return nil, "Profile not found for backup"
	end
	local cloned = deepCopy(data)
	return {
		UserId = userId,
		SchemaVersion = tonumber(cloned.SchemaVersion) or Constants.DATA_SCHEMA_VERSION,
		CreatedAt = os.time(),
		Checksum = DataService.ComputeProfileChecksum(cloned),
		StoreNamespace = DataService.ResolveDataStoreName(),
		Data = cloned,
	},
		nil
end

--- Restores a backup snapshot ONLY if its integrity checksum matches and data passes corruption checks!
function DataService.RestoreBackupSnapshot(userId: number, snapshot: ProfileBackupSnapshot): (boolean, string)
	if type(snapshot) ~= "table" or snapshot.UserId ~= userId or type(snapshot.Data) ~= "table" then
		return false, "Invalid backup snapshot or UserId mismatch"
	end
	local computed = DataService.ComputeProfileChecksum(snapshot.Data)
	if computed ~= snapshot.Checksum then
		AuditLogService.Record(
			"DATA",
			"CRITICAL",
			"BACKUP_CHECKSUM_MISMATCH",
			userId,
			`expected={snapshot.Checksum} got={computed}`
		)
		return false, "Backup checksum mismatch — restore aborted to prevent corruption!"
	end
	local isClean, issues, repaired = DataService.ValidateAndRepairProfile(snapshot.Data)
	local handle = activeProfiles[userId]
	if handle and handle:IsActive() then
		handle.Data = deepCopy(repaired)
	end
	memoryBackend[`Player_{userId}`] = {
		Data = deepCopy(repaired),
		LockOwner = if handle and handle:IsActive() then serverSessionTag else nil,
		SavedAt = os.time(),
	}
	AuditLogService.Record(
		"DATA",
		"INFO",
		"BACKUP_RESTORED",
		userId,
		`checksum={computed} clean={tostring(isClean)} repairs={#issues}`
	)
	return true, `Backup restored safely (checksum {computed}).`
end

--- Inspects whether a player's persisted memory record remained untouched after a transient load failure.
function DataService.HasPersistedMemoryRecord(userId: number): boolean
	return memoryBackend[`Player_{userId}`] ~= nil
end

function DataService.PeekPersistedMemoryEnergyForTesting(userId: number): number?
	local rec = memoryBackend[`Player_{userId}`]
	if rec and type(rec.Data) == "table" then
		return tonumber(rec.Data.Energy)
	end
	return nil
end

--- GDPR / Right-to-be-Forgotten (RTBF) erasure hook for compliance deletion requests.
function DataService.ErasePlayerDataRTBF(userId: number): (boolean, string)
	if type(userId) ~= "number" or userId <= 0 then
		return false, "Invalid userId"
	end
	DataService.ReleasePlayerProfile(userId)
	local key = `Player_{math.floor(userId)}`
	if useMemoryFallback or profileStoreInstance == nil then
		memoryBackend[key] = nil
		AuditLogService.Record("DATA", "WARN", "GDPR_RTBF_ERASED", userId, `key={key} backend=memory`)
		return true, `Erased {key} from memory store.`
	end
	local ok, err = pcall(function()
		if type(profileStoreInstance.RemoveAsync) == "function" then
			profileStoreInstance:RemoveAsync(key)
		end
	end)
	if ok then
		AuditLogService.Record("DATA", "WARN", "GDPR_RTBF_ERASED", userId, `key={key} backend=ProfileStore`)
		return true, `Erased {key} from ProfileStore.`
	end
	return false, tostring(err)
end

function DataService.StartAutoSaveLoop()
	task.spawn(function()
		-- Initial random stagger avoids fleet-wide synchronized save storms at 100K-1M CCU!
		task.wait(math.random() * Constants.AUTOSAVE_JITTER_MAX)
		while true do
			local jitter = math.random() * Constants.AUTOSAVE_JITTER_MAX
			task.wait(Constants.AUTOSAVE_INTERVAL + jitter)
			DataService.SaveAllActive()
		end
	end)
end

return DataService
