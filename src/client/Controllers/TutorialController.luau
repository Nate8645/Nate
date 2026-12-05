--!strict
--[[
	TutorialController.luau
	STEAL & SURVIVE 2027 (v2.1.0-rc1 — PREMIUM GAME DESIGN EDITION)
	Complete interactive tutorial overlay + animated 3D floating direction arrow & waypoint beam:
	  • Toggleable anytime with [H] (PC), permanent HUD [📖 GUIDE] button (Phone/Tablet),
	    or [View/Select] (Gamepad Controller). Closes cleanly with [Esc] / [B].
	  • 3 rich tabs: Interactive Steps (6 chapters), Device Controls (PC/Phone/Tablet/Controller),
	    and Game Systems Encyclopedia (incl. Fair-Play Steal & Defense!).
	  • Automatic activation for brand-new players (non-blocking — move immediately!).
	  • Live animated 3D chevron direction arrow + Beam inside workspace.CurrentCamera
	    (client-only, SmoothPlastic, CanCollide=false, CastShadow=false -> ZERO Z-fighting!).
	  • Replay or Skip anytime via server-authoritative RestartTutorial / SkipTutorial remotes.
	  • Mobile Low-Graphics throttle & ReducedMotion compliance.
]]

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Types = require(Shared:WaitForChild("Types"))
local TutorialData = require(Shared:WaitForChild("Config"):WaitForChild("TutorialData"))

local UI = ReplicatedStorage:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Components = require(UI:WaitForChild("Components"))

-- Optional vendored fraktality/spr (MIT) for smooth spring panel transition
local spr: any = nil
do
	local vendor = Shared:FindFirstChild("Vendor")
	local sprMod = if vendor then vendor:FindFirstChild("spr") else nil
	if sprMod and sprMod:IsA("ModuleScript") then
		local ok, mod = pcall(require, sprMod)
		if ok and type(mod) == "table" then
			spr = mod
		end
	end
end

export type TutorialCallbacks = {
	OnSkipTutorial: () -> (),
	OnRestartTutorial: () -> (),
	OnOpenPanel: (panelName: string) -> (),
	OnTeleportHome: () -> (),
	OnCollectVault: () -> (),
	OnActivateShield: () -> (),
	OnPlaySound: (key: string) -> (),
	OnOpenChanged: ((isOpen: boolean) -> ())?,
}

export type DeviceKind = "PC" | "Phone" | "Tablet" | "Gamepad"
export type TabKind = "Steps" | "Controls" | "Systems"

local TutorialController = {}

local localPlayer = Players.LocalPlayer
local cbs: TutorialCallbacks = {} :: any

local overlay: Frame? = nil
local progressPillLbl: TextLabel? = nil
local progressFill: Frame? = nil
local contentScroll: ScrollingFrame? = nil
local tabBtns: { [string]: TextButton } = {}
local arrowToggleBtn: TextButton? = nil
local langToggleBtn: TextButton? = nil
local skipBtn: TextButton? = nil
local replayBtn: TextButton? = nil
local prevBtn: TextButton? = nil
local nextBtn: TextButton? = nil
local pagerLbl: TextLabel? = nil

local isOpen = false
local activeTab: TabKind = "Steps"
local selectedChapterIdx = 1
local deviceView: DeviceKind = "PC"
local activeLocale = "de"
local arrowEnabled = Constants.DEFAULT_TUTORIAL_ARROW_ENABLED
local lowGraphicsMode = false
local reducedMotion = false
local autoGuidedOnce = false
local lastSnapshot: Types.ClientStateSnapshot? = nil

-- Client-only 3D animated direction arrow & waypoint beam (stored in CurrentCamera -> zero world pollution!)
local guideFolder: Folder? = nil
local arrowShaft: Part? = nil
local arrowWingL: Part? = nil
local arrowWingR: Part? = nil
local targetPin: Part? = nil
local guideBeam: Beam? = nil
local distBillboard: BillboardGui? = nil
local distLabel: TextLabel? = nil
local hbConn: RBXScriptConnection? = nil
local frameCount = 0

local function detectDefaultDevice(): DeviceKind
	if UserInputService.GamepadEnabled and not UserInputService.TouchEnabled then
		return "Gamepad"
	end
	if UserInputService.TouchEnabled then
		local cam = workspace.CurrentCamera
		local vp = if cam then cam.ViewportSize else Vector2.new(800, 450)
		if math.min(vp.X, vp.Y) >= 620 or vp.X >= 1000 then
			return "Tablet"
		end
		return "Phone"
	end
	return "PC"
end

local function t(lt: TutorialData.LocalizedText): string
	return TutorialData.Pick(lt, activeLocale)
end

local function loc(de: string, en: string): string
	return if activeLocale == "en" then en else de
end

local function clearScroll()
	if not contentScroll then
		return
	end
	for _, child in ipairs(contentScroll:GetChildren()) do
		if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end
end

local function isChapterDone(ch: TutorialData.TutorialChapter, snap: Types.ClientStateSnapshot?): boolean
	if not snap then
		return false
	end
	if ch.ServerStep == 0 then
		return (snap.PlotIndex or 0) > 0
	end
	if snap.TutorialCompleted then
		return true
	end
	return (snap.OnboardingStep or 1) > ch.ServerStep
end

local function isChapterCurrent(ch: TutorialData.TutorialChapter, snap: Types.ClientStateSnapshot?): boolean
	if not snap or snap.TutorialCompleted then
		return false
	end
	if ch.ServerStep == 0 then
		return (snap.PlotIndex or 0) <= 0
	end
	return (snap.OnboardingStep or 1) == ch.ServerStep
end

local function getCompletedChapterCount(snap: Types.ClientStateSnapshot?): number
	if not snap then
		return 0
	end
	local count = 0
	for _, ch in ipairs(TutorialData.Chapters) do
		if isChapterDone(ch, snap) then
			count += 1
		end
	end
	return count
end

local function findOwnBaseModel(plotIndex: number): Model?
	local bases = workspace:FindFirstChild("SS27_Bases")
	if bases then
		local byUid = bases:FindFirstChild(`Base_{localPlayer.UserId}`)
		if byUid and byUid:IsA("Model") then
			return byUid
		end
		for _, child in ipairs(bases:GetChildren()) do
			if child:IsA("Model") then
				if
					child:GetAttribute("OwnerUserId") == localPlayer.UserId
					or (plotIndex > 0 and child:GetAttribute("PlotIndex") == plotIndex)
				then
					return child
				end
			end
		end
	end
	return nil
end

