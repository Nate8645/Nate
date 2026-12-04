--!strict
--[[
	Events.luau
	STEAL & SURVIVE 2027 — Viral Server Events, Survival Disasters & Easter Eggs.
	Engineered for unscripted, exciting, short-form shareable multiplayer moments.
]]

export type EventDefinition = {
	Id: string,
	Name: string,
	Subtitle: string,
	DurationSeconds: number,
	Weight: number,
	Color: { number },
	Category: "Disaster" | "Bonus" | "CoopBoss" | "Secret",
	ShardRewardOnSurvive: number,
	EnergyRewardBase: number,
}

local EVENTS: { [string]: EventDefinition } = {
	MeteorShower = {
		Id = "MeteorShower",
		Name = "METEOR SHOWER",
		Subtitle = "Dodge impact rings & collect fallen Starlight Shards!",
		DurationSeconds = 42,
		Weight = 22,
		Color = { 255, 118, 52 },
		Category = "Disaster",
		ShardRewardOnSurvive = 12,
		EnergyRewardBase = 280,
	},
	IonStorm = {
		Id = "IonStorm",
		Name = "ION OVERCHARGE STORM",
		Subtitle = "Take cover inside base shields — 2X vault generation active!",
		DurationSeconds = 38,
		Weight = 18,
		Color = { 76, 212, 255 },
		Category = "Disaster",
		ShardRewardOnSurvive = 10,
		EnergyRewardBase = 240,
	},
	GoldenSurge = {
		Id = "GoldenSurge",
		Name = "GOLDEN RIFT SURGE",
		Subtitle = "4X Golden creature spawn chance in the Central Nexus!",
		DurationSeconds = 50,
		Weight = 20,
		Color = { 255, 214, 58 },
		Category = "Bonus",
		ShardRewardOnSurvive = 8,
		EnergyRewardBase = 200,
	},
	GiantTitanWalk = {
		Id = "GiantTitanWalk",
		Name = "GIANT TITAN PARADE",
		Subtitle = "A colossal 4X creature is marching the Nexus — scoop its shard trail!",
		DurationSeconds = 45,
		Weight = 16,
		Color = { 62, 245, 168 },
		Category = "Bonus",
		ShardRewardOnSurvive = 10,
		EnergyRewardBase = 320,
	},
	SecretPortal = {
		Id = "SecretPortal",
		Name = "ASTRAL PORTAL OPENED",
		Subtitle = "Leap into the glowing vortex to explore the Secret Sky Island!",
		DurationSeconds = 55,
		Weight = 12,
		Color = { 120, 255, 248 },
		Category = "Secret",
		ShardRewardOnSurvive = 15,
		EnergyRewardBase = 350,
	},
	VoidBossRaid = {
		Id = "VoidBossRaid",
		Name = "CO-OP VOID TITAN",
		Subtitle = "Team up! Charge the Nexus prisms together to shatter the Boss!",
		DurationSeconds = 75,
		Weight = 12,
		Color = { 255, 68, 162 },
		Category = "CoopBoss",
		ShardRewardOnSurvive = 30,
		EnergyRewardBase = 800,
	},
}

local ORDER: { string } = {
	"MeteorShower",
	"IonStorm",
	"GoldenSurge",
	"GiantTitanWalk",
	"SecretPortal",
	"VoidBossRaid",
}

local EASTER_EGGS = {
	{
		Id = "egg_solar_prism",
		Name = "Sun-Forged Relic",
		Biome = "SolarSpire",
		Position = { 96, 12, -96 },
		ShardReward = 20,
		Hint = "Hidden behind the tallest golden pillar in Solar Spire.",
	},
	{
		Id = "egg_cryo_heart",
		Name = "Frozen Echo",
		Biome = "CryoVault",
		Position = { -98, 10, -92 },
		ShardReward = 20,
		Hint = "Tucked beneath the frosted crystal arch of Cryo Vault.",
	},
	{
		Id = "egg_void_cube",
		Name = "Glitch Monolith",
		Biome = "VoidCaldera",
		Position = { -94, 14, 96 },
		ShardReward = 25,
		Hint = "Humming quietly near the magenta fissures of Void Caldera.",
	},
}

return table.freeze({
	ById = EVENTS,
	Order = ORDER,
	EasterEggs = EASTER_EGGS,
})
