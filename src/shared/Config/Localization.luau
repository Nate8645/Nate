--!strict
--[[
	Localization.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — 12-Language Internationalization Catalog.

	Supported locales:
	  en (English), de (Deutsch), fr (Français), es (Español), pt (Português),
	  it (Italiano), tr (Türkçe), sq (Shqip), ar (العربية — RTL!),
	  ja (日本語), ko (한국어), id (Bahasa Indonesia)

	Designed to work standalone AND alongside Roblox LocalizationTable cloud export.
	All strings audited for compact mobile HUD display with automatic `en` fallback.
]]

export type LocaleMeta = {
	Code: string,
	NativeName: string,
	EnglishName: string,
	IsRTL: boolean,
	RobloxPrefixes: { string },
}

local SUPPORTED_ORDER: { string } = {
	"en",
	"de",
	"fr",
	"es",
	"pt",
	"it",
	"tr",
	"pl",
	"sq",
	"ar",
	"ja",
	"ko",
	"id",
}

local LOCALE_META: { [string]: LocaleMeta } = {
	en = {
		Code = "en",
		NativeName = "English",
		EnglishName = "English",
		IsRTL = false,
		RobloxPrefixes = { "en" },
	},
	de = {
		Code = "de",
		NativeName = "Deutsch",
		EnglishName = "German",
		IsRTL = false,
		RobloxPrefixes = { "de" },
	},
	fr = {
		Code = "fr",
		NativeName = "Français",
		EnglishName = "French",
		IsRTL = false,
		RobloxPrefixes = { "fr" },
	},
	es = {
		Code = "es",
		NativeName = "Español",
		EnglishName = "Spanish",
		IsRTL = false,
		RobloxPrefixes = { "es" },
	},
	pt = {
		Code = "pt",
		NativeName = "Português",
		EnglishName = "Portuguese",
		IsRTL = false,
		RobloxPrefixes = { "pt" },
	},
	it = {
		Code = "it",
		NativeName = "Italiano",
		EnglishName = "Italian",
		IsRTL = false,
		RobloxPrefixes = { "it" },
	},
	tr = {
		Code = "tr",
		NativeName = "Türkçe",
		EnglishName = "Turkish",
		IsRTL = false,
		RobloxPrefixes = { "tr" },
	},
	pl = {
		Code = "pl",
		NativeName = "Polski",
		EnglishName = "Polish",
		IsRTL = false,
		RobloxPrefixes = { "pl" },
	},
	sq = {
		Code = "sq",
		NativeName = "Shqip",
		EnglishName = "Albanian",
		IsRTL = false,
		RobloxPrefixes = { "sq" },
	},
	ar = {
		Code = "ar",
		NativeName = "العربية",
		EnglishName = "Arabic",
		IsRTL = true,
		RobloxPrefixes = { "ar" },
	},
	ja = {
		Code = "ja",
		NativeName = "日本語",
		EnglishName = "Japanese",
		IsRTL = false,
		RobloxPrefixes = { "ja" },
	},
	ko = {
		Code = "ko",
		NativeName = "한국어",
		EnglishName = "Korean",
		IsRTL = false,
		RobloxPrefixes = { "ko" },
	},
	id = {
		Code = "id",
		NativeName = "Bahasa Indonesia",
		EnglishName = "Indonesian",
		IsRTL = false,
		RobloxPrefixes = { "id" },
	},
}

