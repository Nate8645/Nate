--!strict
--[[
	TutorialData.luau
	STEAL & SURVIVE 2027 (v2.1.0-rc1 — PREMIUM GAME DESIGN EDITION)
	Rich bilingual (DE / EN) interactive tutorial catalog:
	  • 6 guided interactive chapters (covering Base Claim, Catch, Deposit, Vault Income,
	    First Upgrade, and Fair-Play Steal & Defense!)
	  • Complete control mappings for PC, Smartphone, Tablet & Gamepad Controller
	  • Full systems encyclopedia (every key, button, panel & mechanic explained clearly)
	  • 3D Waypoint target metadata for TutorialController's animated direction arrow
]]

export type LocalizedText = {
	de: string,
	en: string,
}

export type TutorialChapter = {
	Id: string,
	Index: number,
	Icon: string,
	ServerStep: number, -- 0 = auto-claimed base intro; 1..5 = server-rewarded TutorialStep
	Title: LocalizedText,
	ShortGoal: LocalizedText,
	Description: LocalizedText,
	TipPC: LocalizedText,
	TipTouch: LocalizedText,
	TipGamepad: LocalizedText,
	TargetKind: "OwnBase" | "WildCreature" | "DepositPad" | "Vault" | "BasePanel" | "ShieldOrRaid",
	ActionId: string?, -- optional 1-click button inside the tutorial card
	ActionLabel: LocalizedText?,
	RewardEnergy: number,
	RewardShards: number,
	ColorRgb: { number },
}

export type ControlBindingEntry = {
	Icon: string,
	Action: LocalizedText,
	PC: string,
	Phone: string,
	Tablet: string,
	Gamepad: string,
	Category: "Movement" | "Actions" | "Panels",
}

export type SystemGuideEntry = {
	Id: string,
	Icon: string,
	Title: LocalizedText,
	Summary: LocalizedText,
	Bullets: { LocalizedText },
	ColorRgb: { number },
}