local function findPlotPadPos(plotIndex: number): Vector3?
	if plotIndex <= 0 then
		return nil
	end
	local world = workspace:FindFirstChild("SS27_World")
	if not world then
		return nil
	end
	local plots = world:FindFirstChild("PlotPads") or world:FindFirstChild("PlayerPlots")
	if plots then
		local pad = plots:FindFirstChild(`PlotPad_{plotIndex}`)
		if pad and pad:IsA("BasePart") then
			return pad.Position + Vector3.new(0, 4.0, 0)
		end
	end
	-- Fallback geometric ring position matching WorldBuilder plot layout
	local ang = ((plotIndex - 1) / Constants.MAX_PLAYERS_PER_SERVER) * math.pi * 2
	return Vector3.new(
		math.cos(ang) * Constants.PLOT_RING_RADIUS,
		4.0,
		math.sin(ang) * Constants.PLOT_RING_RADIUS
	)
end

local function findNearestWildCreaturePos(origin: Vector3): Vector3?
	local bestPos: Vector3? = nil
	local bestDist = math.huge
	for _, inst in ipairs(CollectionService:GetTagged(Constants.TAG_WILD_CREATURE)) do
		if inst:IsA("Model") and inst.Parent then
			local pp = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
			if pp then
				local d = (pp.Position - origin).Magnitude
				if d < bestDist then
					bestDist = d
					bestPos = pp.Position + Vector3.new(0, 3.0, 0)
				end
			end
		end
	end
	return bestPos
end

--- Computes the active 3D objective position, display label & accent color for the direction arrow.
function TutorialController.ComputeCurrentTargetPosition(origin: Vector3?): (Vector3?, string, Color3)
	local snap = lastSnapshot
	local fromPos = origin or Vector3.new(0, 6, 34)
	if not snap then
		return Vector3.new(0, 4.5, 0), loc("🐾 NEXUS RIFT", "🐾 NEXUS RIFT"), Theme.Colors.AccentCyan
	end

	-- Priority override: while actively carrying a wild creature, ALWAYS point straight to own Drop-Pad!
	if type(snap.CarryingText) == "string" and #snap.CarryingText > 0 then
		local base = findOwnBaseModel(snap.PlotIndex or 0)
		local dep = if base then base:FindFirstChild("DepositPad", true) else nil
		if dep and dep:IsA("BasePart") then
			return dep.Position + Vector3.new(0, 3.5, 0),
				loc("📦 DROP-PAD (HEIM)", "📦 DROP-PAD (HOME)"),
				Theme.Colors.AccentEmerald
		end
		local padPos = findPlotPadPos(snap.PlotIndex or 0)
		if padPos then
			return padPos, loc("🏠 DEINE BASIS", "🏠 YOUR BASE"), Theme.Colors.AccentEmerald
		end
	end

	local ch = TutorialData.GetChapterForServerStep(snap.OnboardingStep or 1, snap.TutorialCompleted)
	local col = Theme.FromRGBArray(ch.ColorRgb)
	if snap.TutorialCompleted then
		return nil, "", col
	end

	if ch.TargetKind == "WildCreature" then
		local wildPos = findNearestWildCreaturePos(fromPos)
		if wildPos then
			return wildPos, loc("🐾 WILDE KREATUR [E]", "🐾 WILD CREATURE [E]"), col
		end
		return Vector3.new(0, 4.5, 0), loc("🐾 NEXUS-MITTE", "🐾 CENTRAL NEXUS"), col
	elseif ch.TargetKind == "DepositPad" then
		local base = findOwnBaseModel(snap.PlotIndex or 0)
		local dep = if base then base:FindFirstChild("DepositPad", true) else nil
		if dep and dep:IsA("BasePart") then
			return dep.Position + Vector3.new(0, 3.5, 0), loc("📦 DROP-PAD", "📦 DROP-PAD"), col
		end
		return findPlotPadPos(snap.PlotIndex or 0), loc("🏠 DEINE BASIS", "🏠 YOUR BASE"), col
	elseif ch.TargetKind == "Vault" then
		local base = findOwnBaseModel(snap.PlotIndex or 0)
		local v = if base
			then (base:FindFirstChild("VaultGlass", true) or base:FindFirstChild("VaultBase", true))
			else nil
		if v and v:IsA("BasePart") then
			return v.Position + Vector3.new(0, 4.0, 0), loc("⚡ VAULT [C]", "⚡ VAULT [C]"), col
		end
		return findPlotPadPos(snap.PlotIndex or 0), loc("⚡ BASIS-VAULT [C]", "⚡ BASE VAULT [C]"), col
	elseif ch.TargetKind == "BasePanel" then
		return findPlotPadPos(snap.PlotIndex or 0), loc("🏗 UPGRADE [1]", "🏗 UPGRADE [1]"), col
	elseif ch.TargetKind == "ShieldOrRaid" then
		return findPlotPadPos(snap.PlotIndex or 0), loc("🛡 SCHILD [F]", "🛡 SHIELD [F]"), col
	end

	return findPlotPadPos(snap.PlotIndex or 0), loc("🏠 DEINE BASIS", "🏠 YOUR BASE"), col
end

