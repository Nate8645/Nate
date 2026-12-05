--!strict
--[[
	AtmosphereController.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — Dynamic Weather, Day-Night Cycle,
	Adaptive Mobile Performance LOD & Accessibility/Localization Helper.

	• Smoothly blends stylized sky/lighting presets for all active server weather states
	• Gentle low-cost day-night cycle respecting `Accessibility.ReducedMotion`
	• Adaptive device GFX tier ("High" | "Medium" | "Low") driven by real rolling frame dt
	  (auto-lowers particle density & distant bob frequency on low-end phones/tablets)
	• Resolves 12-language locale (EN/DE/FR/ES/PT/IT/TR/SQ/AR[RTL]/JA/KO/ID) via `Localization.luau`
]]

local Lighting = game:GetService("Lighting")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Constants = require(Shared:WaitForChild("Constants"))
local Localization = require(Shared:WaitForChild("Config"):WaitForChild("Localization"))
local Remotes = require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))

export type GfxTier = "High" | "Medium" | "Low"

export type WeatherPreset = {
	ClockTime: number,
	Ambient: Color3,
	Brightness: number,
	FogEnd: number,
}

local WEATHER_PRESETS: { [string]: WeatherPreset } = {
	ClearAurora = {
		ClockTime = 17.6,
		Ambient = Color3.fromRGB(48, 58, 92),
		Brightness = 2.4,
		FogEnd = 1200,
	},
	SunbeamHaze = {
		ClockTime = 16.4,
		Ambient = Color3.fromRGB(88, 62, 42),
		Brightness = 2.9,
		FogEnd = 1050,
	},
	AuroraSnow = {
		ClockTime = 19.2,
		Ambient = Color3.fromRGB(42, 72, 108),
		Brightness = 2.1,
		FogEnd = 880,
	},
	PrismSpores = {
		ClockTime = 15.8,
		Ambient = Color3.fromRGB(36, 76, 66),
		Brightness = 2.5,
		FogEnd = 960,
	},
	Starfall = {
		ClockTime = 22.0,
		Ambient = Color3.fromRGB(32, 40, 74),
		Brightness = 1.9,
		FogEnd = 1300,
	},
	BubbleCurrent = {
		ClockTime = 11.5,
		Ambient = Color3.fromRGB(28, 86, 112),
		Brightness = 2.25,
		FogEnd = 780,
	},
	HighClouds = {
		ClockTime = 13.8,
		Ambient = Color3.fromRGB(72, 92, 118),
		Brightness = 2.85,
		FogEnd = 1500,
	},
	DigitalMist = {
		ClockTime = 20.6,
		Ambient = Color3.fromRGB(36, 52, 88),
		Brightness = 2.05,
		FogEnd = 860,
	},
	GoldenDust = {
		ClockTime = 16.9,
		Ambient = Color3.fromRGB(98, 74, 42),
		Brightness = 2.65,
		FogEnd = 920,
	},
	NeonRain = {
		ClockTime = 21.4,
		Ambient = Color3.fromRGB(54, 34, 88),
		Brightness = 2.0,
		FogEnd = 820,
	},
	IonStorm = {
		ClockTime = 20.6,
		Ambient = Color3.fromRGB(34, 62, 98),
		Brightness = 2.2,
		FogEnd = 780,
	},
	EmberAsh = {
		ClockTime = 19.8,
		Ambient = Color3.fromRGB(84, 38, 28),
		Brightness = 2.3,
		FogEnd = 760,
	},
	VoidRift = {
		ClockTime = 23.4,
		Ambient = Color3.fromRGB(42, 22, 72),
		Brightness = 1.8,
		FogEnd = 920,
	},
}

local AtmosphereController = {}

local currentWeather = "ClearAurora"
local biomeConn: RBXScriptConnection? = nil
local currentTier: GfxTier = "High"
local manualLowGfx = false
local reducedMotion = false
local activeLocale = "en"
local dayPhase = 0
local frameSum = 0
local frameCount = 0
local started = false
local onWeatherChangedCb: ((string) -> ())? = nil

function AtmosphereController.SetOnWeatherChanged(fn: ((string) -> ())?)
	onWeatherChangedCb = fn
end

function AtmosphereController.ApplyLocaleLayout(rootGui: Instance, locale: string?)
	local code = locale or activeLocale
	local isRtl = Localization.IsRTL(code)
	pcall(function()
		for _, desc in ipairs(rootGui:GetDescendants()) do
			if desc:GetAttribute("RtlAware") == true and desc:IsA("TextLabel") then
				desc.TextXAlignment = if isRtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
			end
		end
	end)
end

