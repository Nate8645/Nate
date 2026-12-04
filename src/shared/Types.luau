--!strict
--[[
	Types.luau
	STEAL & SURVIVE 2027 — Strict Luau shared type definitions (v1.0.0-rc2).
]]

export type RarityId = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythic" | "Divine" | "Secret"

export type VariantId = "Normal" | "Golden" | "Giant" | "Radiant" | "Prismatic" | "Voidtouched"

export type BiomeId = "Nexus" | "SolarSpire" | "CryoVault" | "VerdantDome" | "VoidCaldera" | "AstralSecret"

export type AnimStyle = "hover" | "bounce" | "orbit" | "flap" | "pulse" | "slither" | "glide" | "phase"

export type AbilityId =
	"IncomeBoost"
	| "ShieldRegen"
	| "SpeedAura"
	| "VaultGuard"
	| "MeteorShield"
	| "BossCrit"
	| "ShardMagnet"
	| "EchoWard"

export type CreatureDefinition = {
	Id: string,
	Name: string,
	Rarity: RarityId,
	Biome: BiomeId,
	BaseIncome: number, -- Energy per second at Mk.I Normal
	Ability: AbilityId,
	AbilityValue: number, -- Fractional bonus, e.g. 0.08 = +8%
	AbilityDescription: string,
	AnimStyle: AnimStyle,
	BodyShape: string, -- Used by CreatureModelBuilder for distinct silhouette
	PrimaryColor: { number }, -- {r, g, b} 0..255
	SecondaryColor: { number },
	AccentColor: { number },
	Scale: number,
	StealWeight: number, -- Slowdown factor when raided
	CodexLore: string,
	EvolutionNames: { string }, -- { "Mk.I name", "Mk.II name", "Mk.III name" }
}

export type CreatureInstance = {
	Uid: string, -- Globally unique server-issued ID (anti-duplication ledger!)
	SpeciesId: string,
	Stage: number, -- 1, 2, or 3
	Variant: VariantId,
	SlotIndex: number?, -- nil = stored in inventory, 1..N = deployed on base pedestal
	Locked: boolean, -- Vault-locked: NEVER targetable by Echo-heist or accidental fusion
	AcquiredAt: number,
	SkinId: string?,
}

export type PlayerUpgrades = {
	SlotsLevel: number,
	ShieldLevel: number,
	GateLevel: number,
	VaultLevel: number,
	FloorLevel: number,
	SpeedLevel: number,
}

export type PlayerCosmetics = {
	ActiveTheme: string,
	UnlockedThemes: { string },
	ActiveTrail: string,
	UnlockedTrails: { string },
	ActiveNametag: string,
	UnlockedNametags: { string },
	UnlockedDecorations: { string },
	PlacedDecorations: { string },
	UnlockedEmotes: { string },
	UnlockedSkins: { string },
	ActiveShieldSkin: string,
	UnlockedShieldSkins: { string },
	ActiveAudioMood: string,
	UnlockedAudioMoods: { string },
}

export type DailyQuestEntry = {
	Id: string,
	Progress: number,
	Target: number,
	Claimed: boolean,
}

export type PlayerQuestState = {
	DayKey: string, -- UTC YYYY-MM-DD
	Daily: { DailyQuestEntry },
	TotalDailyCompleted: number,
	TotalServerMissionsCompleted: number,
}

export type ServerMissionState = {
	Id: string,
	Title: string,
	Description: string,
	Metric: string,
	Progress: number,
	Target: number,
	RewardShards: number,
	RewardEnergy: number,
	CompletedCount: number,
	HypeRemaining: number,
}

export type SeasonInfo = {
	Id: string,
	Name: string,
	Badge: string,
	Description: string,
	BonusBiome: BiomeId,
	ShardBonusMult: number,
	AccentColor: { number },
	SkyColor: { number },
	DecayColor: { number },
	ClockTime: number,
}

export type GoalSummary = {
	Title: string,
	ProgressText: string,
	Ratio: number,
}

export type PlayerStats = {
	TotalEnergyEarned: number,
	TotalCreaturesCollected: number,
	TotalFusions: number,
	TotalRaidsWon: number,
	TotalRaidsDefended: number,
	TotalEventsSurvived: number,
	TotalBossesDefeated: number,
	PlayTimeSeconds: number,
	LastLogoutTime: number,
	PityCounter: number,
}

export type PlayerSettings = {
	SfxVolume: number,
	MusicEnabled: boolean,
	LowGraphicsMode: boolean,
	CameraShakeEnabled: boolean,
	VisitorsAllowed: boolean,
}

export type PlayerProfileData = {
	SchemaVersion: number,
	Energy: number,
	Shards: number,
	VaultEnergy: number,
	Prestige: number,
	Creatures: { CreatureInstance },
	Codex: { [string]: boolean },
	CodexMutations: { [string]: boolean }, -- e.g. "volt_pup:Golden" = true
	Trophies: { [string]: boolean },
	EasterEggs: { [string]: boolean },
	Upgrades: PlayerUpgrades,
	Cosmetics: PlayerCosmetics,
	Stats: PlayerStats,
	Settings: PlayerSettings,
	Quests: PlayerQuestState,
	TutorialRewardsClaimed: { [string]: boolean },
	TutorialCompleted: boolean,
	OnboardingStep: number,
	HasVip: boolean,
	HasSupporter: boolean,
	HasAudioRadio: boolean,
	ProcessedReceipts: { string },
}

export type ActiveRaidCarry = {
	ThiefUserId: number,
	VictimUserId: number,
	LootType: "VaultCore" | "CreatureEcho",
	EnergyAmount: number,
	SpeciesId: string?,
	Variant: VariantId?,
	StartedAt: number,
	ExpiresAt: number,
}

export type ActiveEventState = {
	Id: string,
	Name: string,
	Description: string,
	StartedAt: number,
	EndsAt: number,
	BossHealth: number?,
	BossMaxHealth: number?,
	Color: { number },
}

export type RarityConfig = {
	Id: RarityId,
	DisplayName: string,
	Order: number,
	Weight: number,
	Color: { number },
	GlowIntensity: number,
	IncomeMultiplier: number,
	FusionShardCost: number,
	CodexShardReward: number,
	AnnounceGlobally: boolean,
}

export type ClientStateSnapshot = {
	Energy: number,
	Shards: number,
	VaultEnergy: number,
	VaultCapacity: number,
	IncomePerSecond: number,
	Prestige: number,
	PrestigeTitle: string,
	PrestigeCost: number,
	FriendCount: number,
	FriendBonusPercent: number,
	MaxSlots: number,
	ShieldRemaining: number,
	ShieldCooldown: number,
	ImmunityRemaining: number,
	GateLevel: number,
	PlotIndex: number,
	OnboardingStep: number,
	TutorialCompleted: boolean,
	SessionSeconds: number,
	ClaimedPlaytimeIds: { string },
	Quests: PlayerQuestState,
	ServerMission: ServerMissionState?,
	ActiveSeason: SeasonInfo?,
	NextGoal: GoalSummary?,
	HasVip: boolean,
	HasSupporter: boolean,
	HasAudioRadio: boolean,
	CarryingText: string?,
	Creatures: { CreatureInstance },
	Codex: { [string]: boolean },
	CodexMutations: { [string]: boolean },
	Trophies: { [string]: boolean },
	Upgrades: PlayerUpgrades,
	Cosmetics: PlayerCosmetics,
	Settings: PlayerSettings,
	Stats: PlayerStats,
	PolicyPaidRandomRestricted: boolean,
	ActiveEvent: ActiveEventState?,
}

return {}
