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
local ArtPalette = require(script.Parent.Parent.Config.ArtPalette)
local Rarities = require(script.Parent.Parent.Config.Rarities)
local Creatures = require(script.Parent.Parent.Config.Creatures)
local MeshAssetCatalog = require(script.Parent.Parent.Config.MeshAssetCatalog)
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
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local FLAGSHIP_ORDER: { string } = {
	"volt_pup",
	"moss_hopper",
	"pebble_core",
	"glow_fin",
	"spark_owl",
	"frost_mite",
	"amber_lynx",
	"vine_drake",
	"prism_jelly",
	"prism_fox",
}

local FLAGSHIP_SET: { [string]: boolean } = {}
for _, fid in ipairs(FLAGSHIP_ORDER) do
	FLAGSHIP_SET[fid] = true
end

local function addEyes(
	model: Model,
	headCF: CFrame,
	eyeOffsetZ: number,
	spacing: number,
	size: number,
	color: Color3
)
	-- v3.0.0-rc3.1: Rich multi-layered expressive cartoon eyes (dark rim socket + vivid iris + deep pupil + twin catchlights!)
	local darkInk = Color3.fromRGB(18, 24, 42)
	local pureWhite = Color3.fromRGB(252, 253, 255)
	for _, entry in ipairs({ { -spacing, "LeftEye", "L" }, { spacing, "RightEye", "R" } }) do
		local xOff = entry[1] :: number
		local eyeName = entry[2] :: string
		local tag = entry[3] :: string
		-- Soft dark rim socket so eyes stay crisp & expressive under bright daylight!
		makePart(
			model,
			`EyeRim_{tag}`,
			Vector3.new(size * 1.24, size * 1.38, size * 0.42),
			headCF * CFrame.new(xOff, size * 0.10, eyeOffsetZ + size * 0.04),
			darkInk,
			Enum.Material.SmoothPlastic,
			Enum.PartType.Ball
		)
		-- Vivid iris (preserves LeftEye/RightEye names for AnimationController!)
		makePart(
			model,
			eyeName,
			Vector3.new(size * 0.96, size * 1.10, size * 0.42),
			headCF * CFrame.new(xOff, size * 0.08, eyeOffsetZ - size * 0.06),
			color,
			Enum.Material.SmoothPlastic,
			Enum.PartType.Ball
		)
		-- Deep glossy pupil center
		makePart(
			model,
			`EyePupil_{tag}`,
			Vector3.new(size * 0.54, size * 0.64, size * 0.30),
			headCF * CFrame.new(xOff, size * 0.09, eyeOffsetZ - size * 0.19),
			darkInk,
			Enum.Material.SmoothPlastic,
			Enum.PartType.Ball
		)
		-- Primary upper-right sparkle catchlight
		makePart(
			model,
			"EyeGlint",
			Vector3.new(size * 0.34, size * 0.34, size * 0.16),
			headCF * CFrame.new(xOff + size * 0.18, size * 0.30, eyeOffsetZ - size * 0.30),
			pureWhite,
			Enum.Material.SmoothPlastic,
			Enum.PartType.Ball
		)
		-- Secondary micro catchlight (classic stylized anime/pet appeal!)
		makePart(
			model,
			`EyeSpark_{tag}`,
			Vector3.new(size * 0.16, size * 0.16, size * 0.12),
			headCF * CFrame.new(xOff - size * 0.16, -size * 0.08, eyeOffsetZ - size * 0.28),
			pureWhite,
			Enum.Material.SmoothPlastic,
			Enum.PartType.Ball
		)
	end
end

--- v3.0.0-rc3.1: Bespoke stylized silhouette & facial redesign for the first 10 flagship creatures!
--- All added parts are rounded, anchored, massless, non-colliding, and tagged inside `model` so
--- `AnimationController` BulkMoveTo moves them in one single batched call with zero jitter.
local applyAll100IndividualIdentity: (
	model: Model,
	speciesId: string,
	originCF: CFrame,
	scale: number,
	rarityOrder: number,
	primary: Color3,
	secondary: Color3,
	accent: Color3
) -> ()