local CHAPTERS: { TutorialChapter } = {
	{
		Id = "claim_base",
		Index = 1,
		Icon = "🏠",
		ServerStep = 0,
		Title = {
			de = "1. Erste Basis beanspruchen",
			en = "1. Claim Your First Base",
		},
		ShortGoal = {
			de = "Lerne deine Basis kennen & teleportiere dich jederzeit heim",
			en = "Visit your claimed base plot & use quick teleport",
		},
		Description = {
			de = "Beim Betreten wird dir sofort ein eigener Plot mit 120s Neulings-Schild, Laser-Tor, Energie-Vault, Drop-Pad und deinem ersten Starter-Volt-Pup zugewiesen. Du kannst deine Basis auf bis zu 3 Etagen ausbauen!",
			en = "When you join, an 8-plot personal base is automatically claimed for you with a 120s newcomer shield, laser gate, energy vault, drop-pad, and a starter Volt Pup. Expand up to 3 floors!",
		},
		TipPC = {
			de = "Drücke [B] für den sofortigen Heim-Teleport.",
			en = "Press [B] anytime to teleport straight home.",
		},
		TipTouch = {
			de = "Tippe rechts auf [🏠 HOME], um heimzukehren.",
			en = "Tap [🏠 HOME] on the right side to return home.",
		},
		TipGamepad = {
			de = "Drücke [Steuerkreuz ▼] für den Heim-Teleport.",
			en = "Press [D-Pad Down] to teleport home.",
		},
		TargetKind = "OwnBase",
		ActionId = "TeleportHome",
		ActionLabel = {
			de = "🏠 ZUR BASIS",
			en = "🏠 GO TO BASE",
		},
		RewardEnergy = 0,
		RewardShards = 0,
		ColorRgb = { 56, 224, 255 },
	},
	{
		Id = "catch_creature",
		Index = 2,
		Icon = "🐾",
		ServerStep = 1,
		Title = {
			de = "2. Erste Kreatur sammeln",
			en = "2. Catch Your First Creature",
		},
		ShortGoal = {
			de = "Folge dem Pfeil zur wilden Kreatur & hebe sie auf",
			en = "Follow the arrow to a wild creature & pick it up",
		},
		Description = {
			de = "Im zentralen Nexus und entlang der 8 Straßen spawnen 100 einzigartige Kreaturen mit 12 seltenen Mutationen (Golden, Frozen, Prismatic, Cosmic …). Folge dem grünen Richtungspfeil und schnapp dir deine erste Kreatur!",
			en = "100 unique creatures with 12 rare mutations (Golden, Frozen, Prismatic, Cosmic…) spawn across the Central Nexus and 4 biomes. Follow the glowing arrow and grab your first wild creature!",
		},
		TipPC = {
			de = "Lauf hin ([WASD]) und halte/drücke [E] zum Aufheben. [Q] = Dash!",
			en = "Walk up ([WASD]) and press [E] to grab it. [Q] = Dash!",
		},
		TipTouch = {
			de = "Lauf zur Kreatur & tippe auf den [Aufheben]-Prompt. Rechts: [⚡ DASH].",
			en = "Walk close & tap the on-screen grab prompt. Right side: [⚡ DASH].",
		},
		TipGamepad = {
			de = "Lauf hin & drücke [X] am Prompt. [L2] = Dash!",
			en = "Walk close & press [X] at the prompt. [L2] = Dash!",
		},
		TargetKind = "WildCreature",
		ActionId = "FocusArrow",
		ActionLabel = {
			de = "🧭 PFEIL ZEIGEN",
			en = "🧭 SHOW ARROW",
		},
		RewardEnergy = 75,
		RewardShards = 3,
		ColorRgb = { 62, 238, 148 },
	},
	{
		Id = "deposit_creature",
		Index = 3,
		Icon = "📦",
		ServerStep = 2,
		Title = {
			de = "3. Kreatur heimbringen",
			en = "3. Carry Creature Home",
		},
		ShortGoal = {
			de = "Bringe deine Kreatur zum Home Drop-Pad deiner Basis",
			en = "Bring your carried creature to your base Drop-Pad",
		},
		Description = {
			de = "Während du eine Kreatur trägst, bist du etwas langsamer — nutze Dash, um sicher heimzukommen! Am grünen Drop-Pad wird sie automatisch auf einem freien Podest platziert und produziert ab sofort jede Sekunde Energie.",
			en = "Carrying a creature slightly lowers walk speed — use Dash! Deposit it on your green Home Drop-Pad to place it on a pedestal and start generating passive Energy every second.",
		},
		TipPC = {
			de = "Folge dem Leitstrahl zum Drop-Pad & drücke [E].",
			en = "Follow the guide beam onto your Drop-Pad & press [E].",
		},
		TipTouch = {
			de = "Folge dem Pfeil heim & tippe auf [Ablegen].",
			en = "Follow the arrow home & tap [Deposit].",
		},
		TipGamepad = {
			de = "Folge dem Pfeil & drücke [X] am Drop-Pad.",
			en = "Follow the arrow & press [X] on your Drop-Pad.",
		},
		TargetKind = "DepositPad",
		ActionId = "TeleportHome",
		ActionLabel = {
			de = "🏠 HEIM-WEG",
			en = "🏠 WAY HOME",
		},
		RewardEnergy = 100,
		RewardShards = 4,
		ColorRgb = { 98, 248, 214 },
	},
	{
		Id = "collect_vault",
		Index = 4,
		Icon = "⚡",
		ServerStep = 3,
		Title = {
			de = "4. Erstes Geld verdienen",
			en = "4. Earn & Bank Your First Energy",
		},
		ShortGoal = {
			de = "Leere deinen Energie-Vault, um Guthaben zu sichern",
			en = "Collect Energy from your Vault to bank it safely",
		},
		Description = {
			de = "Deine platzierten Kreaturen füllen automatisch deinen Basis-Vault mit Energie (⚡). WICHTIG: Eingezahlte Energie auf deinem Konto kann NIEMALS gestohlen werden — leere deinen Vault regelmäßig!",
			en = "Deployed creatures continuously fill your base Vault with Energy (⚡). IMPORTANT: Banked Energy on your balance can NEVER be stolen — collect your Vault often!",
		},
		TipPC = {
			de = "Drücke [C] in deiner Basis oder klicke oben auf [🏦 VAULT].",
			en = "Press [C] at your base or click [🏦 VAULT] in the top bar.",
		},
		TipTouch = {
			de = "Tippe oben in der Leiste auf den grünen [VAULT]-Button.",
			en = "Tap the green [VAULT] button in the top resource bar.",
		},
		TipGamepad = {
			de = "Drücke [X], um deinen Vault einzusammeln.",
			en = "Press [X] to collect your Vault Energy.",
		},
		TargetKind = "Vault",
		ActionId = "CollectVault",
		ActionLabel = {
			de = "⚡ VAULT LEEREN",
			en = "⚡ COLLECT VAULT",
		},
		RewardEnergy = 120,
		RewardShards = 3,
		ColorRgb = { 255, 206, 58 },
	},
	{
		Id = "buy_upgrade",
		Index = 5,
		Icon = "🏗",
		ServerStep = 4,
		Title = {
			de = "5. Erstes Upgrade kaufen",
			en = "5. Buy Your First Upgrade",
		},
		ShortGoal = {
			de = "Öffne [BASE] und verbessere deine Basis",
			en = "Open [BASE] and purchase any first upgrade",
		},
		Description = {
			de = "Investiere verdiente Energie in mehr Kreaturen-Slots, stärkeres Einkommen, größeren Vault, schnelleres Laufen, stärkere Laser-Tore oder Etage 2 & 3! Mit 3 gleichen Kreaturen kannst du außerdem in [🧬 FUSE] auf Mk.II & Mk.III entwickeln.",
			en = "Spend earned Energy on more creature slots, higher income multiplier, larger Vault capacity, faster walk speed, stronger laser gates, or Floors 2 & 3! Fuse 3 matching creatures in [🧬 FUSE] for Mk.II & Mk.III.",
		},
		TipPC = {
			de = "Drücke [1] oder klicke unten auf [🏗 BASE].",
			en = "Press [1] or click [🏗 BASE] in the bottom dock.",
		},
		TipTouch = {
			de = "Tippe unten links im Dock auf [🏗 BASE].",
			en = "Tap [🏗 BASE] in the bottom navigation dock.",
		},
		TipGamepad = {
			de = "Nutze [LB/RB] für Tabs & öffne [BASE].",
			en = "Use [LB/RB] to cycle tabs & open [BASE].",
		},
		TargetKind = "BasePanel",
		ActionId = "OpenBase",
		ActionLabel = {
			de = "🏗 BASE ÖFFNEN",
			en = "🏗 OPEN BASE",
		},
		RewardEnergy = 180,
		RewardShards = 5,
		ColorRgb = { 204, 118, 255 },
	},
	{
		Id = "heist_defense",
		Index = 6,
		Icon = "🛡",
		ServerStep = 5,
		Title = {
			de = "6. Diebstahl & Verteidigung",
			en = "6. Fair Heist & Base Defense",
		},
		ShortGoal = {
			de = "Aktiviere deinen Dome-Schild [F] oder hole eine Quest ab",
			en = "Activate your Dome Shield [F] or claim a Quest reward",
		},
		Description = {
			de = "FAIR-PLAY-SYSTEM: Räuber können maximal 22 % deiner UNGESAMMELTEN Vault-Energie stehlen und kopieren nur ein Holo-Echo deiner Kreatur — gesperrte/entwickelte Originale gehen NIE verloren! Schütze dich mit Schild [F], Creature-Lock im Inventar [2], 120s-Neulings- & 90s-Nach-Raid-Schutz. Bei Alarm: [B] drücken & Dieb abfangen!",
			en = "FAIR-PLAY SYSTEM: Raiders can steal at most 22% of UNCOLLECTED Vault energy and only copy a Holo-Echo of creatures — locked/evolved originals are NEVER deleted! Defend with Shield [F], Creature Lock in Bag [2], 120s newcomer & 90s post-raid immunity. On Raid Alert: teleport home [B] & intercept!",
		},
		TipPC = {
			de = "Drücke [F] für deinen 35s Dome-Schild (oder [8] für Quests).",
			en = "Press [F] for your 35s Dome Shield (or [8] for Quests).",
		},
		TipTouch = {
			de = "Tippe rechts auf [🛡 SHIELD] oder unten auf [🎯 QUESTS].",
			en = "Tap [🛡 SHIELD] on the right or [🎯 QUESTS] below.",
		},
		TipGamepad = {
			de = "Drücke [Y] für deinen Dome-Schild!",
			en = "Press [Y] to activate your Dome Shield!",
		},
		TargetKind = "ShieldOrRaid",
		ActionId = "ActivateShield",
		ActionLabel = {
			de = "🛡 SCHILD TESTEN",
			en = "🛡 TEST SHIELD",
		},
		RewardEnergy = 250,
		RewardShards = 8,
		ColorRgb = { 255, 112, 132 },
	},
}

