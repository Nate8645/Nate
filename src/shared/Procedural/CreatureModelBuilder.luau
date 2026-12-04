--!strict
--[[
	CreatureModelBuilder.luau
	STEAL & SURVIVE 2027 — Procedural stylized 3D creature generator.
	Builds distinct multi-part futuristic bioluminescent creature silhouettes
	(fox, beetle, geode, koi, owl, crab, dragon, jelly, tortoise, moth, lion,
	serpent, phoenix, singularity) with glowing eyes, rarity halo, BillboardGui,
	and mobile-friendly particle effects.
]]

local CollectionService = game:GetService("CollectionService")
local Constants = require(script.Parent.Parent.Constants)
local Rarities = require(script.Parent.Parent.Config.Rarities)
local Creatures = require(script.Parent.Parent.Config.Creatures)
local Types = require(script.Parent.Parent.Types)

local CreatureModelBuilder = {}

local function toColor3(rgb: { number }): Color3
	return Color3.fromRGB(rgb[1] or 255, rgb[2] or 255, rgb[3] or 255)
end

local function makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?,
	shape: Enum.PartType?,
	transparency: number?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Shape = shape or Enum.PartType.Block
	part.Transparency = transparency or 0
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CastShadow = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function addEyes(
	model: Model,
	headCF: CFrame,
	eyeOffsetZ: number,
	spacing: number,
	size: number,
	color: Color3
)
	makePart(
		model,
		"LeftEye",
		Vector3.new(size, size * 1.15, size * 0.5),
		headCF * CFrame.new(-spacing, size * 0.1, eyeOffsetZ),
		color,
		Enum.Material.Neon,
		Enum.PartType.Ball
	)
	makePart(
		model,
		"RightEye",
		Vector3.new(size, size * 1.15, size * 0.5),
		headCF * CFrame.new(spacing, size * 0.1, eyeOffsetZ),
		color,
		Enum.Material.Neon,
		Enum.PartType.Ball
	)
	local function addCatchlight(xOffset: number)
		makePart(
			model,
			"EyeGlint",
			Vector3.new(size * 0.34, size * 0.34, size * 0.16),
			headCF * CFrame.new(xOffset + size * 0.14, size * 0.28, eyeOffsetZ - size * 0.24),
			Color3.fromRGB(255, 255, 255),
			Enum.Material.Neon,
			Enum.PartType.Ball
		)
	end
	addCatchlight(-spacing)
	addCatchlight(spacing)
end

export type BuildOptions = {
	Stage: number?,
	Variant: Types.VariantId?,
	SkinId: string?,
	ScaleMultiplier: number?,
	ShowBillboard: boolean?,
	ShowIncomeText: string?,
	IsEcho: boolean?,
}