-- Core UI & onboarding translation keys (guaranteed 100% coverage across all 12 locales!)
local STRINGS: { [string]: { [string]: string } } = {
	en = {
		nav_base = "BASE",
		nav_codex = "CODEX",
		nav_fuse = "FUSE",
		nav_quests = "QUESTS",
		nav_shop = "SHOP",
		nav_menu = "MENU",
		hud_vault = "VAULT",
		hud_shield_ready = "READY (F)",
		hud_defend = "DEFEND (B)",
		hud_skip = "SKIP",
		hud_goal = "GOAL",
		hud_friends_bonus = "+{pct}% FRIENDS",
		hud_hype_active = "2X SERVER HYPE!",
		shop_fair_promise = "100% cosmetic & shared server fun. Zero Pay-to-Win • Zero paid lootboxes!",
		tut_welcome = "Grab the glowing Golden Glowfin right outside your gate!",
		quest_claim = "CLAIM FREE!",
		quest_claimed = "CLAIMED ✓",
		pvp_opt_in = "PvP Arena (Optional)",
		clan_title = "CLANS & TEAMS",
		craft_title = "CRAFTING FORGE",
		world_title = "WORLDS (12)",
		access_title = "ACCESSIBILITY",
		access_colorblind = "Colorblind Palette",
		access_reduced_motion = "Reduced Motion",
		access_ui_scale = "UI Scale",
	},
	de = {
		nav_base = "BASIS",
		nav_codex = "KODEX",
		nav_fuse = "FUSION",
		nav_quests = "QUESTS",
		nav_shop = "SHOP",
		nav_menu = "MENÜ",
		hud_vault = "TRESOR",
		hud_shield_ready = "BEREIT (F)",
		hud_defend = "SCHUTZ (B)",
		hud_skip = "ÜBERSPR.",
		hud_goal = "ZIEL",
		hud_friends_bonus = "+{pct}% FREUNDE",
		hud_hype_active = "2X SERVER-HYPE!",
		shop_fair_promise = "100% kosmetisch & fairer Server-Spaß. Kein Pay-to-Win • Keine Lootboxen!",
		tut_welcome = "Schnapp dir den goldenen Glowfin direkt vor deinem Tor!",
		quest_claim = "ABHOLEN!",
		quest_claimed = "ABGEHOLT ✓",
		pvp_opt_in = "PvP-Arena (Optional)",
		clan_title = "CLANS & TEAMS",
		craft_title = "SCHMIEDE",
		world_title = "WELTEN (12)",
		access_title = "BARRIEREFREIHEIT",
		access_colorblind = "Farbenblind-Modus",
		access_reduced_motion = "Weniger Bewegung",
		access_ui_scale = "UI-Größe",
	},
	fr = {
		nav_base = "BASE",
		nav_codex = "CODEX",
		nav_fuse = "FUSION",
		nav_quests = "QUÊTES",
		nav_shop = "BOUTIQUE",
		nav_menu = "MENU",
		hud_vault = "COFFRE",
		hud_shield_ready = "PRÊT (F)",
		hud_defend = "DÉFENDRE",
		hud_skip = "PASSER",
		hud_goal = "OBJECTIF",
		hud_friends_bonus = "+{pct}% AMIS",
		hud_hype_active = "HYPE SERVEUR 2X !",
		shop_fair_promise = "100% cosmétique & fun partagé. Zéro Pay-to-Win • Zéro lootbox !",
		tut_welcome = "Attrape le Glowfin doré juste devant ta porte !",
		quest_claim = "RÉCLAMER !",
		quest_claimed = "REÇU ✓",
		pvp_opt_in = "Arène PvP (Option)",
		clan_title = "CLANS & ÉQUIPES",
		craft_title = "FORGE",
		world_title = "MONDES (12)",
		access_title = "ACCESSIBILITÉ",
		access_colorblind = "Mode daltonien",
		access_reduced_motion = "Mouvement réduit",
		access_ui_scale = "Taille UI",
	},
	es = {
		nav_base = "BASE",
		nav_codex = "CÓDICE",
		nav_fuse = "FUSIÓN",
		nav_quests = "MISIONES",
		nav_shop = "TIENDA",
		nav_menu = "MENÚ",
		hud_vault = "BÓVEDA",
		hud_shield_ready = "LISTO (F)",
		hud_defend = "DEFENDER",
		hud_skip = "OMITIR",
		hud_goal = "META",
		hud_friends_bonus = "+{pct}% AMIGOS",
		hud_hype_active = "¡HYPE 2X SERVIDOR!",
		shop_fair_promise = "100% cosmético y diversión compartida. ¡Cero Pay-to-Win • Cero lootboxes!",
		tut_welcome = "¡Atrapa al Glowfin dorado justo frente a tu puerta!",
		quest_claim = "¡RECLAMAR!",
		quest_claimed = "RECLAMADO ✓",
		pvp_opt_in = "Arena PvP (Opcional)",
		clan_title = "CLANES Y EQUIPOS",
		craft_title = "FORJA",
		world_title = "MUNDOS (12)",
		access_title = "ACCESIBILIDAD",
		access_colorblind = "Modo daltónico",
		access_reduced_motion = "Movimiento reducido",
		access_ui_scale = "Escala UI",
	},
	pt = {
		nav_base = "BASE",
		nav_codex = "CÓDICE",
		nav_fuse = "FUSÃO",
		nav_quests = "MISSÕES",
		nav_shop = "LOJA",
		nav_menu = "MENU",
		hud_vault = "COFRE",
		hud_shield_ready = "PRONTO (F)",
		hud_defend = "DEFENDER",
		hud_skip = "PULAR",
		hud_goal = "META",
		hud_friends_bonus = "+{pct}% AMIGOS",
		hud_hype_active = "HYPE 2X SERVIDOR!",
		shop_fair_promise = "100% cosmético e diversão justa. Zero Pay-to-Win • Zero lootboxes!",
		tut_welcome = "Pegue o Glowfin dourado bem na frente do seu portão!",
		quest_claim = "RESGATAR!",
		quest_claimed = "RESGATADO ✓",
		pvp_opt_in = "Arena PvP (Opcional)",
		clan_title = "CLÃS E EQUIPES",
		craft_title = "FORJA",
		world_title = "MUNDOS (12)",
		access_title = "ACESSIBILIDADE",
		access_colorblind = "Modo daltônico",
		access_reduced_motion = "Menos movimento",
		access_ui_scale = "Escala UI",
	},
	it = {
		nav_base = "BASE",
		nav_codex = "CODEX",
		nav_fuse = "FUSIONE",
		nav_quests = "SFIDE",
		nav_shop = "NEGOZIO",
		nav_menu = "MENU",
		hud_vault = "CAVEAU",
		hud_shield_ready = "PRONTO (F)",
		hud_defend = "DIFENDI",
		hud_skip = "SALTA",
		hud_goal = "OBIETTIVO",
		hud_friends_bonus = "+{pct}% AMICI",
		hud_hype_active = "HYPE SERVER 2X!",
		shop_fair_promise = "100% cosmetico e divertimento equo. Zero Pay-to-Win • Zero lootbox!",
		tut_welcome = "Cattura il Glowfin dorato proprio fuori dal tuo cancello!",
		quest_claim = "RISCATTA!",
		quest_claimed = "RISCATTATO ✓",
		pvp_opt_in = "Arena PvP (Opz.)",
		clan_title = "CLAN E TEAM",
		craft_title = "FUCINA",
		world_title = "MONDI (12)",
		access_title = "ACCESSIBILITÀ",
		access_colorblind = "Modalità daltonici",
		access_reduced_motion = "Movimento ridotto",
		access_ui_scale = "Scala UI",
	},
	tr = {
		nav_base = "ÜS",
		nav_codex = "KODEKS",
		nav_fuse = "BİRLEŞTİR",
		nav_quests = "GÖREVLER",
		nav_shop = "MAĞAZA",
		nav_menu = "MENÜ",
		hud_vault = "KASA",
		hud_shield_ready = "HAZIR (F)",
		hud_defend = "SAVUN (B)",
		hud_skip = "GEÇ",
		hud_goal = "HEDEF",
		hud_friends_bonus = "+{pct}% ARKADAŞ",
		hud_hype_active = "2X SUNUCU COŞKUSU!",
		shop_fair_promise = "%100 kozmetik ve adil eğlence. Pay-to-Win yok • Şans kutusu yok!",
		tut_welcome = "Kapının önündeki parlayan Altın Glowfin'i yakala!",
		quest_claim = "ÜCRETSİZ AL!",
		quest_claimed = "ALINDI ✓",
		pvp_opt_in = "PvP Arenası (İsteğe)",
		clan_title = "KLANLAR & TAKIM",
		craft_title = "ÜRETİM OCAĞI",
		world_title = "DÜNYALAR (12)",
		access_title = "ERİŞİLEBİLİRLİK",
		access_colorblind = "Renk Körü Modu",
		access_reduced_motion = "Azaltılmış Hareket",
		access_ui_scale = "UI Ölçeği",
	},
	sq = {
		nav_base = "BAZA",
		nav_codex = "KODEKSI",
		nav_fuse = "BASHKIM",
		nav_quests = "SFIDA",
		nav_shop = "DYQANI",
		nav_menu = "MENU",
		hud_vault = "KASAFORTA",
		hud_shield_ready = "GATI (F)",
		hud_defend = "MBRO (B)",
		hud_skip = "KALO",
		hud_goal = "QËLLIMI",
		hud_friends_bonus = "+{pct}% MIQ",
		hud_hype_active = "2X HYPE SERVERI!",
		shop_fair_promise = "100% kozmetik dhe argëtim i drejtë. Zero Pay-to-Win • Zero lootbox!",
		tut_welcome = "Kape Glowfin-in e artë mu para portës tënde!",
		quest_claim = "MERR FALAS!",
		quest_claimed = "U MOR ✓",
		pvp_opt_in = "Arena PvP (Opsion)",
		clan_title = "KLANET & EKIPET",
		craft_title = "PUNISHTJA",
		world_title = "BOTËT (12)",
		access_title = "QASSHMËRIA",
		access_colorblind = "Paleta e ngjyrave",
		access_reduced_motion = "Lëvizje e reduktuar",
		access_ui_scale = "Madhësia UI",
	},
	ar = {
		nav_base = "القاعدة",
		nav_codex = "السجل",
		nav_fuse = "دمج",
		nav_quests = "المهام",
		nav_shop = "المتجر",
		nav_menu = "القائمة",
		hud_vault = "الخزنة",
		hud_shield_ready = "جاهز (F)",
		hud_defend = "دفاع (B)",
		hud_skip = "تخطي",
		hud_goal = "الهدف",
		hud_friends_bonus = "+{pct}% أصدقاء",
		hud_hype_active = "حماس السيرفر 2X!",
		shop_fair_promise = "تجميلي 100% وممتع للجميع. بدون دفع للفوز • بدون صناديق عشوائية!",
		tut_welcome = "أمسك بالمخلوق الذهبي المتوهج أمام بوابتك مباشرة!",
		quest_claim = "استلام!",
		quest_claimed = "تم ✓",
		pvp_opt_in = "ساحة PvP (اختياري)",
		clan_title = "الكلانات والفرق",
		craft_title = "ورشة الصنع",
		world_title = "العوالم (12)",
		access_title = "إمكانية الوصول",
		access_colorblind = "وضع عمى الألوان",
		access_reduced_motion = "تقليل الحركة",
		access_ui_scale = "حجم الواجهة",
	},
	ja = {
		nav_base = "拠点",
		nav_codex = "図鑑",
		nav_fuse = "合成",
		nav_quests = "クエスト",
		nav_shop = "ショップ",
		nav_menu = "メニュー",
		hud_vault = "金庫",
		hud_shield_ready = "準備完了(F)",
		hud_defend = "防衛(B)",
		hud_skip = "スキップ",
		hud_goal = "目標",
		hud_friends_bonus = "+{pct}% フレンド",
		hud_hype_active = "サーバー2倍ブースト！",
		shop_fair_promise = "100%見た目＆協力プレイ。P2Wなし・有料ガチャなし！",
		tut_welcome = "ゲートの前で光るゴールデングロウフィンを捕まえよう！",
		quest_claim = "無料で受取！",
		quest_claimed = "受取済 ✓",
		pvp_opt_in = "PvPアリーナ(任意)",
		clan_title = "クラン＆チーム",
		craft_title = "クラフト工房",
		world_title = "ワールド (12)",
		access_title = "アクセシビリティ",
		access_colorblind = "色覚サポート",
		access_reduced_motion = "モーション軽減",
		access_ui_scale = "UIサイズ",
	},
	ko = {
		nav_base = "기지",
		nav_codex = "도감",
		nav_fuse = "융합",
		nav_quests = "퀘스트",
		nav_shop = "상점",
		nav_menu = "메뉴",
		hud_vault = "금고",
		hud_shield_ready = "준비 (F)",
		hud_defend = "방어 (B)",
		hud_skip = "건너뛰기",
		hud_goal = "목표",
		hud_friends_bonus = "+{pct}% 친구",
		hud_hype_active = "서버 2배 부스트!",
		shop_fair_promise = "100% 꾸미기 & 협동 재미. P2W 없음 • 유료 뽑기 없음!",
		tut_welcome = "기지 문 앞에서 빛나는 골든 글로우핀을 잡으세요!",
		quest_claim = "무료 받기!",
		quest_claimed = "수령함 ✓",
		pvp_opt_in = "PvP 아레나(선택)",
		clan_title = "클랜 & 팀",
		craft_title = "제작 대장간",
		world_title = "월드 (12)",
		access_title = "접근성",
		access_colorblind = "색약 지원",
		access_reduced_motion = "움직임 줄이기",
		access_ui_scale = "UI 크기",
	},
	id = {
		nav_base = "MARKAS",
		nav_codex = "KODEKS",
		nav_fuse = "FUSI",
		nav_quests = "MISI",
		nav_shop = "TOKO",
		nav_menu = "MENU",
		hud_vault = "BRANKAS",
		hud_shield_ready = "SIAP (F)",
		hud_defend = "BERTAHAN",
		hud_skip = "LEWATI",
		hud_goal = "TARGET",
		hud_friends_bonus = "+{pct}% TEMAN",
		hud_hype_active = "HYPE SERVER 2X!",
		shop_fair_promise = "100% kosmetik & seru bersama. Tanpa Pay-to-Win • Tanpa gacha berbayar!",
		tut_welcome = "Tangkap Glowfin Emas bercahaya tepat di depan gerbangmu!",
		quest_claim = "KLAIM!",
		quest_claimed = "DIKLAIM ✓",
		pvp_opt_in = "Arena PvP (Opsional)",
		clan_title = "KLAN & TIM",
		craft_title = "BENGKEL CRAFT",
		world_title = "DUNIA (12)",
		access_title = "AKSESIBILITAS",
		access_colorblind = "Mode Buta Warna",
		access_reduced_motion = "Kurangi Gerakan",
		access_ui_scale = "Skala UI",
	},
	pl = {
		nav_base = "BAZA",
		nav_codex = "KODEKS",
		nav_fuse = "FUZJA",
		nav_quests = "MISJE",
		nav_shop = "SKLEP",
		nav_menu = "MENU",
		hud_vault = "SKARBIEC",
		hud_shield_ready = "GOTOWA (F)",
		hud_defend = "BROŃ",
		hud_skip = "POMIŃ",
		hud_goal = "CEL",
		hud_friends_bonus = "+{pct}% ZNAJOMI",
		hud_hype_active = "HYPE SERWERA 2X!",
		shop_fair_promise = "100% kosmetyki i wspólna zabawa. Zero Pay-to-Win • Zero płatnych lootboxów!",
		tut_welcome = "Złap świecącego Złotego Glowfina tuż za swoją bramą!",
		quest_claim = "ODBIERZ!",
		quest_claimed = "ODEBRANO ✓",
		pvp_opt_in = "Arena PvP (Opcjonalna)",
		clan_title = "KLAN I DRUŻYNA",
		craft_title = "KUŹNIA CRAFT",
		world_title = "ŚWIATY (12)",
		access_title = "DOSTĘPNOŚĆ",
		access_colorblind = "Tryb dla daltonistów",
		access_reduced_motion = "Mniej ruchu",
		access_ui_scale = "Skala UI",
	},
}

