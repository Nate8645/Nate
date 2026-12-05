--!strict
--[[
	BaseService.luau
	STEAL & SURVIVE 2027 — Personal Player Base Builder, Upgrades, Shields, Vault,
	Expandable Floors (1..3), Themes, Decorations, Trophies, Visitor Bell & Prestige.
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Types = require(Shared:WaitForChild("Types"))
local Upgrades = require(Shared:WaitForChild("Config"):WaitForChild("Upgrades"))
local Creatures = require(Shared:WaitForChild("Config"):WaitForChild("Creatures"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))
local EconomyCalc = require(Shared:WaitForChild("Util"):WaitForChild("EconomyCalc"))
local CreatureModelBuilder = require(Shared:WaitForChild("Procedural"):WaitForChild("CreatureModelBuilder"))

local DataService = require(script.Parent:WaitForChild("DataService"))
local SecurityService = require(script.Parent:WaitForChild("SecurityService"))
local WorldBuilder = require(script.Parent:WaitForChild("WorldBuilder"))
local AnalyticsWrapper = require(script.Parent:WaitForChild("AnalyticsServiceWrapper"))

export type BaseRuntime = {
	OwnerUserId: number,
	OwnerName: string,
	PlotIndex: number,
	Anchor: WorldBuilder.PlotAnchor,
	Model: Model?,
	ShieldPart: Part?,
	GatePart: Part?,
	VaultFillPart: Part?,
	VaultLabel: TextLabel?,
	SignSubLabel: TextLabel?,
	PedestalFolder: Folder?,
	CreatureModelsFolder: Folder?,
	ShieldEndsAt: number,
	ShieldCooldownEndsAt: number,
	ImmunityEndsAt: number,
	GateUnlockedUntil: number,
	LastBellRingAt: number,
}

export type BaseCallbacks = {
	OnVaultPrompt: ((player: Player, ownerUserId: number) -> ())?,
	OnGateBreachPrompt: ((raider: Player, ownerUserId: number) -> ())?,
	OnCreaturePedestalPrompt: ((player: Player, ownerUserId: number, creatureUid: string) -> ())?,
	OnDepositPrompt: ((player: Player, ownerUserId: number) -> ())?,
	OnVisitorBell: ((visitor: Player, ownerUserId: number) -> ())?,
	OnStateChanged: ((userId: number) -> ())?,
	OnToast: ((userId: number, title: string, body: string, kind: string?) -> ())?,
	OnSound: ((userId: number, soundKey: string) -> ())?,
}

local BaseService = {}

local basesByOwner: { [number]: BaseRuntime } = {}
local ownerByPlot: { [number]: number } = {}
local basesFolder: Folder? = nil
local callbacks: BaseCallbacks = {}
local nowFn: () -> number = os.clock

local function toColor3(rgb: { number }): Color3
	return Color3.fromRGB(rgb[1] or 255, rgb[2] or 255, rgb[3] or 255)
end

local function accentMat(): Enum.Material
	return if Constants.DEFAULT_PULSING_NEON_ENABLED then Enum.Material.Neon else Enum.Material.SmoothPlastic
end

local function translucentMat(): Enum.Material
	return if Constants.VISUAL_STABILITY_MODE then Enum.Material.SmoothPlastic else Enum.Material.Glass
end

local function shieldMat(): Enum.Material
	return if Constants.DEFAULT_PULSING_NEON_ENABLED
		then Enum.Material.ForceField
		else Enum.Material.SmoothPlastic
end

local function makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?,
	canCollide: boolean?,
	transparency: number?,
	shape: Enum.PartType?,
	castShadow: boolean?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Shape = shape or Enum.PartType.Block
	p.Anchored = true
	p.CanCollide = if canCollide ~= nil then canCollide else true
	p.Transparency = transparency or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if castShadow ~= nil then
		p.CastShadow = castShadow
	else
		p.CastShadow = material ~= Enum.Material.Neon and (transparency or 0) < 0.4
	end
	p.Parent = parent
	return p
end

local function makeWedge(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material?
): WedgePart
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Size = size
	w.CFrame = cf
	w.Color = color
	w.Material = material or Enum.Material.Slate
	w.Anchored = true
	w.CanCollide = false
	w.CastShadow = true
	w.TopSurface = Enum.SurfaceType.Smooth
	w.BottomSurface = Enum.SurfaceType.Smooth
	w.Parent = parent
	return w
end

local function listContains(arr: { string }, target: string): boolean
	for _, v in ipairs(arr) do
		if v == target then
			return true
		end
	end
	return false
end

function BaseService.Init(cbs: BaseCallbacks?)
	callbacks = cbs or {}
	local existing = workspace:FindFirstChild("SS27_Bases")
	if existing then
		existing:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "SS27_Bases"
	folder.Parent = workspace
	basesFolder = folder
end

function BaseService.SetClockForTesting(fn: () -> number)
	nowFn = fn
end

function BaseService.ResetForTesting()
	for _, rt in pairs(basesByOwner) do
		if rt.Model then
			rt.Model:Destroy()
		end
	end
	table.clear(basesByOwner)
	table.clear(ownerByPlot)
	nowFn = os.clock
end

function BaseService.GetBase(ownerUserId: number): BaseRuntime?
	return basesByOwner[ownerUserId]
end

function BaseService.GetAllBases(): { [number]: BaseRuntime }
	return basesByOwner
end

function BaseService.IsShieldActive(ownerUserId: number): boolean
	local rt = basesByOwner[ownerUserId]
	if not rt then
		return false
	end
	local now = nowFn()
	return now < rt.ShieldEndsAt or now < rt.ImmunityEndsAt
end

function BaseService.GetShieldRemaining(ownerUserId: number): number
	local rt = basesByOwner[ownerUserId]
	if not rt then
		return 0
	end
	return math.max(0, rt.ShieldEndsAt - nowFn())
end

function BaseService.GetImmunityRemaining(ownerUserId: number): number
	local rt = basesByOwner[ownerUserId]
	if not rt then
		return 0
	end
	return math.max(0, rt.ImmunityEndsAt - nowFn())
end

function BaseService.GetShieldCooldownRemaining(ownerUserId: number): number
	local rt = basesByOwner[ownerUserId]
	if not rt then
		return 0
	end
	return math.max(0, rt.ShieldCooldownEndsAt - nowFn())
end

function BaseService.GrantImmunity(ownerUserId: number, durationSeconds: number)
	local rt = basesByOwner[ownerUserId]
	if not rt then
		return
	end
	local targetEnd = nowFn() + math.max(0, durationSeconds)
	if targetEnd > rt.ImmunityEndsAt then
		rt.ImmunityEndsAt = targetEnd
	end
	BaseService.UpdateShieldVisual(rt)
end

function BaseService.OpenGateTemporarily(ownerUserId: number, durationSeconds: number)
	local rt = basesByOwner[ownerUserId]
	if not rt then
		return
	end
	rt.GateUnlockedUntil = math.max(rt.GateUnlockedUntil, nowFn() + durationSeconds)
	BaseService.UpdateShieldVisual(rt)
end

function BaseService.IsGateBreached(ownerUserId: number): boolean
	local rt = basesByOwner[ownerUserId]
	if not rt then
		return false
	end
	return nowFn() < rt.GateUnlockedUntil
end

local function computePedestalOffset(slotIndex: number): (number, Vector3)
	-- 4 slots per floor: Floor 1 (1..4), Floor 2 (5..8), Floor 3 (9..12)
	local floorIdx = math.floor((slotIndex - 1) / 4) + 1
	local localIdx = ((slotIndex - 1) % 4) + 1
	-- FloorSlab_f spans local Y [fy, fy+1.0]; Pedestal (height=1.4) rests cleanly on slabTop -> center at fy+1.70
	local y = (floorIdx - 1) * Constants.FLOOR_HEIGHT + 1.70
	local positions = {
		Vector3.new(-13, y, -4),
		Vector3.new(13, y, -4),
		Vector3.new(-13, y, 10),
		Vector3.new(13, y, 10),
	}
	return floorIdx, positions[localIdx]
end

local function getThemeColors(data: Types.PlayerProfileData): (Color3, Color3, Color3, Color3)
	local theme = Upgrades.Themes[data.Cosmetics.ActiveTheme] or Upgrades.Themes.neon_cyber
	return toColor3(theme.FloorColor),
		toColor3(theme.WallColor),
		toColor3(theme.NeonColor),
		toColor3(theme.SecondaryNeon)
end

function BaseService.UpdateShieldVisual(rt: BaseRuntime)
	local now = nowFn()
	local active = now < rt.ShieldEndsAt or now < rt.ImmunityEndsAt
	local isImmunity = now < rt.ImmunityEndsAt and now >= rt.ShieldEndsAt
	local shield = rt.ShieldPart
	if shield then
		local activeTrans = if Constants.DEFAULT_PULSING_NEON_ENABLED then 0.68 else 0.90
		shield.Transparency = if active then activeTrans else 1.0
		shield.CanCollide = false -- Owners pass freely; RaidService enforces hard pushback & server validation
		if active then
			local data = DataService.GetData(rt.OwnerUserId)
			if data and data.Cosmetics.ActiveShieldSkin == "aurora_prism" then
				shield.Color = Color3.fromRGB(168, 128, 255)
			elseif isImmunity then
				shield.Color = Color3.fromRGB(72, 245, 168)
			elseif (rt.ShieldEndsAt - now) < 8 then
				shield.Color = Color3.fromRGB(255, 188, 48) -- Low-shield warning amber!
			else
				shield.Color = Color3.fromRGB(54, 224, 255)
			end
		end
	end

	local gate = rt.GatePart
	if gate then
		local breached = now < rt.GateUnlockedUntil
		gate.Transparency = if breached then 0.88 else 0.25
		gate.Color = if breached then Color3.fromRGB(255, 68, 96) else Color3.fromRGB(48, 218, 255)
	end

	if rt.SignSubLabel then
		local data = DataService.GetData(rt.OwnerUserId)
		local pTag = if data and data.Prestige > 0 then `★P{data.Prestige} • ` else ""
		if active then
			local rem = math.ceil(math.max(rt.ShieldEndsAt - now, rt.ImmunityEndsAt - now))
			rt.SignSubLabel.Text = `{pTag}SHIELDED ({rem}s)`
			rt.SignSubLabel.TextColor3 = Color3.fromRGB(82, 248, 178)
		else
			rt.SignSubLabel.Text = `{pTag}OPEN — Gate Lv.{if data then data.Upgrades.GateLevel else 1}`
			rt.SignSubLabel.TextColor3 = Color3.fromRGB(255, 206, 86)
		end
	end
end

function BaseService.UpdateVaultVisual(ownerUserId: number)
	local rt = basesByOwner[ownerUserId]
	local data = DataService.GetData(ownerUserId)
	if not rt or not data then
		return
	end
	local cap = math.max(1, EconomyCalc.ComputeVaultCapacity(data))
	local ratio = math.clamp(data.VaultEnergy / cap, 0, 1)
	if rt.VaultFillPart then
		local maxH = 7.5
		local h = math.max(0.25, maxH * ratio)
		rt.VaultFillPart.Size = Vector3.new(4.2, h, 4.2)
		local baseCF = rt.Anchor.CFrame * CFrame.new(0, 2.25 + h * 0.5, 17)
		rt.VaultFillPart.CFrame = baseCF
		rt.VaultFillPart.Color = if ratio > 0.85
			then Color3.fromRGB(255, 212, 58)
			else Color3.fromRGB(56, 238, 168)
	end
	if rt.VaultLabel then
		rt.VaultLabel.Text =
			`VAULT: {MathUtil.FormatCompact(data.VaultEnergy)} / {MathUtil.FormatCompact(cap)}`
	end
end

function BaseService.RefreshDeployedCreatures(ownerUserId: number)
	local rt = basesByOwner[ownerUserId]
	local data = DataService.GetData(ownerUserId)
	if not rt or not data or not rt.CreatureModelsFolder then
		return
	end

	-- v3.0.0-rc2: Diff existing pedestal models by CreatureUid + visual DeployKey
	-- instead of ClearAllChildren()! Avoids destroying/recreating hundreds of Parts
	-- and prevents replication spikes / animation resets on lock or single-slot edits.
	local existingByUid: { [string]: Model } = {}
	for _, child in ipairs(rt.CreatureModelsFolder:GetChildren()) do
		if child:IsA("Model") then
			local uid = child:GetAttribute("CreatureUid")
			if type(uid) == "string" and not existingByUid[uid] then
				existingByUid[uid] = child
			else
				child:Destroy()
			end
		else
			child:Destroy()
		end
	end

	local keptUids: { [string]: boolean } = {}
	for _, inst in ipairs(data.Creatures) do
		if inst.SlotIndex ~= nil then
			local _, offset = computePedestalOffset(inst.SlotIndex)
			local worldCF = rt.Anchor.CFrame * CFrame.new(offset + Vector3.new(0, 3.4, 0))
			local perSec = EconomyCalc.GetCreatureSingleIncome(inst)
			local lockIcon = if inst.Locked then "🔒 " else ""
			local incomeText = `{lockIcon}+{MathUtil.FormatCompact(perSec)}/s`
			local deployKey =
				`{inst.SpeciesId}:{inst.Stage}:{inst.Variant}:{inst.SkinId or ""}:{inst.SlotIndex}`

			local reused = existingByUid[inst.Uid]
			if reused and reused:GetAttribute("DeployKey") == deployKey then
				keptUids[inst.Uid] = true
				reused:SetAttribute("Locked", inst.Locked)
				if reused.PrimaryPart then
					local prompt = reused.PrimaryPart:FindFirstChild("PedestalCreaturePrompt")
					if prompt and prompt:IsA("ProximityPrompt") then
						prompt.ActionText = if inst.Locked then "Locked (Inspect)" else "Manage / Echo-Raid"
					end
					local infoTag = reused.PrimaryPart:FindFirstChild("InfoTag")
					if infoTag then
						local sub = infoTag:FindFirstChild("SubLabel")
						if sub and sub:IsA("TextLabel") then
							local prevBase = reused:GetAttribute("SubLabelPrefix")
							if type(prevBase) == "string" then
								sub.Text = `{prevBase} • {incomeText}`
							end
						end
					end
				end
				continue
			end

			if reused then
				reused:Destroy()
				existingByUid[inst.Uid] = nil
			end

			local model = CreatureModelBuilder.Build(inst.SpeciesId, worldCF, {
				Stage = inst.Stage,
				Variant = inst.Variant,
				SkinId = inst.SkinId,
				ShowBillboard = true,
				ShowIncomeText = incomeText,
			})
			model:SetAttribute("CreatureUid", inst.Uid)
			model:SetAttribute("OwnerUserId", ownerUserId)
			model:SetAttribute("Locked", inst.Locked)
			model:SetAttribute("DeployKey", deployKey)
			model:SetAttribute("WanderRadius", 0)
			model:SetAttribute("AnchorPos", worldCF.Position)
			if model.PrimaryPart then
				local infoTag = model.PrimaryPart:FindFirstChild("InfoTag")
				local sub = if infoTag then infoTag:FindFirstChild("SubLabel") else nil
				if sub and sub:IsA("TextLabel") then
					local splitIdx = string.find(sub.Text, " • ", 1, true)
					if splitIdx then
						model:SetAttribute("SubLabelPrefix", string.sub(sub.Text, 1, splitIdx - 1))
					end
				end
			end
			CollectionService:AddTag(model, Constants.TAG_BASE_CREATURE)
			model.Parent = rt.CreatureModelsFolder
			keptUids[inst.Uid] = true

			if model.PrimaryPart then
				local speciesDef = Creatures.Get(inst.SpeciesId)
				local displayName = if speciesDef then speciesDef.Name else inst.SpeciesId
				local prompt = Instance.new("ProximityPrompt")
				prompt.Name = "PedestalCreaturePrompt"
				prompt.ActionText = if inst.Locked then "Locked (Inspect)" else "Manage / Echo-Raid"
				prompt.ObjectText = displayName
				prompt.HoldDuration = 0.8
				prompt.MaxActivationDistance = 11
				prompt.Parent = model.PrimaryPart
				local capturedUid = inst.Uid
				prompt.Triggered:Connect(function(triggerPlayer: Player)
					if callbacks.OnCreaturePedestalPrompt then
						callbacks.OnCreaturePedestalPrompt(triggerPlayer, ownerUserId, capturedUid)
					end
				end)
			end
		end
	end

	for uid, oldModel in pairs(existingByUid) do
		if not keptUids[uid] then
			oldModel:Destroy()
		end
	end
end

function BaseService.RebuildBaseVisual(ownerUserId: number)
	local rt = basesByOwner[ownerUserId]
	local data = DataService.GetData(ownerUserId)
	if not rt or not data then
		return
	end

	if rt.Model then
		rt.Model:Destroy()
	end

	local floorCol, wallCol, neonCol, neon2Col = getThemeColors(data)
	local anchorCF = rt.Anchor.CFrame
	local numFloors = math.clamp(data.Upgrades.FloorLevel, 1, Constants.MAX_FLOORS)
	local maxSlots = EconomyCalc.ComputeMaxSlots(data)

	local model = Instance.new("Model")
	model.Name = `Base_Plot{rt.PlotIndex}_{ownerUserId}`
	model:SetAttribute("OwnerUserId", ownerUserId)
	model:SetAttribute("PlotIndex", rt.PlotIndex)
	model:SetAttribute("ArchitectureStyle", "VillaPremium_rc5")
	-- v3.0.0-rc5: Unique heraldic villa accent color per plot (1..8) for instant home recognition!
	local PLOT_HERALDIC_COLORS: { Color3 } = {
		Color3.fromRGB(52, 168, 226), -- Plot 1: Cerulean
		Color3.fromRGB(228, 92, 118), -- Plot 2: Rose Coral
		Color3.fromRGB(58, 186, 118), -- Plot 3: Emerald
		Color3.fromRGB(242, 178, 56), -- Plot 4: Amber Gold
		Color3.fromRGB(154, 102, 224), -- Plot 5: Royal Amethyst
		Color3.fromRGB(48, 198, 188), -- Plot 6: Turquoise
		Color3.fromRGB(224, 116, 68), -- Plot 7: Terracotta
		Color3.fromRGB(72, 124, 218), -- Plot 8: Sapphire
	}
	local plotHouseCol = PLOT_HERALDIC_COLORS[((rt.PlotIndex - 1) % #PLOT_HERALDIC_COLORS) + 1]
	model:SetAttribute("PlotHeraldicIndex", rt.PlotIndex)
	-- Keep assigned player base geometry persistent even if a creator re-enables Workspace.StreamingEnabled
	pcall(function()
		(model :: any).ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	end)
	if basesFolder then
		model.Parent = basesFolder
	end
	rt.Model = model

	-- v3.0.0-rc3.1: Warm sunlit sanctuary palette accents (harmonizes with owner's equipped BaseTheme!)
	local roofSlateCol = Color3.fromRGB(48, 86, 126)
	local brassGoldCol = Color3.fromRGB(228, 184, 78)
	local warmWoodCol = Color3.fromRGB(168, 118, 72)
	local wainscotCol = Color3.fromRGB(224, 216, 200)
	local lanternGlobeCol = Color3.fromRGB(255, 236, 178)
	local foliageCol = Color3.fromRGB(68, 168, 92)
	local blossomCol = Color3.fromRGB(252, 152, 184)

	-- Build floors resting cleanly ON TOP of PlotPad (anchorY=0.50 -> FloorSlab_1 spans world [0.50, 1.50]!)
	for f = 1, numFloors do
		local fy = (f - 1) * Constants.FLOOR_HEIGHT
		local slabTop = fy + 1.0
		local w = Constants.PLOT_SIZE_X - (f - 1) * 4
		local d = Constants.PLOT_SIZE_Z - (f - 1) * 4

		makePart(
			model,
			`FloorSlab_{f}`,
			Vector3.new(w, 1.0, d),
			anchorCF * CFrame.new(0, fy + 0.5, 0),
			floorCol,
			Enum.Material.Marble,
			true,
			0,
			Enum.PartType.Block,
			f > 1
		)
		-- 4 strictly exterior perimeter edge trims (ZERO corner overlap, ZERO top-face overlap!)
		makePart(
			model,
			`TrimFront_{f}`,
			Vector3.new(w, 0.45, 0.42),
			anchorCF * CFrame.new(0, fy + 0.52, -(d * 0.5 + 0.21)),
			neonCol,
			accentMat(),
			false,
			0,
			Enum.PartType.Block,
			false
		)
		makePart(
			model,
			`TrimBack_{f}`,
			Vector3.new(w, 0.45, 0.42),
			anchorCF * CFrame.new(0, fy + 0.52, d * 0.5 + 0.21),
			neon2Col,
			accentMat(),
			false,
			0,
			Enum.PartType.Block,
			false
		)
		makePart(
			model,
			`TrimLeft_{f}`,
			Vector3.new(0.42, 0.45, d),
			anchorCF * CFrame.new(-(w * 0.5 + 0.21), fy + 0.52, 0),
			neonCol,
			accentMat(),
			false,
			0,
			Enum.PartType.Block,
			false
		)
		makePart(
			model,
			`TrimRight_{f}`,
			Vector3.new(0.42, 0.45, d),
			anchorCF * CFrame.new(w * 0.5 + 0.21, fy + 0.52, 0),
			neonCol,
			accentMat(),
			false,
			0,
			Enum.PartType.Block,
			false
		)

		-- Corner carved marble columns resting cleanly ON TOP of FloorSlab_f (bottom = slabTop)
		local pillarH = Constants.FLOOR_HEIGHT * 0.72
		for _, sx in ipairs({ -1, 1 }) do
			for _, sz in ipairs({ -1, 1 }) do
				local px = sx * (w * 0.5 - 1.4)
				local pz = sz * (d * 0.5 - 1.4)
				makePart(
					model,
					`Pillar_{f}_{sx}_{sz}`,
					Vector3.new(2.4, pillarH, 2.4),
					anchorCF * CFrame.new(px, slabTop + pillarH * 0.5, pz),
					wallCol,
					Enum.Material.Marble
				)
				-- v3.0.0-rc3.1: Sculpted brass capital + warm frosted lantern finial resting strictly atop column
				local capY = slabTop + pillarH + 0.26
				makePart(
					model,
					`BasePillarCap_{f}_{sx}_{sz}`,
					Vector3.new(3.0, 0.52, 3.0),
					anchorCF * CFrame.new(px, capY, pz),
					brassGoldCol,
					Enum.Material.Metal,
					false,
					0,
					Enum.PartType.Block,
					false
				)
				if f == numFloors then
					local globe = makePart(
						model,
						`BasePillarLantern_{f}_{sx}_{sz}`,
						Vector3.new(1.5, 1.5, 1.5),
						anchorCF * CFrame.new(px, capY + 0.26 + 0.75, pz),
						lanternGlobeCol,
						Enum.Material.SmoothPlastic,
						false,
						0,
						Enum.PartType.Ball,
						false
					)
					-- Subtle warm non-neon glow on front entry columns
					if sz < 0 then
						local pl = Instance.new("PointLight")
						pl.Color = Color3.fromRGB(255, 224, 158)
						pl.Brightness = 0.65
						pl.Range = 18
						pl.Shadows = false
						pl.Parent = globe
					end
				end
				makePart(
					model,
					`PillarGlow_{f}_{sx}_{sz}`,
					Vector3.new(0.36, pillarH - 0.8, 0.36),
					anchorCF
						* CFrame.new(sx * (w * 0.5 - 0.02), slabTop + pillarH * 0.5, sz * (d * 0.5 - 0.02)),
					if sz < 0 then neonCol else neon2Col,
					accentMat(),
					false,
					0,
					Enum.PartType.Block,
					false
				)
			end
		end

		-- Solid warm sanctuary back wall (Plaster villa masonry + carved Limestone wainscot + sloped roof awning!)
		makePart(
			model,
			`BackWall_{f}`,
			Vector3.new(w - 5.6, 6.8, 1.2),
			anchorCF * CFrame.new(0, slabTop + 3.4, d * 0.5 - 1.0),
			wallCol,
			Enum.Material.Plaster,
			true,
			0,
			Enum.PartType.Block,
			true
		)
		-- Exterior & interior limestone wainscot band strictly against BackWall_f face (no overlap!)
		makePart(
			model,
			`BackWallPlinth_{f}`,
			Vector3.new(w - 6.0, 1.55, 0.28),
			anchorCF * CFrame.new(0, slabTop + 0.775, d * 0.5 - 1.74),
			wainscotCol,
			Enum.Material.Limestone,
			false,
			0,
			Enum.PartType.Block,
			false
		)
		-- Decorative framed bay windows (recessed sky-tinted panels, SmoothPlastic — zero Neon/Glass!)
		for _, wx in ipairs({ -11.5, 0, 11.5 }) do
			if math.abs(wx) + 3.2 < (w - 6.0) * 0.5 then
				makePart(
					model,
					`BackWindowFrame_{f}_{wx}`,
					Vector3.new(4.8, 2.8, 0.20),
					anchorCF * CFrame.new(wx, slabTop + 4.2, d * 0.5 - 1.70),
					warmWoodCol,
					Enum.Material.WoodPlanks,
					false,
					0,
					Enum.PartType.Block,
					false
				)
				makePart(
					model,
					`BackWindowPane_{f}_{wx}`,
					Vector3.new(4.1, 2.1, 0.12),
					anchorCF * CFrame.new(wx, slabTop + 4.2, d * 0.5 - 1.86),
					Color3.fromRGB(162, 218, 246),
					Enum.Material.SmoothPlastic,
					false,
					0,
					Enum.PartType.Block,
					false
				)
			end
		end
		-- v2.1.0-rc1: Sleek architectural cornice cap resting strictly on top of BackWall_f
		makePart(
			model,
			`BackWallCap_{f}`,
			Vector3.new(w - 5.6, 0.42, 1.45),
			anchorCF * CFrame.new(0, slabTop + 6.8 + 0.21, d * 0.5 - 1.0),
			brassGoldCol,
			Enum.Material.Metal,
			false,
			0,
			Enum.PartType.Block,
			false
		)

		-- v2.3.0-rc1: Visible architectural progression tiers per floor (ZERO overlap, ZERO Neon!)
		if f == numFloors then
			local capTop = slabTop + 6.8 + 0.42
			-- Tier 1+ (every base): Twin corner parapet beacons cleanly resting on BackWallCap top
			for _, side in ipairs({ -1, 1 }) do
				local tag = if side > 0 then "R" else "L"
				makePart(
					model,
					`BaseTierFin_{f}_{tag}`,
					Vector3.new(2.2, 1.4 + f * 0.8, 1.15),
					anchorCF
						* CFrame.new(side * (w * 0.5 - 4.8), capTop + (1.4 + f * 0.8) * 0.5, d * 0.5 - 1.0),
					Color3.fromRGB(44, 54, 84),
					Enum.Material.Metal,
					false,
					0,
					Enum.PartType.Block,
					false
				)
			end
			-- Tier 2+ (Advanced HQ): Central Energy Crest Arch sitting cleanly on BackWallCap
			if f >= 2 then
				makePart(
					model,
					`BaseAdvancedCrest_{f}`,
					Vector3.new(10.4, 1.15, 1.25),
					anchorCF * CFrame.new(0, capTop + 0.575, d * 0.5 - 1.0),
					neonCol,
					Enum.Material.Metal,
					false,
					0,
					Enum.PartType.Block,
					false
				)
			end
			-- Tier 3+ (Citadel HQ): Crowning Sky-Beacon Spire resting cleanly on BaseAdvancedCrest
			if f >= 3 then
				makePart(
					model,
					`BaseCitadelCrown_{f}`,
					Vector3.new(5.6, 1.45, 1.20),
					anchorCF * CFrame.new(0, capTop + 1.15 + 0.725, d * 0.5 - 1.0),
					Color3.fromRGB(246, 198, 68),
					Enum.Material.Metal,
					false,
					0,
					Enum.PartType.Block,
					false
				)
				makePart(
					model,
					`BaseCitadelSpire_{f}`,
					Vector3.new(1.2, 4.2, 1.10),
					anchorCF * CFrame.new(0, capTop + 2.60 + 2.1, d * 0.5 - 1.0),
					neonCol,
					Enum.Material.Metal,
					false,
					0,
					Enum.PartType.Block,
					false
				)
			end
		end

		-- Side solid sanctuary garden walls for floor 1 (low-mid waist wall so interiors stay bright & inviting!)
		if f == 1 then
			makePart(
				model,
				"SideWallL",
				Vector3.new(1.2, 4.4, d - 6.0),
				anchorCF * CFrame.new(-w * 0.5 + 0.8, slabTop + 2.2, 0),
				wallCol,
				Enum.Material.Plaster,
				true,
				0,
				Enum.PartType.Block,
				true
			)
			makePart(
				model,
				"SideWallCapL",
				Vector3.new(1.55, 0.42, d - 6.0),
				anchorCF * CFrame.new(-w * 0.5 + 0.8, slabTop + 4.4 + 0.21, 0),
				wainscotCol,
				Enum.Material.Limestone,
				false,
				0,
				Enum.PartType.Block,
				false
			)
			makePart(
				model,
				"SideWallR",
				Vector3.new(1.2, 4.4, d - 6.0),
				anchorCF * CFrame.new(w * 0.5 - 0.8, slabTop + 2.2, 0),
				wallCol,
				Enum.Material.Plaster,
				true,
				0,
				Enum.PartType.Block,
				true
			)
			makePart(
				model,
				"SideWallCapR",
				Vector3.new(1.55, 0.42, d - 6.0),
				anchorCF * CFrame.new(w * 0.5 - 0.8, slabTop + 4.4 + 0.21, 0),
				wainscotCol,
				Enum.Material.Limestone,
				false,
				0,
				Enum.PartType.Block,
				false
			)
			-- Decorative brass balcony fence rail resting cleanly atop side wall caps
			for _, side in ipairs({ -1, 1 }) do
				local tag = if side > 0 then "R" else "L"
				local sx = side * (w * 0.5 - 0.8)
				for _, pz in ipairs({ -13, 0, 13 }) do
					makePart(
						model,
						`SideWallPost_{tag}_{pz}`,
						Vector3.new(0.65, 1.4, 0.65),
						anchorCF * CFrame.new(sx, slabTop + 4.82 + 0.70, pz),
						brassGoldCol,
						Enum.Material.Metal,
						false,
						0,
						Enum.PartType.Block,
						false
					)
					makePart(
						model,
						`SideWallOrb_{tag}_{pz}`,
						Vector3.new(0.95, 0.95, 0.95),
						anchorCF * CFrame.new(sx, slabTop + 4.82 + 1.4 + 0.475, pz),
						if pz == 0 then blossomCol else lanternGlobeCol,
						Enum.Material.SmoothPlastic,
						false,
						0,
						Enum.PartType.Ball,
						false
					)
				end
			end
			-- Cozy wooden courtyard benches along front-interior perimeter (clear of decorSpots ±19,-18 & pedestals!)
			for _, side in ipairs({ -1, 1 }) do
				local tag = if side > 0 then "R" else "L"
				local bx = side * (w * 0.5 - 3.6)
				local bz = 2.0
				makePart(
					model,
					`VillaBenchSeat_{tag}`,
					Vector3.new(1.8, 0.45, 5.2),
					anchorCF * CFrame.new(bx, slabTop + 1.225, bz),
					warmWoodCol,
					Enum.Material.WoodPlanks,
					true,
					0,
					Enum.PartType.Block,
					false
				)
				for _, lz in ipairs({ -1.8, 1.8 }) do
					makePart(
						model,
						`VillaBenchLeg_{tag}_{lz}`,
						Vector3.new(1.5, 1.0, 0.45),
						anchorCF * CFrame.new(bx, slabTop + 0.50, bz + lz),
						Color3.fromRGB(64, 72, 86),
						Enum.Material.Metal,
						false,
						0,
						Enum.PartType.Block,
						false
					)
				end
			end
			-- Sculpted sanctuary planters flanking entrance arch (strictly outside GateFrame ±7.2 & clear of VisitorBell +10.5!)
			for _, px in ipairs({ -12.8, 14.4 }) do
				local tag = if px > 0 then "R" else "L"
				local pz = -d * 0.5 + 1.8
				makePart(
					model,
					`GatePlanterBox_{tag}`,
					Vector3.new(3.2, 1.6, 2.8),
					anchorCF * CFrame.new(px, slabTop + 0.80, pz),
					wainscotCol,
					Enum.Material.Limestone,
					true,
					0,
					Enum.PartType.Block,
					true
				)
				makePart(
					model,
					`GatePlanterBush_{tag}`,
					Vector3.new(3.0, 2.4, 2.8),
					anchorCF * CFrame.new(px, slabTop + 1.60 + 1.15, pz),
					foliageCol,
					Enum.Material.LeafyGrass,
					false,
					0,
					Enum.PartType.Ball,
					false
				)
				makePart(
					model,
					`GatePlanterBloom_{tag}`,
					Vector3.new(1.0, 1.0, 1.0),
					anchorCF * CFrame.new(px, slabTop + 4.10, pz),
					blossomCol,
					Enum.Material.SmoothPlastic,
					false,
					0,
					Enum.PartType.Ball,
					false
				)
			end
			-- Cozy side lantern tables beside courtyard benches (strictly clear of benches at Z=2.0 ±2.6!)
			for _, side in ipairs({ -1, 1 }) do
				local tag = if side > 0 then "R" else "L"
				local tx = side * (w * 0.5 - 3.6)
				local tz = 6.2
				makePart(
					model,
					`VillaSideTable_{tag}`,
					Vector3.new(1.5, 1.35, 1.5),
					anchorCF * CFrame.new(tx, slabTop + 0.675, tz),
					warmWoodCol,
					Enum.Material.WoodPlanks,
					false,
					0,
					Enum.PartType.Block,
					false
				)
				makePart(
					model,
					`VillaTableLamp_{tag}`,
					Vector3.new(0.92, 0.92, 0.92),
					anchorCF * CFrame.new(tx, slabTop + 1.35 + 0.46, tz),
					lanternGlobeCol,
					Enum.Material.SmoothPlastic,
					false,
					0,
					Enum.PartType.Ball,
					false
				)
			end
			-- Welcoming marble walkway runner stepping stones between gate & deposit pad (strictly non-overlapping, Y=1.0..1.18)
			makePart(
				model,
				"PorchWelcomeStep",
				Vector3.new(11.6, 0.18, 2.2),
				anchorCF * CFrame.new(0, slabTop + 0.09, -d * 0.5 + 4.2),
				wainscotCol,
				Enum.Material.Limestone,
				false,
				0,
				Enum.PartType.Block,
				false
			)
			-- Twin heraldic house-color cloth banners mounted strictly flush against front face of GateFrameL/R
			for _, side in ipairs({ -1, 1 }) do
				local tag = if side > 0 then "R" else "L"
				makePart(
					model,
					`GateBanner_{tag}`,
					Vector3.new(1.35, 4.8, 0.14),
					anchorCF * CFrame.new(side * 7.2, 6.8, -Constants.PLOT_SIZE_Z * 0.5 + 1.4 - 1.18),
					plotHouseCol,
					Enum.Material.Fabric,
					false,
					0,
					Enum.PartType.Block,
					false
				)
			end
			-- Carved wooden trophy gallery credenza resting cleanly along interior back-right wall
			makePart(
				model,
				"TrophyGalleryShelf",
				Vector3.new(10.8, 1.6, 1.8),
				anchorCF * CFrame.new(12.2, slabTop + 0.80, 21.0),
				warmWoodCol,
				Enum.Material.WoodPlanks,
				false,
				0,
				Enum.PartType.Block,
				false
			)
		end

		-- Holo-lift jump pad resting cleanly ON TOP of FloorSlab_f ([slabTop, slabTop + 0.45])
		if f < numFloors then
			local pad = makePart(
				model,
				`JumpPad_{f}`,
				Vector3.new(0.45, 6.5, 6.5),
				anchorCF * CFrame.new(0, slabTop + 0.225, 6) * CFrame.Angles(0, 0, math.rad(90)),
				neon2Col,
				accentMat(),
				true,
				0,
				Enum.PartType.Cylinder,
				false
			)
			local prompt = Instance.new("ProximityPrompt")
			prompt.ActionText = `Ascend to Floor {f + 1}`
			prompt.ObjectText = "Holo-Lift"
			prompt.HoldDuration = 0
			prompt.MaxActivationDistance = 9
			prompt.Parent = pad
			local targetY = f * Constants.FLOOR_HEIGHT + 4.5
			prompt.Triggered:Connect(function(p: Player)
				if p.UserId ~= ownerUserId then
					local ownerData = DataService.GetData(ownerUserId)
					local visitorsOk = ownerData ~= nil and ownerData.Settings.VisitorsAllowed == true
					local allowed = BaseService.IsGateBreached(ownerUserId)
						or (not BaseService.IsShieldActive(ownerUserId) and visitorsOk)
					if not allowed then
						return
					end
				end
				BaseService.SafeTeleportCharacter(p, anchorCF * CFrame.new(0, targetY, -2), 1.5)
			end)
		end

		-- Return Holo-lift pad on upper floors (f >= 2) so players can safely descend floor-by-floor!
		if f > 1 then
			local downPad = makePart(
				model,
				`DescendPad_{f}`,
				Vector3.new(0.45, 5.2, 5.2),
				anchorCF * CFrame.new(0, slabTop + 0.225, -10) * CFrame.Angles(0, 0, math.rad(90)),
				neonCol,
				accentMat(),
				true,
				0,
				Enum.PartType.Cylinder,
				false
			)
			local downPrompt = Instance.new("ProximityPrompt")
			downPrompt.ActionText = `Descend to Floor {f - 1}`
			downPrompt.ObjectText = "Holo-Lift"
			downPrompt.HoldDuration = 0
			downPrompt.MaxActivationDistance = 9
			downPrompt.Parent = downPad
			local lowerY = (f - 2) * Constants.FLOOR_HEIGHT + 4.5
			downPrompt.Triggered:Connect(function(p: Player)
				BaseService.SafeTeleportCharacter(p, anchorCF * CFrame.new(0, lowerY, -2), 1.5)
			end)
		end
	end

	-- Entrance Arch & Security Gate (resting cleanly ON TOP of FloorSlab_1 local Y = 1.0)
	local gateZ = -Constants.PLOT_SIZE_Z * 0.5 + 1.4
	makePart(
		model,
		"GateFrameL",
		Vector3.new(2.2, 11.0, 2.2),
		anchorCF * CFrame.new(-7.2, 6.5, gateZ),
		wallCol,
		Enum.Material.Marble
	)
	makePart(
		model,
		"GateFrameR",
		Vector3.new(2.2, 11.0, 2.2),
		anchorCF * CFrame.new(7.2, 6.5, gateZ),
		wallCol,
		Enum.Material.Marble
	)
	makePart(
		model,
		"GateTopBar",
		Vector3.new(17.5, 2.2, 2.4),
		anchorCF * CFrame.new(0, 13.1, gateZ),
		wallCol,
		Enum.Material.Marble
	)
	makePart(
		model,
		"GateTopNeon",
		Vector3.new(16.6, 0.55, 0.35),
		anchorCF * CFrame.new(0, 13.1, gateZ - 1.38),
		neonCol,
		accentMat(),
		false,
		0,
		Enum.PartType.Block,
		false
	)
	-- v3.0.0-rc3.1: Sloped pitched-roof villa gatehouse gable resting strictly atop GateTopBar (Y = 14.20)!
	-- Sized cleanly below optional Decor_star_arch_Arch (world Y >= 16.75) for zero 3D OBB overlap.
	makeWedge(
		model,
		"GateGableFront",
		Vector3.new(19.2, 1.70, 1.40),
		anchorCF * CFrame.new(0, 14.20 + 0.85, gateZ - 0.70),
		roofSlateCol,
		Enum.Material.Slate
	)
	makeWedge(
		model,
		"GateGableBack",
		Vector3.new(19.2, 1.70, 1.40),
		anchorCF * CFrame.new(0, 14.20 + 0.85, gateZ + 0.70) * CFrame.Angles(0, math.pi, 0),
		roofSlateCol,
		Enum.Material.Slate
	)
	makePart(
		model,
		"GateRidgeBeam",
		Vector3.new(19.6, 0.22, 0.45),
		anchorCF * CFrame.new(0, 15.90 + 0.11, gateZ),
		brassGoldCol,
		Enum.Material.Metal,
		false,
		0,
		Enum.PartType.Block,
		false
	)
	makePart(
		model,
		"GateCrestFinial",
		Vector3.new(1.3, 1.3, 1.3),
		anchorCF * CFrame.new(0, 16.12 + 0.65, gateZ),
		brassGoldCol,
		Enum.Material.Metal,
		false,
		0,
		Enum.PartType.Ball,
		false
	)

	local gate = makePart(
		model,
		"SecurityGate",
		Vector3.new(12.0, 10.6, 0.4),
		anchorCF * CFrame.new(0, 6.4, gateZ),
		neonCol,
		shieldMat(),
		false,
		0.42,
		Enum.PartType.Block,
		false
	)
	rt.GatePart = gate

	local gatePrompt = Instance.new("ProximityPrompt")
	gatePrompt.Name = "GateBreachPrompt"
	gatePrompt.ActionText = "Breach Gate (Raid)"
	gatePrompt.ObjectText = `{rt.OwnerName}'s Gate Lv.{data.Upgrades.GateLevel}`
	gatePrompt.HoldDuration = EconomyCalc.ComputeGateBreachSeconds(data)
	gatePrompt.MaxActivationDistance = 11
	gatePrompt.Parent = gate
	gatePrompt.Triggered:Connect(function(player: Player)
		if callbacks.OnGateBreachPrompt then
			callbacks.OnGateBreachPrompt(player, ownerUserId)
		end
	end)

	-- Visitor Welcome Bell beside the gate (resting cleanly on FloorSlab_1 local Y = 1.0)
	local bell = makePart(
		model,
		"VisitorBell",
		Vector3.new(1.5, 4.0, 1.5),
		anchorCF * CFrame.new(10.5, 3.0, gateZ),
		Color3.fromRGB(242, 198, 68),
		accentMat()
	)
	local bellPrompt = Instance.new("ProximityPrompt")
	bellPrompt.ActionText = "Ring Bell (Say Hi!)"
	bellPrompt.ObjectText = "Visitor Chime"
	bellPrompt.HoldDuration = 0
	bellPrompt.MaxActivationDistance = 10
	bellPrompt.Parent = bell
	bellPrompt.Triggered:Connect(function(visitor: Player)
		local now = nowFn()
		if now - rt.LastBellRingAt < 5 then
			return
		end
		rt.LastBellRingAt = now
		if callbacks.OnVisitorBell then
			callbacks.OnVisitorBell(visitor, ownerUserId)
		end
	end)

	-- Deposit Pad right inside the entrance (resting cleanly ON TOP of FloorSlab_1 [1.00, 1.40])
	local depositPad = makePart(
		model,
		"DepositPad",
		Vector3.new(0.40, 10, 10),
		anchorCF * CFrame.new(0, 1.20, -14) * CFrame.Angles(0, 0, math.rad(90)),
		Color3.fromRGB(64, 218, 152),
		accentMat(),
		true,
		0,
		Enum.PartType.Cylinder,
		false
	)
	local depPrompt = Instance.new("ProximityPrompt")
	depPrompt.Name = "DepositPrompt"
	depPrompt.ActionText = "Deposit Creature / Loot"
	depPrompt.ObjectText = "Home Drop-Pad"
	depPrompt.HoldDuration = 0
	depPrompt.MaxActivationDistance = 12
	depPrompt.Parent = depositPad
	depPrompt.Triggered:Connect(function(player: Player)
		if callbacks.OnDepositPrompt then
			callbacks.OnDepositPrompt(player, ownerUserId)
		end
	end)

	-- Owner Nameplate & Status Sign floating cleanly above pitched gatehouse finial (zero Glass, decluttered radius!)
	local signBoard = makePart(
		model,
		"OwnerSign",
		Vector3.new(15, 4.2, 0.5),
		anchorCF * CFrame.new(0, 19.2, gateZ),
		floorCol,
		Enum.Material.SmoothPlastic,
		false,
		1
	)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(200, 48)
	bb.MaxDistance = 64
	bb.Parent = signBoard

	local nameLbl = Instance.new("TextLabel")
	nameLbl.BackgroundTransparency = 1
	nameLbl.Size = UDim2.new(1, 0, 0.54, 0)
	nameLbl.Font = Enum.Font.FredokaOne
	nameLbl.TextScaled = true
	local vipPrefix = if data.HasVip then "👑 [VIP] " else ""
	nameLbl.Text = `{vipPrefix}{rt.OwnerName}'s Base`
	nameLbl.TextColor3 = if data.HasVip then Color3.fromRGB(255, 224, 76) else Color3.fromRGB(255, 255, 255)
	nameLbl.TextStrokeTransparency = 0.2
	nameLbl.Parent = bb

	local subLbl = Instance.new("TextLabel")
	subLbl.BackgroundTransparency = 1
	subLbl.Position = UDim2.new(0, 0, 0.55, 0)
	subLbl.Size = UDim2.new(1, 0, 0.42, 0)
	subLbl.Font = Enum.Font.GothamBold
	subLbl.TextScaled = true
	subLbl.Text = "SHIELDED"
	subLbl.TextColor3 = Color3.fromRGB(82, 248, 178)
	subLbl.TextStrokeTransparency = 0.2
	subLbl.Parent = bb
	rt.SignSubLabel = subLbl

	-- Energy Vault Silo resting cleanly ON TOP of FloorSlab_1 (local Y = 1.00)
	makePart(
		model,
		"VaultBase",
		Vector3.new(7.4, 1.2, 7.4),
		anchorCF * CFrame.new(0, 1.60, 17),
		wallCol,
		Enum.Material.Metal
	)
	local vaultGlass = makePart(
		model,
		"VaultGlass",
		Vector3.new(5.4, 8.0, 5.4),
		anchorCF * CFrame.new(0, 6.20, 17),
		neonCol,
		translucentMat(),
		true,
		0.65,
		Enum.PartType.Block,
		false
	)
	makePart(
		model,
		"VaultCap",
		Vector3.new(6.8, 1.2, 6.8),
		anchorCF * CFrame.new(0, 10.80, 17),
		wallCol,
		Enum.Material.Marble
	)
	-- v3.0.0-rc5: Gilded brass pediment cap + radiant sanctuary orb finial strictly atop VaultCap (Y = 11.40)
	makePart(
		model,
		"VaultPediment",
		Vector3.new(4.8, 0.55, 4.8),
		anchorCF * CFrame.new(0, 11.40 + 0.275, 17),
		brassGoldCol,
		Enum.Material.Metal,
		false,
		0,
		Enum.PartType.Block,
		false
	)
	makePart(
		model,
		"VaultCrownOrb",
		Vector3.new(2.0, 2.0, 2.0),
		anchorCF * CFrame.new(0, 11.95 + 1.0, 17),
		plotHouseCol,
		Enum.Material.SmoothPlastic,
		false,
		0,
		Enum.PartType.Ball,
		false
	)
	rt.VaultFillPart = makePart(
		model,
		"VaultFill",
		Vector3.new(4.2, 0.4, 4.2),
		anchorCF * CFrame.new(0, 2.45, 17),
		Color3.fromRGB(56, 218, 158),
		accentMat(),
		false,
		0,
		Enum.PartType.Block,
		false
	)

	local vbb = Instance.new("BillboardGui")
	vbb.Size = UDim2.fromOffset(180, 34)
	vbb.StudsOffset = Vector3.new(0, 6.2, 0)
	vbb.MaxDistance = 48
	vbb.Parent = vaultGlass
	local vlbl = Instance.new("TextLabel")
	vlbl.BackgroundTransparency = 1
	vlbl.Size = UDim2.fromScale(1, 1)
	vlbl.Font = Enum.Font.FredokaOne
	vlbl.TextScaled = true
	vlbl.TextColor3 = Color3.fromRGB(98, 255, 186)
	vlbl.TextStrokeTransparency = 0.2
	vlbl.Text = "VAULT: 0"
	vlbl.Parent = vbb
	rt.VaultLabel = vlbl

	local vaultPrompt = Instance.new("ProximityPrompt")
	vaultPrompt.Name = "VaultPrompt"
	vaultPrompt.ActionText = "Collect / Heist Core"
	vaultPrompt.ObjectText = "Energy Vault"
	vaultPrompt.HoldDuration = 0.2
	vaultPrompt.MaxActivationDistance = 12
	vaultPrompt.Parent = vaultGlass
	vaultPrompt.Triggered:Connect(function(player: Player)
		if callbacks.OnVaultPrompt then
			callbacks.OnVaultPrompt(player, ownerUserId)
		end
	end)

	-- Fusion Altar resting cleanly ON TOP of FloorSlab_1 ([1.00, 1.45])
	makePart(
		model,
		"FusionAltar",
		Vector3.new(0.45, 7.2, 7.2),
		anchorCF * CFrame.new(0, 1.225, -2) * CFrame.Angles(0, 0, math.rad(90)),
		neon2Col,
		accentMat(),
		true,
		0,
		Enum.PartType.Cylinder,
		false
	)

	-- Creature Display Pedestals (visible slots resting cleanly ON TOP of FloorSlab_f, zero glow overlap!)
	local pedFolder = Instance.new("Folder")
	pedFolder.Name = "Pedestals"
	pedFolder.Parent = model
	rt.PedestalFolder = pedFolder

	for slot = 1, maxSlots do
		local fIdx, offset = computePedestalOffset(slot)
		if fIdx <= numFloors then
			makePart(
				pedFolder,
				`Pedestal_{slot}`,
				Vector3.new(1.4, 6.2, 6.2),
				anchorCF * CFrame.new(offset) * CFrame.Angles(0, 0, math.rad(90)),
				wallCol,
				Enum.Material.Metal,
				true,
				0,
				Enum.PartType.Cylinder
			)
			makePart(
				pedFolder,
				`PedestalGlow_{slot}`,
				Vector3.new(0.30, 5.8, 5.8),
				anchorCF * CFrame.new(offset + Vector3.new(0, 0.85, 0)) * CFrame.Angles(0, 0, math.rad(90)),
				neonCol,
				accentMat(),
				false,
				0,
				Enum.PartType.Cylinder,
				false
			)
		end
	end

	-- Unlocked & placed decorations (resting cleanly ON TOP of FloorSlab_1 local Y = 1.00)
	local decorSpots = {
		holo_palm = CFrame.new(-19, 1.0, -18),
		neon_fountain = CFrame.new(19, 1.0, -18),
		star_arch = CFrame.new(0, 1.0, -24),
		solar_obelisk = CFrame.new(-19, 1.0, 18),
	}
	for _, decorId in ipairs(data.Cosmetics.PlacedDecorations) do
		local dDef = Upgrades.Decorations[decorId]
		local spot = decorSpots[decorId]
		if dDef and spot then
			local col = toColor3(dDef.Color)
			local dCF = anchorCF * spot
			if dDef.Style == "tree" then
				makePart(
					model,
					`Decor_{decorId}_Trunk`,
					Vector3.new(1.4, 7, 1.4),
					dCF * CFrame.new(0, 3.5, 0),
					wallCol,
					Enum.Material.SmoothPlastic
				)
				makePart(
					model,
					`Decor_{decorId}_Crown`,
					Vector3.new(5.5, 4.2, 5.5),
					dCF * CFrame.new(0, 9.1, 0),
					col,
					accentMat(),
					false,
					0,
					Enum.PartType.Ball,
					false
				)
			elseif dDef.Style == "fountain" then
				makePart(
					model,
					`Decor_{decorId}_Basin`,
					Vector3.new(1.4, 6.2, 6.2),
					dCF * CFrame.new(0, 0.7, 0) * CFrame.Angles(0, 0, math.rad(90)),
					wallCol,
					Enum.Material.SmoothPlastic,
					true,
					0,
					Enum.PartType.Cylinder
				)
				makePart(
					model,
					`Decor_{decorId}_Orb`,
					Vector3.new(2.6, 2.6, 2.6),
					dCF * CFrame.new(0, 4.4, 0),
					col,
					accentMat(),
					false,
					0,
					Enum.PartType.Ball,
					false
				)
			elseif dDef.Style == "obelisk" then
				makePart(
					model,
					`Decor_{decorId}_Shaft`,
					Vector3.new(2.8, 12, 2.8),
					dCF * CFrame.new(0, 6, 0),
					col,
					Enum.Material.Metal
				)
				makePart(
					model,
					`Decor_{decorId}_Apex`,
					Vector3.new(2.4, 2.4, 2.4),
					dCF * CFrame.new(0, 14.5, 0) * CFrame.Angles(math.rad(45), math.rad(45), 0),
					Color3.fromRGB(242, 224, 136),
					accentMat(),
					false,
					0,
					Enum.PartType.Block,
					false
				)
			else
				makePart(
					model,
					`Decor_{decorId}_Arch`,
					Vector3.new(18, 1.1, 1.1),
					dCF * CFrame.new(0, 15.8, 0),
					col,
					accentMat(),
					false,
					0,
					Enum.PartType.Block,
					false
				)
			end
		end
	end

	-- Trophy Shelf (displays earned trophies along right back wall!)
	local trophyIdx = 0
	for trophyId, earned in pairs(data.Trophies) do
		if earned then
			trophyIdx += 1
			local tDef = Upgrades.Trophies[trophyId]
			if tDef then
				makePart(
					model,
					`Trophy_{trophyId}`,
					Vector3.new(1.6, 2.4, 1.6),
					anchorCF * CFrame.new(8 + trophyIdx * 2.4, 3.2, 21),
					toColor3(tDef.Color),
					accentMat(),
					false,
					0,
					Enum.PartType.Ball,
					false
				)
			end
		end
	end

	-- Prestige Crown Beacon atop highest floor
	if data.Prestige > 0 then
		local topY = numFloors * Constants.FLOOR_HEIGHT + 6
		local crown = makePart(
			model,
			"PrestigeCrown",
			Vector3.new(1.2, 10, 10),
			anchorCF * CFrame.new(0, topY, 0) * CFrame.Angles(0, 0, math.rad(90)),
			Color3.fromRGB(242, 206, 76),
			accentMat(),
			false,
			0,
			Enum.PartType.Cylinder,
			false
		)
		crown:SetAttribute("BaseY", topY)
		crown:SetAttribute("PhaseOffset", rt.PlotIndex)
		CollectionService:AddTag(crown, Constants.TAG_FLOATING_CRYSTAL)
	end

	-- Translucent Dome Energy Shield enveloping the base (clean non-ForceField shell in stability mode!)
	local domeDia = 64 + (numFloors - 1) * 14
	local shield = makePart(
		model,
		"DomeShield",
		Vector3.new(domeDia, domeDia * 0.85, domeDia),
		anchorCF * CFrame.new(0, domeDia * 0.12, 0),
		Color3.fromRGB(54, 204, 240),
		shieldMat(),
		false,
		if Constants.DEFAULT_PULSING_NEON_ENABLED then 0.68 else 0.90,
		Enum.PartType.Ball,
		false
	)
	CollectionService:AddTag(shield, Constants.TAG_BASE_SHIELD)
	rt.ShieldPart = shield

	local cFolder = Instance.new("Folder")
	cFolder.Name = "DeployedCreatures"
	cFolder.Parent = model
	rt.CreatureModelsFolder = cFolder

	BaseService.UpdateShieldVisual(rt)
	BaseService.UpdateVaultVisual(ownerUserId)
	BaseService.RefreshDeployedCreatures(ownerUserId)
end

local claimingUsers: { [number]: boolean } = {}
local overflowUsers: { [number]: boolean } = {}

function BaseService.GetActiveBaseCount(): number
	local count = 0
	for _ in pairs(basesByOwner) do
		count += 1
	end
	return count
end

function BaseService.HasAvailablePlot(): boolean
	return BaseService.GetActiveBaseCount() < #WorldBuilder.GetPlotAnchors()
end

function BaseService.GetOverflowCount(): number
	local count = 0
	for _ in pairs(overflowUsers) do
		count += 1
	end
	return count
end

function BaseService.IsOverflowVisitor(userId: number): boolean
	return overflowUsers[userId] == true
end

--- Verifies strict 1:1 bijection between basesByOwner and ownerByPlot (zero duplicate ownership!).
function BaseService.VerifyPlotIntegrity(): (boolean, string?)
	local seenPlots: { [number]: number } = {}
	for uid, rt in pairs(basesByOwner) do
		if rt.OwnerUserId ~= uid then
			return false, `Owner mismatch on plot {rt.PlotIndex}`
		end
		if seenPlots[rt.PlotIndex] ~= nil then
			return false, `Duplicate plot claim detected on plot {rt.PlotIndex}`
		end
		seenPlots[rt.PlotIndex] = uid
		if ownerByPlot[rt.PlotIndex] ~= uid then
			return false, `Reverse index mismatch on plot {rt.PlotIndex}`
		end
	end
	for plotIdx, uid in pairs(ownerByPlot) do
		local rt = basesByOwner[uid]
		if not rt or rt.PlotIndex ~= plotIdx then
			return false, `Orphaned ownerByPlot entry at plot {plotIdx}`
		end
	end
	return true, nil
end

function BaseService.AssignPlot(player: Player): BaseRuntime?
	local uid = player.UserId
	local existing = basesByOwner[uid]
	if existing then
		overflowUsers[uid] = nil
		return existing
	end
	-- Atomic claim guard prevents concurrent double-claim race conditions during rapid join/rejoin
	if claimingUsers[uid] then
		return nil
	end
	claimingUsers[uid] = true

	local anchors = WorldBuilder.GetPlotAnchors()
	local chosenAnchor: WorldBuilder.PlotAnchor? = nil
	for _, anchor in ipairs(anchors) do
		if ownerByPlot[anchor.Index] == nil then
			chosenAnchor = anchor
			break
		end
	end
	if not chosenAnchor then
		claimingUsers[uid] = nil
		overflowUsers[uid] = true
		warn(
			`[BaseService] All {#anchors} base plots occupied — UserId={uid} placed in safe Lobby Visitor overflow mode.`
		)
		return nil
	end

	local now = nowFn()
	local rt: BaseRuntime = {
		OwnerUserId = uid,
		OwnerName = player.DisplayName or player.Name,
		PlotIndex = chosenAnchor.Index,
		Anchor = chosenAnchor,
		Model = nil,
		ShieldPart = nil,
		GatePart = nil,
		VaultFillPart = nil,
		VaultLabel = nil,
		SignSubLabel = nil,
		PedestalFolder = nil,
		CreatureModelsFolder = nil,
		ShieldEndsAt = 0,
		ShieldCooldownEndsAt = 0,
		ImmunityEndsAt = now + Constants.NEWCOMER_SHIELD_SECONDS, -- Anti-spawn-camp protection!
		GateUnlockedUntil = 0,
		LastBellRingAt = -1e9,
	}

	-- Reserve BOTH maps BEFORE rebuilding 3D geometry so yields can never interleave another claim!
	basesByOwner[uid] = rt
	ownerByPlot[chosenAnchor.Index] = uid
	overflowUsers[uid] = nil
	claimingUsers[uid] = nil
	BaseService.RebuildBaseVisual(uid)
	return rt
end

function BaseService.ReleasePlot(userId: number)
	claimingUsers[userId] = nil
	overflowUsers[userId] = nil
	local rt = basesByOwner[userId]
	if not rt then
		return
	end
	if rt.Model then
		rt.Model:Destroy()
	end
	ownerByPlot[rt.PlotIndex] = nil
	basesByOwner[userId] = nil
end

function BaseService.SafeTeleportCharacter(player: Player, targetCF: CFrame, graceSec: number?): boolean
	local char = player.Character
	if not char then
		return false
	end
	local hrp = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
	if not hrp or not hrp:IsA("BasePart") then
		return false
	end

	-- Stream-safe pre-fetch (no-op when StreamingEnabled=false; prevents falling through floor if enabled!)
	pcall(function()
		local reqFn = (player :: any).RequestStreamAroundAsync
		if type(reqFn) == "function" then
			reqFn(player, targetCF.Position)
		end
	end)

	SecurityService.GrantTeleportGrace(player.UserId, graceSec or 2.5)

	-- Zero accumulated fall momentum so rescued/spawned players land softly on solid ground
	pcall(function()
		local anyHrp: any = hrp
		anyHrp.AssemblyLinearVelocity = Vector3.zero
		anyHrp.AssemblyAngularVelocity = Vector3.zero
	end)

	char:PivotTo(targetCF)

	-- Recover Humanoid from Freefall/FallingDown if rescued mid-fall
	pcall(function()
		local hum = char:FindFirstChildOfClass("Humanoid")
		local anyHum: any = hum
		if anyHum and type(anyHum.ChangeState) == "function" then
			anyHum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end)

	return true
end

function BaseService.TeleportPlayerHome(player: Player): boolean
	local rt = basesByOwner[player.UserId]
	if not rt then
		return false
	end
	local spawnPos = rt.Anchor.SpawnPosition
	local lookTarget = Vector3.new(0, spawnPos.Y, 0)
	local cf = CFrame.lookAt(spawnPos, lookTarget)
	return BaseService.SafeTeleportCharacter(player, cf, 2.5)
end

function BaseService.CollectVault(player: Player): (boolean, number, string?)
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, 0, "Profile not loaded."
	end
	local amount = math.floor(data.VaultEnergy)
	if amount <= 0 then
		return false, 0, "Your Energy Vault is empty."
	end

	data.VaultEnergy = math.max(0, data.VaultEnergy - amount)
	data.Energy = MathUtil.SafeAdd(data.Energy, amount)
	data.Stats.TotalEnergyEarned = MathUtil.SafeAdd(data.Stats.TotalEnergyEarned, amount)

	AnalyticsWrapper.LogEconomy(player, true, "Energy", amount, data.Energy, "Gameplay", "VaultCollect")

	BaseService.UpdateVaultVisual(player.UserId)
	if callbacks.OnSound then
		callbacks.OnSound(player.UserId, "collect_energy")
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	return true, amount, nil
end

function BaseService.PurchaseUpgrade(player: Player, trackId: string): (boolean, string)
	local track = Upgrades.Tracks[trackId]
	if not track then
		return false, "Unknown upgrade track."
	end
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end

	local upgradesTbl = data.Upgrades :: { [string]: number }
	local currentLevel = upgradesTbl[trackId] or 1
	if currentLevel >= track.MaxLevel then
		return false, `{track.Name} is already at MAX level!`
	end

	-- Enforce floor prerequisite for extra pedestals (Slots 5-8 require Floor 2; 9-12 require Floor 3)
	if trackId == "SlotsLevel" then
		local reqFloor = Upgrades.RequiredFloorForSlots(currentLevel + 1)
		if data.Upgrades.FloorLevel < reqFloor then
			return false, `Upgrade Expandable Floors to Floor {reqFloor} first!`
		end
	end

	local cost = Upgrades.GetCost(trackId, currentLevel)
	if not cost then
		return false, "Already maxed."
	end

	if data.Energy < cost then
		return false, `Need {MathUtil.FormatCompact(cost)} Energy.`
	end

	data.Energy = MathUtil.SafeAdd(data.Energy, -cost)
	upgradesTbl[trackId] = currentLevel + 1

	AnalyticsWrapper.LogEconomy(
		player,
		false,
		"Energy",
		cost,
		data.Energy,
		"Gameplay",
		`Upgrade_{trackId}_Lv{currentLevel + 1}`
	)

	BaseService.RebuildBaseVisual(player.UserId)
	if callbacks.OnSound then
		callbacks.OnSound(player.UserId, "upgrade_success")
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	return true, `{track.Name} upgraded to Lv.{currentLevel + 1}!`
end

function BaseService.ActivateManualShield(player: Player): (boolean, string)
	local rt = basesByOwner[player.UserId]
	local data = DataService.GetData(player.UserId)
	if not rt or not data then
		return false, "Base not ready."
	end

	local now = nowFn()
	if now < rt.ShieldEndsAt then
		return false, `Shield already active ({math.ceil(rt.ShieldEndsAt - now)}s left).`
	end
	if now < rt.ShieldCooldownEndsAt then
		return false, `Shield recharging ({math.ceil(rt.ShieldCooldownEndsAt - now)}s left).`
	end

	local duration = EconomyCalc.ComputeShieldDuration(data)
	local cooldown = EconomyCalc.ComputeShieldCooldown(data)
	rt.ShieldEndsAt = now + duration
	rt.ShieldCooldownEndsAt = now + duration + cooldown
	rt.GateUnlockedUntil = 0 -- Reseals any breached gate immediately!

	BaseService.UpdateShieldVisual(rt)
	if callbacks.OnSound then
		callbacks.OnSound(player.UserId, "shield_activate")
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	return true, `Dome Shield ONLINE for {duration}s!`
end

function BaseService.ApplyOrBuyTheme(player: Player, themeId: string): (boolean, string)
	local theme = Upgrades.Themes[themeId]
	if not theme then
		return false, "Unknown theme."
	end
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end

	if not listContains(data.Cosmetics.UnlockedThemes, themeId) then
		if theme.RequiresVip and not data.HasVip then
			return false, "Requires VIP Architect Pass."
		end
		if theme.ShardCost > 0 then
			if data.Shards < theme.ShardCost then
				return false, `Need {theme.ShardCost} Starlight Shards.`
			end
			data.Shards -= theme.ShardCost
			AnalyticsWrapper.LogEconomy(
				player,
				false,
				"Shards",
				theme.ShardCost,
				data.Shards,
				"Cosmetic",
				`Theme_{themeId}`
			)
		elseif theme.RequiresPassKey == "SUPPORTER_BUNDLE" and not data.HasSupporter then
			return false, "Requires Founder's Prism Pack."
		elseif theme.RequiresPassKey and not data.HasVip then
			return false, "Unlock via Cosmic Themes Pass or Shards."
		end
		table.insert(data.Cosmetics.UnlockedThemes, themeId)
	end

	data.Cosmetics.ActiveTheme = themeId
	BaseService.RebuildBaseVisual(player.UserId)
	if callbacks.OnSound then
		callbacks.OnSound(player.UserId, "upgrade_success")
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	return true, `Equipped base theme: {theme.Name}!`
end

function BaseService.ToggleOrBuyDecoration(player: Player, decorId: string): (boolean, string)
	local decor = Upgrades.Decorations[decorId]
	if not decor then
		return false, "Unknown decoration."
	end
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end

	if not listContains(data.Cosmetics.UnlockedDecorations, decorId) then
		if decor.RequiresVip and not data.HasVip then
			return false, "Requires VIP Architect Pass."
		end
		if data.Shards < decor.ShardCost then
			return false, `Need {decor.ShardCost} Starlight Shards.`
		end
		if decor.ShardCost > 0 then
			data.Shards -= decor.ShardCost
			AnalyticsWrapper.LogEconomy(
				player,
				false,
				"Shards",
				decor.ShardCost,
				data.Shards,
				"Cosmetic",
				`Decor_{decorId}`
			)
		end
		table.insert(data.Cosmetics.UnlockedDecorations, decorId)
	end

	local removed = false
	for i, id in ipairs(data.Cosmetics.PlacedDecorations) do
		if id == decorId then
			table.remove(data.Cosmetics.PlacedDecorations, i)
			removed = true
			break
		end
	end
	if not removed then
		table.insert(data.Cosmetics.PlacedDecorations, decorId)
	end

	BaseService.RebuildBaseVisual(player.UserId)
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end
	return true, if removed then `Stored {decor.Name}.` else `Placed {decor.Name} on your base!`
end

--[[
	Prestige keeps: Codex, Trophies, Cosmetics, VIP, Shards, Easter Eggs & LOCKED creatures!
	Resets: Energy, VaultEnergy, Upgrade levels -> Grants permanent +50% income multiplier + 40 bonus Shards!
]]
function BaseService.TriggerPrestige(player: Player): (boolean, string)
	local data = DataService.GetData(player.UserId)
	if not data then
		return false, "Profile not loaded."
	end
	local required = EconomyCalc.GetPrestigeCost(data.Prestige)
	if data.Energy < required then
		return false, `Need {MathUtil.FormatCompact(required)} Energy to Prestige!`
	end

	data.Prestige += 1
	local shardReward = EconomyCalc.GetPrestigeShardReward(data.Prestige)
	data.Energy = Constants.STARTING_ENERGY * (1 + data.Prestige)
	data.VaultEnergy = 0
	data.Shards = MathUtil.SafeAdd(data.Shards, shardReward)
	data.Upgrades.SlotsLevel = 1
	data.Upgrades.ShieldLevel = 1
	data.Upgrades.GateLevel = 1
	data.Upgrades.VaultLevel = 1
	data.Upgrades.FloorLevel = 1
	data.Upgrades.SpeedLevel = 1
	data.Trophies.prestige_crown = true

	-- Keep up to 4 best locked creatures deployed, store the rest safely (never wipe long-term cherished creatures!)
	local slotCursor = 1
	for _, c in ipairs(data.Creatures) do
		if c.Locked and slotCursor <= Constants.STARTING_SLOTS then
			c.SlotIndex = slotCursor
			slotCursor += 1
		else
			c.SlotIndex = nil
		end
	end

	BaseService.GrantImmunity(player.UserId, Constants.NEWCOMER_SHIELD_SECONDS)
	BaseService.RebuildBaseVisual(player.UserId)

	AnalyticsWrapper.LogCustom(player, "PrestigeAscend", data.Prestige)
	if callbacks.OnSound then
		callbacks.OnSound(player.UserId, "prestige_ascend")
	end
	if callbacks.OnStateChanged then
		callbacks.OnStateChanged(player.UserId)
	end

	local multPct = math.floor(EconomyCalc.GetPrestigeMultiplier(data.Prestige) * 100)
	local title = EconomyCalc.GetPrestigeTitle(data.Prestige)
	return true, `ASCENDED to Prestige {data.Prestige} ({title})! {multPct}% income + {shardReward} Shards!`
end

function BaseService.StepIncomeTick(
	dt: number,
	activeEventId: string?,
	getFriendCount: ((userId: number) -> number)?,
	serverHypeActive: boolean?
)
	for ownerUserId, rt in pairs(basesByOwner) do
		local data = DataService.GetData(ownerUserId)
		if data then
			local friends = if getFriendCount then getFriendCount(ownerUserId) else 0
			local ips =
				EconomyCalc.ComputeTotalIncomePerSecond(data, activeEventId, friends, serverHypeActive)
			if ips > 0 then
				local cap = EconomyCalc.ComputeVaultCapacity(data)
				if data.VaultEnergy < cap then
					data.VaultEnergy = math.min(cap, data.VaultEnergy + ips * dt)
					BaseService.UpdateVaultVisual(ownerUserId)
				end
			end
			data.Stats.PlayTimeSeconds += dt
			BaseService.UpdateShieldVisual(rt)
		end
	end
end

return BaseService
