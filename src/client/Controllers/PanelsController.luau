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

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Types = require(Shared:WaitForChild("Types"))
local Rarities = require(Shared:WaitForChild("Config"):WaitForChild("Rarities"))
local Creatures = require(Shared:WaitForChild("Config"):WaitForChild("Creatures"))
local Upgrades = require(Shared:WaitForChild("Config"):WaitForChild("Upgrades"))
local Monetization = require(Shared:WaitForChild("Config"):WaitForChild("Monetization"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))
local EconomyCalc = require(Shared:WaitForChild("Util"):WaitForChild("EconomyCalc"))

local UI = ReplicatedStorage:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Components = require(UI:WaitForChild("Components"))

export type PanelCallbacks = {
	OnPurchaseUpgrade: (trackId: string) -> (),
	OnApplyTheme: (themeId: string) -> (),
	OnToggleDecor: (decorId: string) -> (),
	OnTriggerPrestige: () -> (),
	OnToggleLock: (uid: string) -> (),
	OnDeploy: (uid: string) -> (),
	OnUnequip: (uid: string) -> (),
	OnFuse: (uids: { string }) -> (),
	OnBuyPass: (key: string) -> (),
	OnBuyProduct: (key: string) -> (),
	OnUpdateSetting: (key: string, val: any) -> (),
	OnSubmitFeedback: (category: string, rating: number, note: string) -> (),
	OnClickSound: () -> (),
}

local PanelsController = {}

local container: Frame? = nil
local titleLabel: TextLabel? = nil
local scrollFrame: ScrollingFrame? = nil
local activePanel = ""
local lastSnapshot: Types.ClientStateSnapshot? = nil
local cbs: PanelCallbacks = {} :: any

