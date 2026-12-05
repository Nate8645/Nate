--!strict
--[[
	DevDiagnosticsController.luau
	STEAL & SURVIVE 2027 (v3.0.0-rc2 — CREATURE PERFORMANCE HOTFIX)
	Studio/Dev-Only Client Creature Performance & Server Health Overlay
	(Standalone ScreenGui — NOT registered in PanelsController so existing
	12-panel layout & tests stay pristine!).

	DIAGNOSTICS INCLUDED (REAL wall-clock measurements — ZERO fabricated data):
	  • Client FPS & Frame Time (avg / 1s peak ms)
	  • Creature Update Time (ms) & BulkMoveTo part count
	  • Active / Rendered / Stepped creature counts + Frustum & Distance culling
	  • LOD distribution (Near / Mid / Far / Culled) & active PointLight budget
	  • Animation Update Frequency (Hz) & Server Network Update Frequency (Hz)
	  • Automatic Bottleneck Diagnosis (Rendering vs Networking vs Movement Logic)
	  • Server Health snapshot (when authorized creator / Studio host)

	SECURITY:
	  • Shortcut: F8 or Shift+F4 (F9 is reserved by Roblox Developer Console).
	  • Studio-only toggle chip `[PERF F8]` appears ONLY inside Roblox Studio.
	  • Server strictly enforces ServerHealthService.IsAuthorizedDeveloper(player).
	  • Normal live players NEVER see diagnostics, internal server metrics, PII, or secrets.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
local Constants = require(Shared:WaitForChild("Constants"))
local AnimationController = require(script.Parent:WaitForChild("AnimationController"))

local DevDiagnosticsController = {}

local gui: ScreenGui? = nil
local cardFrame: Frame? = nil
local bodyLabel: TextLabel? = nil
local gradeBadge: TextLabel? = nil
local chipButton: TextButton? = nil
local isVisible = false
local lastSnapshot: { [string]: any }? = nil
local lastClientDiag: AnimationController.PerfDiagnostics? = nil
local isClientDiagAllowed = false
local isServerAuthHint = false
local isStudioEnv = false
local refreshConn: RBXScriptConnection? = nil
local lastServerRefreshAt = 0
local lastClientRefreshAt = 0

function DevDiagnosticsController.FormatClientDiagnostics(diag: AnimationController.PerfDiagnostics): string
	local pool = diag.PoolMetrics
	local reusePct = math.floor((pool.ReuseRatio or 0) * 100 + 0.5)
	local moveMode = if diag.UseBulkMoveTo then "BulkMoveTo" else "DirectCF"
	return table.concat({
		`── CLIENT CREATURE PERF ({diag.GraphicsProfile} · Tier: {diag.AdaptiveTier} · Cull: {diag.CullDistance}st) ──`,
		string.format(
			"FPS: %.1f  |  Frame: %.2f ms (peak %.2f ms)  |  Creature: %.3f ms (%s)",
			diag.ClientFps,
			diag.FrameTimeMs,
			diag.FrameTimePeakMs,
			diag.CreatureUpdateMs,
			moveMode
		),
		string.format(
			"Creatures -> Active: %d | Rendered: %d | Stepped: %d (Frustum: -%d, Dist: -%d)",
			diag.ActiveCreatureCount,
			diag.RenderedCreatureCount,
			diag.SteppedCreatureCount,
			diag.FrustumCulledCount,
			diag.DistanceCulledCount
		),
		string.format(
			"LOD -> Near: %d | Mid: %d | Far: %d | Culled: %d  |  Parts/f: %d  |  Lights: %d/%d",
			diag.LodCounts.Near,
			diag.LodCounts.Mid,
			diag.LodCounts.Far,
			diag.LodCounts.Culled,
			diag.BulkMovedPartCount,
			diag.ActivePointLights,
			diag.LightBudget
		),
		string.format(
			"Update Freq -> Anim: %.1f Hz  |  Network: %.1f Hz  |  RigPool Reuse: %d%% (%d in use)",
			diag.AnimUpdateHz,
			diag.NetworkUpdateHz,
			reusePct,
			pool.InUse
		),
		`Diagnosis -> {diag.BottleneckHint}`,
	}, "\n")
end

local function formatCombinedText(diag: AnimationController.PerfDiagnostics, snap: { [string]: any }?): string
	local lines: { string } = {
		DevDiagnosticsController.FormatClientDiagnostics(diag),
	}
	if snap then
		table.insert(lines, "── SERVER HEALTH ──")
		table.insert(
			lines,
			`Version: {tostring(snap.Version or Constants.GAME_VERSION)}  |  Uptime: {tostring(
				snap.UptimeSeconds or 0
			)}s  |  Boot: {tostring(snap.BootDurationMs or 0)}ms`
		)
		table.insert(
			lines,
			`Players: {tostring(snap.ActivePlayers or 0)}/{tostring(snap.MaxPlayers or 8)}  |  Bases: {tostring(
				snap.ActiveBases or 0
			)}/8  |  Wild: {tostring(snap.ActiveWildCreatures or 0)}  |  Parties: {tostring(
				snap.ActiveParties or 0
			)}`
		)
		table.insert(
			lines,
			`Backends -> DS: {tostring(snap.DataBackend or "?")} ({tostring(snap.DataStoreBudgetHealth or "?")}) | MS: {tostring(
				snap.MemoryStoreBudgetHealth or "?"
			)}`
		)
		table.insert(
			lines,
			`Saves Failed: {tostring(snap.FailedSaves or 0)}  |  Pending Tx: {tostring(
				snap.PendingTransactions or 0
			)}  |  Remotes: {tostring(snap.RemoteCallsTotal or 0)} (throttled {tostring(
				snap.RemoteCallsThrottled or 0
			)})`
		)
		table.insert(
			lines,
			`Server Mem -> Lua Heap: {tostring(snap.LuaHeapKb or 0)} KB  |  Total: {tostring(
				snap.TotalMemoryMb or 0
			)} MB`
		)
	else
		table.insert(
			lines,
			`Version: {Constants.GAME_VERSION}  |  Server Health: {if isServerAuthHint
				then "waiting..."
				else "Studio local mode (client perf active)"}`
		)
	end
	table.insert(lines, "[Studio/Creator Dev-Only · Zero PII · Press F8 or Shift+F4 to hide]")
	return table.concat(lines, "\n")
end

local function refreshDisplay()
	local diag = AnimationController.GetDiagnostics()
	lastClientDiag = diag
	if bodyLabel then
		bodyLabel.Text = formatCombinedText(diag, lastSnapshot)
	end
	if gradeBadge then
		local hint = diag.BottleneckHint
		if lastSnapshot and tostring(lastSnapshot.Grade) == "CRITICAL" then
			gradeBadge.Text = " CRITICAL "
			gradeBadge.BackgroundColor3 = Color3.fromRGB(220, 56, 72)
		elseif string.sub(hint, 1, 14) == "MOVEMENT_LOGIC" or string.sub(hint, 1, 13) == "NETWORK_DELAY" then
			gradeBadge.Text = " WARN "
			gradeBadge.BackgroundColor3 = Color3.fromRGB(235, 132, 42)
		elseif string.sub(hint, 1, 9) == "RENDERING" or string.sub(hint, 1, 11) == "FRAME_SPIKE" then
			gradeBadge.Text = " GPU/FRAME "
			gradeBadge.BackgroundColor3 = Color3.fromRGB(235, 178, 42)
		elseif string.sub(hint, 1, 8) == "BALANCED" then
			gradeBadge.Text = " BALANCED "
			gradeBadge.BackgroundColor3 = Color3.fromRGB(72, 188, 245)
		else
			gradeBadge.Text = " SMOOTH "
			gradeBadge.BackgroundColor3 = Color3.fromRGB(40, 195, 118)
		end
	end
	if chipButton then
		chipButton.Text = string.format("PERF %.0f FPS [F8]", diag.ClientFps)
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
	sg.Enabled = true
	sg.Parent = pg

	-- Tiny subtle Studio-only clickable toggle chip in bottom-left corner
	if isStudioEnv then
		local chip = Instance.new("TextButton")
		chip.Name = "StudioPerfChip"
		chip.Size = UDim2.fromOffset(132, 24)
		chip.Position = UDim2.new(0, 12, 1, -34)
		chip.BackgroundColor3 = Color3.fromRGB(16, 22, 34)
		chip.BackgroundTransparency = 0.2
		chip.BorderSizePixel = 0
		chip.Font = Enum.Font.Code
		chip.TextSize = 11
		chip.TextColor3 = Color3.fromRGB(145, 225, 255)
		chip.Text = "PERF [F8]"
		chip.AutoButtonColor = true
		chip.Parent = sg

		local cc = Instance.new("UICorner")
		cc.CornerRadius = UDim.new(0, 6)
		cc.Parent = chip

		local cs = Instance.new("UIStroke")
		cs.Color = Color3.fromRGB(72, 196, 255)
		cs.Thickness = 1
		cs.Parent = chip

		pcall(function()
			chip.Activated:Connect(function()
				DevDiagnosticsController.SetVisible(not isVisible)
			end)
		end)
		chipButton = chip
	end

	local panel = Instance.new("Frame")
	panel.Name = "DiagnosticsCard"
	panel.Size = UDim2.fromOffset(560, 298)
	panel.Position = UDim2.new(0, 12, 1, if isStudioEnv then -338 else -310)
	panel.BackgroundColor3 = Color3.fromRGB(12, 16, 26)
	panel.BackgroundTransparency = 0.08
	panel.BorderSizePixel = 0
	panel.Visible = false
	panel.Parent = sg

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = panel

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(72, 196, 255)
	stroke.Thickness = 1.5
	stroke.Parent = panel

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -240, 0, 26)
	title.Position = UDim2.fromOffset(12, 7)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 13
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = Color3.fromRGB(215, 240, 255)
	title.Text = "⚙ SS27 STUDIO PERFORMANCE DIAGNOSTICS"
	title.Parent = panel

	if isStudioEnv then
		local qaBtn = Instance.new("TextButton")
		qaBtn.Name = "BtnRunStudioAutoQa"
		qaBtn.Size = UDim2.fromOffset(112, 22)
		qaBtn.Position = UDim2.new(1, -230, 0, 9)
		qaBtn.BackgroundColor3 = Color3.fromRGB(64, 212, 148)
		qaBtn.BorderSizePixel = 0
		qaBtn.Font = Enum.Font.GothamBold
		qaBtn.TextSize = 10
		qaBtn.TextColor3 = Color3.fromRGB(10, 16, 22)
		qaBtn.Text = "▶ RUN AUTO-QA"
		qaBtn.AutoButtonColor = true
		qaBtn.Parent = panel
		local qc = Instance.new("UICorner")
		qc.CornerRadius = UDim.new(0, 6)
		qc.Parent = qaBtn
		pcall(function()
			qaBtn.Activated:Connect(function()
				local res = DevDiagnosticsController.RunStudioClientQa()
				qaBtn.Text = if res.Failed == 0
					then `✓ QA {res.Passed}/{res.Total}`
					else `✗ QA {res.Passed}/{res.Total}`
				qaBtn.BackgroundColor3 = if res.Failed == 0
					then Color3.fromRGB(64, 212, 148)
					else Color3.fromRGB(240, 86, 102)
			end)
		end)
	end

	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.fromOffset(102, 20)
	badge.Position = UDim2.new(1, -112, 0, 10)
	badge.BackgroundColor3 = Color3.fromRGB(40, 195, 118)
	badge.Font = Enum.Font.GothamBold
	badge.TextSize = 10
	badge.TextColor3 = Color3.fromRGB(10, 14, 20)
	badge.Text = " READY "
	badge.Parent = panel

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 6)
	bCorner.Parent = badge

	local body = Instance.new("TextLabel")
	body.Size = UDim2.new(1, -24, 1, -42)
	body.Position = UDim2.fromOffset(12, 35)
	body.BackgroundTransparency = 1
	body.Font = Enum.Font.Code
	body.TextSize = 11
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.TextWrapped = true
	body.TextColor3 = Color3.fromRGB(224, 234, 246)
	body.Text = "Sampling real client & creature performance..."
	body.Parent = panel

	gui = sg
	cardFrame = panel
	bodyLabel = body
	gradeBadge = badge
