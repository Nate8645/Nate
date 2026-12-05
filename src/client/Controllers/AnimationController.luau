--!strict
--[[
	AnimationController.luau
	STEAL & SURVIVE 2027 — Mobile-performant client-side procedural animations (v1.0.0-rc2).
	  • 8 creature animation styles (bounce, hover, orbit, flap, pulse, slither, glide, phase)
	  • Counter-rotating Grand Nexus Astrolabe & Biome orbital rings (SS27_SpinRing)
	  • Rainbow hue cycling for rare Prismatic mutations (SS27_PrismaticPart)
	  • Floating Nexus crystals, road lanterns, Secret Rift portals & Void Titan Boss
	  • Distance culling + Low-Graphics Mobile half-rate throttle
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))

local AnimationController = {}

local lowGraphicsMode = false
local frameCounter = 0

function AnimationController.SetLowGraphics(enabled: boolean)
	lowGraphicsMode = enabled
end

local function animateCreatureModel(model: Instance, t: number, camPos: Vector3, maxDist: number)
	if not model:IsA("Model") then
		return
	end
	local root = model.PrimaryPart
	if not root then
		return
	end
	local pos = root.Position
	if (pos - camPos).Magnitude > maxDist then
		return
	end

	local baseY = model:GetAttribute("BaseY")
	if type(baseY) ~= "number" then
		baseY = pos.Y
		model:SetAttribute("BaseY", baseY)
	end
	local phase = model:GetAttribute("PhaseOffset")
	local ph = if type(phase) == "number" then phase else 0
	local style = model:GetAttribute("AnimStyle") or "hover"

	local bobY = 0
	local yawSpeed = 0.55
	local tiltX = 0
	local tiltZ = 0

	if style == "bounce" then
		bobY = math.abs(math.sin(t * 3.2 + ph)) * 0.88
		yawSpeed = 0.45
	elseif style == "flap" then
		bobY = math.sin(t * 3.8 + ph) * 0.72
		yawSpeed = 0.42
		tiltZ = math.sin(t * 2.4 + ph) * 0.09
	elseif style == "orbit" then
		bobY = math.sin(t * 2.5 + ph) * 0.95
		yawSpeed = 1.25
		tiltX = math.cos(t * 1.6 + ph) * 0.08
	elseif style == "pulse" then
		bobY = math.sin(t * 2.1 + ph) * 0.58
		yawSpeed = 0.35
	elseif style == "slither" then
		bobY = math.sin(t * 2.9 + ph) * 0.48
		yawSpeed = 0.62
		tiltZ = math.sin(t * 3.6 + ph) * 0.16
	elseif style == "glide" then
		bobY = math.sin(t * 1.9 + ph) * 0.78 + math.cos(t * 3.8 + ph) * 0.14
		yawSpeed = 0.52
		tiltX = math.sin(t * 1.9 + ph) * 0.11
	elseif style == "phase" then
		bobY = math.sin(t * 3.4 + ph) * 0.85
		yawSpeed = 0.95 + math.sin(t * 2.0 + ph) * 0.35
		tiltZ = math.cos(t * 4.2 + ph) * 0.12
	elseif style == "coil" then
		bobY = math.sin(t * 2.6 + ph) * 0.75
		yawSpeed = 0.78
		tiltX = math.sin(t * 3.2 + ph) * 0.14
		tiltZ = math.cos(t * 3.2 + ph) * 0.14
	elseif style == "stalk" then
		bobY = math.max(0, math.sin(t * 2.2 + ph)) * 0.42
		yawSpeed = 0.38
		tiltX = math.sin(t * 4.4 + ph) * 0.08
	else
		bobY = math.sin(t * 2.2 + ph) * 0.55
	end

	local nextCF = CFrame.new(pos.X, (baseY :: number) + bobY, pos.Z)
		* CFrame.Angles(tiltX, t * yawSpeed + ph, tiltZ)
	model:PivotTo(nextCF)
end

