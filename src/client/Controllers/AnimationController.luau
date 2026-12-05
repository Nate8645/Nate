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

export type PerfTier = "HIGH" | "BALANCED" | "LOW"

local lowGraphicsMode = false
local reducedMotionMode = false
local frameCounter = 0
local perfTier: PerfTier = "HIGH"
local avgDt = 1 / 60

function AnimationController.SetLowGraphics(enabled: boolean)
	lowGraphicsMode = enabled
	if enabled then
		perfTier = "LOW"
	elseif perfTier == "LOW" then
		perfTier = "HIGH"
	end
end

function AnimationController.SetReducedMotion(enabled: boolean)
	reducedMotionMode = enabled
end

function AnimationController.GetPerformanceTier(): PerfTier
	return if lowGraphicsMode then "LOW" else perfTier
end

function AnimationController.SampleFrameDelta(dt: number): PerfTier
	if type(dt) ~= "number" or dt <= 0 or dt > 0.5 then
		return AnimationController.GetPerformanceTier()
	end
	avgDt = avgDt * 0.92 + dt * 0.08
	if lowGraphicsMode then
		perfTier = "LOW"
		return perfTier
	end
	local fps = 1 / math.max(avgDt, 0.001)
	if fps < Constants.PERF_LOW_FPS_THRESHOLD then
		perfTier = "LOW"
	elseif fps < Constants.PERF_HIGH_FPS_THRESHOLD then
		perfTier = "BALANCED"
	else
		perfTier = "HIGH"
	end
	return perfTier
end

function AnimationController.GetEffectiveCullDistance(): number
	local tier = AnimationController.GetPerformanceTier()
	if tier == "LOW" then
		return 105
	elseif tier == "BALANCED" then
		return 165
	end
	return 225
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
	elseif style == "sprint" then
		bobY = math.abs(math.sin(t * 4.8 + ph)) * 0.64
		yawSpeed = 0.72
		tiltX = math.sin(t * 4.8 + ph) * 0.14
	elseif style == "majestic" then
		bobY = math.sin(t * 1.45 + ph) * 0.85
		yawSpeed = 0.28
		tiltZ = math.sin(t * 1.1 + ph) * 0.06
	else
		bobY = math.sin(t * 2.2 + ph) * 0.55
	end

	-- Gentle amplitude scale for ReducedMotion accessibility
	if reducedMotionMode then
		bobY *= 0.25
		tiltX *= 0.2
		tiltZ *= 0.2
	end

	local nextCF = CFrame.new(pos.X, (baseY :: number) + bobY, pos.Z)
		* CFrame.Angles(tiltX, t * yawSpeed + ph, tiltZ)
	model:PivotTo(nextCF)
end

