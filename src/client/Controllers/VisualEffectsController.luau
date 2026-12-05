--!strict
--[[
	VisualEffectsController.luau
	STEAL & SURVIVE 2027 — Phase 2 Premium VFX & Cinematics Controller:
	  • Vendored Sleitnick/Shake (MIT) damped camera shake for meteors, boss hits, raids & prestige
	  • Vendored Sleitnick/Spring (MIT) physics burst for celebration overlays
	  • Professional holographic Purchase / Unlock / Mission Celebration overlay
	  • Dynamic biome & active-event atmospheric lighting shifts (mobile Low-GFX aware)
	  • Floating reward popups, meteor shockwaves & luminous 3D carry-home guide beam
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Seasons = require(Shared:WaitForChild("Config"):WaitForChild("Seasons"))

-- Load vendored Sleitnick/RbxUtil (MIT) safely for both Studio and headless tests
local Vendor = Shared:FindFirstChild("Vendor")
local ShakeModule: any = if Vendor and Vendor:FindFirstChild("Shake")
	then require(Vendor:FindFirstChild("Shake") :: ModuleScript)
	else nil

local VisualEffectsController = {}

local localPlayer = Players.LocalPlayer
local screenGui: ScreenGui? = nil
local cameraShakeEnabled = Constants.DEFAULT_CAMERA_SHAKE_ENABLED
local lowGraphicsMode = false
local guideBeam: Beam? = nil
local guideAtt0: Attachment? = nil
local guideAtt1: Attachment? = nil
local guideAnchor: Part? = nil
local currentLightingTag = ""
local activeEventId: string? = nil

local BIOME_ZONES = {
	{
		Id = "SolarSpire",
		Center = Vector3.new(83.1, 0, -34.4),
		Color = Color3.fromRGB(228, 162, 92),
		Decay = Color3.fromRGB(96, 48, 34),
		Bloom = 0.62,
	},
	{
		Id = "CryoVault",
		Center = Vector3.new(-83.1, 0, -34.4),
		Color = Color3.fromRGB(112, 198, 242),
		Decay = Color3.fromRGB(28, 56, 98),
		Bloom = 0.56,
	},
	{
		Id = "VerdantDome",
		Center = Vector3.new(83.1, 0, 34.4),
		Color = Color3.fromRGB(88, 188, 146),
		Decay = Color3.fromRGB(22, 68, 52),
		Bloom = 0.54,
	},
	{
		Id = "VoidCaldera",
		Center = Vector3.new(-83.1, 0, 34.4),
		Color = Color3.fromRGB(132, 68, 206),
		Decay = Color3.fromRGB(34, 14, 58),
		Bloom = 0.72,
	},
}

local function applyDynamicLighting(tag: string, atmoCol: Color3, decayCol: Color3, bloomInt: number)
	if not Constants.DEFAULT_LIGHTING_ANIMATIONS_ENABLED then
		return
	end
	if tag == currentLightingTag or lowGraphicsMode then
		return
	end
	currentLightingTag = tag
	local atmo = Lighting:FindFirstChild("SS27_Atmosphere")
	if atmo and atmo:IsA("Atmosphere") then
		TweenService:Create(atmo, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			Color = atmoCol,
			Decay = decayCol,
		}):Play()
	end
	if Constants.DEFAULT_BLOOM_ENABLED then
		local bloom = Lighting:FindFirstChild("SS27_Bloom")
		if bloom and bloom:IsA("BloomEffect") then
			TweenService:Create(bloom, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				Intensity = bloomInt,
			}):Play()
		end
	end
end

