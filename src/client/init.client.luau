--!strict
--[[
	init.client.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc3) — Master Client Entrypoint.
	Wires EVERY server RemoteEvent (zero dead buttons, zero unwired channels!):
	  • HUD, 12 Modal Panels (Base, Inventory, Codex, Fusion, Crafting, Clans,
	    Worlds, PvP, Quests, Shop w/ Confirm Modal + Restore Purchases, Accessibility
	    w/ 13 Locales + Arabic RTL, Settings)
	  • Full Keyboard, Mobile Touch & Gamepad Controller input (L1/R1 tab cycling!)
	  • Dynamic WeatherChanged listener + subtitle cue + weather_shift SFX
	  • Co-op Boss Phase transitions (BossPhaseUpdate) + GlobalEventSync banner
	  • Celebration overlays, server VisualEffect triggers & carry-home guide beam
	  • Mobile Adaptive Graphics, Colorblind/HighContrast, UI Scale & Reduced Motion
	  • Timed per-controller boot logging for transparent Studio F5 diagnostics
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local clientBootStart = os.clock()
local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
local Monetization = require(Shared:WaitForChild("Config"):WaitForChild("Monetization"))
local Types = require(Shared:WaitForChild("Types"))

print(`[SS27 Client] Booting {Constants.GAME_NAME} v{Constants.GAME_VERSION} HUD & Controllers...`)

local Controllers = script:WaitForChild("Controllers")
local SoundController = require(Controllers:WaitForChild("SoundController"))
local AnimationController = require(Controllers:WaitForChild("AnimationController"))
local VisualEffectsController = require(Controllers:WaitForChild("VisualEffectsController"))
local AtmosphereController = require(Controllers:WaitForChild("AtmosphereController"))
local CameraController = require(Controllers:WaitForChild("CameraController"))
local HudController = require(Controllers:WaitForChild("HudController"))
local PanelsController = require(Controllers:WaitForChild("PanelsController"))
local TutorialController = require(Controllers:WaitForChild("TutorialController"))
local DevDiagnosticsController = require(Controllers:WaitForChild("DevDiagnosticsController"))
local InputController = require(Controllers:WaitForChild("InputController"))
local CaptureAndInviteController = require(Controllers:WaitForChild("CaptureAndInviteController"))

local function clientStep(name: string, fn: () -> ()): boolean
	local t0 = os.clock()
	local ok, err = pcall(fn)
	local ms = math.floor((os.clock() - t0) * 1000 + 0.5)
	if ok then
		print(`[SS27 Client] [OK]    {name} ({ms} ms)`)
		return true
	end
	warn(`[SS27 Client] [ERROR] {name} ({ms} ms): {tostring(err)}`)
	return false
end

-- v3.0.0-rc3.1: Apply warm comfort-first third-person camera framing (keeps R6/R15 avatar scale untouched!)
clientStep("CameraComfortFraming", function()
	CameraController.ApplyComfortFraming(localPlayer)
	if localPlayer then
		localPlayer.CharacterAdded:Connect(function()
			task.defer(function()
				CameraController.ApplyComfortFraming(localPlayer)
			end)
		end)
	end
end)

-- Create root ScreenGui with dynamic UIScale (responsive for phones + Accessibility scaler!)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SS27_HUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local rootUiScale = Instance.new("UIScale")
rootUiScale.Name = "SS27_UiScale"
rootUiScale.Scale = 1.0
rootUiScale.Parent = screenGui

-- v3.0.0-rc5: Fast branded loading splash driven by real init steps (ZERO artificial delays!)
pcall(function()
	VisualEffectsController.ShowLoadingSplash(screenGui)
	VisualEffectsController.UpdateLoadingProgress(0.20, "Connecting sanctuary remotes")
end)

-- Resolve all remotes cleanly against verified Remotes.Names keys
local function ev(name: string): RemoteEvent
	assert(
		type(name) == "string" and #name > 0,
		"[SS27 Client] Attempted to bind nil/empty RemoteEvent name!"
	)
	return Remotes.WaitForClientEvent(name, 30)
end

local rRequestState = ev(Remotes.Names.RequestState)
local rCollectVault = ev(Remotes.Names.CollectVault)
local rPurchaseUpgrade = ev(Remotes.Names.PurchaseUpgrade)
local rActivateShield = ev(Remotes.Names.ActivateShield)
local rRequestDash = ev(Remotes.Names.RequestDash)
local rTeleportHome = ev(Remotes.Names.TeleportHome)
local rToggleLock = ev(Remotes.Names.ToggleCreatureLock)
local rToggleFavorite = ev(Remotes.Names.ToggleCreatureFavorite)
local rBulkLockRarity = ev(Remotes.Names.BulkLockRarity)
local rSetInventorySort = ev(Remotes.Names.SetInventorySort)
local rDeploy = ev(Remotes.Names.DeployCreature)
local rUnequip = ev(Remotes.Names.UnequipCreature)
local rApplySkin = ev(Remotes.Names.ApplyCreatureSkin)
local rFuse = ev(Remotes.Names.FuseCreatures)
local rApplyTheme = ev(Remotes.Names.ApplyTheme)
local rToggleDecor = ev(Remotes.Names.ToggleDecoration)
local rTriggerPrestige = ev(Remotes.Names.TriggerPrestige)
local rAttackBoss = ev(Remotes.Names.AttackBoss)
local rUpdateSettings = ev(Remotes.Names.UpdateSettings)
local rEquipAudioMood = ev(Remotes.Names.EquipAudioMood)
local rSubmitFeedback = ev(Remotes.Names.SubmitFeedback)
local rClaimDailyQuest = ev(Remotes.Names.ClaimDailyQuest)
local rClaimPlaytime = ev(Remotes.Names.ClaimPlaytimeReward)
local rClaimMilestone = ev(Remotes.Names.ClaimMilestone)
local rSkipTutorial = ev(Remotes.Names.SkipTutorial)
local rRestartTutorial = ev(Remotes.Names.RestartTutorial)
local rCraftItem = ev(Remotes.Names.CraftItem)
local rClanAction = ev(Remotes.Names.ClanAction)
local rWorldTeleport = ev(Remotes.Names.WorldTeleport)
local rFastTravelBiome = ev(Remotes.Names.FastTravelBiome)
local rUpdateAccessibility = ev(Remotes.Names.UpdateAccessibility)
local rTogglePvpOptIn = ev(Remotes.Names.TogglePvpOptIn)
local rChallengePvpDuel = ev(Remotes.Names.ChallengePvpDuel)
local rRestorePurchases = ev(Remotes.Names.RestorePurchases)
local rPartyAction = ev(Remotes.Names.PartyAction)
local rSocialPing = ev(Remotes.Names.SocialPing)
local rTriggerEmote = ev(Remotes.Names.TriggerEmote)

local rStateSync = ev(Remotes.Names.StateSync)
local rToast = ev(Remotes.Names.Toast)
local rRaidAlert = ev(Remotes.Names.RaidAlert)
local rEventUpdate = ev(Remotes.Names.EventUpdate)
local rGlobalAnnounce = ev(Remotes.Names.GlobalAnnouncement)
local rSoundEvent = ev(Remotes.Names.SoundEvent)
local rVisualEffect = ev(Remotes.Names.VisualEffect)
local rCelebration = ev(Remotes.Names.Celebration)
local rMissionUpdate = ev(Remotes.Names.ServerMissionUpdate)
local rWeatherChanged = ev(Remotes.Names.WeatherChanged)
local rGlobalEventSync = ev(Remotes.Names.GlobalEventSync)
local rBossPhaseUpdate = ev(Remotes.Names.BossPhaseUpdate)
local rBossDamageFeedback = ev(Remotes.Names.BossDamageFeedback)

local subtitlesEnabled = true

-- Boot audio, adaptive atmosphere & procedural animation + VFX engines
clientStep("SoundController.Init", function()
	SoundController.Init()
end)

clientStep("AnimationController.Start", function()
	AnimationController.Start()
end)

clientStep("AtmosphereController.Start", function()
	AtmosphereController.Start()
	AtmosphereController.SetOnWeatherChanged(function(weatherName: string)
		SoundController.Play("weather_shift")
		if subtitlesEnabled then
			HudController.PushToast("🌦 Weather Shift", `Sky shifted to {weatherName}`, "info")
		end
	end)
	AtmosphereController.SetOnBiomeChanged(function(biomeId: string)
		SoundController.SetBiomeAmbience(biomeId)
	end)
end)

clientStep("VisualEffectsController.Init", function()
	VisualEffectsController.Init(screenGui)
end)

-- Boot HUD (with permanent, always-visible [📖 TUTORIAL [H]] button!)
clientStep("HudController.Init", function()
	HudController.Init(screenGui, {
		OnTogglePanel = function(name)
			if name ~= "" and TutorialController.IsOpen() then
				TutorialController.Close()
			end
			SoundController.Play("ui_tab")
			PanelsController.Toggle(name)
		end,
		OnToggleTutorial = function()
			if not TutorialController.IsOpen() and PanelsController.IsOpen() then
				PanelsController.Toggle("")
			end
			TutorialController.Toggle()
		end,
		OnCollectVault = function()
			rCollectVault:FireServer()
		end,
		OnTeleportHome = function()
			rTeleportHome:FireServer()
		end,
		OnAttackBoss = function()
			rAttackBoss:FireServer()
		end,
		OnSkipTutorial = function()
			rSkipTutorial:FireServer()
		end,
		OnClickSound = function()
			SoundController.Play("ui_click")
		end,
	})
end)

-- Boot interactive Tutorial Overlay + animated 3D floating direction arrow
clientStep("TutorialController.Init", function()
	TutorialController.Init(screenGui, {
		OnSkipTutorial = function()
			rSkipTutorial:FireServer()
		end,
		OnRestartTutorial = function()
			rRestartTutorial:FireServer()
		end,
		OnOpenPanel = function(panelName)
			SoundController.Play("ui_tab")
			PanelsController.Toggle(panelName)
		end,
		OnTeleportHome = function()
			rTeleportHome:FireServer()
		end,
		OnCollectVault = function()
			rCollectVault:FireServer()
		end,
		OnActivateShield = function()
			rActivateShield:FireServer()
		end,
		OnPlaySound = function(key)
			SoundController.Play(key)
		end,
		OnOpenChanged = function(open)
			HudController.SetTutorialOpenState(open)
		end,
	})
end)

-- Boot all 12 Interactive Modal Panels (zero dead buttons!)
clientStep("PanelsController.Init", function()
	PanelsController.Init(screenGui, {
		OnPurchaseUpgrade = function(trackId)
			rPurchaseUpgrade:FireServer(trackId)
		end,
		OnApplyTheme = function(themeId)
			rApplyTheme:FireServer(themeId)
		end,
		OnToggleDecor = function(decorId)
			rToggleDecor:FireServer(decorId)
		end,
		OnTriggerPrestige = function()
			rTriggerPrestige:FireServer()
		end,
		OnToggleLock = function(uid)
			rToggleLock:FireServer(uid)
		end,
		OnToggleFavorite = function(uid)
			rToggleFavorite:FireServer(uid)
		end,
		OnBulkLockRarity = function(minOrder)
			rBulkLockRarity:FireServer(minOrder)
		end,
		OnSetInventorySort = function(mode)
			rSetInventorySort:FireServer(mode)
		end,
		OnDeploy = function(uid)
			rDeploy:FireServer(uid)
		end,
		OnUnequip = function(uid)
			rUnequip:FireServer(uid)
		end,
		OnApplyCreatureSkin = function(uid, skinId)
			rApplySkin:FireServer(uid, skinId)
		end,
		OnFuse = function(uids)
			rFuse:FireServer(uids)
		end,
		OnCraftItem = function(recipeId)
			rCraftItem:FireServer(recipeId)
		end,
		OnClanAction = function(action, a1, a2)
			rClanAction:FireServer(action, a1, a2)
		end,
		OnPartyAction = function(action, arg)
			rPartyAction:FireServer(action, arg)
		end,
		OnSocialPing = function(kind, targetUid)
			rSocialPing:FireServer(kind, targetUid)
		end,
		OnTriggerEmote = function(emote)
			rTriggerEmote:FireServer(emote)
		end,
		OnWorldTeleport = function(worldId, mode)
			rWorldTeleport:FireServer(worldId, mode)
		end,
		OnFastTravelBiome = function(worldId)
			PanelsController.Toggle("")
			rFastTravelBiome:FireServer(worldId)
		end,
		OnUpdateAccessibility = function(key, val)
			rUpdateAccessibility:FireServer(key, val)
		end,
		OnTogglePvpOptIn = function(enabled)
			rTogglePvpOptIn:FireServer(enabled)
		end,
		OnChallengePvpDuel = function(targetUid)
			rChallengePvpDuel:FireServer(targetUid)
		end,
		OnRestorePurchases = function()
			rRestorePurchases:FireServer()
		end,
		OnClaimDailyQuest = function(questId)
			rClaimDailyQuest:FireServer(questId)
		end,
		OnClaimPlaytimeReward = function(rewardId)
			rClaimPlaytime:FireServer(rewardId)
		end,
		OnClaimMilestone = function(milestoneId)
			rClaimMilestone:FireServer(milestoneId)
		end,
		OnOpenTutorial = function()
			TutorialController.Open()
		end,
		OnRestartTutorial = function()
			rRestartTutorial:FireServer()
		end,
		OnEquipAudioMood = function(moodId)
			rEquipAudioMood:FireServer(moodId)
		end,
		OnBuyPass = function(key)
			local def = Monetization.GamePasses[key]
			if not def then
				return
			end
			if def.GamePassId <= 0 then
				if RunService:IsStudio() then
					HudController.PushToast(
						"Creator Setup Needed (Studio)",
						`Configure GamePassId for "{def.Name}" (see CREATOR-HUB-LAUNCH-GUIDE-DE.md).`,
						"warning"
					)
				else
					HudController.PushToast(
						"Not Yet Available",
						`"{def.Name}" is currently preview-only. All 100 creatures & core features are 100% free!`,
						"info"
					)
				end
				return
			end
			local ok, err = pcall(function()
				MarketplaceService:PromptGamePassPurchase(localPlayer, def.GamePassId)
			end)
			if not ok then
				HudController.PushToast(
					"Purchase Prompt Unavailable",
					`Please try again shortly ({tostring(err)}).`,
					"warning"
				)
			end
		end,
		OnBuyProduct = function(key)
			local def = Monetization.DevProducts[key]
			if not def then
				return
			end
			if def.ProductId <= 0 then
				if RunService:IsStudio() then
					HudController.PushToast(
						"Creator Setup Needed (Studio)",
						`Configure ProductId for "{def.Name}" (see CREATOR-HUB-LAUNCH-GUIDE-DE.md).`,
						"warning"
					)
				else
					HudController.PushToast(
						"Not Yet Available",
						`"{def.Name}" is currently preview-only. All 100 creatures & core features are 100% free!`,
						"info"
					)
				end
				return
			end
			local ok, err = pcall(function()
				MarketplaceService:PromptProductPurchase(localPlayer, def.ProductId)
			end)
			if not ok then
				HudController.PushToast(
					"Purchase Prompt Unavailable",
					`Please try again shortly ({tostring(err)}).`,
					"warning"
				)
			end
		end,
		OnUpdateSetting = function(key, val)
			rUpdateSettings:FireServer(key, val)
		end,
		OnSubmitFeedback = function(cat, rating, note)
			rSubmitFeedback:FireServer(cat, rating, note)
		end,
		OnClickSound = function()
			SoundController.Play("ui_click")
		end,
	})
end)

-- Boot PC Keyboard, Mobile Touch & FULL Gamepad Controller Input
clientStep("InputController.Init", function()
	InputController.Init(screenGui, {
		OnDash = function()
			rRequestDash:FireServer()
			VisualEffectsController.HandleServerEffect("DashBurst", nil)
		end,
		OnTeleportHome = function()
			rTeleportHome:FireServer()
		end,
		OnActivateShield = function()
			rActivateShield:FireServer()
		end,
		OnCollectVault = function()
			rCollectVault:FireServer()
		end,
		OnTogglePanel = function(name)
			if name ~= "" and TutorialController.IsOpen() then
				TutorialController.Close()
			end
			SoundController.Play("ui_tab")
			PanelsController.Toggle(name)
		end,
		OnToggleTutorial = function()
			if not TutorialController.IsOpen() and PanelsController.IsOpen() then
				PanelsController.Toggle("")
			end
			TutorialController.Toggle()
		end,
		IsTutorialOpen = function()
			return TutorialController.IsOpen()
		end,
		OnCyclePanel = function(delta)
			SoundController.Play("ui_tab")
			PanelsController.CyclePanel(delta)
		end,
		IsPanelOpen = function()
			return PanelsController.IsOpen()
		end,
		OnCloseModal = function()
			return PanelsController.CloseConfirmModal()
		end,
		OnAttackBoss = function()
			rAttackBoss:FireServer()
		end,
	})
end)

-- Server -> Client event bindings
local lastSyncedGfxProfile: string? = nil
local lastSyncedReducedMotion: boolean? = nil

rStateSync.OnClientEvent:Connect(function(snap: Types.ClientStateSnapshot)
	if type(snap) ~= "table" then
		return
	end
	HudController.UpdateState(snap)
	PanelsController.SetSnapshot(snap)
	TutorialController.UpdateState(snap)
	VisualEffectsController.UpdateHomeGuideBeam(
		type(snap.CarryingText) == "string" and #snap.CarryingText > 0,
		snap.PlotIndex or 0
	)
	if snap.Settings then
		local vol = if type(snap.Settings.SfxVolume) == "number" then snap.Settings.SfxVolume else 0.8
		local mus = snap.Settings.MusicEnabled ~= false
		local lowGfx = snap.Settings.LowGraphicsMode == true
		local reduced = snap.Accessibility ~= nil and snap.Accessibility.ReducedMotion == true
		SoundController.ApplySettings(vol, mus)
		local sAny: any = snap.Settings
		if
			type(sAny.MusicVolume) == "number"
			or type(sAny.UiVolume) == "number"
			or type(sAny.EnvVolume) == "number"
		then
			SoundController.SetChannelVolumes({
				Music = sAny.MusicVolume,
				SFX = vol,
				UI = sAny.UiVolume,
				Environment = sAny.EnvVolume,
			})
		end
		local profile: "LOW" | "MEDIUM" | "HIGH" = if sAny.GraphicsProfile == "LOW"
			then "LOW"
			elseif sAny.GraphicsProfile == "HIGH" then "HIGH"
			elseif lowGfx then "LOW"
			else "MEDIUM"
		if lastSyncedGfxProfile ~= profile then
			lastSyncedGfxProfile = profile
			AnimationController.SetGraphicsProfile(profile)
			AtmosphereController.SetGraphicsProfile(profile, true)
			VisualEffectsController.SetGraphicsProfile(profile)
			VisualEffectsController.SetLowGraphics(profile == "LOW")
		end
		if lastSyncedReducedMotion ~= reduced then
			lastSyncedReducedMotion = reduced
			AnimationController.SetReducedMotion(reduced)
			CameraController.SetReducedMotion(reduced)
		end
		VisualEffectsController.SetCameraShake(snap.Settings.CameraShakeEnabled == true)
		TutorialController.SetPreferences(profile == "LOW", reduced)
		AtmosphereController.SyncPreferences(profile == "LOW", reduced, snap.Settings.PreferredLocale)
	end
	if snap.Accessibility then
		subtitlesEnabled = snap.Accessibility.TextSubtitles ~= false
		AtmosphereController.ApplyUiScale(screenGui, snap.Accessibility.UiScale or 1.0)
	end
	if snap.Settings and snap.Settings.PreferredLocale then
		AtmosphereController.ApplyLocaleLayout(screenGui, AtmosphereController.GetActiveLocale())
	end
end)

rToast.OnClientEvent:Connect(function(title: string, body: string, kind: string?)
	HudController.PushToast(title, body, kind)
end)

rRaidAlert.OnClientEvent:Connect(function(a: any, b: any, c: any)
	local msg = if type(c) == "boolean" then tostring(b or "") else tostring(a or "")
	local active = if type(c) == "boolean" then c else (b == true)
	HudController.SetRaidAlert(msg, active)
	if active then
		VisualEffectsController.TriggerCameraShake(0.65, 0.08, 0.45)
		if subtitlesEnabled then
			HudController.PushToast("🚨 [AUDIO: RAID ALARM]", msg, "danger")
		end
	end
end)

rEventUpdate.OnClientEvent:Connect(function(evt: Types.ActiveEventState?)
	HudController.UpdateEvent(evt)
	VisualEffectsController.SetActiveEventId(if evt then evt.Id else nil)
end)

rGlobalAnnounce.OnClientEvent:Connect(function(msg: string, rgb: { number }?)
	HudController.ShowGlobalAnnouncement(msg, rgb)
end)

rSoundEvent.OnClientEvent:Connect(function(soundKey: string)
	if type(soundKey) ~= "string" then
		return
	end
	SoundController.Play(soundKey)
	if soundKey == "prestige_ascend" or soundKey == "prestige" then
		VisualEffectsController.TriggerCameraShake(0.85, 0.05, 0.65)
	elseif soundKey == "boss_phase" then
		VisualEffectsController.TriggerCameraShake(0.55, 0.07, 0.4)
	end
end)

rVisualEffect.OnClientEvent:Connect(function(effectType: string, payload: any)
	if type(effectType) == "string" then
		VisualEffectsController.HandleServerEffect(effectType, payload)
	end
end)

rCelebration.OnClientEvent:Connect(function(title: string, subtitle: string, colorRgb: { number }?)
	if type(title) == "string" then
		VisualEffectsController.ShowCelebration(title, tostring(subtitle or ""), colorRgb)
	end
end)

rMissionUpdate.OnClientEvent:Connect(function(state: any)
	if type(state) == "table" and state.Completed == true and type(state.Title) == "string" then
		HudController.PushToast("🤝 Co-op Mission Complete!", state.Title, "gold")
	end
end)

rWeatherChanged.OnClientEvent:Connect(function(weatherName: any)
	if type(weatherName) == "string" then
		AtmosphereController.ApplyWeather(weatherName)
	end
end)

rGlobalEventSync.OnClientEvent:Connect(function(payload: any)
	if type(payload) == "table" and type(payload.EventId) == "string" then
		HudController.ShowGlobalAnnouncement(`🌍 GLOBAL SYNC EVENT: {payload.EventId}!`, { 90, 232, 255 })
	end
end)

rBossPhaseUpdate.OnClientEvent:Connect(function(payload: any)
	if type(payload) == "table" then
		local pNum = payload.Phase or 2
		local label = payload.Label or `PHASE {pNum}!`
		HudController.ShowGlobalAnnouncement(`⚡ BOSS {label}`, { 255, 86, 132 })
		if subtitlesEnabled then
			HudController.PushToast(`⚡ [AUDIO: BOSS PHASE {pNum}]`, label, "danger")
		end
	end
end)

rBossDamageFeedback.OnClientEvent:Connect(function(payload: any)
	if type(payload) == "table" and type(payload.Damage) == "number" and payload.Damage > 0 then
		if payload.Defeated then
			SoundController.Play("event_victory_fanfare")
			VisualEffectsController.ShowFloatingGain("🏆 BOSS DEFEATED!", Color3.fromRGB(255, 220, 88))
			VisualEffectsController.TriggerCameraShake(0.75, 0.05, 0.55)
		else
			VisualEffectsController.ShowFloatingGain(
				`-{math.floor(payload.Damage)} 💥`,
				Color3.fromRGB(255, 132, 168)
			)
		end
	end
end)

-- Optional dev-only server health overlay (Studio/Creator only, toggle F8, standalone ScreenGui)
clientStep("DevDiagnosticsController.Init", function()
	DevDiagnosticsController.Init()
end)

-- Passive player-initiated invite & capture helper (zero unsolicited popups on spawn!)
clientStep("CaptureAndInviteController.Init", function()
	CaptureAndInviteController.Init()
end)

-- Pull initial authoritative state immediately so HUD is never empty if StateSync fired during client load
pcall(function()
	VisualEffectsController.UpdateLoadingProgress(0.92, "Syncing sanctuary state")
end)
rRequestState:FireServer()

-- Immediately fade out branded loading splash — zero artificial waiting!
pcall(function()
	VisualEffectsController.UpdateLoadingProgress(1.0, "Welcome to Sunlit Sanctuary!")
	VisualEffectsController.DismissLoadingSplash()
end)

-- Friendly first-second arrival toast (non-blocking — player can move immediately!)
task.delay(1.0, function()
	HudController.PushToast(
		"Willkommen bei STEAL & SURVIVE 2027!",
		`v{Constants.GAME_VERSION} • Drücke [H] oder tippe [📖 TUTORIAL] für deinen Guide!`,
		"gold"
	)
end)

local clientBootMs = math.floor((os.clock() - clientBootStart) * 1000 + 0.5)
print(
	`[SS27 Client] Ready in {clientBootMs} ms — v{Constants.GAME_VERSION} (Tutorial [H] + 12 UI Panels + Gamepad + 13 Locales)`
)
