--!strict
--[[
	Components.luau
	STEAL & SURVIVE 2027 — Reusable polished Roblox UI component builders.
	Includes glass cards, neon buttons with press animation, progress bars & badges.
]]

local TweenService = game:GetService("TweenService")
local Theme = require(script.Parent.Theme)

local Components = {}

function Components.AddCorner(parent: Instance, radius: UDim?): UICorner
	local c = Instance.new("UICorner")
	c.CornerRadius = radius or Theme.Radii.Medium
	c.Parent = parent
	return c
end

function Components.AddStroke(
	parent: Instance,
	color: Color3?,
	thickness: number?,
	transparency: number?
): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color or Theme.Colors.StrokeSoft
	s.Thickness = thickness or 1.8
	s.Transparency = transparency or 0.25
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

function Components.AddPadding(parent: Instance, px: number, py: number?): UIPadding
	local p = Instance.new("UIPadding")
	local y = py or px
	p.PaddingLeft = UDim.new(0, px)
	p.PaddingRight = UDim.new(0, px)
	p.PaddingTop = UDim.new(0, y)
	p.PaddingBottom = UDim.new(0, y)
	p.Parent = parent
	return p
end

function Components.MakeGlassPanel(props: {
	Name: string,
	Size: UDim2,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	StrokeColor: Color3?,
	Radius: UDim?,
	Transparency: number?,
	Parent: Instance?,
}): Frame
	local frame = Instance.new("Frame")
	frame.Name = props.Name
	frame.Size = props.Size
	frame.Position = props.Position or UDim2.fromScale(0.5, 0.5)
	frame.AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = Theme.Colors.PanelBg
	frame.BackgroundTransparency = props.Transparency or 0.1
	frame.BorderSizePixel = 0

	Components.AddCorner(frame, props.Radius or Theme.Radii.Large)
	Components.AddStroke(frame, props.StrokeColor or Theme.Colors.StrokeCyan, 2.2, 0.2)

	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 52, 88)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(22, 34, 62)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 22, 42)),
	})
	grad.Parent = frame

	-- v3.0.0-rc3.1: Subtle top specular rim sheen for luminous stylized UI polish
	local sheen = Instance.new("Frame")
	sheen.Name = "TopSheen"
	sheen.Size = UDim2.new(0.86, 0, 0, 2)
	sheen.Position = UDim2.new(0.5, 0, 0, 1)
	sheen.AnchorPoint = Vector2.new(0.5, 0)
	sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	sheen.BackgroundTransparency = 0.72
	sheen.BorderSizePixel = 0
	sheen.ZIndex = 1
	sheen.Parent = frame

	if props.Parent then
		frame.Parent = props.Parent
	end
	return frame
end

function Components.MakeNeonButton(props: {
	Name: string,
	Text: string,
	Size: UDim2,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	Color: Color3?,
	TextColor: Color3?,
	TextSize: number?,
	Parent: Instance?,
	OnClick: (() -> ())?,
}): TextButton
	local bg = props.Color or Theme.Colors.AccentCyan
	local btn = Instance.new("TextButton")
	btn.Name = props.Name
	btn.Size = props.Size
	btn.Position = props.Position or UDim2.fromOffset(0, 0)
	btn.AnchorPoint = props.AnchorPoint or Vector2.new(0, 0)
	btn.BackgroundColor3 = bg
	btn.AutoButtonColor = false
	btn.BorderSizePixel = 0
	btn.Font = Theme.Fonts.Heading
	btn.Text = props.Text
	btn.TextColor3 = props.TextColor or Theme.Colors.TextDark
	btn.TextSize = props.TextSize or 15
	btn.TextWrapped = true

	Components.AddCorner(btn, Theme.Radii.Medium)
	Components.AddStroke(btn, Color3.fromRGB(255, 255, 255), 1.8, 0.52)

	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(238, 244, 252)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(184, 202, 226)),
	})
	grad.Parent = btn

	-- v3.0.0-rc3.1: Tactile toy-like top gloss strip (Adopt Me / Pet Sim 99 button readability!)
	local gloss = Instance.new("Frame")
	gloss.Name = "BtnGloss"
	gloss.Size = UDim2.new(0.84, 0, 0, 3)
	gloss.Position = UDim2.new(0.5, 0, 0, 2)
	gloss.AnchorPoint = Vector2.new(0.5, 0)
	gloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	gloss.BackgroundTransparency = 0.62
	gloss.BorderSizePixel = 0
	gloss.Parent = btn
	Components.AddCorner(gloss, Theme.Radii.Pill)

	local baseSize = props.Size
	local hoverInfo = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, hoverInfo, {
			BackgroundTransparency = 0.08,
		}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, hoverInfo, {
			BackgroundTransparency = 0,
			Size = baseSize,
		}):Play()
	end)
	btn.MouseButton1Down:Connect(function()
		TweenService:Create(btn, hoverInfo, {
			BackgroundTransparency = 0.22,
		}):Play()
	end)
	btn.MouseButton1Up:Connect(function()
		TweenService:Create(btn, hoverInfo, {
			BackgroundTransparency = 0,
		}):Play()
	end)

	if props.OnClick then
		btn.Activated:Connect(props.OnClick)
	end
	if props.Parent then
		btn.Parent = props.Parent
	end
	return btn
