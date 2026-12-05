--!strict
--[[
	Types.luau
	STEAL & SURVIVE 2027 — Strict Luau shared type definitions (v2.0.0-rc1, Schema v3).
]]

-- 10 Rarity Tiers (expanded from 8 -> 10 in v2.0.0-rc1)
export type RarityId =
	"Common"
	| "Uncommon"
	| "Rare"
	| "Epic"
	| "Legendary"
	| "Mythic"
	| "Divine"
	| "Celestial"
	| "Secret"
	| "Transcendent"

-- 12 Free World Mutation Tiers (expanded from 6 -> 12 in v2.0.0-rc1)
export type VariantId =
	"Normal"
	| "Giant"
	| "Golden"
	| "Frozen"
	| "Shadow"
	| "Radiant"
	| "Infernal"
	| "Prismatic"
	| "Diamond"
	| "Voidtouched"
	| "Cosmic"
	| "Celestial"

export type BiomeId = "Nexus" | "SolarSpire" | "CryoVault" | "VerdantDome" | "VoidCaldera" | "AstralSecret"

export type AnimStyle =
	"hover"
	| "bounce"
	| "orbit"
	| "flap"
	| "pulse"
	| "slither"
	| "glide"
	| "phase"
	| "coil"
	| "stalk"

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
	WorldId: string?, -- native world ID inside Worlds.luau (12-world mapping)
	PackId: string?, -- modular pack identifier ("core" | "pack2" | "pack3" | ...)
	BaseIncome: number, -- Energy per second at Mk.I Normal
	Ability: AbilityId,
	AbilityValue: number, -- Fractional bonus, e.g. 0.08 = +8%
	AbilityDescription: string,
	AnimStyle: AnimStyle,
	BodyShape: string, -- Used by CreatureModelBuilder for distinct multi-part silhouette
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
	Favorite: boolean?, -- Starred in professional inventory view (never accidentally fused!)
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

export type PurchaseHistoryEntry = {
	ReceiptId: string,
	ProductKey: string,
	RobuxSpent: number,
	GrantedAt: number,
}

export type PlayerAccessibility = {
	ColorblindMode: "None" | "Deuteranopia" | "Protanopia" | "Tritanopia",
	ReducedMotion: boolean,
	UiScale: number, -- 0.85 .. 1.30
	HighContrastHud: boolean,
	TextSubtitles: boolean,
}

export type PlayerStats = {
	TotalEnergyEarned: number,
	TotalCreaturesCollected: number,
	TotalFusions: number,
	TotalCrafts: number,
	TotalRaidsWon: number,
	TotalRaidsDefended: number,
	TotalEventsSurvived: number,
	TotalBossesDefeated: number,
	TotalPvpWins: number,
	TotalPvpLosses: number?,
	PlayTimeSeconds: number,
	LastLogoutTime: number,
	PityCounter: number,
}

export type PlayerSettings = {
	SfxVolume: number,
	MusicVolume: number?,
	UiVolume: number?,
	EnvVolume: number?,
	MusicEnabled: boolean,
	LowGraphicsMode: boolean,
	GraphicsProfile: ("LOW" | "MEDIUM" | "HIGH")?,
	CameraShakeEnabled: boolean,
	VisitorsAllowed: boolean,
	PvpOptIn: boolean, -- Optional PvP Arena (OFF by default — zero forced PvP!)
	PreferredLocale: string, -- "auto" or one of 13 locale codes
}

export type PlayerProfileData = {
	SchemaVersion: number, -- v3 in v2.0.0-rc1
	Energy: number,
	Shards: number, -- 100% earned via gameplay/free events/crafting (NEVER sold for Robux!)
	CosmeticPrisms: number, -- 100% PURE COSMETIC currency (replaces paid Shard packs!)
	VaultEnergy: number,
	Prestige: number,
	Creatures: { CreatureInstance },
	Resources: { [string]: number }, -- Deterministic crafting resources (7 types)
	CraftedRecipes: { [string]: boolean },
	Codex: { [string]: boolean },
	CodexMutations: { [string]: boolean }, -- e.g. "volt_pup:Golden" = true
	Trophies: { [string]: boolean },
	EasterEggs: { [string]: boolean },
	ClanId: string?,
	Upgrades: PlayerUpgrades,
	Cosmetics: PlayerCosmetics,
	Stats: PlayerStats,
	Settings: PlayerSettings,
	Accessibility: PlayerAccessibility,
	InventorySortMode: string?, -- "income" | "rarity" | "stage" | "name" | "newest"
	LastVisitedWorld: string?,
	Quests: PlayerQuestState,
	TutorialRewardsClaimed: { [string]: boolean },
	TutorialCompleted: boolean,
	OnboardingStep: number,
	HasVip: boolean,
	HasSupporter: boolean,
	HasAudioRadio: boolean,
	ActivePassTrials: { [string]: boolean }, -- Dec 2026 Pass Free Trial tracking (Owned vs Active)
	ProcessedReceipts: { string },
	PurchaseHistory: { PurchaseHistoryEntry },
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
	CosmeticPrisms: number,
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
	ClanId: string?,
	ClanTag: string?,
	OnboardingStep: number,
	TutorialCompleted: boolean,
	TutorialRewardsClaimed: { [string]: boolean }?,
	SessionSeconds: number,
	ClaimedPlaytimeIds: { string },
	ClaimedMilestones: { string }?,
	Quests: PlayerQuestState,
	ServerMission: ServerMissionState?,
	ActiveSeason: SeasonInfo?,
	NextGoal: GoalSummary?,
	HasVip: boolean,
	HasSupporter: boolean,
	HasAudioRadio: boolean,
	CarryingText: string?,
	Creatures: { CreatureInstance },
	Resources: { [string]: number },
	CraftedRecipes: { [string]: boolean },
	Codex: { [string]: boolean },
	CodexMutations: { [string]: boolean },
	Trophies: { [string]: boolean },
	Upgrades: PlayerUpgrades,
	Cosmetics: PlayerCosmetics,
	Settings: PlayerSettings,
	Accessibility: PlayerAccessibility,
	Stats: PlayerStats,
	PolicyPaidRandomRestricted: boolean,
	ActiveEvent: ActiveEventState?,
	ActiveWeather: string?,
	ServerRegion: string?,
	ActivePassTrials: { [string]: boolean }?,
	PaidEventCooldownRemaining: number?,
	PaidEventHourlyUsed: number?,
	PvpOptInCount: number?,
	ActiveClan: {
		ClanId: string,
		Name: string,
		Tag: string,
		LeaderUserId: number,
		MemberCount: number,
		MaxMembers: number,
		TournamentScore: number,
	}?,
	TopClans: { { ClanId: string, Name: string, Tag: string, MemberCount: number, Score: number } }?,
	CommunityGoalProgress: number?,
	CommunityGoalTarget: number?,
	ServerHealthGrade: string?,
	ActiveShardTier: string?,
	InventorySortMode: string?,
}

return {}
