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

local energyLbl: TextLabel? = nil
local shardsLbl: TextLabel? = nil
local incomeLbl: TextLabel? = nil
local shieldLbl: TextLabel? = nil
local vaultBtn: TextButton? = nil
local tutorialHudBtn: TextButton? = nil
local tutorialBadgeLbl: TextLabel? = nil
local guideBanner: Frame? = nil
local guideText: TextLabel? = nil
local guideBarFill: Frame? = nil
local goalPill: Frame? = nil
local goalTitleLbl: TextLabel? = nil
local goalFill: Frame? = nil
local statusBadgesLbl: TextLabel? = nil
local carryPill: Frame? = nil
local carryText: TextLabel? = nil
local eventBanner: Frame? = nil
local eventTitle: TextLabel? = nil
local eventSub: TextLabel? = nil
local bossBarBg: Frame? = nil
local bossBarFill: Frame? = nil
local bossFireBtn: TextButton? = nil
local raidBanner: Frame? = nil
local raidText: TextLabel? = nil
local announceLbl: TextLabel? = nil
local toastStack: Frame? = nil
local tutorialIsOpen = false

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
	local topConstraint = Instance.new("UISizeConstraint")
	topConstraint.MinSize = Vector2.new(320, 50)
	topConstraint.MaxSize = Vector2.new(668, 58)
	topConstraint.Parent = topBar
	Components.AddPadding(topBar, 10, 6)

	local topLayout = Instance.new("UIListLayout")
	topLayout.FillDirection = Enum.FillDirection.Horizontal
	topLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	topLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	topLayout.Padding = UDim.new(0, 8)
	topLayout.Parent = topBar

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
	guideConstraint.MinSize = Vector2.new(290, 40)
	guideConstraint.MaxSize = Vector2.new(580, 44)
	guideConstraint.Parent = guideBanner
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
		Size = UDim2.fromOffset(76, 28),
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
		Size = UDim2.fromOffset(54, 28),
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
	evConstraint.MinSize = Vector2.new(240, 68)
	evConstraint.Parent = evPanel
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
	rConstraint.MinSize = Vector2.new(260, 48)
	rConstraint.Parent = rPanel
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

	-- 5. Carrying Indicator Pill above bottom dock
	carryPill = Components.MakeGlassPanel({
		Name = "CarryPill",
		Size = UDim2.fromOffset(440, 38),
		Position = UDim2.new(0.5, 0, 1, -86),
		AnchorPoint = Vector2.new(0.5, 1),
		StrokeColor = Theme.Colors.StrokeSuccess,
		Radius = Theme.Radii.Pill,
		Parent = parentGui,
	})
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
	dockConstraint.MinSize = Vector2.new(310, 62)
	dockConstraint.MaxSize = Vector2.new(1020, 66)
	dockConstraint.Parent = dock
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