local function applyFlagshipRedesign(
	model: Model,
	speciesId: string,
	originCF: CFrame,
	scale: number,
	primary: Color3,
	secondary: Color3,
	accent: Color3
)
	if not FLAGSHIP_SET[speciesId] then
		return
	end
	model:SetAttribute("FlagshipRedesign", true)
	model:SetAttribute("FlagshipVersion", "rc3.1")

	local cream = Color3.fromRGB(248, 242, 224)
	local blush = Color3.fromRGB(255, 148, 178)
	local gold = Color3.fromRGB(255, 212, 68)
	local snow = Color3.fromRGB(244, 250, 255)
	local darkNose = Color3.fromRGB(24, 30, 48)

	local function ball(name: string, size: Vector3, cf: CFrame, col: Color3, mat: Enum.Material?)
		makePart(
			model,
			name,
			size * scale,
			originCF * cf,
			col,
			mat or Enum.Material.SmoothPlastic,
			Enum.PartType.Ball
		)
	end

	-- Soft rosy blush cheeks on all 10 flagship species
	for _, s in ipairs({ -1, 1 }) do
		local tag = if s > 0 then "R" else "L"
		ball(
			`FlagshipBlush_{tag}`,
			Vector3.new(0.28, 0.16, 0.14),
			CFrame.new(s * 0.56 * scale, 1.02 * scale, -0.96 * scale),
			blush,
			Enum.Material.SmoothPlastic
		)
	end

	if speciesId == "volt_pup" then
		-- Lightning scarf collar + gold bell + rounded cream muzzle + nose + fluffy puff tail + bolt crest
		ball(
			"FlagshipMuzzle",
			Vector3.new(0.68, 0.42, 0.48),
			CFrame.new(0, 0.94 * scale, -1.26 * scale),
			cream
		)
		ball(
			"FlagshipNose",
			Vector3.new(0.24, 0.15, 0.16),
			CFrame.new(0, 1.04 * scale, -1.48 * scale),
			darkNose
		)
		ball(
			"FlagshipCollar",
			Vector3.new(1.38, 0.36, 1.18),
			CFrame.new(0, 0.64 * scale, -0.58 * scale),
			accent
		)
		ball(
			"FlagshipCollarBell",
			Vector3.new(0.32, 0.32, 0.32),
			CFrame.new(0, 0.54 * scale, -1.16 * scale),
			gold,
			Enum.Material.Metal
		)
		ball(
			"FlagshipTailPuff",
			Vector3.new(0.86, 0.94, 0.98),
			CFrame.new(0, 1.18 * scale, 1.56 * scale),
			accent
		)
		ball(
			"FlagshipCrestBolt",
			Vector3.new(0.28, 0.58, 0.28),
			CFrame.new(0, 1.98 * scale, -0.82 * scale),
			gold
		)
	elseif speciesId == "moss_hopper" then
		-- Glossy garden sprout crown + antennae orbs + dewdrop pearl shell spots
		makePart(
			model,
			"FlagshipSproutStem",
			Vector3.new(0.12, 0.52, 0.12) * scale,
			originCF * CFrame.new(0, 1.44 * scale, -0.68 * scale),
			secondary,
			Enum.Material.LeafyGrass
		)
		ball(
			"FlagshipSproutLeafL",
			Vector3.new(0.46, 0.18, 0.28),
			CFrame.new(-0.24 * scale, 1.72 * scale, -0.68 * scale) * CFrame.Angles(0, 0, math.rad(-26)),
			accent,
			Enum.Material.LeafyGrass
		)
		ball(
			"FlagshipSproutLeafR",
			Vector3.new(0.46, 0.18, 0.28),
			CFrame.new(0.24 * scale, 1.72 * scale, -0.68 * scale) * CFrame.Angles(0, 0, math.rad(26)),
			accent,
			Enum.Material.LeafyGrass
		)
		for _, s in ipairs({ -1, 1 }) do
			local tag = if s > 0 then "R" else "L"
			ball(
				`FlagshipDewPearl_{tag}`,
				Vector3.new(0.34, 0.26, 0.34),
				CFrame.new(s * 0.58 * scale, 1.24 * scale, 0.22 * scale),
				accent
			)
			ball(
				`FlagshipAntennaOrb_{tag}`,
				Vector3.new(0.24, 0.24, 0.24),
				CFrame.new(s * 0.42 * scale, 1.52 * scale, -1.28 * scale),
				accent
			)
		end
	elseif speciesId == "pebble_core" then
		-- Beveled golden geode crystal crown + warm sandstone mittens
		ball(
			"FlagshipCrownGemC",
			Vector3.new(0.48, 0.88, 0.48),
			CFrame.new(0, 1.46 * scale, 0),
			gold,
			Enum.Material.Metal
		)
		ball(
			"FlagshipCrownGemL",
			Vector3.new(0.36, 0.64, 0.36),
			CFrame.new(-0.46 * scale, 1.28 * scale, 0) * CFrame.Angles(0, 0, math.rad(24)),
			accent,
			Enum.Material.Metal
		)
		ball(
			"FlagshipCrownGemR",
			Vector3.new(0.36, 0.64, 0.36),
			CFrame.new(0.46 * scale, 1.28 * scale, 0) * CFrame.Angles(0, 0, math.rad(-24)),
			accent,
			Enum.Material.Metal
		)
		ball(
			"FlagshipMittenL",
			Vector3.new(0.54, 0.48, 0.54),
			CFrame.new(-1.26 * scale, 0.08 * scale, -0.22 * scale),
			secondary,
			Enum.Material.Granite
		)
		ball(
			"FlagshipMittenR",
			Vector3.new(0.54, 0.48, 0.54),
			CFrame.new(1.26 * scale, 0.08 * scale, -0.22 * scale),
			secondary,
			Enum.Material.Granite
		)
	elseif speciesId == "glow_fin" then
		-- Koi forehead rose patch + cute silk whiskers + floating pearl bubbles + fan tail lobes
		ball(
			"FlagshipKoiSpot",
			Vector3.new(0.68, 0.32, 0.68),
			CFrame.new(0, 0.94 * scale, -0.45 * scale),
			accent
		)
		ball(
			"FlagshipWhiskerL",
			Vector3.new(0.58, 0.12, 0.12),
			CFrame.new(-0.56 * scale, 0.22 * scale, -1.16 * scale),
			snow
		)
		ball(
			"FlagshipWhiskerR",
			Vector3.new(0.58, 0.12, 0.12),
			CFrame.new(0.56 * scale, 0.22 * scale, -1.16 * scale),
			snow
		)
		ball(
			"FlagshipBubbleA",
			Vector3.new(0.30, 0.30, 0.30),
			CFrame.new(0.48 * scale, 1.56 * scale, -0.24 * scale),
			Color3.fromRGB(218, 248, 255)
		)
		ball(
			"FlagshipBubbleB",
			Vector3.new(0.22, 0.22, 0.22),
			CFrame.new(-0.38 * scale, 1.74 * scale, 0.08 * scale),
			Color3.fromRGB(218, 248, 255)
		)
		ball(
			"FlagshipTailFan",
			Vector3.new(0.34, 1.15, 1.12),
			CFrame.new(0, 0.48 * scale, 1.56 * scale),
			accent
		)
	elseif speciesId == "spark_owl" then
		-- Soft cream chest plumage + storybook golden spectacle rings + curved beak + ear tufts
		ball(
			"FlagshipChestPlume",
			Vector3.new(1.18, 1.05, 0.72),
			CFrame.new(0, 0.44 * scale, -0.58 * scale),
			cream
		)
		ball(
			"FlagshipSpecL",
			Vector3.new(0.54, 0.54, 0.18),
			CFrame.new(-0.36 * scale, 1.02 * scale, -0.78 * scale),
			cream
		)
		ball(
			"FlagshipSpecR",
			Vector3.new(0.54, 0.54, 0.18),
			CFrame.new(0.36 * scale, 1.02 * scale, -0.78 * scale),
			cream
		)
		ball(
			"FlagshipBeakTip",
			Vector3.new(0.30, 0.28, 0.46),
			CFrame.new(0, 0.84 * scale, -1.08 * scale),
			gold
		)
		ball(
			"FlagshipTuftL",
			Vector3.new(0.34, 0.66, 0.28),
			CFrame.new(-0.62 * scale, 1.78 * scale, -0.18 * scale) * CFrame.Angles(0, 0, math.rad(28)),
			accent
		)
		ball(
			"FlagshipTuftR",
			Vector3.new(0.34, 0.66, 0.28),
			CFrame.new(0.62 * scale, 1.78 * scale, -0.18 * scale) * CFrame.Angles(0, 0, math.rad(-28)),
			accent
		)
	elseif speciesId == "frost_mite" then
		-- Plump snow-cap glacier dome + twin oversized mitten claws + icicle crown gems
		ball(
			"FlagshipSnowCap",
			Vector3.new(1.56, 0.62, 1.28),
			CFrame.new(0, 0.86 * scale, 0),
			snow,
			Enum.Material.Snow
		)
		ball(
			"FlagshipIcicleC",
			Vector3.new(0.30, 0.74, 0.30),
			CFrame.new(0, 1.44 * scale, 0),
			snow,
			Enum.Material.Ice
		)
		ball(
			"FlagshipClawMittenL",
			Vector3.new(0.76, 0.64, 0.88),
			CFrame.new(-1.32 * scale, 0.38 * scale, -0.82 * scale),
			secondary,
			Enum.Material.Ice
		)
		ball(
			"FlagshipClawMittenR",
			Vector3.new(0.76, 0.64, 0.88),
			CFrame.new(1.32 * scale, 0.38 * scale, -0.82 * scale),
			secondary,
			Enum.Material.Ice
		)
		ball(
			"FlagshipClawTipL",
			Vector3.new(0.38, 0.38, 0.38),
			CFrame.new(-1.18 * scale, 0.52 * scale, -1.16 * scale),
			snow
		)
		ball(
			"FlagshipClawTipR",
			Vector3.new(0.38, 0.38, 0.38),
			CFrame.new(1.18 * scale, 0.52 * scale, -1.16 * scale),
			snow
		)
	elseif speciesId == "amber_lynx" then
		-- Fluffy sunlit cream mane ruff + forehead golden sun-medallion + muzzle + striped tail plume
		ball(
			"FlagshipMuzzle",
			Vector3.new(0.68, 0.42, 0.48),
			CFrame.new(0, 0.94 * scale, -1.26 * scale),
			cream
		)
		ball(
			"FlagshipNose",
			Vector3.new(0.24, 0.15, 0.16),
			CFrame.new(0, 1.04 * scale, -1.48 * scale),
			darkNose
		)
		for k = 0, 5 do
			local ang = math.rad(k * 60)
			ball(
				`FlagshipMane_{k}`,
				Vector3.new(0.52, 0.52, 0.48),
				CFrame.new(math.cos(ang) * 0.62 * scale, 0.72 * scale, (-0.52 + math.sin(ang) * 0.44) * scale),
				cream
			)
		end
		ball(
			"FlagshipSunGem",
			Vector3.new(0.38, 0.38, 0.18),
			CFrame.new(0, 1.54 * scale, -1.12 * scale),
			gold,
			Enum.Material.Metal
		)
		ball(
			"FlagshipTailPlume",
			Vector3.new(0.92, 0.96, 1.02),
			CFrame.new(0, 1.24 * scale, 1.62 * scale),
			accent
		)
	elseif speciesId == "vine_drake" then
		-- Stylized dragon snout + cream belly plates + curved ivory horns + blossom tail tip + leaf inner wings
		ball(
			"FlagshipSnout",
			Vector3.new(0.76, 0.48, 0.64),
			CFrame.new(0, 1.18 * scale, -1.32 * scale),
			primary
		)
		ball(
			"FlagshipBelly",
			Vector3.new(0.98, 0.88, 0.96),
			CFrame.new(0, 0.48 * scale, -0.18 * scale),
			cream
		)
		ball(
			"FlagshipHornL",
			Vector3.new(0.28, 0.74, 0.28),
			CFrame.new(-0.44 * scale, 1.98 * scale, -0.44 * scale)
				* CFrame.Angles(math.rad(-28), 0, math.rad(22)),
			cream
		)
		ball(
			"FlagshipHornR",
			Vector3.new(0.28, 0.74, 0.28),
			CFrame.new(0.44 * scale, 1.98 * scale, -0.44 * scale)
				* CFrame.Angles(math.rad(-28), 0, math.rad(-22)),
			cream
		)
		ball(
			"FlagshipLeafWingL",
			Vector3.new(1.18, 0.18, 0.64),
			CFrame.new(-1.38 * scale, 1.12 * scale, 0.16 * scale) * CFrame.Angles(0, 0, math.rad(26)),
			accent,
			Enum.Material.LeafyGrass
		)
		ball(
			"FlagshipLeafWingR",
			Vector3.new(1.18, 0.18, 0.64),
			CFrame.new(1.38 * scale, 1.12 * scale, 0.16 * scale) * CFrame.Angles(0, 0, math.rad(-26)),
			accent,
			Enum.Material.LeafyGrass
		)
		ball(
			"FlagshipTailBloom",
			Vector3.new(0.62, 0.62, 0.62),
			CFrame.new(0, 0.96 * scale, 1.88 * scale),
			blush
		)
	elseif speciesId == "prism_jelly" then
		-- Golden star crown + scalloped pastel bell frill skirt + pearl ribbon tips
		ball(
			"FlagshipStarCrown",
			Vector3.new(0.46, 0.46, 0.46),
			CFrame.new(0, 1.88 * scale, 0),
			gold,
			Enum.Material.Metal
		)
		for i = 1, 6 do
			local ang = (i / 6) * math.pi * 2
			local col = if i % 2 == 0 then accent else secondary
			ball(
				`FlagshipFrill_{i}`,
				Vector3.new(0.56, 0.34, 0.56),
				CFrame.new(math.cos(ang) * 0.98 * scale, 0.42 * scale, math.sin(ang) * 0.98 * scale),
				col
			)
		end
	elseif speciesId == "prism_fox" then
		-- Dazzling triple fanned snow-crystal tails + icy diamond tiara + frosted ruff collar
		ball(
			"FlagshipMuzzle",
			Vector3.new(0.68, 0.42, 0.48),
			CFrame.new(0, 0.94 * scale, -1.26 * scale),
			snow
		)
		ball(
			"FlagshipNose",
			Vector3.new(0.24, 0.15, 0.16),
			CFrame.new(0, 1.04 * scale, -1.48 * scale),
			darkNose
		)
		ball(
			"FlagshipTiaraC",
			Vector3.new(0.32, 0.68, 0.26),
			CFrame.new(0, 1.98 * scale, -0.78 * scale),
			snow,
			Enum.Material.Ice
		)
		ball(
			"FlagshipTiaraL",
			Vector3.new(0.24, 0.48, 0.22),
			CFrame.new(-0.34 * scale, 1.84 * scale, -0.78 * scale) * CFrame.Angles(0, 0, math.rad(18)),
			primary,
			Enum.Material.Ice
		)
		ball(
			"FlagshipTiaraR",
			Vector3.new(0.24, 0.48, 0.22),
			CFrame.new(0.34 * scale, 1.84 * scale, -0.78 * scale) * CFrame.Angles(0, 0, math.rad(-18)),
			primary,
			Enum.Material.Ice
		)
		for _, angDeg in ipairs({ -36, 0, 36 }) do
			local rad = math.rad(angDeg)
			ball(
				`FlagshipCrystalTail_{angDeg}`,
				Vector3.new(0.66, 0.92, 0.84),
				CFrame.new(math.sin(rad) * 1.02 * scale, 1.24 * scale, (1.18 + math.cos(rad) * 0.54) * scale),
				snow,
				Enum.Material.Ice
			)
		end
	end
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
	elseif variant == "Frozen" then
		primary = Color3.fromRGB(132, 242, 255)
		secondary = Color3.fromRGB(58, 128, 204)
		accent = Color3.fromRGB(235, 255, 255)
		bodyMat = Enum.Material.Ice
	elseif variant == "Shadow" then
		primary = Color3.fromRGB(26, 22, 40)
		secondary = Color3.fromRGB(78, 56, 126)
		accent = Color3.fromRGB(168, 118, 255)
		bodyMat = Enum.Material.SmoothPlastic
	elseif variant == "Infernal" then
		primary = Color3.fromRGB(64, 24, 22)
		secondary = Color3.fromRGB(255, 92, 34)
		accent = Color3.fromRGB(255, 224, 82)
		bodyMat = Enum.Material.Neon
	elseif variant == "Diamond" then
		primary = Color3.fromRGB(202, 246, 255)
		secondary = Color3.fromRGB(136, 206, 255)
		accent = Color3.fromRGB(255, 255, 255)
		bodyMat = Enum.Material.Glass
	elseif variant == "Cosmic" then
		primary = Color3.fromRGB(48, 62, 168)
		secondary = Color3.fromRGB(122, 82, 255)
		accent = Color3.fromRGB(128, 255, 248)
		bodyMat = Enum.Material.ForceField
	elseif variant == "Celestial" then
		primary = Color3.fromRGB(255, 242, 168)
		secondary = Color3.fromRGB(154, 214, 255)
		accent = Color3.fromRGB(255, 255, 255)
		bodyMat = Enum.Material.Neon
	end

	if options.SkinId == "crystal_frost" or options.SkinId == "glacier_glass" then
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
	model:SetAttribute("BodyShape", def.BodyShape)
	model:SetAttribute("CreatureScale", scale)
	model:SetAttribute("BaseY", originCF.Position.Y)
	model:SetAttribute("AnchorPos", originCF.Position)
	local initLook = originCF.LookVector
	model:SetAttribute("BaseYaw", math.atan2(-initLook.X, -initLook.Z))
	model:SetAttribute("PhaseOffset", math.random() * math.pi * 2)
	local meshEntry = MeshAssetCatalog.GetCreature(def.Id)
	if meshEntry then
		model:SetAttribute("CatalogGlbFile", meshEntry.LocalFile)
		if MeshAssetCatalog.IsValidAssetId(meshEntry.MeshAssetId) then
			model:SetAttribute("UploadedMeshAssetId", meshEntry.MeshAssetId :: string)
		end
	end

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
	elseif shape == "mammoth" then
		-- Heavy rounded ice/tundra titan with curved glowing crystal tusks & trunk
		makePart(
			model,
			"Torso",
			Vector3.new(2.0, 1.85, 2.5) * scale,
			originCF,
			primary,
			bodyMat,
			nil,
			baseTransparency
		)
		makePart(
			model,
			"Head",
			Vector3.new(1.5, 1.5, 1.45) * scale,
			originCF * CFrame.new(0, 0.35 * scale, -1.45 * scale),
			primary,
			bodyMat,
			Enum.PartType.Ball,
			baseTransparency
		)
		makePart(
			model,
			"Trunk",
			Vector3.new(0.45, 1.15, 0.45) * scale,
			originCF * CFrame.new(0, -0.25 * scale, -2.15 * scale) * CFrame.Angles(math.rad(-20), 0, 0),
			secondary,
			bodyMat
		)
		for _, side in ipairs({ -1, 1 }) do
			makePart(
				model,
				`Tusk{side}`,
				Vector3.new(0.28, 1.15, 0.28) * scale,
				originCF
					* CFrame.new(side * 0.65 * scale, 0.05 * scale, -2.05 * scale)
					* CFrame.Angles(math.rad(-55), 0, side * math.rad(14)),
				accent,
				Enum.Material.Neon
			)
			makePart(
				model,
				`Ear{side}`,
				Vector3.new(0.22, 1.05, 0.85) * scale,
				originCF * CFrame.new(side * 0.92 * scale, 0.45 * scale, -1.3 * scale),
				secondary,
				bodyMat
			)
			for _, zOff in ipairs({ -0.78, 0.78 }) do
				makePart(
					model,
					`Leg{side}_{zOff}`,
					Vector3.new(0.55, 1.05, 0.55) * scale,
					originCF * CFrame.new(side * 0.68 * scale, -1.1 * scale, zOff * scale),
					secondary,
					bodyMat
				)
			end
		end
		addEyes(
			model,
			originCF * CFrame.new(0, 0.48 * scale, -1.42 * scale),
			-0.68 * scale,
			0.36 * scale,
			0.22 * scale,
			accent
		)
	elseif shape == "mech" then
		-- Stylized cyber-guardian / volcanic golem with floating shoulders & chest core
		makePart(
			model,
			"Chassis",
			Vector3.new(1.75, 1.75, 1.35) * scale,
			originCF * CFrame.new(0, 0.2 * scale, 0),
			primary,
			Enum.Material.Metal,
			nil,
			baseTransparency
		)
		makePart(
			model,
			"ChestCore",
			Vector3.new(0.72, 0.72, 0.3) * scale,
			originCF * CFrame.new(0, 0.25 * scale, -0.68 * scale),
			accent,
			Enum.Material.Neon,
			Enum.PartType.Ball
		)
		makePart(
			model,
			"Helm",
			Vector3.new(1.15, 0.85, 1.05) * scale,
			originCF * CFrame.new(0, 1.42 * scale, -0.05 * scale),
			secondary,
			bodyMat
		)
		for _, side in ipairs({ -1, 1 }) do
			makePart(
				model,
				`Pauldron{side}`,
				Vector3.new(0.75, 0.78, 0.95) * scale,
				originCF * CFrame.new(side * 1.32 * scale, 0.65 * scale, 0),
				secondary,
				Enum.Material.Metal
			)
			makePart(
				model,
				`Arm{side}`,
				Vector3.new(0.52, 1.15, 0.52) * scale,
				originCF * CFrame.new(side * 1.36 * scale, -0.35 * scale, -0.15 * scale),
				primary,
				bodyMat
			)
			makePart(
				model,
				`Thruster{side}`,
				Vector3.new(0.45, 0.65, 0.45) * scale,
				originCF * CFrame.new(side * 0.5 * scale, -0.95 * scale, 0.25 * scale),
				accent,
				Enum.Material.Neon
			)
		end
		addEyes(
			model,
			originCF * CFrame.new(0, 1.42 * scale, -0.05 * scale),
			-0.52 * scale,
			0.28 * scale,
			0.18 * scale,
			accent
		)
	elseif shape == "griffin" then
		-- Noble winged quadruped with feathered crest & luminous twin wings
		makePart(
			model,
			"Torso",
			Vector3.new(1.55, 1.25, 2.25) * scale,
			originCF,
			primary,
			bodyMat,
			nil,
			baseTransparency
		)
		makePart(
			model,
			"Head",
			Vector3.new(1.1, 1.05, 1.15) * scale,
			originCF * CFrame.new(0, 0.95 * scale, -1.15 * scale),
			primary,
			bodyMat,
			Enum.PartType.Ball,
			baseTransparency
		)
		makePart(
			model,
			"Beak",
			Vector3.new(0.38, 0.34, 0.55) * scale,
			originCF * CFrame.new(0, 0.85 * scale, -1.82 * scale),
			secondary,
			Enum.Material.Metal
		)
		makePart(
			model,
			"Crest",
			Vector3.new(0.28, 0.55, 0.85) * scale,
			originCF * CFrame.new(0, 1.52 * scale, -0.92 * scale) * CFrame.Angles(math.rad(-25), 0, 0),
			accent,
			Enum.Material.Neon
		)
		for _, side in ipairs({ -1, 1 }) do
			makePart(
				model,
				`Wing{side}`,
				Vector3.new(2.25, 0.22, 1.25) * scale,
				originCF
					* CFrame.new(side * 1.75 * scale, 0.65 * scale, 0)
					* CFrame.Angles(0, side * math.rad(-12), side * math.rad(22)),
				accent,
				Enum.Material.Neon
			)
			makePart(
				model,
				`WingTrim{side}`,
				Vector3.new(1.55, 0.28, 0.55) * scale,
				originCF
					* CFrame.new(side * 1.4 * scale, 0.52 * scale, -0.35 * scale)
					* CFrame.Angles(0, 0, side * math.rad(22)),
				secondary,
				bodyMat
			)
			for _, zOff in ipairs({ -0.7, 0.72 }) do
				makePart(
					model,
					`Leg{side}_{zOff}`,
					Vector3.new(0.4, 0.95, 0.4) * scale,
					originCF * CFrame.new(side * 0.56 * scale, -0.88 * scale, zOff * scale),
					secondary,
					bodyMat
				)
			end
		end
		addEyes(
			model,
			originCF * CFrame.new(0, 1.0 * scale, -1.15 * scale),
			-0.52 * scale,
			0.28 * scale,
			0.19 * scale,
			accent
		)
	elseif shape == "whale" then
		-- Celestial star-whale with graceful pectoral fins, wide tail fluke & constellation spine
		makePart(
			model,
			"Body",
			Vector3.new(2.15, 1.45, 3.25) * scale,
			originCF,
			primary,
			bodyMat,
			Enum.PartType.Ball,
			baseTransparency
		)
		makePart(
			model,
			"Belly",
			Vector3.new(1.85, 0.55, 2.55) * scale,
			originCF * CFrame.new(0, -0.45 * scale, -0.1 * scale),
			secondary,
			bodyMat
		)
		makePart(
			model,
			"TailStem",
			Vector3.new(0.95, 0.75, 1.25) * scale,
			originCF * CFrame.new(0, 0.05 * scale, 1.85 * scale),
			primary,
			bodyMat
		)
		makePart(
			model,
			"TailFluke",
			Vector3.new(2.35, 0.2, 0.85) * scale,
			originCF * CFrame.new(0, 0.12 * scale, 2.55 * scale),
			accent,
			Enum.Material.Neon
		)
		for _, side in ipairs({ -1, 1 }) do
			makePart(
				model,
				`Fin{side}`,
				Vector3.new(1.45, 0.18, 0.92) * scale,
				originCF
					* CFrame.new(side * 1.55 * scale, -0.18 * scale, -0.25 * scale)
					* CFrame.Angles(0, side * math.rad(-20), side * math.rad(-14)),
				accent,
				Enum.Material.Neon
			)
		end
		for i = 1, 3 do
			makePart(
				model,
				`StarNode{i}`,
				Vector3.new(0.28, 0.28, 0.28) * scale,
				originCF * CFrame.new(0, 0.85 * scale, (-0.8 + i * 0.65) * scale),
				accent,
				Enum.Material.Neon,
				Enum.PartType.Ball
			)
		end
		addEyes(
			model,
			originCF * CFrame.new(0, 0.12 * scale, -1.05 * scale),
			-0.55 * scale,
			0.72 * scale,
			0.20 * scale,
			accent
		)
	elseif shape == "wyrm" then
		-- Coiling sky/abyss/nebula wyrm with segmented armored rings & crest horns
		for seg = 1, 6 do
			local zOff = (-1.5 + (seg - 1) * 0.68) * scale
			local yOff = math.sin(seg * 0.9) * 0.42 * scale
			local r = (0.78 - seg * 0.07) * scale
			makePart(
				model,
				`WyrmSeg{seg}`,
				Vector3.new(r * 1.45, r * 1.25, 0.78 * scale),
				originCF * CFrame.new(0, yOff, zOff),
				if seg % 2 == 1 then primary else secondary,
				bodyMat,
				Enum.PartType.Ball
			)
			if seg <= 4 then
				makePart(
					model,
					`WyrmFin{seg}`,
					Vector3.new(0.14, 0.58 * scale, 0.42 * scale),
					originCF * CFrame.new(0, yOff + r * 0.75, zOff),
					accent,
					Enum.Material.Neon
				)
			end
		end
		for _, side in ipairs({ -1, 1 }) do
			makePart(
				model,
				`WyrmHorn{side}`,
				Vector3.new(0.18, 0.78, 0.18) * scale,
				originCF
					* CFrame.new(side * 0.48 * scale, 0.85 * scale, -1.55 * scale)
					* CFrame.Angles(math.rad(-32), 0, side * math.rad(-22)),
				accent,
				Enum.Material.Neon
			)
		end
		addEyes(
			model,
			originCF * CFrame.new(0, 0.45 * scale, -1.55 * scale),
			-0.55 * scale,
			0.34 * scale,
			0.19 * scale,
			accent
		)
	elseif shape == "sphinx" then
		-- Regal guardian sphinx with crouched plinth paws, headdress & feathered mantle
		makePart(
			model,
			"SphinxBody",
			Vector3.new(1.55, 1.05, 2.15) * scale,
			originCF * CFrame.new(0, -0.05 * scale, 0.25 * scale),
			primary,
			bodyMat
		)
		makePart(
			model,
			"SphinxChest",
			Vector3.new(1.35, 1.15, 0.9) * scale,
			originCF * CFrame.new(0, 0.35 * scale, -0.65 * scale),
			secondary,
			bodyMat
		)
		makePart(
			model,
			"SphinxHead",
			Vector3.new(1.05, 1.0, 1.05) * scale,
			originCF * CFrame.new(0, 1.08 * scale, -0.82 * scale),
			primary,
			bodyMat
		)
		makePart(
			model,
			"NemesCrown",
			Vector3.new(1.75, 0.95, 0.35) * scale,
			originCF * CFrame.new(0, 1.12 * scale, -0.62 * scale),
			accent,
			Enum.Material.Neon
		)
		for _, side in ipairs({ -1, 1 }) do
			makePart(
				model,
				`Paw{side}`,
				Vector3.new(0.42, 0.35, 1.35) * scale,
				originCF * CFrame.new(side * 0.56 * scale, -0.52 * scale, -1.05 * scale),
				secondary,
				bodyMat
			)
			makePart(
				model,
				`Wing{side}`,
				Vector3.new(1.25, 0.16, 1.35) * scale,
				originCF
					* CFrame.new(side * 1.15 * scale, 0.52 * scale, 0.15 * scale)
					* CFrame.Angles(math.rad(16), side * math.rad(-14), side * math.rad(34)),
				accent,
				Enum.Material.Neon
			)
		end
		addEyes(
			model,
			originCF * CFrame.new(0, 1.08 * scale, -0.82 * scale),
			-0.54 * scale,
			0.26 * scale,
			0.16 * scale,
			accent
		)
	elseif shape == "mantis" then
		-- Sleek cyber/prism mantis with twin neon scythe arms & antennae
		makePart(
			model,
			"Thorax",
			Vector3.new(0.75, 1.15, 1.1) * scale,
			originCF * CFrame.new(0, 0.25 * scale, -0.25 * scale) * CFrame.Angles(math.rad(28), 0, 0),
			primary,
			bodyMat
		)
		makePart(
			model,
			"Abdomen",
			Vector3.new(0.95, 0.72, 1.55) * scale,
			originCF * CFrame.new(0, -0.15 * scale, 0.85 * scale) * CFrame.Angles(math.rad(-12), 0, 0),
			secondary,
			bodyMat,
			Enum.PartType.Ball
		)
		makePart(
			model,
			"Head",
			Vector3.new(0.92, 0.65, 0.68) * scale,
			originCF * CFrame.new(0, 1.05 * scale, -0.85 * scale),
			primary,
			bodyMat
		)
		for _, side in ipairs({ -1, 1 }) do
			makePart(
				model,
				`ScytheUpper{side}`,
				Vector3.new(0.22, 0.95, 0.22) * scale,
				originCF
					* CFrame.new(side * 0.68 * scale, 0.45 * scale, -0.95 * scale)
					* CFrame.Angles(math.rad(-35), 0, side * math.rad(18)),
				secondary,
				bodyMat
			)
			makePart(
				model,
				`ScytheBlade{side}`,
				Vector3.new(0.14, 0.28, 1.25) * scale,
				originCF
					* CFrame.new(side * 0.78 * scale, 0.12 * scale, -1.55 * scale)
					* CFrame.Angles(math.rad(22), side * math.rad(12), 0),
				accent,
				Enum.Material.Neon
			)
			makePart(
				model,
				`Antenna{side}`,
				Vector3.new(0.1, 0.78, 0.1) * scale,
				originCF
					* CFrame.new(side * 0.26 * scale, 1.58 * scale, -0.98 * scale)
					* CFrame.Angles(math.rad(-25), 0, side * math.rad(-18)),
				accent,
				Enum.Material.Neon
			)
		end
		addEyes(
			model,
			originCF * CFrame.new(0, 1.05 * scale, -0.85 * scale),
			-0.36 * scale,
			0.34 * scale,
			0.19 * scale,
			accent
		)
	elseif shape == "nautilus" then
		-- Spiraled crystal nautilus shell with glowing trailing tentacles
		makePart(
			model,
			"OuterSpiral",
			Vector3.new(1.15, 2.05, 2.05) * scale,
			originCF * CFrame.new(0, 0.22 * scale, 0.25 * scale),
			primary,
			bodyMat,
			Enum.PartType.Cylinder
		)
		makePart(
			model,
			"InnerSpiral",
			Vector3.new(1.26, 1.15, 1.15) * scale,
			originCF * CFrame.new(0, 0.08 * scale, 0.05 * scale),
			accent,
			Enum.Material.Neon,
			Enum.PartType.Cylinder
		)
		makePart(
			model,
			"Hood",
			Vector3.new(1.1, 0.75, 0.92) * scale,
			originCF * CFrame.new(0, -0.05 * scale, -0.85 * scale),
			secondary,
			bodyMat
		)
		for i = 1, 5 do
			local off = (i - 3) * 0.22 * scale
			makePart(
				model,
				`Tendril{i}`,
				Vector3.new(0.16, 0.16, 0.95) * scale,
				originCF * CFrame.new(off, -0.35 * scale, -1.45 * scale) * CFrame.Angles(math.rad(14), 0, 0),
				if i % 2 == 1 then accent else primary,
				Enum.Material.Neon
			)
		end
		addEyes(
			model,
			originCF * CFrame.new(0, -0.02 * scale, -0.95 * scale),
			-0.38 * scale,
			0.44 * scale,
			0.20 * scale,
			accent
		)
	elseif shape == "golem" then
		-- Floating runic obelisk/titan golem with detached armored fists & glowing core
		makePart(
			model,
			"ChestBlock",
			Vector3.new(1.95, 1.65, 1.25) * scale,
			originCF * CFrame.new(0, 0.35 * scale, 0),
			primary,
			bodyMat
		)
		makePart(
			model,
			"RuneCore",
			Vector3.new(0.75, 0.75, 1.35) * scale,
			originCF * CFrame.new(0, 0.35 * scale, 0) * CFrame.Angles(0, 0, math.rad(45)),
			accent,
			Enum.Material.Neon
		)
		makePart(
			model,
			"VisorHead",
			Vector3.new(1.05, 0.65, 0.95) * scale,
			originCF * CFrame.new(0, 1.48 * scale, -0.05 * scale),
			secondary,
			bodyMat
		)
		makePart(
			model,
			"LowerPlinth",
			Vector3.new(1.15, 0.85, 0.95) * scale,
			originCF * CFrame.new(0, -0.85 * scale, 0),
			secondary,
			bodyMat
		)
		for _, side in ipairs({ -1, 1 }) do
			makePart(
				model,
				`Shoulder{side}`,
				Vector3.new(0.72, 0.72, 0.78) * scale,
				originCF * CFrame.new(side * 1.42 * scale, 0.85 * scale, 0),
				secondary,
				bodyMat
			)
			makePart(
				model,
				`FloatFist{side}`,
				Vector3.new(0.68, 0.95, 0.72) * scale,
				originCF * CFrame.new(side * 1.62 * scale, -0.25 * scale, -0.35 * scale),
				primary,
				bodyMat
			)
		end
		addEyes(
			model,
			originCF * CFrame.new(0, 1.48 * scale, -0.05 * scale),
			-0.48 * scale,
			0.28 * scale,
			0.16 * scale,
			accent
		)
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
	elseif variant == "Frozen" then
		for i = 1, 3 do
			local ang = (i / 3) * math.pi * 2
			makePart(
				model,
				`FrostSpike_{i}`,
				Vector3.new(0.24, 0.85, 0.24) * scale,
				originCF
					* CFrame.new(math.cos(ang) * 1.5 * scale, 0.2 * scale, math.sin(ang) * 1.5 * scale)
					* CFrame.Angles(math.rad(18), ang, 0),
				Color3.fromRGB(168, 246, 255),
				Enum.Material.Ice,
				nil,
				0.2
			)
		end
	elseif variant == "Infernal" then
		for i = 1, 4 do
			local ang = (i / 4) * math.pi * 2
			makePart(
				model,
				`EmberCrown_{i}`,
				Vector3.new(0.26, 0.56, 0.26) * scale,
				originCF * CFrame.new(math.cos(ang) * 1.2 * scale, 1.6 * scale, math.sin(ang) * 1.2 * scale),
				Color3.fromRGB(255, 96, 32),
				Enum.Material.Neon
			)
		end
	elseif variant == "Diamond" then
		makePart(
			model,
			"DiamondShell",
			Vector3.new(2.7, 2.7, 2.7) * scale,
			originCF * CFrame.Angles(math.rad(45), math.rad(45), 0),
			Color3.fromRGB(210, 248, 255),
			Enum.Material.Glass,
			nil,
			0.55
		)
	elseif variant == "Cosmic" or variant == "Celestial" then
		local ringColor = if variant == "Celestial"
			then Color3.fromRGB(255, 240, 148)
			else Color3.fromRGB(142, 198, 255)
		local r1 = makePart(
			model,
			"CelestialRingA",
			Vector3.new(0.14, 3.35 * scale, 3.35 * scale),
			originCF * CFrame.Angles(math.rad(35), 0, math.rad(90)),
			ringColor,
			Enum.Material.Neon,
			Enum.PartType.Cylinder,
			0.22
		)
		CollectionService:AddTag(r1, Constants.TAG_CELESTIAL_RING)
		if variant == "Celestial" then
			local r2 = makePart(
				model,
				"CelestialRingB",
				Vector3.new(0.12, 3.85 * scale, 3.85 * scale),
				originCF * CFrame.Angles(math.rad(-35), math.rad(45), math.rad(90)),
				Color3.fromRGB(130, 255, 248),
				Enum.Material.Neon,
				Enum.PartType.Cylinder,
				0.28
			)
			CollectionService:AddTag(r2, Constants.TAG_CELESTIAL_RING)
			CollectionService:AddTag(r2, Constants.TAG_PRISMATIC_PART)
		end
	end

	-- v2.3.0-rc1: Per-species visual individuality traits across all 100 species (10 archetypes)
	local idHash = 0
	for ci = 1, #def.Id do
		idHash = (idHash * 31 + string.byte(def.Id, ci)) % 9973
	end
	local archetype = ArtPalette.ResolveArchetypeForShape(def.Shape, def.Rarity, idHash)
	local traitStyle = (idHash % 5) + 1
	local hornTilt = ((math.floor(idHash / 5) % 4) + 1) * 10
	local crestRatio = 0.75 + ((math.floor(idHash / 20) % 5) * 0.12)
	local tailVariant = (math.floor(idHash / 100) % 4) + 1

	local sigMat = Enum.Material.SmoothPlastic
	if archetype.AccentMaterialName == "Metal" then
		sigMat = Enum.Material.Metal
	elseif archetype.AccentMaterialName == "Grass" then
		sigMat = Enum.Material.LeafyGrass
	elseif archetype.AccentMaterialName == "Ice" then
		sigMat = Enum.Material.Ice
	elseif archetype.AccentMaterialName == "Granite" then
		sigMat = Enum.Material.Granite
	elseif archetype.AccentMaterialName == "Marble" then
		sigMat = Enum.Material.Marble
	elseif archetype.AccentMaterialName == "Slate" then
		sigMat = Enum.Material.Slate
	end

	-- Expressive archetype accessory + cheek highlights (gives strong silhouette & personality!)
	for _, side in ipairs({ -1, 1 }) do
		local tag = if side > 0 then "R" else "L"
		makePart(
			model,
			`SpeciesCheekMark_{tag}`,
			Vector3.new(0.18 * scale, 0.12 * scale, 0.10 * scale),
			originCF * CFrame.new(side * 0.42 * scale, 0.85 * scale, -0.78 * scale),
			accent,
			Enum.Material.SmoothPlastic
		)
		makePart(
			model,
			`SpeciesTraitEar_{tag}`,
			Vector3.new(0.24 * scale, (0.36 + traitStyle * 0.08) * scale * crestRatio, 0.22 * scale),
			originCF
				* CFrame.new(
					side * (0.48 + traitStyle * 0.04) * scale,
					(1.58 + (traitStyle % 2) * 0.14) * scale,
					-0.05 * scale
				)
				* CFrame.Angles(0, 0, math.rad(-side * hornTilt)),
			if traitStyle % 2 == 0 then accent else secondary,
			sigMat
		)
	end
	-- Tail-tip & dorsal ridge accent distinct per species hash
	makePart(
		model,
		`SpeciesDorsalCrest_{traitStyle}`,
		Vector3.new(0.22 * scale, (0.34 * crestRatio) * scale, (0.62 + tailVariant * 0.10) * scale),
		originCF * CFrame.new(0, 1.38 * scale, 0.42 * scale),
		accent,
		sigMat
	)
	makePart(
		model,
		`SpeciesTailOrnament_{tailVariant}`,
		Vector3.new((0.28 + tailVariant * 0.05) * scale, (0.28 + tailVariant * 0.04) * scale, 0.44 * scale),
		originCF * CFrame.new(0, 0.56 * scale, (1.18 + tailVariant * 0.08) * scale),
		if tailVariant % 2 == 0 then rarityColor else accent,
		sigMat
	)

	model:SetAttribute("VisualArchetype", archetype.Id)
	model:SetAttribute(
		"VisualSignature",
		`{def.Id}:{archetype.Id}:T{traitStyle}:H{hornTilt}:V{tailVariant}:S{stage}`
	)
	model:SetAttribute("EvolutionStage", stage)
	model:SetAttribute("DefaultAnimState", archetype.DefaultAnimState)
	model:SetAttribute("AnimState", archetype.DefaultAnimState)

	-- v2.1.0-rc1 + v2.3.0-rc1: Dramatic multi-stage evolution armor, horns, wings & crowns!
	if stage >= 2 then
		local crownCol = if stage >= 3 then Color3.fromRGB(255, 214, 64) else Color3.fromRGB(116, 232, 255)
		local crownY = 2.05 * scale
		makePart(
			model,
			"EvolutionCrownBand",
			Vector3.new(0.22 * scale, 1.15 * scale, 1.15 * scale),
			originCF * CFrame.new(0, crownY, 0) * CFrame.Angles(0, 0, math.rad(90)),
			crownCol,
			Enum.Material.Metal,
			Enum.PartType.Cylinder
		)
		local jewelCount = if stage >= 3 then 3 else 2
		for ji = 1, jewelCount do
			local ang = ((ji - 1) / jewelCount) * math.pi * 2
			makePart(
				model,
				`EvolutionSpire_{ji}`,
				Vector3.new(0.20 * scale, 0.42 * scale, 0.20 * scale),
				originCF
					* CFrame.new(
						math.cos(ang) * 0.48 * scale,
						crownY + 0.30 * scale,
						math.sin(ang) * 0.48 * scale
					),
				if stage >= 3 then Color3.fromRGB(255, 244, 168) else accent,
				Enum.Material.SmoothPlastic
			)
		end
		-- Stage 2+ Shoulder armor pauldrons & twin evolution horns
		for _, side in ipairs({ -1, 1 }) do
			local tag = if side > 0 then "R" else "L"
			makePart(
				model,
				`EvolutionArmorPlate_{tag}`,
				Vector3.new(0.38 * scale, 0.42 * scale, 0.68 * scale),
				originCF
					* CFrame.new(side * 0.92 * scale, 0.96 * scale, 0)
					* CFrame.Angles(0, 0, math.rad(-side * 16)),
				crownCol,
				Enum.Material.Metal
			)
			makePart(
				model,
				`EvolutionHorn_{tag}`,
				Vector3.new(0.18 * scale, 0.62 * scale, 0.18 * scale),
				originCF
					* CFrame.new(side * 0.56 * scale, 1.98 * scale, -0.32 * scale)
					* CFrame.Angles(math.rad(-22), 0, math.rad(-side * 24)),
				if stage >= 3 then Color3.fromRGB(255, 224, 112) else accent,
				Enum.Material.Metal
			)
		end
		-- Stage 3 (Mk.III): Regal sweeping wing crests, chest medallion & orbital power shards!
		if stage >= 3 then
			for _, side in ipairs({ -1, 1 }) do
				local tag = if side > 0 then "R" else "L"
				makePart(
					model,
					`EvolutionWingCrest_{tag}`,
					Vector3.new(1.18 * scale, 0.86 * scale, 0.18 * scale),
					originCF
						* CFrame.new(side * 1.48 * scale, 1.24 * scale, 0.46 * scale)
						* CFrame.Angles(0, math.rad(side * 20), math.rad(side * 18)),
					rarityColor,
					Enum.Material.SmoothPlastic
				)
				makePart(
					model,
					`EvolutionOrbitalShard_{tag}`,
					Vector3.new(0.28 * scale, 0.48 * scale, 0.28 * scale),
					originCF
						* CFrame.new(side * 1.72 * scale, 2.08 * scale, 0)
						* CFrame.Angles(math.rad(25), 0, math.rad(side * 30)),
					Color3.fromRGB(255, 218, 86),
					Enum.Material.Metal
				)
			end
			makePart(
				model,
				"EvolutionChestMedallion",
				Vector3.new(0.46 * scale, 0.46 * scale, 0.18 * scale),
				originCF * CFrame.new(0, 0.78 * scale, -0.84 * scale),
				Color3.fromRGB(255, 214, 64),
				Enum.Material.Metal
			)
		end
	end

	-- Soft point light (capped range + BaseBrightness stored for client GPU LOD budget!)
	local light = Instance.new("PointLight")
	light.Name = "AuraLight"
	light.Color = rarityColor
	local baseBright = if rarity then math.min(rarity.GlowIntensity, 2.8) else 1.0
	light.Brightness = baseBright
	light.Range = math.clamp(9 * scale, 8, 20)
	light.Shadows = false
	light:SetAttribute("BaseBrightness", baseBright)
	light.Parent = root

	-- v3.0.0-rc3.1 + rc5: Apply handcrafted flagship redesign (10) + unique individual identity (all 100/100!)
	applyFlagshipRedesign(model, def.Id, originCF, scale, primary, secondary, accent)
	applyAll100IndividualIdentity(
		model,
		def.Id,
		originCF,
		scale,
		if rarity then rarity.Order else 1,
		primary,
		secondary,
		accent
	)

	-- Lightweight sparkle emitter (BaseRate stored for client LOW/MEDIUM/HIGH scaling!)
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
	local baseRate = if variant ~= "Normal" then 14 elseif rarity and rarity.Order >= 5 then 12 else 5
	emitter.Rate = baseRate
	emitter:SetAttribute("BaseRate", baseRate)
	emitter.Speed = NumberRange.new(1.2, 3.0)
	emitter.SpreadAngle = Vector2.new(35, 35)
	emitter.Parent = root

	-- Clean uncluttered BillboardGui overhead tag (v3.0.0-rc3.1: tighter radius reduces distant text soup!)
	if options.ShowBillboard ~= false then
		local bb = Instance.new("BillboardGui")
		bb.Name = "InfoTag"
		bb.Size = UDim2.fromOffset(156, 46)
		bb.StudsOffset = Vector3.new(0, 2.75 * scale, 0)
		bb.AlwaysOnTop = false
		bb.MaxDistance = 44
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
		local stars = string.rep("★", math.clamp(if rarity then rarity.Order else 1, 1, 6))
		subLbl.Text = if options.ShowIncomeText
			then `{stars} {rName} • {options.ShowIncomeText}`
			else `{stars} {rName} • +{def.BaseIncome}/s`
		subLbl.TextColor3 = rarityColor
		subLbl.TextStrokeTransparency = 0.25
		subLbl.TextStrokeColor3 = Color3.fromRGB(8, 12, 22)
		subLbl.Parent = bb
	end

	return model
