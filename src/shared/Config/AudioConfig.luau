--!strict
--[[
	AudioConfig.luau
	STEAL & SURVIVE 2027 — Sound effect & ambient music registry.

	ZERO fake/stolen rbxassetid links!
	All 24 original royalty-free .wav files are generated in `assets/audio/`.
	Upload them inside Roblox Studio (Asset Manager -> Audio -> Bulk Import)
	and paste your assigned numeric ID strings ("rbxassetid://123456789") below.
	While AssetId is nil, SoundController skips playback silently with zero errors.
]]

export type SoundDef = {
	Key: string,
	LocalFile: string,
	AssetId: string?, -- Replace nil with "rbxassetid://<YOUR_UPLOADED_ID>"
	Volume: number,
	Pitch: number,
	Looped: boolean,
	Category: "SFX" | "Music" | "UI",
}

local SOUNDS: { [string]: SoundDef } = {
	ui_click = {
		Key = "ui_click",
		LocalFile = "assets/audio/ui_click.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.45,
		Pitch = 1.0,
		Looped = false,
		Category = "UI",
	},
	collect_energy = {
		Key = "collect_energy",
		LocalFile = "assets/audio/collect_energy.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.55,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	collect_shard = {
		Key = "collect_shard",
		LocalFile = "assets/audio/collect_shard.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.6,
		Pitch = 1.05,
		Looped = false,
		Category = "SFX",
	},
	creature_pickup = {
		Key = "creature_pickup",
		LocalFile = "assets/audio/creature_pickup.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.65,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	creature_deploy = {
		Key = "creature_deploy",
		LocalFile = "assets/audio/creature_deploy.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.65,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	rare_spawn = {
		Key = "rare_spawn",
		LocalFile = "assets/audio/rare_spawn.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.7,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	upgrade_success = {
		Key = "upgrade_success",
		LocalFile = "assets/audio/upgrade_success.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.65,
		Pitch = 1.0,
		Looped = false,
		Category = "UI",
	},
	fusion_evolve = {
		Key = "fusion_evolve",
		LocalFile = "assets/audio/fusion_evolve.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.75,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	shield_activate = {
		Key = "shield_activate",
		LocalFile = "assets/audio/shield_activate.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.65,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	raid_alarm = {
		Key = "raid_alarm",
		LocalFile = "assets/audio/raid_alarm.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.72,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	meteor_impact = {
		Key = "meteor_impact",
		LocalFile = "assets/audio/meteor_impact.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.7,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	prestige_ascend = {
		Key = "prestige_ascend",
		LocalFile = "assets/audio/prestige_ascend.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.8,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	ambient_nexus = {
		Key = "ambient_nexus",
		LocalFile = "assets/audio/ambient_nexus.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.22,
		Pitch = 1.0,
		Looped = true,
		Category = "Music",
	},
	ui_tab = {
		Key = "ui_tab",
		LocalFile = "assets/audio/ui_tab.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.38,
		Pitch = 1.08,
		Looped = false,
		Category = "UI",
	},
	craft_success = {
		Key = "craft_success",
		LocalFile = "assets/audio/craft_success.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.7,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	clan_fanfare = {
		Key = "clan_fanfare",
		LocalFile = "assets/audio/clan_fanfare.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.72,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	portal_whoosh = {
		Key = "portal_whoosh",
		LocalFile = "assets/audio/portal_whoosh.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.62,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	weather_shift = {
		Key = "weather_shift",
		LocalFile = "assets/audio/weather_shift.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.42,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	boss_phase = {
		Key = "boss_phase",
		LocalFile = "assets/audio/boss_phase.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.78,
		Pitch = 0.95,
		Looped = false,
		Category = "SFX",
	},
	pvp_duel = {
		Key = "pvp_duel",
		LocalFile = "assets/audio/pvp_duel.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.68,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	-- v2.1.0-rc1 Premium Game Design Edition — 4 new original royalty-free WAVs (total: 24)
	tutorial_open = {
		Key = "tutorial_open",
		LocalFile = "assets/audio/tutorial_open.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.44,
		Pitch = 1.02,
		Looped = false,
		Category = "UI",
	},
	tutorial_step = {
		Key = "tutorial_step",
		LocalFile = "assets/audio/tutorial_step.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.62,
		Pitch = 1.04,
		Looped = false,
		Category = "UI",
	},
	tutorial_complete = {
		Key = "tutorial_complete",
		LocalFile = "assets/audio/tutorial_complete.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.78,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
	milestone_claim = {
		Key = "milestone_claim",
		LocalFile = "assets/audio/milestone_claim.wav",
		AssetId = nil, -- TODO_UPLOAD_ASSET
		Volume = 0.72,
		Pitch = 1.0,
		Looped = false,
		Category = "SFX",
	},
}

return table.freeze(SOUNDS)