local CONTROLS: { ControlBindingEntry } = {
	{
		Icon = "🚶",
		Action = { de = "Bewegen / Laufen", en = "Move / Run" },
		PC = "W A S D / Pfeile",
		Phone = "Linker Joystick",
		Tablet = "Linker Joystick",
		Gamepad = "Linker Stick",
		Category = "Movement",
	},
	{
		Icon = "⬆️",
		Action = { de = "Springen", en = "Jump" },
		PC = "Leertaste",
		Phone = "Sprung-Button",
		Tablet = "Sprung-Button",
		Gamepad = "A / ✕",
		Category = "Movement",
	},
	{
		Icon = "🎥",
		Action = { de = "Kamera drehen / Zoom", en = "Rotate Camera / Zoom" },
		PC = "Rechtsklick + Mausrad",
		Phone = "Wischen / Pinch",
		Tablet = "Wischen / Pinch",
		Gamepad = "Rechter Stick",
		Category = "Movement",
	},
	{
		Icon = "✋",
		Action = {
			de = "Interagieren (Aufheben / Ablegen / Raiden)",
			en = "Interact (Grab / Deposit / Raid)",
		},
		PC = "E (am Prompt)",
		Phone = "Prompt antippen",
		Tablet = "Prompt antippen",
		Gamepad = "X (am Prompt)",
		Category = "Actions",
	},
	{
		Icon = "📖",
		Action = { de = "Tutorial öffnen / schließen", en = "Toggle Tutorial Guide" },
		PC = "H",
		Phone = "[📖 HILFE] oben",
		Tablet = "[📖 GUIDE] oben",
		Gamepad = "View / Select",
		Category = "Actions",
	},
	{
		Icon = "⚡",
		Action = { de = "Speed-Dash (Boost)", en = "Speed Dash (Boost)" },
		PC = "Q",
		Phone = "[⚡ DASH] rechts",
		Tablet = "[⚡ DASH] rechts",
		Gamepad = "L2 / B",
		Category = "Actions",
	},
	{
		Icon = "🛡",
		Action = { de = "Dome-Schild aktivieren (35s)", en = "Activate Dome Shield (35s)" },
		PC = "F",
		Phone = "[🛡 SHIELD] rechts",
		Tablet = "[🛡 SHIELD] rechts",
		Gamepad = "Y",
		Category = "Actions",
	},
	{
		Icon = "🏠",
		Action = { de = "Zur eigenen Basis teleportieren", en = "Teleport Home to Base" },
		PC = "B",
		Phone = "[🏠 HOME] rechts",
		Tablet = "[🏠 HOME] rechts",
		Gamepad = "Steuerkreuz ▼",
		Category = "Actions",
	},
	{
		Icon = "🏦",
		Action = { de = "Vault-Energie einsammeln", en = "Collect Vault Energy" },
		PC = "C",
		Phone = "[VAULT] oben",
		Tablet = "[VAULT] oben",
		Gamepad = "X",
		Category = "Actions",
	},
	{
		Icon = "✖️",
		Action = { de = "Offenes Fenster schließen", en = "Close Active Panel / Modal" },
		PC = "Esc",
		Phone = "[✕] Button",
		Tablet = "[✕] Button",
		Gamepad = "B",
		Category = "Panels",
	},
	{
		Icon = "🏗",
		Action = { de = "Base / Upgrades / Prestige", en = "Base / Upgrades / Prestige" },
		PC = "1",
		Phone = "Dock: BASE",
		Tablet = "Dock: BASE",
		Gamepad = "LB / RB",
		Category = "Panels",
	},
	{
		Icon = "🎒",
		Action = { de = "Inventar (Lock / Favorit / Sort)", en = "Inventory (Lock / Favorite / Sort)" },
		PC = "2",
		Phone = "Dock: BAG",
		Tablet = "Dock: BAG",
		Gamepad = "Steuerkreuz ◄",
		Category = "Panels",
	},
	{
		Icon = "🐾",
		Action = { de = "Codex (100 Spezies + Mutationen)", en = "Codex (100 Species + Mutations)" },
		PC = "3",
		Phone = "Dock: CODEX",
		Tablet = "Dock: CODEX",
		Gamepad = "LB / RB",
		Category = "Panels",
	},
	{
		Icon = "🧬",
		Action = { de = "Fusion-Labor (3 → 1 Evolution)", en = "Fusion Lab (3 → 1 Evolution)" },
		PC = "4",
		Phone = "Dock: FUSE",
		Tablet = "Dock: FUSE",
		Gamepad = "LB / RB",
		Category = "Panels",
	},
	{
		Icon = "⚒",
		Action = { de = "Crafting-Schmiede (12 Rezepte)", en = "Crafting Forge (12 Recipes)" },
		PC = "5",
		Phone = "Dock: CRAFT",
		Tablet = "Dock: CRAFT",
		Gamepad = "Steuerkreuz ►",
		Category = "Panels",
	},
	{
		Icon = "🛡",
		Action = { de = "Clans & Turniere", en = "Clans & Tournaments" },
		PC = "6",
		Phone = "Dock: CLAN",
		Tablet = "Dock: CLAN",
		Gamepad = "LB / RB",
		Category = "Panels",
	},
	{
		Icon = "🌌",
		Action = { de = "Welten & Biom-Schnellreise", en = "Worlds & Biome Fast Travel" },
		PC = "7",
		Phone = "Dock: WORLDS",
		Tablet = "Dock: WORLDS",
		Gamepad = "Steuerkreuz ▲",
		Category = "Panels",
	},
	{
		Icon = "🎯",
		Action = { de = "Quests, Geschenke & Meilensteine", en = "Quests, Gifts & Milestones" },
		PC = "8",
		Phone = "Dock: QUESTS",
		Tablet = "Dock: QUESTS",
		Gamepad = "LB / RB",
		Category = "Panels",
	},
	{
		Icon = "🛍",
		Action = { de = "Shop (100% Fair, kein P2W)", en = "Shop (100% Fair, Zero P2W)" },
		PC = "9",
		Phone = "Dock: SHOP",
		Tablet = "Dock: SHOP",
		Gamepad = "LB / RB",
		Category = "Panels",
	},
	{
		Icon = "♿",
		Action = { de = "Barrierefreiheit & 12 Sprachen", en = "Accessibility & 12 Languages" },
		PC = "0",
		Phone = "Dock: A11Y",
		Tablet = "Dock: A11Y",
		Gamepad = "LB / RB",
		Category = "Panels",
	},
	{
		Icon = "⚔",
		Action = { de = "Opt-In PvP Duell-Arena", en = "Opt-In PvP Duel Arena" },
		PC = "P",
		Phone = "Dock: PVP",
		Tablet = "Dock: PVP",
		Gamepad = "LB / RB",
		Category = "Panels",
	},
}

