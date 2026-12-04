--!strict
--[[
	InputController.luau
	STEAL & SURVIVE 2027 — Unified PC Keyboard, Mobile Touch & Gamepad Controller input.
	Automatically renders thumb-friendly 54px quick-action buttons on touch devices!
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
}

local InputController = {}

function InputController.Init(parentGui: ScreenGui, actions: InputActions)
	-- Keyboard & Gamepad shortcuts
	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		local kc = input.KeyCode
		if kc == Enum.KeyCode.Q or kc == Enum.KeyCode.ButtonB then
			actions.OnDash()
		elseif kc == Enum.KeyCode.B or kc == Enum.KeyCode.DPadDown then
			actions.OnTeleportHome()
		elseif kc == Enum.KeyCode.F or kc == Enum.KeyCode.ButtonY then
			actions.OnActivateShield()
		elseif kc == Enum.KeyCode.C then
			actions.OnCollectVault()
		elseif kc == Enum.KeyCode.One then
			actions.OnTogglePanel("Base")
		elseif kc == Enum.KeyCode.Two then
			actions.OnTogglePanel("Codex")
		elseif kc == Enum.KeyCode.Three then
			actions.OnTogglePanel("Fusion")
		elseif kc == Enum.KeyCode.Four then
			actions.OnTogglePanel("Shop")
		elseif kc == Enum.KeyCode.Escape then
			actions.OnTogglePanel("")
		end
	end)

	-- Quick Action Floating Cluster (always handy on Mobile Touch, compact on PC right side!)
	local isTouch = UserInputService.TouchEnabled
	local btnSize = if isTouch then 58 else 48

	local cluster = Instance.new("Frame")
	cluster.Name = "QuickActionCluster"
	cluster.BackgroundTransparency = 1
	cluster.AnchorPoint = Vector2.new(1, 0.5)
	cluster.Position = UDim2.new(1, -14, if isTouch then 0.54 else 0.58, 0)
	cluster.Size = UDim2.fromOffset(btnSize + 20, (btnSize + 10) * 3)
	cluster.Parent = parentGui

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Parent = cluster

	Components.MakeNeonButton({
		Name = "BtnDash",
		Text = if isTouch then "⚡\nDASH" else "⚡ Q",
		Size = UDim2.fromOffset(btnSize + 16, btnSize),
		Color = Theme.Colors.AccentCyan,
		TextSize = if isTouch then 12 else 13,
		Parent = cluster,
		OnClick = actions.OnDash,
	})

	Components.MakeNeonButton({
		Name = "BtnShield",
		Text = if isTouch then "🛡\nSHIELD" else "🛡 F",
		Size = UDim2.fromOffset(btnSize + 16, btnSize),
		Color = Theme.Colors.AccentEmerald,
		TextSize = if isTouch then 11 else 13,
		Parent = cluster,
		OnClick = actions.OnActivateShield,
	})

	Components.MakeNeonButton({
		Name = "BtnHome",
		Text = if isTouch then "🏠\nHOME" else "🏠 B",
		Size = UDim2.fromOffset(btnSize + 16, btnSize),
		Color = Theme.Colors.AccentGold,
		TextSize = if isTouch then 11 else 13,
		Parent = cluster,
		OnClick = actions.OnTeleportHome,
	})
end

return InputController
