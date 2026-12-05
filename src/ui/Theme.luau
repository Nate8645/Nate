--!strict
--[[
	Theme.luau
	STEAL & SURVIVE 2027 (v3.0.0-rc3) — Cohesive "Sunlit Rift-Fantasy 2027" UI Design System.
	Warm high-contrast sapphire-glass panels that pop cleanly over sunlit meadows, ivory marble,
	golden dunes & snowy glaciers on phones, tablets, desktops & consoles.
]]

local Theme = {
	Colors = {
		PanelBg = Color3.fromRGB(22, 34, 58),
		PanelSurface = Color3.fromRGB(30, 46, 76),
		PanelCard = Color3.fromRGB(38, 58, 94),
		StrokeSoft = Color3.fromRGB(108, 152, 214),
		StrokeCyan = Color3.fromRGB(68, 224, 250),
		StrokeGold = Color3.fromRGB(255, 210, 74),
		StrokeMagenta = Color3.fromRGB(224, 114, 255),
		StrokeDanger = Color3.fromRGB(255, 92, 116),
		StrokeSuccess = Color3.fromRGB(74, 236, 154),

		AccentCyan = Color3.fromRGB(52, 214, 246),
		AccentGold = Color3.fromRGB(252, 202, 62),
		AccentMagenta = Color3.fromRGB(202, 102, 248),
		AccentEmerald = Color3.fromRGB(62, 226, 144),
		AccentDanger = Color3.fromRGB(248, 82, 106),
		AccentMuted = Color3.fromRGB(82, 102, 140),

		TextPrimary = Color3.fromRGB(252, 252, 248),
		TextSecondary = Color3.fromRGB(194, 214, 242),
		TextDark = Color3.fromRGB(18, 26, 46),
	},

	Fonts = {
		Display = Enum.Font.FredokaOne,
		Heading = Enum.Font.GothamBlack,
		Body = Enum.Font.GothamBold,
		Regular = Enum.Font.GothamMedium,
	},

	Radii = {
		Small = UDim.new(0, 10),
		Medium = UDim.new(0, 16),
		Large = UDim.new(0, 22),
		Pill = UDim.new(1, 0),
	},

	-- v2.3.0-rc1: Cohesive spacing, typography & biome tokens (Luminous Rift-Futurism 2027)
	Spacing = {
		XS = 4,
		SM = 8,
		MD = 12,
		LG = 18,
		XL = 24,
	},

	TextSizes = {
		Caption = 12,
		Body = 14,
		Subtitle = 16,
		Title = 22,
		Hero = 30,
	},

	BiomeColors = {
		Nexus = Color3.fromRGB(54, 188, 224),
		SolarSpire = Color3.fromRGB(248, 196, 56),
		CryoVault = Color3.fromRGB(104, 212, 244),
		VerdantDome = Color3.fromRGB(76, 216, 138),
		VoidCaldera = Color3.fromRGB(184, 92, 236),
		PvpArena = Color3.fromRGB(238, 92, 122),
	},

	MaxModalCoverage = 0.84, -- Prevents claustrophobic full-screen blocking on small displays
	MinTouchSize = 48,
}

function Theme.FromRGBArray(rgb: { number }?): Color3
	if type(rgb) ~= "table" then
		return Color3.fromRGB(255, 255, 255)
	end
	return Color3.fromRGB(rgb[1] or 255, rgb[2] or 255, rgb[3] or 255)
end

return table.freeze(Theme)