local SYSTEMS: { SystemGuideEntry } = {
	{
		Id = "core_loop",
		Icon = "🔄",
		Title = { de = "Kern-Loop & Fortschritt", en = "Core Loop & Progression" },
		Summary = {
			de = "Sammeln → Heimbringen → Energie sichern → Upgraden → Fusionieren → Prestige!",
			en = "Catch → Bring Home → Bank Energy → Upgrade → Fuse → Prestige!",
		},
		Bullets = {
			{
				de = "• 100 Kreaturen in 6 Seltenheiten + 12 kostenlose Welt-Mutationen.",
				en = "• 100 creatures across 6 rarities + 12 free world mutations.",
			},
			{
				de = "• Pity-Schutz: Garantiert Rare nach 12 und Epic nach 30 Spawns (100 % kostenlos).",
				en = "• Fair pity timer: guaranteed Rare after 12 and Epic after 30 spawns (100% free).",
			},
			{
				de = "• Offline-Einnahmen bis 2 Stunden (25 % Online-Rate) beim Wiederkommen.",
				en = "• Offline earnings up to 2 hours (25% online rate) when you return.",
			},
		},
		ColorRgb = { 56, 224, 255 },
	},
	{
		Id = "steal_defend",
		Icon = "⚔",
		Title = {
			de = "Diebstahl- & Verteidigungssystem (Anti-Griefing)",
			en = "Steal & Defense System (Anti-Griefing)",
		},
		Summary = {
			de = "Spannende Raids — aber NIEMAND verliert jemals seinen echten Fortschritt!",
			en = "Exciting fair heists — nobody EVER loses their real collection!",
		},
		Bullets = {
			{
				de = "• Vault-Raid: Max. 22 % der UNGESAMMELTEN Vault-Energie (nie dein Konto!).",
				en = "• Vault Heist: Max 22% of UNCOLLECTED Vault energy (never your banked balance!).",
			},
			{
				de = "• Kreatur-Raid: Kopiert nur ein Holo-Echo (+35 % Bonus). Originale bleiben sicher!",
				en = "• Creature Heist: Copies a Holo-Echo (+35% bounty). Originals stay untouched!",
			},
			{
				de = "• Verteidigung: Laser-Tor, Dome-Schild [F] (35s), Lock im Bag [2], 120s Neulings-Schutz & 90s Immunität nach jedem Raid.",
				en = "• Defense: Laser Gate, Dome Shield [F] (35s), Bag Lock [2], 120s newcomer shield & 90s post-raid immunity.",
			},
			{
				de = "• Abfangen: Erscheint der rote Alarm, drücke [B] und berühre/fange den Dieb für Kopfgeld!",
				en = "• Intercept: On red Raid Alert, press [B] and tag the raider to reclaim loot + bonus bounty!",
			},
		},
		ColorRgb = { 255, 112, 132 },
	},
	{
		Id = "fusion_craft",
		Icon = "🧬",
		Title = { de = "Fusion, Crafting & Prestige", en = "Fusion, Crafting & Prestige" },
		Summary = {
			de = "100 % deterministisch — KEIN bezahltes Glücksspiel, KEINE Lootboxen!",
			en = "100% deterministic — ZERO paid RNG, ZERO lootboxes!",
		},
		Bullets = {
			{
				de = "• Fusion [4]: 3 gleiche Kreaturen (Spezies + Stufe) → 1 stärkere Mk.II oder Mk.III!",
				en = "• Fusion [4]: 3 identical creatures (species + stage) → 1 stronger Mk.II or Mk.III!",
			},
			{
				de = "• Crafting [5]: 12 Rezepte aus kostenlosen Boss- & Biom-Ressourcen.",
				en = "• Crafting [5]: 12 recipes forged from free boss & biome drops.",
			},
			{
				de = "• Prestige [1]: +50 % dauerhaftes Einkommen + Bonus-Shards pro Prestige-Stufe.",
				en = "• Prestige [1]: +50% permanent income + bonus Shards per Prestige rank.",
			},
		},
		ColorRgb = { 204, 118, 255 },
	},
	{
		Id = "events_social",
		Icon = "🌍",
		Title = { de = "Co-op Events, Bosse, Clans & Freunde", en = "Co-op Events, Bosses, Clans & Friends" },
		Summary = {
			de = "Gemeinsam spielen lohnt sich: 5 Co-op-Bosse & bis zu +40 % Gratis-Freundesbonus!",
			en = "Team play pays off: 5 Co-op bosses & up to +40% free friend income bonus!",
		},
		Bullets = {
			{
				de = "• Server-Missionen: Alle tragen bei → bei Abschluss gibt es 30s lang 2× Hype für ALLE!",
				en = "• Server Missions: Everyone contributes → triggers 30s 2× Energy Hype for ALL players!",
			},
			{
				de = "• Co-op Bosse: Klicke auf [⚡ BEAM!] im Event-Banner für Schaden & Gratis-Ressourcen.",
				en = "• Co-op Bosses: Tap [⚡ BEAM!] on the Event Banner to deal damage & earn free drops.",
			},
			{
				de = "• Freundesbonus: +10 % Energie pro Roblox-Freund auf dem Server (max. +40 %, gratis!).",
				en = "• Friend Bonus: +10% income per Roblox friend on your server (up to +40%, free!).",
			},
		},
		ColorRgb = { 255, 206, 58 },
	},
	{
		Id = "multiplayer_safety",
		Icon = "🛡",
		Title = {
			de = "Multiplayer, Freunde, Partys & Spielerschutz",
			en = "Multiplayer, Friends, Parties & Player Protection",
		},
		Summary = {
			de = "Bis zu 8 aktive Basen pro Server — server-autoritär, fair & ohne unmoderierten Chat!",
			en = "Up to 8 active bases per server — server-authoritative, fair & Roblox-moderated!",
		},
		Bullets = {
			{
				de = "• Freund-Beitritt & Partys: Erstelle Gruppen bis 4 Spieler für gemeinsame Events & Serverwechsel.",
				en = "• Friend Joining & Parties: Form squads of up to 4 players for shared events & server routing.",
			},
			{
				de = "• Automatischer Basis-Schutz: Einzigartige Eigentümerschaft — kein doppelter Claim, saubere Freigabe beim Verlassen.",
				en = "• Automatic Base Protection: Exclusive ownership — zero duplicate claims, clean release on disconnect.",
			},
			{
				de = "• Speicher- & Anti-Cheat-Schutz: Session-Locking, Transaktions-IDs gegen Duplizierung & gestaffeltes Fair-Play-System.",
				en = "• Save & Anti-Cheat Protection: Session locking, unique transaction IDs & proportional fair enforcement.",
			},
			{
				de = "• Synchronisierte Live-Events: Deterministische Event-IDs verhindern doppelte Belohnungen auch bei Server-Neustart.",
				en = "• Synchronized Live Events: Deterministic event IDs prevent duplicate rewards across servers.",
			},
		},
		ColorRgb = { 98, 248, 214 },
	},
	{
		Id = "visual_graphics_camera",
		Icon = "🎨",
		Title = {
			de = "Grafik-Profile, Kamera & 4-Kanal-Audio",
			en = "Graphics Profiles, Camera & 4-Channel Audio",
		},
		Summary = {
			de = "Flüssig auf jedem Gerät (LOW / MEDIUM / HIGH) — inkl. reduzierter Bewegung & Inspektionskamera!",
			en = "Smooth on every device (LOW / MEDIUM / HIGH) — with reduced motion & inspection camera!",
		},
		Bullets = {
			{
				de = "• 3 Grafik-Profile: LOW (Handy / GT 1030), MEDIUM (Standard), HIGH (Gaming-PC) + automatische FPS-Anpassung.",
				en = "• 3 Graphics Profiles: LOW (Mobile / GT 1030), MEDIUM (Default), HIGH (Gaming PC) + adaptive FPS tuning.",
			},
			{
				de = "• 4 getrennte Lautstärken: Musik, Effekte (SFX), Oberfläche (UI) & Biom-Umgebung unabhängig regelbar.",
				en = "• 4 Independent Audio Channels: Music, Effects (SFX), Interface (UI) & Biome Ambience.",
			},
			{
				de = "• Kamera-Komfort: Sanfte Evolutions- & Kreatur-Ansichten geben dir sofort die volle Steuerung zurück (Reduced Motion unterstützt).",
				en = "• Camera Comfort: Smooth evolution & creature inspection views always restore full control immediately.",
			},
		},
		ColorRgb = { 132, 206, 255 },
	},
	{
		Id = "fair_monetization_retention",
		Icon = "🛍️",
		Title = {
			de = "Fairer Shop, Kosmetik & 7-Tage-Serie",
			en = "Fair Shop, Cosmetics & 7-Day Streak",
		},
		Summary = {
			de = "100 % kostenlos spielbar — alle Käufe sind rein kosmetisch oder geteilte Server-Events!",
			en = "100% free-to-play — all optional purchases are cosmetic or shared server events!",
		},
		Bullets = {
			{
				de = "• Kein Pay-to-Win & keine bezahlten Zufalls-Lootboxen; regionale Roblox-Preise werden live angezeigt.",
				en = "• Zero Pay-to-Win & zero paid random lootboxes; live regional Roblox pricing supported.",
			},
			{
				de = "• VIP ist rein kosmetisch (Nametag, Emotes, VIP Social Lounge, Themes — kein Einkommens- oder PvP-Bonus).",
				en = "• VIP is 100% cosmetic (nametag, emotes, VIP Social Lounge, themes — no income or PvP bonus).",
			},
			{
				de = "• Faire 7-Tage-Login-Serie mit 1 Tag Schonfrist + 10-Minuten-Entdecker-Belohnung komplett gratis!",
				en = "• Fair 7-day login streak with 1-day grace period + free 10-minute session milestone reward!",
			},
		},
		ColorRgb = { 255, 214, 92 },
	},
}