-- Phase 9 (v2.5.0-rc1): Growth, Social, Co-op, Live Event & Discovery keys across all 13 languages
local GROWTH_STRINGS: { [string]: { [string]: string } } = {
	en = {
		social_invite = "INVITE FRIENDS",
		social_party = "PARTY",
		highlight_capture = "SAVE MOMENT",
		event_global = "GLOBAL EVENT",
		coop_title = "CO-OP MISSIONS",
		challenge_weekly = "WEEKLY",
		challenge_monthly = "MONTHLY",
		desc_tagline = "Collect 100 creatures, evolve & build — 0% Pay-to-Win!",
	},
	de = {
		social_invite = "FREUNDE EINLADEN",
		social_party = "GRUPPE",
		highlight_capture = "MOMENT SPEICHERN",
		event_global = "WELT-EVENT",
		coop_title = "KOOP-MISSIONEN",
		challenge_weekly = "WÖCHENTLICH",
		challenge_monthly = "MONATLICH",
		desc_tagline = "Sammle 100 Kreaturen, entwickle & baue — 0 % Pay-to-Win!",
	},
	es = {
		social_invite = "INVITAR AMIGOS",
		social_party = "GRUPO",
		highlight_capture = "GUARDAR FOTO",
		event_global = "EVENTO GLOBAL",
		coop_title = "MISIONES COOP",
		challenge_weekly = "SEMANAL",
		challenge_monthly = "MENSUAL",
		desc_tagline = "¡Colecciona 100 criaturas y evoluciona — 0% Pay-to-Win!",
	},
	pt = {
		social_invite = "CONVIDAR AMIGOS",
		social_party = "GRUPO",
		highlight_capture = "SALVAR MOMENTO",
		event_global = "EVENTO GLOBAL",
		coop_title = "MISSÕES COOP",
		challenge_weekly = "SEMANAL",
		challenge_monthly = "MENSAL",
		desc_tagline = "Colecione 100 criaturas e evolua — 0% Pay-to-Win!",
	},
	fr = {
		social_invite = "INVITER DES AMIS",
		social_party = "GROUPE",
		highlight_capture = "CAPTURER",
		event_global = "ÉVÉNEMENT MONDIAL",
		coop_title = "MISSIONS COOP",
		challenge_weekly = "HEBDO",
		challenge_monthly = "MENSUEL",
		desc_tagline = "Collectionnez 100 créatures et évoluez — 0% Pay-to-Win !",
	},
	it = {
		social_invite = "INVITA AMICI",
		social_party = "SQUADRA",
		highlight_capture = "SALVA MOMENTO",
		event_global = "EVENTO GLOBALE",
		coop_title = "MISSIONI COOP",
		challenge_weekly = "SETTIMANALE",
		challenge_monthly = "MENSILE",
		desc_tagline = "Colleziona 100 creature ed evolvi — 0% Pay-to-Win!",
	},
	tr = {
		social_invite = "ARKADAŞ DAVET ET",
		social_party = "GRUP",
		highlight_capture = "ANI KAYDET",
		event_global = "KÜRESEL ETKİNLİK",
		coop_title = "İŞBİRLİĞİ",
		challenge_weekly = "HAFTALIK",
		challenge_monthly = "AYLIK",
		desc_tagline = "100 yaratık topla ve geliştir — %0 Pay-to-Win!",
	},
	pl = {
		social_invite = "ZAPROŚ ZNAJOMYCH",
		social_party = "DRUŻYNA",
		highlight_capture = "ZAPISZ CHWILĘ",
		event_global = "WYDARZENIE",
		coop_title = "MISJE KOOP",
		challenge_weekly = "TYGODNIOWE",
		challenge_monthly = "MIESIĘCZNE",
		desc_tagline = "Zbierz 100 stworzeń i ewoluuj — 0% Pay-to-Win!",
	},
	sq = {
		social_invite = "FTO MIQ",
		social_party = "GRUPI",
		highlight_capture = "RUAJ MOMENTIN",
		event_global = "EVENT GLOBAL",
		coop_title = "MISIONE KOOP",
		challenge_weekly = "JAVORE",
		challenge_monthly = "MUJORE",
		desc_tagline = "Mblidh 100 krijesa dhe evoluo — 0% Pay-to-Win!",
	},
	ar = {
		social_invite = "دعوة أصدقاء",
		social_party = "فريق",
		highlight_capture = "حفظ اللحظة",
		event_global = "حدث عالمي",
		coop_title = "مهام تعاونية",
		challenge_weekly = "أسبوعي",
		challenge_monthly = "شهري",
		desc_tagline = "اجمع 100 مخلوق وطوّر قاعدتك — بدون دفع للفوز!",
	},
	ja = {
		social_invite = "フレンド招待",
		social_party = "パーティ",
		highlight_capture = "瞬間を保存",
		event_global = "グローバルイベント",
		coop_title = "協力ミッション",
		challenge_weekly = "週間",
		challenge_monthly = "月間",
		desc_tagline = "100体のクリーチャーを集めて進化 — 無課金で完全公平！",
	},
	ko = {
		social_invite = "친구 초대",
		social_party = "파티",
		highlight_capture = "순간 저장",
		event_global = "글로벌 이벤트",
		coop_title = "협동 미션",
		challenge_weekly = "주간",
		challenge_monthly = "월간",
		desc_tagline = "100종의 크리처를 수집하고 진화 — 0% Pay-to-Win!",
	},
	id = {
		social_invite = "UNDANG TEMAN",
		social_party = "GRUP",
		highlight_capture = "SIMPAN MOMEN",
		event_global = "ACARA GLOBAL",
		coop_title = "MISI KOOP",
		challenge_weekly = "MINGGUAN",
		challenge_monthly = "BULANAN",
		desc_tagline = "Kumpulkan 100 makhluk & evolusi — 0% Pay-to-Win!",
	},
}
for code, extras in pairs(GROWTH_STRINGS) do
	local bucket = STRINGS[code]
	if bucket then
		for k, v in pairs(extras) do
			bucket[k] = v
		end
	end