end

local HEADGEAR_FAMILIES: { string } = {
	"curved_horns",
	"sprout_bud",
	"crystal_tiara",
	"sun_disc",
	"feather_plume",
	"antenna_orbs",
	"winged_ears",
	"knight_crest",
}

local COLLAR_FAMILIES: { string } = {
	"fluffy_mane",
	"bell_scarf",
	"armor_plates",
	"pearl_necklace",
	"leaf_cape",
	"snow_cap",
	"astral_beads",
	"cream_rosette",
}

local BACK_FAMILIES: { string } = {
	"triple_tail",
	"double_wings",
	"ribbon_fin",
	"float_mittens",
	"blossom_tail",
	"crystal_spines",
	"bubble_halo",
	"scallop_frill",
}

local EYE_MOOD_FAMILIES: { string } = {
	"cheerful",
	"heroic",
	"dreamy",
	"playful",
	"noble",
	"guardian",
	"cozy",
	"mystic",
	"starstruck",
	"wise",
}

export type SpeciesIdentity = {
	Headgear: string,
	Collar: string,
	BackTail: string,
	EyeMood: string,
	HeadgearIdx: number,
	CollarIdx: number,
	BackTailIdx: number,
	EyeMoodIdx: number,
	Tier: string,
	Signature: string,
}