function AnimationController.Start()
	RunService.Heartbeat:Connect(function()
		frameCounter += 1
		-- On Low Graphics Mobile Mode, throttle ambient animations to half rate for battery & FPS!
		if lowGraphicsMode and (frameCounter % 2 ~= 0) then
			return
		end

		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local camPos = cam.CFrame.Position
		local maxDist = if lowGraphicsMode then 115 else 225
		local t = os.clock()

		for _, inst in ipairs(CollectionService:GetTagged(Constants.TAG_WILD_CREATURE)) do
			animateCreatureModel(inst, t, camPos, maxDist)
		end

		for _, inst in ipairs(CollectionService:GetTagged(Constants.TAG_BASE_CREATURE)) do
			animateCreatureModel(inst, t, camPos, maxDist)
		end

		for _, inst in ipairs(CollectionService:GetTagged(Constants.TAG_BOSS_ENTITY)) do
			animateCreatureModel(inst, t * 0.78, camPos, 380)
		end

		-- Pulsing/ambient decorative world VFX stay paused by default in RC4 visual stability mode
		if Constants.DEFAULT_PULSING_NEON_ENABLED then
			for _, inst in ipairs(CollectionService:GetTagged(Constants.TAG_FLOATING_CRYSTAL)) do
				if inst:IsA("BasePart") then
					if (inst.Position - camPos).Magnitude <= maxDist then
						local baseY = inst:GetAttribute("BaseY")
						if type(baseY) == "number" then
							local ph = inst:GetAttribute("PhaseOffset") or 0
							local y = baseY + math.sin(t * 1.8 + (ph :: number)) * 1.15
							inst.CFrame = CFrame.new(inst.Position.X, y, inst.Position.Z)
								* CFrame.Angles(math.rad(16), t * 0.65 + (ph :: number), math.rad(16))
						end
					end
				end
			end

			-- Grand Central Nexus orbital astrolabe & biome halo rings
			for _, inst in ipairs(CollectionService:GetTagged(Constants.TAG_SPIN_RING)) do
				if inst:IsA("BasePart") and (inst.Position - camPos).Magnitude <= 360 then
					local speed = inst:GetAttribute("SpinSpeed")
					local sp = if type(speed) == "number" then speed else 0.5
					local tx = inst:GetAttribute("TiltX")
					local tz = inst:GetAttribute("TiltZ")
					local rx = math.rad(if type(tx) == "number" then tx else 18)
					local rz = math.rad(90 + (if type(tz) == "number" then tz else 0))
					inst.CFrame = CFrame.new(inst.Position) * CFrame.Angles(rx, t * sp, rz)
				end
			end

			-- Rainbow HSV shimmer on rare Prismatic mutated creatures
			if not lowGraphicsMode or (frameCounter % 4 == 0) then
				local hue = (t * 0.28) % 1
				local rainbow = Color3.fromHSV(hue, 0.78, 1)
				for _, inst in ipairs(CollectionService:GetTagged(Constants.TAG_PRISMATIC_PART)) do
					if inst:IsA("BasePart") then
						inst.Color = rainbow
					end
				end
			end

			for _, inst in ipairs(CollectionService:GetTagged(Constants.TAG_SECRET_PORTAL)) do
				if inst:IsA("BasePart") then
					inst.CFrame = CFrame.new(inst.Position) * CFrame.Angles(t * 1.8, math.rad(90), 0)
				end
			end

			-- Animated World Gateway Portals around Nexus plaza (v2.0.0-rc2)
			for _, inst in ipairs(CollectionService:GetTagged(Constants.TAG_WORLD_PORTAL)) do
				if inst:IsA("BasePart") and (inst.Position - camPos).Magnitude <= maxDist then
					local baseTrans = 0.25 + math.sin(t * 2.4) * 0.12
					inst.Transparency = math.clamp(baseTrans, 0.10, 0.45)
				end
			end

			-- Counter-rotating Celestial / Cosmic orbital halo rings
			for _, inst in ipairs(CollectionService:GetTagged(Constants.TAG_CELESTIAL_RING)) do
				if inst:IsA("BasePart") and (inst.Position - camPos).Magnitude <= maxDist then
					inst.CFrame = inst.CFrame * CFrame.Angles(0, 0.03, 0.015)
				end
			end
		end
	end)
end

return AnimationController