function VisualEffectsController.TriggerCameraShake(amplitude: number, frequency: number?, fadeOut: number?)
	if not cameraShakeEnabled or lowGraphicsMode then
		return
	end
	local char = localPlayer.Character
	local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
	if not hum then
		return
	end

	if ShakeModule and type(ShakeModule.new) == "function" then
		local ok, shaker = pcall(function()
			local s = ShakeModule.new()
			s.FadeInTime = 0.04
			s.FadeOutTime = fadeOut or 0.42
			s.Frequency = frequency or 0.08
			s.Amplitude = math.clamp(amplitude, 0.1, 2.2)
			s.PositionInfluence = Vector3.new(0.85, 0.85, 0)
			s.RotationInfluence = Vector3.new(0, 0, 0)
			s:Start()
			s:BindToRenderStep(
				ShakeModule.NextRenderName(),
				Enum.RenderPriority.Camera.Value + 1,
				function(pos: Vector3, _rot: Vector3, isDone: boolean)
					if hum and hum.Parent then
						hum.CameraOffset = if isDone then Vector3.zero else pos
					end
				end
			)
			return s
		end)
		if ok and shaker then
			return
		end
	end

	-- Lightweight fallback micro-shake
	task.spawn(function()
		local strength = math.clamp(amplitude, 0.1, 1.2)
		for i = 1, 6 do
			if not hum or not hum.Parent then
				break
			end
			local decay = 1 - (i / 6)
			hum.CameraOffset = Vector3.new(
				(math.random() - 0.5) * strength * decay,
				(math.random() - 0.5) * strength * decay,
				0
			)
			task.wait(0.032)
		end
		if hum and hum.Parent then
			hum.CameraOffset = Vector3.zero
		end
	end)
end

function VisualEffectsController.Init(parentGui: ScreenGui)
	screenGui = parentGui

	-- Enforce static RC4 visual defaults right at client start
	local bloom = Lighting:FindFirstChild("SS27_Bloom")
	if bloom and bloom:IsA("BloomEffect") and not Constants.DEFAULT_BLOOM_ENABLED then
		bloom.Enabled = false
		bloom.Intensity = 0
	end
	local rays = Lighting:FindFirstChild("SS27_SunRays")
	if rays and rays:IsA("SunRaysEffect") and not Constants.DEFAULT_LIGHTING_ANIMATIONS_ENABLED then
		rays.Enabled = false
		rays.Intensity = 0
	end

	if not Constants.DEFAULT_LIGHTING_ANIMATIONS_ENABLED then
		return
	end

	-- Smooth 1 Hz biome/event dynamic atmosphere loop (only active when lighting animations enabled)
	task.spawn(function()
		while screenGui and screenGui.Parent do
			task.wait(1.0)
			if lowGraphicsMode then
				continue
			end
			if activeEventId == "VoidBossRaid" then
				applyDynamicLighting(
					"evt_boss",
					Color3.fromRGB(168, 52, 148),
					Color3.fromRGB(28, 8, 42),
					0.85
				)
			elseif activeEventId == "GoldenSurge" then
				applyDynamicLighting(
					"evt_gold",
					Color3.fromRGB(255, 206, 98),
					Color3.fromRGB(88, 52, 24),
					0.78
				)
			elseif activeEventId == "MeteorShower" then
				applyDynamicLighting(
					"evt_meteor",
					Color3.fromRGB(214, 108, 72),
					Color3.fromRGB(54, 18, 28),
					0.74
				)
			else
				local char = localPlayer.Character
				local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
				local matched = false
				if hrp and hrp:IsA("BasePart") then
					local p = hrp.Position
					if p.Y > 120 then
						applyDynamicLighting(
							"astral_sky",
							Color3.fromRGB(108, 244, 248),
							Color3.fromRGB(48, 24, 98),
							0.82
						)
						matched = true
					else
						for _, z in ipairs(BIOME_ZONES) do
							if (Vector3.new(p.X, 0, p.Z) - z.Center).Magnitude <= 42 then
								applyDynamicLighting(`biome_{z.Id}`, z.Color, z.Decay, z.Bloom)
								matched = true
								break
							end
						end
					end
				end
				if not matched then
					local season = Seasons.GetCurrent()
					applyDynamicLighting(
						`season_{season.Id}`,
						Color3.fromRGB(season.SkyColor[1], season.SkyColor[2], season.SkyColor[3]),
						Color3.fromRGB(season.DecayColor[1], season.DecayColor[2], season.DecayColor[3]),
						0.54
					)
				end
			end
		end
	end)
end

function VisualEffectsController.SetActiveEventId(eventId: string?)
	activeEventId = eventId
end

function VisualEffectsController.SetCameraShake(enabled: boolean)
	cameraShakeEnabled = enabled