local function fnv1a32(str: string): number
	local h = 2166136261
	for i = 1, #str do
		h = bit32.bxor(h, string.byte(str, i))
		h = (h * 16777619) % 4294967296
	end
	return h
end

local cachedIdentities: { [string]: SpeciesIdentity }? = nil

local function buildIdentityTable(): { [string]: SpeciesIdentity }
	if cachedIdentities then
		return cachedIdentities
	end
	local map: { [string]: SpeciesIdentity } = {}
	local usedRecipes: { [string]: boolean } = {}
	local allList = table.clone(Creatures.GetAll())
	table.sort(allList, function(a, b)
		return a.Id < b.Id
	end)
	for _, def in ipairs(allList) do
		local h = fnv1a32(def.Id)
		local hg = (h % 8) + 1
		local col = (math.floor(h / 8) % 8) + 1
		local bk = (math.floor(h / 64) % 8) + 1
		local md = (math.floor(h / 512) % 10) + 1
		local step = 0
		local key = `{def.BodyShape}|{hg}|{col}|{bk}|{md}`
		while usedRecipes[key] do
			step += 1
			hg = (hg % 8) + 1
			col = ((col + (step % 3) - 1) % 8) + 1
			bk = ((bk + math.floor(step / 3) - 1) % 8) + 1
			md = (md % 10) + 1
			key = `{def.BodyShape}|{hg}|{col}|{bk}|{md}`
		end
		usedRecipes[key] = true
		local tier = if FLAGSHIP_SET[def.Id] then "Flagship_rc5" else "Individual_rc5"
		map[def.Id] = {
			Headgear = HEADGEAR_FAMILIES[hg],
			Collar = COLLAR_FAMILIES[col],
			BackTail = BACK_FAMILIES[bk],
			EyeMood = EYE_MOOD_FAMILIES[md],
			HeadgearIdx = hg,
			CollarIdx = col,
			BackTailIdx = bk,
			EyeMoodIdx = md,
			Tier = tier,
			Signature = `{def.BodyShape}:{HEADGEAR_FAMILIES[hg]}+{COLLAR_FAMILIES[col]}+{BACK_FAMILIES[bk]}@{EYE_MOOD_FAMILIES[md]}`,
		}
	end
	cachedIdentities = map
	return map