end

function Components.MakeLabel(props: {
	Name: string?,
	Text: string,
	Size: UDim2,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	Font: Enum.Font?,
	TextSize: number?,
	TextScaled: boolean?,
	Color: Color3?,
	AlignX: Enum.TextXAlignment?,
	Wrapped: boolean?,
	Parent: Instance?,
}): TextLabel
	local lbl = Instance.new("TextLabel")
	lbl.Name = props.Name or "Label"
	lbl.BackgroundTransparency = 1
	lbl.Size = props.Size
	lbl.Position = props.Position or UDim2.fromOffset(0, 0)
	lbl.AnchorPoint = props.AnchorPoint or Vector2.new(0, 0)
	lbl.Font = props.Font or Theme.Fonts.Body
	lbl.Text = props.Text
	lbl.TextColor3 = props.Color or Theme.Colors.TextPrimary
	lbl.TextSize = props.TextSize or 14
	lbl.TextScaled = props.TextScaled or false
	lbl.TextXAlignment = props.AlignX or Enum.TextXAlignment.Left
	lbl.TextWrapped = if props.Wrapped ~= nil then props.Wrapped else true
	if props.Parent then
		lbl.Parent = props.Parent
	end
	return lbl
end

function Components.MakeProgressBar(parent: Instance, size: UDim2, fillColor: Color3): (Frame, Frame)
	local bg = Instance.new("Frame")
	bg.Name = "ProgressBar"
	bg.Size = size
	bg.BackgroundColor3 = Color3.fromRGB(10, 14, 28)
	bg.BorderSizePixel = 0
	bg.Parent = parent
	Components.AddCorner(bg, Theme.Radii.Pill)
	Components.AddStroke(bg, Theme.Colors.StrokeSoft, 1, 0.5)

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = fillColor
	fill.BorderSizePixel = 0
	fill.Parent = bg
	Components.AddCorner(fill, Theme.Radii.Pill)

	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(185, 205, 230)),
	})
	grad.Parent = fill

	return bg, fill
end

function Components.MakeBadge(props: {
	Name: string?,
	Text: string,
	Size: UDim2,
	Position: UDim2?,
	AnchorPoint: Vector2?,
	Color: Color3?,
	TextColor: Color3?,
	StrokeColor: Color3?,
	TextSize: number?,
	Parent: Instance?,
}): TextLabel
	local badge = Instance.new("TextLabel")
	badge.Name = props.Name or "Badge"
	badge.Size = props.Size
	badge.Position = props.Position or UDim2.fromOffset(0, 0)
	badge.AnchorPoint = props.AnchorPoint or Vector2.new(0, 0)
	badge.BackgroundColor3 = props.Color or Theme.Colors.PanelSurface
	badge.BorderSizePixel = 0
	badge.Font = Theme.Fonts.Heading
	badge.Text = props.Text
	badge.TextColor3 = props.TextColor or Theme.Colors.TextPrimary
	badge.TextSize = props.TextSize or 11
	badge.TextWrapped = true
	Components.AddCorner(badge, Theme.Radii.Pill)
	Components.AddStroke(badge, props.StrokeColor or Theme.Colors.StrokeSoft, 1.2, 0.3)
	if props.Parent then
		badge.Parent = props.Parent
	end
	return badge
end