function AnimationController.Start()
	RunService.Heartbeat:Connect(function(dt: number?)
		frameCounter += 1
		if type(dt) == "number" then
			AnimationController.SampleFrameDelta(dt)
		end
		local tier = AnimationController.GetPerformanceTier()
		-- Adaptive mobile / weak-PC throttle: LOW -> 1/3 rate, BALANCED -> 1/2 rate
		if tier == "LOW" and (frameCounter % 3 ~= 0) then
			return
		elseif tier == "BALANCED" and (frameCounter % 2 ~= 0) then
			return
		end

		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local camPos = cam.CFrame.Position
		local maxDist = AnimationController.GetEffectiveCullDistance()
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

-- v2.3.0-rc1: 15-state procedural creature animation engine & 3-band distance throttling
local SUPPORTED_STATES: { string } = table.freeze({
	"idle",
	"walking",
	"running",
	"jumping",
	"flying",
	"sleeping",
	"eating",
	"happiness",
	"surprise",
	"collection",
	"evolution",
	"celebration",
	"following",
	"returning",
	"rare_reveal",
})

local STATE_SET: { [string]: boolean } = {}
for _, st in ipairs(SUPPORTED_STATES) do
	STATE_SET[st] = true
end

local graphicsProfile: "LOW" | "MEDIUM" | "HIGH" = "MEDIUM"

function AnimationController.GetSupportedStates(): { string }
	return SUPPORTED_STATES
end

function AnimationController.SetCreatureState(model: Instance, state: string): boolean
	if not STATE_SET[state] then
		return false
	end
	model:SetAttribute("AnimState", state)
	return true
end

function AnimationController.SetGraphicsProfile(profile: "LOW" | "MEDIUM" | "HIGH")
	if profile == "LOW" or profile == "MEDIUM" or profile == "HIGH" then
		graphicsProfile = profile
		lowGraphicsMode = (profile == "LOW")
	end
end

function AnimationController.GetGraphicsProfile(): "LOW" | "MEDIUM" | "HIGH"
	return graphicsProfile
end

function AnimationController.GetCullDistance(): number
	if graphicsProfile == "LOW" then
		return 105
	elseif graphicsProfile == "HIGH" then
		return 235
	end
	return 165
end

--- 3-band distance-based animation throttle:
---   Near (<= 42% cull): every frame
---   Mid  (<= 75% cull): every 2nd frame
---   Far  (<= 100% cull): every 4th frame
---   Beyond cull: skipped completely (returns false)
function AnimationController.ShouldStepAtDistance(dist: number, cullDist: number, frameIdx: number): boolean
	if dist < 0 or cullDist <= 0 or dist > cullDist then
		return false
	end
	local ratio = dist / cullDist
	if ratio <= 0.42 then
		return true
	elseif ratio <= 0.75 then
		return (frameIdx % 2) == 0
	end
	return (frameIdx % 4) == 0
end

--- Pure deterministic offset calculator for all 15 expressive creature states.
function AnimationController.ComputeStateOffset(state: string, t: number, phase: number): (number, number, number, number)
	local p = t + phase
	if state == "walking" then
		return math.abs(math.sin(p * 4.5)) * 0.28, 0, math.sin(p * 4.5) * 0.08, math.cos(p * 4.5) * 0.06
	elseif state == "running" then
		return math.abs(math.sin(p * 8.2)) * 0.48, 0.14, math.sin(p * 8.2) * 0.14, math.cos(p * 8.2) * 0.11
	elseif state == "jumping" then
		return math.max(0, math.sin(p * 4.2)) * 1.15, -math.cos(p * 4.2) * 0.18, 0, 0
	elseif state == "flying" then
		return 0.75 + math.sin(p * 2.8) * 0.42, math.cos(p * 2.8) * 0.12, math.sin(p * 1.6) * 0.22, math.sin(p * 3.1) * 0.14
	elseif state == "sleeping" then
		return -0.22 + math.sin(p * 1.1) * 0.06, 0.16, 0, math.sin(p * 0.9) * 0.04
	elseif state == "eating" then
		return math.sin(p * 6.0) * 0.08, 0.28 + math.sin(p * 6.0) * 0.16, 0, 0
	elseif state == "happiness" then
		return math.abs(math.sin(p * 6.4)) * 0.56, 0, math.sin(p * 6.4) * 0.28, math.sin(p * 6.4) * 0.16
	elseif state == "surprise" then
		return math.abs(math.sin(p * 9.0)) * 0.72, -0.18, 0, math.sin(p * 14.0) * 0.10
	elseif state == "collection" then
		return 0.45 + math.sin(p * 5.0) * 0.35, 0, p * 2.6, 0.10
	elseif state == "evolution" then
		return 0.95 + math.sin(p * 3.4) * 0.25, -0.08, p * 1.8, 0
	elseif state == "celebration" then
		return math.abs(math.sin(p * 5.6)) * 0.84, 0, p * 2.2, math.sin(p * 5.6) * 0.18
	elseif state == "following" then
		return math.abs(math.sin(p * 5.8)) * 0.36, 0.08, math.sin(p * 2.9) * 0.12, math.sin(p * 5.8) * 0.09
	elseif state == "returning" then
		return math.abs(math.sin(p * 6.6)) * 0.42, 0.10, math.sin(p * 3.3) * 0.10, 0
	elseif state == "rare_reveal" then
		return 0.85 + math.sin(p * 2.6) * 0.30, -0.12, p * 1.4, math.sin(p * 2.6) * 0.08
	end
	-- Default "idle": gentle living breathing bob
	return math.sin(p * 2.1) * 0.18, math.sin(p * 1.4) * 0.04, math.sin(p * 0.9) * 0.10, math.cos(p * 1.1) * 0.03
end

return AnimationController
