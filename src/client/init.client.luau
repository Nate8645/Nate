--!strict
--[[
	init.client.luau
	STEAL & SURVIVE 2027 — Client Bootstrap & Controller Wiring.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Types = require(Shared:WaitForChild("Types"))
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))

local UI = ReplicatedStorage:WaitForChild("UI")
local Components = require(UI:WaitForChild("Components"))

local Controllers = script:WaitForChild("Controllers")
local SoundController = require(Controllers:WaitForChild("SoundController"))
local AnimationController = require(Controllers:WaitForChild("AnimationController"))
local VisualEffectsController = require(Controllers:WaitForChild("VisualEffectsController"))
local InputController = require(Controllers:WaitForChild("InputController"))
local PanelsController = require(Controllers:WaitForChild("PanelsController"))
local HudController = require(Controllers:WaitForChild("HudController"))
local AtmosphereController = require(Controllers:WaitForChild("AtmosphereController"))

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- Root ScreenGui (persists across character respawns!)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SS27_MainHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui
Components.AttachResponsiveScale(screenGui)

-- Wait safely for server remotes
local evStateSync = Remotes.WaitForClientEvent(Remotes.Names.StateSync)
local evToast = Remotes.WaitForClientEvent(Remotes.Names.Toast)
local evSound = Remotes.WaitForClientEvent(Remotes.Names.SoundEvent)
local evVfx = Remotes.WaitForClientEvent(Remotes.Names.VisualEffect)
local evRaidAlert = Remotes.WaitForClientEvent(Remotes.Names.RaidAlert)
local evEventUpdate = Remotes.WaitForClientEvent(Remotes.Names.EventUpdate)
local evGlobalAnnounce = Remotes.WaitForClientEvent(Remotes.Names.GlobalAnnouncement)
local evCelebration = Remotes.WaitForClientEvent(Remotes.Names.Celebration)

local reqState = Remotes.WaitForClientEvent(Remotes.Names.RequestState)
local reqCollectVault = Remotes.WaitForClientEvent(Remotes.Names.CollectVault)
local reqUpgrade = Remotes.WaitForClientEvent(Remotes.Names.PurchaseUpgrade)
local reqShield = Remotes.WaitForClientEvent(Remotes.Names.ActivateShield)
local reqToggleLock = Remotes.WaitForClientEvent(Remotes.Names.ToggleCreatureLock)
local reqDeploy = Remotes.WaitForClientEvent(Remotes.Names.DeployCreature)
local reqUnequip = Remotes.WaitForClientEvent(Remotes.Names.UnequipCreature)
local reqFuse = Remotes.WaitForClientEvent(Remotes.Names.FuseCreatures)
local reqTheme = Remotes.WaitForClientEvent(Remotes.Names.ApplyTheme)
local reqDecor = Remotes.WaitForClientEvent(Remotes.Names.ToggleDecoration)
local reqPrestige = Remotes.WaitForClientEvent(Remotes.Names.TriggerPrestige)
local reqHome = Remotes.WaitForClientEvent(Remotes.Names.TeleportHome)
local reqDash = Remotes.WaitForClientEvent(Remotes.Names.RequestDash)
local reqBuyPass = Remotes.WaitForClientEvent(Remotes.Names.RequestPurchasePass)
local reqBuyProduct = Remotes.WaitForClientEvent(Remotes.Names.RequestPurchaseProduct)
local reqSettings = Remotes.WaitForClientEvent(Remotes.Names.UpdateSettings)
local reqFeedback = Remotes.WaitForClientEvent(Remotes.Names.SubmitFeedback)
local reqAttackBoss = Remotes.WaitForClientEvent(Remotes.Names.AttackBoss)
local reqClaimDaily = Remotes.WaitForClientEvent(Remotes.Names.ClaimDailyQuest)
local reqClaimPlaytime = Remotes.WaitForClientEvent(Remotes.Names.ClaimPlaytimeReward)
local reqSkipTutorial = Remotes.WaitForClientEvent(Remotes.Names.SkipTutorial)
local reqAudioMood = Remotes.WaitForClientEvent(Remotes.Names.EquipAudioMood)

-- Initialize controllers
SoundController.Init()
VisualEffectsController.Init(screenGui)
AnimationController.Start()

local function playClick()
	SoundController.Play("ui_click")
end

