--!strict
--[[
	SoundController.luau
	STEAL & SURVIVE 2027 — Safe SFX & Ambient Music Controller.
	Silently skips sounds whose AssetId is nil (awaiting Creator Hub audio upload)
	so Studio Play Mode runs with ZERO asset-load errors out of the box.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AudioConfig = require(Shared:WaitForChild("Config"):WaitForChild("AudioConfig"))

local SoundController = {}

local sfxVolume = 0.8
local musicEnabled = true
local soundFolder: Folder? = nil
local musicSound: Sound? = nil

function SoundController.Init()
	local f = Instance.new("Folder")
	f.Name = "SS27_Sounds"
	f.Parent = SoundService
	soundFolder = f

	-- Pre-create ambient loop if an uploaded asset ID has been configured
	local ambientDef = AudioConfig.ambient_nexus
	if ambientDef and type(ambientDef.AssetId) == "string" and #ambientDef.AssetId > 0 then
		local s = Instance.new("Sound")
		s.Name = "AmbientNexus"
		s.SoundId = ambientDef.AssetId
		s.Volume = ambientDef.Volume
		s.Looped = true
		s.Parent = f
		musicSound = s
		if musicEnabled then
			s:Play()
		end
	end
end

function SoundController.ApplySettings(newSfxVolume: number, newMusicEnabled: boolean)
	sfxVolume = math.clamp(newSfxVolume, 0, 1)
	musicEnabled = newMusicEnabled
	if musicSound then
		if musicEnabled then
			if not musicSound.IsPlaying then
				musicSound:Play()
			end
		else
			if musicSound.IsPlaying then
				musicSound:Stop()
			end
		end
	end
end

function SoundController.Play(key: string)
	local def = AudioConfig[key]
	if not def or not soundFolder then
		return
	end
	if type(def.AssetId) ~= "string" or #def.AssetId == 0 then
		-- Not uploaded yet; skip cleanly without console spam
		return
	end
	if def.Category == "Music" and not musicEnabled then
		return
	end

	local sound = Instance.new("Sound")
	sound.Name = key
	sound.SoundId = def.AssetId
	sound.Volume = def.Volume * sfxVolume
	sound.PlaybackSpeed = def.Pitch + (math.random() - 0.5) * 0.06
	sound.Looped = false
	sound.Parent = soundFolder
	sound:Play()
	sound.Ended:Connect(function()
		sound:Destroy()
	end)
	task.delay(8, function()
		if sound.Parent then
			sound:Destroy()
		end
	end)
end

return SoundController