local function hasValue(list: { string }, target: string): boolean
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
	for themeId, def in pairs(Upgrades.Themes) do
		local owned = hasValue(snap.Cosmetics.UnlockedThemes, themeId)
		local equipped = snap.Cosmetics.ActiveTheme == themeId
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
		local owned = hasValue(snap.Cosmetics.UnlockedDecorations, decorId)
		local placed = hasValue(snap.Cosmetics.PlacedDecorations, decorId)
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
	Components.MakeLabel({
		Text = "Keeps ALL Codex, Trophies, Cosmetics, Shards & Locked creatures! +40 bonus Shards.",
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(0.66, 0, 0, 38),
		Font = Theme.Fonts.Regular,
		TextSize = 12,
		Color = Theme.Colors.TextSecondary,
		Parent = pCard,
	})
	local canPrestige = snap.Energy >= snap.PrestigeCost
	Components.MakeNeonButton({
		Name = "BtnPrestige",
		Text = `ASCEND\n⚡ {MathUtil.FormatCompact(snap.PrestigeCost)}`,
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

local function renderShopPanel(_snap: Types.ClientStateSnapshot)
	local notice = makeRowCard(46, Theme.Colors.StrokeSuccess)
	Components.MakeLabel({
		Text = "✓ FAIR PLAY PROMISE: 100% cosmetic & shared server fun. Zero Pay-to-Win • Zero paid lootboxes!",
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Body,
		TextSize = 12,
		Color = Theme.Colors.AccentEmerald,
		AlignX = Enum.TextXAlignment.Center,
		Parent = notice,
	})

	makeSectionHeader("👑 GAME PASSES (COSMETIC & VIP)", Theme.Colors.AccentGold)
	for _, key in ipairs(Monetization.GamePassOrder) do
		local def = Monetization.GamePasses[key]
		local configured = def.GamePassId > 0
		local card = makeRowCard(76, Theme.Colors.StrokeGold)
		Components.MakeLabel({
			Text = def.Name,
			Size = UDim2.new(0.68, 0, 0, 22),
			Font = Theme.Fonts.Heading,
			TextSize = 15,
			Color = Theme.Colors.AccentGold,
			Parent = card,
		})
		Components.MakeLabel({
			Text = def.Description,
			Position = UDim2.fromOffset(0, 24),
			Size = UDim2.new(0.68, 0, 0, 34),
			Font = Theme.Fonts.Regular,
			TextSize = 12,
			Color = Theme.Colors.TextSecondary,
			Parent = card,
		})
		Components.MakeNeonButton({
			Name = `Pass_{key}`,
			Text = if configured
				then `R$ {def.SuggestedRobuxPrice}`
				else `SETUP ID\n(~R$ {def.SuggestedRobuxPrice})`,
			Size = UDim2.new(0.28, 0, 0, 48),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Color = if configured then Theme.Colors.AccentGold else Theme.Colors.AccentMuted,
			TextColor = if configured then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 12,
			Parent = card,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnBuyPass(key)
			end,
		})
	end

	makeSectionHeader("🌟 OPTIONAL DEVELOPER PRODUCTS", Theme.Colors.AccentCyan)
	for _, key in ipairs(Monetization.DevProductOrder) do
		local def = Monetization.DevProducts[key]
		local configured = def.ProductId > 0
		local card = makeRowCard(74, Theme.Colors.StrokeCyan)
		Components.MakeLabel({
			Text = def.Name,
			Size = UDim2.new(0.68, 0, 0, 22),
			Font = Theme.Fonts.Heading,
			TextSize = 14,
			Color = Theme.Colors.AccentCyan,
			Parent = card,
		})
		Components.MakeLabel({
			Text = def.Description,
			Position = UDim2.fromOffset(0, 24),
			Size = UDim2.new(0.68, 0, 0, 34),
			Font = Theme.Fonts.Regular,
			TextSize = 12,
			Color = Theme.Colors.TextSecondary,
			Parent = card,
		})
		Components.MakeNeonButton({
			Name = `Prod_{key}`,
			Text = if configured
				then `R$ {def.SuggestedRobuxPrice}`
				else `SETUP ID\n(~R$ {def.SuggestedRobuxPrice})`,
			Size = UDim2.new(0.28, 0, 0, 46),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Color = if configured then Theme.Colors.AccentCyan else Theme.Colors.AccentMuted,
			TextColor = if configured then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 12,
			Parent = card,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnBuyProduct(key)
			end,
		})
	end
end

local function renderSettingsPanel(snap: Types.ClientStateSnapshot)
	makeSectionHeader("⚙ SETTINGS & PERFORMANCE", Theme.Colors.AccentCyan)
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

function PanelsController.Refresh()
	if activePanel == "" or not container or not lastSnapshot then
		return
	end
	clearContent()
	if titleLabel then
		local titles: { [string]: string } = {
			Base = "🏗 BASE UPGRADES & PRESTIGE",
			Codex = "🐾 CREATURES & CODEX",
			Fusion = "🧬 FUSION EVOLUTION LAB",
			Shop = "🛍 FAIR COSMETIC SHOP",
			Settings = "⚙ SETTINGS & FEEDBACK",
		}
		titleLabel.Text = titles[activePanel] or activePanel
	end

	if activePanel == "Base" then
		renderBasePanel(lastSnapshot)
	elseif activePanel == "Codex" then
		renderCodexPanel(lastSnapshot)
	elseif activePanel == "Fusion" then
		renderFusionPanel(lastSnapshot)
	elseif activePanel == "Shop" then
		renderShopPanel(lastSnapshot)
	elseif activePanel == "Settings" then
		renderSettingsPanel(lastSnapshot)
	end
end

function PanelsController.Toggle(panelName: string)
	if not container then
		return
	end
	if panelName == "" or activePanel == panelName then
		activePanel = ""
		container.Visible = false
		return
	end
	activePanel = panelName
	container.Visible = true
	PanelsController.Refresh()
end

function PanelsController.SetSnapshot(snap: Types.ClientStateSnapshot)
	lastSnapshot = snap
	if activePanel ~= "" then
		PanelsController.Refresh()
	end
end

function PanelsController.Init(parentGui: ScreenGui, callbacks: PanelCallbacks)
	cbs = callbacks

	local panel = Components.MakeGlassPanel({
		Name = "ModalPanel",
		Size = UDim2.new(0.68, 0, 0.72, 0),
		Position = UDim2.fromScale(0.5, 0.49),
		StrokeColor = Theme.Colors.StrokeCyan,
		Parent = parentGui,
	})
	panel.Visible = false
	panel.ZIndex = 20
	container = panel

	local sizeConstraint = Instance.new("UISizeConstraint")
	sizeConstraint.MinSize = Vector2.new(330, 290)
	sizeConstraint.MaxSize = Vector2.new(760, 560)
	sizeConstraint.Parent = panel

	-- Header bar
	local header = Instance.new("Frame")
	header.BackgroundColor3 = Theme.Colors.PanelSurface
	header.Size = UDim2.new(1, 0, 0, 52)
	header.BorderSizePixel = 0
	header.Parent = panel
	Components.AddCorner(header, Theme.Radii.Large)
	Components.AddPadding(header, 16, 6)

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