function AtmosphereController.ApplyUiScale(rootGui: Instance, scaleFactor: number)
	local clamped = math.clamp(tonumber(scaleFactor) or 1.0, 0.85, 1.30)
	local uiScale = rootGui:FindFirstChildOfClass("UIScale")
	if uiScale then
		uiScale.Scale = clamped
	end
end

function AtmosphereController.GetGfxTier(): GfxTier
	if manualLowGfx then
		return "Low"
	end
	return currentTier
end

function AtmosphereController.GetParticleScale(): number
	local tier = AtmosphereController.GetGfxTier()
	if reducedMotion or tier == "Low" then
		return 0.25
	elseif tier == "Medium" then
		return 0.60
	end
	return 1.0
end

function AtmosphereController.GetActiveWeather(): string
	return currentWeather
end

function AtmosphereController.GetActiveLocale(): string
	return activeLocale
end

function AtmosphereController.T(key: string, params: { [string]: string | number }?): string
	return Localization.T(activeLocale, key, params)
end

function AtmosphereController.IsRTL(): boolean
	return Localization.IsRTL(activeLocale)
end

function AtmosphereController.ApplyWeather(weatherName: string)
	local preset = WEATHER_PRESETS[weatherName]
	if not preset then
		return
	end
	currentWeather = weatherName
	pcall(function()
		Lighting.Ambient = preset.Ambient
		Lighting.Brightness = preset.Brightness
		Lighting.FogEnd = preset.FogEnd
		Lighting.ClockTime = preset.ClockTime
	end)
	if onWeatherChangedCb then
		pcall(onWeatherChangedCb, weatherName)
	end
end

function AtmosphereController.SyncPreferences(
	lowGfx: boolean?,
	isReducedMotion: boolean?,
	preferredLocale: string?
)
	manualLowGfx = lowGfx == true
	reducedMotion = isReducedMotion == true
	if preferredLocale and preferredLocale ~= "auto" and Localization.IsSupported(preferredLocale) then
		activeLocale = preferredLocale
	else
		local ok, sysLoc = pcall(function()
			return LocalizationService.RobloxLocaleId
		end)
		activeLocale = Localization.ResolveRobloxLocale(if ok then sysLoc else "en")
	end
end

function AtmosphereController.Start()
	if started then
		return
	end
	started = true
	AtmosphereController.SyncPreferences(false, false, "auto")
	if Constants.DEFAULT_DYNAMIC_WEATHER_ENABLED then
		AtmosphereController.ApplyWeather(currentWeather)
	else
		-- RC4 static flicker-free daylight baseline (no dynamic weather tint shifts or clock drift)
		currentWeather = "ClearAurora"
		pcall(function()
			Lighting.ClockTime = 14.0
			Lighting.Brightness = 2.0
			Lighting.Ambient = Color3.fromRGB(108, 118, 142)
			Lighting.OutdoorAmbient = Color3.fromRGB(122, 134, 162)
			Lighting.FogEnd = 1600
		end)
	end

	task.spawn(function()
		local ok, ev = pcall(function()
			return Remotes.WaitForClientEvent(Remotes.Names.WeatherChanged, 10)
		end)
		if ok and ev then
			ev.OnClientEvent:Connect(function(weatherName: any)
				if Constants.DEFAULT_DYNAMIC_WEATHER_ENABLED and type(weatherName) == "string" then
					AtmosphereController.ApplyWeather(weatherName)
				end
			end)
		end
	end)

	if biomeConn then
		biomeConn:Disconnect()
		biomeConn = nil
	end
	local biomeCheckAccum = 0
	biomeConn = RunService.Heartbeat:Connect(function(dt: number)
		if dt <= 0 or dt > 1 then
			return
		end
		-- Throttled 2 Hz spatial biome check for dynamic 5-world ambience switching
		biomeCheckAccum += dt
		if biomeCheckAccum >= 0.5 then
			biomeCheckAccum = 0
			local lp = Players.LocalPlayer
			local ch = if lp then lp.Character else nil
			local hrp = if ch then ch:FindFirstChild("HumanoidRootPart") else nil
			if hrp and hrp:IsA("BasePart") then
				AtmosphereController.StepBiomeFromPosition(hrp.Position)
			end
		end
		-- Adaptive mobile GFX tier sampling (every 60 frames, real dt — never fabricated!)
		frameSum += dt
		frameCount += 1
		if frameCount >= 60 then
			local avgFps = frameCount / math.max(0.001, frameSum)
			frameSum = 0
			frameCount = 0
			if avgFps < Constants.PERF_LOW_FPS_THRESHOLD then
				currentTier = "Low"
			elseif avgFps < Constants.PERF_HIGH_FPS_THRESHOLD then
				currentTier = "Medium"
			else
				currentTier = "High"
			end
		end

		-- Subtle day-night sky drift (disabled when lighting animations OFF or ReducedMotion enabled)
		if Constants.DEFAULT_LIGHTING_ANIMATIONS_ENABLED and not reducedMotion then
			dayPhase += dt * 0.008
			local preset = WEATHER_PRESETS[currentWeather]
			if preset then
				pcall(function()
					Lighting.ClockTime = (preset.ClockTime + math.sin(dayPhase) * 0.45) % 24
				end)
			end
		end
	end)
