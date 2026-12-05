--!strict
--[[
	GrowthExperiments.luau
	STEAL & SURVIVE 2027 (v2.5.0-rc1 — GLOBAL GROWTH EDITION)
	Controlled, ethical, non-manipulative A/B experimentation framework (--!strict standalone).

	SAFETY & ETHICS GUARANTEES:
	  • ALL experiments start with `EnabledInProduction = false` (require explicit creator approval!).
	  • ZERO monetization-manipulation, spending-pressure, or dark-pattern experiments.
	  • Stable deterministic variant assignment via pure-Luau FNV-1a integer hash
	    (`bit32.bxor` + prime mix) so a given player always receives the same variant across servers!
]]

export type ExperimentArea =
	"Tutorial"
	| "Spawn"
	| "Objective"
	| "RewardFeedback"
	| "Navigation"
	| "Events"
	| "Discovery"

export type ExperimentDef = {
	Id: string,
	Name: string,
	Area: ExperimentArea,
	Hypothesis: string,
	Variants: { string }, -- First entry is always "control"
	PrimaryMetric: string,
	GuardrailMetric: string,
	MinimumSamplePerVariant: number,
	EnabledInProduction: boolean, -- MUST remain false until authorized!
	ManipulatesSpending: boolean, -- MUST always be false!
}

local EXPERIMENTS: { ExperimentDef } = {
	{
		Id = "exp_tutorial_presentation_v1",
		Name = "Tutorial Step Card Compactness",
		Area = "Tutorial",
		Hypothesis = "Showing a 1-line visual icon hint beside the golden starter creature raises tutorial completion without crowding mobile screens.",
		Variants = { "control", "compact_icon_hint" },
		PrimaryMetric = "tutorial_completion_rate",
		GuardrailMetric = "bounce_rate_under_60s",
		MinimumSamplePerVariant = 500,
		EnabledInProduction = false,
		ManipulatesSpending = false,
	},
	{
		Id = "exp_spawn_layout_v1",
		Name = "First-10-Second Spawn Facing & Guide Beam",
		Area = "Spawn",
		Hypothesis = "Orienting newcomer camera sightline directly toward the golden Glowfin and base gate lowers <60s first-play bounce rate.",
		Variants = { "control", "direct_sightline_guide" },
		PrimaryMetric = "bounce_rate_under_60s",
		GuardrailMetric = "first_creature_time_sec",
		MinimumSamplePerVariant = 500,
		EnabledInProduction = false,
		ManipulatesSpending = false,
	},
	{
		Id = "exp_objective_clarity_v1",
		Name = "Next-Goal Tracker Wording",
		Area = "Objective",
		Hypothesis = "Action-verb labels ('Grab Creature -> Bring Home') outperform abstract labels in first 5 minutes.",
		Variants = { "control", "action_verb_labels", "numbered_checklist" },
		PrimaryMetric = "first_upgrade_within_5m_rate",
		GuardrailMetric = "avg_session_duration_sec",
		MinimumSamplePerVariant = 600,
		EnabledInProduction = false,
		ManipulatesSpending = false,
	},
	{
		Id = "exp_reward_feedback_v1",
		Name = "Milestone Celebration Timing",
		Area = "RewardFeedback",
		Hypothesis = "Crisp 0.8s burst + gentle chime on first discovery increases Day-1 return intention without motion discomfort.",
		Variants = { "control", "crisp_fanfare_banner" },
		PrimaryMetric = "first_session_duration_sec",
		GuardrailMetric = "reduced_motion_toggle_rate",
		MinimumSamplePerVariant = 500,
		EnabledInProduction = false,
		ManipulatesSpending = false,
	},
	{
		Id = "exp_navigation_guidance_v1",
		Name = "Biome Waypoint Distance Labels",
		Area = "Navigation",
		Hypothesis = "Showing compact stud distance badges toward nearby biomes increases exploration of 2+ biomes in first 15 min.",
		Variants = { "control", "stud_distance_pills" },
		PrimaryMetric = "biomes_visited_first_15m",
		GuardrailMetric = "client_fps_p10",
		MinimumSamplePerVariant = 500,
		EnabledInProduction = false,
		ManipulatesSpending = false,
	},
	{
		Id = "exp_event_presentation_v1",
		Name = "Live Event Pre-Warning Lead Time",
		Area = "Events",
		Hypothesis = "A calm 20-second neutral heads-up banner yields higher cooperative boss participation than a 10-second start notice.",
		Variants = { "control", "calm_20s_notice" },
		PrimaryMetric = "event_participation_rate",
		GuardrailMetric = "avg_session_duration_sec",
		MinimumSamplePerVariant = 500,
		EnabledInProduction = false,
		ManipulatesSpending = false,
	},
	{
		Id = "exp_creature_discovery_fx_v1",
		Name = "Codex Discovery Preview Badge",
		Area = "Discovery",
		Hypothesis = "Displaying a clean 'NEW SPECIES #X/100' badge on catch encourages longer codex collection runs.",
		Variants = { "control", "codex_counter_badge" },
		PrimaryMetric = "d1_retention_rate",
		GuardrailMetric = "client_fps_p10",
		MinimumSamplePerVariant = 800,
		EnabledInProduction = false,
		ManipulatesSpending = false,
	},
}

