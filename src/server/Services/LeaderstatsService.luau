--!strict
--[[
	LeaderstatsService.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — In-Server Leaderboard & Sharded/Jittered
	OrderedDataStore Global Snapshots (Million-Player Throttling Safe).

	Protections added in v2.0.0-rc1:
	  • Random startup & per-tick jitter (prevents fleet-wide synchronized OrderedDataStore spikes)
	  • BudgetTracker enforcement (`DataStoreOrderedWrite`: 30 + 5*players / min)
	  • CircuitBreaker protection (graceful skip when DataStore is degraded)
	  • Delta-dirty skip (only writes when a player's score actually increased!)
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))
local Resilience = require(Shared:WaitForChild("Util"):WaitForChild("Resilience"))
local BudgetTracker = require(Shared:WaitForChild("Util"):WaitForChild("BudgetTracker"))
local DataService = require(script.Parent:WaitForChild("DataService"))

local LeaderstatsService = {}

local energyOrderedStore: OrderedDataStore? = nil
local lastSyncedScore: { [number]: number } = {}
local lbBreaker = Resilience.CreateCircuitBreaker({
	Name = "OrderedDataStore_LB",
	FailureThreshold = 4,
	CooldownSeconds = 45,
	HalfOpenSuccesses = 2,
})

function LeaderstatsService.Init()
	if not RunService:IsStudio() then
		local ok, store = pcall(function()
			return DataStoreService:GetOrderedDataStore(Constants.LEADERBOARD_STORE_ENERGY)
		end)
		if ok then
			energyOrderedStore = store
		end
	end
end

function LeaderstatsService.SetupPlayer(player: Player)
	local existing = player:FindFirstChild("leaderstats")
	if existing then
		existing:Destroy()
	end

	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"

	local energy = Instance.new("StringValue")
	energy.Name = "Energy"
	energy.Value = "0"
	energy.Parent = folder

	local creatures = Instance.new("IntValue")
	creatures.Name = "Codex"
	creatures.Value = 0
	creatures.Parent = folder

	local prestige = Instance.new("IntValue")
	prestige.Name = "Prestige"
	prestige.Value = 0
	prestige.Parent = folder

	local raids = Instance.new("IntValue")
	raids.Name = "Raids"
	raids.Value = 0
	raids.Parent = folder

	folder.Parent = player
	LeaderstatsService.UpdatePlayer(player)
end

function LeaderstatsService.UpdatePlayer(player: Player)
	local data = DataService.GetData(player.UserId)
	local folder = player:FindFirstChild("leaderstats")
	if not data or not folder then
		return
	end

	local energyVal = folder:FindFirstChild("Energy")
	if energyVal and energyVal:IsA("StringValue") then
		energyVal.Value = MathUtil.FormatCompact(data.Energy)
	end

	local codexCount = 0
	for _, discovered in pairs(data.Codex) do
		if discovered then
			codexCount += 1
		end
	end
	local codexVal = folder:FindFirstChild("Codex")
	if codexVal and codexVal:IsA("IntValue") then
		codexVal.Value = codexCount
	end

	local prestigeVal = folder:FindFirstChild("Prestige")
	if prestigeVal and prestigeVal:IsA("IntValue") then
		prestigeVal.Value = data.Prestige
	end

	local raidsVal = folder:FindFirstChild("Raids")
	if raidsVal and raidsVal:IsA("IntValue") then
		raidsVal.Value = data.Stats.TotalRaidsWon
	end
end

function LeaderstatsService.CleanupPlayer(userId: number)
	lastSyncedScore[userId] = nil
end

function LeaderstatsService.SyncDirtyPlayersOnce(): (number, number)
	if not energyOrderedStore then
		return 0, 0
	end
	local written = 0
	local skipped = 0
	for _, player in ipairs(Players:GetPlayers()) do
		local data = DataService.GetData(player.UserId)
		if data and data.Stats.TotalEnergyEarned > 0 then
			local score = math.min(math.floor(data.Stats.TotalEnergyEarned), 9_000_000_000_000)
			if lastSyncedScore[player.UserId] == score then
				skipped += 1
			elseif not BudgetTracker.TryConsume("OrderedWrite", 1, false) then
				skipped += 1
				break
			else
				local ok = lbBreaker:Execute(function()
					(energyOrderedStore :: OrderedDataStore):SetAsync(`u_{player.UserId}`, score)
					return true
				end)
				if ok then
					lastSyncedScore[player.UserId] = score
					written += 1
				else
					skipped += 1
				end
			end
		end
	end
	return written, skipped
end

function LeaderstatsService.GetBreakerMetrics()
	return lbBreaker:GetMetrics()
end

function LeaderstatsService.StartGlobalSyncLoop()
	task.spawn(function()
		-- Initial random spread avoids synchronized fleet write storms after rolling updates
		task.wait(math.random() * Constants.LEADERBOARD_SYNC_JITTER_MAX)
		while true do
			local jitter = math.random() * Constants.LEADERBOARD_SYNC_JITTER_MAX
			task.wait(Constants.LEADERBOARD_SYNC_INTERVAL + jitter)
			LeaderstatsService.SyncDirtyPlayersOnce()
		end
	end)
end

return LeaderstatsService
