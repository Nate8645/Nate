--!strict
--[[
	InputController.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc2) — Unified PC Keyboard, Mobile Touch & FULL Gamepad Controller input!
	  • Keyboard: Q Dash, F Shield, B Home TP, C Collect Vault, 1–9/0 Panels, Esc Close
	  • Gamepad:  L2/B Dash (or B closes open panel!), Y Shield, X Collect Vault,
	              L1/R1 Cycle all 11 Navigation Tabs, DPadDown Home TP, DPadUp Worlds,
	              DPadLeft Inventory, DPadRight Crafting, Automatic Glyph Hints!
	  • Touch:    Thumb-friendly 58px quick-action cluster (MinTouchSize >= 48px)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local UI = ReplicatedStorage:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Components = require(UI:WaitForChild("Components"))

export type InputActions = {
	OnDash: () -> (),
	OnTeleportHome: () -> (),
	OnActivateShield: () -> (),
	OnCollectVault: () -> (),
	OnTogglePanel: (panelName: string) -> (),
	OnToggleTutorial: (() -> ())?,
	IsTutorialOpen: (() -> boolean)?,
	OnCyclePanel: ((delta: number) -> ())?,
	IsPanelOpen: (() -> boolean)?,
	OnCloseModal: (() -> boolean)?,
	OnAttackBoss: (() -> ())?,
}

local PANEL_HOTKEYS: { [any]: string } = {
	[Enum.KeyCode.One] = "Base",
	[Enum.KeyCode.Two] = "Inventory",
	[Enum.KeyCode.Three] = "Codex",
	[Enum.KeyCode.Four] = "Fusion",
	[Enum.KeyCode.Five] = "Crafting",
	[Enum.KeyCode.Six] = "Clans",
	[Enum.KeyCode.Seven] = "Worlds",
	[Enum.KeyCode.Eight] = "Quests",
	[Enum.KeyCode.Nine] = "Shop",
	[Enum.KeyCode.Zero] = "Accessibility",
	[Enum.KeyCode.P] = "Pvp",
}

local InputController = {}

local lastScheme = "Keyboard"

function InputController.GetActiveScheme(): string
	return lastScheme
end

function InputController.GetPanelHotkeyCount(): number
	local n = 0
	for _ in pairs(PANEL_HOTKEYS) do
		n += 1
	end
	return n
end

local clusterRef: Frame? = nil
local clusterLayoutRef: UIListLayout? = nil
local quickBtnsRef: { TextButton } = {}
local gpHintRef: TextLabel? = nil
local inputViewportConn: RBXScriptConnection? = nil

--- Keeps QuickActionCluster ergonomically clear of BottomDock, ToastStack, and Roblox's
--- bottom-right JumpButton thumbzone on both Mobile Portrait (390x844) & Landscape (844x390)!
function InputController.ApplyResponsiveLayout(vw: number, vh: number)
	if not clusterRef or not clusterLayoutRef then
		return
	end
	local isTouch = UserInputService.TouchEnabled
	local isPortrait = vw < 600
	local isShortLandscape = (not isPortrait) and vh <= 460
	if isShortLandscape then
		-- Compact horizontal row safely above bottom-right JumpButton (y=130..178)
		clusterLayoutRef.FillDirection = Enum.FillDirection.Horizontal
		clusterLayoutRef.Padding = UDim.new(0, 6)
		clusterRef.AnchorPoint = Vector2.new(1, 0)
		clusterRef.Position = UDim2.new(1, -12, 0, 128)
		clusterRef.Size = UDim2.fromOffset(216, 48)
		for _, b in ipairs(quickBtnsRef) do
			b.Size = UDim2.fromOffset(68, 44)
		end
		if gpHintRef then
			gpHintRef.Visible = false
		end
	else
		local btnSize = if isTouch then 56 else 48
		clusterLayoutRef.FillDirection = Enum.FillDirection.Vertical
		clusterLayoutRef.Padding = UDim.new(0, 8)
		clusterRef.AnchorPoint = Vector2.new(1, 0.5)
		clusterRef.Position = UDim2.new(1, -12, if isPortrait then 0.61 else 0.58, 0)
		clusterRef.Size = UDim2.fromOffset(btnSize + 20, (btnSize + 8) * 3 + 22)
		for _, b in ipairs(quickBtnsRef) do
			b.Size = UDim2.fromOffset(btnSize + 20, btnSize)
		end
		if gpHintRef then
			gpHintRef.Visible = (lastScheme == "Gamepad")
		end
	end
end

function InputController.Init(parentGui: ScreenGui, actions: InputActions)
	local isTouch = UserInputService.TouchEnabled
	local isGamepad = UserInputService.GamepadEnabled
	if isTouch then
		lastScheme = "Touch"
	elseif isGamepad then
		lastScheme = "Gamepad"
	end

	local btnSize = if isTouch then 58 else 48

	local cluster = Instance.new("Frame")
	cluster.Name = "QuickActionCluster"
	cluster.BackgroundTransparency = 1
	cluster.AnchorPoint = Vector2.new(1, 0.5)
	cluster.Position = UDim2.new(1, -14, if isTouch then 0.54 else 0.58, 0)
	cluster.Size = UDim2.fromOffset(btnSize + 24, (btnSize + 10) * 3 + 22)
	cluster.Parent = parentGui

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Parent = cluster

	local btnDash = Components.MakeNeonButton({
		Name = "BtnDash",
		Text = if isTouch then "⚡\nDASH" elseif isGamepad then "⚡ L2" else "⚡ Q",
		Size = UDim2.fromOffset(btnSize + 20, btnSize),
		Color = Theme.Colors.AccentCyan,
		TextSize = if isTouch then 12 else 13,
		Parent = cluster,
		OnClick = actions.OnDash,
	})

	local btnShield = Components.MakeNeonButton({
		Name = "BtnShield",
		Text = if isTouch then "🛡\nSHIELD" elseif isGamepad then "🛡 Y" else "🛡 F",
		Size = UDim2.fromOffset(btnSize + 20, btnSize),
		Color = Theme.Colors.AccentEmerald,
		TextSize = if isTouch then 11 else 13,
		Parent = cluster,
		OnClick = actions.OnActivateShield,
	})

	local btnHome = Components.MakeNeonButton({
		Name = "BtnHome",
		Text = if isTouch then "🏠\nHOME" elseif isGamepad then "🏠 ▼" else "🏠 B",
		Size = UDim2.fromOffset(btnSize + 20, btnSize),
		Color = Theme.Colors.AccentGold,
		TextSize = if isTouch then 11 else 13,
		Parent = cluster,
		OnClick = actions.OnTeleportHome,
	})

	-- Gamepad hint bar (auto-visible when controller connected!)
	local gpHint = Components.MakeLabel({
		Name = "GamepadHint",
		Text = "🎮 LB/RB Tabs • R2 Boss • B Close • X Vault • Y Shield",
		Size = UDim2.fromOffset(240, 18),
		Font = Theme.Fonts.Body,
		TextSize = 10,
		Color = Theme.Colors.AccentCyan,
		AlignX = Enum.TextXAlignment.Right,
		Parent = cluster,
	})
	gpHint.Visible = isGamepad

	clusterRef = cluster
	clusterLayoutRef = layout
	quickBtnsRef = { btnDash, btnShield, btnHome }
	gpHintRef = gpHint

	if inputViewportConn then
		pcall(function()
			inputViewportConn:Disconnect()
		end)
		inputViewportConn = nil
	end
	local cam = workspace.CurrentCamera
	local initVp = if cam
			and cam.ViewportSize
			and cam.ViewportSize.X > 0
		then cam.ViewportSize
		else Vector2.new(1280, 720)
	InputController.ApplyResponsiveLayout(initVp.X, initVp.Y)
	if cam and type((cam :: any).GetPropertyChangedSignal) == "function" then
		local okConn, conn = pcall(function()
			return cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				local vp = cam.ViewportSize
				if vp and vp.X > 0 and vp.Y > 0 then
					InputController.ApplyResponsiveLayout(vp.X, vp.Y)
				end
			end)
		end)
		if okConn and conn then
			inputViewportConn = conn
		end
	end

	local function refreshGlyphs(scheme: string)
		lastScheme = scheme
		if scheme == "Gamepad" then
			btnDash.Text = "⚡ L2"
			btnShield.Text = "🛡 Y"
			btnHome.Text = "🏠 ▼"
			gpHint.Visible = true
		elseif scheme == "Touch" then
			btnDash.Text = "⚡\nDASH"
			btnShield.Text = "🛡\nSHIELD"
			btnHome.Text = "🏠\nHOME"
			gpHint.Visible = false
		else
			btnDash.Text = "⚡ Q"
			btnShield.Text = "🛡 F"
			btnHome.Text = "🏠 B"
			gpHint.Visible = false
		end
	end

	pcall(function()
		UserInputService.GamepadConnected:Connect(function()
			refreshGlyphs("Gamepad")
		end)
		UserInputService.GamepadDisconnected:Connect(function()
			refreshGlyphs(if UserInputService.TouchEnabled then "Touch" else "Keyboard")
		end)
	end)

	-- Keyboard & Full Gamepad bindings
	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		local kc = input.KeyCode
		-- Allow closing modals/panels cleanly with Escape or Gamepad B even when a button has focus
		if kc == Enum.KeyCode.Escape then
			if actions.OnCloseModal and actions.OnCloseModal() then
				return
			end
			if actions.IsTutorialOpen and actions.IsTutorialOpen() and actions.OnToggleTutorial then
				actions.OnToggleTutorial()
				return
			end
			actions.OnTogglePanel("")
			return
		end
		if kc == Enum.KeyCode.ButtonB then
			if actions.OnCloseModal and actions.OnCloseModal() then
				return
			end
			if actions.IsTutorialOpen and actions.IsTutorialOpen() and actions.OnToggleTutorial then
				actions.OnToggleTutorial()
				return
			end
			if actions.IsPanelOpen and actions.IsPanelOpen() then
				actions.OnTogglePanel("")
				return
			end
			if not gameProcessed then
				actions.OnDash()
			end
			return
		end

		-- Allow cycling open panel tabs via LB / RB even while a controller button has UI focus
		if kc == Enum.KeyCode.ButtonL1 and actions.IsPanelOpen and actions.IsPanelOpen() then
			if actions.OnCyclePanel then
				actions.OnCyclePanel(-1)
			end
			return
		end
		if kc == Enum.KeyCode.ButtonR1 and actions.IsPanelOpen and actions.IsPanelOpen() then
			if actions.OnCyclePanel then
				actions.OnCyclePanel(1)
			end
			return
		end

		if gameProcessed then
			return
		end

		if kc == Enum.KeyCode.H or kc == Enum.KeyCode.ButtonL3 or kc == Enum.KeyCode.ButtonSelect then
			if actions.OnToggleTutorial then
				actions.OnToggleTutorial()
			end
		elseif kc == Enum.KeyCode.ButtonR2 then
			if actions.OnAttackBoss then
				actions.OnAttackBoss()
			end
		elseif kc == Enum.KeyCode.Q or kc == Enum.KeyCode.ButtonL2 then
			actions.OnDash()
		elseif kc == Enum.KeyCode.B or kc == Enum.KeyCode.DPadDown then
			actions.OnTeleportHome()
		elseif kc == Enum.KeyCode.F or kc == Enum.KeyCode.ButtonY then
			actions.OnActivateShield()
		elseif kc == Enum.KeyCode.C or kc == Enum.KeyCode.ButtonX then
			actions.OnCollectVault()
		elseif kc == Enum.KeyCode.ButtonL1 then
			if actions.OnCyclePanel then
				actions.OnCyclePanel(-1)
			end
		elseif kc == Enum.KeyCode.ButtonR1 then
			if actions.OnCyclePanel then
				actions.OnCyclePanel(1)
			end
		elseif kc == Enum.KeyCode.DPadUp then
			actions.OnTogglePanel("Worlds")
		elseif kc == Enum.KeyCode.DPadLeft then
			actions.OnTogglePanel("Inventory")
		elseif kc == Enum.KeyCode.DPadRight then
			actions.OnTogglePanel("Crafting")
		elseif PANEL_HOTKEYS[kc] then
			actions.OnTogglePanel(PANEL_HOTKEYS[kc])
		end
	end)
end

return InputController
