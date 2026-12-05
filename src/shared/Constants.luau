--!strict
--[[
	Constants.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1 — MILLION PLAYER EDITION)
	Global game constants & immutable balance guardrails.
	All values are shared for read-only UI previews; server always computes authority.
]]

local Constants = {
	GAME_NAME = "STEAL & SURVIVE 2027",
	GAME_VERSION = "3.0.0-rc3.1",
	RELEASE_CODENAME = "GLOBAL LAUNCH 2027",
	RELEASE_CHANNEL = "RC2_HOTFIX",
	DATA_SCHEMA_VERSION = 4,

	-- Phase 9 (v2.5.0-rc1): Safe, abuse-resistant friend invite & capture limits
	INVITE_MAX_DAILY_REWARDS = 3, -- Anti-abuse cap: max 3 rewarded invite joins per day
	INVITE_MIN_PLAYTIME_SECONDS = 300, -- Invited friend must genuinely play >= 5 min
	INVITE_ACCOUNT_MIN_AGE_DAYS = 7, -- Discourages throwaway alt accounts
	INVITE_PROMPT_COOLDOWN_SECONDS = 30, -- Prevents accidental invite spam
	INVITE_LAUNCH_DATA_MAX_CHARS = 200, -- Official Roblox ExperienceInviteOptions limit
	CAPTURE_COOLDOWN_SECONDS = 15, -- Optional player-initiated CaptureService throttle
	HIGHLIGHT_COOLDOWN_SECONDS = 8, -- Server highlight broadcast throttle (zero spam)
	MAX_ACTIVE_LIVE_CAMPAIGNS = 3, -- Performance guardrail for concurrent global events

	-- Official 2026 Roblox monetization reference constants (verified 2026-12-04; non-guaranteed rates!)
	ROBLOX_MARKETPLACE_FEE_RATE = 0.30, -- 30% flat fee -> creator nets 70%
	ROBLOX_CREATOR_NET_SHARE = 0.70,
	DEVEX_MIN_EARNED_ROBUX = 30_000,
	DEVEX_RATE_STANDARD_USD = 0.0038, -- Effective Sept 5, 2025 ($114 USD per 30k R$)
	DEVEX_RATE_US18_USD = 0.0054, -- Effective June 8, 2026 (R15 required, age-checked 18+ US spend)
	CREATOR_REWARDS_DAILY_ROBUX = 5, -- Active Spender 10+ min in top-3 daily experiences (60-day hold)
	USD_TO_CHF_REF = 0.8533, -- Reference spot rate Dec 4, 2026 (Macrotrends)
	RETENTION_SESSION_GOAL_SECONDS = 600, -- 10-minute natural discovery milestone
	RETENTION_GRACE_PERIOD_SECONDS = 172_800, -- 48h window = 24h day + full 1-day ethical grace period!

	-- RC4+ Visual Stability Defaults: clean, flicker-free baseline for Studio QA (re-enable individually later)
	VISUAL_STABILITY_MODE = true,
	DEFAULT_BLOOM_ENABLED = false,
	DEFAULT_DYNAMIC_WEATHER_ENABLED = false,
	DEFAULT_CAMERA_SHAKE_ENABLED = false,
	DEFAULT_PULSING_NEON_ENABLED = false,
	DEFAULT_LIGHTING_ANIMATIONS_ENABLED = false,
	DEFAULT_GRAPHICS_PROFILE = "MEDIUM", -- "LOW" | "MEDIUM" | "HIGH" (adaptive auto-tuning + manual override)
	PARTICLE_BUDGET_LOW = 12,
	PARTICLE_BUDGET_MEDIUM = 28,
	PARTICLE_BUDGET_HIGH = 48,
	DEFAULT_TUTORIAL_ARROW_ENABLED = true,
	TUTORIAL_GRADUATE_NAMETAG = "rift_graduate",
	DATASTORE_NAME = "StealAndSurvive2027_PlayerData_v1", -- preserved key prefix for seamless v1->v2->v3->v4 migration!
	DATASTORE_STUDIO_NAME = "StealAndSurvive2027_StudioDev_v1", -- isolated Studio QA namespace (never pollutes live prod!)
	MAX_CURRENCY_BALANCE = 1_000_000_000_000, -- 1T anti-overflow ceiling
	MAX_PARTY_SIZE = 4,
	FRIEND_BONUS_REJOIN_COOLDOWN_SECONDS = 30,
	SERVER_HEARTBEAT_TTL_SECONDS = 65,
	SERVER_HEARTBEAT_INTERVAL_SECONDS = 25,
	RAID_MAX_CONCURRENT_PER_VICTIM = 1,
	LEADERBOARD_STORE_ENERGY = "StealAndSurvive2027_LB_Energy_v1",
	LEADERBOARD_STORE_PRESTIGE = "StealAndSurvive2027_LB_Prestige_v1",
	LEADERBOARD_STORE_SEASON = "StealAndSurvive2027_LB_Season_v2",
	CLAN_STORE_NAME = "StealAndSurvive2027_Clans_v2",
	FEEDBACK_STORE_NAME = "StealAndSurvive2027_Feedback_v1",

	-- World layout (kept at 8 safe bases in Start Place until multi-plot expansion is Studio-verified!)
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
	VOID_RESCUE_Y = -20, -- Rescue characters long before FallenPartsDestroyHeight (-250)
	VOID_MAX_RADIAL_DISTANCE = 250, -- Rescue characters pushed outside the outer island edge
	SAFE_SPAWN_Y_OFFSET = 5.5, -- Safe clearance above FloorSlab_1 top (Y=1.25) for tall R15 avatars
	SAFE_LOBBY_SPAWN_Y = 6.0,
	SAFE_LOBBY_SPAWN_Z = 34,
	TOTAL_WORLDS = 12,
	ACTIVE_FLAGSHIP_WORLDS = 3,

	-- Simulation ticks (seconds)
	INCOME_TICK_INTERVAL = 1.0,
	CREATURE_SPAWN_INTERVAL = 4.2,
	MAX_WILD_CREATURES = 24,
	WILD_CREATURE_LIFETIME = 95,
	AUTOSAVE_INTERVAL = 180,
	AUTOSAVE_JITTER_MAX = 45, -- prevents synchronized fleet-wide save spikes at 1M CCU!
	LEADERBOARD_SYNC_INTERVAL = 60,
	LEADERBOARD_SYNC_JITTER_MAX = 15,
	CROSS_SERVER_FLUSH_INTERVAL = 25,
	STATE_SYNC_MIN_INTERVAL = 0.25,

	-- First-10-seconds friendly defaults
	STARTING_ENERGY = 120,
	STARTING_SHARDS = 12,
	STARTING_COSMETIC_PRISMS = 0,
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

	-- Fair Shared Paid Event Cooldowns (Phase 3 Audit Fix — prevents VIP server spam!)
	PAID_EVENT_SERVER_COOLDOWN_SECONDS = 600, -- 10 minutes between paid shared server events
	PAID_EVENT_MAX_PER_PLAYER_PER_HOUR = 2, -- max 2 paid shared triggers per player/hour

	-- Progression, Fusion, Crafting & Social (100% free)
	FUSION_REQUIRED_COUNT = 3, -- 3 identical species & tier -> 1 evolved creature (deterministic, NO RNG!)
	MAX_EVOLUTION_STAGE = 3, -- Mk.I -> Mk.II -> Mk.III
	OFFLINE_EARNINGS_MAX_SECONDS = 7200, -- 2 hours fair cap
	OFFLINE_EARNINGS_RATE = 0.25, -- 25% of online rate
	MAX_INVENTORY_CREATURES = 200, -- expanded for 100 unique species + 12 mutations!
	MAX_PROCESSED_RECEIPTS = 250,
	MAX_PURCHASE_HISTORY = 100,
	PRESTIGE_REQUIRED_ENERGY = 25000,
	PRESTIGE_COST_GROWTH = 3.2,
	PRESTIGE_INCOME_BONUS = 0.5, -- +50% permanent income per prestige level
	PRESTIGE_BASE_SHARD_REWARD = 40,
	PRESTIGE_EXTRA_SHARDS_PER_LEVEL = 15,

	-- Clans & Social (100% free)
	CLAN_MAX_MEMBERS = 25,
	CLAN_NAME_MIN_LEN = 3,
	CLAN_NAME_MAX_LEN = 20,
	CLAN_TAG_MIN_LEN = 2,
	CLAN_TAG_MAX_LEN = 5,
	CLAN_CREATE_ENERGY_COST = 500,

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

	-- Security & Anti-Cheat (soft-throttle anomaly detection — NEVER auto-permaban!)
	MAX_INTERACT_DISTANCE = 18,
	INTERACT_TOLERANCE = 6,
	MAX_ALLOWED_SPEED_FACTOR = 1.65,
	TELEPORT_GRACE_SECONDS = 2.0,
	MAX_EXPLOIT_STRIKES_BEFORE_KICK = 12,
	ANOMALY_WINDOW_SIZE = 12,
	ANOMALY_SOFT_THROTTLE_SCORE = 6,
	FEEDBACK_COOLDOWN_SECONDS = 60,
	MAX_FEEDBACK_LENGTH = 200,

	-- 12-Mutation world spawn chances (100% free gameplay spawns — ZERO paid luck!)
	VARIANT_CHANCE_GIANT = 0.05,
	VARIANT_CHANCE_GOLDEN = 0.055,
	VARIANT_CHANCE_FROZEN = 0.032,
	VARIANT_CHANCE_SHADOW = 0.025,
	VARIANT_CHANCE_RADIANT = 0.016,
	VARIANT_CHANCE_INFERNAL = 0.012,
	VARIANT_CHANCE_PRISMATIC = 0.008,
	VARIANT_CHANCE_DIAMOND = 0.005,
	VARIANT_CHANCE_VOIDTOUCHED = 0.0035,
	VARIANT_CHANCE_COSMIC = 0.002,
	VARIANT_CHANCE_CELESTIAL = 0.001,
	GOLDEN_SURGE_MULTIPLIER = 4.0,

	-- Device Adaptive Performance Budgets (Client GFX tiers)
	PERF_LOW_FPS_THRESHOLD = 32,
	PERF_HIGH_FPS_THRESHOLD = 54,
	PERF_MAX_POOL_VFX = 64,

	-- v3.0.0-rc2: Creature Smooth Movement, Client Interpolation & Low-End GPU Budgets
	-- Wander radii stay strictly inside (server pickup radius 16 - prompt distance 12/14)!
	CREATURE_WANDER_RADIUS_DEFAULT = 2.6,
	CREATURE_WANDER_RADIUS_WELCOME = 1.5,
	CREATURE_INTERP_POS_SPEED = 11.0, -- frame-rate-independent exponential smoothing rate
	CREATURE_INTERP_ROT_SPEED = 9.0,
	CREATURE_STATE_BLEND_SECONDS = 0.28,
	CREATURE_MAX_EXTRAPOLATION_SECONDS = 0.35, -- clamps dead-reckoning during delayed net packets
	CREATURE_SNAP_TELEPORT_DISTANCE = 48.0, -- only snap on true map teleports (e.g. Home TP)
	CREATURE_FRUSTUM_ALWAYS_VISIBLE_RADIUS = 18.0,
	CREATURE_POINTLIGHT_BUDGET_LOW = 4,
	CREATURE_POINTLIGHT_BUDGET_MEDIUM = 10,
	CREATURE_POINTLIGHT_BUDGET_HIGH = 20,

	-- Tag names for CollectionService
	TAG_WILD_CREATURE = "SS27_WildCreature",
	TAG_BASE_CREATURE = "SS27_BaseCreature",
	TAG_CARRIED_CREATURE = "SS27_CarriedCreature",
	TAG_FLOATING_CRYSTAL = "SS27_FloatingCrystal",
	TAG_SECRET_PORTAL = "SS27_SecretPortal",
	TAG_SPIN_RING = "SS27_SpinRing",
	TAG_PRISMATIC_PART = "SS27_PrismaticPart",
	TAG_BASE_SHIELD = "SS27_BaseShield",
	TAG_SHARD_PICKUP = "SS27_ShardPickup",
	TAG_BOSS_ENTITY = "SS27_BossEntity",
	TAG_TITAN_CREATURE = "SS27_TitanCreature",
	TAG_EASTER_EGG = "SS27_EasterEgg",
	TAG_WORLD_PORTAL = "SS27_WorldPortal",
	TAG_CELESTIAL_RING = "SS27_CelestialRing",
	TAG_AMBIENT_PROP = "SS27_AmbientProp",
}

return table.freeze(Constants)
