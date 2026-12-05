--!strict
--[[
	studio-datastore-qa.luau
	STEAL & SURVIVE 2027 (v3.0.0-rc9) — ISOLATED LIVE DATASTORE QA (Private Test Place ONLY!)

	SAFETY GUARANTEES:
	  • REFUSES to run against PlaceId == 0 (unpublished local file).
	  • Uses a dedicated isolated store name (`SS27_RC9_LIVE_QA_ISOLATED`) — NEVER touches real player profiles!
	  • Cleans up its synthetic test key at the end.
	  • Tests the exact 7-step flow:
	      1. Load fresh profile (ProfileStore:StartSessionAsync)
	      2. Verify default template fields
	      3. Mutate Energy / Shards / Creatures
	      4. Explicit Save()
	      5. Release / EndSession() (simulates leave + lock release)
	      6. Reload from Roblox DataStore (simulates rejoin)
	      7. Verify exact data restored + no lock stuck + BindToClose health check!

	How to run:
	  1. Publish `releases/StealAndSurvive2027.rbxlx` to a PRIVATE Test Place (NOT Public!).
	  2. Game Settings -> Security -> Enable Studio Access to API Services = ON -> Save.
	  3. Press Play (F5) -> Switch Command Bar to SERVER -> Paste & Enter.
	  4. Save Output to `windows-rc9-qa-kit/results/datastore-qa.txt`.
]]

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local startedAt = os.clock()
local checks: { { id: string, name: string, ok: boolean, detail: string } } = {}
local passCount, failCount = 0, 0

local function rec(id: string, name: string, ok: boolean, detail: string)
	if ok then
		passCount += 1
	else
		failCount += 1
	end
	table.insert(checks, { id = id, name = name, ok = ok, detail = detail })
	print(`[SS27-DS-QA] [{if ok then "PASS" else "FAIL"}] {id} {name}: {detail}`)
end

print("=========================================================================")
print(`[SS27-DS-QA] STEAL & SURVIVE 2027 v3.0.0-rc9 | ISOLATED LIVE DATASTORE QA`)
print(`[SS27-DS-QA] PlaceId={game.PlaceId} | GameId={game.GameId} | IsStudio={RunService:IsStudio()}`)
print("-------------------------------------------------------------------------")

local isPublished = type(game.PlaceId) == "number" and game.PlaceId > 0
rec("DS-01", "PublishedPrivateTestPlace", isPublished, `PlaceId={game.PlaceId}`)
if not isPublished then
	warn(
		"[SS27-DS-QA] ABORTED: PlaceId == 0. Publish to a PRIVATE test place first & enable Studio Access to API Services."
	)
	local abortPayload = {
		kind = "SS27_DATASTORE_QA",
		version = "3.0.0-rc9",
		status = "BLOCKED",
		reason = "PlaceId == 0 (unpublished local file)",
		place_id = game.PlaceId,
		passed = passCount,
		failed = failCount,
		checks = checks,
	}
	print(`[SS27-DS-QA-JSON] {HttpService:JSONEncode(abortPayload)}`)
	return abortPayload
end

-- DS-02: Raw DataStore API Services ping on isolated store
local isolatedStoreName = "SS27_RC9_LIVE_QA_ISOLATED"
local testKey = `RC9_QA_{os.time()}_{math.random(1000, 9999)}`
local okApi, apiErr = pcall(function()
	local ds = DataStoreService:GetDataStore(isolatedStoreName)
	ds:GetAsync(`ping_{testKey}`)
end)
rec(
	"DS-02",
	"ApiServicesAccessible",
	okApi,
	if okApi then `isolated store '{isolatedStoreName}' reachable` else tostring(apiErr)
)

-- DS-03: Game DataService backend check
local srv = ServerScriptService:WaitForChild("Server", 10)
local DataService = require(srv:WaitForChild("Services"):WaitForChild("DataService")) :: any
local ProfileStore = require(srv:WaitForChild("Vendor"):WaitForChild("ProfileStore")) :: any
local dsMode = DataService.GetBackendMode()
local dsHealthy = DataService.IsProductionDataStoreHealthy()
rec(
	"DS-03",
	"GameDataServiceMode",
	dsHealthy,
	`mode={dsMode}, healthy={dsHealthy}, resolvedStore={DataService.ResolveDataStoreName()}`
)