PanelsController.Init(screenGui, {
	OnPurchaseUpgrade = function(trackId)
		reqUpgrade:FireServer(trackId)
	end,
	OnApplyTheme = function(themeId)
		reqTheme:FireServer(themeId)
	end,
	OnToggleDecor = function(decorId)
		reqDecor:FireServer(decorId)
	end,
	OnTriggerPrestige = function()
		reqPrestige:FireServer()
	end,
	OnToggleLock = function(uid)
		reqToggleLock:FireServer(uid)
	end,
	OnDeploy = function(uid)
		reqDeploy:FireServer(uid)
	end,
	OnUnequip = function(uid)
		reqUnequip:FireServer(uid)
	end,
	OnFuse = function(uids)
		reqFuse:FireServer(uids)
	end,
	OnBuyPass = function(key)
		reqBuyPass:FireServer(key)
	end,
	OnBuyProduct = function(key)
		reqBuyProduct:FireServer(key)
	end,
	OnClaimDailyQuest = function(questId)
		reqClaimDaily:FireServer(questId)
	end,
	OnClaimPlaytimeReward = function(rewardId)
		reqClaimPlaytime:FireServer(rewardId)
	end,
	OnEquipAudioMood = function(moodId)
		reqAudioMood:FireServer(moodId)
	end,
	OnUpdateSetting = function(key, val)
		reqSettings:FireServer(key, val)
	end,
	OnSubmitFeedback = function(cat, rating, note)
		reqFeedback:FireServer(cat, rating, note)
	end,
	OnClickSound = playClick,
})

HudController.Init(screenGui, {
	OnTogglePanel = function(name)
		PanelsController.Toggle(name)
	end,
	OnCollectVault = function()
		reqCollectVault:FireServer()
	end,
	OnTeleportHome = function()
		reqHome:FireServer()
	end,
	OnAttackBoss = function()
		reqAttackBoss:FireServer()
	end,
	OnSkipTutorial = function()
		reqSkipTutorial:FireServer()
	end,
	OnClickSound = playClick,
})

InputController.Init(screenGui, {
	OnDash = function()
		reqDash:FireServer()
	end,
	OnTeleportHome = function()
		reqHome:FireServer()
	end,
	OnActivateShield = function()
		reqShield:FireServer()
	end,
	OnCollectVault = function()
		reqCollectVault:FireServer()
	end,
	OnTogglePanel = function(name)
		PanelsController.Toggle(name)
	end,
})

-- Bind Server -> Client listeners
evStateSync.OnClientEvent:Connect(function(snap: Types.ClientStateSnapshot)
	if type(snap) ~= "table" then
		return
	end
	HudController.UpdateState(snap)
	PanelsController.SetSnapshot(snap)
	SoundController.ApplySettings(snap.Settings.SfxVolume, snap.Settings.MusicEnabled)
	AnimationController.SetLowGraphics(snap.Settings.LowGraphicsMode)
	VisualEffectsController.SetLowGraphics(snap.Settings.LowGraphicsMode)
	VisualEffectsController.SetCameraShake(snap.Settings.CameraShakeEnabled)
	VisualEffectsController.SetActiveEventId(if snap.ActiveEvent then snap.ActiveEvent.Id else nil)
	AtmosphereController.SyncPreferences(
		snap.Settings.LowGraphicsMode,
		if snap.Accessibility then snap.Accessibility.ReducedMotion else false,
		snap.Settings.PreferredLocale
	)
	if snap.ActiveWeather then
		AtmosphereController.ApplyWeather(snap.ActiveWeather)
	end
	VisualEffectsController.UpdateHomeGuideBeam(
		snap.CarryingText ~= nil and #snap.CarryingText > 0,
		snap.PlotIndex
	)
end)

evToast.OnClientEvent:Connect(function(title: string, body: string, kind: string?)
	HudController.PushToast(tostring(title), tostring(body), kind)
end)

evSound.OnClientEvent:Connect(function(key: string)
	if type(key) == "string" then
		SoundController.Play(key)
	end
end)

evVfx.OnClientEvent:Connect(function(effectType: string, payload: any)
	if type(effectType) == "string" then
		VisualEffectsController.HandleServerEffect(effectType, payload)
	end
end)

evRaidAlert.OnClientEvent:Connect(function(_raiderName: string, message: string, active: boolean)
	HudController.SetRaidAlert(tostring(message), active == true)
end)

evEventUpdate.OnClientEvent:Connect(function(evt: Types.ActiveEventState?)
	HudController.UpdateEvent(evt)
	VisualEffectsController.SetActiveEventId(if evt then evt.Id else nil)
end)

evCelebration.OnClientEvent:Connect(function(title: string, subtitle: string, colorRgb: { number }?)
	VisualEffectsController.ShowCelebration(tostring(title), tostring(subtitle), colorRgb)
end)

evGlobalAnnounce.OnClientEvent:Connect(function(message: string, colorRgb: { number }?)
	HudController.ShowGlobalAnnouncement(tostring(message), colorRgb)
end)

-- Start dynamic weather, day-night cycle & adaptive mobile LOD controller
AtmosphereController.Start()

-- Request initial full state snapshot
reqState:FireServer()

print(`[SS27 Client] {Constants.GAME_NAME} v{Constants.GAME_VERSION} HUD initialized!`)