function Components.AttachResponsiveScale(screenGui: ScreenGui): UIScale
	local scale = Instance.new("UIScale")
	scale.Name = "ResponsiveScale"
	scale.Parent = screenGui

	local camera = workspace.CurrentCamera
	local function updateScale()
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local minDim = math.min(vp.X, vp.Y)
		if minDim <= 420 then
			scale.Scale = 0.78
		elseif minDim <= 640 then
			scale.Scale = 0.88
		elseif vp.X >= 2200 then
			scale.Scale = 1.15
		else
			scale.Scale = 1.0
		end
	end

	updateScale()
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		local cam = workspace.CurrentCamera
		if cam then
			updateScale()
			cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
		end
	end)

	return scale
end

--- v2.3.0-rc1: Before-and-After Evolution Showcase Card (clean layout, reduced-motion safe)
function Components.CreateEvolutionCompareCard(
	parent: Instance,
	speciesName: string,
	fromStage: number,
	toStage: number,
	beforeIncome: number,
	afterIncome: number,
	accentColor: Color3?
): Frame
	local col = accentColor or Theme.Colors.Cyan
	local card = Instance.new("Frame")
	card.Name = "EvolutionCompareCard"
	card.Size = UDim2.new(0, 360, 0, 128)
	card.BackgroundColor3 = Theme.Colors.Panel
	card.BorderSizePixel = 0
	card.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = Theme.Radii.Large
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Color = col
	stroke.Thickness = 2
	stroke.Parent = card

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, -24, 0, 28)
	title.Position = UDim2.new(0, 12, 0, 10)
	title.BackgroundTransparency = 1
	title.Text = `EVOLUTION: {speciesName}`
	title.TextColor3 = col
	title.Font = Theme.Fonts.Title
	title.TextSize = 18
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = card

	local compare = Instance.new("TextLabel")
	compare.Name = "StageCompare"
	compare.Size = UDim2.new(1, -24, 0, 32)
	compare.Position = UDim2.new(0, 12, 0, 44)
	compare.BackgroundTransparency = 1
	compare.Text = `Stage Mk.{fromStage}  >>>  Stage Mk.{toStage}`
	compare.TextColor3 = Theme.Colors.TextPrimary
	compare.Font = Theme.Fonts.Bold
	compare.TextSize = 20
	compare.Parent = card

	local delta = Instance.new("TextLabel")
	delta.Name = "IncomeDelta"
	delta.Size = UDim2.new(1, -24, 0, 26)
	delta.Position = UDim2.new(0, 12, 0, 84)
	delta.BackgroundTransparency = 1
	delta.Text = `Income: +{beforeIncome}/s  ->  +{afterIncome}/s`
	delta.TextColor3 = Theme.Colors.Green
	delta.Font = Theme.Fonts.Bold
	delta.TextSize = 15
	delta.Parent = card

	return card
end

--- v2.3.0-rc1: Accessible 3-Tier Graphics Profile Badge / Pill Strip (LOW / MEDIUM / HIGH)
function Components.CreateGraphicsProfileStrip(
	parent: Instance,
	activeProfile: string,
	onSelect: ((profile: "LOW" | "MEDIUM" | "HIGH") -> ())?
): Frame
	local strip = Instance.new("Frame")
	strip.Name = "GraphicsProfileStrip"
	strip.Size = UDim2.new(1, 0, 0, Theme.MinTouchSize)
	strip.BackgroundTransparency = 1
	strip.Parent = parent

	local options: { "LOW" | "MEDIUM" | "HIGH" } = { "LOW", "MEDIUM", "HIGH" }
	for i, opt in ipairs(options) do
		local btn = Instance.new("TextButton")
		btn.Name = `ProfileBtn_{opt}`
		btn.Size = UDim2.new(0.31, 0, 1, 0)
		btn.Position = UDim2.new((i - 1) * 0.345, 0, 0, 0)
		btn.BackgroundColor3 = if opt == activeProfile then Theme.Colors.Cyan else Theme.Colors.PanelLight
		btn.TextColor3 = if opt == activeProfile then Color3.fromRGB(12, 18, 34) else Theme.Colors.TextPrimary
		btn.Text = opt
		btn.Font = Theme.Fonts.Bold
		btn.TextSize = 14
		btn.BorderSizePixel = 0
		btn.Parent = strip

		local c = Instance.new("UICorner")
		c.CornerRadius = Theme.Radii.Small
		c.Parent = btn

		if onSelect then
			btn.Activated:Connect(function()
				onSelect(opt)
			end)
		end
	end
	return strip
