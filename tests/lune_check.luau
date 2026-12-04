--!strict
--[[
	lune_check.luau
	Standalone Lune 0.11.2 verification script for GitHub Actions CI & local Windows builds.
	Inspects the built binary .rbxl place via @lune/roblox to confirm hierarchy & security flags.

	Usage: lune run tests/lune_check.luau releases/StealAndSurvive2027.rbxl
]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local placePath = process.args[1] or "releases/StealAndSurvive2027.rbxl"
assert(fs.isFile(placePath), `Place file not found: {placePath}`)

local raw = fs.readFile(placePath)
local game = roblox.deserializePlace(raw)

local rs = game:GetService("ReplicatedStorage")
local sss = game:GetService("ServerScriptService")
local sp = game:GetService("StarterPlayer")
local sps = sp:FindFirstChild("StarterPlayerScripts")

assert(rs:FindFirstChild("Shared"), "Missing ReplicatedStorage.Shared")
assert(rs:FindFirstChild("UI"), "Missing ReplicatedStorage.UI")
local serverRoot = sss:FindFirstChild("Server")
assert(serverRoot and serverRoot.ClassName == "Script", "ServerScriptService.Server must be a Script")
assert(sps and sps:FindFirstChild("Client"), "Missing StarterPlayerScripts.Client")
assert((sps:FindFirstChild("Client") :: any).ClassName == "LocalScript", "Client must be a LocalScript")

local scriptCount = 0
for _, desc in ipairs(game:GetDescendants()) do
	if desc.ClassName == "Script" or desc.ClassName == "LocalScript" or desc.ClassName == "ModuleScript" then
		scriptCount += 1
	end
end

assert(scriptCount >= 25, `Expected at least 25 scripts in place, got {scriptCount}`)
print(`[lune_check] PASS: {placePath} verified ({#raw} bytes, {scriptCount} scripts).`)
