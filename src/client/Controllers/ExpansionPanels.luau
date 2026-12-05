--!strict
--[[
	ExpansionPanels.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc2) — Full Interactive UI Modules:
	  • Inventory      (Search, 6 Filters, 5 Sorts, Favorites, Bulk-Lock, Deploy/Store, Skins)
	  • Crafting       (7 World Resources + 12 Zero-RNG Deterministic Recipes)
	  • Clans          (Create via TextBox w/ TextService filter, Join top clans, Leave, Rank)
	  • Worlds         (12-World Atlas, Wave 1–4, 100-Creature discovery counts, Fast Travel & TeleportAsync)
	  • Pvp            (Optional Opt-In PvP Arena, Peace Mode default, W/L record, Friendly Duel)
	  • Accessibility  (Colorblind, ReducedMotion, HighContrast, Subtitles, UI Scale, 13 Locales + RTL)
	  • PurchaseConfirm Modal (Zero dark patterns, equal-weight Cancel/Confirm, vendored `spr` motion!)

	ZERO placeholder buttons — every interactive control dispatches a real server RemoteEvent!
]]

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Types = require(Shared:WaitForChild("Types"))
local Rarities = require(Shared:WaitForChild("Config"):WaitForChild("Rarities"))
local Creatures = require(Shared:WaitForChild("Config"):WaitForChild("Creatures"))
local Crafting = require(Shared:WaitForChild("Config"):WaitForChild("Crafting"))
local Worlds = require(Shared:WaitForChild("Config"):WaitForChild("Worlds"))
local Localization = require(Shared:WaitForChild("Config"):WaitForChild("Localization"))
local MathUtil = require(Shared:WaitForChild("Util"):WaitForChild("MathUtil"))
local EconomyCalc = require(Shared:WaitForChild("Util"):WaitForChild("EconomyCalc"))

local UI = ReplicatedStorage:WaitForChild("UI")
local Theme = require(UI:WaitForChild("Theme"))
local Components = require(UI:WaitForChild("Components"))

-- Optional vendored fraktality/spr (MIT) for silky spring modal pop-in (safe pcall fallback in headless VM)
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

export type ExpansionCallbacks = {
	OnToggleLock: (uid: string) -> (),
	OnToggleFavorite: (uid: string) -> (),
	OnBulkLockRarity: (minOrder: number) -> (),
	OnSetInventorySort: (mode: string) -> (),
	OnDeploy: (uid: string) -> (),
	OnUnequip: (uid: string) -> (),
	OnApplyCreatureSkin: (uid: string, skinId: string) -> (),
	OnCraftItem: (recipeId: string) -> (),
	OnClanAction: (action: string, arg1: string?, arg2: string?) -> (),
	OnPartyAction: ((action: string, arg: string?) -> ())?,
	OnSocialPing: ((kind: string, targetUid: number?) -> ())?,
	OnTriggerEmote: ((emote: string) -> ())?,
	OnWorldTeleport: (worldId: string, mode: string) -> (),
	OnFastTravelBiome: (worldId: string) -> (),
	OnUpdateAccessibility: (key: string, val: any) -> (),
	OnTogglePvpOptIn: (enabled: boolean) -> (),
	OnChallengePvpDuel: (targetUserId: number?) -> (),
	OnRefreshRequested: () -> (),
	OnClickSound: () -> (),
}

local ExpansionPanels = {}

-- Client-local filter/search state (persists across 1-Hz state snapshot refreshes!)
local invSearch = ""
local invFilter = "ALL" -- ALL | DEPLOYED | STORAGE | FAVORITES | LOCKED | MUTATED
local craftFilter = "ALL" -- ALL | Cosmetic | Trophy | Utility | Seasonal
local clanDraftName = ""
local clanDraftTag = ""
local activeConfirmOverlay: Frame? = nil

local function makeSection(scroll: ScrollingFrame, text: string, color: Color3)
	local hdr = Components.MakeLabel({
		Text = text,
		Size = UDim2.new(1, 0, 0, 26),
		Font = Theme.Fonts.Heading,
		TextSize = 14,
		Color = color,
		Parent = scroll,
	})
	hdr.TextYAlignment = Enum.TextYAlignment.Bottom
end

local function makeCard(scroll: ScrollingFrame, height: number, strokeCol: Color3?): Frame
	local card = Components.MakeGlassPanel({
		Size = UDim2.new(1, 0, 0, height),
		StrokeColor = strokeCol or Theme.Colors.StrokeSoft,
		Radius = Theme.Radii.Medium,
		Transparency = 0.16,
		Parent = scroll,
	})
	Components.AddPadding(card, 12, 8)
	return card
end