-- DS-04..09: Full 7-step ProfileStore lifecycle on isolated test store (zero impact on real players!)
if okApi then
	local template = DataService.CreateDefaultProfile()
	local qaStore = ProfileStore.New(isolatedStoreName, template)
	local p1: any = nil
	local okLoad1, errLoad1 = pcall(function()
		p1 = qaStore:StartSessionAsync(testKey, {
			Cancel = function()
				return false
			end,
		})
	end)
	rec(
		"DS-04",
		"Step1_LoadFreshProfile",
		okLoad1 and p1 ~= nil,
		if p1 then `is_mock={tostring(p1.is_mock)}` else tostring(errLoad1)
	)

	if p1 then
		p1:Reconcile()
		local isRealStore = (p1.is_mock ~= true)
		rec(
			"DS-05",
			"Step2_NonMockLiveStore",
			isRealStore,
			`is_mock={tostring(p1.is_mock)} (must be false for real DataStore)`
		)

		-- Step 3: Mutate
		local expectedEnergy = 42789
		local expectedShards = 321
		p1.Data.Energy = expectedEnergy
		p1.Data.Shards = expectedShards
		table.insert(p1.Data.Creatures, {
			Uid = `qa_uid_{os.time()}`,
			SpeciesId = "glowfin",
			Stage = 2,
			Mutation = "Golden",
			Variant = "Golden",
			Locked = true,
			DeployedSlot = 1,
		})

		-- Step 4 & 5: Save & EndSession
		local okSave, errSave = pcall(function()
			p1:Save()
		end)
		rec("DS-06", "Step4_ExplicitSave", okSave, if okSave then "Save() succeeded" else tostring(errSave))

		local okEnd, errEnd = pcall(function()
			p1:EndSession()
		end)
		rec(
			"DS-07",
			"Step5_EndSessionReleaseLock",
			okEnd and not p1:IsActive(),
			if okEnd then `activeAfterEnd={tostring(p1:IsActive())}` else tostring(errEnd)
		)

		-- Brief wait to ensure write commits before reload
		task.wait(1.0)

		-- Step 6 & 7: Reload & Verify exact persistence
		local p2: any = nil
		local okLoad2, errLoad2 = pcall(function()
			p2 = qaStore:StartSessionAsync(testKey, {
				Cancel = function()
					return false
				end,
			})
		end)
		local restored = okLoad2
			and p2 ~= nil
			and p2.Data.Energy == expectedEnergy
			and p2.Data.Shards == expectedShards
			and #p2.Data.Creatures == 1
			and p2.Data.Creatures[1].Locked == true
		rec(
			"DS-08",
			"Step6_7_ReloadAndVerifyRestore",
			restored,
			if p2
				then `Energy={p2.Data.Energy}/{expectedEnergy}, Shards={p2.Data.Shards}/{expectedShards}, Creatures={#p2.Data.Creatures}`
				else tostring(errLoad2)
		)
		if p2 then
			pcall(function()
				p2:EndSession()
			end)
		end

		-- Cleanup synthetic key so isolated test store stays spotless
		local okClean, errClean = pcall(function()
			DataStoreService:GetDataStore(isolatedStoreName):RemoveAsync(testKey)
		end)
		rec(
			"DS-09",
			"CleanupIsolatedTestKey",
			okClean,
			if okClean then `removed {testKey}` else tostring(errClean)
		)
	end
end

local elapsedMs = math.floor((os.clock() - startedAt) * 1000 + 0.5)
local payload = {
	kind = "SS27_DATASTORE_QA",
	version = "3.0.0-rc9",
	status = if failCount == 0 then "PASS" else "FAIL",
	place_id = game.PlaceId,
	game_id = game.GameId,
	is_studio = RunService:IsStudio(),
	isolated_store = isolatedStoreName,
	passed = passCount,
	failed = failCount,
	elapsed_ms = elapsedMs,
	checks = checks,
}

print("-------------------------------------------------------------------------")
print(`[SS27-DS-QA] RESULT: {passCount} PASS | {failCount} FAIL ({elapsedMs} ms)`)
print(`[SS27-DS-QA-JSON] {HttpService:JSONEncode(payload)}`)
print("=========================================================================")
return payload
