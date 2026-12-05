--!strict
--[[
	PanelsController.luau
	STEAL & SURVIVE 2027 — Interactive Modal Panels:
	  • Base     (Upgrades, Themes, Decorations, Prestige)
	  • Codex    (All 15 launch creatures + owned instances: Deploy / Unequip / Vault-Lock)
	  • Fusion   (Deterministic 3-to-1 Evolution Lab — ZERO paid randomness!)
	  • Shop     (Fair Roblox-compliant VIP, Themes, Skins, Emotes, Server Events)
	  • Settings (Audio, Mobile Low-GFX Mode, Camera Shake, Visitors, In-Game Feedback)
]]

local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Types = require(Shared:WaitForChild("Types"))
local Rarities = require(Shared:WaitForChild("Config"):WaitForChild("Rarities"))
local Creatures = require(Shared:WaitForChild("Config"):WaitForChild("Creatures"))
local Upgrades = require(Shared:WaitForChild("Config"):WaitForChild("Upgrades"))
local Monetization = require(Shared:WaitForChild("Config"):WaitForChild("Monetization"))
local QuestsConfig = require(Shared:WaitForChild("Config"):WaitForChild("Quests"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))
local EconomyCalc = require(Shared:WaitForChild("Util"):WaitForChild("EconomyCalc"))

local UI = ReplicatedStorage:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Components = require(UI:WaitForChild("Components"))

local ExpansionPanels = require(script.Parent:WaitForChild("ExpansionPanels"))

-- Optional vendored fraktality/spr (MIT) for silky spring panel pop-in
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

export type PanelCallbacks = {
	OnPurchaseUpgrade: (trackId: string) -> (),
	OnApplyTheme: (themeId: string) -> (),
	OnToggleDecor: (decorId: string) -> (),
	OnTriggerPrestige: () -> (),
	OnToggleLock: (uid: string) -> (),
	OnToggleFavorite: ((uid: string) -> ())?,
	OnBulkLockRarity: ((minOrder: number) -> ())?,
	OnSetInventorySort: ((mode: string) -> ())?,
	OnDeploy: (uid: string) -> (),
	OnUnequip: (uid: string) -> (),
	OnApplyCreatureSkin: ((uid: string, skinId: string) -> ())?,
	OnFuse: (uids: { string }) -> (),
	OnCraftItem: ((recipeId: string) -> ())?,
	OnClanAction: ((action: string, arg1: string?, arg2: string?) -> ())?,
	OnPartyAction: ((action: string, arg: string?) -> ())?,
	OnSocialPing: ((kind: string, targetUid: number?) -> ())?,
	OnTriggerEmote: ((emote: string) -> ())?,
	OnWorldTeleport: ((worldId: string, mode: string) -> ())?,
	OnFastTravelBiome: ((worldId: string) -> ())?,
	OnUpdateAccessibility: ((key: string, val: any) -> ())?,
	OnTogglePvpOptIn: ((enabled: boolean) -> ())?,
	OnChallengePvpDuel: ((targetUserId: number?) -> ())?,
	OnRestorePurchases: (() -> ())?,
	OnBuyPass: (key: string) -> (),
	OnBuyProduct: (key: string) -> (),
	OnClaimDailyQuest: ((questId: string) -> ())?,
	OnClaimPlaytimeReward: ((rewardId: string) -> ())?,
	OnClaimMilestone: ((milestoneId: string) -> ())?,
	OnOpenTutorial: (() -> ())?,
	OnRestartTutorial: (() -> ())?,
	OnEquipAudioMood: ((moodId: string) -> ())?,
	OnUpdateSetting: (key: string, val: any) -> (),
	OnSubmitFeedback: (category: string, rating: number, note: string) -> (),
	OnClickSound: () -> (),
}

local PANEL_CYCLE_ORDER = {
	"Base",
	"Inventory",
	"Codex",
	"Fusion",
	"Crafting",
	"Clans",
	"Worlds",
	"Pvp",
	"Quests",
	"Shop",
	"Accessibility",
	"Settings",
}

local rootGuiRef: ScreenGui? = nil
local shopCategory = "ALL" -- ALL | PASSES | PRISMS | EVENTS

-- Dynamic 2026 Managed/Regional Pricing + Roblox Plus price cache (never hardcode live prices!)
local livePriceCache: { [string]: number } = {}
local livePricePending: { [string]: boolean } = {}

local function getDisplayPriceAsync(
	cacheKey: string,
	assetId: number,
	infoType: Enum.InfoType,
	fallback: number,
	button: TextButton
)
	if assetId <= 0 then
		return
	end
	if livePriceCache[cacheKey] ~= nil then
		button.Text = `R$ {livePriceCache[cacheKey]}`
		return
	end
	if livePricePending[cacheKey] then
		return
	end
	livePricePending[cacheKey] = true
	task.spawn(function()
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(assetId, infoType)
		end)
		livePricePending[cacheKey] = false
		if ok and type(info) == "table" and type((info :: any).PriceInRobux) == "number" then
			local price = (info :: any).PriceInRobux
			livePriceCache[cacheKey] = price
			if button and button.Parent then
				button.Text = `R$ {price}`
			end
		elseif button and button.Parent then
			button.Text = `R$ {fallback}`
		end
	end)
end

local PanelsController = {}

local container: Frame? = nil
local backdropRef: TextButton? = nil
local titleLabel: TextLabel? = nil
local scrollFrame: ScrollingFrame? = nil
local activePanel = ""
local lastSnapshot: Types.ClientStateSnapshot? = nil
local cbs: PanelCallbacks = {} :: any

local function hasValue(list: { string }?, target: string): boolean
	if type(list) ~= "table" then
		return false
	end
	for _, v in ipairs(list) do
		if v == target then
			return true
		end
	end
	return false
end

local function clearContent()
	if not scrollFrame then
		return
	end
	for _, child in ipairs(scrollFrame:GetChildren()) do
		if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
			child:Destroy()
		end
	end
end

local function makeSectionHeader(text: string, color: Color3)
	if not scrollFrame then
		return
	end
	local lbl = Components.MakeLabel({
		Name = "SectionHeader",
		Text = text,
		Size = UDim2.new(1, 0, 0, 26),
		Font = Theme.Fonts.Heading,
		TextSize = 15,
		Color = color,
		Parent = scrollFrame,
	})
	return lbl
end

local function makeRowCard(height: number, strokeCol: Color3?): Frame
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, height)
	card.BackgroundColor3 = Theme.Colors.PanelCard
	card.BackgroundTransparency = 0.08
	card.BorderSizePixel = 0
	Components.AddCorner(card, Theme.Radii.Medium)
	Components.AddStroke(card, strokeCol or Theme.Colors.StrokeSoft, 1.4, 0.35)
	Components.AddPadding(card, 12, 8)
	card.Parent = scrollFrame
	return card
end