local function makeChipBar(
	scroll: ScrollingFrame,
	items: { { Id: string, Label: string } },
	activeId: string,
	onPick: (string) -> ()
)
	local bar = Instance.new("Frame")
	bar.BackgroundTransparency = 1
	bar.Size = UDim2.new(1, 0, 0, 36)
	bar.Parent = scroll
	local lay = Instance.new("UIListLayout")
	lay.FillDirection = Enum.FillDirection.Horizontal
	lay.Padding = UDim.new(0, 6)
	lay.VerticalAlignment = Enum.VerticalAlignment.Center
	lay.Parent = bar
	local wScale = math.clamp(1 / math.max(1, #items), 0.12, 0.28)
	for _, it in ipairs(items) do
		local isAct = (it.Id == activeId)
		Components.MakeNeonButton({
			Name = `Chip_{it.Id}`,
			Text = it.Label,
			Size = UDim2.new(wScale, -6, 0, 34),
			Color = if isAct then Theme.Colors.AccentCyan else Theme.Colors.AccentMuted,
			TextColor = if isAct then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 11,
			Parent = bar,
			OnClick = function()
				onPick(it.Id)
			end,
		})
	end
end

-- ============================================================================
-- Pure testable helpers (reused by both UI and Luau VM unit tests!)
-- ============================================================================

function ExpansionPanels.FilterAndSortCreatures(
	creatures: { Types.CreatureInstance },
	searchText: string,
	filterMode: string,
	sortMode: string
): { Types.CreatureInstance }
	local needle = string.lower((string.gsub(searchText or "", "^%s*(.-)%s*$", "%1")))
	local out: { Types.CreatureInstance } = {}

	for _, inst in ipairs(creatures) do
		local def = Creatures.Get(inst.SpeciesId)
		local keep = true
		if filterMode == "DEPLOYED" then
			keep = inst.SlotIndex ~= nil
		elseif filterMode == "STORAGE" then
			keep = inst.SlotIndex == nil
		elseif filterMode == "FAVORITES" then
			keep = inst.Favorite == true
		elseif filterMode == "LOCKED" then
			keep = inst.Locked == true
		elseif filterMode == "MUTATED" then
			keep = inst.Variant ~= "Normal"
		end

		if keep and #needle > 0 then
			local hay = string.lower(
				`{inst.SpeciesId} {if def then def.Name else ""} {inst.Variant} {if def
					then def.Rarity
					else ""} {if def then def.Ability else ""}`
			)
			if string.find(hay, needle, 1, true) == nil then
				keep = false
			end
		end

		if keep then
			table.insert(out, inst)
		end
	end

	table.sort(out, function(a, b)
		-- Favorites always stay pinned near the top unless sorting alphabetically
		if sortMode ~= "name" and (a.Favorite == true) ~= (b.Favorite == true) then
			return a.Favorite == true
		end
		local da = Creatures.Get(a.SpeciesId)
		local db = Creatures.Get(b.SpeciesId)
		if sortMode == "rarity" then
			local ra = if da and Rarities.ById[da.Rarity] then Rarities.ById[da.Rarity].Order else 0
			local rb = if db and Rarities.ById[db.Rarity] then Rarities.ById[db.Rarity].Order else 0
			if ra ~= rb then
				return ra > rb
			end
		elseif sortMode == "stage" then
			if a.Stage ~= b.Stage then
				return a.Stage > b.Stage
			end
		elseif sortMode == "name" then
			local na = if da then da.Name else a.SpeciesId
			local nb = if db then db.Name else b.SpeciesId
			if na ~= nb then
				return na < nb
			end
		elseif sortMode == "newest" then
			if a.AcquiredAt ~= b.AcquiredAt then
				return a.AcquiredAt > b.AcquiredAt
			end
		end
		-- Default / tie-breaker: Income descending
		local ia = EconomyCalc.GetCreatureSingleIncome(a)
		local ib = EconomyCalc.GetCreatureSingleIncome(b)
		if ia ~= ib then
			return ia > ib
		end
		return a.Uid < b.Uid
	end)

	return out
end

function ExpansionPanels.GetWorldDiscoveryStats(
	worldId: string,
	codex: { [string]: boolean }
): (number, number)
	local w = Worlds.Get(worldId)
	if not w then
		return 0, 0
	end
	local found = 0
	for _, cid in ipairs(w.NativeCreatures) do
		if codex[cid] then
			found += 1
		end
	end
	return found, #w.NativeCreatures
end

function ExpansionPanels.CanAffordRecipe(snap: Types.ClientStateSnapshot, r: Crafting.CraftRecipeDef): boolean
	if r.OneTime and snap.CraftedRecipes and snap.CraftedRecipes[r.Id] then
		return false
	end
	if snap.Energy < r.RequiredEnergy or snap.Shards < r.RequiredShards then
		return false
	end
	local res = snap.Resources or {}
	for resId, need in pairs(r.RequiredResources) do
		if (res[resId] or 0) < need then
			return false
		end
	end
	return true
end

-- ============================================================================
-- 1. PROFESSIONAL INVENTORY MANAGER
-- ============================================================================

function ExpansionPanels.RenderInventory(
	scroll: ScrollingFrame,
	snap: Types.ClientStateSnapshot,
	cbs: ExpansionCallbacks
)
	local total = #snap.Creatures
	local cap = Constants.MAX_INVENTORY_CREATURES
	local deployed = 0
	local lockedCount = 0
	local favCount = 0
	local mutatedCount = 0
	for _, c in ipairs(snap.Creatures) do
		if c.SlotIndex ~= nil then
			deployed += 1
		end
		if c.Locked == true then
			lockedCount += 1
		end
		if c.Favorite == true then
			favCount += 1
		end
		if c.Variant ~= "Normal" then
			mutatedCount += 1
		end
	end

	local topCard = makeCard(scroll, 92, Theme.Colors.StrokeCyan)
	Components.MakeLabel({
		Text = `🎒 BAG: {total}/{cap}  •  🏛 DEPLOYED: {deployed}/{snap.MaxSlots}  •  📈 +{MathUtil.FormatCompact(
			snap.IncomePerSecond
		)}/s`,
		Size = UDim2.new(1, 0, 0, 20),
		Font = Theme.Fonts.Heading,
		TextSize = 12,
		Color = Theme.Colors.AccentCyan,
		Parent = topCard,
	})
	Components.MakeLabel({
		Text = `🔒 Locked: {lockedCount}   •   ⭐ Favorites: {favCount}   •   ✨ Mutated: {mutatedCount}   •   📘 Codex: {Creatures.GetCount()} Species`,
		Position = UDim2.fromOffset(0, 19),
		Size = UDim2.new(1, 0, 0, 14),
		Font = Theme.Fonts.Body,
		TextSize = 10,
		Color = Theme.Colors.TextSecondary,
		Parent = topCard,
	})

	-- Search TextBox + Bulk-Lock buttons
	local searchBox = Instance.new("TextBox")
	searchBox.Name = "InvSearchBox"
	searchBox.PlaceholderText = "Search species, rarity, mutation, ability..."
	searchBox.Text = invSearch
	searchBox.ClearTextOnFocus = false
	searchBox.BackgroundColor3 = Theme.Colors.PanelSurface
	searchBox.TextColor3 = Theme.Colors.TextPrimary
	searchBox.PlaceholderColor3 = Theme.Colors.TextSecondary
	searchBox.Font = Theme.Fonts.Body
	searchBox.TextSize = 12
	searchBox.Position = UDim2.fromOffset(0, 38)
	searchBox.Size = UDim2.new(0.56, 0, 0, 34)
	searchBox.Parent = topCard
	Components.AddCorner(searchBox, Theme.Radii.Small)
	searchBox.FocusLost:Connect(function()
		invSearch = searchBox.Text
		cbs.OnRefreshRequested()
	end)

	Components.MakeNeonButton({
		Name = "BtnLockRare",
		Text = "🔒 RARE+",
		Size = UDim2.new(0.20, -4, 0, 34),
		Position = UDim2.new(0.58, 0, 0, 38),
		Color = Theme.Colors.AccentEmerald,
		TextSize = 11,
		Parent = topCard,
		OnClick = function()
			cbs.OnClickSound()
			cbs.OnBulkLockRarity(3)
		end,
	})
	Components.MakeNeonButton({
		Name = "BtnLockLeg",
		Text = "🔒 LEG+",
		Size = UDim2.new(0.20, -4, 0, 34),
		Position = UDim2.new(0.79, 0, 0, 38),
		Color = Theme.Colors.AccentGold,
		TextSize = 11,
		Parent = topCard,
		OnClick = function()
			cbs.OnClickSound()
			cbs.OnBulkLockRarity(5)
		end,
	})

	makeChipBar(
		scroll,
		{
			{ Id = "ALL", Label = "ALL" },
			{ Id = "DEPLOYED", Label = "ACTIVE" },
			{ Id = "STORAGE", Label = "BAG" },
			{ Id = "FAVORITES", Label = "★ FAV" },
			{ Id = "LOCKED", Label = "🔒 LOCK" },
			{ Id = "MUTATED", Label = "✨ MUT" },
		},
		invFilter,
		function(id)
			cbs.OnClickSound()
			invFilter = id
			cbs.OnRefreshRequested()
		end
	)

	local sortMode = snap.InventorySortMode or "income"
	makeChipBar(
		scroll,
		{
			{ Id = "income", Label = "⚡ INC ↓" },
			{ Id = "rarity", Label = "👑 RAR ↓" },
			{ Id = "stage", Label = "🧬 MK ↓" },
			{ Id = "name", Label = "🔤 A–Z" },
			{ Id = "newest", Label = "🆕 NEW" },
		},
		sortMode,
		function(id)
			cbs.OnClickSound()
			cbs.OnSetInventorySort(id)
		end
	)

	local filtered = ExpansionPanels.FilterAndSortCreatures(snap.Creatures, invSearch, invFilter, sortMode)
	makeSection(
		scroll,
		`SHOWING {math.min(#filtered, 60)} OF {#filtered} MATCHING CREATURES`,
		Theme.Colors.AccentGold
	)

	if #filtered == 0 then
		local empty = makeCard(scroll, 54)
		Components.MakeLabel({
			Text = "No creatures match this filter. Grab wild creatures in the Central Nexus Rift!",
			Size = UDim2.fromScale(1, 1),
			Font = Theme.Fonts.Regular,
			TextSize = 12,
			Color = Theme.Colors.TextSecondary,
			AlignX = Enum.TextXAlignment.Center,
			Parent = empty,
		})
		return
	end

	local skins = snap.Cosmetics.UnlockedSkins or {}
	local capRender = math.min(#filtered, 60)
	for i = 1, capRender do
		local inst = filtered[i]
		local def = Creatures.Get(inst.SpeciesId)
		local rCfg = if def then Rarities.ById[def.Rarity] else nil
		local col = if rCfg then Theme.FromRGBArray(rCfg.Color) else Theme.Colors.StrokeSoft
		local card = makeCard(scroll, 66, col)
		local dName = Creatures.GetDisplayName(inst.SpeciesId, inst.Stage)
		local vTag = if inst.Variant ~= "Normal" then `[{inst.Variant}] ` else ""
		local star = if inst.Favorite then "★ " else ""
		local slotTxt = if inst.SlotIndex then `Slot #{inst.SlotIndex}` else "In Bag"
		local inc = EconomyCalc.GetCreatureSingleIncome(inst)

		Components.MakeLabel({
			Text = `{star}{vTag}{dName} Mk.{inst.Stage}  ({if rCfg then rCfg.DisplayName else "?"})`,
			Size = UDim2.new(0.56, 0, 0, 22),
			Font = Theme.Fonts.Heading,
			TextSize = 13,
			Color = col,
			Parent = card,
		})
		Components.MakeLabel({
			Text = `+{MathUtil.FormatCompact(inc)}/s  •  {slotTxt}  •  Skin: {inst.SkinId or "default"}`,
			Position = UDim2.fromOffset(0, 24),
			Size = UDim2.new(0.56, 0, 0, 22),
			Font = Theme.Fonts.Regular,
			TextSize = 11,
			Color = Theme.Colors.TextSecondary,
			Parent = card,
		})

		-- Action buttons: Favorite ★, Lock 🔒, Deploy/Store, Skin (if unlocked)
		Components.MakeNeonButton({
			Name = `Fav_{inst.Uid}`,
			Text = if inst.Favorite then "★" else "☆",
			Size = UDim2.fromOffset(40, 42),
			Position = UDim2.new(1, -186, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Color = if inst.Favorite then Theme.Colors.AccentGold else Theme.Colors.AccentMuted,
			TextColor = if inst.Favorite then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 16,
			Parent = card,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnToggleFavorite(inst.Uid)
			end,
		})
		Components.MakeNeonButton({
			Name = `Lock_{inst.Uid}`,
			Text = if inst.Locked then "🔒" else "🔓",
			Size = UDim2.fromOffset(40, 42),
			Position = UDim2.new(1, -140, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			Color = if inst.Locked then Theme.Colors.AccentEmerald else Theme.Colors.AccentMuted,
			TextColor = if inst.Locked then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 14,
			Parent = card,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnToggleLock(inst.Uid)
			end,
		})
		Components.MakeNeonButton({
			Name = `Dep_{inst.Uid}`,
			Text = if inst.SlotIndex then "STORE" else "DEPLOY",
			Size = UDim2.fromOffset(92, 42),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Color = if inst.SlotIndex then Theme.Colors.AccentMuted else Theme.Colors.AccentCyan,
			TextColor = if inst.SlotIndex then Theme.Colors.TextPrimary else Theme.Colors.TextDark,
			TextSize = 11,
			Parent = card,
			OnClick = function()
				cbs.OnClickSound()
				if inst.SlotIndex then
					cbs.OnUnequip(inst.Uid)
				else
					cbs.OnDeploy(inst.Uid)
				end
			end,
		})

		if #skins > 0 then
			Components.MakeNeonButton({
				Name = `Skin_{inst.Uid}`,
				Text = "🎨",
				Size = UDim2.fromOffset(34, 42),
				Position = UDim2.new(1, -226, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				Color = Theme.Colors.AccentMagenta,
				TextColor = Theme.Colors.TextPrimary,
				TextSize = 14,
				Parent = card,
				OnClick = function()
					cbs.OnClickSound()
					local nextIdx = 1
					if inst.SkinId then
						for idx, sk in ipairs(skins) do
							if sk == inst.SkinId then
								nextIdx = idx + 1
								break
							end
						end
					end
					local nextSkin = if nextIdx > #skins then "none" else skins[nextIdx]
					cbs.OnApplyCreatureSkin(inst.Uid, nextSkin)
				end,
			})
		end
	end
end

-- ============================================================================
-- 2. ZERO-RNG CRAFTING WORKSHOP (7 Resources, 12 Deterministic Recipes)
-- ============================================================================

function ExpansionPanels.RenderCrafting(
	scroll: ScrollingFrame,
	snap: Types.ClientStateSnapshot,
	cbs: ExpansionCallbacks
)
	local banner = makeCard(scroll, 46, Theme.Colors.StrokeSuccess)
	Components.MakeLabel({
		Text = "⚒ ZERO-RNG CRAFTING: 100% deterministic recipes using FREE resources earned from Server Events & Co-op Bosses!",
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Body,
		TextSize = 11,
		Color = Theme.Colors.AccentEmerald,
		AlignX = Enum.TextXAlignment.Center,
		Parent = banner,
	})

	-- Live 7-resource satchel readout
	makeSection(scroll, "💎 YOUR WORLD RESOURCES", Theme.Colors.AccentCyan)
	local resCard = makeCard(scroll, 66, Theme.Colors.StrokeCyan)
	local resMap = snap.Resources or {}
	local parts: { string } = {}
	for _, rId in ipairs(Crafting.ResourceOrder) do
		local rDef = Crafting.Resources[rId]
		if rDef then
			table.insert(parts, `{rDef.Name}: {resMap[rId] or 0}`)
		end
	end
	Components.MakeLabel({
		Text = table.concat(parts, "   •   "),
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Body,
		TextSize = 11,
		Color = Theme.Colors.TextPrimary,
		AlignX = Enum.TextXAlignment.Center,
		Parent = resCard,
	})

	makeChipBar(
		scroll,
		{
			{ Id = "ALL", Label = "ALL (12)" },
			{ Id = "Cosmetic", Label = "COSMETIC" },
			{ Id = "Trophy", Label = "TROPHY" },
			{ Id = "Utility", Label = "UTILITY" },
			{ Id = "Seasonal", Label = "SEASONAL" },
		},
		craftFilter,
		function(id)
			cbs.OnClickSound()
			craftFilter = id
			cbs.OnRefreshRequested()
		end
	)

	makeSection(scroll, "📜 RECIPES", Theme.Colors.AccentGold)
	for _, recId in ipairs(Crafting.RecipeOrder) do
		local r = Crafting.Recipes[recId]
		if r then
			local catMatch = (craftFilter == "ALL")
				or (craftFilter == "Cosmetic" and string.sub(r.Category, 1, 8) == "Cosmetic")
				or (r.Category == craftFilter)
			if catMatch then
				local alreadyDone = r.OneTime and snap.CraftedRecipes and snap.CraftedRecipes[r.Id] == true
				local canCraft = ExpansionPanels.CanAffordRecipe(snap, r)
				local card = makeCard(
					scroll,
					84,
					if alreadyDone
						then Theme.Colors.StrokeSuccess
						elseif canCraft then Theme.Colors.StrokeGold
						else Theme.Colors.StrokeSoft
				)

				local costParts: { string } = {}
				if r.RequiredEnergy > 0 then
					table.insert(costParts, `⚡ {MathUtil.FormatCompact(r.RequiredEnergy)}`)
				end
				if r.RequiredShards > 0 then
					table.insert(costParts, `💎 {r.RequiredShards}`)
				end
				for resId, need in pairs(r.RequiredResources) do
					local rDef = Crafting.Resources[resId]
					local have = resMap[resId] or 0
					table.insert(costParts, `{if rDef then rDef.Name else resId} {have}/{need}`)
				end

				Components.MakeLabel({
					Text = `{r.Name}  [{r.Category}]`,
					Size = UDim2.new(0.70, 0, 0, 22),
					Font = Theme.Fonts.Heading,
					TextSize = 14,
					Color = if canCraft then Theme.Colors.AccentGold else Theme.Colors.TextPrimary,
					Parent = card,
				})
				Components.MakeLabel({
					Text = r.Description,
					Position = UDim2.fromOffset(0, 22),
					Size = UDim2.new(0.70, 0, 0, 20),
					Font = Theme.Fonts.Regular,
					TextSize = 11,
					Color = Theme.Colors.TextSecondary,
					Parent = card,
				})
				Components.MakeLabel({
					Text = `Cost: {table.concat(costParts, "  •  ")}`,
					Position = UDim2.fromOffset(0, 44),
					Size = UDim2.new(0.70, 0, 0, 22),
					Font = Theme.Fonts.Body,
					TextSize = 11,
					Color = Theme.Colors.AccentCyan,
					Parent = card,
				})

				Components.MakeNeonButton({
					Name = `Craft_{r.Id}`,
					Text = if alreadyDone
						then "CRAFTED ✓"
						elseif canCraft then "CRAFT NOW!"
						else "NEED MATS",
					Size = UDim2.new(0.26, 0, 0, 48),
					Position = UDim2.new(1, 0, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5),
					Color = if alreadyDone
						then Theme.Colors.AccentEmerald
						elseif canCraft then Theme.Colors.AccentGold
						else Theme.Colors.AccentMuted,
					TextColor = if alreadyDone or canCraft
						then Theme.Colors.TextDark
						else Theme.Colors.TextPrimary,
					TextSize = 12,
					Parent = card,
					OnClick = function()
						cbs.OnClickSound()
						if not alreadyDone then
							cbs.OnCraftItem(r.Id)
						end
					end,
				})
			end
		end
	end
end

-- ============================================================================
-- 3. SOCIAL CLANS & TOURNAMENTS (TextService Fail-Closed Filtered!)
-- ============================================================================

function ExpansionPanels.RenderClans(
	scroll: ScrollingFrame,
	snap: Types.ClientStateSnapshot,
	cbs: ExpansionCallbacks
)
	local goalNow = snap.CommunityGoalProgress or 0
	local goalMax = snap.CommunityGoalTarget or 100000
	local goalCard = makeCard(scroll, 54, Theme.Colors.StrokeCyan)
	Components.MakeLabel({
		Text = `🌍 GLOBAL 64-SHARD COMMUNITY GOAL: {MathUtil.FormatCompact(goalNow)} / {MathUtil.FormatCompact(
			goalMax
		)} Creatures Deposited  •  Tier: {snap.ActiveShardTier or "T1_Standard"}`,
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Heading,
		TextSize = 12,
		Color = Theme.Colors.AccentCyan,
		AlignX = Enum.TextXAlignment.Center,
		Parent = goalCard,
	})

	if snap.ActiveClan then
		local c = snap.ActiveClan
		makeSection(scroll, "🛡 YOUR CLAN", Theme.Colors.AccentGold)
		local myCard = makeCard(scroll, 92, Theme.Colors.StrokeGold)
		Components.MakeLabel({
			Text = `[{c.Tag}]  {c.Name}`,
			Size = UDim2.new(0.68, 0, 0, 28),
			Font = Theme.Fonts.Display,
			TextSize = 20,
			Color = Theme.Colors.AccentGold,
			Parent = myCard,
		})
		Components.MakeLabel({
			Text = `Members: {c.MemberCount} / {c.MaxMembers}   •   Weekly Tournament Score: {MathUtil.FormatCompact(
				c.TournamentScore
			)} pts`,
			Position = UDim2.fromOffset(0, 32),
			Size = UDim2.new(0.68, 0, 0, 22),
			Font = Theme.Fonts.Body,
			TextSize = 12,
			Color = Theme.Colors.TextPrimary,
			Parent = myCard,
		})
		Components.MakeLabel({
			Text = "Earn Clan Points by crafting recipes (+25), winning friendly PvP duels (+15), & cooperating in events!",
			Position = UDim2.fromOffset(0, 54),
			Size = UDim2.new(0.68, 0, 0, 20),
			Font = Theme.Fonts.Regular,
			TextSize = 11,
			Color = Theme.Colors.TextSecondary,
			Parent = myCard,
		})
		Components.MakeNeonButton({
			Name = "BtnLeaveClan",
			Text = "LEAVE CLAN",
			Size = UDim2.new(0.26, 0, 0, 48),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Color = Theme.Colors.AccentDanger,
			TextColor = Theme.Colors.TextPrimary,
			TextSize = 12,
			Parent = myCard,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnClanAction("leave")
			end,
		})
	else
		makeSection(
			scroll,
			`✨ FOUND A NEW CLAN (FREE — ⚡ {Constants.CLAN_CREATE_ENERGY_COST} Energy)`,
			Theme.Colors.AccentGold
		)
		local form = makeCard(scroll, 114, Theme.Colors.StrokeGold)

		local nameBox = Instance.new("TextBox")
		nameBox.Name = "ClanNameInput"
		nameBox.PlaceholderText = "Clan Name (3–20 chars, e.g. Starlight Guild)"
		nameBox.Text = clanDraftName
		nameBox.ClearTextOnFocus = false
		nameBox.BackgroundColor3 = Theme.Colors.PanelSurface
		nameBox.TextColor3 = Theme.Colors.TextPrimary
		nameBox.Font = Theme.Fonts.Body
		nameBox.TextSize = 13
		nameBox.Size = UDim2.new(0.46, 0, 0, 40)
		nameBox.Parent = form
		Components.AddCorner(nameBox, Theme.Radii.Small)
		nameBox.FocusLost:Connect(function()
			clanDraftName = nameBox.Text
		end)

		local tagBox = Instance.new("TextBox")
		tagBox.Name = "ClanTagInput"
		tagBox.PlaceholderText = "TAG (2–5)"
		tagBox.Text = clanDraftTag
		tagBox.ClearTextOnFocus = false
		tagBox.BackgroundColor3 = Theme.Colors.PanelSurface
		tagBox.TextColor3 = Theme.Colors.AccentGold
		tagBox.Font = Theme.Fonts.Heading
		tagBox.TextSize = 13
		tagBox.Position = UDim2.new(0.48, 0, 0, 0)
		tagBox.Size = UDim2.new(0.22, 0, 0, 40)
		tagBox.Parent = form
		Components.AddCorner(tagBox, Theme.Radii.Small)
		tagBox.FocusLost:Connect(function()
			clanDraftTag = string.upper(tagBox.Text)
			tagBox.Text = clanDraftTag
		end)

		local canAfford = snap.Energy >= Constants.CLAN_CREATE_ENERGY_COST
		Components.MakeNeonButton({
			Name = "BtnCreateClan",
			Text = `FOUND\n⚡ {Constants.CLAN_CREATE_ENERGY_COST}`,
			Size = UDim2.new(0.27, 0, 0, 48),
			Position = UDim2.new(1, 0, 0, 0),
			AnchorPoint = Vector2.new(1, 0),
			Color = if canAfford then Theme.Colors.AccentGold else Theme.Colors.AccentMuted,
			TextColor = if canAfford then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 12,
			Parent = form,
			OnClick = function()
				cbs.OnClickSound()
				clanDraftName = nameBox.Text
				clanDraftTag = string.upper(tagBox.Text)
				cbs.OnClanAction("create", clanDraftName, clanDraftTag)
			end,
		})

		Components.MakeLabel({
			Text = "🛡 All clan names & tags are strictly filtered via Roblox TextService (zero P2W stats — pure social pride!).",
			Position = UDim2.fromOffset(0, 56),
			Size = UDim2.new(1, 0, 0, 36),
			Font = Theme.Fonts.Regular,
			TextSize = 11,
			Color = Theme.Colors.TextSecondary,
			Parent = form,
		})
	end

	makeSection(scroll, "🏆 SERVER CLAN LEADERBOARD", Theme.Colors.AccentEmerald)
	local top = snap.TopClans or {}
	if #top == 0 then
		local empty = makeCard(scroll, 50)
		Components.MakeLabel({
			Text = "No clans founded on this server yet — be the very first leader!",
			Size = UDim2.fromScale(1, 1),
			Font = Theme.Fonts.Regular,
			TextSize = 12,
			Color = Theme.Colors.TextSecondary,
			AlignX = Enum.TextXAlignment.Center,
			Parent = empty,
		})
	end

	for idx, row in ipairs(top) do
		local card = makeCard(scroll, 58)
		Components.MakeLabel({
			Text = `#{idx}  [{row.Tag}] {row.Name}   •   {row.MemberCount}/{Constants.CLAN_MAX_MEMBERS} members   •   {MathUtil.FormatCompact(
				row.Score
			)} pts`,
			Size = UDim2.new(0.72, 0, 1, 0),
			Font = Theme.Fonts.Body,
			TextSize = 13,
			Color = if idx == 1 then Theme.Colors.AccentGold else Theme.Colors.TextPrimary,
			Parent = card,
		})
		if not snap.ActiveClan then
			Components.MakeNeonButton({
				Name = `JoinClan_{row.Tag}`,
				Text = "JOIN",
				Size = UDim2.new(0.22, 0, 0, 40),
				Position = UDim2.new(1, 0, 0.5, 0),
				AnchorPoint = Vector2.new(1, 0.5),
				Color = Theme.Colors.AccentEmerald,
				TextColor = Theme.Colors.TextDark,
				TextSize = 12,
				Parent = card,
				OnClick = function()
					cbs.OnClickSound()
					cbs.OnClanAction("join", row.ClanId)
				end,
			})
		end
	end

	-- Preset safe social pings, private party & emote bar (zero unmoderated free text!)
	local socialCard = makeCard(scroll, 58, Theme.Colors.StrokeCyan)
	local sBar = Instance.new("Frame")
	sBar.BackgroundTransparency = 1
	sBar.Size = UDim2.fromScale(1, 1)
	sBar.Parent = socialCard
	local sLay = Instance.new("UIListLayout")
	sLay.FillDirection = Enum.FillDirection.Horizontal
	sLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
	sLay.VerticalAlignment = Enum.VerticalAlignment.Center
	sLay.Padding = UDim.new(0, 6)
	sLay.Parent = sBar
	local quickActions = {
		{
			Name = "Social_Wave",
			Text = "👋 Wave",
			Color = Theme.Colors.AccentCyan,
			Fn = function()
				if cbs.OnSocialPing then
					cbs.OnSocialPing("wave", nil)
				end
			end,
		},
		{
			Name = "Social_GG",
			Text = "🎉 GG",
			Color = Theme.Colors.AccentEmerald,
			Fn = function()
				if cbs.OnSocialPing then
					cbs.OnSocialPing("gg", nil)
				end
			end,
		},
		{
			Name = "Social_Boss",
			Text = "⚔ Boss!",
			Color = Theme.Colors.AccentGold,
			Fn = function()
				if cbs.OnSocialPing then
					cbs.OnSocialPing("help_boss", nil)
				end
			end,
		},
		{
			Name = "Emote_Sparkle",
			Text = "✨ Emote",
			Color = Theme.Colors.AccentMagenta,
			Fn = function()
				if cbs.OnTriggerEmote then
					cbs.OnTriggerEmote("sparkle")
				end
			end,
		},
		{
			Name = "Party_Create",
			Text = "👥 Party",
			Color = Theme.Colors.AccentCyan,
			Fn = function()
				if cbs.OnPartyAction then
					cbs.OnPartyAction("create", nil)
				end
			end,
		},
	}
	for _, qa in ipairs(quickActions) do
		Components.MakeNeonButton({
			Name = qa.Name,
			Text = qa.Text,
			Size = UDim2.new(0.188, 0, 0, 36),
			Color = qa.Color,
			TextColor = Theme.Colors.TextDark,
			TextSize = 11,
			Parent = sBar,
			OnClick = function()
				cbs.OnClickSound()
				qa.Fn()
			end,
		})
	end
end

-- ============================================================================
-- 4. 12-WORLD ATLAS & MULTI-PLACE TRAVEL
-- ============================================================================

function ExpansionPanels.RenderWorlds(
	scroll: ScrollingFrame,
	snap: Types.ClientStateSnapshot,
	cbs: ExpansionCallbacks
)
	local hdr = makeCard(scroll, 46, Theme.Colors.StrokeCyan)
	Components.MakeLabel({
		Text = `🌌 12-WORLD UNIVERSE  •  Region: {snap.ServerRegion or "global"}  •  Your Prestige: P{snap.Prestige}  •  100% of Native Species Active!`,
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Body,
		TextSize = 11,
		Color = Theme.Colors.AccentCyan,
		AlignX = Enum.TextXAlignment.Center,
		Parent = hdr,
	})

	-- Instant 1-click Start-Place Fast Travel bar covering ALL 5 physical biomes
	local quickCard = makeCard(scroll, 62, Theme.Colors.AccentEmerald)
	Components.MakeLabel({
		Text = "⚡ INSTANT BIOME FAST TRAVEL (ALL 5 START-PLACE WORLDS)",
		Size = UDim2.new(1, 0, 0, 16),
		Font = Theme.Fonts.Heading,
		TextSize = 10,
		Color = Theme.Colors.AccentEmerald,
		Parent = quickCard,
	})
	local quickBiomes = {
		{ Id = "nexus_city", Label = "🏛 Nexus", Color = Color3.fromRGB(72, 206, 250) },
		{ Id = "solar_kingdom", Label = "☀ Solar", Color = Color3.fromRGB(250, 196, 72) },
		{ Id = "frozen_empire", Label = "❄ Cryo", Color = Color3.fromRGB(132, 224, 255) },
		{ Id = "verdant_dome", Label = "🌿 Verdant", Color = Color3.fromRGB(98, 226, 152) },
		{ Id = "void_caldera", Label = "🌋 Void", Color = Color3.fromRGB(196, 124, 248) },
	}
	for idx, qb in ipairs(quickBiomes) do
		local wFrac = 1 / #quickBiomes
		Components.MakeNeonButton({
			Name = `QuickBiome_{qb.Id}`,
			Text = qb.Label,
			Size = UDim2.new(wFrac, -4, 0, 28),
			Position = UDim2.new((idx - 1) * wFrac, 2, 0, 20),
			Color = qb.Color,
			TextColor = Theme.Colors.TextDark,
			TextSize = 10,
			Parent = quickCard,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnFastTravelBiome(qb.Id)
			end,
		})
	end

	for _, wId in ipairs(Worlds.Order) do
		local w = Worlds.ById[wId]
		if w then
			local canEnter = snap.Prestige >= w.RequiredPrestige
			local found, total = ExpansionPanels.GetWorldDiscoveryStats(w.Id, snap.Codex or {})
			local pCol = Theme.FromRGBArray(w.PrimaryColor)
			local isStart = (w.Status == "ActiveInStartPlace")
			local hasSubPlace = (w.PlaceId > 0)

			local card = makeCard(scroll, 86, if canEnter then pCol else Theme.Colors.StrokeSoft)
			local waveBadge = if isStart
				then "ACTIVE HERE (WAVE 1)"
				elseif hasSubPlace then `SUB-PLACE LIVE (WAVE {w.ReleaseWave})`
				else `SUB-PLACE READY (WAVE {w.ReleaseWave})`

			Components.MakeLabel({
				Text = `{w.Order}. {w.Name}  [{waveBadge}]`,
				Size = UDim2.new(0.66, 0, 0, 22),
				Font = Theme.Fonts.Heading,
				TextSize = 14,
				Color = pCol,
				Parent = card,
			})
			Components.MakeLabel({
				Text = w.Subtitle,
				Position = UDim2.fromOffset(0, 22),
				Size = UDim2.new(0.66, 0, 0, 20),
				Font = Theme.Fonts.Regular,
				TextSize = 11,
				Color = Theme.Colors.TextSecondary,
				Parent = card,
			})
			Components.MakeLabel({
				Text = `Req: P{w.RequiredPrestige}  •  Species: {found}/{total}  •  Weather: {w.DefaultWeather}  •  Boss: {w.SignatureBossId}`,
				Position = UDim2.fromOffset(0, 44),
				Size = UDim2.new(0.66, 0, 0, 22),
				Font = Theme.Fonts.Body,
				TextSize = 10,
				Color = Theme.Colors.TextPrimary,
				Parent = card,
			})

			if isStart then
				Components.MakeNeonButton({
					Name = `FastTravel_{w.Id}`,
					Text = "🌀 FAST\nTRAVEL",
					Size = UDim2.new(0.28, 0, 0, 48),
					Position = UDim2.new(1, 0, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5),
					Color = pCol,
					TextColor = Theme.Colors.TextDark,
					TextSize = 11,
					Parent = card,
					OnClick = function()
						cbs.OnClickSound()
						cbs.OnFastTravelBiome(w.Id)
					end,
				})
			elseif not canEnter then
				Components.MakeNeonButton({
					Name = `LockedWorld_{w.Id}`,
					Text = `🔒 NEED\nPRESTIGE {w.RequiredPrestige}`,
					Size = UDim2.new(0.28, 0, 0, 48),
					Position = UDim2.new(1, 0, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5),
					Color = Theme.Colors.AccentMuted,
					TextColor = Theme.Colors.TextPrimary,
					TextSize = 10,
					Parent = card,
					OnClick = function()
						cbs.OnClickSound()
						cbs.OnWorldTeleport(w.Id, "Public")
					end,
				})
			else
				Components.MakeNeonButton({
					Name = `TpPub_{w.Id}`,
					Text = if hasSubPlace then "PUBLIC" else "PREVIEW\n(ID=0)",
					Size = UDim2.new(0.145, -3, 0, 48),
					Position = UDim2.new(0.70, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					Color = if hasSubPlace then Theme.Colors.AccentEmerald else Theme.Colors.AccentMuted,
					TextColor = if hasSubPlace then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
					TextSize = 10,
					Parent = card,
					OnClick = function()
						cbs.OnClickSound()
						cbs.OnWorldTeleport(w.Id, "Public")
					end,
				})
				Components.MakeNeonButton({
					Name = `TpPriv_{w.Id}`,
					Text = "PRIVATE\nGUID",
					Size = UDim2.new(0.145, -3, 0, 48),
					Position = UDim2.new(1, 0, 0.5, 0),
					AnchorPoint = Vector2.new(1, 0.5),
					Color = if hasSubPlace then Theme.Colors.AccentCyan else Theme.Colors.AccentMuted,
					TextColor = if hasSubPlace then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
					TextSize = 10,
					Parent = card,
					OnClick = function()
						cbs.OnClickSound()
						cbs.OnWorldTeleport(w.Id, "Reserved")
					end,
				})
			end
		end
	end
end

-- ============================================================================
-- 5. OPTIONAL OPT-IN PVP ARENA (Default OFF — Zero Forced PvP / Zero Loss!)
-- ============================================================================

function ExpansionPanels.RenderPvp(
	scroll: ScrollingFrame,
	snap: Types.ClientStateSnapshot,
	cbs: ExpansionCallbacks
)
	local optedIn = snap.Settings and snap.Settings.PvpOptIn == true
	local wins = snap.Stats.TotalPvpWins or 0
	local losses = snap.Stats.TotalPvpLosses or 0
	local onlineOpt = snap.PvpOptInCount or 0

	local promise = makeCard(scroll, 54, Theme.Colors.StrokeSuccess)
	Components.MakeLabel({
		Text = "🕊 100% VOLUNTARY FAIR PVP: Peace Mode is ON by default. Duels NEVER steal Energy, Shards, or Creatures! Winner +3 💎, Challenger +1 💎.",
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Body,
		TextSize = 11,
		Color = Theme.Colors.AccentEmerald,
		AlignX = Enum.TextXAlignment.Center,
		Parent = promise,
	})

	local toggleCard =
		makeCard(scroll, 96, if optedIn then Theme.Colors.StrokeDanger else Theme.Colors.StrokeSuccess)
	Components.MakeLabel({
		Text = if optedIn then "⚔ PVP ARENA OPT-IN: ENABLED" else "🕊 SAFE PEACE MODE: ACTIVE",
		Size = UDim2.new(0.65, 0, 0, 28),
		Font = Theme.Fonts.Display,
		TextSize = 18,
		Color = if optedIn then Theme.Colors.AccentDanger else Theme.Colors.AccentEmerald,
		Parent = toggleCard,
	})
	Components.MakeLabel({
		Text = `Record: {wins} W / {losses} L   •   Opted-In Players on Server: {onlineOpt}`,
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(0.65, 0, 0, 22),
		Font = Theme.Fonts.Body,
		TextSize = 13,
		Color = Theme.Colors.TextPrimary,
		Parent = toggleCard,
	})
	Components.MakeLabel({
		Text = "Toggle off anytime with one tap — instant return to peaceful collecting!",
		Position = UDim2.fromOffset(0, 56),
		Size = UDim2.new(0.65, 0, 0, 20),
		Font = Theme.Fonts.Regular,
		TextSize = 11,
		Color = Theme.Colors.TextSecondary,
		Parent = toggleCard,
	})
	Components.MakeNeonButton({
		Name = "BtnTogglePvp",
		Text = if optedIn then "SWITCH TO\nPEACE MODE" else "ENABLE\nPVP OPT-IN",
		Size = UDim2.new(0.30, 0, 0, 52),
		Position = UDim2.new(1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Color = if optedIn then Theme.Colors.AccentEmerald else Theme.Colors.AccentDanger,
		TextColor = if optedIn then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
		TextSize = 12,
		Parent = toggleCard,
		OnClick = function()
			cbs.OnClickSound()
			cbs.OnTogglePvpOptIn(not optedIn)
		end,
	})

	local actCard = makeCard(scroll, 74, Theme.Colors.StrokeCyan)
	Components.MakeNeonButton({
		Name = "BtnGoArena",
		Text = "🌀 TELEPORT TO DUEL RING",
		Size = UDim2.new(0.48, -4, 0, 50),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Color = Theme.Colors.AccentCyan,
		TextSize = 12,
		Parent = actCard,
		OnClick = function()
			cbs.OnClickSound()
			cbs.OnFastTravelBiome("pvp_arena")
		end,
	})
	Components.MakeNeonButton({
		Name = "BtnFriendlyDuel",
		Text = "⚔ START FRIENDLY DUEL",
		Size = UDim2.new(0.48, -4, 0, 50),
		Position = UDim2.new(1, 0, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Color = if optedIn then Theme.Colors.AccentGold else Theme.Colors.AccentMuted,
		TextColor = if optedIn then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
		TextSize = 12,
		Parent = actCard,
		OnClick = function()
			cbs.OnClickSound()
			cbs.OnChallengePvpDuel(nil)
		end,
	})
end

-- ============================================================================
-- 6. ACCESSIBILITY & 12-LANGUAGE LOCALIZATION (incl. Arabic RTL!)
-- ============================================================================

function ExpansionPanels.RenderAccessibility(
	scroll: ScrollingFrame,
	snap: Types.ClientStateSnapshot,
	cbs: ExpansionCallbacks
)
	local acc = snap.Accessibility
		or {
			ColorblindMode = "None",
			ReducedMotion = false,
			UiScale = 1.0,
			HighContrastHud = false,
			TextSubtitles = true,
		}

	makeSection(scroll, "👁 COLORBLIND PALETTE MODE", Theme.Colors.AccentCyan)
	makeChipBar(
		scroll,
		{
			{ Id = "None", Label = "STANDARD" },
			{ Id = "Deuteranopia", Label = "DEUTERANOPIA" },
			{ Id = "Protanopia", Label = "PROTANOPIA" },
			{ Id = "Tritanopia", Label = "TRITANOPIA" },
		},
		acc.ColorblindMode,
		function(id)
			cbs.OnClickSound()
			cbs.OnUpdateAccessibility("ColorblindMode", id)
		end
	)

	makeSection(scroll, "♿ COMFORT & READABILITY TOGGLES", Theme.Colors.AccentEmerald)
	local toggles = {
		{
			Key = "ReducedMotion",
			Title = "Reduced Motion",
			Desc = "Pauses sky drift, cuts particles to 0.25x & disables spring modal bounces.",
			Val = acc.ReducedMotion == true,
		},
		{
			Key = "HighContrastHud",
			Title = "High-Contrast HUD",
			Desc = "Darkens glass borders & boosts readability on bright mobile screens.",
			Val = acc.HighContrastHud == true,
		},
		{
			Key = "TextSubtitles",
			Title = "Audio Cue Text Subtitles",
			Desc = "Shows readable captions for Raid Alarms, Weather Shifts & Boss Phases.",
			Val = acc.TextSubtitles == true,
		},
	}
	for _, t in ipairs(toggles) do
		local card = makeCard(scroll, 60)
		Components.MakeLabel({
			Text = t.Title,
			Size = UDim2.new(0.70, 0, 0, 22),
			Font = Theme.Fonts.Heading,
			TextSize = 14,
			Parent = card,
		})
		Components.MakeLabel({
			Text = t.Desc,
			Position = UDim2.fromOffset(0, 22),
			Size = UDim2.new(0.70, 0, 0, 22),
			Font = Theme.Fonts.Regular,
			TextSize = 11,
			Color = Theme.Colors.TextSecondary,
			Parent = card,
		})
		Components.MakeNeonButton({
			Name = `Acc_{t.Key}`,
			Text = if t.Val then "ON ✓" else "OFF",
			Size = UDim2.new(0.24, 0, 0, 42),
			Position = UDim2.new(1, 0, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			Color = if t.Val then Theme.Colors.AccentEmerald else Theme.Colors.AccentMuted,
			TextColor = if t.Val then Theme.Colors.TextDark else Theme.Colors.TextPrimary,
			TextSize = 12,
			Parent = card,
			OnClick = function()
				cbs.OnClickSound()
				cbs.OnUpdateAccessibility(t.Key, not t.Val)
			end,
		})
	end

	makeSection(
		scroll,
		`🔍 UI SCALE ({string.format("%.2fx", acc.UiScale or 1.0)})`,
		Theme.Colors.AccentGold
	)
	makeChipBar(
		scroll,
		{
			{ Id = "0.85", Label = "0.85x" },
			{ Id = "0.95", Label = "0.95x" },
			{ Id = "1.00", Label = "1.00x" },
			{ Id = "1.10", Label = "1.10x" },
			{ Id = "1.20", Label = "1.20x" },
			{ Id = "1.30", Label = "1.30x" },
		},
		string.format("%.2f", acc.UiScale or 1.0),
		function(id)
			cbs.OnClickSound()
			local num = tonumber(id)
			if num then
				cbs.OnUpdateAccessibility("UiScale", num)
			end
		end
	)

	local prefLoc = (snap.Settings and snap.Settings.PreferredLocale) or "auto"
	makeSection(
		scroll,
		`🌐 LANGUAGE (12 LOCALES + ARABIC RTL) — Active: {string.upper(prefLoc)}`,
		Theme.Colors.AccentCyan
	)
	local row1 = {
		{ Id = "auto", Label = "AUTO" },
		{ Id = "en", Label = "EN" },
		{ Id = "de", Label = "DE" },
		{ Id = "fr", Label = "FR" },
		{ Id = "es", Label = "ES" },
		{ Id = "pt", Label = "PT" },
		{ Id = "it", Label = "IT" },
	}
	local row2 = {
		{ Id = "tr", Label = "TR" },
		{ Id = "sq", Label = "SQ" },
		{ Id = "ar", Label = "AR (RTL)" },
		{ Id = "ja", Label = "JA" },
		{ Id = "ko", Label = "KO" },
		{ Id = "id", Label = "ID" },
	}
	makeChipBar(scroll, row1, prefLoc, function(id)
		cbs.OnClickSound()
		cbs.OnUpdateAccessibility("PreferredLocale", id)
	end)
	makeChipBar(scroll, row2, prefLoc, function(id)
		cbs.OnClickSound()
		cbs.OnUpdateAccessibility("PreferredLocale", id)
	end)

	-- Live translation preview line
	local activeCode = if prefLoc == "auto" then "en" else prefLoc
	local isRtl = Localization.IsRTL(activeCode)
	local preview = makeCard(scroll, 46, Theme.Colors.StrokeCyan)
	Components.MakeLabel({
		Text = `Preview ({string.upper(activeCode)}{if isRtl then " · RTL" else ""}): {Localization.T(
			activeCode,
			"welcome_title"
		)}`,
		Size = UDim2.fromScale(1, 1),
		Font = Theme.Fonts.Heading,
		TextSize = 13,
		Color = Theme.Colors.AccentGold,
		AlignX = if isRtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Center,
		Parent = preview,
	})
end

-- ============================================================================
-- 7. ZERO-DARK-PATTERN PURCHASE CONFIRMATION MODAL (w/ vendored `spr` motion!)
-- ============================================================================

function ExpansionPanels.ShowPurchaseConfirm(
	parentGui: ScreenGui,
	title: string,
	priceText: string,
	description: string,
	extraNote: string?,
	reducedMotion: boolean,
	onConfirm: () -> ()
)
	if activeConfirmOverlay and activeConfirmOverlay.Parent then
		activeConfirmOverlay:Destroy()
	end

	local overlay = Instance.new("Frame")
	overlay.Name = "PurchaseConfirmOverlay"
	overlay.BackgroundColor3 = Color3.fromRGB(6, 10, 20)
	overlay.BackgroundTransparency = 0.42
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.ZIndex = 60
	overlay.Parent = parentGui
	activeConfirmOverlay = overlay

	local prevSelected: any = nil
	pcall(function()
		prevSelected = (GuiService :: any).SelectedObject
	end)

	local box = Components.MakeGlassPanel({
		Name = "ConfirmBox",
		Size = UDim2.new(0.92, 0, 0, 238),
		Position = UDim2.fromScale(0.5, 0.5),
		StrokeColor = Theme.Colors.StrokeGold,
		Parent = overlay,
	})
	box.ZIndex = 62
	local boxConstraint = Instance.new("UISizeConstraint")
	boxConstraint.MinSize = Vector2.new(280, 218)
	boxConstraint.MaxSize = Vector2.new(420, 248)
	boxConstraint.Parent = box
	Components.AddPadding(box, 18, 14)

	local boxScale = Instance.new("UIScale")
	boxScale.Scale = if reducedMotion then 1.0 else 0.90
	boxScale.Parent = box
	if not reducedMotion and spr and type(spr.target) == "function" then
		pcall(function()
			spr.target(boxScale, 0.72, 6.5, { Scale = 1.0 })
		end)
	else
		boxScale.Scale = 1.0
	end

	Components.MakeLabel({
		Text = `CONFIRM OPTIONAL PURCHASE`,
		Size = UDim2.new(1, -36, 0, 22),
		Font = Theme.Fonts.Heading,
		TextSize = 12,
		Color = Theme.Colors.AccentGold,
		Parent = box,
	})
	Components.MakeLabel({
		Text = `{title}  —  {priceText}`,
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(1, 0, 0, 28),
		Font = Theme.Fonts.Display,
		TextSize = 18,
		Color = Theme.Colors.TextPrimary,
		Parent = box,
	})
	Components.MakeLabel({
		Text = description,
		Position = UDim2.fromOffset(0, 60),
		Size = UDim2.new(1, 0, 0, 56),
		Font = Theme.Fonts.Regular,
		TextSize = 12,
		Color = Theme.Colors.TextSecondary,
		Parent = box,
	})
	Components.MakeLabel({
		Text = extraNote or "✓ 100% direct & fair • Zero random lootboxes • Zero Pay-to-Win!",
		Position = UDim2.fromOffset(0, 118),
		Size = UDim2.new(1, 0, 0, 28),
		Font = Theme.Fonts.Body,
		TextSize = 11,
		Color = Theme.Colors.AccentEmerald,
		Parent = box,
	})

	local function close()
		if overlay.Parent then
			overlay:Destroy()
		end
		if activeConfirmOverlay == overlay then
			activeConfirmOverlay = nil
		end
		pcall(function()
			if prevSelected and prevSelected.Parent ~= nil then
				(GuiService :: any).SelectedObject = prevSelected
			else
				(GuiService :: any).SelectedObject = nil
			end
		end)
	end

	-- Equal-weight Cancel & Confirm buttons (zero manipulative dark patterns!)
	local cancelBtn = Components.MakeNeonButton({
		Name = "BtnConfirmCancel",
		Text = "CANCEL",
		Size = UDim2.new(0.47, 0, 0, 48),
		Position = UDim2.new(0, 0, 1, 0),
		AnchorPoint = Vector2.new(0, 1),
		Color = Theme.Colors.AccentMuted,
		TextColor = Theme.Colors.TextPrimary,
		TextSize = 13,
		Parent = box,
		OnClick = close,
	})
	Components.MakeNeonButton({
		Name = "BtnConfirmProceed",
		Text = `OPEN ROBLOX PROMPT`,
		Size = UDim2.new(0.49, 0, 0, 48),
		Position = UDim2.new(1, 0, 1, 0),
		AnchorPoint = Vector2.new(1, 1),
		Color = Theme.Colors.AccentGold,
		TextColor = Theme.Colors.TextDark,
		TextSize = 12,
		Parent = box,
		OnClick = function()
			close()
			onConfirm()
		end,
	})
	-- Focus safe CANCEL default for gamepad controller players
	pcall(function()
		if UserInputService.GamepadEnabled then
			(GuiService :: any).SelectedObject = cancelBtn
		end
	end)
end

function ExpansionPanels.CloseConfirmModal(): boolean
	if activeConfirmOverlay and activeConfirmOverlay.Parent then
		activeConfirmOverlay:Destroy()
		activeConfirmOverlay = nil
		return true
	end
	return false
end

return ExpansionPanels
