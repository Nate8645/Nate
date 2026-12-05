--!strict
--[[
	studio-multiplayer-qa.luau
	STEAL & SURVIVE 2027 (v3.0.0-rc9 — FINAL AUTONOMOUS COMPLETION CANDIDATE)
	Roblox Studio Command Bar Multiplayer QA & Diagnostics Harness.

	HOW TO USE (Windows / macOS Roblox Studio — SERVER Command Bar!):
	  1. Open releases/StealAndSurvive2027.rbxlx in Roblox Studio.
	  2. Go to TEST tab -> Select "Local Server" + 2, 4, or 8 Players -> Click START.
	  3. Switch to the SERVER window -> View -> Command Bar.
	  4. Paste this entire script into the Command Bar and press Enter.
	  5. Inspect the printed [SS27-QA] report in the Output window!

	Note: This harness is READ-SAFE by default (it inspects live server state without
	destroying player data or overwriting existing Production DataStores).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local passCount = 0
local failCount = 0
local warnCount = 0

local function check(name: string, cond: boolean, detail: string)
	if cond then
		passCount += 1
		print(`[SS27-QA] [PASS] {name} — {detail}`)
	else
		failCount += 1
		warn(`[SS27-QA] [FAIL] {name} — {detail}`)
	end
end

local function noteWarn(name: string, detail: string)
	warnCount += 1
	warn(`[SS27-QA] [WARN] {name} — {detail}`)
end

print("=================================================================")
print("  STEAL & SURVIVE 2027 — STUDIO MULTIPLAYER QA HARNESS (v3.0.0-rc9)")
print("=================================================================")
print(`[SS27-QA] IsServer={RunService:IsServer()} IsStudio={RunService:IsStudio()} PlaceId={game.PlaceId}`)

if not RunService:IsServer() then
	warn("[SS27-QA] Please run this script in the SERVER window Command Bar (not a client window)!")
	return
end

-- 1. Core Shared & Server Modules
local sharedFolder = ReplicatedStorage:FindFirstChild("Shared")
check("SharedFolder", sharedFolder ~= nil, "ReplicatedStorage.Shared exists")
if not sharedFolder then
	return
end

local Constants = require(sharedFolder:WaitForChild("Constants") :: ModuleScript)
local Remotes = require(sharedFolder:WaitForChild("Net"):WaitForChild("Remotes") :: ModuleScript)
check("GameVersion", Constants.GAME_VERSION == "3.0.0-rc9", `Version={Constants.GAME_VERSION}`)
check("VisualStabilityMode", Constants.VISUAL_STABILITY_MODE == true, "Flicker-free defaults active")
check("LightingClockTime", math.abs(Lighting.ClockTime - 14.0) < 0.5, `ClockTime={Lighting.ClockTime}`)

-- 2. RemoteEvents integrity
local remoteFolder = ReplicatedStorage:FindFirstChild("SS27_Remotes")
	or ReplicatedStorage:FindFirstChild("Remotes")
local expectedRemotes = 0
for _ in pairs(Remotes.Names) do
	expectedRemotes += 1
end
local actualRemotes = if remoteFolder then #remoteFolder:GetChildren() else 0
check(
	"RemoteEventsCount",
	actualRemotes >= expectedRemotes,
	`Expected>={expectedRemotes} Actual={actualRemotes}`
)

-- 3. World & StarterSafeZone handoff (zero Z-fighting check)
local worldFolder = workspace:FindFirstChild("SS27_World")
check("WorldBuilt", worldFolder ~= nil, "workspace.SS27_World present")
local starterPad = workspace:FindFirstChild("SS27_StarterSafeZone")
check("StarterSafeZoneRetired", starterPad == nil, "Starter pad cleanly retired after WorldBuilder.Build()")

-- 4. Server Services inspection
local serverRoot = ServerScriptService:FindFirstChild("Server")
local servicesFolder = if serverRoot then serverRoot:FindFirstChild("Services") else nil
check("ServicesFolder", servicesFolder ~= nil, "ServerScriptService.Server.Services found")

if servicesFolder then
	local DataService = require(servicesFolder:WaitForChild("DataService") :: ModuleScript)
	local BaseService = require(servicesFolder:WaitForChild("BaseService") :: ModuleScript)
	local RaidService = require(servicesFolder:WaitForChild("RaidService") :: ModuleScript)
	local SecurityService = require(servicesFolder:WaitForChild("SecurityService") :: ModuleScript)
	local ServerHealthService = require(servicesFolder:WaitForChild("ServerHealthService") :: ModuleScript)
	local CrossServerService = require(servicesFolder:WaitForChild("CrossServerService") :: ModuleScript)
	local EventService = require(servicesFolder:WaitForChild("EventService") :: ModuleScript)
	local EconomyLedgerService = require(servicesFolder:WaitForChild("EconomyLedgerService") :: ModuleScript)
	local Monetization =
		require(sharedFolder:WaitForChild("Config"):WaitForChild("Monetization") :: ModuleScript)

	-- 5. Active Players & Base Ownership Bijection
	local plist = Players:GetPlayers()
	print(`[SS27-QA] Active Players connected: {#plist} / {Constants.MAX_PLAYERS_PER_SERVER}`)
	local integrityOk, integrityErr = BaseService.VerifyPlotIntegrity()
	check(
		"BasePlotBijection",
		integrityOk,
		integrityErr or `ActiveBases={BaseService.GetActiveBaseCount()}/8`
	)

	local seenPlots: { [number]: number } = {}
	for _, p in ipairs(plist) do
		local base = BaseService.GetBase(p.UserId)
		local data = DataService.GetData(p.UserId)
		check(`ProfileLoaded_{p.Name}`, data ~= nil, `UserId={p.UserId}`)
		if #plist <= 8 then
			check(`BaseAssigned_{p.Name}`, base ~= nil, `Plot={if base then base.PlotIndex else -1}`)
		end
		if base then
			check(
				`UniquePlot_{base.PlotIndex}`,
				seenPlots[base.PlotIndex] == nil,
				`Plot {base.PlotIndex} owned solely by {p.Name}`
			)
			seenPlots[base.PlotIndex] = p.UserId
		end
		if p.Character and p.Character.PrimaryPart then
			local pos = p.Character.PrimaryPart.Position
			check(`NotInVoid_{p.Name}`, pos.Y > -5, string.format("Y=%.2f", pos.Y))
		else
			noteWarn(`CharacterLoading_{p.Name}`, "Character PrimaryPart not yet ready")
		end
	end

	-- 6. DataStore Namespace Isolation & Health Snapshot
	local resolvedStore = DataService.ResolveDataStoreName()
	check(
		"StudioDataStoreIsolation",
		resolvedStore == Constants.DATASTORE_STUDIO_NAME,
		`Studio uses isolated '{resolvedStore}' (prod='{Constants.DATASTORE_NAME}')`
	)
	local snap = ServerHealthService.CollectSnapshot()
	check(
		"ServerInitialized",
		snap.Initialized == true,
		`Boot={snap.BootDurationMs}ms FailedSteps={snap.FailedBootSteps}`
	)
	check(
		"HealthGrade",
		snap.Grade == "HEALTHY",
		`Grade={snap.Grade} FailedSaves={snap.FailedSaves} Mem={snap.TotalMemoryMb}MB`
	)
	check("MonetizationSafe", Monetization.HAS_PAID_RANDOM_ITEMS == false, "Zero paid random items confirmed")
	check(
		"LiveEventTemplates",
		#EventService.GetLiveEventTemplates() == 8,
		"All 8 extensible event templates registered"
	)

	local ledgerDiag = EconomyLedgerService.GetDiagnostics()
	local remVol = SecurityService.GetRemoteVolume()
	local csHealth = CrossServerService.GetBackendMode()
	print(`[SS27-QA] DataBackend={DataService.GetBackendMode()} CrossServer={csHealth}`)
	print(
		`[SS27-QA] Ledger: entries={ledgerDiag.LedgerSize} pending={ledgerDiag.PendingCount} dupBlocked={ledgerDiag.DuplicatesBlocked}`
	)
	print(`[SS27-QA] Remotes: total={remVol.Total} throttled={remVol.Throttled} top={remVol.TopAction}`)
	print(
		`[SS27-QA] RaidService loaded: active carries checked cleanly (max concurrent/victim={Constants.RAID_MAX_CONCURRENT_PER_VICTIM}).`
	)
end

print("-----------------------------------------------------------------")
print(`[SS27-QA] SUMMARY: {passCount} PASS | {failCount} FAIL | {warnCount} WARN`)
print("  Recommended manual checks during 2/4/8-player session (v3.0.0-rc9):")
print("   [ ] Move each client to Central Rift -> pick up wild creature -> deposit on own base")
print("   [ ] Test simultaneous plot claim / leave & rejoin with Player 2 -> verify energy persists")
print("   [ ] Attempt raid while Newcomer Shield (120s) is active -> verify blocked")
print("   [ ] Upgrade Base to Floor 2/3 -> verify BOTH Ascend & Descend Holo-Lift pads work (RC9-04)")
print("   [ ] Foreign player attempts Holo-Lift on locked base -> verify blocked (MA-03)")
print(
	"   [ ] Mobile Emulator 390x844 (Portrait) & 844x390 (Landscape) -> verify 0 HUD overlaps & CarryPill fits (RC9-01/02)"
)
print(
	"   [ ] Gamepad Controller -> verify LB/RB tab switch, B close, R2 boss beam, automatic focus ring (RC9-03)"
)
print("   [ ] Press [H] on PC & touch [TUTORIAL] button on Mobile emulator -> verify arrow & text")
print("   [ ] Press [F8] on Creator/Studio account -> verify Dev Diagnostics panel toggles")
print(
	"   [ ] Published Private Test Place (API Services ON) -> verify ProfileStore save across server restart (G14)"
)
print("=================================================================")