end

--- v3.0.0-rc5: Individual non-recolor silhouette, expression & rarity crafting for ALL remaining 90 species
--- (plus mood accent & VisualTier tags on the 10 flagships -> 100/100 unique visual identities!).
--- Lean part budget (4-7 anchored, massless, CanTouch=false parts) keeps BulkMoveTo silky on GT 1030 & mobile.
applyAll100IndividualIdentity = function(
	model: Model,
	speciesId: string,
	originCF: CFrame,
	scale: number,
	rarityOrder: number,
	primary: Color3,
	secondary: Color3,
	accent: Color3
)
	local idMap = buildIdentityTable()
	local ident = idMap[speciesId]
	if not ident then
		return
	end
	model:SetAttribute("VisualTier", ident.Tier)
	model:SetAttribute("EyeMood", ident.EyeMood)
	model:SetAttribute("IdentitySignature", ident.Signature)
	model:SetAttribute("RedesignVersion", "rc5")

	local gold = Color3.fromRGB(248, 206, 72)
	local cream = Color3.fromRGB(248, 242, 224)
	local blush = Color3.fromRGB(255, 148, 178)
	local snow = Color3.fromRGB(240, 248, 255)
	local darkInk = Color3.fromRGB(22, 28, 46)

	-- Add crisp expressive facial mood ornament on ALL 100 species (flagship + 90 others!)
	local md = ident.EyeMoodIdx
	if md == 2 or md == 6 then
		-- Heroic / guardian sculpted angled brows
		for _, s in ipairs({ -1, 1 }) do
			local tag = if s > 0 then "R" else "L"
			makePart(
				model,
				`MoodBrow_{tag}`,
				Vector3.new(0.28, 0.08, 0.10) * scale,
				originCF
					* CFrame.new(s * 0.34 * scale, 1.38 * scale, -0.94 * scale)
					* CFrame.Angles(0, 0, math.rad(s * 16)),
				secondary,
				Enum.Material.SmoothPlastic
			)
		end
	elseif md == 3 then
		-- Dreamy soft eyelids
		for _, s in ipairs({ -1, 1 }) do
			local tag = if s > 0 then "R" else "L"
			makePart(
				model,
				`MoodLid_{tag}`,
				Vector3.new(0.32, 0.10, 0.12) * scale,
				originCF * CFrame.new(s * 0.34 * scale, 1.30 * scale, -0.96 * scale),
				primary,
				Enum.Material.SmoothPlastic,
				Enum.PartType.Ball
			)
		end
	elseif md == 8 then
		-- Mystic forehead third-eye jewel
		makePart(
			model,
			"MoodThirdEye",
			Vector3.new(0.22, 0.28, 0.14) * scale,
			originCF * CFrame.new(0, 1.56 * scale, -0.92 * scale),
			accent,
			Enum.Material.Metal,
			Enum.PartType.Ball
		)
	elseif md == 10 then
		-- Wise golden brow crest / spectacles accent
		makePart(
			model,
			"MoodSpectacleBridge",
			Vector3.new(0.76, 0.08, 0.10) * scale,
			originCF * CFrame.new(0, 1.24 * scale, -0.98 * scale),
			gold,
			Enum.Material.Metal
		)
	end

	-- The 10 flagship species already have dedicated handcrafted multi-part silhouettes!
	if FLAGSHIP_SET[speciesId] then
		return
	end

	local function ball(name: string, size: Vector3, cf: CFrame, col: Color3, mat: Enum.Material?)
		makePart(
			model,
			name,
			size * scale,
			originCF * cf,
			col,
			mat or Enum.Material.SmoothPlastic,
			Enum.PartType.Ball
		)
	end

	-- Rosy animated cheeks for instant charm on all 90 species
	ball(
		"IdentityBlush_L",
		Vector3.new(0.22, 0.12, 0.12),
		CFrame.new(-0.52 * scale, 0.96 * scale, -0.92 * scale),
		blush
	)
	ball(
		"IdentityBlush_R",
		Vector3.new(0.22, 0.12, 0.12),
		CFrame.new(0.52 * scale, 0.96 * scale, -0.92 * scale),
		blush
	)

	-- 1. Headgear / Horn / Crown family (1-2 parts)
	local hg = ident.HeadgearIdx
	if hg == 1 then
		ball(
			"IdentityHorn_L",
			Vector3.new(0.22, 0.62, 0.22),
			CFrame.new(-0.44 * scale, 1.92 * scale, -0.32 * scale)
				* CFrame.Angles(math.rad(-22), 0, math.rad(24)),
			cream
		)
		ball(
			"IdentityHorn_R",
			Vector3.new(0.22, 0.62, 0.22),
			CFrame.new(0.44 * scale, 1.92 * scale, -0.32 * scale)
				* CFrame.Angles(math.rad(-22), 0, math.rad(-24)),
			cream
		)
	elseif hg == 2 then
		ball(
			"IdentitySprout_L",
			Vector3.new(0.40, 0.16, 0.24),
			CFrame.new(-0.20 * scale, 1.88 * scale, -0.22 * scale) * CFrame.Angles(0, 0, math.rad(-24)),
			accent,
			Enum.Material.LeafyGrass
		)
		ball(
			"IdentitySprout_R",
			Vector3.new(0.40, 0.16, 0.24),
			CFrame.new(0.20 * scale, 1.88 * scale, -0.22 * scale) * CFrame.Angles(0, 0, math.rad(24)),
			accent,
			Enum.Material.LeafyGrass
		)
	elseif hg == 3 then
		ball(
			"IdentityTiara",
			Vector3.new(0.58, 0.56, 0.24),
			CFrame.new(0, 1.96 * scale, -0.46 * scale),
			snow,
			Enum.Material.Ice
		)
	elseif hg == 4 then
		makePart(
			model,
			"IdentitySunDisc",
			Vector3.new(0.12, 0.72, 0.72) * scale,
			originCF * CFrame.new(0, 2.02 * scale, -0.10 * scale) * CFrame.Angles(0, math.rad(90), 0),
			gold,
			Enum.Material.Metal,
			Enum.PartType.Cylinder
		)
	elseif hg == 5 then
		ball(
			"IdentityPlume",
			Vector3.new(0.28, 0.74, 0.52),
			CFrame.new(0, 2.04 * scale, 0.06 * scale),
			accent
		)
	elseif hg == 6 then
		ball(
			"IdentityAntOrb_L",
			Vector3.new(0.22, 0.22, 0.22),
			CFrame.new(-0.42 * scale, 1.96 * scale, -0.68 * scale),
			accent
		)
		ball(
			"IdentityAntOrb_R",
			Vector3.new(0.22, 0.22, 0.22),
			CFrame.new(0.42 * scale, 1.96 * scale, -0.68 * scale),
			accent
		)
	elseif hg == 7 then
		ball(
			"IdentityWingEar_L",
			Vector3.new(0.58, 0.20, 0.34),
			CFrame.new(-0.78 * scale, 1.62 * scale, -0.18 * scale) * CFrame.Angles(0, 0, math.rad(-26)),
			accent
		)
		ball(
			"IdentityWingEar_R",
			Vector3.new(0.58, 0.20, 0.34),
			CFrame.new(0.78 * scale, 1.62 * scale, -0.18 * scale) * CFrame.Angles(0, 0, math.rad(26)),
			accent
		)
	else
		makePart(
			model,
			"IdentityKnightCrest",
			Vector3.new(0.20, 0.52, 0.76) * scale,
			originCF * CFrame.new(0, 1.96 * scale, -0.18 * scale),
			gold,
			Enum.Material.Metal
		)
	end

	-- 2. Collar / Mane / Scarf / Armor family (1-2 parts)
	local col = ident.CollarIdx
	if col == 1 then
		ball("IdentityMane", Vector3.new(1.52, 0.72, 1.06), CFrame.new(0, 0.88 * scale, -0.36 * scale), cream)
	elseif col == 2 then
		ball(
			"IdentityScarf",
			Vector3.new(1.26, 0.32, 1.08),
			CFrame.new(0, 0.64 * scale, -0.44 * scale),
			accent
		)
		ball(
			"IdentityBell",
			Vector3.new(0.28, 0.28, 0.28),
			CFrame.new(0, 0.54 * scale, -0.98 * scale),
			gold,
			Enum.Material.Metal
		)
	elseif col == 3 then
		makePart(
			model,
			"IdentityPauldron_L",
			Vector3.new(0.36, 0.28, 0.58) * scale,
			originCF
				* CFrame.new(-0.88 * scale, 0.82 * scale, -0.12 * scale)
				* CFrame.Angles(0, 0, math.rad(18)),
			secondary,
			Enum.Material.Metal
		)
		makePart(
			model,
			"IdentityPauldron_R",
			Vector3.new(0.36, 0.28, 0.58) * scale,
			originCF
				* CFrame.new(0.88 * scale, 0.82 * scale, -0.12 * scale)
				* CFrame.Angles(0, 0, math.rad(-18)),
			secondary,
			Enum.Material.Metal
		)
	elseif col == 4 then
		ball(
			"IdentityPearlCollar",
			Vector3.new(1.18, 0.24, 0.96),
			CFrame.new(0, 0.68 * scale, -0.42 * scale),
			snow,
			Enum.Material.Marble
		)
	elseif col == 5 then
		ball(
			"IdentityLeafCape",
			Vector3.new(1.38, 0.24, 1.18),
			CFrame.new(0, 1.08 * scale, 0.48 * scale) * CFrame.Angles(math.rad(18), 0, 0),
			accent,
			Enum.Material.LeafyGrass
		)
	elseif col == 6 then
		ball(
			"IdentitySnowMantle",
			Vector3.new(1.36, 0.42, 1.12),
			CFrame.new(0, 1.14 * scale, 0.10 * scale),
			snow,
			Enum.Material.Snow
		)
	elseif col == 7 then
		ball(
			"IdentityOrbBead_L",
			Vector3.new(0.32, 0.32, 0.32),
			CFrame.new(-1.18 * scale, 1.08 * scale, 0),
			accent,
			Enum.Material.Metal
		)
		ball(
			"IdentityOrbBead_R",
			Vector3.new(0.32, 0.32, 0.32),
			CFrame.new(1.18 * scale, 1.08 * scale, 0),
			accent,
			Enum.Material.Metal
		)
	else
		ball(
			"IdentityChestRosette",
			Vector3.new(0.68, 0.56, 0.38),
			CFrame.new(0, 0.62 * scale, -0.78 * scale),
			cream
		)
	end

	-- 3. Tail / Wing / Orbit accent (1-2 parts)
	local bk = ident.BackTailIdx
	if bk == 1 then
		ball(
			"IdentityFanTail_L",
			Vector3.new(0.48, 0.72, 0.66),
			CFrame.new(-0.56 * scale, 1.02 * scale, 1.44 * scale),
			accent
		)
		ball(
			"IdentityFanTail_R",
			Vector3.new(0.48, 0.72, 0.66),
			CFrame.new(0.56 * scale, 1.02 * scale, 1.44 * scale),
			primary
		)
	elseif bk == 2 then
		ball(
			"IdentityAccentWing_L",
			Vector3.new(0.96, 0.16, 0.52),
			CFrame.new(-1.26 * scale, 1.18 * scale, 0.22 * scale) * CFrame.Angles(0, 0, math.rad(24)),
			accent
		)
		ball(
			"IdentityAccentWing_R",
			Vector3.new(0.96, 0.16, 0.52),
			CFrame.new(1.26 * scale, 1.18 * scale, 0.22 * scale) * CFrame.Angles(0, 0, math.rad(-24)),
			accent
		)
	elseif bk == 3 then
		ball(
			"IdentityRibbonFin",
			Vector3.new(0.24, 0.96, 0.92),
			CFrame.new(0, 0.88 * scale, 1.48 * scale),
			accent
		)
	elseif bk == 4 then
		ball(
			"IdentityFloatPaw_L",
			Vector3.new(0.42, 0.38, 0.42),
			CFrame.new(-1.24 * scale, 0.44 * scale, -0.34 * scale),
			secondary
		)
		ball(
			"IdentityFloatPaw_R",
			Vector3.new(0.42, 0.38, 0.42),
			CFrame.new(1.24 * scale, 0.44 * scale, -0.34 * scale),
			secondary
		)
	elseif bk == 5 then
		ball(
			"IdentityTailBloom",
			Vector3.new(0.54, 0.54, 0.54),
			CFrame.new(0, 0.98 * scale, 1.62 * scale),
			blush
		)
	elseif bk == 6 then
		ball(
			"IdentityCrystalSpine",
			Vector3.new(0.26, 0.62, 0.92),
			CFrame.new(0, 1.54 * scale, 0.28 * scale),
			accent,
			Enum.Material.Ice
		)
	elseif bk == 7 then
		ball(
			"IdentityBubble_A",
			Vector3.new(0.28, 0.28, 0.28),
			CFrame.new(0.58 * scale, 1.98 * scale, 0.22 * scale),
			snow
		)
	else
		ball(
			"IdentityTailFrill",
			Vector3.new(0.92, 0.28, 0.64),
			CFrame.new(0, 0.46 * scale, 1.18 * scale),
			secondary
		)
	end

	-- 4. High-rarity sculpted shoulder star-gems (Divine / Secret / Celestial / Transcendent — zero Neon bloat!)
	if rarityOrder >= 7 then
		ball(
			"RarityStarGem_L",
			Vector3.new(0.28, 0.42, 0.28),
			CFrame.new(-1.38 * scale, 1.86 * scale, 0),
			gold,
			Enum.Material.Metal
		)
		ball(
			"RarityStarGem_R",
			Vector3.new(0.28, 0.42, 0.28),
			CFrame.new(1.38 * scale, 1.86 * scale, 0),
			gold,
			Enum.Material.Metal
		)
	elseif rarityOrder == 5 or rarityOrder == 6 then
		ball(
			"RarityNoseCrest",
			Vector3.new(0.20, 0.14, 0.14),
			CFrame.new(0, 1.02 * scale, -1.18 * scale),
			darkInk
		)
	end
