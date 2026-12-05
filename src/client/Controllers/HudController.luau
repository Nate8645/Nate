--!strict
--[[
	HudController.luau
	STEAL & SURVIVE 2027 — Clean, Uncluttered First-30-Seconds HUD.
	  • Top Currency & Shield Bar (Energy, Shards, Income/s, Quick Vault Collect)
	  • Dynamic 30-Second Onboarding Step Guide (auto-hides once player knows the loop!)
	  • Global Viral Event Banner + Co-op Boss HP Bar + Quick "FIRE BEAM" button
	  • Raid Alert Overlay with 1-Tap "DEFEND HOME" button
	  • Carrying Indicator Pill
	  • Bottom Compact Navigation Dock (Base, Codex, Fusion, Shop, Settings)
	  • Non-intrusive Toast Notification Stack
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared:WaitForChild("Types"))
local QuestsConfig = require(Shared:WaitForChild("Config"):WaitForChild("Quests"))
local TutorialData = require(Shared:WaitForChild("Config"):WaitForChild("TutorialData"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))

local UI = ReplicatedStorage:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Components = require(UI:WaitForChild("Components"))

export type HudCallbacks = {
	OnTogglePanel: (name: string) -> (),
	OnToggleTutorial: (() -> ())?,
	OnCollectVault: () -> (),
	OnTeleportHome: () -> (),
	OnAttackBoss: () -> (),
	OnSkipTutorial: (() -> ())?,
	OnClickSound: () -> (),
}

local HudController = {}

local topBarRef: Frame? = nil
local topBarConstraintRef: UISizeConstraint? = nil
local topLayoutRef: UIListLayout? = nil
local energyChipRef: Frame? = nil
local shardsChipRef: Frame? = nil
local incomeChipRef: Frame? = nil
local shieldChipRef: Frame? = nil
local energyLbl: TextLabel? = nil
local shardsLbl: TextLabel? = nil
local incomeLbl: TextLabel? = nil
local shieldLbl: TextLabel? = nil
local vaultBtn: TextButton? = nil
local tutorialHudBtn: TextButton? = nil
local tutorialBadgeLbl: TextLabel? = nil
local guideBanner: Frame? = nil
local guideConstraintRef: UISizeConstraint? = nil
local guideText: TextLabel? = nil
local guideBarFill: Frame? = nil
local goalPill: Frame? = nil
local goalTitleLbl: TextLabel? = nil
local goalFill: Frame? = nil
local statusBadgesLbl: TextLabel? = nil
local carryPill: Frame? = nil
local carryConstraintRef: UISizeConstraint? = nil
local carryText: TextLabel? = nil
local eventBanner: Frame? = nil
local eventConstraintRef: UISizeConstraint? = nil
local eventTitle: TextLabel? = nil
local eventSub: TextLabel? = nil
local bossBarBg: Frame? = nil
local bossBarFill: Frame? = nil
local bossFireBtn: TextButton? = nil
local raidBanner: Frame? = nil
local raidConstraintRef: UISizeConstraint? = nil
local raidText: TextLabel? = nil
local announceLbl: TextLabel? = nil
local dockRef: Frame? = nil
local dockConstraintRef: UISizeConstraint? = nil
local toastStack: Frame? = nil
local viewportConn: RBXScriptConnection? = nil
local tutorialIsOpen = false

--- Dynamically reflows every HUD region for Mobile Portrait (390x844), Mobile Landscape (844x390),
--- Tablet, and Desktop (1280x720 / 1920x1080) with ZERO overlaps, ZERO clipping, Roblox 58px Topbar
--- safe area clearance, and clean mobile DynamicThumbstick / JumpButton margins!
function HudController.ApplyResponsiveLayout(vw: number, vh: number)
	if not topBarRef then
		return
	end
	local width = math.max(320, vw)
	local height = math.max(320, vh)
	local isPortrait = width < 600
	local isShortLandscape = (not isPortrait) and height <= 460

	if isPortrait then
		-- Mobile Portrait (e.g. 390x844): vertical stack cleanly BELOW 58px Roblox Topbar / notch!
		local barW = math.clamp(width - 24, 312, 460)
		topBarRef.Size = UDim2.fromOffset(barW, 48)
		topBarRef.Position = UDim2.new(0.5, 0, 0, 58)
		topBarRef.AnchorPoint = Vector2.new(0.5, 0)
		if topBarConstraintRef then
			topBarConstraintRef.MinSize = Vector2.new(312, 46)
			topBarConstraintRef.MaxSize = Vector2.new(460, 52)
		end
		if topLayoutRef then
			topLayoutRef.Padding = UDim.new(0, 4)
		end
		local inner = barW - 20 - 16 -- padding (10*2) + 4 gaps * 4px
		if energyChipRef then
			energyChipRef.Size = UDim2.fromOffset(math.floor(inner * 0.21), 34)
		end
		if shardsChipRef then
			shardsChipRef.Size = UDim2.fromOffset(math.floor(inner * 0.17), 34)
		end
		if incomeChipRef then
			incomeChipRef.Size = UDim2.fromOffset(math.floor(inner * 0.16), 34)
		end
		if shieldChipRef then
			shieldChipRef.Size = UDim2.fromOffset(math.floor(inner * 0.19), 34)
		end
		if vaultBtn then
			vaultBtn.Size = UDim2.fromOffset(math.floor(inner * 0.27), 36)
			vaultBtn.TextSize = 10
		end
		if energyLbl then
			energyLbl.TextSize = 12
		end
		if shardsLbl then
			shardsLbl.TextSize = 12
		end
		if incomeLbl then
			incomeLbl.TextSize = 10
		end
		if shieldLbl then
			shieldLbl.TextSize = 10
		end

		-- Row 2 (y=112..154): GoalPill (left) + TutorialHudBtn (right) with 8px gap
		local tutW = 114
		local goalW = math.max(176, width - 24 - tutW - 8)
		if goalPill then
			goalPill.Size = UDim2.fromOffset(goalW, 42)
			goalPill.Position = UDim2.new(0, 12, 0, 112)
		end
		if tutorialHudBtn then
			tutorialHudBtn.Size = UDim2.fromOffset(tutW, 42)
			tutorialHudBtn.Position = UDim2.new(1, -12, 0, 112)
			tutorialHudBtn.TextSize = 11
		end
		-- Row 3 (y=158..176): Season badge
		if statusBadgesLbl then
			statusBadgesLbl.Size = UDim2.fromOffset(barW, 18)
			statusBadgesLbl.Position = UDim2.new(1, -12, 0, 158)
		end
		-- Row 4 (y=180..226): OnboardingGuide
		if guideBanner then
			guideBanner.Size = UDim2.fromOffset(barW, 46)
			guideBanner.Position = UDim2.new(0.5, 0, 0, 180)
		end
		if guideConstraintRef then
			guideConstraintRef.MinSize = Vector2.new(300, 44)
			guideConstraintRef.MaxSize = Vector2.new(460, 48)
		end
		if eventBanner then
			eventBanner.Size = UDim2.fromOffset(barW, 72)
			eventBanner.Position = UDim2.new(0.5, 0, 0, 232)
			eventBanner.AnchorPoint = Vector2.new(0.5, 0)
		end
		if eventConstraintRef then
			eventConstraintRef.MaxSize = Vector2.new(barW, 72)
		end
		if raidBanner then
			raidBanner.Size = UDim2.fromOffset(barW, 48)
			raidBanner.Position = UDim2.new(0.5, 0, 0, 310)
		end
		if raidConstraintRef then
			raidConstraintRef.MaxSize = Vector2.new(barW, 48)
		end
		-- ToastStack cleanly between OnboardingGuide (226) and QuickActionCluster (420+)
		if toastStack then
			toastStack.Size = UDim2.fromOffset(math.min(260, barW), 140)
			toastStack.Position = UDim2.new(1, -12, 0, 232)
			toastStack.AnchorPoint = Vector2.new(1, 0)
		end
		if dockRef then
			dockRef.Size = UDim2.new(0.94, 0, 0, 62)
			dockRef.Position = UDim2.new(0.5, 0, 1, -10)
		end
		if dockConstraintRef then
			dockConstraintRef.MinSize = Vector2.new(300, 58)
			dockConstraintRef.MaxSize = Vector2.new(460, 64)
		end
		if carryPill then
			carryPill.Size = UDim2.fromOffset(barW, 36)
			carryPill.Position = UDim2.new(0.5, 0, 1, -78)
		end
		if carryConstraintRef then
			carryConstraintRef.MaxSize = Vector2.new(barW, 38)
		end
	elseif isShortLandscape then
		-- Mobile Landscape (e.g. 844x390): TopBar centered strictly between Roblox left/right chrome;
		-- BottomDock centered leaving left 0..160 (DynamicThumbstick) & right vw-150..vw (JumpButton) clear!
		local barW = math.clamp(width - 360, 360, 520)
		topBarRef.Size = UDim2.fromOffset(barW, 44)
		topBarRef.Position = UDim2.new(0.5, 0, 0, 8)
		topBarRef.AnchorPoint = Vector2.new(0.5, 0)
		if topBarConstraintRef then
			topBarConstraintRef.MinSize = Vector2.new(340, 42)
			topBarConstraintRef.MaxSize = Vector2.new(520, 48)
		end
		if topLayoutRef then
			topLayoutRef.Padding = UDim.new(0, 5)
		end
		local inner = barW - 20 - 20
		if energyChipRef then
			energyChipRef.Size = UDim2.fromOffset(math.floor(inner * 0.21), 32)
		end
		if shardsChipRef then
			shardsChipRef.Size = UDim2.fromOffset(math.floor(inner * 0.17), 32)
		end
		if incomeChipRef then
			incomeChipRef.Size = UDim2.fromOffset(math.floor(inner * 0.16), 32)
		end
		if shieldChipRef then
			shieldChipRef.Size = UDim2.fromOffset(math.floor(inner * 0.19), 32)
		end
		if vaultBtn then
			vaultBtn.Size = UDim2.fromOffset(math.floor(inner * 0.27), 34)
			vaultBtn.TextSize = 11
		end
		if energyLbl then
			energyLbl.TextSize = 14
		end
		if shardsLbl then
			shardsLbl.TextSize = 13
		end
		if incomeLbl then
			incomeLbl.TextSize = 11
		end
		if shieldLbl then
			shieldLbl.TextSize = 11
		end

		-- Row 2 (y=58..100): GoalPill (left), OnboardingGuide (center), TutorialHudBtn (right)
		local goalW = 212
		local tutW = 112
		local guideW = math.clamp(width - goalW - tutW - 56, 220, 420)
		if goalPill then
			goalPill.Size = UDim2.fromOffset(goalW, 42)
			goalPill.Position = UDim2.new(0, 12, 0, 58)
		end
		if guideBanner then
			guideBanner.Size = UDim2.fromOffset(guideW, 42)
			guideBanner.Position = UDim2.new(0, 12 + goalW + 12, 0, 58)
			guideBanner.AnchorPoint = Vector2.new(0, 0)
		end
		if guideConstraintRef then
			guideConstraintRef.MinSize = Vector2.new(220, 40)
			guideConstraintRef.MaxSize = Vector2.new(420, 44)
		end
		if tutorialHudBtn then
			tutorialHudBtn.Size = UDim2.fromOffset(tutW, 42)
			tutorialHudBtn.Position = UDim2.new(1, -12, 0, 58)
			tutorialHudBtn.TextSize = 11
		end
		if statusBadgesLbl then
			statusBadgesLbl.Size = UDim2.fromOffset(220, 18)
			statusBadgesLbl.Position = UDim2.new(1, -12, 0, 102)
		end
		if eventBanner then
			eventBanner.Size = UDim2.fromOffset(310, 64)
			eventBanner.Position = UDim2.new(0, 12, 0, 106)
			eventBanner.AnchorPoint = Vector2.new(0, 0)
		end
		if eventConstraintRef then
			eventConstraintRef.MaxSize = Vector2.new(310, 66)
		end
		if raidBanner then
			raidBanner.Size = UDim2.fromOffset(340, 44)
			raidBanner.Position = UDim2.new(0.5, 0, 0, 106)
		end
		if raidConstraintRef then
			raidConstraintRef.MaxSize = Vector2.new(340, 46)
		end
		-- ToastStack tucked top-left above DynamicThumbstick (ends y=206 < vh-160=230!)
		if toastStack then
			toastStack.Size = UDim2.fromOffset(230, 96)
			toastStack.Position = UDim2.new(0, 12, 0, 108)
			toastStack.AnchorPoint = Vector2.new(0, 0)
		end
		-- BottomDock centered safely clear of left DynamicThumbstick (162px) & right JumpButton (146px)
		local dockW = math.clamp(width - 332, 300, 560)
		if dockRef then
			dockRef.Size = UDim2.fromOffset(dockW, 56)
			dockRef.Position = UDim2.new(0.5, 0, 1, -8)
		end
		if dockConstraintRef then
			dockConstraintRef.MinSize = Vector2.new(300, 52)
			dockConstraintRef.MaxSize = Vector2.new(560, 58)
		end
		if carryPill then
			carryPill.Size = UDim2.fromOffset(math.min(340, dockW), 32)
			carryPill.Position = UDim2.new(0.5, 0, 1, -68)
		end
		if carryConstraintRef then
			carryConstraintRef.MaxSize = Vector2.new(340, 34)
		end
	else
		-- Desktop & Tablet (e.g. 1280x720, 1920x1080): full sunlit spacing & below 58px Roblox Topbar!
		local barW = math.clamp(width - 360, 420, 668)
		topBarRef.Size = UDim2.fromOffset(barW, 56)
		topBarRef.Position = UDim2.new(0.5, 0, 0, 12)
		topBarRef.AnchorPoint = Vector2.new(0.5, 0)
		if topBarConstraintRef then
			topBarConstraintRef.MinSize = Vector2.new(320, 50)
			topBarConstraintRef.MaxSize = Vector2.new(668, 58)
		end
		if topLayoutRef then
			topLayoutRef.Padding = UDim.new(0, if barW >= 600 then 8 else 5)
		end
		local scale = math.min(1, barW / 632)
		if energyChipRef then
			energyChipRef.Size = UDim2.fromOffset(math.floor(122 * scale), 38)
		end
		if shardsChipRef then
			shardsChipRef.Size = UDim2.fromOffset(math.floor(96 * scale), 38)
		end
		if incomeChipRef then
			incomeChipRef.Size = UDim2.fromOffset(math.floor(92 * scale), 38)
		end
		if shieldChipRef then
			shieldChipRef.Size = UDim2.fromOffset(math.floor(112 * scale), 38)
		end
		if vaultBtn then
			vaultBtn.Size = UDim2.fromOffset(math.floor(138 * scale), 40)
			vaultBtn.TextSize = 12
		end
		if energyLbl then
			energyLbl.TextSize = 18
		end
		if shardsLbl then
			shardsLbl.TextSize = 17
		end
		if incomeLbl then
			incomeLbl.TextSize = 13
		end
		if shieldLbl then
			shieldLbl.TextSize = 12
		end

		-- GoalPill sits cleanly BELOW Roblox's 58px left Topbar (Menu + Chat buttons!)
		local isTabletNarrow = width < 1080
		local sideRowY = if isTabletNarrow then 74 else 62
		if goalPill then
			goalPill.Size = UDim2.fromOffset(250, 50)
			goalPill.Position = UDim2.new(0, 14, 0, sideRowY)
		end
		local tutY = if isTabletNarrow then 74 else 12
		if tutorialHudBtn then
			tutorialHudBtn.Size = UDim2.fromOffset(if UserInputService.TouchEnabled then 116 else 156, 48)
			tutorialHudBtn.Position = UDim2.new(1, -14, 0, tutY)
			tutorialHudBtn.TextSize = 12
		end
		if statusBadgesLbl then
			statusBadgesLbl.Size = UDim2.fromOffset(270, 20)
			statusBadgesLbl.Position = UDim2.new(1, -14, 0, tutY + 52)
		end
		local guideY = if isTabletNarrow then 152 else 76
		if guideBanner then
			guideBanner.Size = UDim2.new(if isTabletNarrow then 0.56 else 0.46, 0, 0, 44)
			guideBanner.Position = UDim2.new(0.5, 0, 0, guideY)
			guideBanner.AnchorPoint = Vector2.new(0.5, 0)
		end
		if guideConstraintRef then
			guideConstraintRef.MinSize = Vector2.new(290, 42)
			guideConstraintRef.MaxSize = Vector2.new(580, 46)
		end
		if eventBanner then
			eventBanner.Size = UDim2.new(0.92, 0, 0, 76)
			eventBanner.Position = UDim2.new(0, 14, 0, if isTabletNarrow then 204 else 122)
			eventBanner.AnchorPoint = Vector2.new(0, 0)
		end
		if eventConstraintRef then
			eventConstraintRef.MaxSize = Vector2.new(420, 76)
		end
		if raidBanner then
			raidBanner.Size = UDim2.new(0.92, 0, 0, 52)
			raidBanner.Position = UDim2.new(0.5, 0, 0, if isTabletNarrow then 206 else 128)
		end
		if raidConstraintRef then
			raidConstraintRef.MaxSize = Vector2.new(520, 52)
		end
		-- Cap ToastStack height strictly ABOVE QuickActionCluster (starts around height*0.58 - 98)
		local clusterTop = math.floor(height * 0.58 - 108)
		local toastTop = if isTabletNarrow then 204 else (tutY + 78)
		local toastH = math.clamp(clusterTop - toastTop - 8, 96, 240)
		if toastStack then
			toastStack.Size = UDim2.fromOffset(290, toastH)
			toastStack.Position = UDim2.new(1, -14, 0, toastTop)
			toastStack.AnchorPoint = Vector2.new(1, 0)
		end
		if dockRef then
			dockRef.Size = UDim2.new(0.94, 0, 0, 64)
			dockRef.Position = UDim2.new(0.5, 0, 1, -10)
		end
		if dockConstraintRef then
			dockConstraintRef.MinSize = Vector2.new(310, 62)
			dockConstraintRef.MaxSize = Vector2.new(1020, 66)
		end
		if carryPill then
			carryPill.Size = UDim2.new(0.92, 0, 0, 38)
			carryPill.Position = UDim2.new(0.5, 0, 1, -86)
		end
		if carryConstraintRef then
			carryConstraintRef.MaxSize = Vector2.new(440, 38)
		end
	end
end

function HudController.Init(parentGui: ScreenGui, cbs: HudCallbacks)
	-- v3.0.0-rc3.1: Redesigned sunlit pill-chip Top Resource Bar (clean visual hierarchy + phone-safe!)
	local topBar = Components.MakeGlassPanel({
		Name = "TopResourceBar",
		Size = UDim2.new(0.70, 0, 0, 56),
		Position = UDim2.new(0.5, 0, 0, 12),
		AnchorPoint = Vector2.new(0.5, 0),
		StrokeColor = Theme.Colors.StrokeGold,
		Radius = Theme.Radii.Pill,
		Transparency = 0.08,
		Parent = parentGui,
	})
	topBar:SetAttribute("HudVersion", "rc3.1")
	topBarRef = topBar
	local topConstraint = Instance.new("UISizeConstraint")
	topConstraint.MinSize = Vector2.new(320, 50)
	topConstraint.MaxSize = Vector2.new(668, 58)
	topConstraint.Parent = topBar
	topBarConstraintRef = topConstraint
	Components.AddPadding(topBar, 10, 6)

	local topLayout = Instance.new("UIListLayout")
	topLayout.FillDirection = Enum.FillDirection.Horizontal
	topLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	topLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	topLayout.Padding = UDim.new(0, 8)
	topLayout.Parent = topBar
	topLayoutRef = topLayout

	local function makeStatChip(chipName: string, width: number, strokeCol: Color3, bgCol: Color3): Frame
		local chip = Instance.new("Frame")
		chip.Name = chipName
		chip.Size = UDim2.fromOffset(width, 38)
		chip.BackgroundColor3 = bgCol
		chip.BackgroundTransparency = 0.28
		chip.BorderSizePixel = 0
		Components.AddCorner(chip, Theme.Radii.Pill)
		Components.AddStroke(chip, strokeCol, 1.5, 0.35)
		chip.Parent = topBar
		return chip
	end

	local energyChip = makeStatChip("EnergyChip", 122, Theme.Colors.AccentGold, Color3.fromRGB(58, 46, 22))
	energyChipRef = energyChip
	energyLbl = Components.MakeLabel({
		Name = "Energy",
		Text = "⚡ 0",
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Display,
		TextSize = 18,
		Color = Theme.Colors.AccentGold,
		AlignX = Enum.TextXAlignment.Center,
		Parent = energyChip,
	})
	local shardsChip = makeStatChip("ShardsChip", 96, Theme.Colors.AccentCyan, Color3.fromRGB(22, 48, 68))
	shardsChipRef = shardsChip
	shardsLbl = Components.MakeLabel({
		Name = "Shards",
		Text = "💎 0",
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Display,
		TextSize = 17,
		Color = Theme.Colors.AccentCyan,
		AlignX = Enum.TextXAlignment.Center,
		Parent = shardsChip,
	})
	local incomeChip = makeStatChip("IncomeChip", 92, Theme.Colors.AccentEmerald, Color3.fromRGB(20, 52, 42))
	incomeChipRef = incomeChip
	incomeLbl = Components.MakeLabel({
		Name = "Income",
		Text = "+0/s",
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Heading,
		TextSize = 13,
		Color = Theme.Colors.AccentEmerald,
		AlignX = Enum.TextXAlignment.Center,
		Parent = incomeChip,
	})
	local shieldChip = makeStatChip("ShieldChip", 112, Theme.Colors.AccentCyan, Color3.fromRGB(26, 40, 68))
	shieldChipRef = shieldChip
	shieldLbl = Components.MakeLabel({
		Name = "ShieldStatus",
		Text = "🛡 READY",
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Heading,
		TextSize = 12,
		Color = Theme.Colors.AccentEmerald,
		AlignX = Enum.TextXAlignment.Center,
		Parent = shieldChip,
	})
	vaultBtn = Components.MakeNeonButton({
		Name = "CollectVaultBtn",
		Text = "🏦 VAULT: 0",
		Size = UDim2.fromOffset(138, 40),
		Color = Theme.Colors.AccentEmerald,
		TextSize = 12,
		Parent = topBar,
		OnClick = function()
			cbs.OnClickSound()
			cbs.OnCollectVault()
		end,
	})

	-- 1b. PERMANENT, ALWAYS-VISIBLE Tutorial Button in Top-Right HUD (min 48px touch target!)
	-- Never hides after tutorial completion or skip so players can reopen/replay anytime!
	local isTouchDevice = UserInputService.TouchEnabled
	local isGamepadDevice = UserInputService.GamepadEnabled and not isTouchDevice
	local tutLabel = if isTouchDevice
		then "📖 HILFE"
		elseif isGamepadDevice then "📖 GUIDE"
		else "📖 TUTORIAL [H]"

	local tBtn = Components.MakeNeonButton({
		Name = "TutorialHudBtn",
		Text = tutLabel,
		Size = UDim2.fromOffset(if isTouchDevice then 116 else 156, 48),
		Position = UDim2.new(1, -14, 0, 12),
		AnchorPoint = Vector2.new(1, 0),
		Color = Theme.Colors.AccentGold,
		TextColor = Theme.Colors.TextDark,
		TextSize = 12,
		Parent = parentGui,
		OnClick = function()
			cbs.OnClickSound()
			if cbs.OnToggleTutorial then
				cbs.OnToggleTutorial()
			end
		end,
	})
	tBtn.ZIndex = 12
	tBtn.Visible = true
	tutorialHudBtn = tBtn

	tutorialBadgeLbl = Components.MakeBadge({
		Name = "TutorialStepBadge",
		Text = "1/6",
		Size = UDim2.fromOffset(38, 18),
		Position = UDim2.new(0, -10, 0, -6),
		AnchorPoint = Vector2.new(0, 0),
		Color = Theme.Colors.AccentCyan,
		TextColor = Theme.Colors.TextDark,
		StrokeColor = Theme.Colors.PanelBg,
		TextSize = 10,
		Parent = tBtn,
	})

	-- 2. Interactive Live Tutorial Banner (compact uncluttered pill below top bar with phone constraint)
	guideBanner = Components.MakeGlassPanel({
		Name = "OnboardingGuide",
		Size = UDim2.new(0.62, 0, 0, 42),
		Position = UDim2.new(0.5, 0, 0, 76),
		AnchorPoint = Vector2.new(0.5, 0),
		StrokeColor = Theme.Colors.StrokeGold,
		Radius = Theme.Radii.Pill,
		Transparency = 0.14,
		Parent = parentGui,
	})
	local guideConstraint = Instance.new("UISizeConstraint")
	guideConstraint.MinSize = Vector2.new(290, 42)
	guideConstraint.MaxSize = Vector2.new(580, 46)
	guideConstraint.Parent = guideBanner
	guideConstraintRef = guideConstraint
	guideText = Components.MakeLabel({
		Name = "GuideStepText",
		Text = QuestsConfig.TutorialSteps[1].Hint,
		Position = UDim2.fromOffset(12, 3),
		Size = UDim2.new(1, -158, 0, 28),
		Font = Theme.Fonts.Body,
		TextSize = 12,
		Color = Theme.Colors.AccentGold,
		AlignX = Enum.TextXAlignment.Left,
		Parent = guideBanner,
	})
	local gbBg, gbFill =
		Components.MakeProgressBar(guideBanner, UDim2.new(1, -162, 0, 6), Theme.Colors.AccentEmerald)
	gbBg.Position = UDim2.new(0, 12, 1, -10)
	guideBarFill = gbFill

	Components.MakeNeonButton({
		Name = "OpenTutGuideBtn",
		Text = "GUIDE [H]",
		Size = UDim2.fromOffset(76, 36),
		Position = UDim2.new(1, -68, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Color = Theme.Colors.AccentGold,
		TextColor = Theme.Colors.TextDark,
		TextSize = 10,
		Parent = guideBanner,
		OnClick = function()
			cbs.OnClickSound()
			if cbs.OnToggleTutorial then
				cbs.OnToggleTutorial()
			end
		end,
	})
	Components.MakeNeonButton({
		Name = "SkipTutBtn",
		Text = "SKIP",
		Size = UDim2.fromOffset(54, 36),
		Position = UDim2.new(1, -8, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Color = Theme.Colors.AccentMuted,
		TextColor = Theme.Colors.TextPrimary,
		TextSize = 10,
		Parent = guideBanner,
		OnClick = function()
			cbs.OnClickSound()
			if cbs.OnSkipTutorial then
				cbs.OnSkipTutorial()
			end
		end,
	})

	-- 2b. Compact Top-Left Next Goal + Shared Server Mission Pill
	local gp = Components.MakeGlassPanel({
		Name = "GoalPill",
		Size = UDim2.fromOffset(250, 50),
		Position = UDim2.new(0, 14, 0, 14),
		AnchorPoint = Vector2.new(0, 0),
		StrokeColor = Theme.Colors.StrokeCyan,
		Radius = Theme.Radii.Medium,
		Transparency = 0.14,
		Parent = parentGui,
	})
	Components.AddPadding(gp, 10, 6)
	goalPill = gp
	goalTitleLbl = Components.MakeLabel({
		Text = "🎯 GOAL: Collect 3 Creatures",
		Size = UDim2.new(1, 0, 0, 20),
		Font = Theme.Fonts.Heading,
		TextSize = 11,
		Color = Theme.Colors.TextPrimary,
		Parent = gp,
	})
	local gBg, gFill = Components.MakeProgressBar(gp, UDim2.new(1, 0, 0, 10), Theme.Colors.AccentCyan)
	gBg.Position = UDim2.new(0, 0, 1, -12)
	goalFill = gFill

	-- 2c. Compact Top-Right Season + Free Friend Bonus Badge (placed cleanly below TutorialHudBtn)
	statusBadgesLbl = Components.MakeLabel({
		Name = "SeasonFriendBadge",
		Text = "❄ FROST SEASON",
		Size = UDim2.fromOffset(270, 20),
		Position = UDim2.new(1, -14, 0, 64),
		AnchorPoint = Vector2.new(1, 0),
		Font = Theme.Fonts.Heading,
		TextSize = 11,
		Color = Theme.Colors.AccentCyan,
		AlignX = Enum.TextXAlignment.Right,
		Parent = parentGui,
	})

	-- 3. Global Viral Event / Co-op Boss Banner (responsive for mobile screens!)
	local evPanel = Components.MakeGlassPanel({
		Name = "EventBanner",
		Size = UDim2.new(0.92, 0, 0, 76),
		Position = UDim2.new(0, 14, 0, 82),
		AnchorPoint = Vector2.new(0, 0),
		StrokeColor = Theme.Colors.StrokeMagenta,
		Parent = parentGui,
	})
	local evConstraint = Instance.new("UISizeConstraint")
	evConstraint.MaxSize = Vector2.new(420, 76)
	evConstraint.MinSize = Vector2.new(240, 62)
	evConstraint.Parent = evPanel
	eventConstraintRef = evConstraint
	evPanel.Visible = false
	Components.AddPadding(evPanel, 12, 8)
	eventBanner = evPanel

	eventTitle = Components.MakeLabel({
		Text = "EVENT ACTIVE",
		Size = UDim2.new(1, -96, 0, 22),
		Font = Theme.Fonts.Display,
		TextSize = 17,
		Color = Theme.Colors.AccentGold,
		Parent = evPanel,
	})
	eventSub = Components.MakeLabel({
		Text = "",
		Position = UDim2.fromOffset(0, 22),
		Size = UDim2.new(1, -96, 0, 20),
		Font = Theme.Fonts.Regular,
		TextSize = 12,
		Color = Theme.Colors.TextSecondary,
		Parent = evPanel,
	})
	local bBg, bFill = Components.MakeProgressBar(evPanel, UDim2.new(1, 0, 0, 12), Theme.Colors.AccentDanger)
	bBg.Position = UDim2.new(0, 0, 1, -12)
	bBg.Visible = false
	bossBarBg = bBg
	bossBarFill = bFill

	local fireBtn = Components.MakeNeonButton({
		Name = "FireBossBtn",
		Text = "⚡ BEAM!",
		Size = UDim2.fromOffset(88, 38),
		Position = UDim2.new(1, 0, 0, 2),
		AnchorPoint = Vector2.new(1, 0),
		Color = Theme.Colors.AccentDanger,
		TextColor = Theme.Colors.TextPrimary,
		TextSize = 12,
		Parent = evPanel,
		OnClick = function()
			cbs.OnClickSound()
			cbs.OnAttackBoss()
		end,
	})
	fireBtn.Visible = false
	bossFireBtn = fireBtn

	-- 4. Raid Alert Bar (flashes when your base is under attack! Responsive on mobile!)
	local rPanel = Components.MakeGlassPanel({
		Name = "RaidAlert",
		Size = UDim2.new(0.92, 0, 0, 52),
		Position = UDim2.new(0.5, 0, 0, 118),
		AnchorPoint = Vector2.new(0.5, 0),
		StrokeColor = Theme.Colors.StrokeDanger,
		Parent = parentGui,
	})
	local rConstraint = Instance.new("UISizeConstraint")
	rConstraint.MaxSize = Vector2.new(520, 52)
	rConstraint.MinSize = Vector2.new(260, 44)
	rConstraint.Parent = rPanel
	raidConstraintRef = rConstraint
	rPanel.Visible = false
	Components.AddPadding(rPanel, 14, 6)
	raidBanner = rPanel
	raidText = Components.MakeLabel({
		Text = "🚨 RAID ALERT!",
		Size = UDim2.new(1, -126, 1, 0),
		Font = Theme.Fonts.Heading,
		TextSize = 13,
		Color = Color3.fromRGB(255, 134, 152),
		Parent = rPanel,
	})
	Components.MakeNeonButton({
		Name = "DefendHomeBtn",
		Text = "DEFEND (B)",
		Size = UDim2.fromOffset(118, 36),
		Position = UDim2.new(1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Color = Theme.Colors.AccentDanger,
		TextColor = Theme.Colors.TextPrimary,
		TextSize = 13,
		Parent = rPanel,
		OnClick = function()
			cbs.OnClickSound()
			cbs.OnTeleportHome()
		end,
	})

	-- 5. Carrying Indicator Pill above bottom dock (responsive for 390x844 mobile portrait!)
	carryPill = Components.MakeGlassPanel({
		Name = "CarryPill",
		Size = UDim2.new(0.92, 0, 0, 38),
		Position = UDim2.new(0.5, 0, 1, -86),
		AnchorPoint = Vector2.new(0.5, 1),
		StrokeColor = Theme.Colors.StrokeSuccess,
		Radius = Theme.Radii.Pill,
		Parent = parentGui,
	})
	local cConstraint = Instance.new("UISizeConstraint")
	cConstraint.MinSize = Vector2.new(240, 32)
	cConstraint.MaxSize = Vector2.new(440, 38)
	cConstraint.Parent = carryPill
	carryConstraintRef = cConstraint
	carryPill.Visible = false
	carryText = Components.MakeLabel({
		Text = "",
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Heading,
		TextSize = 13,
		Color = Theme.Colors.AccentEmerald,
		AlignX = Enum.TextXAlignment.Center,
		Parent = carryPill,
	})

	-- 6. Global Announcement Ticker (rare spawns, prestiges, events)
	announceLbl = Components.MakeLabel({
		Name = "GlobalAnnounce",
		Text = "",
		Size = UDim2.new(0.75, 0, 0, 34),
		Position = UDim2.new(0.5, 0, 0.22, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Font = Theme.Fonts.Display,
		TextSize = 22,
		AlignX = Enum.TextXAlignment.Center,
		Parent = parentGui,
	})
	announceLbl.TextStrokeTransparency = 0.2
	announceLbl.Visible = false

	-- 7. Responsive Scrollable Bottom Navigation Dock (ALL 12 live systems — zero dead buttons! Min 48px touch height)
	local dock = Components.MakeGlassPanel({
		Name = "BottomDock",
		Size = UDim2.new(0.94, 0, 0, 64),
		Position = UDim2.new(0.5, 0, 1, -10),
		AnchorPoint = Vector2.new(0.5, 1),
		StrokeColor = Theme.Colors.StrokeSoft,
		Radius = Theme.Radii.Large,
		Parent = parentGui,
	})
	local dockConstraint = Instance.new("UISizeConstraint")
	dockConstraint.MinSize = Vector2.new(300, 52)
	dockConstraint.MaxSize = Vector2.new(1020, 66)
	dockConstraint.Parent = dock
	dockRef = dock
	dockConstraintRef = dockConstraint
	Components.AddPadding(dock, 8, 6)

	local dockScroll = Instance.new("ScrollingFrame")
	dockScroll.Name = "DockScroll"
	dockScroll.BackgroundTransparency = 1
	dockScroll.BorderSizePixel = 0
	dockScroll.Size = UDim2.fromScale(1, 1)
	dockScroll.CanvasSize = UDim2.fromOffset(0, 0)
	dockScroll.AutomaticCanvasSize = Enum.AutomaticSize.X
	dockScroll.ScrollingDirection = Enum.ScrollingDirection.X
	dockScroll.ScrollBarThickness = 2
	dockScroll.ScrollBarImageColor3 = Theme.Colors.AccentCyan
	dockScroll.Parent = dock

	local dockLayout = Instance.new("UIListLayout")
	dockLayout.FillDirection = Enum.FillDirection.Horizontal
	dockLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	dockLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	dockLayout.Padding = UDim.new(0, 6)
	dockLayout.Parent = dockScroll

	local tabs = {
		{ Id = "Base", Text = "🏗 BASE\n[1]", Col = Theme.Colors.AccentCyan },
		{ Id = "Inventory", Text = "🎒 BAG\n[2]", Col = Color3.fromRGB(78, 224, 255) },
		{ Id = "Codex", Text = "🐾 CODEX\n[3]", Col = Theme.Colors.AccentEmerald },
		{ Id = "Fusion", Text = "🧬 FUSE\n[4]", Col = Theme.Colors.AccentMagenta },
		{ Id = "Crafting", Text = "⚒ CRAFT\n[5]", Col = Color3.fromRGB(255, 186, 84) },
		{ Id = "Clans", Text = "🛡 CLAN\n[6]", Col = Color3.fromRGB(134, 178, 255) },
		{ Id = "Worlds", Text = "🌌 WORLDS\n[7]", Col = Color3.fromRGB(168, 128, 255) },
		{ Id = "Pvp", Text = "⚔ PVP\n[P]", Col = Color3.fromRGB(255, 112, 132) },
		{ Id = "Quests", Text = "🎯 QUESTS\n[8]", Col = Color3.fromRGB(98, 248, 214) },
		{ Id = "Shop", Text = "🛍 SHOP\n[9]", Col = Theme.Colors.AccentGold },
		{ Id = "Accessibility", Text = "♿ A11Y\n[0]", Col = Color3.fromRGB(162, 232, 188) },
		{ Id = "Settings", Text = "⚙ MENU", Col = Theme.Colors.AccentMuted },
	}
	for _, tab in ipairs(tabs) do
		local darkText = not (
			tab.Id == "Settings"
			or tab.Id == "Fusion"
			or tab.Id == "Worlds"
			or tab.Id == "Pvp"
		)
		Components.MakeNeonButton({
			Name = `Nav_{tab.Id}`,
			Text = tab.Text,
			Size = UDim2.fromOffset(76, 48),
			Color = tab.Col,
			TextColor = if darkText then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 10,
			Parent = dockScroll,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnTogglePanel(tab.Id)
			end,
		})
	end

	-- 8. Toast Notification Stack (top-right, cleanly below permanent Tutorial button & Season badge)
	local stack = Instance.new("Frame")
	stack.Name = "ToastStack"
	stack.BackgroundTransparency = 1
	stack.AnchorPoint = Vector2.new(1, 0)
	stack.Position = UDim2.new(1, -14, 0, 90)
	stack.Size = UDim2.fromOffset(290, 260)
	stack.Parent = parentGui
	local sLayout = Instance.new("UIListLayout")
	sLayout.Padding = UDim.new(0, 8)
	sLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	sLayout.Parent = stack
	toastStack = stack

	-- Apply initial viewport-aware layout + track live screen rotations / window resizes
	if viewportConn then
		pcall(function()
			viewportConn:Disconnect()
		end)
		viewportConn = nil
	end
	local cam = workspace.CurrentCamera
	local initVp = if cam
			and cam.ViewportSize
			and cam.ViewportSize.X > 0
		then cam.ViewportSize
		else Vector2.new(1280, 720)
	HudController.ApplyResponsiveLayout(initVp.X, initVp.Y)
	if cam and type((cam :: any).GetPropertyChangedSignal) == "function" then
		local okConn, conn = pcall(function()
			return cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				local vp = cam.ViewportSize
				if vp and vp.X > 0 and vp.Y > 0 then
					HudController.ApplyResponsiveLayout(vp.X, vp.Y)
				end
			end)
		end)
		if okConn and conn then
			viewportConn = conn
		end
	end
end

function HudController.GetTutorialButton(): TextButton?
	return tutorialHudBtn
end

function HudController.SetTutorialOpenState(open: boolean)
	tutorialIsOpen = open
	if tutorialHudBtn then
		tutorialHudBtn.Visible = true -- ALWAYS visible!
		tutorialHudBtn.BackgroundColor3 = if tutorialIsOpen
			then Theme.Colors.AccentCyan
			else Theme.Colors.AccentGold
	end
end

function HudController.UpdateState(snap: Types.ClientStateSnapshot)
	if energyLbl then
		energyLbl.Text = `⚡ {MathUtil.FormatCompact(snap.Energy)}`
	end
	if shardsLbl then
		shardsLbl.Text = `💎 {MathUtil.FormatCompact(snap.Shards)}`
	end
	if incomeLbl then
		incomeLbl.Text = `+{MathUtil.FormatCompact(snap.IncomePerSecond)}/s`
	end
	if vaultBtn then
		vaultBtn.Text = `🏦 VAULT: {MathUtil.FormatCompact(snap.VaultEnergy)}`
		vaultBtn.BackgroundColor3 = if snap.VaultEnergy > 0
			then Theme.Colors.AccentEmerald
			else Theme.Colors.AccentMuted
	end
	if tutorialHudBtn then
		tutorialHudBtn.Visible = true -- Permanent HUD button — NEVER hidden!
	end
	if tutorialBadgeLbl then
		local totalCh = #TutorialData.Chapters
		if snap.TutorialCompleted then
			tutorialBadgeLbl.Text = "✓"
			tutorialBadgeLbl.BackgroundColor3 = Theme.Colors.AccentEmerald
		else
			local curCh = TutorialData.GetChapterForServerStep(snap.OnboardingStep or 1, false)
			tutorialBadgeLbl.Text = `{curCh.Index}/{totalCh}`
			tutorialBadgeLbl.BackgroundColor3 = Theme.Colors.AccentCyan
		end
	end
	if shieldLbl then
		local activeRem = math.max(snap.ShieldRemaining, snap.ImmunityRemaining)
		if activeRem > 0 then
			shieldLbl.Text = `🛡 ON {MathUtil.FormatTimer(activeRem)}`
			shieldLbl.TextColor3 = Theme.Colors.AccentEmerald
		elseif snap.ShieldCooldown > 0 then
			shieldLbl.Text = `🛡 CD {MathUtil.FormatTimer(snap.ShieldCooldown)}`
			shieldLbl.TextColor3 = Theme.Colors.AccentGold
		else
			shieldLbl.Text = "🛡 READY (F)"
			shieldLbl.TextColor3 = Theme.Colors.AccentCyan
		end
	end

	if guideBanner and guideText then
		local stepDef = QuestsConfig.GetTutorialStep(snap.OnboardingStep)
		if not snap.TutorialCompleted and stepDef then
			guideBanner.Visible = true
			local locale = if snap.Settings then snap.Settings.PreferredLocale else "de"
			local ch = TutorialData.GetChapterForServerStep(snap.OnboardingStep, false)
			guideText.Text = `{ch.Icon} {TutorialData.Pick(ch.Title, locale)}: {TutorialData.Pick(
				ch.ShortGoal,
				locale
			)} (+{stepDef.RewardEnergy} ⚡ +{stepDef.RewardShards} 💎)`
			if guideBarFill then
				local ratio =
					math.clamp((snap.OnboardingStep - 1) / math.max(1, #QuestsConfig.TutorialSteps), 0.08, 1)
				guideBarFill.Size = UDim2.fromScale(ratio, 1)
			end
		else
			guideBanner.Visible = false
		end
	end

	if goalPill and goalTitleLbl and goalFill then
		if snap.ServerMission and snap.ServerMission.HypeRemaining > 0 then
			goalTitleLbl.Text =
				`🔥 2X SERVER HYPE! ({MathUtil.FormatTimer(snap.ServerMission.HypeRemaining)})`
			goalTitleLbl.TextColor3 = Theme.Colors.AccentGold
			goalFill.BackgroundColor3 = Theme.Colors.AccentGold
			goalFill.Size = UDim2.fromScale(1, 1)
		elseif snap.NextGoal then
			goalTitleLbl.Text = `🎯 {snap.NextGoal.Title} ({snap.NextGoal.ProgressText})`
			goalTitleLbl.TextColor3 = Theme.Colors.TextPrimary
			goalFill.BackgroundColor3 = Theme.Colors.AccentCyan
			goalFill.Size = UDim2.fromScale(math.clamp(snap.NextGoal.Ratio, 0, 1), 1)
		end
	end

	if statusBadgesLbl then
		local parts: { string } = {}
		if snap.ActiveSeason then
			table.insert(parts, snap.ActiveSeason.Badge)
		end
		if snap.FriendBonusPercent > 0 then
			table.insert(parts, `👥 +{snap.FriendBonusPercent}% FRIENDS`)
		end
		statusBadgesLbl.Text = table.concat(parts, "  •  ")
	end

	if carryPill and carryText then
		if snap.CarryingText and #snap.CarryingText > 0 then
			carryPill.Visible = true
			carryText.Text = snap.CarryingText
		else
			carryPill.Visible = false
		end
	end

	HudController.UpdateEvent(snap.ActiveEvent)
end

function HudController.UpdateEvent(evt: Types.ActiveEventState?)
	if not eventBanner then
		return
	end
	if not evt then
		eventBanner.Visible = false
		return
	end
	eventBanner.Visible = true
	local rem = math.max(0, evt.EndsAt - os.clock())
	if eventTitle then
		eventTitle.Text = `🌟 {evt.Name} ({MathUtil.FormatTimer(rem)})`
		eventTitle.TextColor3 = Theme.FromRGBArray(evt.Color)
	end
	if eventSub then
		eventSub.Text = evt.Description
	end

	local isBoss = evt.BossMaxHealth ~= nil and (evt.BossMaxHealth :: number) > 0
	if bossBarBg and bossBarFill and bossFireBtn then
		bossBarBg.Visible = isBoss
		bossFireBtn.Visible = isBoss
		if isBoss then
			local ratio = math.clamp((evt.BossHealth or 0) / (evt.BossMaxHealth :: number), 0, 1)
			bossBarFill.Size = UDim2.fromScale(ratio, 1)
		end
	end
end

function HudController.SetRaidAlert(message: string, active: boolean)
	if not raidBanner or not raidText then
		return
	end
	raidBanner.Visible = active
	raidText.Text = message
end

function HudController.ShowGlobalAnnouncement(message: string, colorRgb: { number }?)
	if not announceLbl then
		return
	end
	announceLbl.Text = message
	announceLbl.TextColor3 = if colorRgb then Theme.FromRGBArray(colorRgb) else Theme.Colors.AccentGold
	announceLbl.TextTransparency = 0
	announceLbl.TextStrokeTransparency = 0.2
	announceLbl.Visible = true
	task.delay(4.2, function()
		if announceLbl and announceLbl.Text == message then
			local tw = TweenService:Create(announceLbl, TweenInfo.new(0.6), {
				TextTransparency = 1,
				TextStrokeTransparency = 1,
			})
			tw:Play()
			tw.Completed:Connect(function()
				if announceLbl and announceLbl.Text == message then
					announceLbl.Visible = false
				end
			end)
		end
	end)
end

function HudController.PushToast(title: string, body: string, kind: string?)
	if not toastStack then
		return
	end
	local strokeCol = Theme.Colors.StrokeCyan
	if kind == "success" then
		strokeCol = Theme.Colors.StrokeSuccess
	elseif kind == "gold" then
		strokeCol = Theme.Colors.StrokeGold
	elseif kind == "danger" then
		strokeCol = Theme.Colors.StrokeDanger
	elseif kind == "warning" then
		strokeCol = Theme.Colors.AccentGold
	end

	local toast = Components.MakeGlassPanel({
		Name = "Toast",
		Size = UDim2.new(1, 0, 0, 56),
		StrokeColor = strokeCol,
		Radius = Theme.Radii.Medium,
		Transparency = 0.08,
		Parent = toastStack,
	})
	Components.AddPadding(toast, 12, 6)

	Components.MakeLabel({
		Text = title,
		Size = UDim2.new(1, 0, 0, 19),
		Font = Theme.Fonts.Heading,
		TextSize = 13,
		Color = strokeCol,
		Parent = toast,
	})
	Components.MakeLabel({
		Text = body,
		Position = UDim2.fromOffset(0, 19),
		Size = UDim2.new(1, 0, 0, 26),
		Font = Theme.Fonts.Regular,
		TextSize = 11,
		Color = Theme.Colors.TextPrimary,
		Parent = toast,
	})

	task.delay(3.8, function()
		if toast.Parent then
			toast:Destroy()
		end
	end)
end

return HudController