local FIRST_FIVE_MINUTES: { { WindowSec: number, Label: LocalizedText, Goal: LocalizedText } } = {
	{
		WindowSec = 10,
		Label = { de = "0–10 Sek.", en = "0–10 sec" },
		Goal = {
			de = "Sicherer Spawn am Großen Nexus-Platz, Blick auf das Rift-Portal & sofortiges Zielbanner.",
			en = "Safe spawn on Grand Nexus Plaza, clear Rift Portal sightline & immediate goal banner.",
		},
	},
	{
		WindowSec = 30,
		Label = { de = "10–30 Sek.", en = "10–30 sec" },
		Goal = {
			de = "3D-Wegweiser führt dich direkt zur ersten wilden Kreatur — einsammeln mit [E] / Antippen.",
			en = "3D guide arrow leads straight to your first wild creature — pick up with [E] / tap.",
		},
	},
	{
		WindowSec = 60,
		Label = { de = "30–60 Sek.", en = "30–60 sec" },
		Goal = {
			de = "Kreatur in deiner persönlichen Basis platzieren & erste Energie-Belohnung kassieren!",
			en = "Place creature in your personal HQ base & claim your first Energy reward!",
		},
	},
	{
		WindowSec = 180,
		Label = { de = "Min. 2–3", en = "Min 2–3" },
		Goal = {
			de = "Erstes Upgrade (Tresor / Tempo / Schild) kaufen & 2.–3. Kreatur sammeln oder fusionieren.",
			en = "Buy your first upgrade (Vault / Speed / Shield) & collect or fuse more creatures.",
		},
	},
	{
		WindowSec = 300,
		Label = { de = "Min. 4–5", en = "Min 4–5" },
		Goal = {
			de = "Die 4 Biome, den Marktplatz, das Evolutions-Labor & optionale Freund-Partys entdecken!",
			en = "Explore all 4 biomes, Market District, Evolution Lab & optional friend parties!",
		},
	},
}

