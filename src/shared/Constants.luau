--!strict
--[[
	Constants.luau
	STEAL & SURVIVE 2027 — Global game constants & immutable balance guardrails.
	All values are shared for read-only UI previews; server always computes authority.
]]

local Constants = {
	GAME_NAME = "STEAL & SURVIVE 2027",
	GAME_VERSION = "1.0.0-rc2",
	DATA_SCHEMA_VERSION = 2,
	DATASTORE_NAME = "StealAndSurvive2027_PlayerData_v1",
	LEADERBOARD_STORE_ENERGY = "StealAndSurvive2027_LB_Energy_v1",
	LEADERBOARD_STORE_PRESTIGE = "StealAndSurvive2027_LB_Prestige_v1",
	FEEDBACK_STORE_NAME = "StealAndSurvive2027_Feedback_v1",

	-- World layout
	MAX_PLAYERS_PER_SERVER = 8,
	NEXUS_RADIUS = 58,
	PLOT_RING_RADIUS = 138,
	PLOT_SIZE_X = 48,
	PLOT_SIZE_Z = 52,
	FLOOR_HEIGHT = 18,
	MAX_FLOORS = 3,
	SECRET_ISLAND_HEIGHT = 175,
	SECRET_ISLAND_POS_X = 0,
	SECRET_ISLAND_POS_Z = 0,

	-- Simulation ticks (seconds)
	INCOME_TICK_INTERVAL = 1.0,
	CREATURE_SPAWN_INTERVAL = 4.2,
	MAX_WILD_CREATURES = 24,
	WILD_CREATURE_LIFETIME = 95,
	AUTOSAVE_INTERVAL = 180,
	LEADERBOARD_SYNC_INTERVAL = 45,
	STATE_SYNC_MIN_INTERVAL = 0.25,

	-- First-10-seconds friendly defaults
	STARTING_ENERGY = 120,
	STARTING_SHARDS = 12,
	STARTING_SLOTS = 4,
	BASE_WALK_SPEED = 21,
	CARRY_WALK_SPEED_MULT = 0.85,
	RAID_CARRY_WALK_SPEED_MULT = 0.78,
	DASH_SPEED_BOOST = 14,
	DASH_DURATION = 0.45,
	DASH_COOLDOWN = 4.0,

	-- Fair Raid & Anti-Griefing Rules
	NEWCOMER_SHIELD_SECONDS = 120,
	POST_RAID_IMMUNITY_SECONDS = 90,
	SAME_TARGET_COOLDOWN_SECONDS = 120,
	BASE_MANUAL_SHIELD_DURATION = 35,
	BASE_MANUAL_SHIELD_COOLDOWN = 75,
	RAID_VAULT_STEAL_RATIO = 0.22, -- Max 22% of UNCOLLECTED vault energy (never banked energy!)
	RAID_MAX_VAULT_STEAL_ENERGY = 250000,
	RAID_ECHO_COPY_BONUS_RATIO = 0.35, -- Thief gets a Holo-Echo bounty; locked/evolved originals NEVER wiped
	RAID_BREACH_BASE_SECONDS = 2.5,
	RAID_INTERCEPT_RADIUS = 11,
	RAID_DEFENDER_BOUNTY_MULT = 0.5,
	RAID_CARRY_TIMEOUT_SECONDS = 38,

	-- Progression, Fusion & Social (100% free)
	FUSION_REQUIRED_COUNT = 3, -- 3 identical species & tier -> 1 evolved creature (deterministic, NO RNG!)
	MAX_EVOLUTION_STAGE = 3, -- Mk.I -> Mk.II -> Mk.III
	OFFLINE_EARNINGS_MAX_SECONDS = 7200, -- 2 hours fair cap
	OFFLINE_EARNINGS_RATE = 0.25, -- 25% of online rate
	MAX_INVENTORY_CREATURES = 80,
	MAX_PROCESSED_RECEIPTS = 200,
	PRESTIGE_REQUIRED_ENERGY = 25000,
	PRESTIGE_COST_GROWTH = 3.2,
	PRESTIGE_INCOME_BONUS = 0.5, -- +50% permanent income per prestige level
	PRESTIGE_BASE_SHARD_REWARD = 40,
	PRESTIGE_EXTRA_SHARDS_PER_LEVEL = 15,

	-- Free Friend Bonus (NO purchase required!)
	FRIEND_INCOME_BONUS_PER_FRIEND = 0.10, -- +10% energy income per Roblox friend on server
	FRIEND_MAX_COUNTED = 4, -- Up to +40% free friend income bonus
	FRIEND_BOSS_DMG_PER_FRIEND = 0.05, -- +5% Co-op Boss damage per friend (max +20%)

	-- Shared Server Mission Hype Surge
	SERVER_HYPE_DURATION_SECONDS = 30,
	SERVER_HYPE_INCOME_MULT = 2.0,
	DAILY_QUEST_COUNT = 3,

	-- Pity system (100% free gameplay fairness, NOT tied to paid items)
	PITY_RARE_THRESHOLD = 12,
	PITY_EPIC_THRESHOLD = 30,

	-- Server Events
	EVENT_INTERVAL_MIN = 150,
	EVENT_INTERVAL_MAX = 220,

	-- Security & Anti-Cheat
	MAX_INTERACT_DISTANCE = 18,
	INTERACT_TOLERANCE = 6,
	MAX_ALLOWED_SPEED_FACTOR = 1.65,
	TELEPORT_GRACE_SECONDS = 2.0,
	MAX_EXPLOIT_STRIKES_BEFORE_KICK = 12,
	FEEDBACK_COOLDOWN_SECONDS = 60,
	MAX_FEEDBACK_LENGTH = 200,

	-- Variant / Mutation chances (100% free world spawns only — ZERO paid luck!)
	VARIANT_CHANCE_GOLDEN = 0.06,
	VARIANT_CHANCE_GIANT = 0.05,
	VARIANT_CHANCE_RADIANT = 0.015,
	VARIANT_CHANCE_PRISMATIC = 0.008,
	VARIANT_CHANCE_VOIDTOUCHED = 0.004,
	GOLDEN_SURGE_MULTIPLIER = 4.0,

	-- Tag names for CollectionService
	TAG_WILD_CREATURE = "SS27_WildCreature",
	TAG_BASE_CREATURE = "SS27_BaseCreature",
	TAG_FLOATING_CRYSTAL = "SS27_FloatingCrystal",
	TAG_SECRET_PORTAL = "SS27_SecretPortal",
	TAG_SPIN_RING = "SS27_SpinRing",
	TAG_PRISMATIC_PART = "SS27_PrismaticPart",
	TAG_BASE_SHIELD = "SS27_BaseShield",
	TAG_SHARD_PICKUP = "SS27_ShardPickup",
	TAG_BOSS_ENTITY = "SS27_BossEntity",
	TAG_TITAN_CREATURE = "SS27_TitanCreature",
	TAG_EASTER_EGG = "SS27_EasterEgg",
}

return table.freeze(Constants)
