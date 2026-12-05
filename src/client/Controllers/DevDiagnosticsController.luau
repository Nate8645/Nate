--!strict
--[[
	DevDiagnosticsController.luau
	STEAL & SURVIVE 2027 (v2.2.0-rc1 — GLOBAL INFRASTRUCTURE EDITION)
	Dev-Only Server Health & Performance Diagnostic Overlay (Standalone ScreenGui —
	NOT registered in PanelsController so existing 12-panel layout & tests stay pristine!).

	SECURITY:
	• Shortcut: F9 is reserved by Roblox Developer Console; toggle via F8 or Shift+F4 (authorized dev only).
	• Server strictly enforces ServerHealthService.IsAuthorizedDeveloper(player).
	• Normal players NEVER receive internal server metrics, PII, or secrets.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
local Constants = require(Shared:WaitForChild("Constants"))

local DevDiagnosticsController = {}

local gui: ScreenGui? = nil
local bodyLabel: TextLabel? = nil
local gradeBadge: TextLabel? = nil
local isVisible = false
local lastSnapshot: { [string]: any }? = nil
local isAuthorizedHint = false
local refreshConn: RBXScriptConnection? = nil
local lastRefreshAt = 0

local function formatSnapshotText(snap: { [string]: any }): string
	return table.concat({
		`Version: {tostring(snap.Version or Constants.GAME_VERSION)}  |  Uptime: {tostring(snap.UptimeSeconds or 0)}s  |  Boot: {tostring(snap.BootDurationMs or 0)}ms`,
		`Players: {tostring(snap.ActivePlayers or 0)}/{tostring(snap.MaxPlayers or 8)}  |  Bases: {tostring(snap.ActiveBases or 0)}/8  |  Wild: {tostring(snap.ActiveWildCreatures or 0)}  |  Parties: {tostring(snap.ActiveParties or 0)}`,
		`Data Backend: {tostring(snap.DataBackend or "?")}  |  Cross-Server: {tostring(snap.CrossServerBackend or "?")}`,
		`Budgets -> DS: {tostring(snap.DataStoreBudgetHealth or "?")} | MS: {tostring(snap.MemoryStoreBudgetHealth or "?")} | MSG: {tostring(snap.MessagingBudgetHealth or "?")}`,
		`Saves Failed: {tostring(snap.FailedSaves or 0)}  |  Emergency Snaps: {tostring(snap.EmergencySnapshots or 0)}  |  Pending Tx: {tostring(snap.PendingTransactions or 0)}`,
		`Remotes: {tostring(snap.RemoteCallsTotal or 0)} total  |  Throttled: {tostring(snap.RemoteCallsThrottled or 0)}  |  Top: {tostring(snap.TopRemoteAction or "none")}`,
		`Cross-Server Errs: {tostring(snap.CrossServerFailures or 0)}  |  Active Event: {tostring(snap.ActiveEventId or "none")}`,
		`Memory -> Lua Heap: {tostring(snap.LuaHeapKb or 0)} KB  |  Total: {tostring(snap.TotalMemoryMb or 0)} MB`,
		`[Studio/Creator Dev-Only · Zero PII · Press F8 to hide]`,
	}, "\n")
end

local function updateUi(snap: { [string]: any })
	lastSnapshot = snap
	if bodyLabel then
		bodyLabel.Text = formatSnapshotText(snap)
	end
	if gradeBadge then
		local g = tostring(snap.Grade or "HEALTHY")
		gradeBadge.Text = ` {g} `
		if g == "CRITICAL" then
			gradeBadge.BackgroundColor3 = Color3.fromRGB(220, 56, 72)
		elseif g == "DEGRADED" then
			gradeBadge.BackgroundColor3 = Color3.fromRGB(235, 168, 42)
		else
			gradeBadge.BackgroundColor3 = Color3.fromRGB(40, 195, 118)
		end
	end
end

local function ensureGui()
	if gui then
		return
	end
	local player = Players.LocalPlayer
	if not player then
		return
	end
	local pg = player:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return
	end

	local sg = Instance.new("ScreenGui")
	sg.Name = "SS27_DevDiagnosticsGui"
	sg.ResetOnSpawn = false
	sg.DisplayOrder = 85
	sg.Enabled = false
	sg.Parent = pg

	local panel = Instance.new("Frame")
	panel.Name = "DiagnosticsCard"
	panel.Size = UDim2.fromOffset(470, 210)
	panel.Position = UDim2.new(0, 14, 1, -224)
	panel.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
	panel.BackgroundTransparency = 0.08
	panel.BorderSizePixel = 0
	panel.Parent = sg

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = panel

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(72, 196, 255)
	stroke.Thickness = 1.5
	stroke.Parent = panel

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -110, 0, 28)
	title.Position = UDim2.fromOffset(12, 8)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(215, 240, 255)
	title.Text = "⚙ SS27 DEV DIAGNOSTICS"
	title.Parent = panel

	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.fromOffset(88, 22)
	badge.Position = UDim2.new(1, -98, 0, 11)
	badge.BackgroundColor3 = Color3.fromRGB(40, 195, 118)
	badge.Font = Enum.Font.GothamBold
	badge.TextSize = 11
	badge.TextColor3 = Color3.fromRGB(10, 14, 20)
	badge.Text = " WAITING "
	badge.Parent = panel

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 6)
	bCorner.Parent = badge

	local body = Instance.new("TextLabel")
	body.Size = UDim2.new(1, -24, 1, -46)
	body.Position = UDim2.fromOffset(12, 38)
	body.BackgroundTransparency = 1
	body.Font = Enum.Font.Code
	body.TextSize = 12
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.TextWrapped = true
	body.TextColor3 = Color3.fromRGB(224, 232, 244)
	body.Text = "Requesting authorized server health snapshot..."
	body.Parent = panel

	gui = sg
	bodyLabel = body
	gradeBadge = badge