local TutorialData = {
	Chapters = CHAPTERS,
	Controls = CONTROLS,
	Systems = SYSTEMS,
	FirstFiveMinutes = FIRST_FIVE_MINUTES,
}

function TutorialData.Pick(text: LocalizedText, locale: string?): string
	if locale == "en" then
		return text.en
	end
	if type(locale) == "string" and string.sub(locale, 1, 2) == "de" then
		return text.de
	end
	-- Default to German when locale is unset/auto-de, otherwise English for non-DE locales
	if locale == nil or locale == "" or locale == "auto" then
		return text.de
	end
	return text.en
end

function TutorialData.GetChapterForServerStep(
	onboardingStep: number,
	tutorialCompleted: boolean
): TutorialChapter
	if tutorialCompleted then
		return CHAPTERS[#CHAPTERS]
	end
	local s = math.clamp(math.floor(onboardingStep), 1, 5)
	for _, ch in ipairs(CHAPTERS) do
		if ch.ServerStep == s then
			return ch
		end
	end
	return CHAPTERS[1]
end

function TutorialData.GetTotalRewards(): (number, number)
	local totalE = 0
	local totalS = 0
	for _, ch in ipairs(CHAPTERS) do
		totalE += ch.RewardEnergy
		totalS += ch.RewardShards
	end
	return totalE, totalS
end

return table.freeze(TutorialData)