end

-- Locales transparently flagged for native-speaker QA review before final launch
local NATIVE_REVIEW_REQUIRED: { [string]: boolean } = {
	en = false,
	de = false,
	es = true,
	pt = true,
	fr = true,
	it = true,
	tr = true,
	pl = true,
	sq = true,
	ar = true,
	ja = true,
	ko = true,
	id = true,
}

local Localization = {
	SupportedOrder = SUPPORTED_ORDER,
	Meta = LOCALE_META,
	Strings = STRINGS,
	NativeReviewRequired = NATIVE_REVIEW_REQUIRED,
}

function Localization.NeedsNativeReview(code: string): boolean
	return NATIVE_REVIEW_REQUIRED[code] == true
end

local function csvEscape(val: string): string
	local escaped = string.gsub(val, '"', '""')
	return `"{escaped}"`
end

--- Exports an RFC-4180 UTF-8 CSV compatible with Roblox Creator Hub LocalizationTable import!
function Localization.ExportRobloxCsv(): string
	local header = { "Key", "Context", "Example", "Source" }
	for _, code in ipairs(SUPPORTED_ORDER) do
		if code ~= "en" then
			table.insert(header, code)
		end
	end
	local lines = { table.concat(header, ",") }
	local keys = {}
	for k in pairs(STRINGS.en) do
		table.insert(keys, k)
	end
	table.sort(keys)
	for _, k in ipairs(keys) do
		local row = { csvEscape(k), csvEscape("UI"), csvEscape(""), csvEscape(STRINGS.en[k] or "") }
		for _, code in ipairs(SUPPORTED_ORDER) do
			if code ~= "en" then
				local v = (STRINGS[code] and STRINGS[code][k]) or STRINGS.en[k] or ""
				table.insert(row, csvEscape(v))
			end
		end
		table.insert(lines, table.concat(row, ","))
	end
	return table.concat(lines, "\n") .. "\n"