end

--- v2.4.0-rc1: Ethical Robux Shop Product Card (NO fake discounts, NO fake countdowns!)
function Components.CreateShopProductCard(
	parent: Instance,
	spec: {
		Key: string,
		Title: string,
		CategoryLabel: string,
		Description: string,
		PriceInRobux: number,
		IsConfigured: boolean,
		IsLiveRegionalPrice: boolean?,
		IsOwned: boolean?,
		IsTrial: boolean?,
		BadgeTag: string?,
		OnPreview: (() -> ())?,
		OnBuy: (() -> ())?,
	}
): Frame
	local card = Instance.new("Frame")
	card.Name = `ShopCard_{spec.Key}`
	card.Size = UDim2.new(1, 0, 0, 108)
	card.BackgroundColor3 = Theme.Colors.Panel
	card.BorderSizePixel = 0
	card.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = Theme.Radii.Medium
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Color = if spec.IsOwned
		then Theme.Colors.Green
		elseif spec.BadgeTag then Theme.Colors.Gold
		else Theme.Colors.Cyan
	stroke.Thickness = 1.5
	stroke.Parent = card

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(0.66, -16, 0, 26)
	title.Position = UDim2.new(0, 12, 0, 10)
	title.BackgroundTransparency = 1
	title.Text = if spec.BadgeTag then `[{spec.BadgeTag}] {spec.Title}` else spec.Title
	title.TextColor3 = Theme.Colors.TextPrimary
	title.Font = Theme.Fonts.Title
	title.TextSize = 15
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = card

	local desc = Instance.new("TextLabel")
	desc.Name = "Description"
	desc.Size = UDim2.new(0.66, -16, 0, 40)
	desc.Position = UDim2.new(0, 12, 0, 36)
	desc.BackgroundTransparency = 1
	desc.Text = `{spec.CategoryLabel} • {spec.Description}`
	desc.TextColor3 = Theme.Colors.TextSecondary
	desc.Font = Theme.Fonts.Body
	desc.TextSize = 12
	desc.TextWrapped = true
	desc.TextXAlignment = Enum.TextXAlignment.Left
	desc.Parent = card

	local statusText = if spec.IsOwned
		then "OWNED"
		elseif spec.IsTrial then "FREE TRIAL"
		elseif not spec.IsConfigured then `SETUP PENDING (Est. {spec.PriceInRobux} R$)`
		elseif spec.IsLiveRegionalPrice then `{spec.PriceInRobux} R$ (Regional)`
		else `{spec.PriceInRobux} R$`

	local buyBtn = Instance.new("TextButton")
	buyBtn.Name = "BuyButton"
	buyBtn.Size = UDim2.new(0.30, -12, 0, Theme.MinTouchSize)
	buyBtn.Position = UDim2.new(0.70, 4, 0, 12)
	buyBtn.BackgroundColor3 = if spec.IsOwned
		then Theme.Colors.Green
		elseif spec.IsConfigured then Theme.Colors.Gold
		else Theme.Colors.PanelLight
	buyBtn.TextColor3 = if spec.IsOwned or spec.IsConfigured
		then Color3.fromRGB(14, 18, 30)
		else Theme.Colors.TextSecondary
	buyBtn.Text = statusText
	buyBtn.Font = Theme.Fonts.Bold
	buyBtn.TextSize = 12
	buyBtn.TextWrapped = true
	buyBtn.BorderSizePixel = 0
	buyBtn.Parent = card

	local bc = Instance.new("UICorner")
	bc.CornerRadius = Theme.Radii.Small
	bc.Parent = buyBtn

	if spec.OnBuy and not spec.IsOwned then
		buyBtn.Activated:Connect(spec.OnBuy)
	end

	local prevBtn = Instance.new("TextButton")
	prevBtn.Name = "PreviewButton"
	prevBtn.Size = UDim2.new(0.30, -12, 0, 32)
	prevBtn.Position = UDim2.new(0.70, 4, 0, 66)
	prevBtn.BackgroundColor3 = Theme.Colors.PanelLight
	prevBtn.TextColor3 = Theme.Colors.Cyan
	prevBtn.Text = "PREVIEW"
	prevBtn.Font = Theme.Fonts.Bold
	prevBtn.TextSize = 11
	prevBtn.BorderSizePixel = 0
	prevBtn.Parent = card

	local pc = Instance.new("UICorner")
	pc.CornerRadius = Theme.Radii.Small
	pc.Parent = prevBtn

	if spec.OnPreview then
		prevBtn.Activated:Connect(spec.OnPreview)
	end

	return card
