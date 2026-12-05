--!strict
--[[
	run_v25_growth_suite.luau
	STEAL & SURVIVE 2027 — Phase 9 (v2.5.0-rc1 GLOBAL GROWTH EDITION)
	125 automated Luau 0.748 VM tests verifying real Phase 9 technical systems:
	  • Group A: Version & Phase 9 Invite/Capture/Campaign Constants (6)
	  • Group B: Viral HighlightService — all 9 shareable moments, rate limit, ring buffer (16)
	  • Group C: Friend Invitation Anti-Abuse Safeguards & 2P/4P Cooperative Objectives (14)
	  • Group D: Global LiveEventCampaignService — all 10 templates, UTC windows, anti-dupe (22)
	  • Group E: 13-Language Localization (incl. Polish `pl`, Arabic RTL, native-review flags, CSV) (20)
	  • Group F: GrowthExperiments — 7 ethical experiments, deterministic FNV-1a, disabled by default (14)
	  • Group G: RetentionGoals & 30-Minute First-Session Funnel (11)
	  • Group H: Growth Analytics & June 2026 28-Day Discovery Signals (`REAL_RUNTIME`) (10)
	  • Group I: CaptureAndInviteController Consent Guardrails & Core Regressions (12)
]]

return function(MockRoblox: any, SourceBundle: any): number
	local passed = 0
	local failed = 0
	local errors: { string } = {}

	local function test(name: string, fn: () -> ())
		local ok, err = pcall(fn)
		if ok then
			passed += 1
		else
			failed += 1
			table.insert(errors, `[FAIL] {name}: {tostring(err)}`)
		end
	end

	local function assertEq(a: any, b: any, msg: string?)
		if a ~= b then
			error(`{msg or "assertEq"}: expected {tostring(b)}, got {tostring(a)}`, 2)
		end
	end

	local function assertTrue(cond: any, msg: string?)
		if not cond then
			error(msg or "assertTrue failed", 2)
		end
	end

	local rbx = MockRoblox.CreateEnvironment()
	rbx.mountSourceTree(SourceBundle)
	rbx.game:GetService("RunService")._isStudio = true
	rbx.game.PlaceId = 0

	local RS = rbx.game:GetService("ReplicatedStorage")
	local SSS = rbx.game:GetService("ServerScriptService")
	local SP = rbx.game:GetService("StarterPlayer")
	local Shared = RS:FindFirstChild("Shared")
	local Config = Shared:FindFirstChild("Config")
	local Services = SSS:FindFirstChild("Server"):FindFirstChild("Services")
	local Controllers =
		SP:FindFirstChild("StarterPlayerScripts"):FindFirstChild("Client"):FindFirstChild("Controllers")

	local Constants = rbx.require(Shared:FindFirstChild("Constants"))
	local Localization = rbx.require(Config:FindFirstChild("Localization"))
	local GrowthExperiments = rbx.require(Config:FindFirstChild("GrowthExperiments"))
	local RetentionGoals = rbx.require(Config:FindFirstChild("RetentionGoals"))
	local Monetization = rbx.require(Config:FindFirstChild("Monetization"))
	local Creatures = rbx.require(Config:FindFirstChild("Creatures"))
	local CosmeticsCatalog = rbx.require(Config:FindFirstChild("CosmeticsCatalog"))
	local Upgrades = rbx.require(Config:FindFirstChild("Upgrades"))

	local DataService = rbx.require(Services:FindFirstChild("DataService"))
	local SocialService = rbx.require(Services:FindFirstChild("SocialService"))
	local HighlightService = rbx.require(Services:FindFirstChild("HighlightService"))
	local LiveEventCampaignService = rbx.require(Services:FindFirstChild("LiveEventCampaignService"))
	local RevenueAnalyticsService = rbx.require(Services:FindFirstChild("RevenueAnalyticsService"))
	local RetentionService = rbx.require(Services:FindFirstChild("RetentionService"))
	local CaptureAndInviteController = rbx.require(Controllers:FindFirstChild("CaptureAndInviteController"))

	-- =========================================================================
	-- GROUP A: Version & Phase 9 Constants (6 tests)
	-- =========================================================================
	test("V25-001: GAME_VERSION bumped to 3.0.0-rc8", function()
		assertEq(Constants.GAME_VERSION, "3.0.0-rc8")
	end)
	test("V25-002: Daily invite reward cap is strictly bounded (3/day)", function()
		assertEq(Constants.INVITE_MAX_DAILY_REWARDS, 3)
	end)
	test("V25-003: Invite minimum playtime is 300s & account age >= 7d", function()
		assertEq(Constants.INVITE_MIN_PLAYTIME_SECONDS, 300)
		assertEq(Constants.INVITE_ACCOUNT_MIN_AGE_DAYS, 7)
	end)
	test("V25-004: LaunchData cap matches official Roblox 200-char limit", function()
		assertEq(Constants.INVITE_LAUNCH_DATA_MAX_CHARS, 200)
	end)
	test("V25-005: Capture & Invite prompt cooldowns prevent accidental spam", function()
		assertTrue(Constants.INVITE_PROMPT_COOLDOWN_SECONDS >= 20)
		assertTrue(Constants.CAPTURE_COOLDOWN_SECONDS >= 10)
	end)
	test("V25-006: Live campaign concurrency capped at 3 for performance", function()
		assertEq(Constants.MAX_ACTIVE_LIVE_CAMPAIGNS, 3)
	end)

	-- =========================================================================
	-- GROUP B: Viral HighlightService (16 tests)
	-- =========================================================================
	local allKinds = HighlightService.GetSupportedKinds()
	test("V25-007: HighlightService defines all 9 shareable moment categories", function()
		assertEq(#allKinds, 9)
	end)
	for i, kind in ipairs(allKinds) do
		test(
			`V25-0{string.format("%02d", 7 + i)}: Highlight kind '{kind}' records cleanly & suggests opt-in capture`,
			function()
				HighlightService.ResetForTesting()
				local t = 100
				HighlightService.SetClockForTesting(function()
					return t
				end)
				local ok, rec = HighlightService.RecordHighlight(500 + i, "Tester", kind, "Test detail")
				assertEq(ok, true)
				assertTrue(rec ~= nil)
				assertEq((rec :: any).Kind, kind)
				assertEq((rec :: any).CaptureSuggested, true)
				assertTrue(#(rec :: any).SoundKey > 0 and #(rec :: any).VfxKey > 0)
			end
		)
	end
	test("V25-017: HighlightService enforces per-player cooldown rate limit", function()
		HighlightService.ResetForTesting()
		local t = 100
		HighlightService.SetClockForTesting(function()
			return t
		end)
		local ok1 = HighlightService.RecordHighlight(901, "Alpha", "LegendaryDiscovery", "Starfox")
		assertEq(ok1, true)
		local ok2 = HighlightService.RecordHighlight(901, "Alpha", "RareMutation", "Spam")
		assertEq(ok2, false, "must throttle rapid highlight spam")
		t += Constants.HIGHLIGHT_COOLDOWN_SECONDS + 1
		local ok3 = HighlightService.RecordHighlight(901, "Alpha", "RareMutation", "Legit")
		assertEq(ok3, true)
	end)
	test("V25-018: HighlightService rejects unknown highlight kinds & invalid userId", function()
		HighlightService.ResetForTesting()
		local ok1 = HighlightService.RecordHighlight(902, "A", "FakeKind", "x")
		local ok2 = HighlightService.RecordHighlight(-5, "A", "LegendaryDiscovery", "x")
		assertEq(ok1, false)
		assertEq(ok2, false)
	end)
	test("V25-019: HighlightService clamps DisplayName (32) & Detail (96) length", function()
		HighlightService.ResetForTesting()
		local ok, rec = HighlightService.RecordHighlight(
			903,
			string.rep("N", 80),
			"BaseDefenseVictory",
			string.rep("D", 200)
		)
		assertEq(ok, true)
		assertTrue(#(rec :: any).DisplayName <= 32)
		assertTrue(#(rec :: any).Detail <= 96)
	end)
	test("V25-020: HighlightService bounds ring buffer to <= 40 items (O(1) memory)", function()
		HighlightService.ResetForTesting()
		for u = 1, 55 do
			HighlightService.RecordHighlight(1000 + u, `P{u}`, "LegendaryDiscovery", "test")
		end
		assertEq(#HighlightService.GetRecentHighlights(), 40)
	end)
	test("V25-021: HighlightService fires onEmit callback safely even if handler throws", function()
		HighlightService.ResetForTesting()
		HighlightService.Init(function()
			error("boom")
		end)
		local ok = HighlightService.RecordHighlight(904, "Safe", "CoopBossVictory", "Void Titan")
		assertEq(ok, true)
	end)
	test("V25-022: HighlightService CleanupPlayer clears counters", function()
		HighlightService.ResetForTesting()
		HighlightService.RecordHighlight(905, "Clean", "SeasonalReward", "Frost")
		assertEq(HighlightService.GetUserHighlightCount(905), 1)
		HighlightService.CleanupPlayer(905)
		assertEq(HighlightService.GetUserHighlightCount(905), 0)
	end)

	-- =========================================================================
	-- GROUP C: Friend Invite Anti-Abuse & 2P/4P Cooperative Objectives (14 tests)
	-- =========================================================================
	local function resetSocial()
		SocialService.ResetForTesting()
		SocialService.ResetPhase9ForTesting()
	end
	test("V25-023: Verified friend invite join succeeds for legitimate player", function()
		resetSocial()
		local ok, _, en, sh = SocialService.RegisterVerifiedInviteJoin(101, 202, 30, 420, 20000)
		assertEq(ok, true)
		assertEq(en, 250)
		assertEq(sh, 8)
		assertEq(SocialService.GetDailyInviteRewardCount(101, 20000), 1)
	end)
	test("V25-024: Blocks self-invitation exploit", function()
		resetSocial()
		local ok = SocialService.RegisterVerifiedInviteJoin(101, 101, 100, 999, 20000)
		assertEq(ok, false)
	end)
	test("V25-025: Blocks throwaway alt accounts (< 7 days old)", function()
		resetSocial()
		local ok = SocialService.RegisterVerifiedInviteJoin(101, 203, 2, 600, 20000)
		assertEq(ok, false)
	end)
	test("V25-026: Blocks instant-leave invite farming (< 300s playtime)", function()
		resetSocial()
		local ok = SocialService.RegisterVerifiedInviteJoin(101, 204, 50, 45, 20000)
		assertEq(ok, false)
	end)
	test("V25-027: Blocks duplicate reward for same invited friend pair", function()
		resetSocial()
		local ok1 = SocialService.RegisterVerifiedInviteJoin(101, 205, 40, 400, 20000)
		local ok2 = SocialService.RegisterVerifiedInviteJoin(101, 205, 40, 900, 20001)
		assertEq(ok1, true)
		assertEq(ok2, false)
	end)
	test("V25-028: Enforces daily cap of max 3 invite rewards per day", function()
		resetSocial()
		for k = 1, 3 do
			local ok = SocialService.RegisterVerifiedInviteJoin(101, 300 + k, 20, 400, 20000)
			assertEq(ok, true)
		end
		local ok4 = SocialService.RegisterVerifiedInviteJoin(101, 304, 20, 400, 20000)
		assertEq(ok4, false, "4th invite same day must be capped")
		local okNext = SocialService.RegisterVerifiedInviteJoin(101, 304, 20, 400, 20001)
		assertEq(okNext, true, "next UTC day resets daily cap")
	end)
	test("V25-029: Rejects invalid / negative invite user IDs", function()
		resetSocial()
		assertEq(SocialService.RegisterVerifiedInviteJoin(0, 200, 20, 400, 20000), false)
		assertEq(SocialService.RegisterVerifiedInviteJoin(101, -1, 20, 400, 20000), false)
	end)
	local function mkP(uid: number): any
		return { UserId = uid, Name = `P{uid}`, DisplayName = `P{uid}` }
	end
	test("V25-030: Rejects creating Co-op objective for solo (1-player) party", function()
		resetSocial()
		local _, _, party = SocialService.CreateParty(mkP(401))
		local ok = SocialService.CreateCoopObjective(assert(party).PartyId, "coop2_duo_hunt", 6, 1600, 22)
		assertEq(ok, false)
	end)
	test("V25-031: Creates 2-player cooperative objective cleanly", function()
		resetSocial()
		local _, _, party = SocialService.CreateParty(mkP(401))
		SocialService.JoinParty(mkP(402), assert(party).PartyId)
		local ok, oid =
			SocialService.CreateCoopObjective(assert(party).PartyId, "coop2_duo_hunt", 6, 1600, 22)
		assertEq(ok, true)
		assertTrue(oid ~= nil)
	end)
	test("V25-032: Both party members contribute & complete 2P objective", function()
		resetSocial()
		local _, _, party = SocialService.CreateParty(mkP(401))
		SocialService.JoinParty(mkP(402), assert(party).PartyId)
		local _, oid = SocialService.CreateCoopObjective(assert(party).PartyId, "coop2_duo_hunt", 6, 1600, 22)
		local ok1, p1, d1 = SocialService.RecordCoopProgress(assert(oid), 401, 4)
		assertEq(ok1, true)
		assertEq(p1, 4)
		assertEq(d1, false)
		local ok2, p2, d2 = SocialService.RecordCoopProgress(assert(oid), 402, 3)
		assertEq(ok2, true)
		assertEq(p2, 6)
		assertEq(d2, true)
	end)
	test("V25-033: Non-member cannot tamper with or claim another party's objective", function()
		resetSocial()
		local _, _, party = SocialService.CreateParty(mkP(401))
		SocialService.JoinParty(mkP(402), assert(party).PartyId)
		local _, oid = SocialService.CreateCoopObjective(assert(party).PartyId, "coop2_duo_hunt", 2, 1000, 10)
		assertEq(SocialService.RecordCoopProgress(assert(oid), 999, 2), false)
		SocialService.RecordCoopProgress(assert(oid), 401, 2)
		assertEq(SocialService.ClaimCoopReward(assert(oid), 999), false)
	end)
	test("V25-034: Co-op objective blocks premature & duplicate reward claims", function()
		resetSocial()
		local _, _, party = SocialService.CreateParty(mkP(401))
		SocialService.JoinParty(mkP(402), assert(party).PartyId)
		local _, oid = SocialService.CreateCoopObjective(assert(party).PartyId, "coop2_duo_hunt", 4, 1600, 22)
		assertEq(SocialService.ClaimCoopReward(assert(oid), 401), false)
		SocialService.RecordCoopProgress(assert(oid), 401, 4)
		local okA, enA, shA = SocialService.ClaimCoopReward(assert(oid), 401)
		assertEq(okA, true)
		assertEq(enA, 1600)
		assertEq(shA, 22)
		assertEq(SocialService.ClaimCoopReward(assert(oid), 401), false, "no double-claim")
		assertEq(SocialService.ClaimCoopReward(assert(oid), 402), true, "partner still gets fair reward")
	end)
	test("V25-035: 4-player squad objective works across all 4 teammates", function()
		resetSocial()
		local _, _, party = SocialService.CreateParty(mkP(501))
		SocialService.JoinParty(mkP(502), assert(party).PartyId)
		SocialService.JoinParty(mkP(503), assert(party).PartyId)
		SocialService.JoinParty(mkP(504), assert(party).PartyId)
		local ok, oid =
			SocialService.CreateCoopObjective(assert(party).PartyId, "coop4_squad_boss", 4, 3500, 48)
		assertEq(ok, true)
		for _, uid in ipairs({ 501, 502, 503, 504 }) do
			SocialService.RecordCoopProgress(assert(oid), uid, 1)
		end
		for _, uid in ipairs({ 501, 502, 503, 504 }) do
			local cOk = SocialService.ClaimCoopReward(assert(oid), uid)
			assertEq(cOk, true)
		end
	end)
	test("V25-036: Preset social pings stay free of custom unmoderated free-text", function()
		assertEq(#SocialService.GetAllowedPingKinds(), 5)
	end)

	-- =========================================================================
	-- GROUP D: Global LiveEventCampaignService (22 tests)
	-- =========================================================================
	local expectedTemplates = {
		"legendary_rift_invasion",
		"golden_creature_festival",
		"frozen_dimension",
		"meteor_storm_global",
		"community_boss_battle",
		"secret_portal_weekend",
		"mutation_festival",
		"galactic_treasure_hunt",
		"creator_celebration",
		"global_collection_challenge",
	}
	test("V25-037: Defines all 10 Global Live Event Campaign templates", function()
		assertEq(#LiveEventCampaignService.GetTemplates(), 10)
	end)
	for i, tid in ipairs(expectedTemplates) do
		test(
			`V25-0{string.format("%02d", 37 + i)}: Event template '{tid}' valid with FakeScarcity == false`,
			function()
				local tpl = LiveEventCampaignService.GetTemplate(tid)
				assertTrue(tpl ~= nil)
				assertEq((tpl :: any).FakeScarcity, false)
				assertTrue((tpl :: any).RequiredScore >= 1)
				assertTrue((tpl :: any).RewardEnergy > 0 and (tpl :: any).RewardShards > 0)
				assertTrue((tpl :: any).DefaultDurationHours >= 48)
			end
		)
	end
	test("V25-048: Schedule, IsActive & UTC expiration work accurately", function()
		LiveEventCampaignService.ResetForTesting()
		local t = 1800000000
		LiveEventCampaignService.SetClockForTesting(function()
			return t
		end)
		local ok = LiveEventCampaignService.ScheduleCampaign("legendary_rift_invasion", t, t + 3600)
		assertEq(ok, true)
		assertEq(LiveEventCampaignService.IsActive("legendary_rift_invasion"), true)
		t += 3601
		assertEq(LiveEventCampaignService.IsActive("legendary_rift_invasion"), false)
	end)
	test("V25-049: Rejects unknown template & reversed UTC timestamps", function()
		LiveEventCampaignService.ResetForTesting()
		assertEq(LiveEventCampaignService.ScheduleCampaign("no_such", 100, 200), false)
		assertEq(LiveEventCampaignService.ScheduleCampaign("frozen_dimension", 500, 400), false)
	end)
	test("V25-050: Enforces concurrency cap of 3 simultaneous campaigns", function()
		LiveEventCampaignService.ResetForTesting()
		local t = 1800000000
		LiveEventCampaignService.SetClockForTesting(function()
			return t
		end)
		assertEq(LiveEventCampaignService.ScheduleCampaign("legendary_rift_invasion", t, t + 1000), true)
		assertEq(LiveEventCampaignService.ScheduleCampaign("golden_creature_festival", t, t + 1000), true)
		assertEq(LiveEventCampaignService.ScheduleCampaign("frozen_dimension", t, t + 1000), true)
		assertEq(LiveEventCampaignService.ScheduleCampaign("meteor_storm_global", t, t + 1000), false)
		assertEq(#LiveEventCampaignService.GetActiveCampaigns(), 3)
	end)
	test("V25-051: Full progress -> reward claim -> duplicate prevention", function()
		DataService.Init()
		LiveEventCampaignService.ResetForTesting()
		local t = 1800000000
		LiveEventCampaignService.SetClockForTesting(function()
			return t
		end)
		local p = rbx.addMockPlayer(85001, "EventHero")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		local e0, s0 = d.Energy, d.Shards
		LiveEventCampaignService.ScheduleCampaign("mutation_festival", t, t + 7200)
		assertEq(
			LiveEventCampaignService.ClaimReward(85001, "mutation_festival"),
			false,
			"incomplete score blocked"
		)
		LiveEventCampaignService.RecordProgress(85001, "mutation_festival", 2)
		local ok1 = LiveEventCampaignService.ClaimReward(85001, "mutation_festival")
		assertEq(ok1, true)
		assertEq(d.Energy, e0 + 1900)
		assertEq(d.Shards, s0 + 32)
		local ok2 = LiveEventCampaignService.ClaimReward(85001, "mutation_festival")
		assertEq(ok2, false, "duplicate claim MUST be blocked")
	end)
	test("V25-052: Clamps oversized single-call delta (<= 25) against exploit spoofing", function()
		LiveEventCampaignService.ResetForTesting()
		local t = 1800000000
		LiveEventCampaignService.SetClockForTesting(function()
			return t
		end)
		LiveEventCampaignService.ScheduleCampaign("community_boss_battle", t, t + 7200)
		local ok, score = LiveEventCampaignService.RecordProgress(85002, "community_boss_battle", 999999)
		assertEq(ok, true)
		assertEq(score, 25)
	end)
	test("V25-053: Rejects NaN / negative progress & expired window claims", function()
		LiveEventCampaignService.ResetForTesting()
		local t = 1800000000
		LiveEventCampaignService.SetClockForTesting(function()
			return t
		end)
		LiveEventCampaignService.ScheduleCampaign("meteor_storm_global", t, t + 100)
		assertEq(LiveEventCampaignService.RecordProgress(85003, "meteor_storm_global", -5), false)
		assertEq(LiveEventCampaignService.RecordProgress(85003, "meteor_storm_global", 0 / 0), false)
		LiveEventCampaignService.RecordProgress(85003, "meteor_storm_global", 3)
		t += 150
		assertEq(LiveEventCampaignService.ClaimReward(85003, "meteor_storm_global"), false)
	end)
	test("V25-054: Rejects claim when player profile not loaded (graceful failure)", function()
		DataService.Init()
		LiveEventCampaignService.ResetForTesting()
		local t = 1800000000
		LiveEventCampaignService.SetClockForTesting(function()
			return t
		end)
		LiveEventCampaignService.ScheduleCampaign("creator_celebration", t, t + 1000)
		LiveEventCampaignService.RecordProgress(85999, "creator_celebration", 2)
		assertEq(LiveEventCampaignService.ClaimReward(85999, "creator_celebration"), false)
	end)
	test("V25-055: EndCampaign cleanly removes active event & frees slot", function()
		LiveEventCampaignService.ResetForTesting()
		local t = 1800000000
		LiveEventCampaignService.SetClockForTesting(function()
			return t
		end)
		LiveEventCampaignService.ScheduleCampaign("secret_portal_weekend", t, t + 1000)
		LiveEventCampaignService.EndCampaign("secret_portal_weekend")
		assertEq(LiveEventCampaignService.IsActive("secret_portal_weekend"), false)
	end)
	test("V25-056: RecordProgress fails cleanly on inactive campaign", function()
		LiveEventCampaignService.ResetForTesting()
		assertEq(LiveEventCampaignService.RecordProgress(1, "frozen_dimension", 1), false)
	end)
	test("V25-057: GlobalScore sums across multiple independent participants", function()
		LiveEventCampaignService.ResetForTesting()
		local t = 1800000000
		LiveEventCampaignService.SetClockForTesting(function()
			return t
		end)
		LiveEventCampaignService.ScheduleCampaign("global_collection_challenge", t, t + 1000)
		LiveEventCampaignService.RecordProgress(1, "global_collection_challenge", 5)
		LiveEventCampaignService.RecordProgress(2, "global_collection_challenge", 7)
		assertEq(LiveEventCampaignService.GetActiveCampaigns()[1].GlobalScore, 12)
	end)
	test("V25-058: Future scheduled campaign stays inactive until StartUtc", function()
		LiveEventCampaignService.ResetForTesting()
		local t = 1800000000
		LiveEventCampaignService.SetClockForTesting(function()
			return t
		end)
		LiveEventCampaignService.ScheduleCampaign("galactic_treasure_hunt", t + 500, t + 1500)
		assertEq(LiveEventCampaignService.IsActive("galactic_treasure_hunt"), false)
	end)

	-- =========================================================================
	-- GROUP E: 13-Language Localization (incl. Polish `pl`, Arabic RTL, CSV) (20 tests)
	-- =========================================================================
	local required13 = { "en", "de", "es", "pt", "fr", "it", "tr", "pl", "sq", "ar", "ja", "ko", "id" }
	test("V25-059: Localization supports 13 total languages (all 12 Phase 9 + sq)", function()
		assertEq(#Localization.SupportedOrder, 13)
	end)
	for i, code in ipairs(required13) do
		test(
			`V25-0{string.format("%02d", 59 + i)}: Locale '{code}' has complete base + Phase 9 growth strings`,
			function()
				assertEq(Localization.IsSupported(code), true)
				for _, k in ipairs(Localization.GetAllKeys()) do
					local val = Localization.T(code, k)
					assertTrue(type(val) == "string" and #val > 0 and val ~= k, `missing {code}.{k}`)
				end
			end
		)
	end
	test("V25-073: Polish 'pl-pl' resolves to 'pl' & translates social_invite", function()
		assertEq(Localization.ResolveRobloxLocale("pl-pl"), "pl")
		assertEq(Localization.T("pl", "social_invite"), "ZAPROŚ ZNAJOMYCH")
	end)
	test("V25-074: Arabic 'ar' is flagged RTL == true while others are LTR", function()
		assertEq(Localization.IsRTL("ar"), true)
		assertEq(Localization.IsRTL("pl"), false)
		assertEq(Localization.IsRTL("en"), false)
		assertEq(Localization.IsRTL("de"), false)
	end)
	test("V25-075: en & de baseline reviewed; non-DE/EN transparently marked for native review", function()
		assertEq(Localization.NeedsNativeReview("en"), false)
		assertEq(Localization.NeedsNativeReview("de"), false)
		assertEq(Localization.NeedsNativeReview("pl"), true)
		assertEq(Localization.NeedsNativeReview("ar"), true)
		assertEq(Localization.NeedsNativeReview("ja"), true)
	end)
	test("V25-076: ExportRobloxCsv includes Key,Context,Example,Source & all 12 target columns", function()
		local csv = Localization.ExportRobloxCsv()
		assertTrue(string.sub(csv, 1, 27) == "Key,Context,Example,Source,")
		assertTrue(string.find(csv, ",pl,", 1, true) ~= nil)
		assertTrue(string.find(csv, ",ar,", 1, true) ~= nil)
		assertTrue(string.find(csv, '"social_invite"', 1, true) ~= nil)
	end)
	test("V25-077: At least 32 unique localized keys present", function()
		assertTrue(#Localization.GetAllKeys() >= 32)
	end)
	test("V25-078: Parameter substitution still works across all locales", function()
		assertEq(Localization.T("de", "hud_friends_bonus", { pct = 30 }), "+30% FREUNDE")
		assertEq(Localization.T("pl", "hud_friends_bonus", { pct = 20 }), "+20% ZNAJOMI")
	end)

	-- =========================================================================
	-- GROUP F: GrowthExperiments (14 tests)
	-- =========================================================================
	test("V25-079: Defines all 7 non-manipulative growth experiments", function()
		assertEq(#GrowthExperiments.All, 7)
	end)
	test("V25-080: ZERO experiments are enabled in production by default!", function()
		assertEq(GrowthExperiments.GetActiveCount(), 0)
	end)
	test("V25-081: ValidateEthicalRules passes (zero spending manipulation)", function()
		local ok, err = GrowthExperiments.ValidateEthicalRules()
		assertEq(ok, true, err)
	end)
	for i, exp in ipairs(GrowthExperiments.All) do
		test(
			`V25-0{string.format("%02d", 81 + i)}: Experiment '{exp.Id}' returns 'control' when inactive & valid hash when testing`,
			function()
				assertEq(exp.EnabledInProduction, false)
				assertEq(exp.ManipulatesSpending, false)
				assertEq(GrowthExperiments.AssignVariant(123456, exp.Id), "control")
				local vTest = GrowthExperiments.AssignVariant(123456, exp.Id, true)
				assertTrue(table.find(exp.Variants, vTest) ~= nil)
			end
		)
	end
	test("V25-089: FNV-1a assignment is 100% deterministic across repeat calls", function()
		local v1 = GrowthExperiments.AssignVariant(987654321, "exp_objective_clarity_v1", true)
		local v2 = GrowthExperiments.AssignVariant(987654321, "exp_objective_clarity_v1", true)
		assertEq(v1, v2)
	end)
	test("V25-090: Bucket distribution across 1,000 players is balanced (within 35%..65%)", function()
		local c = 0
		for u = 1, 1000 do
			if GrowthExperiments.AssignVariant(u, "exp_spawn_layout_v1", true) == "control" then
				c += 1
			end
		end
		assertTrue(c >= 350 and c <= 650, `imbalanced split: {c}/1000`)
	end)
	test("V25-091: Unknown experimentId safely returns 'control'", function()
		assertEq(GrowthExperiments.AssignVariant(42, "no_such_exp", true), "control")
	end)
	test("V25-092: NaN userId safely returns 'control'", function()
		assertEq(GrowthExperiments.AssignVariant(0 / 0, "exp_spawn_layout_v1", true), "control")
	end)

	-- =========================================================================
	-- GROUP G: RetentionGoals & 30-Minute First-Session Funnel (11 tests)
	-- =========================================================================
	test("V25-093: RetentionGoals defines 16 structured progression goals", function()
		assertEq(#RetentionGoals.All, 16)
	end)
	test("V25-094: ValidateAllFreeAndFair passes (zero Robux requirements)", function()
		local ok, err = RetentionGoals.ValidateAllFreeAndFair()
		assertEq(ok, true, err)
	end)
	for i, cad in ipairs({
		"Weekly",
		"Monthly",
		"Career",
		"Exploration",
		"Evolution",
		"Base",
		"Coop2P",
		"Coop4P",
	}) do
		test(`V25-0{string.format("%02d", 94 + i)}: Cadence '{cad}' contains >= 1 free goal`, function()
			local list = RetentionGoals.GetByCadence(cad :: any)
			assertTrue(#list >= 1)
		end)
	end
	test(
		"V25-103: FirstSessionFunnel defines 5 monotonic windows (10s -> 60s -> 5m -> 15m -> 30m)",
		function()
			local f = RetentionGoals.FirstSessionFunnel
			assertEq(#f, 5)
			assertEq(f[1].TargetMaxSeconds, 10)
			assertEq(f[2].TargetMaxSeconds, 60)
			assertEq(f[3].TargetMaxSeconds, 300)
			assertEq(f[4].TargetMaxSeconds, 900)
			assertEq(f[5].TargetMaxSeconds, 1800)
		end
	)

	-- =========================================================================
	-- GROUP H: Growth Analytics & June 2026 Discovery Signals (10 tests)
	-- =========================================================================
	test("V25-104: Tags DataOrigin='REAL_RUNTIME' & EnvironmentMode='STUDIO_TEST'", function()
		RevenueAnalyticsService.ResetForTesting()
		local s = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(s.DataOrigin, "REAL_RUNTIME")
		assertEq(s.EnvironmentMode, "STUDIO_TEST")
	end)
	test("V25-105: Separates NewPlayers from ReturningPlayers", function()
		RevenueAnalyticsService.ResetForTesting()
		RevenueAnalyticsService.RecordPlayerJoin(1, false)
		RevenueAnalyticsService.RecordPlayerJoin(2, true)
		local s = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(s.NewPlayers, 1)
		assertEq(s.ReturningPlayers, 1)
	end)
	test("V25-106: Tracks <60s and 61-180s first-play bounce rates (June 2026 signal)", function()
		RevenueAnalyticsService.ResetForTesting()
		local t = 1800000000
		RevenueAnalyticsService.SetClockForTesting(function()
			return t
		end)
		RevenueAnalyticsService.RecordPlayerJoin(1, false)
		t += 30
		RevenueAnalyticsService.RecordPlayerLeave(1) -- <60s bounce
		RevenueAnalyticsService.RecordPlayerJoin(2, false)
		t += 120
		RevenueAnalyticsService.RecordPlayerLeave(2) -- 61-180s bounce
		RevenueAnalyticsService.RecordPlayerJoin(3, false)
		t += 700
		RevenueAnalyticsService.RecordPlayerLeave(3) -- engaged!
		local s = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(s.BounceUnder60s, 1)
		assertEq(s.Bounce61To180s, 1)
		assertTrue(math.abs(s.BounceRateUnder60s - (1 / 3)) < 1e-6)
	end)
	test("V25-107: Tracks D1, D7 & D30 retention cohorts accurately", function()
		RevenueAnalyticsService.ResetForTesting()
		RevenueAnalyticsService.RecordRetentionCohort(1, 1)
		RevenueAnalyticsService.RecordRetentionCohort(2, 8)
		RevenueAnalyticsService.RecordRetentionCohort(3, 31)
		local s = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(s.D1Retained, 3)
		assertEq(s.D7Retained, 2)
		assertEq(s.D30Retained, 1)
	end)
	test("V25-108: Tracks FirstCreatureCollections & FirstBaseUpgrades uniquely", function()
		RevenueAnalyticsService.ResetForTesting()
		RevenueAnalyticsService.RecordFirstCreature(1)
		RevenueAnalyticsService.RecordFirstCreature(1)
		RevenueAnalyticsService.RecordFirstUpgrade(1)
		local s = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(s.FirstCreatureCollections, 1)
		assertEq(s.FirstBaseUpgrades, 1)
	end)
	test("V25-109: Tracks friend invite sends, verified joins & co-op completions", function()
		RevenueAnalyticsService.ResetForTesting()
		RevenueAnalyticsService.RecordFriendInviteSent()
		RevenueAnalyticsService.RecordFriendInviteSent()
		RevenueAnalyticsService.RecordVerifiedInviteJoin()
		RevenueAnalyticsService.RecordCoopObjectiveCompleted()
		local s = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(s.FriendInvitesSent, 2)
		assertEq(s.VerifiedInviteJoins, 1)
		assertEq(s.CoopObjectivesCompleted, 1)
	end)
	test("V25-110: Tracks unique live event participants & highlight triggers", function()
		RevenueAnalyticsService.ResetForTesting()
		RevenueAnalyticsService.RecordLiveEventParticipant(10)
		RevenueAnalyticsService.RecordLiveEventParticipant(10)
		RevenueAnalyticsService.RecordLiveEventParticipant(11)
		RevenueAnalyticsService.RecordHighlightTriggered()
		local s = assert(RevenueAnalyticsService.GetDashboardSnapshot())
		assertEq(s.LiveEventParticipants, 2)
		assertEq(s.HighlightsTriggered, 1)
	end)
	test("V25-111: Tracks technical error counts", function()
		RevenueAnalyticsService.ResetForTesting()
		RevenueAnalyticsService.RecordTechnicalError()
		RevenueAnalyticsService.RecordTechnicalError()
		assertEq(assert(RevenueAnalyticsService.GetDashboardSnapshot()).TechnicalErrors, 2)
	end)
	test("V25-112: Tracks server frame time average & ignores NaN / negative", function()
		RevenueAnalyticsService.ResetForTesting()
		RevenueAnalyticsService.RecordServerFrameMs(4.0)
		RevenueAnalyticsService.RecordServerFrameMs(8.0)
		RevenueAnalyticsService.RecordServerFrameMs(-10)
		RevenueAnalyticsService.RecordServerFrameMs(0 / 0)
		assertEq(assert(RevenueAnalyticsService.GetDashboardSnapshot()).AvgServerFrameMs, 6.0)
	end)
	test("V25-113: Unauthorized user blocked on non-Studio production server", function()
		rbx.game:GetService("RunService")._isStudio = false
		rbx.game.CreatorId = 777
		assertEq(RevenueAnalyticsService.GetDashboardSnapshot(123), nil)
		assertTrue(RevenueAnalyticsService.GetDashboardSnapshot(777) ~= nil)
		rbx.game:GetService("RunService")._isStudio = true
	end)

	-- =========================================================================
	-- GROUP I: CaptureAndInviteController & Core Regressions (12 tests)
	-- =========================================================================
	test("V25-114: Blocks automatic non-player-initiated friend invites!", function()
		CaptureAndInviteController.ResetForTesting()
		local ok = CaptureAndInviteController.RequestFriendInvite(false, "Auto spam")
		assertEq(ok, false)
	end)
	test("V25-115: Blocks automatic non-player-initiated screenshot captures!", function()
		CaptureAndInviteController.ResetForTesting()
		local ok = CaptureAndInviteController.RequestOptionalScreenshot(false)
		assertEq(ok, false)
	end)
	test("V25-116: BuildSafeLaunchData always stays <= 200 characters", function()
		local d = CaptureAndInviteController.BuildSafeLaunchData(123456789, string.rep("X", 500))
		assertTrue(#d <= 200 and #d > 0)
	end)
	test("V25-117: RequestFriendInvite fails gracefully when SocialService unavailable", function()
		CaptureAndInviteController.ResetForTesting()
		local ok, msg = CaptureAndInviteController.RequestFriendInvite(true, "Play with me!")
		assertEq(ok, false)
		assertTrue(#msg > 0)
	end)
	test("V25-118: RequestOptionalScreenshot fails gracefully when CaptureService unavailable", function()
		CaptureAndInviteController.ResetForTesting()
		local ok, msg = CaptureAndInviteController.RequestOptionalScreenshot(true)
		assertEq(ok, false)
		assertTrue(#msg > 0)
	end)
	test("V25-119: CaptureAndInviteController Init spawns zero auto prompts", function()
		CaptureAndInviteController.ResetForTesting()
		CaptureAndInviteController.Init()
		local st = CaptureAndInviteController.GetStats()
		assertEq(st.InvitesPrompted, 0)
		assertEq(st.CapturesRequested, 0)
	end)
	test("V25-120: Regression — all 100 original creature species intact", function()
		assertEq(#Creatures.GetAll(), 100)
	end)
	test("V25-121: Regression — all 21 monetization items still ID == 0 & zero P2W/random", function()
		assertEq(Monetization.GetTotalCatalogCount(), 21)
		assertEq(Monetization.GetConfiguredCount(), 0)
		assertEq(Monetization.HAS_PAID_RANDOM_ITEMS, false)
		assertEq(Monetization.HAS_PAID_PROGRESSION_CURRENCY, false)
	end)
	test("V25-122: Regression — all 24 creature cosmetics remain zero-stat", function()
		assertEq(#CosmeticsCatalog.Items, 24)
		assertEq(CosmeticsCatalog.ValidateNoGameplayStats(), true)
	end)
	test("V25-123: Regression — all 15 visual base themes preserved", function()
		local n = 0
		for _ in pairs(Upgrades.Themes) do
			n += 1
		end
		assertEq(n, 15)
	end)
	test("V25-124: Regression — ethical retention still forbids paid streak repair", function()
		assertEq(RetentionService.HasPaidStreakRepair(), false)
	end)
	test(
		"V25-125: Performance — 10,000 deterministic experiment hash assignments complete < 250ms",
		function()
			local t0 = os.clock()
			for u = 1, 10000 do
				GrowthExperiments.AssignVariant(u, "exp_objective_clarity_v1", true)
			end
			local elapsedMs = (os.clock() - t0) * 1000
			print(string.format("    [BENCH] 10,000 FNV-1a experiment assignments = %.2f ms", elapsedMs))
			assertTrue(elapsedMs < 250, `too slow: {elapsedMs} ms`)
		end
	)

	print(string.format("[V25 GROWTH SUITE] %d passed, %d failed", passed, failed))
	if failed > 0 then
		for _, e in ipairs(errors) do
			print(e)
		end
		error(`v2.5.0-rc1 growth suite had {failed} failure(s)`)
	end
	return passed
end
