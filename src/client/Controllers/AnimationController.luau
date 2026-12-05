--!strict
--[[
	AnimationController.luau
	STEAL & SURVIVE 2027 (v3.0.0-rc2 — CREATURE PERFORMANCE HOTFIX)
	Smooth, frame-rate-independent, low-end-hardware-optimized client creature engine.

	Fixes root causes found in real Roblox Studio testing (v3.0.0-final-rc):
	  1. RenderStepped client update (camera-locked, eliminates 1-frame Heartbeat jitter).
	  2. NEVER global-frame-skips nearby creatures (LOD 0 near + carried always run EVERY frame!).
	  3. Client-side exponential interpolation & bounded dead-reckoning for carried wild
	     creatures, heist echoes/cores, and GiantTitanParade (replaces 4 Hz server PivotTo).
	  4. Single shared loop + pre-cached local offsets + ObjectPool rig reuse + single
	     workspace:BulkMoveTo(..., Enum.BulkMoveMode.FireCFrameChanged) per frame.
	  5. Natural gait, idle↔walk/fly/follow smoothstep state blending, shortest-angle yaw
	     steering, banking turns, shared-pivot head gaze, articulated wings/legs/tails/segments.
	  6. Frustum cone culling (+18 stud near bubble), 4-tier GPU LOD (LOW/MEDIUM/HIGH),
	     strict dynamic PointLight budget (4 / 10 / 20), particle rate scaling & detail hiding.
	  7. Real wall-clock performance diagnostics (FPS, frame ms, creature ms, active/rendered,
	     Anim Hz, Network Hz, automatic bottleneck classifier — never fabricated!).
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local ObjectPool = require(Shared:WaitForChild("Util"):WaitForChild("ObjectPool"))

local AnimationController = {}

export type PerfTier = "HIGH" | "BALANCED" | "LOW"
export type GraphicsProfileId = "LOW" | "MEDIUM" | "HIGH"
export type CreatureKind = "wild" | "base" | "boss" | "titan" | "carried"
export type LimbRole =
	"root"
	| "body"
	| "head"
	| "leg"
	| "wing"
	| "tail"
	| "arm"
	| "segment"
	| "tendril"
	| "orbit"

export type CachedLimb = {
	Part: BasePart,
	LocalCF: CFrame,
	HingeCF: CFrame,
	FromHingeCF: CFrame,
	Role: LimbRole,
	Side: number, -- -1 left, 0 center, +1 right
	DiagSign: number, -- alternating quadruped gait sign
	Index: number, -- segment / tendril index
	IsDetail: boolean, -- tiny decorative accents hidden at LOD 2 on LOW/MEDIUM
}

type CreatureRig = {
	Model: Model?,
	Root: BasePart?,
	Kind: CreatureKind,
	SpawnRootCF: CFrame,
	Parts: { CachedLimb },
	HeadPivot: Vector3,
	HasHead: boolean,
	PointLight: PointLight?,
	BaseLightBrightness: number,
	LastLightEnabled: boolean?,
	ParticleEmitter: ParticleEmitter?,
	BaseParticleRate: number,
	LastEmitterEnabled: boolean?,
	LastEmitterRate: number,
	Billboard: BillboardGui?,
	LastBillboardEnabled: boolean?,
	DetailHidden: boolean,
	-- Authoritative anchor & motion config
	AnchorPos: Vector3,
	BaseYaw: number,
	WanderRadius: number,
	Phase: number,
	Style: string,
	BodyShape: string,
	Scale: number,
	LocomotionKind: string, -- "walk" | "fly" | "swim" | "float"
	FollowUserId: number,
	FollowOffsetY: number,
	FollowOffsetZ: number,
	TitanRadius: number,
	TitanSpeed: number,
	TitanHeight: number,
	-- Smooth frame-rate-independent interpolation state
	CurrentPos: Vector3,
	TargetPos: Vector3,
	Velocity: Vector3,
	CurrentYaw: number,
	TargetYaw: number,
	BankRoll: number,
	PitchTilt: number,
	HeadYaw: number,
	HeadPitch: number,
	CurrentState: string,
	PrevState: string,
	StateBlend: number,
	AnimClock: number,
	-- Local bounded wander state (wild creatures only; never exceeds pickup tolerance!)
	WanderMode: string, -- "idle" | "walking"
	WanderTimer: number,
	WanderRng: number,
	WanderGoalX: number,
	WanderGoalZ: number,
	-- Network snapshot tracking (real update rate & bounded dead-reckoning)
	LastNetSeq: number,
	LastNetAngle: number,
	LastNetTime: number,
	LastNetPos: Vector3?,
	-- Scheduling & LOD
	StaggerSlot: number,
	PendingDt: number,
	LOD: number, -- 0=near, 1=mid, 2=far, 3=culled
	WasCulled: boolean,
	AddedConn: RBXScriptConnection?,
	RemovingConn: RBXScriptConnection?,
	PartCountSnapshot: number,
}

export type PerfDiagnostics = {
	ClientFps: number,
	FrameTimeMs: number,
	FrameTimePeakMs: number,
	CreatureUpdateMs: number,
	ActiveCreatureCount: number,
	RenderedCreatureCount: number,
	SteppedCreatureCount: number,
	FrustumCulledCount: number,
	DistanceCulledCount: number,
	BulkMovedPartCount: number,
	ActivePointLights: number,
	LightBudget: number,
	AnimUpdateHz: number,
	NetworkUpdateHz: number,
	GraphicsProfile: GraphicsProfileId,
	AdaptiveTier: PerfTier,
	CullDistance: number,
	UseBulkMoveTo: boolean,
	BottleneckHint: string,
	LodCounts: {
		Near: number,
		Mid: number,
		Far: number,
		Culled: number,
	},
	PoolMetrics: ObjectPool.PoolMetrics,
}

local TWO_PI = math.pi * 2
local IDENTITY_CF = CFrame.new(0, 0, 0)

-- State & settings
local lowGraphicsMode = false
local reducedMotionMode = false
local graphicsProfile: GraphicsProfileId = "MEDIUM"
local manualProfileSet = false
local perfTier: PerfTier = "HIGH"
local avgDt = 1 / 60
local frameCounter = 0
local started = false
local stepConn: RBXScriptConnection? = nil
local nextStaggerSlot = 0
local lastSyncAt = 0

-- Active rig caches (zero per-frame GetTagged allocation!)
local activeRigs: { CreatureRig } = {}
local rigsByModel: { [Model]: CreatureRig } = {}
local tagConns: { RBXScriptConnection } = {}
local supportsTagSignals = false

-- Reusable flat batch buffers for single workspace:BulkMoveTo call per frame
local batchParts: { BasePart } = {}
local batchCFrames: { CFrame } = {}
local hasNativeBulkMove = type((workspace :: any).BulkMoveTo) == "function"

-- Reusable fixed-size nearest PointLight shortlist (avoids per-frame table.sort!)
local lightRigs: { CreatureRig } = {}
local lightDistSq: { number } = {}

-- Real rolling telemetry counters (never fabricated!)
local peakDtWindow = 1 / 60
local peakResetAt = 0
local _lastCreatureUpdateMs = 0
local avgCreatureUpdateMs = 0
local lastRenderedCount = 0
local lastSteppedCount = 0
local lastFrustumCulled = 0
local lastDistCulled = 0
local lastBulkPartCount = 0
local lastActiveLights = 0
local lastLodNear = 0
local lastLodMid = 0
local lastLodFar = 0
local lastLodCulled = 0
local animStepsInWindow = 0
local animWindowStart = 0
local rollingAnimHz = 0
local netUpdatesInWindow = 0
local netWindowStart = 0
local rollingNetHz = 0
local hasDynamicNetCreature = false
local maxNetStalenessSec = 0

-- 15 expressive states (frozen contract verified by V23-086)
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

local FLYING_SHAPES: { [string]: boolean } = {
	dragon = true,
	phoenix = true,
	moth = true,
	owl = true,
	bird = true,
	bat = true,
	griffin = true,
	pegasus = true,
	wisp = true,
	fairy = true,
	valkyrie = true,
	harpy = true,
	seraph = true,
	butterfly = true,
	angel = true,
}

local SWIM_SHAPES: { [string]: boolean } = {
	serpent = true,
	koi = true,
	wyrm = true,
	jelly = true,
	jellyfish = true,
	leviathan = true,
	eel = true,
	whale = true,
	dolphin = true,
	shark = true,
	ray = true,
	manta = true,
	octopus = true,
	squid = true,
	nautilus = true,
}

local FLOAT_SHAPES: { [string]: boolean } = {
	singularity = true,
	geode = true,
	crystal = true,
	orb = true,
	cube = true,
	prism = true,
	monolith = true,
	nebula = true,
	comet = true,
	star = true,
	relic = true,
}

-- ============================================================================
-- Pure math & classification helpers (exported for deterministic regression tests)
-- ============================================================================

--- Frame-rate-independent exponential smoothing factor: 1 - exp(-speed * dt).
function AnimationController.ExpAlpha(speed: number, dt: number): number
	if dt <= 0 or speed <= 0 then
		return 0
	end
	local clampedDt = math.min(dt, 0.12)
	return 1 - math.exp(-speed * clampedDt)
end

--- Shortest-arc angle interpolation wrapped cleanly across [-pi, pi].
function AnimationController.LerpAngle(fromRad: number, toRad: number, alpha: number): number
	local diff = (toRad - fromRad) % TWO_PI
	if diff > math.pi then
		diff -= TWO_PI
	end
	return fromRad + diff * math.clamp(alpha, 0, 1)
end

local function smoothstep01(x: number): number
	local c = math.clamp(x, 0, 1)
	return c * c * (3 - 2 * c)
end

local function toObjectSpaceSafe(origin: CFrame, target: CFrame): CFrame
	local originAny: any = origin
	if type(originAny.ToObjectSpace) == "function" then
		return origin:ToObjectSpace(target)
	end
	if type(originAny.Inverse) == "function" then
		return origin:Inverse() * target
	end
	-- Fallback for minimal headless mocks lacking CFrame:Inverse / ToObjectSpace
	local dp = target.Position - origin.Position
	local rv = origin.RightVector
	local uv = origin.UpVector
	local lv = origin.LookVector
	local lx = dp.X * rv.X + dp.Y * rv.Y + dp.Z * rv.Z
	local ly = dp.X * uv.X + dp.Y * uv.Y + dp.Z * uv.Z
	local lz = -(dp.X * lv.X + dp.Y * lv.Y + dp.Z * lv.Z)
	return CFrame.new(lx, ly, lz)
end

--- Classifies a CreatureModelBuilder BasePart name into its articulated rig role + detail flag.
function AnimationController.ClassifyPartRole(partName: string): (LimbRole, boolean)
	if partName == "Root" then
		return "root", false
	end
	if partName == "EyeGlint" or string.sub(partName, 1, 17) == "SpeciesCheekMark_" then
		return "head", true
	end
	if string.sub(partName, 1, 15) == "EvolutionSpire_" then
		return "body", true
	end
	if string.sub(partName, 1, 22) == "EvolutionOrbitalShard_" then
		return "orbit", true
	end
	if
		string.sub(partName, 1, 4) == "Wing"
		or string.sub(partName, 1, 3) == "Fin"
		or string.sub(partName, 1, 7) == "WyrmFin"
		or string.sub(partName, 1, 18) == "EvolutionWingCrest"
	then
		return "wing", false
	end
	if
		string.sub(partName, 1, 3) == "Leg"
		or string.sub(partName, 1, 4) == "Foot"
		or string.sub(partName, 1, 3) == "Paw"
	then
		return "leg", false
	end
	if string.sub(partName, 1, 4) == "Tail" or string.sub(partName, 1, 19) == "SpeciesTailOrnament" then
		return "tail", false
	end
	if string.sub(partName, 1, 7) == "Segment" or string.sub(partName, 1, 7) == "WyrmSeg" then
		return "segment", false
	end
	if string.sub(partName, 1, 7) == "Tendril" then
		return "tendril", false
	end
	if
		string.sub(partName, 1, 3) == "Arm"
		or string.sub(partName, 1, 9) == "FloatFist"
		or string.sub(partName, 1, 6) == "Scythe"
	then
		return "arm", false
	end
	if
		string.sub(partName, 1, 9) == "OrbitRing"
		or string.sub(partName, 1, 13) == "CelestialRing"
		or string.sub(partName, 1, 5) == "Shard"
		or string.sub(partName, 1, 8) == "VoidCube"
		or string.sub(partName, 1, 8) == "StarNode"
		or partName == "PrismaticAuraRing"
		or partName == "CrownHalo"
		or partName == "OuterSpiral"
		or partName == "InnerSpiral"
	then
		return "orbit", false
	end
	if
		partName == "Head"
		or partName == "Snout"
		or partName == "Beak"
		or partName == "BeakOrCrest"
		or partName == "LeftEye"
		or partName == "RightEye"
		or partName == "Helm"
		or partName == "VisorHead"
		or partName == "SphinxHead"
		or partName == "NemesCrown"
		or partName == "Hood"
		or partName == "ManeRing"
		or string.sub(partName, 1, 3) == "Ear"
		or string.sub(partName, 1, 6) == "Antler"
		or string.sub(partName, 1, 7) == "Antenna"
		or string.sub(partName, 1, 4) == "Tusk"
		or string.sub(partName, 1, 8) == "WyrmHorn"
		or string.sub(partName, 1, 15) == "SpeciesTraitEar"
	then
		return "head", false
	end
	return "body", false
end

--- Fast zero-allocation cone frustum test with generous FOV pad & close-range safety sphere.
function AnimationController.IsInFrustum(
	point: Vector3,
	camCF: CFrame,
	halfFovCos: number,
	alwaysVisibleRadius: number
): boolean
	local cp = camCF.Position
	local dx = point.X - cp.X
	local dy = point.Y - cp.Y
	local dz = point.Z - cp.Z
	local distSq = dx * dx + dy * dy + dz * dz
	if distSq <= alwaysVisibleRadius * alwaysVisibleRadius then
		return true
	end
	local look = camCF.LookVector
	local dot = dx * look.X + dy * look.Y + dz * look.Z
	if dot <= 0 and halfFovCos >= 0 then
		return false
	end
	local invDist = 1 / math.sqrt(distSq)
	return (dot * invDist) >= halfFovCos
end

--- Deterministic bounded dead-reckoning for GiantTitanParade between server angle ticks.
--- Clamps extrapolation to CREATURE_MAX_EXTRAPOLATION_SECONDS so delayed packets never cause fly-aways!
function AnimationController.ComputeTitanSnapshotPose(
	lastAngle: number,
	speed: number,
	radius: number,
	baseHeight: number,
	elapsedSincePacket: number
): (Vector3, number)
	local clampedElapsed = math.clamp(elapsedSincePacket, 0, Constants.CREATURE_MAX_EXTRAPOLATION_SECONDS)
	local ang = lastAngle + speed * clampedElapsed
	local x = math.cos(ang) * radius
	local z = math.sin(ang) * radius
	-- Tangent velocity along circle (dx/dang = -sin(ang), dz/dang = cos(ang))
	local vx = -math.sin(ang) * speed
	local vz = math.cos(ang) * speed
	local yaw = math.atan2(-vx, -vz)
	return Vector3.new(x, baseHeight, z), yaw
end

local function resolveLocomotionKind(bodyShape: string, style: string): string
	if FLYING_SHAPES[bodyShape] or style == "flap" or style == "glide" then
		return "fly"
	end
	if SWIM_SHAPES[bodyShape] or style == "slither" or style == "coil" then
		return "swim"
	end
	if FLOAT_SHAPES[bodyShape] or style == "orbit" or style == "phase" or style == "pulse" then
		return "float"
	end
	return "walk"
end

local function nextHash01(seed: number): (number, number)
	local nxt = (seed * 1103515245 + 12345) % 2147483648
	return nxt, (nxt % 10000) / 10000
end

local function extractTrailingIndex(name: string): number
	local digits = string.match(name, "(%d+)$")
	if digits then
		return tonumber(digits) or 0
	end
	return 0
end

-- ============================================================================
-- Pooled CreatureRig Lifecycle (ObjectPool — zero-GC creature spawn/despawn!)
-- ============================================================================

local rigPool = ObjectPool.new({
	Name = "CreatureRigPool",
	InitialSize = 16,
	MaxSize = 160,
	Create = function(): CreatureRig
		return {
			Model = nil,
			Root = nil,
			Kind = "wild",
			SpawnRootCF = IDENTITY_CF,
			Parts = {},
			HeadPivot = Vector3.new(0, 0.6, -1.0),
			HasHead = false,
			PointLight = nil,
			BaseLightBrightness = 1.0,
			LastLightEnabled = nil,
			ParticleEmitter = nil,
			BaseParticleRate = 5,
			LastEmitterEnabled = nil,
			LastEmitterRate = -1,
			Billboard = nil,
			LastBillboardEnabled = nil,
			DetailHidden = false,
			AnchorPos = Vector3.zero,
			BaseYaw = 0,
			WanderRadius = 0,
			Phase = 0,
			Style = "hover",
			BodyShape = "fox",
			Scale = 1,
			LocomotionKind = "walk",
			FollowUserId = 0,
			FollowOffsetY = 4.0,
			FollowOffsetZ = 2.8,
			TitanRadius = 38,
			TitanSpeed = 0.42,
			TitanHeight = 10,
			CurrentPos = Vector3.zero,
			TargetPos = Vector3.zero,
			Velocity = Vector3.zero,
			CurrentYaw = 0,
			TargetYaw = 0,
			BankRoll = 0,
			PitchTilt = 0,
			HeadYaw = 0,
			HeadPitch = 0,
			CurrentState = "idle",
			PrevState = "idle",
			StateBlend = 1,
			AnimClock = 0,
			WanderMode = "idle",
			WanderTimer = 1.5,
			WanderRng = 1337,
			WanderGoalX = 0,
			WanderGoalZ = 0,
			LastNetSeq = 0,
			LastNetAngle = 0,
			LastNetTime = 0,
			LastNetPos = nil,
			StaggerSlot = 0,
			PendingDt = 0,
			LOD = 0,
			WasCulled = false,
			AddedConn = nil,
			RemovingConn = nil,
			PartCountSnapshot = 0,
		}
	end,
	Reset = function(rig: CreatureRig)
		if rig.AddedConn then
			pcall(function()
				(rig.AddedConn :: RBXScriptConnection):Disconnect()
			end)
			rig.AddedConn = nil
		end
		if rig.RemovingConn then
			pcall(function()
				(rig.RemovingConn :: RBXScriptConnection):Disconnect()
			end)
			rig.RemovingConn = nil
		end
		rig.Model = nil
		rig.Root = nil
		table.clear(rig.Parts)
		rig.PointLight = nil
		rig.ParticleEmitter = nil
		rig.Billboard = nil
		rig.LastLightEnabled = nil
		rig.LastEmitterEnabled = nil
		rig.LastEmitterRate = -1
		rig.LastBillboardEnabled = nil
		rig.DetailHidden = false
		rig.LastNetPos = nil
		rig.PendingDt = 0
		rig.WasCulled = false
	end,
})

local function cachePartEntry(
	rig: CreatureRig,
	part: BasePart,
	rootCF: CFrame,
	headPivot: Vector3
): CachedLimb
	local role, isDetail = AnimationController.ClassifyPartRole(part.Name)
	local localCF = if role == "root" then IDENTITY_CF else toObjectSpaceSafe(rootCF, part.CFrame)
	local lp = localCF.Position
	local side = 0
	if lp.X > 0.08 or string.sub(part.Name, -1) == "R" then
		side = 1
	elseif lp.X < -0.08 or string.sub(part.Name, -1) == "L" then
		side = -1
	end
	local diagSign = if (lp.X * lp.Z) >= 0 then 1 else -1
	local idx = extractTrailingIndex(part.Name)

	local hingeCF = IDENTITY_CF
	if role == "wing" then
		-- Flap from shoulder joint close to torso spine
		hingeCF = CFrame.new(lp.X * 0.32, lp.Y, lp.Z)
	elseif role == "leg" then
		-- Swing from hip joint at top of leg
		hingeCF = CFrame.new(lp.X, lp.Y + 0.30 * rig.Scale, lp.Z)
	elseif role == "tail" then
		-- Wag from tail root close to rear of torso
		hingeCF = CFrame.new(0, lp.Y, lp.Z * 0.55)
	elseif role == "head" and rig.HasHead then
		-- Shared head pivot keeps eyes, eye glints, snout, ears & horns welded together!
		hingeCF = CFrame.new(headPivot)
	elseif role == "arm" then
		hingeCF = CFrame.new(lp.X * 0.65, lp.Y + 0.25 * rig.Scale, lp.Z)
	elseif role == "segment" or role == "tendril" then
		hingeCF = CFrame.new(lp)
	end

	local fromHinge = if hingeCF == IDENTITY_CF then localCF else toObjectSpaceSafe(hingeCF, localCF)
	return {
		Part = part,
		LocalCF = localCF,
		HingeCF = hingeCF,
		FromHingeCF = fromHinge,
		Role = role,
		Side = side,
		DiagSign = diagSign,
		Index = idx,
		IsDetail = isDetail,
	}
end

local function rebuildRigParts(rig: CreatureRig, model: Model, root: BasePart, refRootCF: CFrame)
	table.clear(rig.Parts)
	rig.PointLight = nil
	rig.ParticleEmitter = nil
	rig.Billboard = nil
	rig.HasHead = false
	rig.HeadPivot = Vector3.new(0, 0.6 * rig.Scale, -1.0 * rig.Scale)

	local children = model:GetChildren()
	rig.PartCountSnapshot = #children

	-- First pass: locate shared head pivot so eyes/snout/ears never detach when head turns
	for _, ch in ipairs(children) do
		if ch:IsA("BasePart") then
			local n = ch.Name
			if n == "Head" or n == "SphinxHead" or n == "VisorHead" or n == "Helm" then
				rig.HeadPivot = toObjectSpaceSafe(refRootCF, ch.CFrame).Position
				rig.HasHead = true
				break
			end
		end
	end

	-- Root goes first
	table.insert(rig.Parts, cachePartEntry(rig, root, refRootCF, rig.HeadPivot))

	for _, ch in ipairs(children) do
		if ch:IsA("BasePart") and ch ~= root then
			-- Ensure CanTouch is disabled even on legacy/minimal parts
			pcall(function()
				ch.CanTouch = false
			end)
			table.insert(rig.Parts, cachePartEntry(rig, ch, refRootCF, rig.HeadPivot))
		end
	end

	-- Cache cosmetic children on Root once (zero per-frame FindFirstChild!)
	for _, rc in ipairs(root:GetChildren()) do
		if rc:IsA("PointLight") then
			rig.PointLight = rc
			local bb = rc:GetAttribute("BaseBrightness")
			rig.BaseLightBrightness = if type(bb) == "number" then bb else rc.Brightness
		elseif rc:IsA("ParticleEmitter") then
			rig.ParticleEmitter = rc
			local br = rc:GetAttribute("BaseRate")
			rig.BaseParticleRate = if type(br) == "number" then br else rc.Rate
		elseif rc:IsA("BillboardGui") then
			rig.Billboard = rc
		end
	end
end

local function unregisterCreature(inst: Instance)
	if not inst:IsA("Model") then
		return
	end
	local rig = rigsByModel[inst]
	if not rig then
		return
	end
	rigsByModel[inst] = nil
	for i = #activeRigs, 1, -1 do
		if activeRigs[i] == rig then
			-- O(1) swap-remove for dense array iteration
			local last = #activeRigs
			activeRigs[i] = activeRigs[last]
			activeRigs[last] = nil :: any
			break
		end
	end
	rigPool:Release(rig)
end

local function registerCreature(inst: Instance, kind: CreatureKind)
	if not inst:IsA("Model") then
		return
	end
	if rigsByModel[inst] then
		return
	end
	local root = inst.PrimaryPart
	if not root then
		return
	end

	local rig = rigPool:Acquire()
	rig.Model = inst
	rig.Root = root
	rig.Kind = kind

	local rootCF = root.CFrame
	rig.SpawnRootCF = rootCF

	local attrAnchor = inst:GetAttribute("AnchorPos")
	local baseYAttr = inst:GetAttribute("BaseY")
	if typeof(attrAnchor) == "Vector3" then
		rig.AnchorPos = attrAnchor :: Vector3
	else
		local rp = rootCF.Position
		local by = if type(baseYAttr) == "number" then baseYAttr else rp.Y
		rig.AnchorPos = Vector3.new(rp.X, by, rp.Z)
		if type(baseYAttr) ~= "number" then
			inst:SetAttribute("BaseY", by)
		end
	end

	local baseYawAttr = inst:GetAttribute("BaseYaw")
	if type(baseYawAttr) == "number" then
		rig.BaseYaw = baseYawAttr
	else
		local lv = rootCF.LookVector
		rig.BaseYaw = math.atan2(-lv.X, -lv.Z)
	end

	local phaseAttr = inst:GetAttribute("PhaseOffset")
	rig.Phase = if type(phaseAttr) == "number" then phaseAttr else (nextStaggerSlot * 1.17) % TWO_PI

	local styleAttr = inst:GetAttribute("AnimStyle")
	rig.Style = if type(styleAttr) == "string" then styleAttr else "hover"

	local shapeAttr = inst:GetAttribute("BodyShape")
	rig.BodyShape = if type(shapeAttr) == "string" then shapeAttr else "fox"

	local scaleAttr = inst:GetAttribute("CreatureScale")
	rig.Scale = if type(scaleAttr) == "number" and scaleAttr > 0 then scaleAttr else 1

	rig.LocomotionKind = resolveLocomotionKind(rig.BodyShape, rig.Style)

	local wanderAttr = inst:GetAttribute("WanderRadius")
	if type(wanderAttr) == "number" then
		rig.WanderRadius = math.max(0, wanderAttr)
	elseif kind == "wild" then
		rig.WanderRadius = Constants.CREATURE_WANDER_RADIUS_DEFAULT
	else
		rig.WanderRadius = 0
	end

	local followUid = inst:GetAttribute("FollowUserId")
	rig.FollowUserId = if type(followUid) == "number" then followUid else 0
	local offY = inst:GetAttribute("FollowOffsetY")
	rig.FollowOffsetY = if type(offY) == "number" then offY else 4.0
	local offZ = inst:GetAttribute("FollowOffsetZ")
	rig.FollowOffsetZ = if type(offZ) == "number" then offZ else 2.8

	local tRad = inst:GetAttribute("TitanRadius")
	rig.TitanRadius = if type(tRad) == "number" then tRad else 38
	local tSpd = inst:GetAttribute("TitanSpeed")
	rig.TitanSpeed = if type(tSpd) == "number" then tSpd else 0.42
	local tHgt = inst:GetAttribute("TitanHeight")
	rig.TitanHeight = if type(tHgt) == "number" then tHgt else 10
	local tAng = inst:GetAttribute("TitanAngle")
	rig.LastNetAngle = if type(tAng) == "number" then tAng else 0

	local initSeq = inst:GetAttribute("ServerNetSeq")
	rig.LastNetSeq = if type(initSeq) == "number" then initSeq else 0
	rig.LastNetTime = os.clock()
	local initTarget = inst:GetAttribute("TargetPos")
	rig.LastNetPos = if typeof(initTarget) == "Vector3" then initTarget :: Vector3 else nil

	rig.CurrentPos = rootCF.Position
	rig.TargetPos = rig.AnchorPos
	rig.Velocity = Vector3.zero
	rig.CurrentYaw = rig.BaseYaw + (if kind == "wild" then (rig.Phase % TWO_PI) else 0)
	rig.TargetYaw = rig.CurrentYaw
	rig.BankRoll = 0
	rig.PitchTilt = 0
	rig.HeadYaw = 0
	rig.HeadPitch = 0

	local stateAttr = inst:GetAttribute("AnimState")
	local initState = if type(stateAttr) == "string" and STATE_SET[stateAttr]
		then stateAttr
		elseif kind == "carried" then "following"
		elseif kind == "titan" then "flying"
		elseif rig.LocomotionKind == "fly" then "flying"
		else "idle"
	rig.CurrentState = initState
	rig.PrevState = initState
	rig.StateBlend = 1
	rig.AnimClock = rig.Phase

	nextStaggerSlot += 1
	rig.StaggerSlot = nextStaggerSlot
	rig.WanderRng = (nextStaggerSlot * 7919 + math.floor(rig.Phase * 1000)) % 2147483647 + 1
	local rNext, u = nextHash01(rig.WanderRng)
	rig.WanderRng = rNext
	rig.WanderMode = if rig.LocomotionKind == "walk" and u < 0.45 then "walking" else "idle"
	rig.WanderTimer = 1.2 + u * 2.6
	rig.WanderGoalX = 0
	rig.WanderGoalZ = 0
	rig.PendingDt = 0
	rig.LOD = 0
	rig.WasCulled = false

	rebuildRigParts(rig, inst, root, rootCF)

	-- Guard against StreamingEnabled / staggered child replication on slow connections
	local okAnc, ancConn = pcall(function()
		return inst.AncestryChanged:Connect(function(_, newParent)
			if newParent == nil then
				unregisterCreature(inst)
			end
		end)
	end)
	if okAnc and ancConn then
		rig.RemovingConn = ancConn
	end

	local okChild, childConn = pcall(function()
		return inst.ChildAdded:Connect(function(ch: Instance)
			if ch:IsA("BasePart") and rig.Model == inst and rig.Root == root then
				pcall(function()
					ch.CanTouch = false
				end)
				table.insert(rig.Parts, cachePartEntry(rig, ch, rig.SpawnRootCF, rig.HeadPivot))
				rig.PartCountSnapshot += 1
			end
		end)
	end)
	if okChild and childConn then
		rig.AddedConn = childConn
	end

	rigsByModel[inst] = rig
	table.insert(activeRigs, rig)
end

local TAG_KIND_PAIRS: { { Tag: string, Kind: CreatureKind } } = {
	{ Tag = Constants.TAG_WILD_CREATURE, Kind = "wild" },
	{ Tag = Constants.TAG_BASE_CREATURE, Kind = "base" },
	{ Tag = Constants.TAG_CARRIED_CREATURE, Kind = "carried" },
	{ Tag = Constants.TAG_TITAN_CREATURE, Kind = "titan" },
	{ Tag = Constants.TAG_BOSS_ENTITY, Kind = "boss" },
}

local function syncTaggedCreatures()
	for _, entry in ipairs(TAG_KIND_PAIRS) do
		local tagged = CollectionService:GetTagged(entry.Tag)
		for _, inst in ipairs(tagged) do
			if inst.Parent ~= nil and inst:IsA("Model") and not rigsByModel[inst] then
				registerCreature(inst, entry.Kind)
			end
		end
	end
	-- Reclaim destroyed/unparented rigs
	for i = #activeRigs, 1, -1 do
		local rig = activeRigs[i]
		local m = rig.Model
		if not m or m.Parent == nil or not rig.Root or rig.Root.Parent == nil then
			if m then
				rigsByModel[m] = nil
			end
			local last = #activeRigs
			activeRigs[i] = activeRigs[last]
			activeRigs[last] = nil :: any
			rigPool:Release(rig)
		end
	end
end

local function subscribeTagSignals()
	for _, c in ipairs(tagConns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	table.clear(tagConns)

	local csAny: any = CollectionService
	if type(csAny.GetInstanceAddedSignal) ~= "function" then
		supportsTagSignals = false
		return
	end

	local attached = 0
	for _, entry in ipairs(TAG_KIND_PAIRS) do
		local okAdd, addSig = pcall(function()
			return CollectionService:GetInstanceAddedSignal(entry.Tag)
		end)
		if okAdd and addSig then
			table.insert(
				tagConns,
				addSig:Connect(function(inst: Instance)
					registerCreature(inst, entry.Kind)
				end)
			)
			attached += 1
		end
		local okRem, remSig = pcall(function()
			return CollectionService:GetInstanceRemovedSignal(entry.Tag)
		end)
		if okRem and remSig then
			table.insert(
				tagConns,
				remSig:Connect(function(inst: Instance)
					unregisterCreature(inst)
				end)
			)
		end
	end
	supportsTagSignals = (attached > 0)
end

-- ============================================================================
-- Settings & Graphics Profiles (preserves V21-18 & V23-095 contracts!)
-- ============================================================================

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

--- Effective cull distance derived from adaptive performance tier (V21-18 contract: 105 / 165 / 225).
function AnimationController.GetEffectiveCullDistance(): number
	local tier = AnimationController.GetPerformanceTier()
	if tier == "LOW" then
		return 105
	elseif tier == "BALANCED" then
		return 165
	end
	return 225
end

function AnimationController.SetGraphicsProfile(profile: GraphicsProfileId)
	if profile == "LOW" or profile == "MEDIUM" or profile == "HIGH" then
		graphicsProfile = profile
		manualProfileSet = true
		lowGraphicsMode = (profile == "LOW")
		if profile == "LOW" then
			perfTier = "LOW"
		elseif profile == "MEDIUM" then
			perfTier = "BALANCED"
		else
			perfTier = "HIGH"
		end
	end
end

function AnimationController.GetGraphicsProfile(): GraphicsProfileId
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

local function getRuntimeCullDistance(): number
	local profDist = AnimationController.GetCullDistance()
	if manualProfileSet then
		-- Manual HIGH/MEDIUM still gently trims if FPS tanks below low threshold
		if graphicsProfile == "HIGH" and perfTier == "LOW" then
			return 185
		end
		return profDist
	end
	return math.min(profDist, AnimationController.GetEffectiveCullDistance())
end

local function getPointLightBudget(): number
	if graphicsProfile == "LOW" then
		return Constants.CREATURE_POINTLIGHT_BUDGET_LOW
	elseif graphicsProfile == "HIGH" then
		return Constants.CREATURE_POINTLIGHT_BUDGET_HIGH
	end
	return Constants.CREATURE_POINTLIGHT_BUDGET_MEDIUM
end

local function getParticleRateScale(): number
	if graphicsProfile == "LOW" then
		return 0.25
	elseif graphicsProfile == "HIGH" then
		return 1.0
	end
	return 0.60
end

--- 3-band distance-based animation throttle (V23-090..094 contract):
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

function AnimationController.GetSupportedStates(): { string }
	return SUPPORTED_STATES
end

function AnimationController.SetCreatureState(model: Instance, state: string): boolean
	if not STATE_SET[state] then
		return false
	end
	model:SetAttribute("AnimState", state)
	if model:IsA("Model") then
		local rig = rigsByModel[model]
		if rig and rig.CurrentState ~= state then
			rig.PrevState = rig.CurrentState
			rig.CurrentState = state
			rig.StateBlend = 0
		end
	end
	return true
end

--- Pure deterministic offset calculator for all 15 expressive creature states (V23-089).
function AnimationController.ComputeStateOffset(
	state: string,
	t: number,
	phase: number
): (number, number, number, number)
	local p = t + phase
	if state == "walking" then
		return math.abs(math.sin(p * 4.5)) * 0.28, 0, math.sin(p * 4.5) * 0.08, math.cos(p * 4.5) * 0.06
	elseif state == "running" then
		return math.abs(math.sin(p * 8.2)) * 0.48, 0.14, math.sin(p * 8.2) * 0.14, math.cos(p * 8.2) * 0.11
	elseif state == "jumping" then
		return math.max(0, math.sin(p * 4.2)) * 1.15, -math.cos(p * 4.2) * 0.18, 0, 0
	elseif state == "flying" then
		return 0.75 + math.sin(p * 2.8) * 0.42,
			math.cos(p * 2.8) * 0.12,
			math.sin(p * 1.6) * 0.22,
			math.sin(p * 3.1) * 0.14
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
	return math.sin(p * 2.1) * 0.18,
		math.sin(p * 1.4) * 0.04,
		math.sin(p * 0.9) * 0.10,
		math.cos(p * 1.1) * 0.03
end

-- ============================================================================
-- Internal state transition, cosmetic LOD & articulated rig evaluator
-- ============================================================================

local function transitionState(rig: CreatureRig, nextState: string)
	if rig.CurrentState ~= nextState and STATE_SET[nextState] then
		rig.PrevState = rig.CurrentState
		rig.CurrentState = nextState
		rig.StateBlend = 0
	end
end

local function pollNetworkSeq(rig: CreatureRig, model: Model, now: number): boolean
	local seq = model:GetAttribute("ServerNetSeq")
	if type(seq) == "number" and seq ~= rig.LastNetSeq then
		rig.LastNetSeq = seq
		rig.LastNetTime = now
		netUpdatesInWindow += 1
		return true
	end
	return false
end

local function applyCosmeticLod(
	rig: CreatureRig,
	lod: number,
	dist: number,
	allowLight: boolean,
	particleScale: number
)
	local emitter = rig.ParticleEmitter
	if emitter then
		local wantEmit = false
		local wantRate = 0
		if lod == 0 then
			if graphicsProfile == "LOW" then
				wantEmit = (dist <= 28)
			else
				wantEmit = true
			end
			wantRate = math.max(1, math.floor(rig.BaseParticleRate * particleScale + 0.5))
		elseif lod == 1 and graphicsProfile ~= "LOW" then
			wantEmit = true
			wantRate = math.max(1, math.floor(rig.BaseParticleRate * particleScale * 0.45 + 0.5))
		end
		if rig.LastEmitterEnabled ~= wantEmit then
			emitter.Enabled = wantEmit
			rig.LastEmitterEnabled = wantEmit
		end
		if wantEmit and rig.LastEmitterRate ~= wantRate then
			emitter.Rate = wantRate
			rig.LastEmitterRate = wantRate
		end
	end

	local bb = rig.Billboard
	if bb then
		local maxBbDist = if graphicsProfile == "LOW" then 48 elseif graphicsProfile == "HIGH" then 80 else 64
		local wantBb = (lod <= 1) and (dist <= maxBbDist)
		if rig.LastBillboardEnabled ~= wantBb then
			bb.Enabled = wantBb
			rig.LastBillboardEnabled = wantBb
		end
	end

	local pl = rig.PointLight
	if pl then
		if rig.LastLightEnabled ~= allowLight then
			pl.Enabled = allowLight
			rig.LastLightEnabled = allowLight
		end
	end

	local wantHideDetail = (graphicsProfile == "LOW" and dist > 42)
		or (graphicsProfile == "MEDIUM" and lod >= 2)
	if rig.DetailHidden ~= wantHideDetail then
		rig.DetailHidden = wantHideDetail
		local mod = if wantHideDetail then 1 else 0
		for _, limb in ipairs(rig.Parts) do
			if limb.IsDetail then
				pcall(function()
					limb.Part.LocalTransparencyModifier = mod
				end)
			end
		end
	end
end

local function updateRigMotion(
	rig: CreatureRig,
	dt: number,
	now: number,
	localCharPos: Vector3?,
	snapped: boolean
)
	local model = rig.Model
	if not model then
		return
	end

	local motionScale = if reducedMotionMode then 0.25 else 1.0
	local kind = rig.Kind
	local moveSpeedRatio = 0 -- 0 = idle, 1 = brisk walk/follow, 1.5 = sprint

	if kind == "carried" then
		-- Smooth client-side follow directly against target player's interpolated Character!
		hasDynamicNetCreature = true
		local updated = pollNetworkSeq(rig, model, now)
		if updated then
			local tp = model:GetAttribute("TargetPos")
			if typeof(tp) == "Vector3" then
				rig.LastNetPos = tp :: Vector3
			end
		end

		local targetPlr: Player? = nil
		if rig.FollowUserId ~= 0 then
			local okP, plr = pcall(function()
				return Players:GetPlayerByUserId(rig.FollowUserId)
			end)
			if okP then
				targetPlr = plr
			end
		end

		local desiredPos = rig.TargetPos
		local desiredYaw = rig.TargetYaw
		local hrpSpeed = 0

		if targetPlr and targetPlr.Character and targetPlr.Character.PrimaryPart then
			local hrp = targetPlr.Character.PrimaryPart
			local hrpCF = hrp.CFrame
			local offsetCF = hrpCF * CFrame.new(0, rig.FollowOffsetY, rig.FollowOffsetZ)
			desiredPos = offsetCF.Position
			local look = hrpCF.LookVector
			desiredYaw = math.atan2(-look.X, -look.Z)
			local dx = desiredPos.X - rig.CurrentPos.X
			local dz = desiredPos.Z - rig.CurrentPos.Z
			local horizGap = math.sqrt(dx * dx + dz * dz)
			hrpSpeed = horizGap * Constants.CREATURE_INTERP_POS_SPEED
			if horizGap > 0.75 then
				-- Face slightly toward travel vector when trailing behind player
				desiredYaw = AnimationController.LerpAngle(desiredYaw, math.atan2(-dx, -dz), 0.55)
			end
		elseif rig.LastNetPos then
			local np = rig.LastNetPos
			desiredPos = Vector3.new(np.X, np.Y + rig.FollowOffsetY, np.Z + rig.FollowOffsetZ)
		end

		rig.TargetPos = desiredPos
		local gap = (desiredPos - rig.CurrentPos).Magnitude
		if snapped or gap >= Constants.CREATURE_SNAP_TELEPORT_DISTANCE then
			-- Snap ONLY on genuine cross-map teleports (e.g. Home TP) or fresh stream-in
			rig.CurrentPos = desiredPos
			rig.CurrentYaw = desiredYaw
			rig.Velocity = Vector3.zero
		else
			local posAlpha = AnimationController.ExpAlpha(Constants.CREATURE_INTERP_POS_SPEED, dt)
			local prevPos = rig.CurrentPos
			rig.CurrentPos = prevPos + (desiredPos - prevPos) * posAlpha
			local invDt = 1 / math.max(dt, 0.001)
			rig.Velocity = (rig.CurrentPos - prevPos) * invDt
			local rotAlpha = AnimationController.ExpAlpha(Constants.CREATURE_INTERP_ROT_SPEED, dt)
			local prevYaw = rig.CurrentYaw
			rig.CurrentYaw = AnimationController.LerpAngle(prevYaw, desiredYaw, rotAlpha)
			local yawDelta = ((rig.CurrentYaw - prevYaw + math.pi) % TWO_PI) - math.pi
			local targetBank = math.clamp(-yawDelta * invDt * 0.14, -0.32, 0.32) * motionScale
			rig.BankRoll += (targetBank - rig.BankRoll) * rotAlpha
		end

		local spd =
			math.max(hrpSpeed, math.sqrt(rig.Velocity.X * rig.Velocity.X + rig.Velocity.Z * rig.Velocity.Z))
		if spd > 15 then
			transitionState(rig, "running")
			moveSpeedRatio = 1.45
		elseif spd > 1.8 then
			transitionState(rig, "following")
			moveSpeedRatio = math.clamp(spd / 12, 0.35, 1.15)
		else
			transitionState(rig, "idle")
			moveSpeedRatio = 0.08
		end
	elseif kind == "titan" then
		-- Smooth circular parade with bounded dead-reckoning between server angle updates!
		hasDynamicNetCreature = true
		local updated = pollNetworkSeq(rig, model, now)
		if updated then
			local angAttr = model:GetAttribute("TitanAngle")
			if type(angAttr) == "number" then
				rig.LastNetAngle = angAttr
			end
		end
		local stale = math.max(0, now - rig.LastNetTime)
		if stale > maxNetStalenessSec then
			maxNetStalenessSec = stale
		end

		local targetPos, tangentYaw = AnimationController.ComputeTitanSnapshotPose(
			rig.LastNetAngle,
			rig.TitanSpeed,
			rig.TitanRadius,
			rig.TitanHeight,
			stale
		)
		rig.TargetPos = targetPos
		rig.TargetYaw = tangentYaw

		local gap = (targetPos - rig.CurrentPos).Magnitude
		if snapped or gap >= Constants.CREATURE_SNAP_TELEPORT_DISTANCE then
			rig.CurrentPos = targetPos
			rig.CurrentYaw = tangentYaw
		else
			local posAlpha = AnimationController.ExpAlpha(9.0, dt)
			rig.CurrentPos = rig.CurrentPos + (targetPos - rig.CurrentPos) * posAlpha
			local rotAlpha = AnimationController.ExpAlpha(7.5, dt)
			rig.CurrentYaw = AnimationController.LerpAngle(rig.CurrentYaw, tangentYaw, rotAlpha)
		end
		-- Graceful inward banking lean around the circular Nexus parade
		rig.BankRoll += (-0.14 * motionScale - rig.BankRoll) * AnimationController.ExpAlpha(6.0, dt)
		transitionState(rig, "flying")
		moveSpeedRatio = 1.0
	elseif kind == "wild" and rig.WanderRadius > 0.05 then
		-- Natural bounded local patrol strictly inside server pickup tolerance!
		local ax, ay, az = rig.AnchorPos.X, rig.AnchorPos.Y, rig.AnchorPos.Z
		local loco = rig.LocomotionKind
		local rad = rig.WanderRadius

		if loco == "fly" then
			-- Graceful figure-8 / sweeping oval hover-glide within WanderRadius
			local wt = now * 0.68 + rig.Phase
			local gx = math.sin(wt) * rad * 0.92
			local gz = math.sin(wt * 2.0) * rad * 0.48
			local vx = math.cos(wt) * rad * 0.92 * 0.68
			local vz = math.cos(wt * 2.0) * rad * 0.48 * 1.36
			local desired = Vector3.new(ax + gx, ay + 0.45, az + gz)
			local desiredYaw = math.atan2(-vx, -vz)
			if snapped then
				rig.CurrentPos = desired
				rig.CurrentYaw = desiredYaw
			else
				local pA = AnimationController.ExpAlpha(6.5, dt)
				rig.CurrentPos = rig.CurrentPos + (desired - rig.CurrentPos) * pA
				local prevYaw = rig.CurrentYaw
				rig.CurrentYaw =
					AnimationController.LerpAngle(prevYaw, desiredYaw, AnimationController.ExpAlpha(6.0, dt))
				local yawRate = (((rig.CurrentYaw - prevYaw + math.pi) % TWO_PI) - math.pi)
					/ math.max(dt, 0.001)
				rig.BankRoll += (math.clamp(-yawRate * 0.16, -0.26, 0.26) * motionScale - rig.BankRoll) * pA
			end
			transitionState(rig, "flying")
			moveSpeedRatio = 0.85
		elseif loco == "swim" then
			-- Silky S-curve glide within WanderRadius
			local wt = now * 0.62 + rig.Phase
			local gx = math.cos(wt) * rad * 0.85
			local gz = math.sin(wt) * rad * 0.65
			local vx = -math.sin(wt) * rad * 0.85 * 0.62
			local vz = math.cos(wt) * rad * 0.65 * 0.62
			local desired = Vector3.new(ax + gx, ay, az + gz)
			local desiredYaw = math.atan2(-vx, -vz)
			if snapped then
				rig.CurrentPos = desired
				rig.CurrentYaw = desiredYaw
			else
				local pA = AnimationController.ExpAlpha(7.0, dt)
				rig.CurrentPos = rig.CurrentPos + (desired - rig.CurrentPos) * pA
				rig.CurrentYaw = AnimationController.LerpAngle(
					rig.CurrentYaw,
					desiredYaw,
					AnimationController.ExpAlpha(6.5, dt)
				)
				rig.BankRoll += (math.sin(wt * 2.0) * 0.10 * motionScale - rig.BankRoll) * pA
			end
			transitionState(rig, "walking")
			moveSpeedRatio = 0.80
		elseif loco == "float" then
			-- Serene floating hover with tiny organic drift & slow gaze sway (NOT a spinning top!)
			local wt = now * 0.45 + rig.Phase
			local desired = Vector3.new(
				ax + math.sin(wt) * math.min(rad * 0.45, 1.1),
				ay + 0.25,
				az + math.cos(wt * 0.8) * math.min(rad * 0.45, 1.1)
			)
			local desiredYaw = rig.BaseYaw + math.sin(wt * 0.55) * 0.85
			if snapped then
				rig.CurrentPos = desired
				rig.CurrentYaw = desiredYaw
			else
				rig.CurrentPos = rig.CurrentPos
					+ (desired - rig.CurrentPos) * AnimationController.ExpAlpha(4.5, dt)
				rig.CurrentYaw = AnimationController.LerpAngle(
					rig.CurrentYaw,
					desiredYaw,
					AnimationController.ExpAlpha(3.5, dt)
				)
				rig.BankRoll += (math.sin(wt) * 0.06 * motionScale - rig.BankRoll) * AnimationController.ExpAlpha(
					4.0,
					dt
				)
			end
			transitionState(rig, "idle")
			moveSpeedRatio = 0.20
		else
			-- Grounded walker: natural idle ↔ walking state machine!
			rig.WanderTimer -= dt
			if rig.WanderTimer <= 0 then
				local s1, u1 = nextHash01(rig.WanderRng)
				local s2, u2 = nextHash01(s1)
				local s3, u3 = nextHash01(s2)
				rig.WanderRng = s3
				if rig.WanderMode == "idle" then
					rig.WanderMode = "walking"
					rig.WanderTimer = 2.0 + u1 * 2.2
					local ang = u2 * TWO_PI
					local dist = (0.35 + 0.65 * math.sqrt(u3)) * rad
					rig.WanderGoalX = math.cos(ang) * dist
					rig.WanderGoalZ = math.sin(ang) * dist
				else
					rig.WanderMode = "idle"
					rig.WanderTimer = 2.1 + u1 * 2.8
				end
			end

			if rig.WanderMode == "walking" then
				local goalX = ax + rig.WanderGoalX
				local goalZ = az + rig.WanderGoalZ
				local dx = goalX - rig.CurrentPos.X
				local dz = goalZ - rig.CurrentPos.Z
				local distToGoal = math.sqrt(dx * dx + dz * dz)
				if distToGoal < 0.22 then
					rig.WanderMode = "idle"
					rig.WanderTimer = 1.8 + ((rig.WanderRng % 100) / 100) * 2.2
					transitionState(rig, "idle")
					moveSpeedRatio = 0
				else
					-- Natural ease-in/out walk speed (never hides stutter by creeping!)
					local cruiseSpeed = if rig.Style == "sprint"
						then 4.2
						elseif rig.Style == "stalk" then 2.3
						else 3.1
					local arrivalScale = math.clamp(distToGoal / 1.1, 0.25, 1.0)
					local stepDist = math.min(distToGoal, cruiseSpeed * arrivalScale * dt)
					local nx = rig.CurrentPos.X + (dx / distToGoal) * stepDist
					local nz = rig.CurrentPos.Z + (dz / distToGoal) * stepDist
					-- Hard safety clamp inside WanderRadius around authoritative AnchorPos
					local ox = nx - ax
					local oz = nz - az
					local oDist = math.sqrt(ox * ox + oz * oz)
					if oDist > rad then
						local inv = rad / oDist
						nx = ax + ox * inv
						nz = az + oz * inv
					end
					rig.CurrentPos = Vector3.new(nx, ay, nz)

					local desiredYaw = math.atan2(-dx, -dz)
					local prevYaw = rig.CurrentYaw
					rig.CurrentYaw = AnimationController.LerpAngle(
						prevYaw,
						desiredYaw,
						AnimationController.ExpAlpha(7.5, dt)
					)
					local yawRate = (((rig.CurrentYaw - prevYaw + math.pi) % TWO_PI) - math.pi)
						/ math.max(dt, 0.001)
					rig.BankRoll += (math.clamp(-yawRate * 0.09, -0.18, 0.18) * motionScale - rig.BankRoll) * AnimationController.ExpAlpha(
						8.0,
						dt
					)
					transitionState(rig, "walking")
					moveSpeedRatio = arrivalScale * (cruiseSpeed / 3.1)
				end
			else
				rig.BankRoll += (0 - rig.BankRoll) * AnimationController.ExpAlpha(6.0, dt)
				transitionState(rig, "idle")
				moveSpeedRatio = 0
			end
		end
	elseif kind == "boss" then
		-- Imposing Void Titan Boss breathing hover with phase intensity scaling
		local phaseAttr = model:GetAttribute("BossPhase")
		local bPhase = if type(phaseAttr) == "number" then math.clamp(phaseAttr, 1, 3) else 1
		local speedMult = 1 + (bPhase - 1) * 0.35
		rig.CurrentPos = rig.AnchorPos
		local desiredYaw = rig.BaseYaw + math.sin(now * 0.42 * speedMult) * 0.65
		if localCharPos and graphicsProfile ~= "LOW" then
			local dx = localCharPos.X - rig.AnchorPos.X
			local dz = localCharPos.Z - rig.AnchorPos.Z
			if dx * dx + dz * dz <= 72 * 72 then
				desiredYaw = math.atan2(-dx, -dz)
			end
		end
		rig.CurrentYaw = AnimationController.LerpAngle(
			rig.CurrentYaw,
			desiredYaw,
			AnimationController.ExpAlpha(2.4 * speedMult, dt)
		)
		rig.BankRoll = math.sin(now * 0.9 * speedMult) * 0.05 * motionScale
		moveSpeedRatio = 0.45 * speedMult
	else
		-- Deployed Base Pedestal Creature: anchored neatly on pedestal, lively organic idle!
		rig.CurrentPos = rig.AnchorPos
		local desiredYaw = rig.BaseYaw + math.sin(now * 0.55 + rig.Phase) * 0.34
		if localCharPos and graphicsProfile ~= "LOW" then
			local dx = localCharPos.X - rig.AnchorPos.X
			local dz = localCharPos.Z - rig.AnchorPos.Z
			local dSq = dx * dx + dz * dz
			if dSq > 1.0 and dSq <= 22 * 22 then
				-- Gently turn head/body slightly toward admiring owner/visitor!
				local lookYaw = math.atan2(-dx, -dz)
				local rel = ((lookYaw - rig.BaseYaw + math.pi) % TWO_PI) - math.pi
				desiredYaw = rig.BaseYaw + math.clamp(rel, -0.78, 0.78)
			end
		end
		rig.CurrentYaw =
			AnimationController.LerpAngle(rig.CurrentYaw, desiredYaw, AnimationController.ExpAlpha(4.2, dt))
		rig.BankRoll += (0 - rig.BankRoll) * AnimationController.ExpAlpha(5.0, dt)
		local explicitState = model:GetAttribute("AnimState")
		if type(explicitState) == "string" and STATE_SET[explicitState] then
			if explicitState == "idle" and rig.LocomotionKind == "fly" then
				transitionState(rig, "flying")
			else
				transitionState(rig, explicitState)
			end
		else
			transitionState(rig, if rig.LocomotionKind == "fly" then "flying" else "idle")
		end
		moveSpeedRatio = if rig.LocomotionKind == "fly" then 0.55 else 0.05
	end

	-- Smooth head look-around in idle vs forward attention while moving
	local targetHeadYaw = 0
	local targetHeadPitch = 0
	if rig.HasHead then
		if moveSpeedRatio < 0.25 then
			targetHeadYaw = math.sin(now * 0.95 + rig.Phase * 1.7) * 0.28 * motionScale
			targetHeadPitch = math.sin(now * 1.35 + rig.Phase) * 0.09 * motionScale
		else
			targetHeadYaw = math.sin(now * 2.1 + rig.Phase) * 0.08 * motionScale
			targetHeadPitch = -0.05 * motionScale
		end
	end
	local headA = AnimationController.ExpAlpha(6.0, dt)
	rig.HeadYaw += (targetHeadYaw - rig.HeadYaw) * headA
	rig.HeadPitch += (targetHeadPitch - rig.HeadPitch) * headA

	-- Advance smoothstep state blend & monotonic animation clock (zero phase jump!)
	if rig.StateBlend < 1 then
		rig.StateBlend = math.min(1, rig.StateBlend + dt / Constants.CREATURE_STATE_BLEND_SECONDS)
	end
	local clockRate = 0.85 + moveSpeedRatio * 0.75
	rig.AnimClock += dt * clockRate

	local blend = smoothstep01(rig.StateBlend)
	local cY, cRx, cRy, cRz =
		AnimationController.ComputeStateOffset(rig.CurrentState, rig.AnimClock, rig.Phase)
	local bobY, pitchOff, yawOff, rollOff = cY, cRx, cRy, cRz
	if blend < 0.999 and rig.PrevState ~= rig.CurrentState then
		local pY, pRx, pRy, pRz =
			AnimationController.ComputeStateOffset(rig.PrevState, rig.AnimClock, rig.Phase)
		bobY = pY + (cY - pY) * blend
		pitchOff = pRx + (cRx - pRx) * blend
		yawOff = pRy + (cRy - pRy) * blend
		rollOff = pRz + (cRz - pRz) * blend
	end

	-- Prevent subtle spinning from idle yawOff (keep expressive twist gentle!)
	if rig.CurrentState == "idle" or rig.CurrentState == "walking" or rig.CurrentState == "following" then
		yawOff *= 0.45
	end

	-- Gentle forward lean while moving faster
	local targetPitch = pitchOff * motionScale
	if rig.CurrentState == "walking" or rig.CurrentState == "following" then
		targetPitch += 0.06 * math.min(moveSpeedRatio, 1.2) * motionScale
	elseif rig.CurrentState == "running" then
		targetPitch += 0.12 * motionScale
	end
	rig.PitchTilt += (targetPitch - rig.PitchTilt) * AnimationController.ExpAlpha(10.0, dt)

	local finalY = rig.CurrentPos.Y + bobY * motionScale
	local finalYaw = rig.CurrentYaw + yawOff * motionScale
	local finalRoll = rig.BankRoll + rollOff * motionScale
	local rootWorldCF = CFrame.new(rig.CurrentPos.X, finalY, rig.CurrentPos.Z)
		* CFrame.Angles(0, finalYaw, 0)
		* CFrame.Angles(rig.PitchTilt, 0, finalRoll)

	-- Decide articulated limb detail level by LOD & Graphics Profile
	local animateLimbs = false
	local animateSecondary = false
	if rig.LOD == 0 then
		if graphicsProfile == "LOW" then
			animateLimbs = true -- smooth primary wings/legs/tail close to player!
			animateSecondary = false
		elseif graphicsProfile == "HIGH" then
			animateLimbs = true
			animateSecondary = true
		else
			animateLimbs = true
			animateSecondary = true
		end
	elseif rig.LOD == 1 and graphicsProfile == "HIGH" then
		animateLimbs = true
		animateSecondary = false
	end

	local ac = rig.AnimClock
	local ph = rig.Phase
	local flapFreq = if rig.CurrentState == "running"
		then 7.5
		elseif rig.CurrentState == "flying" or rig.CurrentState == "following" then 4.6
		else 2.2
	local flapAmp = if rig.CurrentState == "flying" or rig.CurrentState == "following"
		then 0.46
		elseif rig.CurrentState == "running" then 0.54
		else 0.14
	local flapAngle = math.sin(ac * flapFreq + ph) * flapAmp * motionScale

	local strideAmp = if rig.CurrentState == "running"
		then 0.62
		elseif rig.CurrentState == "walking" or rig.CurrentState == "following" then math.clamp(
			0.46 * moveSpeedRatio,
			0.12,
			0.52
		)
		else 0.02
	local strideAngle = math.sin(ac * 6.2 + ph) * strideAmp * motionScale

	local tailWagYaw = math.sin(ac * (2.6 + moveSpeedRatio * 3.0) + ph)
		* (0.24 + moveSpeedRatio * 0.14)
		* motionScale
	local tailWagPitch = math.cos(ac * 2.4 + ph) * 0.08 * motionScale

	local headRotCF = if animateSecondary and rig.HasHead
		then CFrame.Angles(rig.HeadPitch, rig.HeadYaw, 0)
		else IDENTITY_CF
	local orbitRotCF = if animateSecondary
		then CFrame.Angles(0, (now * 0.95 + ph) * (if reducedMotionMode then 0.2 else 1.0), 0)
		else IDENTITY_CF

	-- Push all part transforms into flat module batch for ONE single workspace:BulkMoveTo!
	local nParts = #rig.Parts
	local bIdx = #batchParts
	for i = 1, nParts do
		local limb = rig.Parts[i]
		local role = limb.Role
		local worldCF: CFrame
		if role == "root" then
			worldCF = rootWorldCF
		elseif not animateLimbs then
			worldCF = rootWorldCF * limb.LocalCF
		elseif role == "wing" then
			worldCF = rootWorldCF
				* limb.HingeCF
				* CFrame.Angles(0, 0, limb.Side * flapAngle)
				* limb.FromHingeCF
		elseif role == "leg" then
			worldCF = rootWorldCF
				* limb.HingeCF
				* CFrame.Angles(limb.DiagSign * strideAngle, 0, 0)
				* limb.FromHingeCF
		elseif role == "tail" then
			worldCF = rootWorldCF
				* limb.HingeCF
				* CFrame.Angles(tailWagPitch, tailWagYaw, 0)
				* limb.FromHingeCF
		elseif role == "segment" then
			local wave = math.sin(ac * 4.2 - limb.Index * 0.85 + ph)
				* (0.14 + 0.18 * moveSpeedRatio)
				* rig.Scale
				* motionScale
			local wYaw = math.cos(ac * 4.2 - limb.Index * 0.85 + ph) * 0.14 * motionScale
			worldCF = rootWorldCF
				* limb.HingeCF
				* CFrame.new(wave, 0, 0)
				* CFrame.Angles(0, wYaw, 0)
				* limb.FromHingeCF
		elseif role == "tendril" then
			local sway = math.sin(ac * 3.2 + limb.Index * 0.9 + ph) * 0.22 * motionScale
			worldCF = rootWorldCF * limb.HingeCF * CFrame.Angles(sway, 0, sway * 0.7) * limb.FromHingeCF
		elseif role == "arm" and animateSecondary then
			worldCF = rootWorldCF
				* limb.HingeCF
				* CFrame.Angles(-limb.Side * strideAngle * 0.75, 0, 0)
				* limb.FromHingeCF
		elseif role == "head" and animateSecondary and rig.HasHead then
			worldCF = rootWorldCF * limb.HingeCF * headRotCF * limb.FromHingeCF
		elseif role == "orbit" and animateSecondary then
			worldCF = rootWorldCF * orbitRotCF * limb.LocalCF
		else
			worldCF = rootWorldCF * limb.LocalCF
		end
		bIdx += 1
		batchParts[bIdx] = limb.Part
		batchCFrames[bIdx] = worldCF
	end
end

local function insertNearestLight(rig: CreatureRig, dSq: number, budget: number)
	if budget <= 0 or not rig.PointLight then
		return
	end
	local count = #lightRigs
	if count < budget then
		count += 1
		lightRigs[count] = rig
		lightDistSq[count] = dSq
		-- Bubble inward so index `count` stays worst/farthest
		local k = count
		while k > 1 and lightDistSq[k] < lightDistSq[k - 1] do
			lightRigs[k], lightRigs[k - 1] = lightRigs[k - 1], lightRigs[k]
			lightDistSq[k], lightDistSq[k - 1] = lightDistSq[k - 1], lightDistSq[k]
			k -= 1
		end
	elseif dSq < lightDistSq[count] then
		lightRigs[count] = rig
		lightDistSq[count] = dSq
		local k = count
		while k > 1 and lightDistSq[k] < lightDistSq[k - 1] do
			lightRigs[k], lightRigs[k - 1] = lightRigs[k - 1], lightRigs[k]
			lightDistSq[k], lightDistSq[k - 1] = lightDistSq[k - 1], lightDistSq[k]
			k -= 1
		end
	end
end

local function stepAmbientDecorations(t: number, camPos: Vector3, maxDist: number)
	-- v3.0.0-rc5: Smooth, non-neon architectural world animations (windmill sails, sun-dial, aurora prism, astrolabe)
	local envMaxDist = if lowGraphicsMode then 110 else 210
	if not lowGraphicsMode or (frameCounter % 2 == 0) then
		for _, inst in ipairs(CollectionService:GetTagged("SS27_AnimatedEnvProp")) do
			if inst:IsA("BasePart") and (inst.Position - camPos).Magnitude <= envMaxDist then
				local kind = inst:GetAttribute("AnimKind")
				local spAttr = inst:GetAttribute("AnimSpeed")
				local sp = if type(spAttr) == "number" then spAttr else 0.7
				local phAttr = inst:GetAttribute("PhaseOffset")
				local ph = if type(phAttr) == "number" then phAttr else 0
				if kind == "SpinZ" then
					inst.CFrame = CFrame.new(inst.Position) * CFrame.Angles(0, 0, t * sp + ph)
				elseif kind == "FloatSpin" then
					local by = inst:GetAttribute("BaseY")
					local yPos = if type(by) == "number"
						then by + math.sin(t * 1.4 + ph) * 0.55
						else inst.Position.Y
					inst.CFrame = CFrame.new(inst.Position.X, yPos, inst.Position.Z)
						* CFrame.Angles(math.rad(18), t * sp + ph, math.rad(18))
				else
					inst.CFrame = CFrame.new(inst.Position) * CFrame.Angles(0, t * sp + ph, 0)
				end
			end
		end
	end

	-- Pulsing/ambient decorative world VFX stay paused by default in RC4 visual stability mode!
	if not Constants.DEFAULT_PULSING_NEON_ENABLED then
		return
	end
	for _, inst in ipairs(CollectionService:GetTagged(Constants.TAG_FLOATING_CRYSTAL)) do
		if inst:IsA("BasePart") and (inst.Position - camPos).Magnitude <= maxDist then
			local baseY = inst:GetAttribute("BaseY")
			if type(baseY) == "number" then
				local ph = inst:GetAttribute("PhaseOffset") or 0
				local y = baseY + math.sin(t * 1.8 + (ph :: number)) * 1.15
				inst.CFrame = CFrame.new(inst.Position.X, y, inst.Position.Z)
					* CFrame.Angles(math.rad(16), t * 0.65 + (ph :: number), math.rad(16))
			end
		end
	end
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
	for _, inst in ipairs(CollectionService:GetTagged(Constants.TAG_WORLD_PORTAL)) do
		if inst:IsA("BasePart") and (inst.Position - camPos).Magnitude <= maxDist then
			local baseTrans = 0.25 + math.sin(t * 2.4) * 0.12
			inst.Transparency = math.clamp(baseTrans, 0.10, 0.45)
		end
	end
	for _, inst in ipairs(CollectionService:GetTagged(Constants.TAG_CELESTIAL_RING)) do
		if inst:IsA("BasePart") and (inst.Position - camPos).Magnitude <= maxDist then
			inst.CFrame = inst.CFrame * CFrame.Angles(0, 0.03, 0.015)
		end
	end
end

local function classifyBottleneck(
	frameMs: number,
	peakMs: number,
	creatureMs: number,
	netHz: number,
	dynNet: boolean,
	maxStale: number
): string
	if creatureMs > 4.0 then
		return "MOVEMENT_LOGIC (Creature CPU > 4 ms)"
	end
	if dynNet and (maxStale > 0.65 or (netHz > 0 and netHz < 1.5)) then
		return "NETWORK_DELAY (Stale server snapshots)"
	end
	if frameMs > 22.0 and creatureMs <= 2.5 then
		return "RENDERING_GPU_OR_OTHER (Creature CPU low)"
	end
	if peakMs > 45.0 and frameMs <= 22.0 then
		return "FRAME_SPIKE (GC / Asset stream / Studio)"
	end
	if frameMs <= 18.5 then
		return "OK (Smooth >= 54 FPS)"
	end
	return "BALANCED (32-54 FPS)"
end

--- Executes one deterministic frame of creature interpolation, LOD, culling & BulkMoveTo.
--- Called automatically on RenderStepped (client) or Heartbeat (headless mock tests).
function AnimationController.StepFrame(dt: number, nowOverride: number?): PerfDiagnostics
	local tStart = os.clock()
	local now = if type(nowOverride) == "number" then nowOverride else tStart
	local safeDt = if type(dt) == "number" and dt > 0 then math.min(dt, 0.25) else (1 / 60)

	frameCounter += 1
	AnimationController.SampleFrameDelta(safeDt)

	if peakResetAt == 0 or (now - peakResetAt) >= 1.0 then
		peakDtWindow = safeDt
		peakResetAt = now
	elseif safeDt > peakDtWindow then
		peakDtWindow = safeDt
	end

	-- Sync CollectionService periodically when tag signals aren't available (e.g. headless MockRoblox)
	-- or as a 2-second safety sweep against late-replicated PrimaryPart assignments.
	if (not supportsTagSignals) or (now - lastSyncAt) >= 2.0 then
		lastSyncAt = now
		syncTaggedCreatures()
	end

	local cam = workspace.CurrentCamera
	if not cam then
		return AnimationController.GetDiagnostics()
	end
	local camCF = cam.CFrame
	local camPos = camCF.Position

	-- Compute cone frustum half-angle cosine with generous +16° horizontal/vertical margin
	-- so large multi-part creatures never pop near screen edges!
	local fovDeg = 70
	local okFov, rawFov = pcall(function()
		return (cam :: any).FieldOfView
	end)
	if okFov and type(rawFov) == "number" and rawFov >= 20 and rawFov <= 120 then
		fovDeg = rawFov
	end
	-- Account for 16:9 widescreen aspect + margin (diagonal half-angle + 16°)
	local halfConeRad = math.min(math.rad(fovDeg * 0.85 + 16), math.rad(86))
	local halfFovCos = math.cos(halfConeRad)
	local nearBubble = Constants.CREATURE_FRUSTUM_ALWAYS_VISIBLE_RADIUS

	local localCharPos: Vector3? = nil
	local lp = Players.LocalPlayer
	if lp and lp.Character and lp.Character.PrimaryPart then
		localCharPos = lp.Character.PrimaryPart.Position
	end

	local baseCullDist = getRuntimeCullDistance()
	local lightBudget = getPointLightBudget()
	local particleScale = getParticleRateScale()

	table.clear(batchParts)
	table.clear(batchCFrames)
	table.clear(lightRigs)
	table.clear(lightDistSq)

	local rendered = 0
	local stepped = 0
	local frustumCulled = 0
	local distCulled = 0
	local lodNear = 0
	local lodMid = 0
	local lodFar = 0
	local lodCulled = 0
	hasDynamicNetCreature = false
	maxNetStalenessSec = 0

	-- Pass 1: Distance + frustum classification & nearest PointLight shortlist
	local nRigs = #activeRigs
	for i = 1, nRigs do
		local rig = activeRigs[i]
		local m = rig.Model
		local root = rig.Root
		if not m or m.Parent == nil or not root or root.Parent == nil then
			rig.LOD = 3
			lodCulled += 1
			continue
		end

		local maxDist = if rig.Kind == "boss" or rig.Kind == "titan"
			then math.max(baseCullDist, 380)
			elseif rig.Kind == "carried" then math.max(baseCullDist, 140)
			else baseCullDist

		local refPos = rig.CurrentPos
		-- Use live target position for dynamic moving creatures so cross-map Home TP
		-- or turning away during GiantTitanParade never leaves them stuck frustum-culled!
		if rig.Kind == "carried" and rig.FollowUserId ~= 0 then
			local okP, plr = pcall(function()
				return Players:GetPlayerByUserId(rig.FollowUserId)
			end)
			if okP and plr and plr.Character and plr.Character.PrimaryPart then
				refPos = plr.Character.PrimaryPart.Position
			else
				local tp = m:GetAttribute("TargetPos")
				if typeof(tp) == "Vector3" then
					refPos = tp :: Vector3
				end
			end
		elseif rig.Kind == "titan" then
			local angAttr = m:GetAttribute("TitanAngle")
			local ang = if type(angAttr) == "number" then angAttr else rig.LastNetAngle
			refPos =
				Vector3.new(math.cos(ang) * rig.TitanRadius, rig.TitanHeight, math.sin(ang) * rig.TitanRadius)
		end

		local dx = refPos.X - camPos.X
		local dy = refPos.Y - camPos.Y
		local dz = refPos.Z - camPos.Z
		local dSq = dx * dx + dy * dy + dz * dz

		if dSq > maxDist * maxDist then
			rig.LOD = 3
			rig.WasCulled = true
			distCulled += 1
			lodCulled += 1
			applyCosmeticLod(rig, 3, maxDist + 1, false, particleScale)
			continue
		end

		-- Frustum culling for cosmetic work (always keep carried creatures close to screen & boss/titan with larger radius)
		local safetyR = if rig.Kind == "boss" or rig.Kind == "titan" then nearBubble * 2.2 else nearBubble
		if not AnimationController.IsInFrustum(refPos, camCF, halfFovCos, safetyR) then
			rig.LOD = 3
			rig.WasCulled = true
			frustumCulled += 1
			lodCulled += 1
			applyCosmeticLod(rig, 3, math.sqrt(dSq), false, particleScale)
			continue
		end

		local dist = math.sqrt(dSq)
		rendered += 1
		local ratio = dist / maxDist
		local lod: number
		if rig.Kind == "carried" or ratio <= 0.42 then
			lod = 0
			lodNear += 1
		elseif ratio <= 0.75 then
			lod = 1
			lodMid += 1
		else
			lod = 2
			lodFar += 1
		end
		rig.LOD = lod

		if lod == 0 or (lod == 1 and graphicsProfile == "HIGH") then
			insertNearestLight(rig, dSq, lightBudget)
		end
	end

	-- Mark shortlisted PointLight rigs in O(budget <= 20)
	local allowedLightSet: { [CreatureRig]: boolean } = {}
	for i = 1, #lightRigs do
		allowedLightSet[lightRigs[i]] = true
	end
	lastActiveLights = #lightRigs

	-- Pass 2: Staggered smooth interpolation, articulated limb rigging & cosmetic LOD
	for i = 1, nRigs do
		local rig = activeRigs[i]
		local lod = rig.LOD
		if lod >= 3 then
			continue
		end

		local m = rig.Model
		local root = rig.Root
		if not m or not root then
			continue
		end

		local refPos = rig.CurrentPos
		local dx = refPos.X - camPos.X
		local dy = refPos.Y - camPos.Y
		local dz = refPos.Z - camPos.Z
		local dist = math.sqrt(dx * dx + dy * dy + dz * dz)

		-- Apply cached cosmetic LOD (dirty-checked — zero redundant engine writes!)
		applyCosmeticLod(rig, lod, dist, allowedLightSet[rig] == true, particleScale)

		-- Staggered 3-band stepping:
		--   LOD 0 (near + carried): EVERY SINGLE FRAME! (Eliminates nearby stutter on ALL profiles!)
		--   LOD 1 (mid): every 2nd frame, staggered across rigs by StaggerSlot (zero spike frames!)
		--   LOD 2 (far): every 4th frame, staggered across rigs, root-only
		rig.PendingDt += safeDt
		local shouldStep = rig.WasCulled
			or lod == 0
			or (lod == 1 and ((frameCounter + rig.StaggerSlot) % 2 == 0))
			or (lod == 2 and ((frameCounter + rig.StaggerSlot) % 4 == 0))

		if shouldStep then
			local stepDt = math.min(rig.PendingDt, 0.15)
			local snapped = rig.WasCulled
			rig.PendingDt = 0
			rig.WasCulled = false
			updateRigMotion(rig, stepDt, now, localCharPos, snapped)
			stepped += 1
		end
	end

	-- Pass 3: Dispatch ONE batched workspace:BulkMoveTo for ALL stepped creature parts!
	local totalParts = #batchParts
	if totalParts > 0 then
		if hasNativeBulkMove then
			local okBulk = pcall(function()
				workspace:BulkMoveTo(batchParts, batchCFrames, Enum.BulkMoveMode.FireCFrameChanged)
			end)
			if not okBulk then
				hasNativeBulkMove = false
				for i = 1, totalParts do
					batchParts[i].CFrame = batchCFrames[i]
				end
			end
		else
			for i = 1, totalParts do
				batchParts[i].CFrame = batchCFrames[i]
			end
		end
	end

	-- Optional ambient decorations (stays OFF under RC4 visual stability mode!)
	stepAmbientDecorations(now, camPos, baseCullDist)

	-- Update real rolling telemetry windows
	local elapsedMs = (os.clock() - tStart) * 1000
	_lastCreatureUpdateMs = elapsedMs
	avgCreatureUpdateMs = if avgCreatureUpdateMs == 0
		then elapsedMs
		else (avgCreatureUpdateMs * 0.85 + elapsedMs * 0.15)
	lastRenderedCount = rendered
	lastSteppedCount = stepped
	lastFrustumCulled = frustumCulled
	lastDistCulled = distCulled
	lastBulkPartCount = totalParts
	lastLodNear = lodNear
	lastLodMid = lodMid
	lastLodFar = lodFar
	lastLodCulled = lodCulled

	if stepped > 0 then
		animStepsInWindow += 1
	end
	if animWindowStart == 0 then
		animWindowStart = now
	elseif (now - animWindowStart) >= 1.0 then
		rollingAnimHz = animStepsInWindow / math.max(now - animWindowStart, 0.001)
		animStepsInWindow = 0
		animWindowStart = now
	end

	if netWindowStart == 0 then
		netWindowStart = now
	elseif (now - netWindowStart) >= 1.0 then
		rollingNetHz = netUpdatesInWindow / math.max(now - netWindowStart, 0.001)
		netUpdatesInWindow = 0
		netWindowStart = now
	end

	return AnimationController.GetDiagnostics()
end

function AnimationController.GetDiagnostics(): PerfDiagnostics
	local frameMs = avgDt * 1000
	local peakMs = peakDtWindow * 1000
	local fps = 1 / math.max(avgDt, 0.0005)
	local liveAnimHz = if rollingAnimHz > 0 then rollingAnimHz else (if lastSteppedCount > 0 then fps else 0)
	return {
		ClientFps = math.floor(fps * 10 + 0.5) / 10,
		FrameTimeMs = math.floor(frameMs * 100 + 0.5) / 100,
		FrameTimePeakMs = math.floor(peakMs * 100 + 0.5) / 100,
		CreatureUpdateMs = math.floor(avgCreatureUpdateMs * 1000 + 0.5) / 1000,
		ActiveCreatureCount = #activeRigs,
		RenderedCreatureCount = lastRenderedCount,
		SteppedCreatureCount = lastSteppedCount,
		FrustumCulledCount = lastFrustumCulled,
		DistanceCulledCount = lastDistCulled,
		BulkMovedPartCount = lastBulkPartCount,
		ActivePointLights = lastActiveLights,
		LightBudget = getPointLightBudget(),
		AnimUpdateHz = math.floor(liveAnimHz * 10 + 0.5) / 10,
		NetworkUpdateHz = math.floor(rollingNetHz * 10 + 0.5) / 10,
		GraphicsProfile = graphicsProfile,
		AdaptiveTier = AnimationController.GetPerformanceTier(),
		CullDistance = getRuntimeCullDistance(),
		UseBulkMoveTo = hasNativeBulkMove,
		BottleneckHint = classifyBottleneck(
			frameMs,
			peakMs,
			avgCreatureUpdateMs,
			rollingNetHz,
			hasDynamicNetCreature,
			maxNetStalenessSec
		),
		LodCounts = {
			Near = lastLodNear,
			Mid = lastLodMid,
			Far = lastLodFar,
			Culled = lastLodCulled,
		},
		PoolMetrics = rigPool:GetMetrics(),
	}
end

function AnimationController.Start()
	if started then
		return
	end
	started = true
	hasNativeBulkMove = type((workspace :: any).BulkMoveTo) == "function"
	subscribeTagSignals()
	syncTaggedCreatures()

	-- Use RenderStepped on real Roblox clients (camera-locked, zero 1-frame lag!).
	-- Headless MockRoblox unit tests fire RunService.Heartbeat while IsClient() == false.
	local useRenderStepped = false
	local okCli, isCli = pcall(function()
		return RunService:IsClient()
	end)
	if okCli and isCli == true and (RunService :: any).RenderStepped ~= nil then
		useRenderStepped = true
	end

	if useRenderStepped then
		stepConn = RunService.RenderStepped:Connect(function(dt: number)
			AnimationController.StepFrame(dt)
		end)
	else
		stepConn = RunService.Heartbeat:Connect(function(dt: number?)
			AnimationController.StepFrame(if type(dt) == "number" then dt else (1 / 60))
		end)
	end
end

function AnimationController.ResetForTesting()
	if stepConn then
		pcall(function()
			(stepConn :: RBXScriptConnection):Disconnect()
		end)
		stepConn = nil
	end
	for _, c in ipairs(tagConns) do
		pcall(function()
			c:Disconnect()
		end)
	end
	table.clear(tagConns)
	for i = #activeRigs, 1, -1 do
		local rig = activeRigs[i]
		activeRigs[i] = nil :: any
		rigPool:Release(rig)
	end
	table.clear(rigsByModel)
	table.clear(batchParts)
	table.clear(batchCFrames)
	table.clear(lightRigs)
	table.clear(lightDistSq)
	started = false
	supportsTagSignals = false
	frameCounter = 0
	nextStaggerSlot = 0
	lastSyncAt = 0
	lowGraphicsMode = false
	reducedMotionMode = false
	graphicsProfile = "MEDIUM"
	manualProfileSet = false
	perfTier = "HIGH"
	avgDt = 1 / 60
	peakDtWindow = 1 / 60
	peakResetAt = 0
	_lastCreatureUpdateMs = 0
	avgCreatureUpdateMs = 0
	lastRenderedCount = 0
	lastSteppedCount = 0
	lastFrustumCulled = 0
	lastDistCulled = 0
	lastBulkPartCount = 0
	lastActiveLights = 0
	lastLodNear = 0
	lastLodMid = 0
	lastLodFar = 0
	lastLodCulled = 0
	animStepsInWindow = 0
	animWindowStart = 0
	rollingAnimHz = 0
	netUpdatesInWindow = 0
	netWindowStart = 0
	rollingNetHz = 0
	hasDynamicNetCreature = false
	maxNetStalenessSec = 0
	hasNativeBulkMove = type((workspace :: any).BulkMoveTo) == "function"
end

return AnimationController