end

--- v2.4.0-rc1: Explicit, Non-Aggressive Purchase Confirmation Modal (transparent pricing & disclosure)
function Components.CreatePurchaseConfirmModal(
	parent: Instance,
	itemName: string,
	priceInRobux: number,
	isConfigured: boolean,
	disclosureText: string,
	onConfirm: (() -> ())?,
	onCancel: (() -> ())?
): Frame
	local modal = Instance.new("Frame")
	modal.Name = "PurchaseConfirmModal"
	modal.Size = UDim2.new(0, 380, 0, 210)
	modal.Position = UDim2.fromScale(0.5, 0.5)
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	modal.BackgroundColor3 = Theme.Colors.Panel
	modal.BorderSizePixel = 0
	modal.Parent = parent

	local c = Instance.new("UICorner")
	c.CornerRadius = Theme.Radii.Large
	c.Parent = modal

	local s = Instance.new("UIStroke")
	s.Color = Theme.Colors.Gold
	s.Thickness = 2
	s.Parent = modal

	local hdr = Instance.new("TextLabel")
	hdr.Name = "Header"
	hdr.Size = UDim2.new(1, -28, 0, 30)
	hdr.Position = UDim2.new(0, 14, 0, 14)
	hdr.BackgroundTransparency = 1
	hdr.Text = "CONFIRM OPTIONAL PURCHASE"
	hdr.TextColor3 = Theme.Colors.Gold
	hdr.Font = Theme.Fonts.Title
	hdr.TextSize = 17
	hdr.Parent = modal

	local body = Instance.new("TextLabel")
	body.Name = "Summary"
	body.Size = UDim2.new(1, -28, 0, 74)
	body.Position = UDim2.new(0, 14, 0, 50)
	body.BackgroundTransparency = 1
	body.Text = if isConfigured
		then `{itemName}\nPrice: {priceInRobux} Robux\n{disclosureText}`
		else `{itemName}\nProposed: {priceInRobux} Robux (Disabled — Creator ID not yet linked)\n{disclosureText}`
	body.TextColor3 = Theme.Colors.TextPrimary
	body.Font = Theme.Fonts.Body
	body.TextSize = 13
	body.TextWrapped = true
	body.Parent = modal

	local cancelBtn = Instance.new("TextButton")
	cancelBtn.Name = "CancelButton"
	cancelBtn.Size = UDim2.new(0.45, 0, 0, Theme.MinTouchSize)
	cancelBtn.Position = UDim2.new(0.04, 0, 1, -60)
	cancelBtn.BackgroundColor3 = Theme.Colors.PanelLight
	cancelBtn.TextColor3 = Theme.Colors.TextPrimary
	cancelBtn.Text = "CANCEL"
	cancelBtn.Font = Theme.Fonts.Bold
	cancelBtn.TextSize = 14
	cancelBtn.BorderSizePixel = 0
	cancelBtn.Parent = modal

	local confirmBtn = Instance.new("TextButton")
	confirmBtn.Name = "ConfirmButton"
	confirmBtn.Size = UDim2.new(0.45, 0, 0, Theme.MinTouchSize)
	confirmBtn.Position = UDim2.new(0.51, 0, 1, -60)
	confirmBtn.BackgroundColor3 = if isConfigured then Theme.Colors.Gold else Theme.Colors.PanelLight
	confirmBtn.TextColor3 = if isConfigured then Color3.fromRGB(14, 18, 30) else Theme.Colors.TextSecondary
	confirmBtn.Text = if isConfigured then `CONTINUE ({priceInRobux} R$)` else "UNAVAILABLE"
	confirmBtn.Font = Theme.Fonts.Bold
	confirmBtn.TextSize = 13
	confirmBtn.BorderSizePixel = 0
	confirmBtn.Parent = modal

	if onCancel then
		cancelBtn.Activated:Connect(onCancel)
	end
	if onConfirm and isConfigured then
		confirmBtn.Activated:Connect(onConfirm)
	end
	return modal
end

return Components