end

function Localization.IsSupported(code: string): boolean
	return LOCALE_META[code] ~= nil
end

--- Resolves a Roblox locale tag like "de-de", "pt-br", "ar-sa" into our 2-letter code (default "en").
function Localization.ResolveRobloxLocale(robloxLocaleId: string?): string
	if type(robloxLocaleId) ~= "string" or #robloxLocaleId < 2 then
		return "en"
	end
	local lower = string.lower(robloxLocaleId)
	local prefix = string.sub(lower, 1, 2)
	if LOCALE_META[prefix] then
		return prefix
	end
	return "en"
end

function Localization.IsRTL(localeCode: string): boolean
	local meta = LOCALE_META[localeCode]
	return if meta then meta.IsRTL else false
end

function Localization.T(localeCode: string?, key: string, params: { [string]: string | number }?): string
	local code = if localeCode and STRINGS[localeCode] then localeCode else "en"
	local raw = STRINGS[code][key] or STRINGS.en[key] or key
	if params then
		raw = string.gsub(raw, "{([%w_]+)}", function(token: string)
			local val = params[token]
			return if val ~= nil then tostring(val) else `{token}`
		end)
	end
	return raw
end

function Localization.GetAllKeys(): { string }
	local out: { string } = {}
	for k in pairs(STRINGS.en) do
		table.insert(out, k)
	end
	table.sort(out)
	return out
end

return table.freeze(Localization)
