--!strict
--[[
	Types.luau
	STEAL & SURVIVE 2027 — Strict Luau shared type definitions.
]]

export type RarityId = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythic" | "Divine" | "Secret"

export type VariantId = "Normal" | "Golden" | "Giant" | "Radiant"

export type BiomeId = "Nexus" | "SolarSpire" | "CryoVault" | "VerdantDome" | "VoidCaldera" | "AstralSecret"

export type AnimStyle = "hover" | "bounce" | "orbit" | "flap" | "pulse" | "slither"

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
	Trophies: { [string]: boolean },
	EasterEggs: { [string]: boolean },
	Upgrades: PlayerUpgrades,
	Cosmetics: PlayerCosmetics,
	Stats: PlayerStats,
	Settings: PlayerSettings,
	OnboardingStep: number,
	HasVip: boolean,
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
	PrestigeCost: number,
	MaxSlots: number,
	ShieldRemaining: number,
	ShieldCooldown: number,
	ImmunityRemaining: number,
	GateLevel: number,
	PlotIndex: number,
	OnboardingStep: number,
	HasVip: boolean,
	CarryingText: string?,
	Creatures: { CreatureInstance },
	Codex: { [string]: boolean },
	Trophies: { [string]: boolean },
	Upgrades: PlayerUpgrades,
	Cosmetics: PlayerCosmetics,
	Settings: PlayerSettings,
	Stats: PlayerStats,
	PolicyPaidRandomRestricted: boolean,
	ActiveEvent: ActiveEventState?,
}

return {}