local BY_ID: { [string]: ExperimentDef } = {}
for _, exp in ipairs(EXPERIMENTS) do
	BY_ID[exp.Id] = exp
end

--- Deterministic 32-bit FNV-1a hash (pure integer math, identical across servers & runs).
local function fnv1a32(input: string): number
	local hash = 2166136261
	for i = 1, #input do
		hash = bit32.bxor(hash, string.byte(input, i))
		-- Multiply by FNV prime 16777619 mod 2^32 safely without float precision loss
		local lo = bit32.band(hash, 0xFFFF) * 16777619
		local hi = bit32.band(bit32.rshift(hash, 16) * 16777619, 0xFFFF) * 65536
		hash = bit32.band(lo + hi, 0xFFFFFFFF)
	end
	return hash
end

local GrowthExperiments = {
	All = EXPERIMENTS,
}

function GrowthExperiments.Get(experimentId: string): ExperimentDef?
	return BY_ID[experimentId]
end

function GrowthExperiments.GetActiveCount(): number
	local n = 0
	for _, exp in ipairs(EXPERIMENTS) do
		if exp.EnabledInProduction then
			n += 1
		end
	end
	return n
end

--- Returns the deterministic variant for `(userId, experimentId)`.
--- When `allowInactiveForTesting` is false/omitted and `EnabledInProduction == false`,
--- ALWAYS returns `"control"` so unauthorized experiments never affect live players!
function GrowthExperiments.AssignVariant(
	userId: number,
	experimentId: string,
	allowInactiveForTesting: boolean?
): string
	local exp = BY_ID[experimentId]
	if not exp or #exp.Variants == 0 then
		return "control"
	end
	if not exp.EnabledInProduction and allowInactiveForTesting ~= true then
		return exp.Variants[1] -- Always safe "control"
	end
	if type(userId) ~= "number" or userId ~= userId then
		return exp.Variants[1]
	end
	local bucket = fnv1a32(`{experimentId}:{math.floor(userId)}`)
	local idx = (bucket % #exp.Variants) + 1
	return exp.Variants[idx]
end

function GrowthExperiments.ValidateEthicalRules(): (boolean, string?)
	for _, exp in ipairs(EXPERIMENTS) do
		if exp.ManipulatesSpending then
			return false, `Experiment {exp.Id} violates non-manipulation rule`
		end
		if exp.Variants[1] ~= "control" then
			return false, `Experiment {exp.Id} must have 'control' as first variant`
		end
		if #exp.Variants < 2 then
			return false, `Experiment {exp.Id} requires at least 2 variants`
		end
		if exp.MinimumSamplePerVariant < 100 then
			return false, `Experiment {exp.Id} sample size too low for valid inference`
		end
	end
	return true, nil
end

return table.freeze(GrowthExperiments)