function CreatureModelBuilder.Build(speciesId: string, originCF: CFrame, opts: BuildOptions?): Model
	local def = Creatures.Get(speciesId)
	if not def then
		error(`[CreatureModelBuilder] Unknown creature species: {speciesId}`)
	end

	local options: BuildOptions = opts or {}
	local stage = math.clamp(math.floor(options.Stage or 1), 1, 3)
	local variant: Types.VariantId = options.Variant or "Normal"
	local rarity = Rarities.Get(def.Rarity)
	local rarityColor = if rarity then toColor3(rarity.Color) else Color3.fromRGB(255, 255, 255)

	local scale = def.Scale * (1 + (stage - 1) * 0.16) * (options.ScaleMultiplier or 1)
	if variant == "Giant" then
		scale *= 1.48
	elseif variant == "Radiant" then
		scale *= 1.22
	elseif variant == "Prismatic" then
		scale *= 1.28
	elseif variant == "Voidtouched" then
		scale *= 1.32
	end

	local primary = toColor3(def.PrimaryColor)
	local secondary = toColor3(def.SecondaryColor)
	local accent = toColor3(def.AccentColor)
	local bodyMat = Enum.Material.SmoothPlastic
	local baseTransparency = 0

	if variant == "Golden" then
		primary = Color3.fromRGB(255, 212, 58)
		secondary = Color3.fromRGB(196, 134, 24)
		accent = Color3.fromRGB(255, 248, 178)
		bodyMat = Enum.Material.Metal
	elseif variant == "Radiant" then
		accent = Color3.fromRGB(255, 136, 255)
		bodyMat = Enum.Material.Glass
	elseif variant == "Prismatic" then
		primary = Color3.fromRGB(122, 255, 242)
		accent = Color3.fromRGB(255, 166, 255)
		bodyMat = Enum.Material.Glass
	elseif variant == "Voidtouched" then
		primary = Color3.fromRGB(20, 12, 36)
		secondary = Color3.fromRGB(118, 34, 198)
		accent = Color3.fromRGB(238, 72, 255)
		bodyMat = Enum.Material.Neon
	end

	if options.SkinId == "crystal_frost" then
		primary = Color3.fromRGB(145, 240, 255)
		bodyMat = Enum.Material.Glass
	elseif options.SkinId == "neon_wire" then
		bodyMat = Enum.Material.ForceField
	elseif options.SkinId == "starlight_gold" then
		accent = Color3.fromRGB(255, 232, 118)
		bodyMat = Enum.Material.Metal
	elseif options.SkinId == "astral_ink" then
		primary = Color3.fromRGB(16, 18, 42)
		accent = Color3.fromRGB(114, 255, 246)
		bodyMat = Enum.Material.Glass
	end

	if options.IsEcho then
		bodyMat = Enum.Material.ForceField
		baseTransparency = 0.25
	end

	local model = Instance.new("Model")
	model.Name = `Creature_{def.Id}`
	model:SetAttribute("SpeciesId", def.Id)
	model:SetAttribute("Rarity", def.Rarity)
	model:SetAttribute("Stage", stage)
	model:SetAttribute("Variant", variant)
	model:SetAttribute("AnimStyle", def.AnimStyle)
	model:SetAttribute("BaseY", originCF.Position.Y)
	model:SetAttribute("PhaseOffset", math.random() * math.pi * 2)

	-- Invisible anchor root for smooth procedural animation & proximity prompts
	local root = makePart(
		model,
		"Root",
		Vector3.new(2.2, 2.2, 2.2) * scale,
		originCF,
		primary,
		Enum.Material.SmoothPlastic,
		Enum.PartType.Block,
		1
	)
	root.CanQuery = true
	model.PrimaryPart = root

	local shape = def.BodyShape

	if shape == "fox" or shape == "lion" or shape == "stag" then
		-- Torso
		makePart(
			model,
			"Torso",
			Vector3.new(1.5, 1.15, 2.15) * scale,
			originCF,
			primary,
			bodyMat,
			nil,
			baseTransparency
		)
		makePart(
			model,
			"ArmorBand",
			Vector3.new(1.62, 0.3, 0.9) * scale,
			originCF * CFrame.new(0, 0.08 * scale, -0.15 * scale),
			accent,
			Enum.Material.Neon,
			nil,
			baseTransparency
		)
		-- Head & snout
		local headCF = originCF * CFrame.new(0, 0.62 * scale, -1.18 * scale)
		makePart(
			model,
			"Head",
			Vector3.new(1.42, 1.2, 1.25) * scale,
			headCF,
			primary,
			bodyMat,
			nil,
			baseTransparency
		)
		makePart(
			model,
			"Snout",
			Vector3.new(0.68, 0.45, 0.52) * scale,
			headCF * CFrame.new(0, -0.22 * scale, -0.72 * scale),
			secondary,
			bodyMat,
			nil,
			baseTransparency
		)
		addEyes(model, headCF, -0.6 * scale, 0.36 * scale, 0.28 * scale, accent)
		-- Ears
		makePart(
			model,
			"EarL",
			Vector3.new(0.32, 0.78, 0.32) * scale,
			headCF * CFrame.new(-0.46 * scale, 0.82 * scale, 0.1 * scale) * CFrame.Angles(0, 0, math.rad(14)),
			accent,
			Enum.Material.Neon
		)
		makePart(
			model,
			"EarR",
			Vector3.new(0.32, 0.78, 0.32) * scale,
			headCF * CFrame.new(0.46 * scale, 0.82 * scale, 0.1 * scale) * CFrame.Angles(0, 0, math.rad(-14)),
			accent,
			Enum.Material.Neon
		)
		-- Tail
		makePart(
			model,
			"Tail",
			Vector3.new(0.65, 0.65, 1.55) * scale,
			originCF * CFrame.new(0, 0.45 * scale, 1.48 * scale) * CFrame.Angles(math.rad(36), 0, 0),
			accent,
			Enum.Material.Neon
		)
		-- 4 Legs
		local legOffsets = { { -0.5, -0.68 }, { 0.5, -0.68 }, { -0.5, 0.68 }, { 0.5, 0.68 } }
		for i, lo in ipairs(legOffsets) do
			makePart(
				model,
				`Leg{i}`,
				Vector3.new(0.38, 0.82, 0.38) * scale,
				originCF * CFrame.new(lo[1] * scale, -0.82 * scale, lo[2] * scale),
				secondary,
				bodyMat,
				nil,
				baseTransparency
			)
		end
		if shape == "lion" then
			-- Radiant holographic shield mane
			makePart(
				model,
				"ManeRing",
				Vector3.new(2.35, 2.35, 0.36) * scale,
				headCF * CFrame.new(0, 0, 0.32 * scale),
				accent,
				Enum.Material.Neon,
				Enum.PartType.Cylinder,
				0.18
			)
		elseif shape == "stag" then
			-- Branching luminous crystal antlers for Glimmerstag
			for _, side in ipairs({ -1, 1 }) do
				makePart(
					model,
					if side < 0 then "AntlerBaseL" else "AntlerBaseR",
					Vector3.new(0.22, 1.35, 0.22) * scale,
					headCF
						* CFrame.new(side * 0.55 * scale, 1.05 * scale, 0.05 * scale)
						* CFrame.Angles(math.rad(-14), 0, math.rad(-side * 28)),
					accent,
					Enum.Material.Neon
				)
				makePart(
					model,
					if side < 0 then "AntlerTipL" else "AntlerTipR",
					Vector3.new(0.18, 0.95, 0.18) * scale,
					headCF
						* CFrame.new(side * 1.02 * scale, 1.48 * scale, -0.1 * scale)
						* CFrame.Angles(math.rad(16), 0, math.rad(-side * 12)),
					accent,
					Enum.Material.Neon
				)
			end
		end
	elseif shape == "dragon" or shape == "phoenix" or shape == "moth" or shape == "owl" then
		-- Winged creature body
		local bodySize = if shape == "owl" then Vector3.new(1.5, 1.8, 1.4) else Vector3.new(1.3, 1.1, 2.2)
		makePart(
			model,
			"Torso",
			bodySize * scale,
			originCF,
			primary,
			bodyMat,
			Enum.PartType.Ball,
			baseTransparency
		)
		local headCF = if shape == "owl"
			then originCF * CFrame.new(0, 0.9 * scale, -0.15 * scale)
			else originCF * CFrame.new(0, 0.65 * scale, -1.15 * scale)
		makePart(
			model,
			"Head",
			Vector3.new(1.15, 1.05, 1.15) * scale,
			headCF,
			primary,
			bodyMat,
			Enum.PartType.Ball,
			baseTransparency
		)
		makePart(
			model,
			"BeakOrCrest",
			Vector3.new(0.38, 0.32, 0.62) * scale,
			headCF * CFrame.new(0, -0.05 * scale, -0.68 * scale),
			accent,
			Enum.Material.Neon
		)
		addEyes(model, headCF, -0.52 * scale, 0.32 * scale, 0.25 * scale, accent)
		-- Glowing wings (Left & Right, tagged with Name for flap animation!)
		local wingSpan = if shape == "phoenix"
			then 2.8
			elseif shape == "moth" then 2.4
			elseif shape == "dragon" then 2.2
			else 1.5
		makePart(
			model,
			"WingL",
			Vector3.new(wingSpan, 0.18, 1.35) * scale,
			originCF
				* CFrame.new(-(wingSpan * 0.58) * scale, 0.32 * scale, 0.1 * scale)
				* CFrame.Angles(0, math.rad(12), math.rad(18)),
			accent,
			Enum.Material.Neon,
			nil,
			0.12
		)
		makePart(
			model,
			"WingR",
			Vector3.new(wingSpan, 0.18, 1.35) * scale,
			originCF
				* CFrame.new((wingSpan * 0.58) * scale, 0.32 * scale, 0.1 * scale)
				* CFrame.Angles(0, math.rad(-12), math.rad(-18)),
			accent,
			Enum.Material.Neon,
			nil,
			0.12
		)
		-- Secondary feather/fin layer
		makePart(
			model,
			"Core",
			Vector3.new(0.75, 0.75, 0.75) * scale,
			originCF * CFrame.new(0, 0.05 * scale, -0.55 * scale),
			secondary,
			Enum.Material.Neon,
			Enum.PartType.Ball
		)
		makePart(
			model,
			"TailPlume",
			Vector3.new(0.95, 0.24, 1.65) * scale,
			originCF * CFrame.new(0, 0.1 * scale, 1.55 * scale) * CFrame.Angles(math.rad(-12), 0, 0),
			secondary,
			Enum.Material.Neon
		)
	elseif shape == "tortoise" or shape == "beetle" or shape == "crab" then
		-- Armored shell silhouette
		makePart(
			model,
			"Shell",
			Vector3.new(2.2, 1.25, 2.35) * scale,
			originCF * CFrame.new(0, 0.15 * scale, 0),
			primary,
			bodyMat,
			Enum.PartType.Ball,
			baseTransparency
		)
		makePart(
			model,
			"ShellRim",
			Vector3.new(2.35, 0.34, 2.48) * scale,
			originCF * CFrame.new(0, -0.22 * scale, 0),
			secondary,
			Enum.Material.Neon
		)
		-- Crystal spikes on shell
		for i = -1, 1 do
			makePart(
				model,
				`Spike{i + 2}`,
				Vector3.new(0.45, 0.95, 0.45) * scale,
				originCF
					* CFrame.new(i * 0.58 * scale, 0.85 * scale, (math.abs(i) - 0.5) * 0.35 * scale)
					* CFrame.Angles(math.rad(10), 0, math.rad(-i * 18)),
				accent,
				Enum.Material.Neon
			)
		end
		local headCF = originCF * CFrame.new(0, -0.05 * scale, -1.32 * scale)
		makePart(
			model,
			"Head",
			Vector3.new(0.98, 0.78, 0.92) * scale,
			headCF,
			secondary,
			bodyMat,
			Enum.PartType.Ball,
			baseTransparency
		)
		addEyes(model, headCF, -0.42 * scale, 0.26 * scale, 0.22 * scale, accent)
		for i, lo in ipairs({ { -0.85, -0.7 }, { 0.85, -0.7 }, { -0.85, 0.7 }, { 0.85, 0.7 } }) do
			makePart(
				model,
				`Foot{i}`,
				Vector3.new(0.46, 0.62, 0.46) * scale,
				originCF * CFrame.new(lo[1] * scale, -0.62 * scale, lo[2] * scale),
				primary,
				bodyMat,
				nil,
				baseTransparency
			)
		end
	elseif shape == "serpent" or shape == "koi" then
		-- Flowing multi-segment body
		for i = 0, 4 do
			local segScale = (1 - i * 0.13) * scale
			local offsetZ = (i - 1.5) * 0.85 * scale
			local offsetY = math.sin(i * 0.9) * 0.32 * scale
			makePart(
				model,
				`Segment{i}`,
				Vector3.new(1.05, 1.05, 1.05) * segScale,
				originCF * CFrame.new(0, offsetY, offsetZ),
				if i % 2 == 0 then primary else secondary,
				bodyMat,
				Enum.PartType.Ball,
				baseTransparency
			)
		end
		local headCF = originCF * CFrame.new(0, 0.25 * scale, -1.65 * scale)
		makePart(
			model,
			"Head",
			Vector3.new(1.2, 0.95, 1.3) * scale,
			headCF,
			primary,
			bodyMat,
			nil,
			baseTransparency
		)
		addEyes(model, headCF, -0.62 * scale, 0.34 * scale, 0.24 * scale, accent)
		-- Twin glowing orbital rings for serpent
		if shape == "serpent" then
			makePart(
				model,
				"OrbitRing1",
				Vector3.new(0.18, 2.7, 2.7) * scale,
				originCF * CFrame.Angles(math.rad(35), math.rad(20), math.rad(90)),
				accent,
				Enum.Material.Neon,
				Enum.PartType.Cylinder,
				0.35
			)
			makePart(
				model,
				"OrbitRing2",
				Vector3.new(0.18, 2.2, 2.2) * scale,
				originCF * CFrame.Angles(math.rad(-35), math.rad(60), math.rad(90)),
				secondary,
				Enum.Material.Neon,
				Enum.PartType.Cylinder,
				0.35
			)
		else
			makePart(
				model,
				"FinL",
				Vector3.new(1.15, 0.14, 0.72) * scale,
				originCF * CFrame.new(-0.85 * scale, 0, -0.35 * scale),
				accent,
				Enum.Material.Neon,
				nil,
				0.2
			)
			makePart(
				model,
				"FinR",
				Vector3.new(1.15, 0.14, 0.72) * scale,
				originCF * CFrame.new(0.85 * scale, 0, -0.35 * scale),
				accent,
				Enum.Material.Neon,
				nil,
				0.2
			)
		end
	elseif shape == "jelly" then
		-- Iridescent translucent medusa dome + glowing tendrils
		makePart(
			model,
			"Dome",
			Vector3.new(2.1, 1.35, 2.1) * scale,
			originCF * CFrame.new(0, 0.35 * scale, 0),
			primary,
			Enum.Material.Glass,
			Enum.PartType.Ball,
			0.22
		)
		makePart(
			model,
			"InnerCore",
			Vector3.new(1.05, 0.9, 1.05) * scale,
			originCF * CFrame.new(0, 0.3 * scale, 0),
			accent,
			Enum.Material.Neon,
			Enum.PartType.Ball
		)
		addEyes(
			model,
			originCF * CFrame.new(0, 0.25 * scale, -0.55 * scale),
			-0.45 * scale,
			0.32 * scale,
			0.22 * scale,
			Color3.fromRGB(255, 255, 255)
		)
		for i = 1, 5 do
			local angle = (i / 5) * math.pi * 2
			local tx = math.cos(angle) * 0.58 * scale
			local tz = math.sin(angle) * 0.58 * scale
			makePart(
				model,
				`Tendril{i}`,
				Vector3.new(0.22, 1.55, 0.22) * scale,
				originCF * CFrame.new(tx, -0.75 * scale, tz),
				secondary,
				Enum.Material.Neon,
				nil,
				0.15
			)
		end
	else
		-- "geode" or "singularity": floating crystal / cosmic core with orbiting shards & glitch halo
		makePart(
			model,
			"Core",
			Vector3.new(1.55, 1.55, 1.55) * scale,
			originCF,
			primary,
			if shape == "singularity" then Enum.Material.Neon else bodyMat,
			Enum.PartType.Ball,
			baseTransparency
		)
		makePart(
			model,
			"OuterShell",
			Vector3.new(2.1, 2.1, 2.1) * scale,
			originCF * CFrame.Angles(math.rad(45), math.rad(45), 0),
			secondary,
			Enum.Material.ForceField,
			nil,
			0.2
		)
		for i = 1, 4 do
			local angle = (i / 4) * math.pi * 2
			makePart(
				model,
				`Shard{i}`,
				Vector3.new(0.42, 0.95, 0.42) * scale,
				originCF
					* CFrame.new(
						math.cos(angle) * 1.45 * scale,
						math.sin(angle * 2) * 0.25 * scale,
						math.sin(angle) * 1.45 * scale
					)
					* CFrame.Angles(0, -angle, math.rad(25)),
				accent,
				Enum.Material.Neon
			)
		end
		addEyes(model, originCF, -0.78 * scale, 0.32 * scale, 0.26 * scale, accent)
	end

	-- Evolution crown halo for Mk.II / Mk.III or Mythic+ creatures
	if stage >= 2 or (rarity and rarity.Order >= 6) then
		local haloSize = (1.6 + stage * 0.35) * scale
		local halo = makePart(
			model,
			"CrownHalo",
			Vector3.new(0.14, haloSize, haloSize),
			originCF * CFrame.new(0, 1.85 * scale, 0) * CFrame.Angles(0, 0, math.rad(90)),
			if stage == 3 then Color3.fromRGB(255, 240, 128) else rarityColor,
			Enum.Material.Neon,
			Enum.PartType.Cylinder,
			0.2
		)
		if variant == "Prismatic" then
			CollectionService:AddTag(halo, Constants.TAG_PRISMATIC_PART)
		end
	end

	-- Spectacular Mutation auras (Prismatic rainbow shell / Voidtouched glitch cubes!)
	if variant == "Prismatic" then
		local prismRing = makePart(
			model,
			"PrismaticAuraRing",
			Vector3.new(0.16, 2.95 * scale, 2.95 * scale),
			originCF * CFrame.Angles(math.rad(28), 0, math.rad(90)),
			Color3.fromRGB(112, 255, 236),
			Enum.Material.Neon,
			Enum.PartType.Cylinder,
			0.25
		)
		CollectionService:AddTag(prismRing, Constants.TAG_PRISMATIC_PART)
	elseif variant == "Voidtouched" then
		for i = 1, 4 do
			local ang = (i / 4) * math.pi * 2
			makePart(
				model,
				`VoidCube_{i}`,
				Vector3.new(0.42, 0.42, 0.42) * scale,
				originCF
					* CFrame.new(
						math.cos(ang) * 1.9 * scale,
						(i % 2 == 0 and 0.65 or -0.25) * scale,
						math.sin(ang) * 1.9 * scale
					)
					* CFrame.Angles(math.rad(35), ang, math.rad(35)),
				Color3.fromRGB(224, 68, 255),
				Enum.Material.Neon
			)
		end
	end

	-- Soft point light (capped range for mobile GPU performance)
	local light = Instance.new("PointLight")
	light.Name = "AuraLight"
	light.Color = rarityColor
	light.Brightness = if rarity then math.min(rarity.GlowIntensity, 2.8) else 1.0
	light.Range = math.clamp(9 * scale, 8, 20)
	light.Shadows = false
	light.Parent = root

	-- Lightweight sparkle emitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "RaritySparkles"
	emitter.Color = ColorSequence.new(rarityColor, accent)
	emitter.LightEmission = 0.9
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.12 * scale),
		NumberSequenceKeypoint.new(0.5, 0.28 * scale),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Lifetime = NumberRange.new(0.7, 1.4)
	emitter.Rate = if variant ~= "Normal" then 14 elseif rarity and rarity.Order >= 5 then 12 else 5
	emitter.Speed = NumberRange.new(1.2, 3.0)
	emitter.SpreadAngle = Vector2.new(35, 35)
	emitter.Parent = root

	-- Clean readable BillboardGui overhead tag
	if options.ShowBillboard ~= false then
		local bb = Instance.new("BillboardGui")
		bb.Name = "InfoTag"
		bb.Size = UDim2.fromOffset(190, 58)
		bb.StudsOffset = Vector3.new(0, 2.75 * scale, 0)
		bb.AlwaysOnTop = false
		bb.MaxDistance = 72
		bb.Parent = root

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Name = "NameLabel"
		nameLbl.BackgroundTransparency = 1
		nameLbl.Size = UDim2.new(1, 0, 0.45, 0)
		nameLbl.Font = Enum.Font.FredokaOne
		nameLbl.TextScaled = true
		local prefix = if variant ~= "Normal" then `[{string.upper(variant)}] ` else ""
		local stageTag = if stage > 1 then ` Mk.{stage}` else ""
		nameLbl.Text = `{prefix}{Creatures.GetDisplayName(def.Id, stage)}{stageTag}`
		nameLbl.TextColor3 = if variant == "Golden"
			then Color3.fromRGB(255, 224, 72)
			else Color3.fromRGB(255, 255, 255)
		nameLbl.TextStrokeTransparency = 0.2
		nameLbl.TextStrokeColor3 = Color3.fromRGB(10, 14, 28)
		nameLbl.Parent = bb

		local subLbl = Instance.new("TextLabel")
		subLbl.Name = "SubLabel"
		subLbl.BackgroundTransparency = 1
		subLbl.Position = UDim2.new(0, 0, 0.46, 0)
		subLbl.Size = UDim2.new(1, 0, 0.44, 0)
		subLbl.Font = Enum.Font.GothamBold
		subLbl.TextScaled = true
		local rName = if rarity then rarity.DisplayName else def.Rarity
		subLbl.Text = if options.ShowIncomeText
			then `{rName} • {options.ShowIncomeText}`
			else `{rName} • +{def.BaseIncome}/s`
		subLbl.TextColor3 = rarityColor
		subLbl.TextStrokeTransparency = 0.25
		subLbl.TextStrokeColor3 = Color3.fromRGB(8, 12, 22)
		subLbl.Parent = bb
	end

	return model
end

return CreatureModelBuilder