local function ensure3DGuide()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	if guideFolder and guideFolder.Parent == cam then
		return
	end
	if guideFolder then
		guideFolder:Destroy()
	end

	local f = Instance.new("Folder")
	f.Name = "SS27_TutorialGuide"
	f.Parent = cam
	guideFolder = f

	local function mkChevronPart(name: string, size: Vector3): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.Material = Enum.Material.SmoothPlastic -- Zero Neon/ForceField/Glass for flicker-free stability!
		p.Color = Theme.Colors.AccentGold
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Transparency = 0.08
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = f
		return p
	end

	-- v3.0.0-rc3.1: Sleek, tasteful guide compass dart (~40% slimmer so it never dominates the avatar!)
	arrowShaft = mkChevronPart("ArrowShaft", Vector3.new(0.26, 0.15, 1.05))
	arrowWingL = mkChevronPart("ArrowWingL", Vector3.new(0.24, 0.15, 0.72))
	arrowWingR = mkChevronPart("ArrowWingR", Vector3.new(0.24, 0.15, 0.72))

	local att0 = Instance.new("Attachment")
	att0.Name = "ArrowAtt"
	att0.Parent = arrowShaft

	local pin = Instance.new("Part")
	pin.Name = "GuideTargetPin"
	pin.Size = Vector3.new(0.5, 0.5, 0.5)
	pin.Transparency = 1
	pin.Anchored = true
	pin.CanCollide = false
	pin.CanQuery = false
	pin.CanTouch = false
	pin.CastShadow = false
	pin.Parent = f
	targetPin = pin

	local att1 = Instance.new("Attachment")
	att1.Name = "TargetAtt"
	att1.Parent = pin

	local beam = Instance.new("Beam")
	beam.Name = "TutorialWaypointBeam"
	beam.Attachment0 = att0
	beam.Attachment1 = att1
	beam.Width0 = 0.12
	beam.Width1 = 0.20
	beam.FaceCamera = true
	beam.LightEmission = 0
	beam.Segments = 8
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(0.8, 0.45),
		NumberSequenceKeypoint.new(1, 0.85),
	})
	beam.Color = ColorSequence.new(Theme.Colors.AccentGold)
	beam.Parent = f
	guideBeam = beam

	local bb = Instance.new("BillboardGui")
	bb.Name = "GuideDistanceGui"
	bb.Size = UDim2.fromOffset(210, 34)
	bb.StudsOffset = Vector3.new(0, 1.65, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 260
	bb.Parent = arrowShaft
	distBillboard = bb

	local lbl = Instance.new("TextLabel")
	lbl.Name = "DistanceText"
	lbl.BackgroundColor3 = Theme.Colors.PanelBg
	lbl.BackgroundTransparency = 0.18
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.Font = Theme.Fonts.Heading
	lbl.TextSize = 12
	lbl.TextColor3 = Theme.Colors.AccentGold
	lbl.TextStrokeTransparency = 0.35
	lbl.Text = ""
	lbl.Parent = bb
	Components.AddCorner(lbl, Theme.Radii.Pill)
	Components.AddStroke(lbl, Theme.Colors.StrokeGold, 1.4, 0.2)
	distLabel = lbl
end

local function hide3DGuide()
	if arrowShaft then
		arrowShaft.Transparency = 1
	end
	if arrowWingL then
		arrowWingL.Transparency = 1
	end
	if arrowWingR then
		arrowWingR.Transparency = 1
	end
	if guideBeam then
		guideBeam.Enabled = false
	end
	if distBillboard then
		distBillboard.Enabled = false
	end
end

function TutorialController.Update3DGuide(nowClock: number?)
	if not arrowEnabled or not localPlayer then
		hide3DGuide()
		return
	end
	local char = localPlayer.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") then
		hide3DGuide()
		return
	end

	local targetPos, label, color = TutorialController.ComputeCurrentTargetPosition(root.Position)
	if not targetPos then
		hide3DGuide()
		return
	end

	ensure3DGuide()
	if not arrowShaft or not arrowWingL or not arrowWingR or not targetPin then
		return
	end

	local flatDelta = Vector3.new(targetPos.X - root.Position.X, 0, targetPos.Z - root.Position.Z)
	local dist = flatDelta.Magnitude
	if dist < 4.5 then
		-- Already right at the objective — keep distance tag crisp without spinning jitter
		hide3DGuide()
		return
	end

	local dir = flatDelta.Unit
	local tNow = nowClock or os.clock()
	local bob = if reducedMotion then 0 else math.sin(tNow * 3.8) * 0.28
	local forwardOffset = 4.6 + (if reducedMotion then 0 else math.sin(tNow * 3.8) * 0.22)
	local arrowPos = root.Position + dir * forwardOffset + Vector3.new(0, 1.35 + bob, 0)
	local aimCF = CFrame.lookAt(arrowPos, arrowPos + dir)

	arrowShaft.Color = color
	arrowWingL.Color = color
	arrowWingR.Color = color
	arrowShaft.Transparency = 0.08
	arrowWingL.Transparency = 0.08
	arrowWingR.Transparency = 0.08

	arrowShaft.CFrame = aimCF
	-- Cleanly separated chevron wings pointing forward along -Z
	arrowWingL.CFrame = aimCF * CFrame.new(-0.52, 0, -0.78) * CFrame.Angles(0, math.rad(-42), 0)
	arrowWingR.CFrame = aimCF * CFrame.new(0.52, 0, -0.78) * CFrame.Angles(0, math.rad(42), 0)
	targetPin.CFrame = CFrame.new(targetPos)

	if guideBeam then
		guideBeam.Enabled = not lowGraphicsMode and dist > 10
		guideBeam.Color = ColorSequence.new(color)
	end
	if distBillboard and distLabel then
		distBillboard.Enabled = true
		local meters = math.max(1, math.floor(dist * 0.28 + 0.5)) -- Roblox 1 stud ≈ 0.28 m
		distLabel.Text = `➜ {meters}m • {label}`
		distLabel.TextColor3 = color
	end
end

local function runChapterAction(actionId: string?)
	if not actionId then
		return
	end
	if cbs.OnPlaySound then
		cbs.OnPlaySound("ui_click")
	end
	if actionId == "TeleportHome" then
		TutorialController.Close()
		if cbs.OnTeleportHome then
			cbs.OnTeleportHome()
		end
	elseif actionId == "FocusArrow" then
		arrowEnabled = true
		TutorialController.Close()
		TutorialController.Update3DGuide()
	elseif actionId == "CollectVault" then
		if cbs.OnCollectVault then
			cbs.OnCollectVault()
		end
	elseif actionId == "OpenBase" then
		TutorialController.Close()
		if cbs.OnOpenPanel then
			cbs.OnOpenPanel("Base")
		end
	elseif actionId == "ActivateShield" then
		TutorialController.Close()
		if cbs.OnActivateShield then
			cbs.OnActivateShield()
		end
	end
end

local function updateFooterAndTabs()
	for id, btn in pairs(tabBtns) do
		local isSel = (id == activeTab)
		btn.BackgroundColor3 = if isSel then Theme.Colors.AccentCyan else Theme.Colors.PanelCard
		btn.TextColor3 = if isSel then Theme.Colors.TextDark else Theme.Colors.TextPrimary
	end
	if arrowToggleBtn then
		arrowToggleBtn.Text = if arrowEnabled
			then loc("🧭 PFEIL: AN", "🧭 ARROW: ON")
			else loc("🧭 PFEIL: AUS", "🧭 ARROW: OFF")
		arrowToggleBtn.BackgroundColor3 = if arrowEnabled
			then Theme.Colors.AccentEmerald
			else Theme.Colors.AccentMuted
	end
	if langToggleBtn then
		langToggleBtn.Text = if activeLocale == "en" then "🌐 EN" else "🌐 DE"
	end
	if skipBtn then
		local done = lastSnapshot ~= nil and lastSnapshot.TutorialCompleted == true
		skipBtn.Text = if done
			then loc("✓ SCHLIESSEN", "✓ DONE")
			else loc("⏭ ÜBERSPRINGEN", "⏭ SKIP")
		skipBtn.BackgroundColor3 = if done then Theme.Colors.AccentEmerald else Theme.Colors.AccentMuted
		skipBtn.TextColor3 = if done then Theme.Colors.TextDark else Theme.Colors.TextPrimary
	end
	if replayBtn then
		replayBtn.Text = loc("↺ WIEDERHOLEN", "↺ REPLAY")
	end

	local totalCh = #TutorialData.Chapters
	local doneCount = getCompletedChapterCount(lastSnapshot)
	local totalE, totalS = TutorialData.GetTotalRewards()
	if progressPillLbl then
		progressPillLbl.Text = if lastSnapshot and lastSnapshot.TutorialCompleted
			then loc(
				`✅ ABGESCHLOSSEN ({totalCh}/{totalCh}) • [H] = Guide`,
				`✅ COMPLETED ({totalCh}/{totalCh}) • [H] = Guide`
			)
			else loc(
				`FORTSCHRITT {doneCount}/{totalCh} • GRATIS: +{totalE} ⚡ +{totalS} 💎`,
				`PROGRESS {doneCount}/{totalCh} • FREE: +{totalE} ⚡ +{totalS} 💎`
			)
	end
	if progressFill then
		progressFill.Size = UDim2.fromScale(math.clamp(doneCount / math.max(1, totalCh), 0, 1), 1)
	end

	local showPager = (activeTab == "Steps")
	if prevBtn then
		prevBtn.Visible = showPager
		prevBtn.Text = loc("◀ ZURÜCK", "◀ PREV")
	end
	if nextBtn then
		nextBtn.Visible = showPager
		nextBtn.Text = loc("WEITER ▶", "NEXT ▶")
	end
	if pagerLbl then
		pagerLbl.Visible = showPager
		pagerLbl.Text = `{selectedChapterIdx} / {totalCh}`
	end
end

local function renderStepsTab()
	if not contentScroll then
		return
	end
	local snap = lastSnapshot
	local isReplayAny = snap ~= nil
		and snap.TutorialRewardsClaimed ~= nil
		and snap.TutorialRewardsClaimed["step_1"] == true
		and not snap.TutorialCompleted

	if isReplayAny then
		local banner = Components.MakeBadge({
			Name = "ReplayNotice",
			Text = loc(
				"↺ WIEDERHOLUNGS-MODUS AKTIV — Bereits erhaltene Belohnungen bleiben gesperrt (Fair-Play).",
				"↺ REPLAY MODE ACTIVE — Previously claimed step rewards stay locked (Fair-Play)."
			),
			Size = UDim2.new(1, 0, 0, 28),
			Color = Color3.fromRGB(48, 42, 22),
			TextColor = Theme.Colors.AccentGold,
			StrokeColor = Theme.Colors.StrokeGold,
			Parent = contentScroll,
		})
		banner.LayoutOrder = 0
	end

	for idx, ch in ipairs(TutorialData.Chapters) do
		local done = isChapterDone(ch, snap)
		local current = isChapterCurrent(ch, snap)
		local isSelected = (idx == selectedChapterIdx)
		local accent = Theme.FromRGBArray(ch.ColorRgb)
		local claimedBefore = snap ~= nil
			and snap.TutorialRewardsClaimed ~= nil
			and ch.ServerStep > 0
			and snap.TutorialRewardsClaimed[`step_{ch.ServerStep}`] == true

		local cardH = if isSelected then 142 else 74
		local card = Instance.new("Frame")
		card.Name = `TutChapter_{ch.Id}`
		card.Size = UDim2.new(1, 0, 0, cardH)
		card.BackgroundColor3 = if isSelected then Theme.Colors.PanelSurface else Theme.Colors.PanelCard
		card.BorderSizePixel = 0
		card.LayoutOrder = idx
		card.Parent = contentScroll
		Components.AddCorner(card, Theme.Radii.Medium)
		Components.AddStroke(
			card,
			if current
				then Theme.Colors.StrokeGold
				elseif done then Theme.Colors.StrokeSuccess
				elseif isSelected then accent
				else Theme.Colors.StrokeSoft,
			if current or isSelected then 2.2 else 1.2,
			if current or isSelected then 0.08 else 0.35
		)
		Components.AddPadding(card, 12, 8)

		local statusTxt = if done
			then loc("✅ ERLEDIGT", "✅ DONE")
			elseif current then loc("▶ AKTIV", "▶ ACTIVE")
			else loc("○ OFFEN", "○ NEXT")
		local statusCol = if done
			then Theme.Colors.AccentEmerald
			elseif current then Theme.Colors.AccentGold
			else Theme.Colors.TextSecondary

		Components.MakeLabel({
			Name = "ChapterTitle",
			Text = `{ch.Icon} {t(ch.Title)}`,
			Size = UDim2.new(1, -138, 0, 24),
			Font = Theme.Fonts.Heading,
			TextSize = 14,
			Color = if isSelected then accent else Theme.Colors.TextPrimary,
			Parent = card,
		})

		local rewardStr = if ch.RewardEnergy > 0
			then (if claimedBefore
				then loc("✓ Erhalten", "✓ Claimed")
				else `+{ch.RewardEnergy} ⚡ +{ch.RewardShards} 💎`)
			else loc("Auto-Start", "Auto-Start")

		Components.MakeLabel({
			Name = "StatusReward",
			Text = `{statusTxt} • {rewardStr}`,
			Size = UDim2.fromOffset(195, 22),
			Position = UDim2.new(1, 0, 0, 1),
			AnchorPoint = Vector2.new(1, 0),
			Font = Theme.Fonts.Body,
			TextSize = 11,
			Color = statusCol,
			AlignX = Enum.TextXAlignment.Right,
			Parent = card,
		})

		Components.MakeLabel({
			Name = "ShortGoal",
			Text = t(ch.ShortGoal),
			Position = UDim2.fromOffset(0, 24),
			Size = UDim2.new(1, -96, 0, 20),
			Font = Theme.Fonts.Regular,
			TextSize = 12,
			Color = Theme.Colors.TextSecondary,
			Parent = card,
		})

		if not isSelected then
			Components.MakeNeonButton({
				Name = `Expand_{ch.Id}`,
				Text = loc("DETAILS", "DETAILS"),
				Size = UDim2.fromOffset(82, 30),
				Position = UDim2.new(1, 0, 1, -4),
				AnchorPoint = Vector2.new(1, 1),
				Color = Theme.Colors.AccentMuted,
				TextColor = Theme.Colors.TextPrimary,
				TextSize = 10,
				Parent = card,
				OnClick = function()
					if cbs.OnPlaySound then
						cbs.OnPlaySound("ui_click")
					end
					selectedChapterIdx = idx
					TutorialController.Refresh()
				end,
			})
		else
			Components.MakeLabel({
				Name = "Description",
				Text = t(ch.Description),
				Position = UDim2.fromOffset(0, 46),
				Size = UDim2.new(1, 0, 0, 48),
				Font = Theme.Fonts.Regular,
				TextSize = 11,
				Color = Theme.Colors.TextPrimary,
				Parent = card,
			})

			local tipText = if deviceView == "Gamepad"
				then t(ch.TipGamepad)
				elseif deviceView == "Phone" or deviceView == "Tablet" then t(ch.TipTouch)
				else t(ch.TipPC)

			Components.MakeLabel({
				Name = "DeviceTip",
				Text = `💡 {tipText}`,
				Position = UDim2.new(0, 0, 1, -28),
				Size = UDim2.new(1, -142, 0, 26),
				Font = Theme.Fonts.Body,
				TextSize = 11,
				Color = Theme.Colors.AccentGold,
				Parent = card,
			})

			if ch.ActionId and ch.ActionLabel then
				local aid = ch.ActionId
				Components.MakeNeonButton({
					Name = `Act_{ch.Id}`,
					Text = t(ch.ActionLabel),
					Size = UDim2.fromOffset(132, 30),
					Position = UDim2.new(1, 0, 1, -2),
					AnchorPoint = Vector2.new(1, 1),
					Color = accent,
					TextColor = Theme.Colors.TextDark,
					TextSize = 11,
					Parent = card,
					OnClick = function()
						runChapterAction(aid)
					end,
				})
			end
		end
	end
end

local function renderControlsTab()
	if not contentScroll then
		return
	end

	-- Device switcher row (PC / Smartphone / Tablet / Controller)
	local devBar = Instance.new("Frame")
	devBar.Name = "DeviceSwitcher"
	devBar.BackgroundTransparency = 1
	devBar.Size = UDim2.new(1, 0, 0, 38)
	devBar.LayoutOrder = 0
	devBar.Parent = contentScroll
	local dl = Instance.new("UIListLayout")
	dl.FillDirection = Enum.FillDirection.Horizontal
	dl.Padding = UDim.new(0, 8)
	dl.HorizontalAlignment = Enum.HorizontalAlignment.Center
	dl.Parent = devBar

	local devices: { { Id: DeviceKind, Label: string } } = {
		{ Id = "PC", Label = "🖥 PC" },
		{ Id = "Phone", Label = loc("📱 HANDY", "📱 PHONE") },
		{ Id = "Tablet", Label = "📲 TABLET" },
		{ Id = "Gamepad", Label = "🎮 CONTROLLER" },
	}
	for _, d in ipairs(devices) do
		local active = (deviceView == d.Id)
		Components.MakeNeonButton({
			Name = `Dev_{d.Id}`,
			Text = d.Label,
			Size = UDim2.fromOffset(118, 34),
			Color = if active then Theme.Colors.AccentGold else Theme.Colors.PanelCard,
			TextColor = if active then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 11,
			Parent = devBar,
			OnClick = function()
				if cbs.OnPlaySound then
					cbs.OnPlaySound("ui_tab")
				end
				deviceView = d.Id
				TutorialController.Refresh()
			end,
		})
	end

	local order = 1
	local lastCat = ""
	local catLabels: { [string]: { de: string, en: string } } = {
		Movement = { de = "BEWEGUNG & KAMERA", en = "MOVEMENT & CAMERA" },
		Actions = { de = "SCHNELLAKTIONEN & VERTEIDIGUNG", en = "QUICK ACTIONS & DEFENSE" },
		Panels = { de = "MENÜS & SYSTEM-PANELS", en = "MENUS & SYSTEM PANELS" },
	}

	for _, bind in ipairs(TutorialData.Controls) do
		if bind.Category ~= lastCat then
			lastCat = bind.Category
			order += 1
			local header = Components.MakeLabel({
				Name = `Cat_{lastCat}`,
				Text = t(catLabels[lastCat] or { de = lastCat, en = lastCat }),
				Size = UDim2.new(1, 0, 0, 22),
				Font = Theme.Fonts.Heading,
				TextSize = 12,
				Color = Theme.Colors.AccentCyan,
				Parent = contentScroll,
			})
			header.LayoutOrder = order
		end

		order += 1
		local row = Instance.new("Frame")
		row.Name = `Ctrl_{order}`
		row.Size = UDim2.new(1, 0, 0, 34)
		row.BackgroundColor3 = Theme.Colors.PanelCard
		row.BorderSizePixel = 0
		row.LayoutOrder = order
		row.Parent = contentScroll
		Components.AddCorner(row, Theme.Radii.Small)
		Components.AddPadding(row, 10, 4)

		Components.MakeLabel({
			Text = `{bind.Icon} {t(bind.Action)}`,
			Size = UDim2.new(1, -165, 1, 0),
			Font = Theme.Fonts.Body,
			TextSize = 12,
			Color = Theme.Colors.TextPrimary,
			Parent = row,
		})

		local keyText = if deviceView == "Phone"
			then bind.Phone
			elseif deviceView == "Tablet" then bind.Tablet
			elseif deviceView == "Gamepad" then bind.Gamepad
			else bind.PC

		local keyBadge = Components.MakeBadge({
			Text = keyText,
			Size = UDim2.fromOffset(152, 24),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Color = Theme.Colors.PanelBg,
			TextColor = Theme.Colors.AccentGold,
			StrokeColor = Theme.Colors.StrokeCyan,
			Parent = row,
		})
		keyBadge.Name = "KeyGlyph"
	end
end

local function renderSystemsTab()
	if not contentScroll then
		return
	end
	for idx, sys in ipairs(TutorialData.Systems) do
		local col = Theme.FromRGBArray(sys.ColorRgb)
		local card = Instance.new("Frame")
		card.Name = `Sys_{sys.Id}`
		card.Size = UDim2.new(1, 0, 0, 62 + #sys.Bullets * 22)
		card.BackgroundColor3 = Theme.Colors.PanelCard
		card.BorderSizePixel = 0
		card.LayoutOrder = idx
		card.Parent = contentScroll
		Components.AddCorner(card, Theme.Radii.Medium)
		Components.AddStroke(card, col, 1.6, 0.25)
		Components.AddPadding(card, 12, 8)

		Components.MakeLabel({
			Text = `{sys.Icon} {t(sys.Title)}`,
			Size = UDim2.new(1, 0, 0, 22),
			Font = Theme.Fonts.Heading,
			TextSize = 14,
			Color = col,
			Parent = card,
		})
		Components.MakeLabel({
			Text = t(sys.Summary),
			Position = UDim2.fromOffset(0, 22),
			Size = UDim2.new(1, 0, 0, 20),
			Font = Theme.Fonts.Body,
			TextSize = 11,
			Color = Theme.Colors.AccentGold,
			Parent = card,
		})
		for bi, bullet in ipairs(sys.Bullets) do
			Components.MakeLabel({
				Text = t(bullet),
				Position = UDim2.fromOffset(4, 42 + (bi - 1) * 21),
				Size = UDim2.new(1, -4, 0, 20),
				Font = Theme.Fonts.Regular,
				TextSize = 11,
				Color = Theme.Colors.TextPrimary,
				Parent = card,
			})
		end
	end
end

local tutConstraintRef: UISizeConstraint? = nil
local tutViewportConn: RBXScriptConnection? = nil
local tutTargetAnchor: Vector2 = Vector2.new(0.5, 0.5)
local tutTargetPos: UDim2 = UDim2.fromScale(0.5, 0.49)

function TutorialController.ApplyResponsiveLayout(vw: number, vh: number)
	if not overlay then
		return
	end
	local width = math.max(320, vw)
	local height = math.max(320, vh)
	local isPortrait = width < 600
	local isShortLandscape = (not isPortrait) and height <= 460
	if isPortrait then
		local ow = math.clamp(width - 24, 300, 480)
		local oh = math.clamp(height - 156, 300, 620)
		overlay.Size = UDim2.fromOffset(ow, oh)
		tutTargetAnchor = Vector2.new(0.5, 0)
		tutTargetPos = UDim2.new(0.5, 0, 0, 64)
		if tutConstraintRef then
			tutConstraintRef.MinSize = Vector2.new(300, 280)
			tutConstraintRef.MaxSize = Vector2.new(480, 620)
		end
	elseif isShortLandscape then
		local ow = math.clamp(width - 64, 320, 760)
		local oh = math.clamp(height - 68, 250, 380)
		overlay.Size = UDim2.fromOffset(ow, oh)
		tutTargetAnchor = Vector2.new(0.5, 0)
		tutTargetPos = UDim2.new(0.5, 0, 0, 58)
		if tutConstraintRef then
			tutConstraintRef.MinSize = Vector2.new(320, 240)
			tutConstraintRef.MaxSize = Vector2.new(760, 380)
		end
	else
		overlay.Size = UDim2.new(0.76, 0, 0.78, 0)
		tutTargetAnchor = Vector2.new(0.5, 0.5)
		tutTargetPos = UDim2.fromScale(0.5, 0.49)
		if tutConstraintRef then
			tutConstraintRef.MinSize = Vector2.new(320, 300)
			tutConstraintRef.MaxSize = Vector2.new(820, 580)
		end
	end
	overlay.AnchorPoint = tutTargetAnchor
	overlay.Position = tutTargetPos
end

function TutorialController.Refresh()
	updateFooterAndTabs()
	if not isOpen then
		return
	end
	local prevName: string? = nil
	local wasFocusedInTut = false
	pcall(function()
		local cur = (GuiService :: any).SelectedObject
		if cur and overlay then
			local node: any = cur
			while node do
				if node == overlay then
					wasFocusedInTut = true
					prevName = cur.Name
					break
				end
				node = node.Parent
			end
		end
	end)
	clearScroll()
	if activeTab == "Steps" then
		renderStepsTab()
	elseif activeTab == "Controls" then
		renderControlsTab()
	else
		renderSystemsTab()
	end
	if wasFocusedInTut and UserInputService.GamepadEnabled and overlay then
		pcall(function()
			local cur = (GuiService :: any).SelectedObject
			if cur and cur.Parent ~= nil then
				return
			end
			local fallback: Instance? = nil
			for _, desc in ipairs(overlay:GetDescendants()) do
				if
					(desc:IsA("TextButton") or desc:IsA("ImageButton"))
					and (desc :: any).Visible ~= false
					and (desc :: any).Selectable ~= false
				then
					if not fallback then
						fallback = desc
					end
					if prevName and desc.Name == prevName then
						(GuiService :: any).SelectedObject = desc
						return
					end
				end
			end
			(GuiService :: any).SelectedObject = fallback
		end)
	end
end

function TutorialController.IsOpen(): boolean
	return isOpen
end

function TutorialController.GetActiveTab(): TabKind
	return activeTab
end

function TutorialController.GetSelectedChapter(): number
	return selectedChapterIdx
end

function TutorialController.GetDeviceView(): DeviceKind
	return deviceView
end

function TutorialController.IsArrowEnabled(): boolean
	return arrowEnabled
end

function TutorialController.SetArrowEnabled(enabled: boolean)
	arrowEnabled = enabled
	if not arrowEnabled then
		hide3DGuide()
	else
		TutorialController.Update3DGuide()
	end
	updateFooterAndTabs()
end

function TutorialController.SetTab(tab: TabKind)
	activeTab = tab
	TutorialController.Refresh()
end

function TutorialController.SetDeviceView(dev: DeviceKind)
	deviceView = dev
	TutorialController.Refresh()
end

function TutorialController.SetLocale(localeCode: string?)
	if localeCode == "en" then
		activeLocale = "en"
	elseif type(localeCode) == "string" and string.sub(localeCode, 1, 2) == "de" then
		activeLocale = "de"
	elseif localeCode == "auto" or localeCode == nil or localeCode == "" then
		activeLocale = "de"
	else
		activeLocale = "en"
	end
	TutorialController.Refresh()
end

function TutorialController.SetPreferences(lowGfx: boolean, reduced: boolean)
	lowGraphicsMode = lowGfx
	reducedMotion = reduced
end

function TutorialController.Open(initialTab: TabKind?)
	if not overlay then
		return
	end
	if initialTab then
		activeTab = initialTab
	end
	-- Auto-focus current active tutorial step chapter
	if lastSnapshot and not lastSnapshot.TutorialCompleted then
		local ch = TutorialData.GetChapterForServerStep(
			lastSnapshot.OnboardingStep or 1,
			lastSnapshot.TutorialCompleted
		)
		selectedChapterIdx = ch.Index
	end
	isOpen = true
	overlay.Visible = true
	overlay.AnchorPoint = tutTargetAnchor
	if not reducedMotion and spr and type(spr.target) == "function" then
		overlay.Position = UDim2.new(
			tutTargetPos.X.Scale,
			tutTargetPos.X.Offset,
			tutTargetPos.Y.Scale,
			tutTargetPos.Y.Offset + 18
		)
		pcall(function()
			spr.target(overlay, 0.80, 7.5, { Position = tutTargetPos })
		end)
	else
		overlay.Position = tutTargetPos
	end
	if cbs.OnPlaySound then
		cbs.OnPlaySound("tutorial_open")
	end
	if cbs.OnOpenChanged then
		cbs.OnOpenChanged(true)
	end
	TutorialController.Refresh()
	pcall(function()
		if UserInputService.GamepadEnabled and overlay then
			for _, desc in ipairs(overlay:GetDescendants()) do
				if
					(desc:IsA("TextButton") or desc:IsA("ImageButton"))
					and (desc :: any).Visible ~= false
					and (desc :: any).Selectable ~= false
				then
					(GuiService :: any).SelectedObject = desc
					return
				end
			end
		end
	end)
end

function TutorialController.Close()
	if not overlay then
		return
	end
	if not isOpen then
		return
	end
	isOpen = false
	overlay.Visible = false
	pcall(function()
		(GuiService :: any).SelectedObject = nil
	end)
	if cbs.OnOpenChanged then
		cbs.OnOpenChanged(false)
	end
end

function TutorialController.Toggle()
	if isOpen then
		TutorialController.Close()
	else
		TutorialController.Open()
	end
end

function TutorialController.UpdateState(snap: Types.ClientStateSnapshot)
	local prevStep = if lastSnapshot then lastSnapshot.OnboardingStep else nil
	lastSnapshot = snap

	if snap.Settings and snap.Settings.PreferredLocale and snap.Settings.PreferredLocale ~= "auto" then
		local pLoc = snap.Settings.PreferredLocale
		activeLocale = if string.sub(pLoc, 1, 2) == "de" then "de" else "en"
	end

	-- Automatic interactive activation for brand-new players (non-blocking 3D arrow + step focus!)
	if not autoGuidedOnce and not snap.TutorialCompleted then
		autoGuidedOnce = true
		arrowEnabled = Constants.DEFAULT_TUTORIAL_ARROW_ENABLED
		local ch = TutorialData.GetChapterForServerStep(snap.OnboardingStep or 1, false)
		selectedChapterIdx = ch.Index
	elseif prevStep ~= nil and prevStep ~= snap.OnboardingStep and not snap.TutorialCompleted then
		local ch = TutorialData.GetChapterForServerStep(snap.OnboardingStep or 1, false)
		selectedChapterIdx = ch.Index
	end

	TutorialController.Refresh()
	TutorialController.Update3DGuide()
end

function TutorialController.DestroyGuide()
	if hbConn then
		hbConn:Disconnect()
		hbConn = nil
	end
	if guideFolder then
		guideFolder:Destroy()
		guideFolder = nil
	end
	arrowShaft = nil
	arrowWingL = nil
	arrowWingR = nil
	targetPin = nil
	guideBeam = nil
	distBillboard = nil
	distLabel = nil
end

function TutorialController.Init(parentGui: ScreenGui, callbacks: TutorialCallbacks)
	cbs = callbacks
	isOpen = false
	activeTab = "Steps"
	selectedChapterIdx = 1
	autoGuidedOnce = false
	arrowEnabled = Constants.DEFAULT_TUTORIAL_ARROW_ENABLED
	deviceView = detectDefaultDevice()
	table.clear(tabBtns)

	local panel = Components.MakeGlassPanel({
		Name = "TutorialOverlay",
		Size = UDim2.new(0.76, 0, 0.78, 0),
		Position = UDim2.fromScale(0.5, 0.49),
		StrokeColor = Theme.Colors.StrokeGold,
		Radius = Theme.Radii.Large,
		Transparency = 0.06,
		Parent = parentGui,
	})
	panel.Visible = false
	panel.ZIndex = 30
	overlay = panel

	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize = Vector2.new(320, 300)
	constraint.MaxSize = Vector2.new(820, 580)
	constraint.Parent = panel
	tutConstraintRef = constraint

	if tutViewportConn then
		pcall(function()
			tutViewportConn:Disconnect()
		end)
		tutViewportConn = nil
	end
	local cam = workspace.CurrentCamera
	local initVp = if cam
			and cam.ViewportSize
			and cam.ViewportSize.X > 0
		then cam.ViewportSize
		else Vector2.new(1280, 720)
	TutorialController.ApplyResponsiveLayout(initVp.X, initVp.Y)
	if cam and type((cam :: any).GetPropertyChangedSignal) == "function" then
		local okConn, conn = pcall(function()
			return cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				local vp = cam.ViewportSize
				if vp and vp.X > 0 and vp.Y > 0 then
					TutorialController.ApplyResponsiveLayout(vp.X, vp.Y)
				end
			end)
		end)
		if okConn and conn then
			tutViewportConn = conn
		end
	end

	-- Header bar
	local header = Instance.new("Frame")
	header.Name = "TutorialHeader"
	header.BackgroundColor3 = Theme.Colors.PanelSurface
	header.Size = UDim2.new(1, 0, 0, 58)
	header.BorderSizePixel = 0
	header.Parent = panel
	Components.AddCorner(header, Theme.Radii.Large)
	Components.AddPadding(header, 14, 6)

	Components.MakeLabel({
		Name = "Title",
		Text = "📖 TUTORIAL & GUIDE  [H]",
		Size = UDim2.new(1, -56, 0, 26),
		Font = Theme.Fonts.Display,
		TextSize = 21,
		Color = Theme.Colors.AccentGold,
		Parent = header,
	})

	progressPillLbl = Components.MakeLabel({
		Name = "ProgressText",
		Text = "FORTSCHRITT 0/6",
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(1, -180, 0, 16),
		Font = Theme.Fonts.Body,
		TextSize = 10,
		Color = Theme.Colors.AccentCyan,
		Parent = header,
	})

	local pBg, pFill =
		Components.MakeProgressBar(header, UDim2.fromOffset(122, 8), Theme.Colors.AccentEmerald)
	pBg.Position = UDim2.new(1, -52, 0, 30)
	pBg.AnchorPoint = Vector2.new(1, 0)
	progressFill = pFill

	Components.MakeNeonButton({
		Name = "CloseTutBtn",
		Text = "✕",
		Size = UDim2.fromOffset(40, 40),
		Position = UDim2.new(1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Color = Theme.Colors.AccentDanger,
		TextColor = Theme.Colors.TextPrimary,
		TextSize = 18,
		Parent = header,
		OnClick = function()
			if cbs.OnPlaySound then
				cbs.OnPlaySound("ui_click")
			end
			TutorialController.Close()
		end,
	})

	-- Tab row (3 clear sections)
	local tabBar = Instance.new("Frame")
	tabBar.Name = "TutorialTabs"
	tabBar.BackgroundTransparency = 1
	tabBar.Position = UDim2.fromOffset(14, 64)
	tabBar.Size = UDim2.new(1, -28, 0, 40)
	tabBar.Parent = panel

	local tl = Instance.new("UIListLayout")
	tl.FillDirection = Enum.FillDirection.Horizontal
	tl.Padding = UDim.new(0, 8)
	tl.HorizontalAlignment = Enum.HorizontalAlignment.Center
	tl.VerticalAlignment = Enum.VerticalAlignment.Center
	tl.Parent = tabBar

	local tabDefs: { { Id: TabKind, Label: string } } = {
		{ Id = "Steps", Label = "🎯 SCHRITTE" },
		{ Id = "Controls", Label = "🎮 STEUERUNG" },
		{ Id = "Systems", Label = "⚔ SYSTEME" },
	}
	for _, td in ipairs(tabDefs) do
		tabBtns[td.Id] = Components.MakeNeonButton({
			Name = `TutTab_{td.Id}`,
			Text = td.Label,
			Size = UDim2.new(0.31, 0, 0, 36),
			Color = Theme.Colors.PanelCard,
			TextColor = Theme.Colors.TextPrimary,
			TextSize = 12,
			Parent = tabBar,
			OnClick = function()
				if cbs.OnPlaySound then
					cbs.OnPlaySound("ui_tab")
				end
				TutorialController.SetTab(td.Id)
			end,
		})
	end

	-- Scrollable content area
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "TutorialScroll"
	scroll.BackgroundTransparency = 1
	scroll.Position = UDim2.fromOffset(0, 110)
	scroll.Size = UDim2.new(1, 0, 1, -166)
	scroll.CanvasSize = UDim2.fromOffset(0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = Theme.Colors.AccentGold
	scroll.BorderSizePixel = 0
	scroll.Parent = panel
	Components.AddPadding(scroll, 14, 6)

	local sl = Instance.new("UIListLayout")
	sl.Padding = UDim.new(0, 8)
	sl.SortOrder = Enum.SortOrder.LayoutOrder
	sl.Parent = scroll
	contentScroll = scroll

	-- Footer action bar (Arrow toggle, DE/EN toggle, Pager, Replay, Skip)
	local footer = Instance.new("Frame")
	footer.Name = "TutorialFooter"
	footer.BackgroundColor3 = Theme.Colors.PanelSurface
	footer.Position = UDim2.new(0, 0, 1, -52)
	footer.Size = UDim2.new(1, 0, 0, 52)
	footer.BorderSizePixel = 0
	footer.Parent = panel
	Components.AddCorner(footer, Theme.Radii.Large)
	Components.AddPadding(footer, 10, 8)

	local fl = Instance.new("UIListLayout")
	fl.FillDirection = Enum.FillDirection.Horizontal
	fl.HorizontalAlignment = Enum.HorizontalAlignment.Center
	fl.VerticalAlignment = Enum.VerticalAlignment.Center
	fl.Padding = UDim.new(0, 6)
	fl.Parent = footer

	arrowToggleBtn = Components.MakeNeonButton({
		Name = "ToggleArrowBtn",
		Text = "🧭 PFEIL: AN",
		Size = UDim2.fromOffset(106, 36),
		Color = Theme.Colors.AccentEmerald,
		TextSize = 10,
		Parent = footer,
		OnClick = function()
			if cbs.OnPlaySound then
				cbs.OnPlaySound("ui_click")
			end
			TutorialController.SetArrowEnabled(not arrowEnabled)
		end,
	})

	langToggleBtn = Components.MakeNeonButton({
		Name = "ToggleLangBtn",
		Text = "🌐 DE",
		Size = UDim2.fromOffset(60, 36),
		Color = Theme.Colors.PanelCard,
		TextColor = Theme.Colors.TextPrimary,
		TextSize = 10,
		Parent = footer,
		OnClick = function()
			if cbs.OnPlaySound then
				cbs.OnPlaySound("ui_click")
			end
			activeLocale = if activeLocale == "de" then "en" else "de"
			TutorialController.Refresh()
		end,
	})

	prevBtn = Components.MakeNeonButton({
		Name = "PrevStepBtn",
		Text = "◀ ZURÜCK",
		Size = UDim2.fromOffset(82, 36),
		Color = Theme.Colors.PanelCard,
		TextColor = Theme.Colors.TextPrimary,
		TextSize = 10,
		Parent = footer,
		OnClick = function()
			if cbs.OnPlaySound then
				cbs.OnPlaySound("ui_click")
			end
			selectedChapterIdx = math.max(1, selectedChapterIdx - 1)
			TutorialController.Refresh()
		end,
	})

	pagerLbl = Components.MakeLabel({
		Name = "PagerLabel",
		Text = "1 / 6",
		Size = UDim2.fromOffset(42, 30),
		Font = Theme.Fonts.Heading,
		TextSize = 11,
		Color = Theme.Colors.TextSecondary,
		AlignX = Enum.TextXAlignment.Center,
		Parent = footer,
	})

	nextBtn = Components.MakeNeonButton({
		Name = "NextStepBtn",
		Text = "WEITER ▶",
		Size = UDim2.fromOffset(82, 36),
		Color = Theme.Colors.AccentCyan,
		TextSize = 10,
		Parent = footer,
		OnClick = function()
			if cbs.OnPlaySound then
				cbs.OnPlaySound("ui_click")
			end
			selectedChapterIdx = math.min(#TutorialData.Chapters, selectedChapterIdx + 1)
			TutorialController.Refresh()
		end,
	})

	replayBtn = Components.MakeNeonButton({
		Name = "ReplayTutBtn",
		Text = "↺ WIEDERHOLEN",
		Size = UDim2.fromOffset(108, 36),
		Color = Theme.Colors.AccentGold,
		TextSize = 10,
		Parent = footer,
		OnClick = function()
			if cbs.OnPlaySound then
				cbs.OnPlaySound("ui_click")
			end
			selectedChapterIdx = 1
			arrowEnabled = true
			if cbs.OnRestartTutorial then
				cbs.OnRestartTutorial()
			end
		end,
	})

	skipBtn = Components.MakeNeonButton({
		Name = "SkipTutModalBtn",
		Text = "⏭ ÜBERSPRINGEN",
		Size = UDim2.fromOffset(112, 36),
		Color = Theme.Colors.AccentMuted,
		TextColor = Theme.Colors.TextPrimary,
		TextSize = 10,
		Parent = footer,
		OnClick = function()
			if cbs.OnPlaySound then
				cbs.OnPlaySound("ui_click")
			end
			if lastSnapshot and lastSnapshot.TutorialCompleted then
				TutorialController.Close()
			else
				if cbs.OnSkipTutorial then
					cbs.OnSkipTutorial()
				end
				TutorialController.Close()
			end
		end,
	})

	-- Auto-update device view when a gamepad connects/disconnects
	pcall(function()
		UserInputService.GamepadConnected:Connect(function()
			deviceView = "Gamepad"
			TutorialController.Refresh()
		end)
		UserInputService.GamepadDisconnected:Connect(function()
			deviceView = detectDefaultDevice()
			TutorialController.Refresh()
		end)
	end)

	-- Lightweight Heartbeat update for the animated 3D direction arrow (half-rate on Low GFX!)
	if hbConn then
		hbConn:Disconnect()
	end
	hbConn = RunService.Heartbeat:Connect(function()
		frameCount += 1
		if lowGraphicsMode and (frameCount % 2 ~= 0) then
			return
		end
		TutorialController.Update3DGuide()
	end)

	updateFooterAndTabs()
end

return TutorialController