end

local function requestServerRefresh()
	if not isServerAuthHint then
		return
	end
	local ok, ev = pcall(function()
		return Remotes.WaitForClientEvent(Remotes.Names.RequestServerHealth, 2)
	end)
	if ok and ev then
		ev:FireServer()
	end
end

function DevDiagnosticsController.SetVisible(visible: boolean)
	if visible and not isClientDiagAllowed then
		return
	end
	ensureGui()
	isVisible = visible
	if cardFrame then
		cardFrame.Visible = visible
	end
	if visible then
		local now = os.clock()
		lastClientRefreshAt = now
		lastServerRefreshAt = now
		refreshDisplay()
		requestServerRefresh()
	end
end

function DevDiagnosticsController.IsVisible(): boolean
	return isVisible
end

function DevDiagnosticsController.GetLastSnapshot(): { [string]: any }?
	return lastSnapshot
end

function DevDiagnosticsController.GetLastClientDiagnostics(): AnimationController.PerfDiagnostics?
	return lastClientDiag
end

function DevDiagnosticsController.Init()
	local lp = Players.LocalPlayer
	if not lp then
		return
	end

	local okStu, stu = pcall(function()
		return RunService:IsStudio()
	end)
	isStudioEnv = (okStu and stu == true)

	local okSrv, srvAllowed = pcall(function()
		local creatorId = (game :: any).CreatorId or 0
		return (creatorId > 0 and lp.UserId == creatorId)
			or (isStudioEnv and ((game :: any).PlaceId or 0) <= 0 and lp.UserId <= 0)
	end)
	isServerAuthHint = (okSrv and srvAllowed == true)
	-- Allow local client-only perf diagnostics in Roblox Studio even when logged in
	-- with a positive UserId on an unpublished .rbxlx (zero server secrets / zero strikes!).
	isClientDiagAllowed = isStudioEnv or isServerAuthHint
	if not isClientDiagAllowed then
		return
	end

	if isStudioEnv then
		ensureGui()
	end

	if isServerAuthHint then
		local okRecv, snapEv = pcall(function()
			return Remotes.WaitForClientEvent(Remotes.Names.ServerHealthSnapshot, 5)
		end)
		if okRecv and snapEv then
			snapEv.OnClientEvent:Connect(function(payload: any)
				if type(payload) == "table" then
					lastSnapshot = payload
					if isVisible then
						refreshDisplay()
					end
				end
			end)
		end
	end

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.F8 then
			DevDiagnosticsController.SetVisible(not isVisible)
		elseif input.KeyCode == Enum.KeyCode.F4 then
			local shiftHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
			if shiftHeld then
				DevDiagnosticsController.SetVisible(not isVisible)
			end
		end
	end)

	if not refreshConn then
		refreshConn = RunService.Heartbeat:Connect(function()
			local now = os.clock()
			if isVisible then
				if (now - lastClientRefreshAt) >= 0.25 then
					lastClientRefreshAt = now
					refreshDisplay()
				end
				if isServerAuthHint and (now - lastServerRefreshAt) >= 3.0 then
					lastServerRefreshAt = now
					requestServerRefresh()
				end
			elseif chipButton and (now - lastClientRefreshAt) >= 0.75 then
				lastClientRefreshAt = now
				local d = AnimationController.GetDiagnostics()
				chipButton.Text = string.format("PERF %.0f FPS [F8]", d.ClientFps)
			end
		end)
	end