local function renderBasePanel(snap: Types.ClientStateSnapshot)
	makeSectionHeader("⚙ BASE UPGRADES", Theme.Colors.AccentCyan)
	local upgradesTbl = snap.Upgrades :: { [string]: number }

	for _, trackId in ipairs(Upgrades.TrackOrder) do
		local track = Upgrades.Tracks[trackId]
		local lvl = upgradesTbl[trackId] or 1
		local cost = Upgrades.GetCost(trackId, lvl)
		local isMax = cost == nil

		local card = makeRowCard(
			70,
			if not isMax and snap.Energy >= (cost :: number)
				then Theme.Colors.StrokeSuccess
				else Theme.Colors.StrokeSoft
		)
		Components.MakeLabel({
			Text = `{track.Name}  (Lv.{lvl}/{track.MaxLevel})`,
			Size = UDim2.new(0.68, 0, 0, 22),
			Font = Theme.Fonts.Heading,
			TextSize = 15,
			Parent = card,
		})
		Components.MakeLabel({
			Text = `{track.FormatValue(lvl)} — {track.Description}`,
			Position = UDim2.fromOffset(0, 24),
			Size = UDim2.new(0.68, 0, 0, 28),
			Font = Theme.Fonts.Regular,
			TextSize = 12,
			Color = Theme.Colors.TextSecondary,
			Parent = card,
		})

		local canAfford = cost ~= nil and snap.Energy >= cost
		Components.MakeNeonButton({
			Name = `Btn_{trackId}`,
			Text = if isMax then "MAXED" else `⚡ {MathUtil.FormatCompact(cost :: number)}`,
			Size = UDim2.new(0.28, 0, 0, 44),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Color = if isMax
				then Theme.Colors.AccentMuted
				elseif canAfford then Theme.Colors.AccentEmerald
				else Color3.fromRGB(64, 74, 102),
			TextColor = if canAfford then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 14,
			Parent = card,
			OnClick = function()
				if not isMax then
					cbs.OnClickSound()
					cbs.OnPurchaseUpgrade(trackId)
				end
			end,
		})
	end

	makeSectionHeader("🎨 BASE THEMES", Theme.Colors.AccentMagenta)
	local cosmetics = snap.Cosmetics or ({} :: any)
	for themeId, def in pairs(Upgrades.Themes) do
		local owned = hasValue(cosmetics.UnlockedThemes, themeId)
		local equipped = cosmetics.ActiveTheme == themeId
		local card = makeRowCard(56, Theme.FromRGBArray(def.NeonColor))
		Components.MakeLabel({
			Text = def.Name,
			Size = UDim2.new(0.65, 0, 1, 0),
			Font = Theme.Fonts.Heading,
			TextSize = 14,
			Color = Theme.FromRGBArray(def.NeonColor),
			Parent = card,
		})
		local btnText = if equipped
			then "EQUIPPED"
			elseif owned then "EQUIP"
			elseif def.RequiresVip then "VIP ONLY"
			elseif def.ShardCost > 0 then `💎 {def.ShardCost}`
			else "PASS"
		Components.MakeNeonButton({
			Name = `Theme_{themeId}`,
			Text = btnText,
			Size = UDim2.new(0.28, 0, 0, 38),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Color = if equipped
				then Theme.Colors.AccentEmerald
				elseif owned then Theme.Colors.AccentCyan
				else Theme.Colors.AccentMagenta,
			TextSize = 13,
			Parent = card,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnApplyTheme(themeId)
			end,
		})
	end

	makeSectionHeader("✨ COURTYARD DECORATIONS", Theme.Colors.AccentGold)
	for decorId, def in pairs(Upgrades.Decorations) do
		local owned = hasValue(cosmetics.UnlockedDecorations, decorId)
		local placed = hasValue(cosmetics.PlacedDecorations, decorId)
		local card = makeRowCard(58, Theme.FromRGBArray(def.Color))
		Components.MakeLabel({
			Text = def.Name,
			Size = UDim2.new(0.66, 0, 0, 20),
			Font = Theme.Fonts.Heading,
			TextSize = 14,
			Parent = card,
		})
		Components.MakeLabel({
			Text = def.Description,
			Position = UDim2.fromOffset(0, 21),
			Size = UDim2.new(0.66, 0, 0, 20),
			Font = Theme.Fonts.Regular,
			TextSize = 12,
			Color = Theme.Colors.TextSecondary,
			Parent = card,
		})
		local btnText = if placed
			then "STORE"
			elseif owned then "PLACE"
			elseif def.RequiresVip then "VIP"
			else `💎 {def.ShardCost}`
		Components.MakeNeonButton({
			Name = `Decor_{decorId}`,
			Text = btnText,
			Size = UDim2.new(0.28, 0, 0, 38),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Color = if placed
				then Theme.Colors.AccentMuted
				elseif owned then Theme.Colors.AccentCyan
				else Theme.Colors.AccentGold,
			TextColor = if placed then Theme.Colors.TextPrimary else Theme.Colors.TextDark,
			TextSize = 13,
			Parent = card,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnToggleDecor(decorId)
			end,
		})
	end

	makeSectionHeader("👑 PRESTIGE ASCENSION", Theme.Colors.AccentGold)
	local pCard = makeRowCard(84, Theme.Colors.StrokeGold)
	local nextMult = math.floor(EconomyCalc.GetPrestigeMultiplier(snap.Prestige + 1) * 100)
	Components.MakeLabel({
		Text = `Prestige {snap.Prestige} → {snap.Prestige + 1}  ({nextMult}% Permanent Income!)`,
		Size = UDim2.new(0.66, 0, 0, 24),
		Font = Theme.Fonts.Heading,
		TextSize = 15,
		Color = Theme.Colors.AccentGold,
		Parent = pCard,
	})
	local nextReward = EconomyCalc.GetPrestigeShardReward(snap.Prestige + 1)
	local nextTitle = EconomyCalc.GetPrestigeTitle(snap.Prestige + 1)
	Components.MakeLabel({
		Text = `Keeps ALL Codex, Mutations, Trophies, Cosmetics, Shards & Locked creatures! +{nextReward} 💎  •  Title: {nextTitle}`,
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(0.66, 0, 0, 38),
		Font = Theme.Fonts.Regular,
		TextSize = 11,
		Color = Theme.Colors.TextSecondary,
		Parent = pCard,
	})
	local prestigeCost = snap.PrestigeCost or 1_000_000
	local canPrestige = (snap.Energy or 0) >= prestigeCost
	Components.MakeNeonButton({
		Name = "BtnPrestige",
		Text = `ASCEND\n⚡ {MathUtil.FormatCompact(prestigeCost)}`,
		Size = UDim2.new(0.29, 0, 0, 52),
		Position = UDim2.new(1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Color = if canPrestige then Theme.Colors.AccentGold else Theme.Colors.AccentMuted,
		TextColor = if canPrestige then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
		TextSize = 12,
		Parent = pCard,
		OnClick = function()
			cbs.OnClickSound()
			cbs.OnTriggerPrestige()
		end,
	})
end

local function renderCodexPanel(snap: Types.ClientStateSnapshot)
	local discovered = 0
	for _, flag in pairs(snap.Codex) do
		if flag then
			discovered += 1
		end
	end
	local mutCount = 0
	for _, flag in pairs(snap.CodexMutations or {}) do
		if flag then
			mutCount += 1
		end
	end

	local mutCard = makeRowCard(48, Theme.Colors.StrokeCyan)
	Components.MakeLabel({
		Text = `📖 SPECIES: {discovered}/{Creatures.GetCount()}  •  🧬 MUTATIONS: {mutCount}  •  Variants: Normal (1x) • Giant (2x) • Golden (2.5x) • Radiant (4x) • Prismatic (5x, +30💎) • Voidtouched (6x, +45💎)`,
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Body,
		TextSize = 10,
		Color = Theme.Colors.AccentCyan,
		AlignX = Enum.TextXAlignment.Center,
		Parent = mutCard,
	})

	makeSectionHeader(
		`🐾 YOUR CREATURES ({#snap.Creatures}/{Constants.MAX_INVENTORY_CREATURES})`,
		Theme.Colors.AccentCyan
	)
	if #snap.Creatures == 0 then
		local empty = makeRowCard(48)
		Components.MakeLabel({
			Text = "Sprint to the Central Nexus Rift to grab your first creature!",
			Size = UDim2.fromScale(1, 1),
			Color = Theme.Colors.TextSecondary,
			AlignX = Enum.TextXAlignment.Center,
			Parent = empty,
		})
	else
		for _, inst in ipairs(snap.Creatures) do
			local def = Creatures.Get(inst.SpeciesId)
			if def then
				local rCfg = Rarities.ById[def.Rarity]
				local rCol = Theme.FromRGBArray(rCfg.Color)
				local perSec = EconomyCalc.GetCreatureSingleIncome(inst)
				local card = makeRowCard(64, rCol)

				local vTag = if inst.Variant ~= "Normal" then `[{inst.Variant}] ` else ""
				local lockTag = if inst.Locked then "🔒 " else ""
				local slotTag = if inst.SlotIndex then ` • Slot #{inst.SlotIndex}` else " • Stored"
				Components.MakeLabel({
					Text = `{lockTag}{vTag}{Creatures.GetDisplayName(def.Id, inst.Stage)} Mk.{inst.Stage}`,
					Size = UDim2.new(0.56, 0, 0, 22),
					Font = Theme.Fonts.Heading,
					TextSize = 14,
					Color = rCol,
					Parent = card,
				})
				Components.MakeLabel({
					Text = `{rCfg.DisplayName} • +{MathUtil.FormatCompact(perSec)}/s{slotTag}`,
					Position = UDim2.fromOffset(0, 24),
					Size = UDim2.new(0.56, 0, 0, 22),
					Font = Theme.Fonts.Regular,
					TextSize = 12,
					Color = Theme.Colors.TextSecondary,
					Parent = card,
				})

				local uid = inst.Uid
				Components.MakeNeonButton({
					Name = `Lock_{uid}`,
					Text = if inst.Locked then "🔒" else "🔓",
					Size = UDim2.fromOffset(42, 38),
					Position = UDim2.new(0.74, 0, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5),
					Color = if inst.Locked then Theme.Colors.AccentGold else Theme.Colors.AccentMuted,
					TextSize = 16,
					Parent = card,
					OnClick = function()
						cbs.OnClickSound()
						cbs.OnToggleLock(uid)
					end,
				})
				Components.MakeNeonButton({
					Name = `Slot_{uid}`,
					Text = if inst.SlotIndex then "STORE" else "DEPLOY",
					Size = UDim2.new(0.24, 0, 0, 38),
					Position = UDim2.new(1, 0, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5),
					Color = if inst.SlotIndex then Theme.Colors.AccentMuted else Theme.Colors.AccentEmerald,
					TextColor = if inst.SlotIndex then Theme.Colors.TextPrimary else Theme.Colors.TextDark,
					TextSize = 12,
					Parent = card,
					OnClick = function()
						cbs.OnClickSound()
						if inst.SlotIndex then
							cbs.OnUnequip(uid)
						else
							cbs.OnDeploy(uid)
						end
					end,
				})
			end
		end
	end

	makeSectionHeader(`📖 DISCOVERY CODEX ({discovered}/{Creatures.GetCount()})`, Theme.Colors.AccentGold)
	for _, def in ipairs(Creatures.GetAll()) do
		local found = snap.Codex[def.Id] == true
		local rCfg = Rarities.ById[def.Rarity]
		local col = if found then Theme.FromRGBArray(rCfg.Color) else Theme.Colors.AccentMuted
		local card = makeRowCard(60, col)
		Components.MakeLabel({
			Text = if found
				then `{def.Name}  [{rCfg.DisplayName}] — {def.Biome}`
				else `???  [{rCfg.DisplayName}] — {def.Biome}`,
			Size = UDim2.new(1, 0, 0, 20),
			Font = Theme.Fonts.Heading,
			TextSize = 14,
			Color = col,
			Parent = card,
		})
		Components.MakeLabel({
			Text = if found
				then `+{def.BaseIncome}/s • {def.AbilityDescription}`
				else `Undiscovered — Find in {def.Biome} for +{rCfg.CodexShardReward} Shards!`,
			Position = UDim2.fromOffset(0, 22),
			Size = UDim2.new(1, 0, 0, 24),
			Font = Theme.Fonts.Regular,
			TextSize = 12,
			Color = Theme.Colors.TextSecondary,
			Parent = card,
		})
	end
end

local function renderFusionPanel(snap: Types.ClientStateSnapshot)
	makeSectionHeader(
		"🧬 DETERMINISTIC 3-TO-1 FUSION LAB (100% SUCCESS — NO RNG!)",
		Theme.Colors.AccentMagenta
	)

	-- Group UNLOCKED creatures with Stage < 3 by "speciesId|stage"
	local groups: { [string]: { SpeciesId: string, Stage: number, Items: { Types.CreatureInstance } } } = {}
	for _, c in ipairs(snap.Creatures) do
		if not c.Locked and c.Stage < Constants.MAX_EVOLUTION_STAGE then
			local key = `{c.SpeciesId}|{c.Stage}`
			local g = groups[key]
			if not g then
				g = { SpeciesId = c.SpeciesId, Stage = c.Stage, Items = {} }
				groups[key] = g
			end
			table.insert(g.Items, c)
		end
	end

	local countRendered = 0
	for _, g in pairs(groups) do
		local def = Creatures.Get(g.SpeciesId)
		if def then
			countRendered += 1
			local ready = #g.Items >= Constants.FUSION_REQUIRED_COUNT
			local shardCost = EconomyCalc.GetFusionShardCost(g.SpeciesId, g.Stage) or 0
			local canAfford = ready and snap.Shards >= shardCost
			local nextName = Creatures.GetDisplayName(def.Id, g.Stage + 1)

			local card =
				makeRowCard(72, if ready then Theme.Colors.StrokeMagenta else Theme.Colors.StrokeSoft)
			Components.MakeLabel({
				Text = `3× {Creatures.GetDisplayName(def.Id, g.Stage)} Mk.{g.Stage}  →  1× {nextName} Mk.{g.Stage + 1}`,
				Size = UDim2.new(0.68, 0, 0, 22),
				Font = Theme.Fonts.Heading,
				TextSize = 14,
				Color = if ready then Theme.Colors.AccentMagenta else Theme.Colors.TextPrimary,
				Parent = card,
			})
			Components.MakeLabel({
				Text = `Unlocked owned: {#g.Items}/3 • Guaranteed evolution! Preserves highest variant (Golden/Radiant).`,
				Position = UDim2.fromOffset(0, 24),
				Size = UDim2.new(0.68, 0, 0, 28),
				Font = Theme.Fonts.Regular,
				TextSize = 12,
				Color = Theme.Colors.TextSecondary,
				Parent = card,
			})

			local uidsToFuse = {}
			if ready then
				uidsToFuse = { g.Items[1].Uid, g.Items[2].Uid, g.Items[3].Uid }
			end

			Components.MakeNeonButton({
				Name = `Fuse_{def.Id}_{g.Stage}`,
				Text = if ready then `FUSE\n💎 {shardCost}` else `{#g.Items}/3`,
				Size = UDim2.new(0.27, 0, 0, 48),
				Position = UDim2.new(1, 0, 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				Color = if canAfford then Theme.Colors.AccentMagenta else Theme.Colors.AccentMuted,
				TextColor = Theme.Colors.TextPrimary,
				TextSize = 13,
				Parent = card,
				OnClick = function()
					if ready then
						cbs.OnClickSound()
						cbs.OnFuse(uidsToFuse)
					end
				end,
			})
		end
	end

	if countRendered == 0 then
		local info = makeRowCard(68)
		Components.MakeLabel({
			Text = "Unlock 3 identical creatures in your Codex to fuse them into a stronger Mk.II or Mk.III evolution!",
			Size = UDim2.fromScale(1, 1),
			Color = Theme.Colors.TextSecondary,
			AlignX = Enum.TextXAlignment.Center,
			Parent = info,
		})
	end
end

local function renderQuestsPanel(snap: Types.ClientStateSnapshot)
	-- 1. Active Seasonal Banner + Free Friend Bonus Info
	if snap.ActiveSeason then
		local sCard = makeRowCard(56, Theme.FromRGBArray(snap.ActiveSeason.AccentColor))
		Components.MakeLabel({
			Text = `{snap.ActiveSeason.Badge} — {snap.ActiveSeason.Name}`,
			Size = UDim2.new(1, 0, 0, 20),
			Font = Theme.Fonts.Heading,
			TextSize = 14,
			Color = Theme.FromRGBArray(snap.ActiveSeason.AccentColor),
			Parent = sCard,
		})
		Components.MakeLabel({
			Text = `{snap.ActiveSeason.Description}  •  👥 Friends here: {snap.FriendCount} (+{snap.FriendBonusPercent}% FREE income!)`,
			Position = UDim2.fromOffset(0, 22),
			Size = UDim2.new(1, 0, 0, 20),
			Font = Theme.Fonts.Regular,
			TextSize = 11,
			Color = Theme.Colors.TextSecondary,
			Parent = sCard,
		})
	end

	-- 2. Shared Cooperative Server Mission
	if snap.ServerMission then
		local sm = snap.ServerMission
		makeSectionHeader("🌍 SHARED SERVER MISSION (CO-OP FOR EVERYONE!)", Theme.Colors.AccentGold)
		local mCard = makeRowCard(78, Theme.Colors.StrokeGold)
		Components.MakeLabel({
			Text = `{sm.Title}  ({MathUtil.FormatCompact(sm.Progress)} / {MathUtil.FormatCompact(sm.Target)})`,
			Size = UDim2.new(0.72, 0, 0, 22),
			Font = Theme.Fonts.Heading,
			TextSize = 15,
			Color = Theme.Colors.AccentGold,
			Parent = mCard,
		})
		Components.MakeLabel({
			Text = `+{sm.RewardEnergy} ⚡  +{sm.RewardShards} 💎  + 2X HYPE`,
			Size = UDim2.new(0.28, 0, 0, 22),
			Position = UDim2.new(1, 0, 0, 0),
			AnchorPoint = Vector2.new(1, 0),
			Font = Theme.Fonts.Heading,
			TextSize = 11,
			Color = Theme.Colors.AccentEmerald,
			AlignX = Enum.TextXAlignment.Right,
			Parent = mCard,
		})
		Components.MakeLabel({
			Text = sm.Description,
			Position = UDim2.fromOffset(0, 24),
			Size = UDim2.new(1, 0, 0, 18),
			Font = Theme.Fonts.Regular,
			TextSize = 12,
			Color = Theme.Colors.TextSecondary,
			Parent = mCard,
		})
		local pBg, pFill = Components.MakeProgressBar(mCard, UDim2.new(1, 0, 0, 12), Theme.Colors.AccentGold)
		pBg.Position = UDim2.new(0, 0, 1, -14)
		pFill.Size = UDim2.fromScale(math.clamp(sm.Progress / math.max(1, sm.Target), 0, 1), 1)
	end

	-- 3. Voluntary Daily Challenges (Zero streak penalties!)
	makeSectionHeader(`📅 VOLUNTARY DAILY CHALLENGES ({snap.Quests.DayKey})`, Theme.Colors.AccentCyan)
	for _, entry in ipairs(snap.Quests.Daily) do
		local def = QuestsConfig.DailyById[entry.Id]
		if def then
			local ready = (not entry.Claimed) and entry.Progress >= entry.Target
			local card =
				makeRowCard(66, if ready then Theme.Colors.StrokeSuccess else Theme.Colors.StrokeSoft)
			Components.MakeLabel({
				Text = `{def.Title}  ({entry.Progress}/{entry.Target})`,
				Size = UDim2.new(0.68, 0, 0, 22),
				Font = Theme.Fonts.Heading,
				TextSize = 14,
				Parent = card,
			})
			Components.MakeLabel({
				Text = `{def.Description}  •  Reward: +{def.RewardEnergy} ⚡ +{def.RewardShards} 💎`,
				Position = UDim2.fromOffset(0, 24),
				Size = UDim2.new(0.68, 0, 0, 24),
				Font = Theme.Fonts.Regular,
				TextSize = 11,
				Color = Theme.Colors.TextSecondary,
				Parent = card,
			})
			Components.MakeNeonButton({
				Name = `DQ_{entry.Id}`,
				Text = if entry.Claimed
					then "CLAIMED ✓"
					elseif ready then "CLAIM FREE!"
					else `{entry.Progress}/{entry.Target}`,
				Size = UDim2.new(0.28, 0, 0, 40),
				Position = UDim2.new(1, 0, 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				Color = if ready then Theme.Colors.AccentEmerald else Theme.Colors.AccentMuted,
				TextColor = if ready then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
				TextSize = 12,
				Parent = card,
				OnClick = function()
					if ready and cbs.OnClaimDailyQuest then
						cbs.OnClickSound()
						cbs.OnClaimDailyQuest(entry.Id)
					end
				end,
			})
		end
	end

	-- 4. Free Session Playtime Milestone Rewards
	makeSectionHeader("🎁 FREE PLAYTIME MILESTONE GIFTS", Theme.Colors.AccentEmerald)
	for _, rw in ipairs(QuestsConfig.PlaytimeRewards) do
		local claimed = hasValue(snap.ClaimedPlaytimeIds or {}, rw.Id)
		local ready = (not claimed) and (snap.SessionSeconds or 0) >= rw.RequiredSeconds
		local remain = math.max(0, rw.RequiredSeconds - (snap.SessionSeconds or 0))
		local card = makeRowCard(56, if ready then Theme.Colors.StrokeGold else Theme.Colors.StrokeSoft)
		Components.MakeLabel({
			Text = `{rw.Label} Gift — +{rw.RewardEnergy} ⚡  +{rw.RewardShards} 💎`
				.. (if rw.BonusBadge then "  + [AURORA SPARK] Tag" else ""),
			Size = UDim2.new(0.68, 0, 1, 0),
			Font = Theme.Fonts.Body,
			TextSize = 13,
			Parent = card,
		})
		Components.MakeNeonButton({
			Name = `PT_{rw.Id}`,
			Text = if claimed then "CLAIMED ✓" elseif ready then "CLAIM!" else MathUtil.FormatTimer(remain),
			Size = UDim2.new(0.26, 0, 0, 36),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Color = if ready then Theme.Colors.AccentGold else Theme.Colors.AccentMuted,
			TextColor = if ready then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 12,
			Parent = card,
			OnClick = function()
				if ready and cbs.OnClaimPlaytimeReward then
					cbs.OnClickSound()
					cbs.OnClaimPlaytimeReward(rw.Id)
				end
			end,
		})
	end

	-- v2.1.0-rc1: Free permanent Career Milestones (zero P2W!)
	makeSectionHeader("🏆 CAREER MILESTONES (100% FREE)", Theme.Colors.AccentGold)
	local claimedMsMap: { [string]: boolean } = {}
	for _, id in ipairs(snap.ClaimedMilestones or {}) do
		claimedMsMap[id] = true
	end
	local codexCount = 0
	for _, disc in pairs(snap.Codex or {}) do
		if disc then
			codexCount += 1
		end
	end
	local upgSum = 0
	for _, lvl in pairs((snap.Upgrades or {}) :: { [string]: number }) do
		if type(lvl) == "number" and lvl > 1 then
			upgSum += math.floor(lvl - 1)
		end
	end
	for _, ms in ipairs(QuestsConfig.CareerMilestones) do
		local cur = 0
		if ms.StatKey == "CreaturesCollected" then
			cur = math.max(snap.Stats.TotalCreaturesCollected or 0, #snap.Creatures)
		elseif ms.StatKey == "TotalEnergyEarned" then
			cur = math.floor(snap.Stats.TotalEnergyEarned or 0)
		elseif ms.StatKey == "UpgradesPurchased" then
			cur = upgSum
		elseif ms.StatKey == "FusionsCompleted" then
			cur = snap.Stats.TotalFusions or 0
		elseif ms.StatKey == "CodexCount" then
			cur = codexCount
		end
		local claimed = claimedMsMap[ms.Id] == true
			or (snap.Trophies ~= nil and snap.Trophies[`ms:{ms.Id}`] == true)
		local ready = (not claimed) and (cur >= ms.Target)
		local card = makeRowCard(66, if ready then Theme.Colors.StrokeGold else Theme.Colors.StrokeSoft)
		Components.MakeLabel({
			Text = `{ms.Icon} {ms.Title} — {ms.Description}`,
			Size = UDim2.new(0.70, 0, 0, 22),
			Font = Theme.Fonts.Heading,
			TextSize = 12,
			Color = if claimed then Theme.Colors.AccentEmerald else Theme.Colors.TextPrimary,
			Parent = card,
		})
		Components.MakeLabel({
			Text = `{MathUtil.FormatCompact(math.min(cur, ms.Target))} / {MathUtil.FormatCompact(ms.Target)}  •  +{MathUtil.FormatCompact(
				ms.RewardEnergy
			)} ⚡  +{ms.RewardShards} 💎{if ms.RewardBadge then `  •  🏷 {ms.RewardBadge}` else ""}`,
			Position = UDim2.fromOffset(0, 22),
			Size = UDim2.new(0.70, 0, 0, 16),
			Font = Theme.Fonts.Body,
			TextSize = 10,
			Color = Theme.Colors.AccentGold,
			Parent = card,
		})
		local mBg, mFill = Components.MakeProgressBar(
			card,
			UDim2.new(0.68, 0, 0, 8),
			if claimed then Theme.Colors.AccentEmerald else Theme.Colors.AccentGold
		)
		mBg.Position = UDim2.new(0, 0, 1, -10)
		mFill.Size = UDim2.fromScale(math.clamp(cur / math.max(1, ms.Target), 0, 1), 1)
		Components.MakeNeonButton({
			Name = `MS_{ms.Id}`,
			Text = if claimed then "CLAIMED ✓" elseif ready then "CLAIM!" else "LOCKED",
			Size = UDim2.new(0.25, 0, 0, 36),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Color = if ready then Theme.Colors.AccentGold else Theme.Colors.AccentMuted,
			TextColor = if ready then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 11,
			Parent = card,
			OnClick = function()
				if ready and cbs.OnClaimMilestone then
					cbs.OnClickSound()
					cbs.OnClaimMilestone(ms.Id)
				end
			end,
		})
	end
end

local function renderShopPanel(snap: Types.ClientStateSnapshot)
	local reducedMotion = snap.Accessibility ~= nil and snap.Accessibility.ReducedMotion == true
	local prisms = snap.CosmeticPrisms or 0
	local paidCd = snap.PaidEventCooldownRemaining or 0
	local paidUsed = snap.PaidEventHourlyUsed or 0
	local trials = snap.ActivePassTrials or {}
	local ownedPassMap: { [string]: boolean } = {}
	for _, k in ipairs(snap.OwnedPasses or {}) do
		ownedPassMap[k] = true
	end

	local notice = makeRowCard(74, Theme.Colors.StrokeSuccess)
	Components.MakeLabel({
		Text = `✓ FAIR PLAY PROMISE: 100% cosmetic & shared server fun  •  Zero Pay-to-Win  •  Zero paid lootboxes\n⚡ {MathUtil.FormatCompact(
			snap.Energy
		)}  •  💎 {MathUtil.FormatCompact(snap.Shards)}  •  💠 {MathUtil.FormatCompact(prisms)} Prisms  •  Events: {paidUsed}/2 hr{if paidCd
				> 0
			then ` (CD {MathUtil.FormatTimer(paidCd)})`
			else " (Ready)"}`,
		Size = UDim2.new(0.72, 0, 1, 0),
		Font = Theme.Fonts.Body,
		TextSize = 11,
		Color = Theme.Colors.AccentEmerald,
		Parent = notice,
	})
	Components.MakeNeonButton({
		Name = "BtnRestorePurchases",
		Text = "🔄 RESTORE\nPURCHASES",
		Size = UDim2.new(0.25, 0, 0, 44),
		Position = UDim2.new(1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Color = Theme.Colors.AccentCyan,
		TextColor = Theme.Colors.TextDark,
		TextSize = 10,
		Parent = notice,
		OnClick = function()
			cbs.OnClickSound()
			if cbs.OnRestorePurchases then
				cbs.OnRestorePurchases()
			end
		end,
	})

	-- Shop category filter bar
	local filterBar = Instance.new("Frame")
	filterBar.BackgroundTransparency = 1
	filterBar.Size = UDim2.new(1, 0, 0, 36)
	filterBar.Parent = scrollFrame
	local fLay = Instance.new("UIListLayout")
	fLay.FillDirection = Enum.FillDirection.Horizontal
	fLay.Padding = UDim.new(0, 6)
	fLay.Parent = filterBar
	for _, cat in ipairs({
		{ Id = "ALL", Label = `ALL ({Monetization.GetTotalCatalogCount()})` },
		{ Id = "PASSES", Label = `👑 PASSES ({#Monetization.GamePassOrder})` },
		{ Id = "PRISMS", Label = `💠 COSMETICS ({#Monetization.DevProductOrder - 3})` },
		{ Id = "EVENTS", Label = "🌟 EVENTS (3)" },
	}) do
		local act = (shopCategory == cat.Id)
		Components.MakeNeonButton({
			Name = `ShopCat_{cat.Id}`,
			Text = cat.Label,
			Size = UDim2.new(0.24, -4, 0, 34),
			Color = if act then Theme.Colors.AccentGold else Theme.Colors.AccentMuted,
			TextColor = if act then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 11,
			Parent = filterBar,
			OnClick = function()
				cbs.OnClickSound()
				shopCategory = cat.Id
				PanelsController.Refresh()
			end,
		})
	end

	if shopCategory == "ALL" or shopCategory == "PASSES" then
		makeSectionHeader("👑 GAME PASSES (COSMETIC & VIP — 7 PASSES)", Theme.Colors.AccentGold)
		for _, key in ipairs(Monetization.GamePassOrder) do
			local def = Monetization.GamePasses[key]
			local configured = def.GamePassId > 0
			local isOwned = ownedPassMap[key] == true
			local trialRem = trials[key]
			local card =
				makeRowCard(78, if isOwned then Theme.Colors.StrokeSuccess else Theme.Colors.StrokeGold)
			local tagText = if def.BadgeTag then `  [{def.BadgeTag}]` else ""
			local statusTag = if isOwned
				then "  ✓ OWNED"
				elseif trialRem and trialRem > 0 then `  ⏱ TRIAL ({MathUtil.FormatTimer(trialRem)})`
				else ""
			Components.MakeLabel({
				Text = `{def.Name}{tagText}{statusTag}`,
				Size = UDim2.new(0.68, 0, 0, 22),
				Font = Theme.Fonts.Heading,
				TextSize = 14,
				Color = if isOwned then Theme.Colors.AccentEmerald else Theme.Colors.AccentGold,
				Parent = card,
			})
			Components.MakeLabel({
				Text = def.Description,
				Position = UDim2.fromOffset(0, 24),
				Size = UDim2.new(0.68, 0, 0, 36),
				Font = Theme.Fonts.Regular,
				TextSize = 12,
				Color = Theme.Colors.TextSecondary,
				Parent = card,
			})
			local priceNum = livePriceCache[`gp_{def.GamePassId}`] or def.SuggestedRobuxPrice
			local btn = Components.MakeNeonButton({
				Name = `Pass_{key}`,
				Text = if isOwned then "OWNED ✓" elseif configured then `R$ {priceNum}` else "UNAVAILABLE",
				Size = UDim2.new(0.28, 0, 0, 48),
				Position = UDim2.new(1, 0, 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				Color = if isOwned
					then Theme.Colors.AccentEmerald
					elseif configured then Theme.Colors.AccentGold
					else Theme.Colors.AccentMuted,
				TextColor = if isOwned or configured then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
				TextSize = 12,
				Parent = card,
				OnClick = function()
					cbs.OnClickSound()
					if isOwned then
						return
					end
					if rootGuiRef and configured then
						ExpansionPanels.ShowPurchaseConfirm(
							rootGuiRef,
							def.Name,
							`R$ {livePriceCache[`gp_{def.GamePassId}`] or def.SuggestedRobuxPrice}`,
							def.Description,
							"Permanent account-wide Game Pass • Dynamic Regional Pricing applies.",
							reducedMotion,
							function()
								cbs.OnBuyPass(key)
							end
						)
					else
						cbs.OnBuyPass(key)
					end
				end,
			})
			if configured and not isOwned then
				getDisplayPriceAsync(
					`gp_{def.GamePassId}`,
					def.GamePassId,
					Enum.InfoType.GamePass,
					def.SuggestedRobuxPrice,
					btn
				)
			end
		end
	end

	if shopCategory == "ALL" or shopCategory == "PRISMS" or shopCategory == "EVENTS" then
		makeSectionHeader(
			"🌟 OPTIONAL DEVELOPER PRODUCTS (DIRECT PRISMS & SHARED EVENTS)",
			Theme.Colors.AccentCyan
		)
		for _, key in ipairs(Monetization.DevProductOrder) do
			local def = Monetization.DevProducts[key]
			local isEvent = string.sub(key, 1, 7) == "SERVER_"
			local show = (shopCategory == "ALL")
				or (shopCategory == "EVENTS" and isEvent)
				or (shopCategory == "PRISMS" and not isEvent)
			if show then
				local configured = def.ProductId > 0
				local eventBlocked = isEvent and (paidCd > 0 or paidUsed >= 2)
				local card = makeRowCard(76, Theme.Colors.StrokeCyan)
				local tagText = if def.BadgeTag then `  [{def.BadgeTag}]` else ""
				Components.MakeLabel({
					Text = `{def.Name}{tagText}`,
					Size = UDim2.new(0.68, 0, 0, 22),
					Font = Theme.Fonts.Heading,
					TextSize = 14,
					Color = Theme.Colors.AccentCyan,
					Parent = card,
				})
				Components.MakeLabel({
					Text = def.Description,
					Position = UDim2.fromOffset(0, 24),
					Size = UDim2.new(0.68, 0, 0, 36),
					Font = Theme.Fonts.Regular,
					TextSize = 12,
					Color = Theme.Colors.TextSecondary,
					Parent = card,
				})
				local pNum = livePriceCache[`dp_{def.ProductId}`] or def.SuggestedRobuxPrice
				local btn = Components.MakeNeonButton({
					Name = `Prod_{key}`,
					Text = if eventBlocked
						then (if paidUsed >= 2 then "LIMIT 2/HR" else `WAIT {MathUtil.FormatTimer(paidCd)}`)
						elseif configured then `R$ {pNum}`
						else "UNAVAILABLE",
					Size = UDim2.new(0.28, 0, 0, 48),
					Position = UDim2.new(1, 0, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5),
					Color = if eventBlocked
						then Theme.Colors.AccentMuted
						elseif configured then Theme.Colors.AccentCyan
						else Theme.Colors.AccentMuted,
					TextColor = if configured and not eventBlocked
						then Theme.Colors.TextDark
						else Theme.Colors.TextPrimary,
					TextSize = 12,
					Parent = card,
					OnClick = function()
						cbs.OnClickSound()
						if rootGuiRef and configured and not eventBlocked then
							local extra = if isEvent
								then "Shared server gift — EVERY player in this server enjoys the event! (Fair cap: 1 per 10m, 2/hr)"
								else "Exact Cosmetic Prism amount shown — zero random chances, Cosmetic-only!"
							ExpansionPanels.ShowPurchaseConfirm(
								rootGuiRef,
								def.Name,
								`R$ {livePriceCache[`dp_{def.ProductId}`] or def.SuggestedRobuxPrice}`,
								def.Description,
								extra,
								reducedMotion,
								function()
									cbs.OnBuyProduct(key)
								end
							)
						else
							cbs.OnBuyProduct(key)
						end
					end,
				})
				if configured and not eventBlocked then
					getDisplayPriceAsync(
						`dp_{def.ProductId}`,
						def.ProductId,
						Enum.InfoType.Product,
						def.SuggestedRobuxPrice,
						btn
					)
				end
			end
		end
	end
end

local function renderSettingsPanel(snap: Types.ClientStateSnapshot)
	makeSectionHeader("📖 TUTORIAL & GUIDE [H]", Theme.Colors.AccentGold)
	local tutCard = makeRowCard(58, Theme.Colors.StrokeGold)
	Components.MakeLabel({
		Text = if snap.TutorialCompleted
			then "Interaktives Tutorial abgeschlossen ✓ — jederzeit erneut öffnen oder wiederholen!"
			else `Interaktives Tutorial aktiv (Schritt {snap.OnboardingStep}/5) — Taste [H]`,
		Size = UDim2.new(0.54, 0, 1, 0),
		Font = Theme.Fonts.Body,
		TextSize = 12,
		Color = Theme.Colors.AccentGold,
		Parent = tutCard,
	})
	Components.MakeNeonButton({
		Name = "SettingsOpenTutBtn",
		Text = "📖 GUIDE [H]",
		Size = UDim2.new(0.21, 0, 0, 36),
		Position = UDim2.new(0.77, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Color = Theme.Colors.AccentCyan,
		TextColor = Theme.Colors.TextDark,
		TextSize = 11,
		Parent = tutCard,
		OnClick = function()
			cbs.OnClickSound()
			PanelsController.Toggle("")
			if cbs.OnOpenTutorial then
				cbs.OnOpenTutorial()
			end
		end,
	})
	Components.MakeNeonButton({
		Name = "SettingsReplayTutBtn",
		Text = "↺ REPLAY",
		Size = UDim2.new(0.21, 0, 0, 36),
		Position = UDim2.new(1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Color = Theme.Colors.AccentGold,
		TextColor = Theme.Colors.TextDark,
		TextSize = 11,
		Parent = tutCard,
		OnClick = function()
			cbs.OnClickSound()
			if cbs.OnRestartTutorial then
				cbs.OnRestartTutorial()
			end
		end,
	})

	makeSectionHeader("⚙ SETTINGS & PERFORMANCE", Theme.Colors.AccentCyan)

	-- v3.0.0-rc2: Explicit 3-tier Graphics Profile selector (LOW / MEDIUM / HIGH)
	-- Keeps nearby creature movement smooth on ALL profiles while scaling GPU LOD & lights!
	local curProfile: string = if snap.Settings.GraphicsProfile == "LOW"
			or snap.Settings.GraphicsProfile == "HIGH"
		then snap.Settings.GraphicsProfile :: string
		elseif snap.Settings.LowGraphicsMode then "LOW"
		else "MEDIUM"
	local profCard = makeRowCard(64)
	Components.MakeLabel({
		Text = "Graphics Profile (Athlon/GT 1030/Mobile)",
		Size = UDim2.new(0.46, 0, 0.52, 0),
		Font = Theme.Fonts.Title,
		TextSize = 12,
		Parent = profCard,
	})
	Components.MakeLabel({
		Text = if curProfile == "LOW"
			then "Max FPS • Smooth nearby creatures • 4 lights"
			elseif curProfile == "HIGH" then "Full articulated limbs • 20 lights • 235st view"
			else "Balanced LOD • Smooth nearby • 10 lights",
		Size = UDim2.new(0.46, 0, 0.44, 0),
		Position = UDim2.new(0, 0, 0.52, 0),
		Font = Theme.Fonts.Body,
		TextSize = 10,
		Color = Theme.Colors.TextSecondary,
		Parent = profCard,
	})
	local profileModes = {
		{ Id = "LOW", Label = "LOW", X = 0.48 },
		{ Id = "MEDIUM", Label = "MED", X = 0.655 },
		{ Id = "HIGH", Label = "HIGH", X = 0.83 },
	}
	for _, pm in ipairs(profileModes) do
		local active = (curProfile == pm.Id)
		Components.MakeNeonButton({
			Name = `Set_GraphicsProfile_{pm.Id}`,
			Text = pm.Label,
			Size = UDim2.new(0.165, 0, 0, 34),
			Position = UDim2.new(pm.X, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Color = if active then Theme.Colors.AccentCyan else Theme.Colors.AccentMuted,
			TextColor = if active then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 12,
			Parent = profCard,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnUpdateSetting("GraphicsProfile", pm.Id)
			end,
		})
	end

	local toggles = {
		{ Key = "MusicEnabled", Label = "Ambient Music", Value = snap.Settings.MusicEnabled },
		{
			Key = "LowGraphicsMode",
			Label = "Mobile Low-GFX Mode (Higher FPS)",
			Value = snap.Settings.LowGraphicsMode,
		},
		{
			Key = "CameraShakeEnabled",
			Label = "Meteor Camera Shake",
			Value = snap.Settings.CameraShakeEnabled,
		},
		{
			Key = "VisitorsAllowed",
			Label = "Allow Friendly Visitor Bell Chimes",
			Value = snap.Settings.VisitorsAllowed,
		},
	}
	for _, t in ipairs(toggles) do
		local card = makeRowCard(52)
		Components.MakeLabel({
			Text = t.Label,
			Size = UDim2.new(0.68, 0, 1, 0),
			Font = Theme.Fonts.Body,
			TextSize = 14,
			Parent = card,
		})
		Components.MakeNeonButton({
			Name = `Set_{t.Key}`,
			Text = if t.Value then "ON" else "OFF",
			Size = UDim2.new(0.24, 0, 0, 34),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Color = if t.Value then Theme.Colors.AccentEmerald else Theme.Colors.AccentMuted,
			TextColor = if t.Value then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			Parent = card,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnUpdateSetting(t.Key, not t.Value)
			end,
		})
	end

	makeSectionHeader("🔊 AUDIO VOLUME MIXER (4 CHANNELS)", Theme.Colors.AccentCyan)
	local sAny: any = snap.Settings
	local volChannels = {
		{
			Key = "SfxVolume",
			Label = "SFX",
			Value = if type(sAny.SfxVolume) == "number" then sAny.SfxVolume else 0.80,
		},
		{
			Key = "MusicVolume",
			Label = "Music",
			Value = if type(sAny.MusicVolume) == "number" then sAny.MusicVolume else 0.65,
		},
		{
			Key = "UiVolume",
			Label = "UI",
			Value = if type(sAny.UiVolume) == "number" then sAny.UiVolume else 0.80,
		},
		{
			Key = "EnvVolume",
			Label = "Biome",
			Value = if type(sAny.EnvVolume) == "number" then sAny.EnvVolume else 0.70,
		},
	}
	local mixerCard = makeRowCard(56, Theme.Colors.StrokeSoft)
	local mixerBar = Instance.new("Frame")
	mixerBar.BackgroundTransparency = 1
	mixerBar.Size = UDim2.fromScale(1, 1)
	mixerBar.Parent = mixerCard
	local mixLayout = Instance.new("UIListLayout")
	mixLayout.FillDirection = Enum.FillDirection.Horizontal
	mixLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	mixLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	mixLayout.Padding = UDim.new(0, 6)
	mixLayout.Parent = mixerBar
	for _, vc in ipairs(volChannels) do
		local pct = math.floor(math.clamp(vc.Value, 0, 1) * 100 + 0.5)
		local nextStep = if pct < 25
			then 0.25
			elseif pct < 50 then 0.50
			elseif pct < 75 then 0.75
			elseif pct < 100 then 1.00
			else 0.00
		Components.MakeNeonButton({
			Name = `Vol_{vc.Key}`,
			Text = `{vc.Label}: {pct}%`,
			Size = UDim2.new(0.235, 0, 0, 36),
			Color = if pct > 0 then Theme.Colors.AccentCyan else Theme.Colors.AccentMuted,
			TextColor = if pct > 0 then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 11,
			Parent = mixerBar,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnUpdateSetting(vc.Key, nextStep)
			end,
		})
	end

	makeSectionHeader("🎵 BASE SYNTH MOODS (COSMETIC)", Theme.Colors.AccentMagenta)
	local moodRow = makeRowCard(56, Theme.Colors.StrokeSoft)
	local moodBar = Instance.new("Frame")
	moodBar.BackgroundTransparency = 1
	moodBar.Size = UDim2.fromScale(1, 1)
	moodBar.Parent = moodRow
	local mLayout = Instance.new("UIListLayout")
	mLayout.FillDirection = Enum.FillDirection.Horizontal
	mLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	mLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	mLayout.Padding = UDim.new(0, 6)
	mLayout.Parent = moodBar
	for _, m in ipairs({
		{ Id = "cyber_chill", Label = "Cyber Chill" },
		{ Id = "solar_dusk", Label = "Solar Dusk" },
		{ Id = "cryo_aurora", Label = "Cryo Aurora" },
		{ Id = "void_pulse", Label = "Void Pulse" },
	}) do
		local isActive = snap.Cosmetics.ActiveAudioMood == m.Id
		local locked = (m.Id ~= "cyber_chill") and not snap.HasAudioRadio
		Components.MakeNeonButton({
			Name = `Mood_{m.Id}`,
			Text = if isActive then `✓ {m.Label}` elseif locked then `🔒 {m.Label}` else m.Label,
			Size = UDim2.new(0.24, 0, 0, 34),
			Color = if isActive then Theme.Colors.AccentMagenta else Theme.Colors.AccentMuted,
			TextColor = Theme.Colors.TextPrimary,
			TextSize = 10,
			Parent = moodBar,
			OnClick = function()
				cbs.OnClickSound()
				if cbs.OnEquipAudioMood then
					cbs.OnEquipAudioMood(m.Id)
				end
			end,
		})
	end

	makeSectionHeader("💬 QUICK PLAYER FEEDBACK", Theme.Colors.AccentGold)
	local fbCard = makeRowCard(120, Theme.Colors.StrokeGold)
	local box = Instance.new("TextBox")
	box.PlaceholderText = "Optional short idea or bug note (max 200 chars)..."
	box.Text = ""
	box.Size = UDim2.new(1, 0, 0, 42)
	box.BackgroundColor3 = Theme.Colors.PanelBg
	box.TextColor3 = Theme.Colors.TextPrimary
	box.PlaceholderColor3 = Theme.Colors.TextSecondary
	box.Font = Theme.Fonts.Regular
	box.TextSize = 13
	box.ClearTextOnFocus = false
	box.Parent = fbCard
	Components.AddCorner(box, Theme.Radii.Small)
	Components.AddPadding(box, 10, 4)

	local btnBar = Instance.new("Frame")
	btnBar.BackgroundTransparency = 1
	btnBar.Position = UDim2.fromOffset(0, 54)
	btnBar.Size = UDim2.new(1, 0, 0, 42)
	btnBar.Parent = fbCard
	local hLayout = Instance.new("UIListLayout")
	hLayout.FillDirection = Enum.FillDirection.Horizontal
	hLayout.Padding = UDim.new(0, 8)
	hLayout.Parent = btnBar

	local presets = {
		{ Cat = "LoveIt", Text = "⭐ Love It!", Col = Theme.Colors.AccentEmerald, Rating = 5 },
		{ Cat = "CreatureIdea", Text = "🐾 Idea", Col = Theme.Colors.AccentCyan, Rating = 5 },
		{ Cat = "BugReport", Text = "🐞 Bug", Col = Theme.Colors.AccentDanger, Rating = 3 },
	}
	for _, pr in ipairs(presets) do
		Components.MakeNeonButton({
			Name = `FB_{pr.Cat}`,
			Text = pr.Text,
			Size = UDim2.new(0.32, 0, 1, 0),
			Color = pr.Col,
			TextSize = 12,
			Parent = btnBar,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnSubmitFeedback(pr.Cat, pr.Rating, string.sub(box.Text, 1, 200))
				box.Text = ""
			end,
		})
	end

	makeSectionHeader("🏆 STATS & TROPHIES", Theme.Colors.AccentEmerald)
	local stCard = makeRowCard(62)
	Components.MakeLabel({
		Text = `Total Earned: ⚡ {MathUtil.FormatCompact(snap.Stats.TotalEnergyEarned)}  •  Fusions: {snap.Stats.TotalFusions}  •  Raids Won: {snap.Stats.TotalRaidsWon}  •  Defended: {snap.Stats.TotalRaidsDefended}  •  Bosses: {snap.Stats.TotalBossesDefeated}`,
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Regular,
		TextSize = 12,
		Color = Theme.Colors.TextSecondary,
		AlignX = Enum.TextXAlignment.Center,
		Parent = stCard,
	})
end

local function buildExpansionCallbacks(): ExpansionPanels.ExpansionCallbacks
	return {
		OnToggleLock = cbs.OnToggleLock,
		OnToggleFavorite = function(uid)
			if cbs.OnToggleFavorite then
				cbs.OnToggleFavorite(uid)
			end
		end,
		OnBulkLockRarity = function(minOrder)
			if cbs.OnBulkLockRarity then
				cbs.OnBulkLockRarity(minOrder)
			end
		end,
		OnSetInventorySort = function(mode)
			if cbs.OnSetInventorySort then
				cbs.OnSetInventorySort(mode)
			end
		end,
		OnDeploy = cbs.OnDeploy,
		OnUnequip = cbs.OnUnequip,
		OnApplyCreatureSkin = function(uid, skinId)
			if cbs.OnApplyCreatureSkin then
				cbs.OnApplyCreatureSkin(uid, skinId)
			end
		end,
		OnCraftItem = function(recipeId)
			if cbs.OnCraftItem then
				cbs.OnCraftItem(recipeId)
			end
		end,
		OnClanAction = function(action, a1, a2)
			if cbs.OnClanAction then
				cbs.OnClanAction(action, a1, a2)
			end
		end,
		OnWorldTeleport = function(worldId, mode)
			if cbs.OnWorldTeleport then
				cbs.OnWorldTeleport(worldId, mode)
			end
		end,
		OnFastTravelBiome = function(worldId)
			if cbs.OnFastTravelBiome then
				cbs.OnFastTravelBiome(worldId)
			end
		end,
		OnUpdateAccessibility = function(key, val)
			if cbs.OnUpdateAccessibility then
				cbs.OnUpdateAccessibility(key, val)
			end
		end,
		OnTogglePvpOptIn = function(enabled)
			if cbs.OnTogglePvpOptIn then
				cbs.OnTogglePvpOptIn(enabled)
			end
		end,
		OnChallengePvpDuel = function(targetUid)
			if cbs.OnChallengePvpDuel then
				cbs.OnChallengePvpDuel(targetUid)
			end
		end,
		OnPartyAction = function(action, arg)
			if cbs.OnPartyAction then
				cbs.OnPartyAction(action, arg)
			end
		end,
		OnSocialPing = function(kind, targetUid)
			if cbs.OnSocialPing then
				cbs.OnSocialPing(kind, targetUid)
			end
		end,
		OnTriggerEmote = function(emote)
			if cbs.OnTriggerEmote then
				cbs.OnTriggerEmote(emote)
			end
		end,
		OnRefreshRequested = function()
			PanelsController.Refresh()
		end,
		OnClickSound = cbs.OnClickSound,
	}
end

local modalConstraintRef: UISizeConstraint? = nil
local modalViewportConn: RBXScriptConnection? = nil
local modalTargetPos: UDim2 = UDim2.fromScale(0.5, 0.49)
local modalTargetAnchor: Vector2 = Vector2.new(0.5, 0.5)

function PanelsController.ApplyResponsiveLayout(vw: number, vh: number)
	if not container then
		return
	end
	local width = math.max(320, vw)
	local height = math.max(320, vh)
	local isPortrait = width < 600
	local isShortLandscape = (not isPortrait) and height <= 460
	if isPortrait then
		local mw = math.clamp(width - 24, 300, 480)
		local mh = math.clamp(height - 156, 300, 620)
		container.Size = UDim2.fromOffset(mw, mh)
		modalTargetAnchor = Vector2.new(0.5, 0)
		modalTargetPos = UDim2.new(0.5, 0, 0, 64)
		if modalConstraintRef then
			modalConstraintRef.MinSize = Vector2.new(300, 280)
			modalConstraintRef.MaxSize = Vector2.new(480, 620)
		end
	elseif isShortLandscape then
		local mw = math.clamp(width - 64, 320, 760)
		local mh = math.clamp(height - 68, 250, 380)
		container.Size = UDim2.fromOffset(mw, mh)
		modalTargetAnchor = Vector2.new(0.5, 0)
		modalTargetPos = UDim2.new(0.5, 0, 0, 58)
		if modalConstraintRef then
			modalConstraintRef.MinSize = Vector2.new(320, 240)
			modalConstraintRef.MaxSize = Vector2.new(760, 380)
		end
	else
		container.Size = UDim2.new(0.70, 0, 0.74, 0)
		modalTargetAnchor = Vector2.new(0.5, 0.5)
		modalTargetPos = UDim2.fromScale(0.5, 0.49)
		if modalConstraintRef then
			modalConstraintRef.MinSize = Vector2.new(320, 280)
			modalConstraintRef.MaxSize = Vector2.new(800, 590)
		end
	end
	container.AnchorPoint = modalTargetAnchor
	container.Position = modalTargetPos
end

local function restoreGamepadFocus(targetRoot: Instance?, preferredName: string?, preferredText: string?)
	pcall(function()
		if not targetRoot then
			(GuiService :: any).SelectedObject = nil
			return
		end
		if not UserInputService.GamepadEnabled then
			return
		end
		local fallback: Instance? = nil
		local textMatch: Instance? = nil
		for _, desc in ipairs(targetRoot:GetDescendants()) do
			if
				(desc:IsA("TextButton") or desc:IsA("ImageButton"))
				and (desc :: any).Visible ~= false
				and (desc :: any).Selectable ~= false
			then
				if not fallback then
					fallback = desc
				end
				if preferredName and preferredName ~= "" and desc.Name == preferredName then
					if not preferredText or (desc:IsA("TextButton") and desc.Text == preferredText) then
						(GuiService :: any).SelectedObject = desc
						return
					end
					if not textMatch then
						textMatch = desc
					end
				elseif
					preferredText
					and preferredText ~= ""
					and desc:IsA("TextButton")
					and desc.Text == preferredText
				then
					if not textMatch then
						textMatch = desc
					end
				end
			end
		end
		(GuiService :: any).SelectedObject = textMatch or fallback
	end)
end

function PanelsController.Refresh()
	if activePanel == "" or not container or not lastSnapshot or not scrollFrame then
		return
	end
	-- Preserve gamepad focus across live server state-snapshot rebuilds!
	local prevName: string? = nil
	local prevText: string? = nil
	local wasFocusedInPanel = false
	pcall(function()
		local cur = (GuiService :: any).SelectedObject
		if cur then
			local node: any = cur
			while node do
				if node == container then
					wasFocusedInPanel = true
					break
				end
				node = node.Parent
			end
			if wasFocusedInPanel then
				prevName = cur.Name
				if type(cur.Text) == "string" then
					prevText = cur.Text
				end
			end
		end
	end)
	clearContent()
	if titleLabel then
		local titles: { [string]: string } = {
			Base = "🏗 BASE UPGRADES & PRESTIGE",
			Inventory = "🎒 INVENTORY & VAULT MANAGER",
			Codex = `🐾 CREATURES CODEX ({Creatures.GetCount()} SPECIES)`,
			Fusion = "🧬 FUSION EVOLUTION LAB",
			Crafting = "⚒ ZERO-RNG CRAFTING WORKSHOP",
			Clans = "🛡 SOCIAL CLANS & GLOBAL GOAL",
			Worlds = "🌌 12-WORLD ATLAS & TRAVEL",
			Pvp = "⚔ OPTIONAL PVP DUEL ARENA",
			Quests = "🎯 QUESTS, GIFTS & SERVER MISSION",
			Shop = "🛍 FAIR COSMETIC SHOP",
			Accessibility = "♿ ACCESSIBILITY & 13 LANGUAGES",
			Settings = "⚙ SETTINGS, HEALTH & FEEDBACK",
		}
		titleLabel.Text = titles[activePanel] or activePanel
	end

	if activePanel == "Base" then
		renderBasePanel(lastSnapshot)
	elseif activePanel == "Inventory" then
		ExpansionPanels.RenderInventory(scrollFrame, lastSnapshot, buildExpansionCallbacks())
	elseif activePanel == "Codex" then
		renderCodexPanel(lastSnapshot)
	elseif activePanel == "Fusion" then
		renderFusionPanel(lastSnapshot)
	elseif activePanel == "Crafting" then
		ExpansionPanels.RenderCrafting(scrollFrame, lastSnapshot, buildExpansionCallbacks())
	elseif activePanel == "Clans" then
		ExpansionPanels.RenderClans(scrollFrame, lastSnapshot, buildExpansionCallbacks())
	elseif activePanel == "Worlds" then
		ExpansionPanels.RenderWorlds(scrollFrame, lastSnapshot, buildExpansionCallbacks())
	elseif activePanel == "Pvp" then
		ExpansionPanels.RenderPvp(scrollFrame, lastSnapshot, buildExpansionCallbacks())
	elseif activePanel == "Quests" then
		renderQuestsPanel(lastSnapshot)
	elseif activePanel == "Shop" then
		renderShopPanel(lastSnapshot)
	elseif activePanel == "Accessibility" then
		ExpansionPanels.RenderAccessibility(scrollFrame, lastSnapshot, buildExpansionCallbacks())
	elseif activePanel == "Settings" then
		renderSettingsPanel(lastSnapshot)
	end

	if wasFocusedInPanel then
		local needsRestore = false
		pcall(function()
			local cur = (GuiService :: any).SelectedObject
			if not cur or cur.Parent == nil then
				needsRestore = true
			end
		end)
		if needsRestore then
			restoreGamepadFocus(container, prevName, prevText)
		end
	end
end

function PanelsController.IsOpen(): boolean
	return activePanel ~= ""
end

function PanelsController.GetActivePanel(): string
	return activePanel
end

function PanelsController.GetRegisteredPanels(): { string }
	return PANEL_CYCLE_ORDER
end

function PanelsController.CloseConfirmModal(): boolean
	local closed = ExpansionPanels.CloseConfirmModal()
	if closed and activePanel ~= "" and container then
		restoreGamepadFocus(container, nil, nil)
	end
	return closed
end

function PanelsController.CyclePanel(delta: number)
	if activePanel == "" then
		PanelsController.Toggle(PANEL_CYCLE_ORDER[1])
		return
	end
	local curIdx = 1
	for i, name in ipairs(PANEL_CYCLE_ORDER) do
		if name == activePanel then
			curIdx = i
			break
		end
	end
	local nextIdx = ((curIdx - 1 + delta) % #PANEL_CYCLE_ORDER) + 1
	activePanel = "" -- force switch rather than closing
	PanelsController.Toggle(PANEL_CYCLE_ORDER[nextIdx])
end

local function setGamepadFocus(targetRoot: Instance?)
	pcall(function()
		if not targetRoot then
			(GuiService :: any).SelectedObject = nil
			return
		end
		if not UserInputService.GamepadEnabled then
			return
		end
		for _, desc in ipairs(targetRoot:GetDescendants()) do
			if
				(desc:IsA("TextButton") or desc:IsA("ImageButton"))
				and (desc :: any).Visible ~= false
				and (desc :: any).Selectable ~= false
			then
				(GuiService :: any).SelectedObject = desc
				return
			end
		end
	end)
end

function PanelsController.Toggle(panelName: string)
	if not container then
		return
	end
	if panelName == "" or activePanel == panelName then
		activePanel = ""
		container.Visible = false
		if backdropRef then
			backdropRef.Visible = false
		end
		setGamepadFocus(nil)
		return
	end
	activePanel = panelName
	container.Visible = true
	if backdropRef then
		backdropRef.Visible = true
	end
	-- Smooth spring entrance via vendored fraktality/spr (honors ReducedMotion!)
	local reduced = lastSnapshot ~= nil
		and lastSnapshot.Accessibility ~= nil
		and lastSnapshot.Accessibility.ReducedMotion == true
	local modalScale = container:FindFirstChild("ModalPopScale")
	container.AnchorPoint = modalTargetAnchor
	if not reduced and spr and type(spr.target) == "function" then
		container.Position = UDim2.new(
			modalTargetPos.X.Scale,
			modalTargetPos.X.Offset,
			modalTargetPos.Y.Scale,
			modalTargetPos.Y.Offset + 18
		)
		if modalScale and modalScale:IsA("UIScale") then
			modalScale.Scale = 0.94
		end
		pcall(function()
			spr.target(container, 0.78, 7.2, { Position = modalTargetPos })
			if modalScale and modalScale:IsA("UIScale") then
				spr.target(modalScale, 0.80, 7.6, { Scale = 1.0 })
			end
		end)
	else
		container.Position = modalTargetPos
		if modalScale and modalScale:IsA("UIScale") then
			modalScale.Scale = 1.0
		end
	end
	PanelsController.Refresh()
	setGamepadFocus(container)
end

function PanelsController.SetSnapshot(snap: Types.ClientStateSnapshot)
	lastSnapshot = snap
	if activePanel ~= "" then
		PanelsController.Refresh()
	end
end

function PanelsController.Init(parentGui: ScreenGui, callbacks: PanelCallbacks)
	cbs = callbacks
	rootGuiRef = parentGui

	-- v3.0.0-rc5: Soft non-blocking dim scrim behind all 12 modal panels for crisp readability over sunlit world
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "ModalBackdrop"
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Selectable = false
	backdrop.BackgroundColor3 = Color3.fromRGB(10, 16, 30)
	backdrop.BackgroundTransparency = 0.48
	backdrop.BorderSizePixel = 0
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.ZIndex = 18
	backdrop.Visible = false
	backdrop.Parent = parentGui
	backdropRef = backdrop
	backdrop.Activated:Connect(function()
		PanelsController.Toggle("")
	end)

	local panel = Components.MakeGlassPanel({
		Name = "ModalPanel",
		Size = UDim2.new(0.70, 0, 0.74, 0),
		Position = UDim2.fromScale(0.5, 0.49),
		StrokeColor = Theme.Colors.StrokeGold,
		Transparency = 0.06,
		Parent = parentGui,
	})
	panel:SetAttribute("PanelPolishVersion", "rc5")
	panel.Visible = false
	panel.ZIndex = 20
	container = panel

	local popScale = Instance.new("UIScale")
	popScale.Name = "ModalPopScale"
	popScale.Scale = 1.0
	popScale.Parent = panel

	local sizeConstraint = Instance.new("UISizeConstraint")
	sizeConstraint.MinSize = Vector2.new(320, 280)
	sizeConstraint.MaxSize = Vector2.new(800, 590)
	sizeConstraint.Parent = panel
	modalConstraintRef = sizeConstraint

	if modalViewportConn then
		pcall(function()
			modalViewportConn:Disconnect()
		end)
		modalViewportConn = nil
	end
	local cam = workspace.CurrentCamera
	local initVp = if cam
			and cam.ViewportSize
			and cam.ViewportSize.X > 0
		then cam.ViewportSize
		else Vector2.new(1280, 720)
	PanelsController.ApplyResponsiveLayout(initVp.X, initVp.Y)
	if cam and type((cam :: any).GetPropertyChangedSignal) == "function" then
		local okConn, conn = pcall(function()
			return cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				local vp = cam.ViewportSize
				if vp and vp.X > 0 and vp.Y > 0 then
					PanelsController.ApplyResponsiveLayout(vp.X, vp.Y)
				end
			end)
		end)
		if okConn and conn then
			modalViewportConn = conn
		end
	end

	-- Polished header bar with luminous gradient & bottom gold-cyan accent divider
	local header = Instance.new("Frame")
	header.Name = "PanelHeader"
	header.BackgroundColor3 = Theme.Colors.PanelSurface
	header.Size = UDim2.new(1, 0, 0, 56)
	header.BorderSizePixel = 0
	header.Parent = panel
	Components.AddCorner(header, Theme.Radii.Large)
	Components.AddPadding(header, 16, 6)

	local hGrad = Instance.new("UIGradient")
	hGrad.Rotation = 0
	hGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(46, 68, 114)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(28, 42, 76)),
	})
	hGrad.Parent = header

	local accentBar = Instance.new("Frame")
	accentBar.Name = "HeaderAccentBar"
	accentBar.Size = UDim2.new(1, 0, 0, 3)
	accentBar.Position = UDim2.new(0, 0, 0, 54)
	accentBar.BackgroundColor3 = Theme.Colors.AccentGold
	accentBar.BorderSizePixel = 0
	accentBar.Parent = panel
	local abGrad = Instance.new("UIGradient")
	abGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.Colors.AccentCyan),
		ColorSequenceKeypoint.new(0.5, Theme.Colors.AccentGold),
		ColorSequenceKeypoint.new(1, Theme.Colors.AccentEmerald),
	})
	abGrad.Parent = accentBar

	titleLabel = Components.MakeLabel({
		Name = "Title",
		Text = "PANEL",
		Size = UDim2.new(1, -56, 1, 0),
		Font = Theme.Fonts.Display,
		TextSize = 22,
		Color = Theme.Colors.TextPrimary,
		Parent = header,
	})

	Components.MakeNeonButton({
		Name = "CloseBtn",
		Text = "✕",
		Size = UDim2.fromOffset(40, 40),
		Position = UDim2.new(1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Color = Theme.Colors.AccentDanger,
		TextColor = Theme.Colors.TextPrimary,
		TextSize = 18,
		Parent = header,
		OnClick = function()
			cbs.OnClickSound()
			PanelsController.Toggle("")
		end,
	})

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "ContentScroll"
	scroll.BackgroundTransparency = 1
	scroll.Position = UDim2.fromOffset(0, 58)
	scroll.Size = UDim2.new(1, 0, 1, -66)
	scroll.CanvasSize = UDim2.fromOffset(0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = Theme.Colors.AccentCyan
	scroll.BorderSizePixel = 0
	scroll.Parent = panel
	Components.AddPadding(scroll, 14, 8)

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll

	scrollFrame = scroll
end

return PanelsController
