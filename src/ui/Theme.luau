--!strict
--[[
	Theme.luau
	STEAL & SURVIVE 2027 — Cohesive 2027 Neon-Cyber UI Design System.
	Optimized for crisp legibility on phones, tablets, desktops & consoles.
]]

local Theme = {
	Colors = {
		PanelBg = Color3.fromRGB(14, 19, 36),
		PanelSurface = Color3.fromRGB(22, 30, 56),
		PanelCard = Color3.fromRGB(28, 39, 72),
		StrokeSoft = Color3.fromRGB(64, 96, 158),
		StrokeCyan = Color3.fromRGB(48, 226, 255),
		StrokeGold = Color3.fromRGB(255, 206, 58),
		StrokeMagenta = Color3.fromRGB(232, 76, 255),
		StrokeDanger = Color3.fromRGB(255, 76, 102),
		StrokeSuccess = Color3.fromRGB(62, 238, 148),

		AccentCyan = Color3.fromRGB(38, 218, 255),
		AccentGold = Color3.fromRGB(255, 202, 48),
		AccentMagenta = Color3.fromRGB(204, 78, 255),
		AccentEmerald = Color3.fromRGB(52, 230, 142),
		AccentDanger = Color3.fromRGB(255, 68, 96),
		AccentMuted = Color3.fromRGB(68, 82, 118),

		TextPrimary = Color3.fromRGB(246, 250, 255),
		TextSecondary = Color3.fromRGB(168, 190, 224),
		TextDark = Color3.fromRGB(12, 18, 34),
	},

	Fonts = {
		Display = Enum.Font.FredokaOne,
		Heading = Enum.Font.GothamBlack,
		Body = Enum.Font.GothamBold,
		Regular = Enum.Font.GothamMedium,
	},

	Radii = {
		Small = UDim.new(0, 8),
		Medium = UDim.new(0, 14),
		Large = UDim.new(0, 20),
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