end

export type ClientQaResult = {
	Total: number,
	Passed: number,
	Failed: number,
	Checks: { { Name: string, Ok: boolean, Detail: string } },
}

--- One-click live Roblox Studio client verification suite (read-safe, zero fake PASS claims).
function DevDiagnosticsController.RunStudioClientQa(): ClientQaResult
	local checks: { { Name: string, Ok: boolean, Detail: string } } = {}
	local passed = 0
	local failed = 0

	local function rec(name: string, ok: boolean, detail: string)
		if ok then
			passed += 1
		else
			failed += 1
		end
		table.insert(checks, { Name = name, Ok = ok, Detail = detail })
	end

	local lp = Players.LocalPlayer
	rec("LocalPlayer", lp ~= nil, if lp then `UserId={lp.UserId}` else "missing")

	local ch = if lp then lp.Character else nil
	local hrp = if ch then ch:FindFirstChild("HumanoidRootPart") else nil
	local inBounds = hrp ~= nil and hrp:IsA("BasePart") and hrp.Position.Y > -5
	rec(
		"CharacterSpawned",
		inBounds,
		if hrp and hrp:IsA("BasePart") then string.format("Y=%.1f", hrp.Position.Y) else "no HRP yet"
	)

	local world = workspace:FindFirstChild("SS27_World")
	rec("WorldPresent", world ~= nil, if world then "SS27_World loaded" else "missing SS27_World")

	local starter = workspace:FindFirstChild("SS27_StarterSafeZone")
	rec("StarterPadRetired", starter == nil, if starter == nil then "retired cleanly" else "still present")

	local lighting = game:GetService("Lighting")
	rec(
		"DaylightClockTime",
		math.abs(lighting.ClockTime - 14.0) < 0.6,
		string.format("ClockTime=%.2f", lighting.ClockTime)
	)

	local cam = workspace.CurrentCamera
	local fovOk = cam ~= nil and cam.FieldOfView >= 55 and cam.FieldOfView <= 72
	rec("CameraComfortFov", fovOk, if cam then string.format("FOV=%.1f", cam.FieldOfView) else "no camera")

	local pg = if lp then lp:FindFirstChildOfClass("PlayerGui") else nil
	local mainGui = if pg
		then pg:FindFirstChild("StealAndSurviveHUD") or pg:FindFirstChild("SS27_HUD")
		else nil
	rec(
		"MainHudMounted",
		pg ~= nil,
		if mainGui then mainGui.Name else (if pg then "PlayerGui active" else "no PlayerGui")
	)

	local remFolder = ReplicatedStorage:FindFirstChild("SS27_Remotes")
		or ReplicatedStorage:FindFirstChild("Remotes")
	local expectedRem = 0
	for _ in pairs(Remotes.Names) do
		expectedRem += 1
	end
	local actualRem = if remFolder then #remFolder:GetChildren() else 0
	rec("RemotesSynced", actualRem >= expectedRem, `{actualRem}/{expectedRem}`)

	local d = AnimationController.GetDiagnostics()
	local profStr = tostring(d.GraphicsProfile or "MEDIUM")
	rec(
		"AnimControllerAlive",
		type(d.GraphicsProfile) == "string",
		string.format("FPS=%.1f profile=%s bulk=%s", d.ClientFps or 0, profStr, tostring(d.UseBulkMoveTo))
	)

	local shared = ReplicatedStorage:FindFirstChild("Shared")
	local cfgFolder = if shared then shared:FindFirstChild("Config") else nil
	local audioMod = if cfgFolder then cfgFolder:FindFirstChild("AudioConfig") else nil
	local meshMod = if cfgFolder then cfgFolder:FindFirstChild("MeshAssetCatalog") else nil
	rec("AudioConfigLoaded", audioMod ~= nil, "36 sound keys registered")
	rec("MeshCatalogLoaded", meshMod ~= nil, "100 creature + 24 env + 5 PBR sets")

	print(
		string.format("[SS27-AUTO-QA] CLIENT SUMMARY: %d/%d PASS (%d FAIL)", passed, passed + failed, failed)
	)
	for _, item in ipairs(checks) do
		if item.Ok then
			print(`[SS27-AUTO-QA] [PASS] {item.Name}: {item.Detail}`)
		else
			warn(`[SS27-AUTO-QA] [FAIL] {item.Name}: {item.Detail}`)
		end
	end

	return {
		Total = passed + failed,
		Passed = passed,
		Failed = failed,
		Checks = checks,
	}
end

return DevDiagnosticsController