end

function VisualEffectsController.SetLowGraphics(enabled: boolean)
	lowGraphicsMode = enabled
	local rays = Lighting:FindFirstChild("SS27_SunRays")
	if rays and rays:IsA("SunRaysEffect") then
		rays.Enabled = Constants.DEFAULT_LIGHTING_ANIMATIONS_ENABLED and not enabled
	end
	local bloom = Lighting:FindFirstChild("SS27_Bloom")
	if bloom and bloom:IsA("BloomEffect") then
		if Constants.DEFAULT_BLOOM_ENABLED then
			bloom.Enabled = true
			bloom.Intensity = if enabled then 0.2 else 0.54
		else
			bloom.Enabled = false
			bloom.Intensity = 0
		end
	end
end

--[[
	Professional Purchase / Game Pass / Mission / Tutorial Celebration Banner!
	Non-blocking holographic starburst pop-in with sparkling confetti particles.
]]
function VisualEffectsController.ShowCelebration(title: string, subtitle: string, colorRgb: { number }?)
	if not screenGui then
		return
	end
	local col = if type(colorRgb) == "table"
		then Color3.fromRGB(colorRgb[1] or 255, colorRgb[2] or 215, colorRgb[3] or 64)
		else Color3.fromRGB(255, 215, 64)

	local card = Instance.new("Frame")
	card.Name = "SS27_CelebrationCard"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.29)
	card.Size = UDim2.fromOffset(10, 10)
	card.BackgroundColor3 = Color3.fromRGB(16, 22, 46)
	card.BackgroundTransparency = 0.06
	card.BorderSizePixel = 0
	card.ZIndex = 70
	card.Parent = screenGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 18)
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Color = col
	stroke.Thickness = 3
	stroke.Parent = card

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(Color3.fromRGB(28, 36, 74), Color3.fromRGB(12, 16, 36))
	grad.Rotation = 90
	grad.Parent = card

	local titleLbl = Instance.new("TextLabel")
	titleLbl.BackgroundTransparency = 1
	titleLbl.Position = UDim2.fromOffset(16, 12)
	titleLbl.Size = UDim2.new(1, -32, 0, 34)
	titleLbl.Font = Enum.Font.FredokaOne
	titleLbl.Text = `✨ {title} ✨`
	titleLbl.TextScaled = true
	titleLbl.TextColor3 = col
	titleLbl.TextStrokeTransparency = 0.15
	titleLbl.ZIndex = 71
	titleLbl.Parent = card

	local subLbl = Instance.new("TextLabel")
	subLbl.BackgroundTransparency = 1
	subLbl.Position = UDim2.fromOffset(16, 48)
	subLbl.Size = UDim2.new(1, -32, 0, 26)
	subLbl.Font = Enum.Font.GothamBold
	subLbl.Text = subtitle
	subLbl.TextScaled = true
	subLbl.TextColor3 = Color3.fromRGB(238, 246, 255)
	subLbl.ZIndex = 71
	subLbl.Parent = card

	-- Sparkle confetti dots around the card (skipped on low-graphics mode)
	if not lowGraphicsMode then
		local confettiColors = {
			col,
			Color3.fromRGB(64, 244, 255),
			Color3.fromRGB(255, 112, 212),
			Color3.fromRGB(112, 255, 178),
		}
		for i = 1, 14 do
			local dot = Instance.new("Frame")
			dot.AnchorPoint = Vector2.new(0.5, 0.5)
			dot.Position = UDim2.fromScale(0.5, 0.29)
			dot.Size = UDim2.fromOffset(10, 10)
			dot.BackgroundColor3 = confettiColors[((i - 1) % #confettiColors) + 1]
			dot.BorderSizePixel = 0
			dot.ZIndex = 69
			dot.Parent = screenGui
			local dc = Instance.new("UICorner")
			dc.CornerRadius = UDim.new(1, 0)
			dc.Parent = dot
			local ang = (i / 14) * math.pi * 2 + math.random() * 0.3
			local distX = math.cos(ang) * (0.14 + math.random() * 0.12)
			local distY = math.sin(ang) * (0.09 + math.random() * 0.08)
			local twDot = TweenService:Create(
				dot,
				TweenInfo.new(0.95, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
				{
					Position = UDim2.fromScale(0.5 + distX, 0.29 + distY),
					Size = UDim2.fromOffset(2, 2),
					BackgroundTransparency = 1,
				}
			)
			twDot:Play()
			twDot.Completed:Connect(function()
				dot:Destroy()
			end)
		end
	end

	VisualEffectsController.TriggerCameraShake(0.35, 0.07, 0.28)

	TweenService:Create(card, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(470, 88),
	}):Play()

	task.delay(3.1, function()
		if not card.Parent then
			return
		end
		local out =
			TweenService:Create(card, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.fromScale(0.5, 0.22),
				BackgroundTransparency = 1,
			})
		TweenService:Create(titleLbl, TweenInfo.new(0.28), { TextTransparency = 1 }):Play()
		TweenService:Create(subLbl, TweenInfo.new(0.28), { TextTransparency = 1 }):Play()
		TweenService:Create(stroke, TweenInfo.new(0.28), { Transparency = 1 }):Play()
		out:Play()
		out.Completed:Connect(function()
			card:Destroy()
		end)
	end)
end

function VisualEffectsController.ShowFloatingGain(text: string, color: Color3?)
	if not screenGui then
		return
	end
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.AnchorPoint = Vector2.new(0.5, 0.5)
	lbl.Position = UDim2.fromScale(0.5 + (math.random() - 0.5) * 0.14, 0.42)
	lbl.Size = UDim2.fromOffset(260, 42)
	lbl.Font = Enum.Font.FredokaOne
	lbl.Text = text
	lbl.TextScaled = true
	lbl.TextColor3 = color or Color3.fromRGB(92, 255, 178)
	lbl.TextStrokeTransparency = 0.15
	lbl.TextStrokeColor3 = Color3.fromRGB(10, 14, 28)
	lbl.ZIndex = 40
	lbl.Parent = screenGui

	local tw =
		TweenService:Create(lbl, TweenInfo.new(1.05, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = lbl.Position - UDim2.fromScale(0, 0.14),
			TextTransparency = 1,
			TextStrokeTransparency = 1,
		})
	tw:Play()
	tw.Completed:Connect(function()
		lbl:Destroy()
	end)
end

function VisualEffectsController.SpawnMeteorBurst(x: number, y: number, z: number)
	local pos = Vector3.new(x, y, z)
	local ring = Instance.new("Part")
	ring.Name = "MeteorShockwave"
	ring.Shape = Enum.PartType.Ball
	ring.Size = Vector3.new(4, 4, 4)
	ring.CFrame = CFrame.new(pos)
	ring.Color = Color3.fromRGB(255, 128, 56)
	ring.Material = if Constants.DEFAULT_PULSING_NEON_ENABLED
		then Enum.Material.Neon
		else Enum.Material.SmoothPlastic
	ring.Transparency = 0.25
	ring.CastShadow = false
	ring.Anchored = true
	ring.CanCollide = false
	ring.Parent = workspace

	local tw =
		TweenService:Create(ring, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(28, 28, 28),
			Transparency = 1,
		})
	tw:Play()
	tw.Completed:Connect(function()
		ring:Destroy()
	end)

	if localPlayer.Character and localPlayer.Character.PrimaryPart then
		local dist = (localPlayer.Character.PrimaryPart.Position - pos).Magnitude
		if dist < 95 then
			local amp = math.clamp(1 - dist / 95, 0.2, 1.0) * 1.15
			VisualEffectsController.TriggerCameraShake(amp, 0.06, 0.45)
		end
	end