end

--- v3.0.0-rc3.1: Returns the ordered list of the first 10 redesigned flagship creature species IDs.
function CreatureModelBuilder.GetFlagshipSpeciesIds(): { string }
	return table.clone(FLAGSHIP_ORDER)
end

--- v3.0.0-rc3.1: Returns true when `speciesId` includes the bespoke rc3.1 flagship redesign.
function CreatureModelBuilder.IsFlagshipRedesigned(speciesId: string): boolean
	return FLAGSHIP_SET[speciesId] == true
end

--- v3.0.0-rc5: Returns total number of individually redesigned creature species (100/100).
function CreatureModelBuilder.GetRedesignedCount(): number
	local idMap = buildIdentityTable()
	local n = 0
	for _ in pairs(idMap) do
		n += 1
	end
	return n
end

--- v3.0.0-rc5: Returns the deterministic unique morphological identity profile for any species.
function CreatureModelBuilder.GetSpeciesIdentity(speciesId: string): SpeciesIdentity?
	return buildIdentityTable()[speciesId]
end

--- v2.3.0-rc1: Returns the visual archetype definition for a creature species ID.
function CreatureModelBuilder.GetArchetype(speciesId: string): ArtPalette.CreatureArchetypeDef
	local def = Creatures.Get(speciesId)
	if not def then
		return ArtPalette.CreatureArchetypes[1]
	end
	local idHash = 0
	for ci = 1, #def.Id do
		idHash = (idHash * 31 + string.byte(def.Id, ci)) % 9973
	end
	return ArtPalette.ResolveArchetypeForShape(def.Shape, def.Rarity, idHash)
end

--- v2.3.0-rc1: Deterministic visual signature string proving unique silhouette traits per species & stage.
function CreatureModelBuilder.GetVisualSignature(speciesId: string, stage: number?): string
	local def = Creatures.Get(speciesId)
	local s = math.clamp(math.floor(stage or 1), 1, 3)
	if not def then
		return `unknown:Companion:T1:H10:V1:S{s}`
	end
	local idHash = 0
	for ci = 1, #def.Id do
		idHash = (idHash * 31 + string.byte(def.Id, ci)) % 9973
	end
	local archetype = ArtPalette.ResolveArchetypeForShape(def.Shape, def.Rarity, idHash)
	local traitStyle = (idHash % 5) + 1
	local hornTilt = ((math.floor(idHash / 5) % 4) + 1) * 10
	local tailVariant = (math.floor(idHash / 100) % 4) + 1
	return `{def.Id}:{archetype.Id}:T{traitStyle}:H{hornTilt}:V{tailVariant}:S{s}`
end

return CreatureModelBuilder
