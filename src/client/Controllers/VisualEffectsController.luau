--!strict
--[[
	VisualEffectsController.luau
	STEAL & SURVIVE 2027 — Floating reward popups, meteor shockwave bursts,
	carry-home guiding neon beam (huge first-30-seconds UX boost!) & micro camera shake.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

local VisualEffectsController = {}

local localPlayer = Players.LocalPlayer
local screenGui: ScreenGui? = nil
local cameraShakeEnabled = true
local guideBeam: Beam? = nil
local guideAtt0: Attachment? = nil
local guideAtt1: Attachment? = nil
local guideAnchor: Part? = nil

function VisualEffectsController.Init(parentGui: ScreenGui)
	screenGui = parentGui
end

function VisualEffectsController.SetCameraShake(enabled: boolean)
	cameraShakeEnabled = enabled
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
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.25
	ring.Anchored = true
	ring.CanCollide = false
	ring.Parent = workspace

	local tw =
		TweenService:Create(ring, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(26, 26, 26),
			Transparency = 1,
		})
	tw:Play()
	tw.Completed:Connect(function()
		ring:Destroy()
	end)

	-- Gentle micro camera shake if near explosion
	if cameraShakeEnabled and localPlayer.Character and localPlayer.Character.PrimaryPart then
		local dist = (localPlayer.Character.PrimaryPart.Position - pos).Magnitude
		if dist < 85 then
			local hum = localPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				task.spawn(function()
					local strength = math.clamp(1 - dist / 85, 0.15, 0.9) * 0.7
					for _ = 1, 5 do
						hum.CameraOffset =
							Vector3.new((math.random() - 0.5) * strength, (math.random() - 0.5) * strength, 0)
						task.wait(0.035)
					end
					hum.CameraOffset = Vector3.zero
				end)
			end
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

--[[
	Displays a bright luminous guiding beam pointing the player back to their own
	base Drop-Pad whenever they are carrying a creature or heist loot!
]]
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
		end
	elseif effectType == "PlayerEmoteSparkle" and type(payload) == "table" then
		VisualEffectsController.SpawnEmoteSparkle(payload.UserId or 0)
	end
end

return VisualEffectsController