end

function VisualEffectsController.SpawnEmoteSparkle(userId: number)
	local p = Players:GetPlayerByUserId(userId)
	if not p or not p.Character or not p.Character.PrimaryPart then
		return
	end
	local burst = Instance.new("Part")
	burst.Shape = Enum.PartType.Ball
	burst.Size = Vector3.new(2, 2, 2)
	burst.CFrame = p.Character.PrimaryPart.CFrame
	burst.Color = Color3.fromRGB(255, 214, 68)
	burst.Material = Enum.Material.Neon
	burst.Transparency = 0.35
	burst.Anchored = true
	burst.CanCollide = false
	burst.Parent = workspace
	local tw =
		TweenService:Create(burst, TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = Vector3.new(12, 12, 12),
			Transparency = 1,
		})
	tw:Play()
	tw.Completed:Connect(function()
		burst:Destroy()
	end)
end

function VisualEffectsController.UpdateHomeGuideBeam(active: boolean, plotIndex: number)
	if not active or plotIndex <= 0 then
		if guideBeam then
			guideBeam.Enabled = false
		end
		return
	end

	local char = localPlayer.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not hrp or not hrp:IsA("BasePart") then
		return
	end

	local angle = ((plotIndex - 1) / Constants.MAX_PLAYERS_PER_SERVER) * math.pi * 2
	local homePos = Vector3.new(
		math.cos(angle) * (Constants.PLOT_RING_RADIUS - 14),
		3.0,
		math.sin(angle) * (Constants.PLOT_RING_RADIUS - 14)
	)

	if not guideAnchor or not guideAnchor.Parent then
		local a = Instance.new("Part")
		a.Name = "SS27_HomeGuideAnchor"
		a.Size = Vector3.new(1, 1, 1)
		a.Transparency = 1
		a.Anchored = true
		a.CanCollide = false
		a.Parent = workspace
		guideAnchor = a
		local att = Instance.new("Attachment")
		att.Parent = a
		guideAtt1 = att
	end
	(guideAnchor :: Part).CFrame = CFrame.new(homePos)

	if not guideAtt0 or guideAtt0.Parent ~= hrp then
		if guideAtt0 then
			guideAtt0:Destroy()
		end
		local att0 = Instance.new("Attachment")
		att0.Name = "SS27_GuideStart"
		att0.Parent = hrp
		guideAtt0 = att0
	end

	if not guideBeam or not guideBeam.Parent then
		local beam = Instance.new("Beam")
		beam.Name = "SS27_HomeGuideBeam"
		beam.Color = ColorSequence.new(Color3.fromRGB(64, 248, 178), Color3.fromRGB(255, 224, 76))
		beam.Width0 = 0.65
		beam.Width1 = 1.4
		beam.FaceCamera = true
		beam.LightEmission = 1
		beam.Transparency = NumberSequence.new(0.2)
		beam.Parent = guideAnchor
		guideBeam = beam
	end

	guideBeam.Attachment0 = guideAtt0
	guideBeam.Attachment1 = guideAtt1
	guideBeam.Enabled = true
