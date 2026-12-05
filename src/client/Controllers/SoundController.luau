--!strict
--[[
	SoundController.luau
	STEAL & SURVIVE 2027 (v2.3.0-rc1 — NEXT GENERATION VISUAL EXPERIENCE)
	Graceful 4-channel audio mixer & biome ambience controller:
	  • Channels: Music, SFX (Effects), UI (Interface), Environment (Biome Ambience)
	  • Backwards compatible with ApplySettings(sfxVol, musicOn) & Play(key)
	  • Safely skips nil AssetIds so zero console errors occur before Studio audio upload
	  • NEVER fabricates Roblox asset IDs!
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AudioConfig = require(Shared:WaitForChild("Config"):WaitForChild("AudioConfig"))

local SoundController = {}

export type AudioChannels = {
	Music: number,
	SFX: number,
	UI: number,
	Environment: number,
}

local channels: AudioChannels = {
	Music = 0.65,
	SFX = 0.85,
	UI = 0.80,
	Environment = 0.70,
}

local musicEnabled = true
local currentBiome: string = "Nexus"
local currentAmbienceKey: string = "ambient_nexus"
local activeMusic: Sound? = nil
local activeAmbience: Sound? = nil
local warnedMissing = false

local BIOME_AMBIENCE_KEYS: { [string]: string } = {
	Nexus = "ambient_nexus",
	SolarSpire = "ambient_solar_spire",
	CryoVault = "ambient_cryo_vault",
	VerdantDome = "ambient_verdant_dome",
	VoidCaldera = "ambient_void_caldera",
	PvpArena = "ambient_nexus",
}

local function clamp01(v: number): number
	return math.clamp(v, 0, 1)
end

local function isValidAssetId(assetId: string?): boolean
	if type(assetId) ~= "string" then
		return false
	end
	return string.match(assetId, "^rbxassetid://%d+$") ~= nil
end

local function getEffectiveVolume(def: AudioConfig.SoundDef): number
	if def.Category == "Music" then
		return if musicEnabled then def.Volume * channels.Music else 0
	elseif def.Category == "UI" then
		return def.Volume * channels.UI
	elseif def.Category == "Environment" then
		return if musicEnabled then def.Volume * channels.Environment else 0
	end
	return def.Volume * channels.SFX
end

local function syncActiveLoops()
	if activeMusic then
		local def = AudioConfig["ambient_nexus"]
		activeMusic.Volume = if def then getEffectiveVolume(def) else 0
	end
	if activeAmbience then
		local def = AudioConfig[currentAmbienceKey]
		activeAmbience.Volume = if def then getEffectiveVolume(def) else 0
	end
end

function SoundController.ApplySettings(newSfxVolume: number, newMusicEnabled: boolean)
	local vol = clamp01(newSfxVolume)
	channels.SFX = vol
	channels.UI = vol
	musicEnabled = newMusicEnabled
	syncActiveLoops()
end

function SoundController.SetChannelVolumes(update: {
	Music: number?,
	SFX: number?,
	UI: number?,
	Environment: number?,
})
	if type(update.Music) == "number" then
		channels.Music = clamp01(update.Music)
	end
	if type(update.SFX) == "number" then
		channels.SFX = clamp01(update.SFX)
	end
	if type(update.UI) == "number" then
		channels.UI = clamp01(update.UI)
	end
	if type(update.Environment) == "number" then
		channels.Environment = clamp01(update.Environment)
	end
	syncActiveLoops()
end

function SoundController.GetChannelVolumes(): AudioChannels
	return {
		Music = channels.Music,
		SFX = channels.SFX,
		UI = channels.UI,
		Environment = channels.Environment,
	}
end

function SoundController.GetCurrentBiomeAmbience(): (string, string)
	return currentBiome, currentAmbienceKey
end

function SoundController.SetBiomeAmbience(biomeId: string): string
	local key = BIOME_AMBIENCE_KEYS[biomeId] or "ambient_nexus"
	currentBiome = if BIOME_AMBIENCE_KEYS[biomeId] then biomeId else "Nexus"
	if key == currentAmbienceKey and activeAmbience then
		syncActiveLoops()
		return key
	end
	currentAmbienceKey = key
	if activeAmbience then
		activeAmbience:Stop()
		activeAmbience:Destroy()
		activeAmbience = nil
	end
	local def = AudioConfig[key]
	if def and isValidAssetId(def.AssetId) then
		local s = Instance.new("Sound")
		s.Name = `SS27_Ambience_{currentBiome}`
		s.SoundId = def.AssetId :: string
		s.Volume = getEffectiveVolume(def)
		s.PlaybackSpeed = def.Pitch
		s.Looped = true
		s.Parent = SoundService
		s:Play()
		activeAmbience = s
	end
	return key
end

function SoundController.Play(key: string)
	local def = AudioConfig[key]
	if not def then
		return
	end
	if not isValidAssetId(def.AssetId) then
		if not warnedMissing then
			warnedMissing = true
			-- Quiet single notice; 36 WAV files sit in assets/audio/ for creator bulk upload.
		end
		return
	end

	local vol = getEffectiveVolume(def)
	if vol <= 0.001 then
		return
	end

	local s = Instance.new("Sound")
	s.Name = `SFX_{key}`
	s.SoundId = def.AssetId :: string
	s.Volume = vol
	s.PlaybackSpeed = def.Pitch
	s.Looped = def.Looped
	s.Parent = SoundService
	s:Play()
	if not def.Looped then
		s.Ended:Connect(function()
			s:Destroy()
		end)
		task.delay(6, function()
			if s and s.Parent then
				s:Destroy()
			end
		end)
	else
		if def.Category == "Music" then
			if activeMusic then
				activeMusic:Destroy()
			end
			activeMusic = s
		elseif def.Category == "Environment" then
			if activeAmbience then
				activeAmbience:Destroy()
			end
			activeAmbience = s
		end
	end
end

function SoundController.StartAmbient()
	SoundController.Play("ambient_nexus")
	SoundController.SetBiomeAmbience("Nexus")
end

function SoundController.Init()
	local existing = SoundService:FindFirstChild("SS27_Sounds")
	if not existing then
		local f = Instance.new("Folder")
		f.Name = "SS27_Sounds"
		f.Parent = SoundService
	end
	SoundController.StartAmbient()
end

return SoundController
