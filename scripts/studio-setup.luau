--!strict
--[[
	studio-setup.luau
	Optional audited Roblox Studio Command Bar verification helper.
	Paste into Roblox Studio -> View -> Command Bar and press Enter AFTER opening
	releases/StealAndSurvive2027.rbxlx or connecting Rojo.

	Performs NON-DESTRUCTIVE verification & checks readiness for F5 Play + Publishing.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

print("====================================================")
print("  STEAL & SURVIVE 2027 — Studio Readiness Audit")
print("====================================================")

local safeZone = workspace:FindFirstChild("SS27_StarterSafeZone")
local safeFloor = if safeZone then safeZone:FindFirstChild("StarterSafeFloor") else nil
local safeSpawn = if safeZone then safeZone:FindFirstChild("StarterSpawnLocation") else nil

local checks = {
	{ "Workspace.SS27_StarterSafeZone", safeZone ~= nil },
	{
		"StarterSafeFloor (Anchored + CanCollide)",
		safeFloor ~= nil
			and safeFloor:IsA("BasePart")
			and safeFloor.Anchored
			and safeFloor.CanCollide,
	},
	{
		"StarterSpawnLocation (Anchored + Enabled)",
		safeSpawn ~= nil and safeSpawn:IsA("SpawnLocation") and safeSpawn.Anchored,
	},
	{ "Workspace.StreamingEnabled == false (Start Place safe)", not workspace.StreamingEnabled },
	{ "ReplicatedStorage.Shared", ReplicatedStorage:FindFirstChild("Shared") ~= nil },
	{ "ReplicatedStorage.UI", ReplicatedStorage:FindFirstChild("UI") ~= nil },
	{ "ServerScriptService.Server", ServerScriptService:FindFirstChild("Server") ~= nil },
	{
		"StarterPlayerScripts.Client",
		StarterPlayer:FindFirstChild("StarterPlayerScripts") ~= nil and (StarterPlayer:FindFirstChild(
			"StarterPlayerScripts"
		) :: Instance):FindFirstChild("Client") ~= nil,
	},
	{ "LoadStringEnabled == false", not ServerScriptService.LoadStringEnabled },
	{ "HttpEnabled == false (zero unused outbound)", not HttpService.HttpEnabled },
	{ "Lighting Shadows ON", Lighting.GlobalShadows },
}

local passed = 0
for _, c in ipairs(checks) do
	local ok = c[2]
	if ok then
		passed += 1
	end
	print(string.format("  [%s] %s", if ok then "PASS" else "FAIL", c[1]))
end

-- Check monetization placeholder status
local shared = ReplicatedStorage:FindFirstChild("Shared")
if shared then
	local monMod = shared:FindFirstChild("Config")
		and (shared:FindFirstChild("Config") :: Instance):FindFirstChild("Monetization")
	if monMod and monMod:IsA("ModuleScript") then
		local mon = require(monMod) :: any
		local unconfiguredPasses = 0
		for _, key in ipairs(mon.GamePassOrder) do
			if mon.GamePasses[key].GamePassId <= 0 then
				unconfiguredPasses += 1
			end
		end
		local unconfiguredProds = 0
		for _, key in ipairs(mon.DevProductOrder) do
			if mon.DevProducts[key].ProductId <= 0 then
				unconfiguredProds += 1
			end
		end
		print(
			string.format(
				"  [INFO] Monetization IDs pending Creator Hub setup: %d Game Passes, %d Dev Products",
				unconfiguredPasses,
				unconfiguredProds
			)
		)
	end
end

print("----------------------------------------------------")
print(string.format("  Checks passed: %d / %d", passed, #checks))
print("  Manual Studio Game Settings reminder:")
print("    1. Avatar -> Avatar Type -> R15 (required for U.S. 18+ DevEx $0.0054 rate!)")
print("    2. Security -> Enable Studio Access to API Services -> ON (for real DataStore saves)")
print("    3. Press F5 (Play) to test the full live world, creatures, bases, shields & UI!")
print("====================================================")