end

function VisualEffectsController.HandleServerEffect(effectType: string, payload: any)
	if effectType == "FloatingGain" and type(payload) == "table" and type(payload.Text) == "string" then
		VisualEffectsController.ShowFloatingGain(payload.Text)
	elseif effectType == "MeteorBurst" and type(payload) == "table" then
		VisualEffectsController.SpawnMeteorBurst(payload.X or 0, payload.Y or 1, payload.Z or 0)
	elseif effectType == "DashBurst" then
		VisualEffectsController.ShowFloatingGain("⚡ DASH!", Color3.fromRGB(76, 232, 255))
	elseif effectType == "BossHit" and type(payload) == "table" then
		if payload.UserId == localPlayer.UserId then
			VisualEffectsController.ShowFloatingGain(
				`💥 -{payload.Damage} HP`,
				Color3.fromRGB(255, 112, 178)
			)
			VisualEffectsController.TriggerCameraShake(0.28, 0.06, 0.2)
		end
	elseif effectType == "PlayerEmoteSparkle" and type(payload) == "table" then
		VisualEffectsController.SpawnEmoteSparkle(payload.UserId or 0)
	elseif effectType == "PrestigeBurst" then
		VisualEffectsController.TriggerCameraShake(0.85, 0.05, 0.65)
	end
end

-- v2.3.0-rc1: Controlled per-profile particle budget & readable named gameplay VFX
local vfxProfile: "LOW" | "MEDIUM" | "HIGH" = "MEDIUM"
local lastTriggeredEffect: string? = nil
local lastBurstCount = 0