end

local ArtPalette = require(Shared:WaitForChild("Config"):WaitForChild("ArtPalette"))

local graphicsProfile: "LOW" | "MEDIUM" | "HIGH" = "MEDIUM"
local manualProfileOverride = false

--- v2.3.0-rc1: Explicit 3-tier graphics profile selector (LOW / MEDIUM / HIGH).
--- Strictly preserves RC4 visual stability defaults (never turns on Bloom/SunRays!).
function AtmosphereController.SetGraphicsProfile(
	profile: "LOW" | "MEDIUM" | "HIGH",
	isManual: boolean?
): ArtPalette.GraphicsProfileConfig
	local resolved: "LOW" | "MEDIUM" | "HIGH" = if profile == "LOW" or profile == "HIGH"
		then profile
		else "MEDIUM"
	graphicsProfile = resolved
	if isManual ~= nil then
		manualProfileOverride = isManual
	end
	local cfg = ArtPalette.GetGraphicsProfile(resolved)
	currentTier = if resolved == "LOW" then "Low" elseif resolved == "HIGH" then "High" else "Medium"
	AtmosphereController.SyncPreferences(resolved == "LOW", reducedMotion, activeLocale)
	pcall(function()
		Lighting.GlobalShadows = cfg.GlobalShadows
	end)
	return cfg
end

function AtmosphereController.GetGraphicsProfile(): "LOW" | "MEDIUM" | "HIGH"
	return graphicsProfile
end

function AtmosphereController.IsManualOverride(): boolean
	return manualProfileOverride
end

function AtmosphereController.ClearManualOverride()
	manualProfileOverride = false
end

--- Evaluates FPS sample and selects adaptive graphics profile unless user set a manual override.
function AtmosphereController.EvaluateAdaptiveProfile(avgFps: number): "LOW" | "MEDIUM" | "HIGH"
	if manualProfileOverride then
		return graphicsProfile
	end
	local target: "LOW" | "MEDIUM" | "HIGH" = if avgFps < Constants.PERF_LOW_FPS_THRESHOLD
		then "LOW"
		elseif avgFps < Constants.PERF_HIGH_FPS_THRESHOLD then "MEDIUM"
		else "HIGH"
	if target ~= graphicsProfile then
		AtmosphereController.SetGraphicsProfile(target, false)
	end
	return graphicsProfile
end

function AtmosphereController.GetBiomeAtmosphere(biomeId: string): ArtPalette.BiomePalette
	return ArtPalette.GetBiome(biomeId)
end

local lastDetectedBiome: string = "Nexus"
local onBiomeChangedCb: ((string) -> ())? = nil

--- Maps a world-space XZ position to the active sanctuary biome for dynamic ambience switching.
--- Anchors match WorldVisualRebuild/WorldBuilder:
---   SolarSpire (+83.1, -34.4), CryoVault (-83.1, -34.4),
---   VerdantDome (+83.1, +34.4), VoidCaldera (-83.1, +34.4), center = Nexus.
function AtmosphereController.DetectBiomeAtPosition(pos: Vector3): string
	local x = pos.X
	local z = pos.Z
	local distCenter = math.sqrt(x * x + z * z)
	if distCenter < 52 then
		return "Nexus"
	end
	if x >= 0 and z < 0 then
		return "SolarSpire"
	elseif x < 0 and z < 0 then
		return "CryoVault"
	elseif x >= 0 and z >= 0 then
		return "VerdantDome"
	else
		return "VoidCaldera"
	end
end

function AtmosphereController.GetCurrentBiome(): string
	return lastDetectedBiome
end

function AtmosphereController.SetOnBiomeChanged(cb: ((string) -> ())?)
	onBiomeChangedCb = cb
end

function AtmosphereController.StepBiomeFromPosition(pos: Vector3): string
	local detected = AtmosphereController.DetectBiomeAtPosition(pos)
	if detected ~= lastDetectedBiome then
		lastDetectedBiome = detected
		if onBiomeChangedCb then
			onBiomeChangedCb(detected)
		end
	end
	return detected
end

AtmosphereController.Presets = WEATHER_PRESETS

return AtmosphereController