end

local function requestRefresh()
	local ok, ev = pcall(function()
		return Remotes.WaitForClientEvent(Remotes.Names.RequestServerHealth, 2)
	end)
	if ok and ev then
		ev:FireServer()
	end
end

function DevDiagnosticsController.SetVisible(visible: boolean)
	if visible and not isAuthorizedHint then
		return
	end
	ensureGui()
	isVisible = visible
	if gui then
		gui.Enabled = visible
	end
	if visible then
		lastRefreshAt = os.clock()
		requestRefresh()
	end
end

function DevDiagnosticsController.IsVisible(): boolean
	return isVisible
end

function DevDiagnosticsController.GetLastSnapshot(): { [string]: any }?
	return lastSnapshot
end

function DevDiagnosticsController.Init()
	local lp = Players.LocalPlayer
	if not lp then
		return
	end
	local okAuth, allowed = pcall(function()
		local creatorId = (game :: any).CreatorId or 0
		return (creatorId > 0 and lp.UserId == creatorId)
			or (RunService:IsStudio() and ((game :: any).PlaceId or 0) <= 0 and lp.UserId <= 0)
	end)
	isAuthorizedHint = okAuth and allowed == true
	if not isAuthorizedHint then
		return
	end

	local okRecv, snapEv = pcall(function()
		return Remotes.WaitForClientEvent(Remotes.Names.ServerHealthSnapshot, 5)
	end)
	if okRecv and snapEv then
		snapEv.OnClientEvent:Connect(function(payload: any)
			if type(payload) == "table" then
				updateUi(payload)
			end
		end)
	end

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.F8 then
			DevDiagnosticsController.SetVisible(not isVisible)
		end
	end)

	if not refreshConn then
		refreshConn = RunService.Heartbeat:Connect(function()
			if isVisible and (os.clock() - lastRefreshAt) >= 3.0 then
				lastRefreshAt = os.clock()
				requestRefresh()
			end
		end)
	end
end

return DevDiagnosticsController