local NAMED_EFFECT_SPECS: { [string]: { Count: number, Color: Color3, LifetimeMax: number, Label: string } } = {
	creature_collect = { Count = 14, Color = Color3.fromRGB(76, 232, 255), LifetimeMax = 0.65, Label = "COLLECTED!" },
	currency_collect = { Count = 10, Color = Color3.fromRGB(248, 206, 68), LifetimeMax = 0.45, Label = "+ENERGY" },
	upgrade = { Count = 18, Color = Color3.fromRGB(82, 226, 152), LifetimeMax = 0.70, Label = "UPGRADED!" },
	evolution = { Count = 36, Color = Color3.fromRGB(186, 108, 255), LifetimeMax = 0.95, Label = "EVOLVED!" },
	rare_discovery = { Count = 42, Color = Color3.fromRGB(255, 214, 68), LifetimeMax = 1.05, Label = "RARE DISCOVERY!" },
	quest_complete = { Count = 20, Color = Color3.fromRGB(72, 216, 148), LifetimeMax = 0.75, Label = "QUEST COMPLETE!" },
	achievement = { Count = 24, Color = Color3.fromRGB(255, 204, 72), LifetimeMax = 0.85, Label = "ACHIEVEMENT!" },
	prestige = { Count = 44, Color = Color3.fromRGB(142, 218, 255), LifetimeMax = 1.10, Label = "ASCENDED!" },
	event_join = { Count = 16, Color = Color3.fromRGB(168, 98, 246), LifetimeMax = 0.65, Label = "EVENT JOINED!" },
	defense_win = { Count = 22, Color = Color3.fromRGB(76, 224, 162), LifetimeMax = 0.75, Label = "BASE DEFENDED!" },
	raid_win = { Count = 28, Color = Color3.fromRGB(255, 138, 86), LifetimeMax = 0.85, Label = "HEIST SUCCESS!" },
}

function VisualEffectsController.SetGraphicsProfile(profile: "LOW" | "MEDIUM" | "HIGH")
	if profile == "LOW" or profile == "MEDIUM" or profile == "HIGH" then
		vfxProfile = profile
	end
end

function VisualEffectsController.GetParticleBudget(): number
	if vfxProfile == "LOW" then
		return Constants.PARTICLE_BUDGET_LOW
	elseif vfxProfile == "HIGH" then
		return Constants.PARTICLE_BUDGET_HIGH
	end
	return Constants.PARTICLE_BUDGET_MEDIUM
end

function VisualEffectsController.GetNamedEffectSpecs()
	return NAMED_EFFECT_SPECS
end

function VisualEffectsController.GetLastTriggeredEffect(): (string?, number)
	return lastTriggeredEffect, lastBurstCount
end

--- Spawns a single short, crisp, strictly budgeted one-shot burst (zero continuous flashing!).
function VisualEffectsController.TriggerNamedEffect(effectName: string, pos: Vector3?, overrideColor: Color3?): number
	local spec = NAMED_EFFECT_SPECS[effectName]
	if not spec then
		return 0
	end
	local budget = VisualEffectsController.GetParticleBudget()
	local burst = math.min(spec.Count, budget)
	lastTriggeredEffect = effectName
	lastBurstCount = burst

	local col = overrideColor or spec.Color
	if pos then
		local holder = Instance.new("Part")
		holder.Name = `SS27_VFX_{effectName}`
		holder.Size = Vector3.new(0.5, 0.5, 0.5)
		holder.CFrame = CFrame.new(pos)
		holder.Anchored = true
		holder.CanCollide = false
		holder.CanQuery = false
		holder.Transparency = 1
		holder.Parent = workspace

		local pe = Instance.new("ParticleEmitter")
		pe.Color = ColorSequence.new(col)
		pe.Lifetime = NumberRange.new(0.2, spec.LifetimeMax)
		pe.Speed = NumberRange.new(4, 10)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Rate = 0 -- Strict one-shot burst only; NEVER infinite heavy loop!
		pe.Enabled = false
		pe.Parent = holder
		pcall(function()
			pe:Emit(burst)
		end)
		task.delay(spec.LifetimeMax + 0.35, function()
			if holder and holder.Parent then
				holder:Destroy()
			end
		end)
	end
	return burst
end

return VisualEffectsController
