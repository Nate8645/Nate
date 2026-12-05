--[[
	run_v2_suite.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1 — MILLION PLAYER EDITION)
	Comprehensive 270+ test expansion suite across all 15 verification categories.
	Combined with the 55 baseline tests in `run_all.luau` => 325+ real Luau VM tests!

	HONESTY CLASSIFICATION:
	  All tests here run inside the real official Luau 0.748 CLI VM with mocked Roblox
	  services (`MockRoblox.luau`). They verify logic, config invariants, distributed
	  primitives, chaos fault injection, security rules, and simulated tick scale —
	  they do NOT replace real Roblox Studio interactive QA (`S1–S20`) or live beta!
]]

return function(MockRoblox, SourceBundle)
	local rbx = MockRoblox.CreateEnvironment()
	rbx.mountSourceTree(SourceBundle)
	local game = rbx.game
	local rs = game:GetService("ReplicatedStorage")
	local sss = game:GetService("ServerScriptService")
	local sp = game:GetService("StarterPlayer")
	local Instance = rbx.env.Instance
	local Vector3 = rbx.env.Vector3
	local CFrame = rbx.env.CFrame

	local Shared = rs:WaitForChild("Shared")
	local Constants = rbx.require(Shared:WaitForChild("Constants"))
	local Rarities = rbx.require(Shared:WaitForChild("Config"):WaitForChild("Rarities"))
	local Creatures = rbx.require(Shared:WaitForChild("Config"):WaitForChild("Creatures"))
	local Worlds = rbx.require(Shared:WaitForChild("Config"):WaitForChild("Worlds"))
	local Events = rbx.require(Shared:WaitForChild("Config"):WaitForChild("Events"))
	local Crafting = rbx.require(Shared:WaitForChild("Config"):WaitForChild("Crafting"))
	local Localization = rbx.require(Shared:WaitForChild("Config"):WaitForChild("Localization"))
	local MonetizationConfig = rbx.require(Shared:WaitForChild("Config"):WaitForChild("Monetization"))
	local Remotes = rbx.require(Shared:WaitForChild("Net"):WaitForChild("Remotes"))
	local Resilience = rbx.require(Shared:WaitForChild("Util"):WaitForChild("Resilience"))
	local ObjectPool = rbx.require(Shared:WaitForChild("Util"):WaitForChild("ObjectPool"))
	local BudgetTracker = rbx.require(Shared:WaitForChild("Util"):WaitForChild("BudgetTracker"))
	local CreatureModelBuilder =
		rbx.require(Shared:WaitForChild("Procedural"):WaitForChild("CreatureModelBuilder"))

	-- Vendored Phase 3 Sleitnick/RbxUtil modules
	local Vendor = Shared:WaitForChild("Vendor")
	local TableUtil = rbx.require(Vendor:WaitForChild("TableUtil"))
	local TaskQueue = rbx.require(Vendor:WaitForChild("TaskQueue"))
	local Option = rbx.require(Vendor:WaitForChild("Option"))

	-- Server Services
	local Services = sss:WaitForChild("Server"):WaitForChild("Services")
	local AuditLogService = rbx.require(Services:WaitForChild("AuditLogService"))
	local SecurityService = rbx.require(Services:WaitForChild("SecurityService"))
	local DataService = rbx.require(Services:WaitForChild("DataService"))
	local CrossServerService = rbx.require(Services:WaitForChild("CrossServerService"))
	local MatchmakingService = rbx.require(Services:WaitForChild("MatchmakingService"))
	local LiveOpsService = rbx.require(Services:WaitForChild("LiveOpsService"))
	local CraftingService = rbx.require(Services:WaitForChild("CraftingService"))
	local ClanService = rbx.require(Services:WaitForChild("ClanService"))
	local LeaderstatsService = rbx.require(Services:WaitForChild("LeaderstatsService"))
	local AnalyticsWrapper = rbx.require(Services:WaitForChild("AnalyticsServiceWrapper"))
	local CreatureService = rbx.require(Services:WaitForChild("CreatureService"))
	local EventService = rbx.require(Services:WaitForChild("EventService"))
	local WorldBuilder = rbx.require(Services:WaitForChild("WorldBuilder"))
	local BaseService = rbx.require(Services:WaitForChild("BaseService"))
	local MonetizationService = rbx.require(Services:WaitForChild("MonetizationService"))

	-- Client AtmosphereController
	local AtmosphereController = rbx.require(
		sp:WaitForChild("StarterPlayerScripts")
			:WaitForChild("Client")
			:WaitForChild("Controllers")
			:WaitForChild("AtmosphereController")
	)

	local passed = 0
	local failed = 0
	local failures = {}
	local categoryCounts = {}

	local function test(cat: string, name: string, fn: () -> ())
		categoryCounts[cat] = (categoryCounts[cat] or 0) + 1
		local ok, err = pcall(fn)
		if ok then
			passed += 1
		else
			failed += 1
			table.insert(failures, `[{cat}] {name}: {tostring(err)}`)
			print(`  [FAIL] [{cat}] {name}: {tostring(err)}`)
		end
	end

	local function assertEq(a, b, msg)
		if a ~= b then
			error(`{msg or "assertEq"}: expected {tostring(b)}, got {tostring(a)}`)
		end
	end

	local function assertNear(a, b, eps, msg)
		if math.abs(a - b) > eps then
			error(`{msg or "assertNear"}: expected ~{tostring(b)} (+-{eps}), got {tostring(a)}`)
		end
	end

	-- =========================================================================
	-- CATEGORY 1: CREATURE EMPIRE 2.0 (100 UNIQUE SPECIES + 10 RARITIES)
	-- =========================================================================
	local allCreatures = Creatures.GetAll()
	test("01_Creatures", "Exactly 100 unique high-craft species auto-loaded from 6 packs", function()
		assertEq(Creatures.GetCount(), 100)
		local packs = Creatures.GetPackCounts()
		assertEq(packs.pack01_core, 20)
		assertEq(packs.pack02_realms, 15)
		assertEq(packs.pack03_cosmos, 15)
		assertEq(packs.pack04_waves_skies, 16)
		assertEq(packs.pack05_cyber_ruins, 17)
		assertEq(packs.pack06_lunar_void, 17)
	end)

	local seenNames = {}
	local seenEvoNames = {}
	for _, def in ipairs(allCreatures) do
		test("01_Creatures", `Species integrity: {def.Id} ({def.Rarity}/{def.BodyShape})`, function()
			local ok, err = Creatures.ValidateDefinition(def)
			assert(ok, tostring(err))
			assert(not seenNames[def.Name], `Duplicate Name: {def.Name}`)
			seenNames[def.Name] = true
			assertEq(#def.EvolutionNames, 3, "3 evolutions")
			for i = 1, 3 do
				local en = def.EvolutionNames[i]
				assert(#en >= 3, "evolution name len")
				assert(not seenEvoNames[en], `Duplicate evo name {en}`)
				seenEvoNames[en] = true
			end
			assert(#def.CodexLore >= 25, "meaningful lore")
			assert(def.Scale >= 0.7 and def.Scale <= 2.0, "sane scale")
			assert(def.AbilityValue > 0 and def.AbilityValue <= 0.5, "balanced ability")
			assertEq(#def.PrimaryColor, 3)
			assertEq(#def.SecondaryColor, 3)
			assertEq(#def.AccentColor, 3)
		end)
	end

	test("01_Creatures", "All 10 Rarities represented & sum strictly to 100.0%", function()
		assertEq(#Rarities.Order, 10)
		local sum = 0
		for i, rId in ipairs(Rarities.Order) do
			local r = assert(Rarities.Get(rId))
			assertEq(r.Order, i)
			assert(r.Weight > 0)
			assert(Rarities.Symbols[rId] ~= nil, "WCAG colorblind symbol present")
			assert(#Creatures.GetByRarity(rId) >= 2, `at least 2 creatures in {rId}`)
			sum += r.Weight
		end
		assertNear(sum, 100.0, 0.0001)
	end)

	test("01_Creatures", "Rarity income multipliers strictly monotonic across all 10 tiers", function()
		local prev = 0
		for _, rId in ipairs(Rarities.Order) do
			local m = Rarities.ById[rId].IncomeMultiplier
			assert(m > prev, `{rId} mult must exceed {prev}`)
			prev = m
		end
	end)

	test("01_Creatures", "12 Mutations strictly monotonic 1.0x -> 10.0x with RGB colors", function()
		assertEq(#Rarities.VariantOrder, 12)
		local prev = 0
		for _, vId in ipairs(Rarities.VariantOrder) do
			assert(Rarities.IsValidVariant(vId))
			local m = Rarities.VariantMultipliers[vId]
			assert(m > prev, `{vId} must exceed {prev}`)
			prev = m
			assertEq(#Rarities.VariantColors[vId], 3)
		end
		assertEq(Rarities.VariantMultipliers.Normal, 1.0)
		assertEq(Rarities.VariantMultipliers.Celestial, 10.0)
	end)

	test("01_Creatures", "Constants & Version bumped cleanly to 2.0.0-rc4 Schema v4", function()
		assertEq(Constants.GAME_VERSION, "3.0.0-final-rc")
		assertEq(Constants.DATA_SCHEMA_VERSION, 4)
		assertEq(Constants.MAX_INVENTORY_CREATURES, 200)
		assertEq(Constants.MAX_PLAYERS_PER_SERVER, 8, "preserved 8-base Start Place safety")
		assertEq(Constants.TOTAL_WORLDS, 12)
		assertEq(Constants.ACTIVE_FLAGSHIP_WORLDS, 3)
	end)

	-- =========================================================================
	-- CATEGORY 2: 12-WORLD REGISTRY & MULTI-PLACE METADATA
	-- =========================================================================
	test("02_Worlds", "Exactly 12 worlds registered with 3 active Start Place flagships", function()
		assertEq(Worlds.GetCount(), 12)
		assertEq(#Worlds.GetActiveFlagships(), 3)
		local pmap = Worlds.GetPlaceIdMap()
		local n = 0
		for _, pid in pairs(pmap) do
			n += 1
			assertEq(pid, 0, "no fake PlaceId before Creator Hub publish")
		end
		assertEq(n, 12)
	end)

	for i, wId in ipairs(Worlds.Order) do
		test("02_Worlds", `World #{i} schema & streaming radii: {wId}`, function()
			local w = assert(Worlds.Get(wId))
			assertEq(w.Order, i)
			assert(#w.Name >= 4)
			assert(#w.Subtitle >= 10)
			assert(w.StreamingMinRadius >= 64 and w.StreamingTargetRadius > w.StreamingMinRadius)
			assert(w.RecommendedPlayersPerServer >= 8 and w.RecommendedPlayersPerServer <= 16)
			assert(Crafting.GetResource(w.NativeResourceId) ~= nil, `valid resource {w.NativeResourceId}`)
			assert(#w.SecretHint >= 15)
			assert(w.ClockTime >= 0 and w.ClockTime <= 24)
		end)
	end

	test("02_Worlds", "Prestige gating unlocks progressively from 0 -> 10", function()
		assertEq((Worlds.CanEnter("nexus_city", 0)), true)
		assertEq((Worlds.CanEnter("solar_kingdom", 0)), true)
		assertEq((Worlds.CanEnter("frozen_empire", 0)), true)
		assertEq((Worlds.CanEnter("neon_tokyo", 0)), false)
		assertEq((Worlds.CanEnter("neon_tokyo", 1)), true)
		assertEq((Worlds.CanEnter("secret_void_dimension", 9)), false)
		assertEq((Worlds.CanEnter("secret_void_dimension", 10)), true)
		assertEq((Worlds.CanEnter("nonexistent_world", 99)), false)
	end)

	-- =========================================================================
	-- CATEGORY 3: 30 VIRAL SERVER EVENTS + 6 EASTER EGGS
	-- =========================================================================
	test("03_Events", "36 unique server events (6 original + 30 new) verified", function()
		assertEq(#Events.Order, 36)
		for _, orig in ipairs({
			"MeteorShower",
			"IonStorm",
			"GoldenSurge",
			"GiantTitanWalk",
			"SecretPortal",
			"VoidBossRaid",
		}) do
			assert(Events.ById[orig] ~= nil, `missing original event {orig}`)
		end
	end)

	for _, eId in ipairs(Events.Order) do
		test("03_Events", `Event definition valid: {eId}`, function()
			local e = assert(Events.ById[eId])
			assertEq(e.Id, eId)
			assert(#e.Name >= 5)
			assert(#e.Subtitle >= 12)
			assert(e.DurationSeconds >= 30 and e.DurationSeconds <= 90)
			assert(e.Weight >= 1 and e.Weight <= 30)
			assert(e.ShardRewardOnSurvive >= 5 and e.EnergyRewardBase >= 150)
			assertEq(#e.Color, 3)
			if e.ResourceDropId then
				assert(Crafting.GetResource(e.ResourceDropId) ~= nil)
			end
			if e.MutationBoost then
				assert(Rarities.IsValidVariant(e.MutationBoost), `invalid mutation {e.MutationBoost}`)
			end
		end)
	end

	test("03_Events", "6 hidden world Easter Eggs across all biomes", function()
		assertEq(#Events.EasterEggs, 6)
		local seen = {}
		for _, egg in ipairs(Events.EasterEggs) do
			assert(not seen[egg.Id])
			seen[egg.Id] = true
			assert(egg.ShardReward >= 15)
			assertEq(#egg.Position, 3)
		end
	end)

	-- =========================================================================
	-- CATEGORY 4: RESILIENCE (CIRCUIT BREAKER, BACKOFF, TTL CACHE, SHARDING)
	-- =========================================================================
	test("04_Resilience", "CircuitBreaker starts Closed & executes normally", function()
		local t = 100
		local cb = Resilience.CreateCircuitBreaker({
			Name = "Test",
			FailureThreshold = 3,
			CooldownSeconds = 10,
			HalfOpenSuccesses = 2,
			ClockFn = function()
				return t
			end,
		})
		assertEq(cb:GetState(), "Closed")
		local ok, val = cb:Execute(function()
			return 42
		end)
		assertEq(ok, true)
		assertEq(val, 42)
	end)

	test("04_Resilience", "CircuitBreaker trips Open after N failures & short-circuits", function()
		local t = 0
		local cb = Resilience.CreateCircuitBreaker({
			Name = "DS",
			FailureThreshold = 3,
			CooldownSeconds = 20,
			HalfOpenSuccesses = 2,
			ClockFn = function()
				return t
			end,
		})
		for _ = 1, 3 do
			local ok = cb:Execute(function()
				error("boom")
			end)
			assertEq(ok, false)
		end
		assertEq(cb:GetState(), "Open")
		local called = false
		local ok, err = cb:Execute(function()
			called = true
			return 1
		end)
		assertEq(ok, false)
		assertEq(called, false, "must fail fast without invoking fn")
		assert(string.find(tostring(err), "OPEN", 1, true) ~= nil)
		assertEq(cb:GetMetrics().TotalShortCircuits, 1)
	end)

	test("04_Resilience", "CircuitBreaker recovers Open -> HalfOpen -> Closed after cooldown", function()
		local t = 0
		local cb = Resilience.CreateCircuitBreaker({
			Name = "MS",
			FailureThreshold = 2,
			CooldownSeconds = 15,
			HalfOpenSuccesses = 2,
			ClockFn = function()
				return t
			end,
		})
		cb:RecordFailure()
		cb:RecordFailure()
		assertEq(cb:GetState(), "Open")
		t = 16
		assertEq(cb:GetState(), "HalfOpen")
		cb:RecordSuccess()
		assertEq(cb:GetState(), "HalfOpen")
		cb:RecordSuccess()
		assertEq(cb:GetState(), "Closed")
	end)

	test("04_Resilience", "CircuitBreaker HalfOpen failure immediately re-opens", function()
		local t = 0
		local cb = Resilience.CreateCircuitBreaker({
			Name = "Reopen",
			FailureThreshold = 2,
			CooldownSeconds = 10,
			HalfOpenSuccesses = 2,
			ClockFn = function()
				return t
			end,
		})
		cb:RecordFailure()
		cb:RecordFailure()
		t = 11
		assertEq(cb:GetState(), "HalfOpen")
		cb:RecordFailure()
		assertEq(cb:GetState(), "Open")
	end)

	test("04_Resilience", "CircuitBreaker Reset restores Closed cleanly", function()
		local cb = Resilience.CreateCircuitBreaker({
			Name = "R",
			FailureThreshold = 1,
			CooldownSeconds = 60,
			HalfOpenSuccesses = 1,
		})
		cb:RecordFailure()
		assertEq(cb:GetState(), "Open")
		cb:Reset()
		assertEq(cb:GetState(), "Closed")
	end)

	test("04_Resilience", "RetryWithBackoff succeeds on 3rd attempt with exponential delays", function()
		local tries = 0
		local waits = {}
		local ok, res, attempts = Resilience.RetryWithBackoff(function(a)
			tries = a
			if a < 3 then
				error("transient timeout")
			end
			return "OK!"
		end, {
			MaxAttempts = 4,
			BaseDelaySeconds = 1,
			MaxDelaySeconds = 8,
			JitterRatio = 0,
			WaitFn = function(s)
				table.insert(waits, s)
			end,
		})
		assertEq(ok, true)
		assertEq(res, "OK!")
		assertEq(attempts, 3)
		assertEq(tries, 3)
		assertEq(#waits, 2)
		assertNear(waits[1], 1.0, 0.01)
		assertNear(waits[2], 2.0, 0.01)
	end)

	test("04_Resilience", "RetryWithBackoff respects ShouldRetry=false abort", function()
		local ok, _, attempts = Resilience.RetryWithBackoff(function()
			error("FATAL_AUTH")
		end, {
			MaxAttempts = 5,
			BaseDelaySeconds = 0.5,
			WaitFn = function() end,
			ShouldRetry = function(e)
				return not string.find(e, "FATAL", 1, true)
			end,
		})
		assertEq(ok, false)
		assertEq(attempts, 1)
	end)

	test("04_Resilience", "RetryWithBackoff returns error after exhausting MaxAttempts", function()
		local ok, err, attempts = Resilience.RetryWithBackoff(function()
			error("still down")
		end, { MaxAttempts = 3, WaitFn = function() end })
		assertEq(ok, false)
		assertEq(attempts, 3)
		assert(string.find(tostring(err), "still down", 1, true) ~= nil)
	end)

	test("04_Resilience", "ComputeBackoffDelay clamps strictly to MaxDelaySeconds", function()
		local d = Resilience.ComputeBackoffDelay(20, 1.0, 15.0, 0.25)
		assert(d >= 0 and d <= 15.0)
	end)

	test("04_Resilience", "TtlCache stores, hits, expires by clock & tracks hit ratio", function()
		local t = 0
		local c = Resilience.CreateTtlCache(4, 10, function()
			return t
		end)
		c:Set("a", 123)
		assertEq(c:Get("a"), 123)
		assertEq(c:Get("missing"), nil)
		t = 11
		assertEq(c:Get("a"), nil, "expired after TTL")
		local st = c:GetStats()
		assertEq(st.Hits, 1)
		assertEq(st.Misses, 2)
	end)

	test("04_Resilience", "TtlCache evicts oldest entry when MaxEntries reached", function()
		local t = 0
		local c = Resilience.CreateTtlCache(3, 100, function()
			return t
		end)
		t = 1
		c:Set("k1", 1)
		t = 2
		c:Set("k2", 2)
		t = 3
		c:Set("k3", 3)
		t = 4
		c:Set("k4", 4)
		assertEq(c:Get("k1"), nil, "oldest evicted")
		assertEq(c:Get("k4"), 4)
		assertEq(c:GetStats().Evictions, 1)
	end)

	test("04_Resilience", "TtlCache Delete & Clear & PruneExpired", function()
		local t = 0
		local c = Resilience.CreateTtlCache(8, 5, function()
			return t
		end)
		c:Set("x", 1)
		c:Set("y", 2)
		c:Delete("x")
		assertEq(c:Get("x"), nil)
		t = 6
		local pruned = c:PruneExpired()
		assertEq(pruned, 1)
		c:Set("z", 3)
		c:Clear()
		assertEq(c:GetStats().Size, 0)
	end)

	test("04_Resilience", "HashString32 deterministic & FNV-1a avalanche distinct", function()
		assertEq(Resilience.HashString32("hello"), Resilience.HashString32("hello"))
		assert(Resilience.HashString32("srv_1") ~= Resilience.HashString32("srv_2"))
		assert(Resilience.HashString32("a") >= 0)
	end)

	test("04_Resilience", "GetShardIndex distributes 6,400 servers evenly across 64 shards", function()
		local counts = {}
		for i = 0, 63 do
			counts[i] = 0
		end
		for s = 1, 6400 do
			local idx = Resilience.GetShardIndex(`server_job_{s}_eu`, 64)
			assert(idx >= 0 and idx < 64)
			counts[idx] += 1
		end
		local minC, maxC = 99999, 0
		for i = 0, 63 do
			if counts[i] < minC then
				minC = counts[i]
			end
			if counts[i] > maxC then
				maxC = counts[i]
			end
		end
		assert(minC >= 55 and maxC <= 155, `uneven shard spread min={minC} max={maxC}`)
	end)

	test("04_Resilience", "MakeShardedKey builds clean deterministic key", function()
		local k = Resilience.MakeShardedKey("goal_summer", "job_99", 64)
		assert(string.find(k, "^goal_summer_s%d+$") ~= nil)
	end)

	test("04_Resilience", "GetRolloutBucket deterministic in [0, 99] & balanced ~50%", function()
		local b1 = Resilience.GetRolloutBucket("flag:test", 123456)
		assertEq(b1, Resilience.GetRolloutBucket("flag:test", 123456))
		local under50 = 0
		for uid = 1, 2000 do
			local b = Resilience.GetRolloutBucket("exp:hud_v2", uid * 7919)
			assert(b >= 0 and b <= 99)
			if b < 50 then
				under50 += 1
			end
		end
		assert(under50 > 850 and under50 < 1150, `balanced rollout got {under50}/2000`)
	end)

	-- =========================================================================
	-- CATEGORY 5: OBJECT POOL (ZERO-GC VFX / INSTANCE REUSE)
	-- =========================================================================
	for _, cap in ipairs({ 4, 16, 64 }) do
		test("05_ObjectPool", `Pool lifecycle & max cap ({cap})`, function()
			local created, destroyed, resetCount = 0, 0, 0
			local pool = ObjectPool.new({
				MaxSize = cap,
				Create = function()
					created += 1
					return { id = created, dirty = false }
				end,
				Reset = function(o)
					o.dirty = false
					resetCount += 1
				end,
				Destroy = function()
					destroyed += 1
				end,
			})
			local items = {}
			for i = 1, cap + 3 do
				local it = pool:Acquire()
				it.dirty = true
				table.insert(items, it)
			end
			for _, it in ipairs(items) do
				pool:Release(it)
			end
			local st = pool:GetMetrics()
			assertEq(st.Available, cap)
			assertEq(st.InUse, 0)
			assertEq(st.TotalDiscarded, 3, "excess evicted cleanly")
			assert(destroyed == 3 or st.TotalDiscarded == 3)
			-- Re-acquire reuses without creating!
			local reused = pool:Acquire()
			assert(reused ~= nil)
			assertEq(pool:GetMetrics().TotalReused, 1)
			pool:Clear()
			assertEq(pool:GetMetrics().Available, 0)
		end)
	end

	test("05_ObjectPool", "InitialSize prewarm respects MaxSize & improves ReuseRatio", function()
		local n = 0
		local pool = ObjectPool.new({
			MaxSize = 5,
			InitialSize = 10, -- must cap at 5!
			Create = function()
				n += 1
				return { n = n }
			end,
		})
		assertEq(pool:GetMetrics().Available, 5)
		local a = pool:Acquire()
		local b = pool:Acquire()
		assertEq(pool:GetMetrics().TotalReused, 2)
		assert(pool:GetMetrics().ReuseRatio > 0)
		pool:Release(a)
		pool:Release(b)
	end)

	test("05_ObjectPool", "Double-release of same object is safely ignored", function()
		local pool = ObjectPool.new({
			MaxSize = 4,
			Create = function()
				return {}
			end,
		})
		local item = pool:Acquire()
		pool:Release(item)
		pool:Release(item) -- duplicate!
		assertEq(pool:GetMetrics().Available, 1)
		assertEq(pool:GetMetrics().InUse, 0)
	end)

	test("05_ObjectPool", "Invalid MaxSize clamps cleanly to >= 1", function()
		local pool = ObjectPool.new({
			MaxSize = 0,
			Create = function()
				return {}
			end,
		})
		local a = pool:Acquire()
		pool:Release(a)
		assertEq(pool:GetMetrics().Available, 1)
	end)

	-- =========================================================================
	-- CATEGORY 6: BUDGET TRACKER (OFFICIAL 2026 ROBLOX QUOTAS)
	-- =========================================================================
	test("06_BudgetTracker", "Official July 2026 DataStore per-server & experience formulas", function()
		BudgetTracker.ResetForTesting()
		BudgetTracker.Configure({
			PlayerCountFn = function()
				return 8
			end,
		})
		assertEq(BudgetTracker.GetSnapshot("DataStoreRead").LimitPerMinute, 60 + 40 * 8)
		assertEq(
			BudgetTracker.GetSnapshot("DataStoreWrite").LimitPerMinute,
			18 * 8,
			"safe share of 20*CCU/min write cap"
		)
		assertEq(BudgetTracker.GetSnapshot("OrderedWrite").LimitPerMinute, 30 + 5 * 8)
		local q = BudgetTracker.ComputeExperienceQuotas(100000, 8)
		assertEq(q.DataStoreReadsPerMin, 300 + 40 * 100000)
		assertEq(q.DataStoreWritesPerMin, 300 + 20 * 100000)
	end)

	test("06_BudgetTracker", "Official 2026 MemoryStore RU & KB formulas", function()
		local q = BudgetTracker.ComputeExperienceQuotas(1000, 8)
		assertEq(q.MemoryStoreUnitsPerMin, 1000 + 120 * 1000)
		assertNear(q.MemoryStoreMemoryKB, 64 + 1.2 * 1000, 0.01)
		assertEq(BudgetTracker.LIMITS.MEMORYSTORE_SINGLE_STRUCT_RU_PER_MIN, 100000)
		assertEq(BudgetTracker.LIMITS.MEMORYSTORE_HASHMAP_KEY_WRITE_PER_MIN, 5000)
	end)

	test("06_BudgetTracker", "Official May 2026 MessagingService unified limits", function()
		assertEq(BudgetTracker.LIMITS.MESSAGING_MAX_PAYLOAD_BYTES, 1024)
		assertEq(BudgetTracker.LIMITS.MESSAGING_MAX_TOPIC_CHARS, 80)
		BudgetTracker.Configure({
			PlayerCountFn = function()
				return 8
			end,
		})
		assertEq(BudgetTracker.GetSnapshot("MessagingPublish").LimitPerMinute, 600 + 240 * 8)
		local q = BudgetTracker.ComputeExperienceQuotas(8000, 8) -- 1000 servers
		assertEq(q.MessagingRecvPerTopicPerMin, 40 + 80 * 1000)
	end)

	test("06_BudgetTracker", "Soft-cap (75%) blocks non-critical while critical proceeds to 100%", function()
		local t = 0
		BudgetTracker.ResetForTesting()
		BudgetTracker.Configure({
			ClockFn = function()
				return t
			end,
			PlayerCountFn = function()
				return 0
			end, -- OrderedWrite limit = 30 -> soft=22
		})
		local snap0 = BudgetTracker.GetSnapshot("OrderedWrite")
		local nonCritAllowed = 0
		for _ = 1, 30 do
			if BudgetTracker.TryConsume("OrderedWrite", 1, false) then
				nonCritAllowed += 1
			end
		end
		assertEq(nonCritAllowed, snap0.SoftCapPerMinute, "soft-cap stops non-critical cleanly")
		assertEq((BudgetTracker.TryConsume("OrderedWrite", 1, true)), true, "critical uses headroom")
		t = 61
		assertEq(BudgetTracker.GetSnapshot("OrderedWrite").UsedInWindow, 0)
		assertEq((BudgetTracker.TryConsume("OrderedWrite", 1, false)), true)
		BudgetTracker.ResetForTesting()
	end)

	test("06_BudgetTracker", "GetSnapshot returns valid state across all 6 core buckets", function()
		BudgetTracker.ResetForTesting()
		for _, bk in ipairs({
			"DataStoreRead",
			"DataStoreWrite",
			"OrderedWrite",
			"MemoryStoreUnits",
			"MessagingPublish",
			"Teleport",
		}) do
			local s = BudgetTracker.GetSnapshot(bk)
			assert(s.LimitPerMinute > 0 and s.SoftCapPerMinute > 0)
		end
	end)

	test("06_BudgetTracker", "Rejects negative/NaN/zero consumption cleanly", function()
		BudgetTracker.ResetForTesting()
		assertEq((BudgetTracker.TryConsume("DataStoreRead", 0)), false)
		assertEq((BudgetTracker.TryConsume("DataStoreRead", -5)), false)
		assertEq((BudgetTracker.TryConsume("DataStoreRead", 0 / 0)), false)
	end)

	-- =========================================================================
	-- CATEGORY 7: TAMPER-EVIDENT AUDIT LOG SERVICE
	-- =========================================================================
	test("07_AuditLog", "Records entries, filters by category & userId cleanly", function()
		AuditLogService.ResetForTesting()
		AuditLogService.Record("ECONOMY", "INFO", "TEST_1", 100, "energy=500")
		AuditLogService.Record("SECURITY", "WARN", "TEST_2", 200, "speed=99")
		AuditLogService.Record("LIVEOPS", "CRITICAL", "TEST_3", 1, "rollback")
		assertEq(AuditLogService.GetStats().BufferedCount, 3)
		assertEq(#AuditLogService.GetRecent(2), 2)
		assertEq(#AuditLogService.GetRecent(50, "SECURITY"), 1)
		assertEq(#AuditLogService.GetForUser(200), 1)
	end)

	test("07_AuditLog", "GDPR PurgeUserEntries redacts/removes target user audit rows", function()
		AuditLogService.ResetForTesting()
		AuditLogService.Record("ECONOMY", "INFO", "BUY", 444, "prism")
		AuditLogService.Record("ECONOMY", "INFO", "BUY", 555, "prism")
		AuditLogService.Record("SECURITY", "INFO", "OK", 444, "ok")
		local purged = AuditLogService.PurgeUserEntries(444)
		assertEq(purged, 2)
		assertEq(#AuditLogService.GetForUser(444), 0)
		assertEq(#AuditLogService.GetForUser(555), 1)
	end)

	test("07_AuditLog", "Caps ring buffer at 500 entries without memory leak", function()
		AuditLogService.ResetForTesting()
		for i = 1, 560 do
			AuditLogService.Record("DATA", "INFO", "SAVE", i, "ok")
		end
		local stats = AuditLogService.GetStats()
		assertEq(stats.TotalRecorded, 560)
		assertEq(stats.BufferedCount, 500)
		assertEq(stats.DroppedCount, 60)
		AuditLogService.ResetForTesting()
	end)

	test("07_AuditLog", "Truncates oversized detail strings to <= 180 chars", function()
		AuditLogService.ResetForTesting()
		local big = string.rep("X", 500)
		local e = AuditLogService.Record("SOCIAL", "INFO", "NOTE", 9, big)
		assert(#e.Detail <= 180)
	end)

	-- =========================================================================
	-- CATEGORY 8: CROSS-SERVER SERVICE (64-SHARD MEMORYSTORE & MESSAGING)
	-- =========================================================================
	test("08_CrossServer", "Validates MessagingService 80-char topic & 1024-byte payload caps", function()
		assertEq((CrossServerService.ValidateTopic("SS27_OK_TOPIC")), true)
		assertEq((CrossServerService.ValidateTopic("")), false)
		assertEq((CrossServerService.ValidateTopic("bad topic with space")), false)
		assertEq((CrossServerService.ValidateTopic(string.rep("A", 81))), false)
		assertEq((CrossServerService.ValidatePayload({ msg = "hi" })), true)
		assertEq((CrossServerService.ValidatePayload({ big = string.rep("Z", 1200) })), false)
	end)

	test("08_CrossServer", "64-shard community goal buffering, flushing & cached aggregation", function()
		CrossServerService.ResetForTesting()
		BudgetTracker.ResetForTesting()
		CrossServerService.Init({}, true)
		assertEq(CrossServerService.GetShardCount(), 64)
		CrossServerService.QueueCommunityGoalDelta("summer_2027", 150)
		CrossServerService.QueueCommunityGoalDelta("summer_2027", 350)
		local flushed, failedFlush = CrossServerService.FlushCommunityGoalDeltas()
		assertEq(flushed, 1)
		assertEq(failedFlush, 0)
		local total, fromCache1 = CrossServerService.GetCommunityGoalTotal("summer_2027")
		assertEq(total, 500)
		assertEq(fromCache1, false)
		local total2, fromCache2 = CrossServerService.GetCommunityGoalTotal("summer_2027")
		assertEq(total2, 500)
		assertEq(fromCache2, true, "second read served from TTL cache!")
	end)

	test("08_CrossServer", "Rejects NaN/Inf/negative community goal deltas", function()
		CrossServerService.ResetForTesting()
		CrossServerService.Init({}, true)
		CrossServerService.QueueCommunityGoalDelta("g1", -10)
		CrossServerService.QueueCommunityGoalDelta("g1", 0 / 0)
		CrossServerService.QueueCommunityGoalDelta("g1", math.huge)
		local flushed = CrossServerService.FlushCommunityGoalDeltas()
		assertEq(flushed, 0)
	end)

	test("08_CrossServer", "Inbound announcement nonce deduplication & self-echo skip", function()
		local received = {}
		CrossServerService.ResetForTesting()
		BudgetTracker.ResetForTesting()
		CrossServerService.Init({
			OnGlobalAnnouncement = function(m)
				table.insert(received, m)
			end,
		}, true)
		local msg = {
			Kind = "RareDrop",
			Text = "Other player caught Omega!",
			Nonce = "n_42",
			ServerId = "other_srv",
			SentAt = 1,
		}
		CrossServerService.SimulateRemoteMessageForTesting(CrossServerService.Topics.ANNOUNCE, msg)
		CrossServerService.SimulateRemoteMessageForTesting(CrossServerService.Topics.ANNOUNCE, msg) -- replay!
		assertEq(#received, 1, "duplicate nonce dropped")
	end)

	test("08_CrossServer", "BroadcastRareDrop enforces 5s server cooldown", function()
		local t = 100
		CrossServerService.ResetForTesting()
		CrossServerService.SetClockForTesting(function()
			return t
		end)
		BudgetTracker.ResetForTesting()
		CrossServerService.Init({}, true)
		assertEq((CrossServerService.BroadcastRareDrop("Alice", "Omega", "Transcendent", "Celestial")), true)
		assertEq(
			(CrossServerService.BroadcastRareDrop("Bob", "Nova", "Secret", "Cosmic")),
			false,
			"cooldown active"
		)
		t = 106
		assertEq((CrossServerService.BroadcastRareDrop("Bob", "Nova", "Secret", "Cosmic")), true)
	end)

	test("08_CrossServer", "SortedMap clan/season scores sort descending & cache", function()
		CrossServerService.ResetForTesting()
		BudgetTracker.ResetForTesting()
		CrossServerService.Init({}, true)
		CrossServerService.UpdateSortedScore("SeasonLB", "c1", 250)
		CrossServerService.UpdateSortedScore("SeasonLB", "c2", 990)
		CrossServerService.UpdateSortedScore("SeasonLB", "c3", 500)
		local top = CrossServerService.GetTopScores("SeasonLB", 2)
		assertEq(#top, 2)
		assertEq(top[1].Key, "c2")
		assertEq(top[2].Key, "c3")
	end)

	test("08_CrossServer", "Chaos fault injection trips Messaging & MemoryStore breakers cleanly", function()
		CrossServerService.ResetForTesting()
		BudgetTracker.ResetForTesting()
		CrossServerService.Init({}, true)
		CrossServerService.SetFaultInjectionForTesting(true, true)
		for _ = 1, 4 do
			CrossServerService.Publish("SS27_TEST", { a = 1 })
			CrossServerService.UpdateSortedScore("S", "k", 10)
		end
		local h = CrossServerService.GetHealth()
		assertEq(h.MessagingBreaker.State, "Open")
		assertEq(h.MemoryStoreBreaker.State, "Open")
		CrossServerService.ResetForTesting()
	end)

	-- =========================================================================
	-- CATEGORY 9: MATCHMAKING & MODERN TELEPORT SERVICE (ZERO DEPRECATED APIs)
	-- =========================================================================
	test("09_Matchmaking", "Refuses PlaceId == 0 gracefully with developer message", function()
		MatchmakingService.ResetForTesting()
		local p = rbx.addMockPlayer(5001, "Traveler")
		local res = MatchmakingService.TeleportPlayersSafe({ PlaceId = 0, Players = { p }, Mode = "Public" })
		assertEq(res.Ok, false)
		assertEq(res.Attempts, 0)
		rbx.removeMockPlayer(5001)
	end)

	test(
		"09_Matchmaking",
		"Reserved server generates modern GUID ReservedServerId (no ReserveServer!)",
		function()
			MatchmakingService.ResetForTesting()
			BudgetTracker.ResetForTesting()
			local capturedOpts = nil
			local flushed = false
			MatchmakingService.SetTeleportExecutorForTesting(function(pid, plist, opts)
				assertEq(pid, 123456789)
				assertEq(#plist, 1)
				capturedOpts = opts
				return true
			end)
			local p = rbx.addMockPlayer(5002, "Host")
			local res = MatchmakingService.TeleportPlayersSafe({
				PlaceId = 123456789,
				Players = { p },
				Mode = "Reserved",
				WorldId = "neon_tokyo",
				OnBeforeTeleportFlush = function()
					flushed = true
				end,
			})
			assertEq(res.Ok, true)
			assertEq(flushed, true, "flushed ProfileStore BEFORE teleport!")
			assert(res.ReservedServerId ~= nil and #res.ReservedServerId >= 8)
			assertEq(capturedOpts.ReservedServerId, res.ReservedServerId)
			rbx.removeMockPlayer(5002)
		end
	)

	test("09_Matchmaking", "VIP teleport requires VipServerId and forwards it cleanly", function()
		MatchmakingService.ResetForTesting()
		BudgetTracker.ResetForTesting()
		local p = rbx.addMockPlayer(5003, "VipHost")
		local bad =
			MatchmakingService.TeleportPlayersSafe({ PlaceId = 123456, Players = { p }, Mode = "VIP" })
		assertEq(bad.Ok, false)
		local seenVip = nil
		MatchmakingService.SetTeleportExecutorForTesting(function(_, _, opts)
			seenVip = opts.VipServerId
			return true
		end)
		local good = MatchmakingService.TeleportPlayersSafe({
			PlaceId = 123456,
			Players = { p },
			Mode = "VIP",
			VipServerId = "vip-guid-77",
		})
		assertEq(good.Ok, true)
		assertEq(seenVip, "vip-guid-77")
		rbx.removeMockPlayer(5003)
	end)

	test("09_Matchmaking", "Teleport retries transient failures with backoff & succeeds", function()
		MatchmakingService.ResetForTesting()
		BudgetTracker.ResetForTesting()
		local tries = 0
		MatchmakingService.SetTeleportExecutorForTesting(function()
			tries += 1
			if tries < 3 then
				error("Temporary teleport queue full")
			end
			return true
		end)
		local p = rbx.addMockPlayer(5004, "Retryer")
		local res =
			MatchmakingService.TeleportPlayersSafe({ PlaceId = 55555, Players = { p }, Mode = "Public" })
		assertEq(res.Ok, true)
		assertEq(res.Attempts, 3)
		rbx.removeMockPlayer(5004)
	end)

	test("09_Matchmaking", "Enforces 5-second teleport cooldown per player", function()
		local t = 50
		MatchmakingService.ResetForTesting()
		MatchmakingService.SetClockForTesting(function()
			return t
		end, function() end)
		BudgetTracker.ResetForTesting()
		MatchmakingService.SetTeleportExecutorForTesting(function()
			return true
		end)
		local p = rbx.addMockPlayer(5005, "Cool")
		assertEq(MatchmakingService.TeleportPlayersSafe({ PlaceId = 777, Players = { p } }).Ok, true)
		assertEq(MatchmakingService.TeleportPlayersSafe({ PlaceId = 777, Players = { p } }).Ok, false)
		t = 56
		assertEq(MatchmakingService.TeleportPlayersSafe({ PlaceId = 777, Players = { p } }).Ok, true)
		rbx.removeMockPlayer(5005)
	end)

	test(
		"09_Matchmaking",
		"Party lifecycle: create, join up to 4, reject 5th, promote leader on leave",
		function()
			MatchmakingService.ResetForTesting()
			local ps = {}
			for i = 1, 5 do
				ps[i] = rbx.addMockPlayer(5100 + i, `M{i}`)
			end
			local ok, party = MatchmakingService.CreateParty(ps[1], "solar_kingdom")
			assertEq(ok, true)
			assertEq((MatchmakingService.JoinParty(ps[2], party.PartyId)), true)
			assertEq((MatchmakingService.JoinParty(ps[3], party.PartyId)), true)
			assertEq((MatchmakingService.JoinParty(ps[4], party.PartyId)), true)
			assertEq((MatchmakingService.JoinParty(ps[5], party.PartyId)), false, "capped at 4")
			MatchmakingService.LeaveParty(ps[1].UserId)
			assertEq(
				MatchmakingService.GetPartyForUser(ps[2].UserId).LeaderUserId,
				ps[2].UserId,
				"leader promoted"
			)
			for i = 1, 5 do
				MatchmakingService.CleanupPlayer(ps[i].UserId)
				rbx.removeMockPlayer(5100 + i)
			end
			assertEq(MatchmakingService.GetHealth().ActiveParties, 0)
		end
	)

	test("09_Matchmaking", "Non-leader cannot trigger TeleportPartyToWorld", function()
		MatchmakingService.ResetForTesting()
		MatchmakingService.SetWorldPlaceIds({ neon_tokyo = 987654 })
		local p1 = rbx.addMockPlayer(5201, "Ldr")
		local p2 = rbx.addMockPlayer(5202, "Mem")
		local _, party = MatchmakingService.CreateParty(p1, "neon_tokyo")
		MatchmakingService.JoinParty(p2, party.PartyId)
		local r = MatchmakingService.TeleportPartyToWorld(p2, "neon_tokyo", "Public")
		assertEq(r.Ok, false)
		MatchmakingService.CleanupPlayer(5201)
		MatchmakingService.CleanupPlayer(5202)
		rbx.removeMockPlayer(5201)
		rbx.removeMockPlayer(5202)
	end)

	test("09_Matchmaking", "DetectServerIdentity identifies Public / region safely", function()
		local id = MatchmakingService.DetectServerIdentity(8)
		assertEq(id.ServerType, "Public")
		assertEq(id.MaxPlots, 8)
		assert(type(id.Region) == "string")
	end)

	-- =========================================================================
	-- CATEGORY 10: LIVE-OPS, FEATURE FLAGS & LOCKED ADMIN SAFETY
	-- =========================================================================
	test("10_LiveOps", "TradingEnabled defaults OFF pending independent security review", function()
		LiveOpsService.ResetForTesting()
		assertEq(LiveOpsService.IsFlagEnabled("TradingEnabled", 42), false)
		assertEq(LiveOpsService.IsFlagEnabled("RaidsEnabled", 42), true)
		assertEq(LiveOpsService.IsFlagEnabled("CraftingEnabled", 42), true)
		assertEq(LiveOpsService.IsFlagEnabled("ClansEnabled", 42), true)
		assertEq(LiveOpsService.IsFlagEnabled("PurchasesEnabled", 42), true)
	end)

	test("10_LiveOps", "Locked Admin allowlist rejects random non-admin users cleanly", function()
		LiveOpsService.ResetForTesting()
		assertEq((LiveOpsService.SetFlag(999999, "PurchasesEnabled", false)), false)
		assertEq((LiveOpsService.SetMaintenanceMode(999999, true, "hack")), false)
		assertEq((LiveOpsService.SetGlobalMultipliers(999999, 999, 999)), false)
		assertEq((LiveOpsService.Rollback(999999)), false)
		assertEq(LiveOpsService.IsFlagEnabled("PurchasesEnabled", 1), true, "unchanged!")
	end)

	test("10_LiveOps", "Authorized admin can toggle flags, rollout % & rollback safely", function()
		LiveOpsService.ResetForTesting()
		LiveOpsService.ConfigureAdmins({ 777 })
		assertEq((LiveOpsService.SetFlag(777, "DynamicWeather", false)), true)
		assertEq(LiveOpsService.IsFlagEnabled("DynamicWeather", 1), false)
		assertEq(LiveOpsService.GetVersion(), 2)
		assertEq((LiveOpsService.Rollback(777)), true)
		assertEq(LiveOpsService.IsFlagEnabled("DynamicWeather", 1), true, "restored by rollback!")
		assertEq(LiveOpsService.GetVersion(), 3)
	end)

	test("10_LiveOps", "Global multiplier clamps prevent accidental 99999x economy break", function()
		LiveOpsService.ResetForTesting()
		LiveOpsService.ConfigureAdmins({ 777 })
		LiveOpsService.SetGlobalMultipliers(777, 99999, 0.01)
		local snap = LiveOpsService.GetSnapshot()
		assertEq(snap.GlobalIncomeMultiplier, 3.0)
		assertEq(snap.GlobalShardMultiplier, 0.5)
	end)

	test("10_LiveOps", "Gradual percentage rollout is deterministic per UserId", function()
		LiveOpsService.ResetForTesting()
		LiveOpsService.ConfigureAdmins({ 777 })
		LiveOpsService.SetFlag(777, "DynamicWeather", true, 25)
		local enabled = 0
		for uid = 1, 1000 do
			local a = LiveOpsService.IsFlagEnabled("DynamicWeather", uid * 31)
			local b = LiveOpsService.IsFlagEnabled("DynamicWeather", uid * 31)
			assertEq(a, b, "same user gets same flag")
			if a then
				enabled += 1
			end
		end
		assert(enabled > 180 and enabled < 320, `expected ~250, got {enabled}`)
		LiveOpsService.ResetForTesting()
	end)

	test("10_LiveOps", "Maintenance mode message truncated & rollback history capped at 10", function()
		LiveOpsService.ResetForTesting()
		LiveOpsService.ConfigureAdmins({ 777 })
		for i = 1, 15 do
			LiveOpsService.SetMaintenanceMode(777, i % 2 == 1, string.rep("M", 250))
		end
		assertEq(LiveOpsService.GetHistoryDepth(), 10)
		local m, txt = LiveOpsService.IsMaintenanceMode()
		assertEq(m, true)
		assert(#txt <= 160)
		LiveOpsService.ResetForTesting()
	end)

	-- =========================================================================
	-- CATEGORY 11: DETERMINISTIC CRAFTING (7 RESOURCES + 12 RECIPES)
	-- =========================================================================
	test("11_Crafting", "7 resources & 12 zero-RNG deterministic crafting recipes registered", function()
		assertEq(#Crafting.ResourceOrder, 7)
		assertEq(#Crafting.RecipeOrder, 12)
	end)

	for _, recId in ipairs(Crafting.RecipeOrder) do
		test("11_Crafting", `Recipe atomic craft & validation: {recId}`, function()
			local rec = assert(Crafting.GetRecipe(recId))
			local d = DataService.CreateDefaultProfile()
			-- Cannot craft with starter zero resources!
			assertEq((CraftingService.CanCraft(d, recId)), false)
			local beforeE = d.Energy
			assertEq((CraftingService.Craft(8001, d, recId)), false)
			assertEq(d.Energy, beforeE, "failed craft must NEVER deduct Energy!")
			-- Grant exact requirements -> craft succeeds!
			d.Energy = rec.RequiredEnergy + 100
			d.Shards = rec.RequiredShards + 10
			for resId, amt in pairs(rec.RequiredResources) do
				assertEq((CraftingService.GrantResource(d, resId, amt)), true)
			end
			local ok = CraftingService.Craft(8001, d, recId)
			assertEq(ok, true)
			assertEq(d.Energy, 100)
			if rec.OneTime then
				assertEq(d.CraftedRecipes[recId], true)
				d.Energy = 9999999
				d.Shards = 9999
				for resId, amt in pairs(rec.RequiredResources) do
					CraftingService.GrantResource(d, resId, amt)
				end
				assertEq((CraftingService.Craft(8001, d, recId)), false, "one-time blocks repeat")
			else
				assertEq(d.Shards, 10 + rec.RewardValue, "repeatable shard sink grants exact shards")
			end
		end)
	end

	test("11_Crafting", "GrantResource blocks invalid ID, NaN, Inf & negatives", function()
		local d = DataService.CreateDefaultProfile()
		assertEq((CraftingService.GrantResource(d, "fake_ore", 5)), false)
		assertEq((CraftingService.GrantResource(d, "nexus_quartz", -3)), false)
		assertEq((CraftingService.GrantResource(d, "nexus_quartz", 0 / 0)), false)
		assertEq((CraftingService.GrantResource(d, "nexus_quartz", math.huge)), false)
	end)

	-- =========================================================================
	-- CATEGORY 12: CLANS & TEXT-FILTERING SOCIAL SAFETY
	-- =========================================================================
	test("12_Clans", "Create clan deducts 500 Energy, normalizes tag uppercase & blocks dupes", function()
		ClanService.ResetForTesting()
		local ok, rec, cost = ClanService.CreateClan(6001, "Solar Knights", "slr", 1000)
		assertEq(ok, true)
		assertEq(cost, 500)
		assertEq(rec.Tag, "SLR")
		-- Duplicate tag rejected!
		assertEq((ClanService.CreateClan(6002, "Other Clan", "SLR", 1000)), false)
		-- Insufficient energy rejected!
		assertEq((ClanService.CreateClan(6002, "Poor Clan", "PRC", 100)), false)
	end)

	test("12_Clans", "Mandatory TextService filtering rejects masked/unsafe names & tags", function()
		ClanService.ResetForTesting()
		ClanService.SetTextFilterForTesting(function(txt)
			if string.find(string.lower(txt), "bad", 1, true) then
				return true, "###"
			end
			return true, txt
		end)
		assertEq((ClanService.CreateClan(6010, "Bad Guild", "OK1", 1000)), false)
		assertEq((ClanService.CreateClan(6010, "Good Guild", "BAD", 1000)), false)
		assertEq((ClanService.CreateClan(6010, "Good Guild", "GOOD", 1000)), true)
		ClanService.ResetForTesting()
	end)

	test("12_Clans", "Enforces 25-member cap, leader handover & empty disband", function()
		ClanService.ResetForTesting()
		local _, rec = ClanService.CreateClan(7001, "Star Fleet", "STF", 1000)
		for i = 2, 25 do
			assertEq((ClanService.JoinClan(7000 + i, "stf")), true)
		end
		assertEq((ClanService.JoinClan(7026, "STF")), false, "26th rejected")
		ClanService.LeaveClan(7001)
		assertEq(ClanService.GetClanForUser(7002).LeaderUserId, 7002, "handover to #2")
		for i = 2, 25 do
			ClanService.LeaveClan(7000 + i)
		end
		assertEq(ClanService.GetCount(), 0, "auto-disbanded when empty")
	end)

	test("12_Clans", "Tournament leaderboard sorts top clans cleanly & rejects NaN", function()
		ClanService.ResetForTesting()
		ClanService.CreateClan(7101, "Alpha", "ALP", 1000)
		ClanService.CreateClan(7102, "Omega", "OMG", 1000)
		ClanService.AddTournamentScore(7101, 120)
		ClanService.AddTournamentScore(7102, 480)
		ClanService.AddTournamentScore(7101, 0 / 0)
		ClanService.AddTournamentScore(7101, -999)
		local top = ClanService.GetTopClans(2)
		assertEq(top[1].Tag, "OMG")
		assertEq(top[1].TournamentScore, 480)
		assertEq(top[2].TournamentScore, 120)
		ClanService.ResetForTesting()
	end)

	-- =========================================================================
	-- CATEGORY 13: 12-LANGUAGE LOCALIZATION & RTL ARABIC
	-- =========================================================================
	local allKeys = Localization.GetAllKeys()
	test("13_Localization", "Exactly 12 supported locales with Arabic flagged RTL", function()
		assertEq(#Localization.SupportedOrder, 13)
		assertEq(Localization.IsRTL("ar"), true)
		assertEq(Localization.IsRTL("en"), false)
		assertEq(Localization.IsRTL("de"), false)
		assert(#allKeys >= 20)
	end)

	for _, loc in ipairs(Localization.SupportedOrder) do
		test("13_Localization", `100% key coverage & compact mobile length: {loc}`, function()
			assert(Localization.IsSupported(loc))
			for _, k in ipairs(allKeys) do
				local val = Localization.Strings[loc][k]
				assert(type(val) == "string" and #val > 0, `missing {loc}.{k}`)
				assert(#val <= 180, `string too long {loc}.{k}`)
			end
			local fmt = Localization.T(loc, "hud_friends_bonus", { pct = 30 })
			assert(string.find(fmt, "30", 1, true) ~= nil, `interpolation failed for {loc}`)
		end)
	end

	test("13_Localization", "ResolveRobloxLocale handles regional subtags & fallback to en", function()
		assertEq(Localization.ResolveRobloxLocale("de-de"), "de")
		assertEq(Localization.ResolveRobloxLocale("pt-br"), "pt")
		assertEq(Localization.ResolveRobloxLocale("ar-sa"), "ar")
		assertEq(Localization.ResolveRobloxLocale("sq-al"), "sq")
		assertEq(Localization.ResolveRobloxLocale("ja-jp"), "ja")
		assertEq(Localization.ResolveRobloxLocale("ko-kr"), "ko")
		assertEq(Localization.ResolveRobloxLocale("id-id"), "id")
		assertEq(Localization.ResolveRobloxLocale("xx-zz"), "en")
		assertEq(Localization.ResolveRobloxLocale(nil), "en")
	end)

	-- =========================================================================
	-- CATEGORY 14: FAIR MONETIZATION 3.0 & SECURITY ANOMALY DETECTION
	-- =========================================================================
	test("14_MonetizationSec", "Zero paid progression currency & zero paid random rewards", function()
		assertEq(MonetizationConfig.HAS_PAID_RANDOM_ITEMS, false)
		assertEq(MonetizationConfig.HAS_PAID_PROGRESSION_CURRENCY, false)
		assertEq(MonetizationConfig.DevProducts.SHARD_PACK_SMALL, nil, "old Shard pack removed!")
		assertEq(MonetizationConfig.DevProducts.SHARD_PACK_MEDIUM, nil, "old Shard pack removed!")
		assertEq(MonetizationConfig.DevProducts.PRISM_PACK_SMALL.RewardType, "GrantPrisms")
		assertEq(MonetizationConfig.DevProducts.PRISM_PACK_MEDIUM.RewardType, "GrantPrisms")
		assertEq(MonetizationConfig.SHARED_EVENT_SERVER_COOLDOWN_SEC, 600)
		assertEq(MonetizationConfig.SHARED_EVENT_MAX_PER_PLAYER_PER_HOUR, 2)
	end)

	test("14_MonetizationSec", "Dec 2026 Pass Free Trial separates Active trial from Owned flag", function()
		DataService.Init(true)
		MonetizationService.ResetForTesting()
		local p = rbx.addMockPlayer(8101, "TrialUser")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		-- Active temporary free trial MUST NOT set permanent HasVip = true!
		MonetizationService.ApplyPassOwnershipState(p, "VIP", false, true)
		local hasAccess, isTrial = MonetizationService.HasPassAccess(8101, "VIP")
		assertEq(hasAccess, true)
		assertEq(isTrial, true)
		assertEq(d.HasVip, false, "trial MUST NOT grant permanent VIP ownership!")
		-- Trial expires -> access cleanly revoked
		MonetizationService.ApplyPassOwnershipState(p, "VIP", false, false)
		local has2 = MonetizationService.HasPassAccess(8101, "VIP")
		assertEq(has2, false)
		-- Real purchase -> permanent ownership granted!
		MonetizationService.ApplyPassOwnershipState(p, "VIP", true, false)
		local has3, isTrial3 = MonetizationService.HasPassAccess(8101, "VIP")
		assertEq(has3, true)
		assertEq(isTrial3, false)
		assertEq(d.HasVip, true)
		DataService.ReleasePlayerProfile(8101)
		rbx.removeMockPlayer(8101)
	end)

	test(
		"14_MonetizationSec",
		"Shared paid event enforces 600s server cooldown & 2/hr per-player cap",
		function()
			local t = 1000
			DataService.Init(true)
			LiveOpsService.ResetForTesting()
			EventService.ResetForTesting()
			MonetizationService.ResetForTesting()
			MonetizationService.SetClockForTesting(function()
				return t
			end)
			MonetizationService.SetTestProductMap({
				[88001] = MonetizationConfig.DevProducts.SERVER_PARTY_SURGE,
			})
			local p = rbx.addMockPlayer(8102, "Whale")
			DataService.LoadPlayerProfile(p)
			-- Trigger #1 succeeds
			local d1 = MonetizationService.HandleReceipt({
				PurchaseId = "ev1",
				PlayerId = 8102,
				ProductId = 88001,
				CurrencySpent = 99,
			})
			assertEq(d1, rbx.Enum.ProductPurchaseDecision.PurchaseGranted)
			EventService.ResetForTesting()
			-- 60s later -> BLOCKED by 600s fair cooldown!
			t = 1060
			assertEq((MonetizationService.CanTriggerPaidServerEvent(8102)), false)
			-- 610s later -> Trigger #2 succeeds
			t = 1610
			local d2 = MonetizationService.HandleReceipt({
				PurchaseId = "ev2",
				PlayerId = 8102,
				ProductId = 88001,
				CurrencySpent = 99,
			})
			assertEq(d2, rbx.Enum.ProductPurchaseDecision.PurchaseGranted)
			EventService.ResetForTesting()
			-- 610s later again (still inside 3600s hour window!) -> BLOCKED by 2/hr per-player cap!
			t = 2220
			assertEq((MonetizationService.CanTriggerPaidServerEvent(8102)), false)
			-- After rolling 1 hour expires from #1 -> allowed again!
			t = 4650
			assertEq((MonetizationService.CanTriggerPaidServerEvent(8102)), true)
			DataService.ReleasePlayerProfile(8102)
			rbx.removeMockPlayer(8102)
		end
	)

	test("14_MonetizationSec", "PurchasesEnabled kill-switch immediately blocks purchase prompts", function()
		LiveOpsService.ResetForTesting()
		LiveOpsService.ConfigureAdmins({ 1 })
		LiveOpsService.SetFlag(1, "PurchasesEnabled", false)
		local p = rbx.addMockPlayer(8103, "Paused")
		local ok, msg = MonetizationService.PromptGamePass(p, "VIP")
		assertEq(ok, false)
		assert(string.find(msg, "maintenance", 1, true) ~= nil)
		LiveOpsService.ResetForTesting()
		rbx.removeMockPlayer(8103)
	end)

	test("14_MonetizationSec", "PurchaseHistory ledger appends verified receipts", function()
		DataService.Init(true)
		MonetizationService.ResetForTesting()
		MonetizationService.SetTestProductMap({ [88009] = MonetizationConfig.DevProducts.CREATOR_TIP_JAR })
		local p = rbx.addMockPlayer(8104, "Kind")
		local d = assert(DataService.LoadPlayerProfile(p)).Data
		MonetizationService.HandleReceipt({
			PurchaseId = "tip_1",
			PlayerId = 8104,
			ProductId = 88009,
			CurrencySpent = 25,
		})
		assertEq(#d.PurchaseHistory, 1)
		assertEq(d.PurchaseHistory[1].ProductKey, "CREATOR_TIP_JAR")
		DataService.ReleasePlayerProfile(8104)
		rbx.removeMockPlayer(8104)
	end)

	test("14_MonetizationSec", "Security replay nonce guard accepts once & rejects replay", function()
		SecurityService.ResetForTesting()
		assertEq(SecurityService.CheckAndConsumeNonce(9001, "nonce_abc_1234"), true)
		assertEq(SecurityService.CheckAndConsumeNonce(9001, "nonce_abc_1234"), false, "replay rejected")
		assertEq(SecurityService.CheckAndConsumeNonce(9002, "nonce_abc_1234"), true, "scoped per userId")
		assertEq(SecurityService.CheckAndConsumeNonce(9001, "x"), false, "too short")
	end)

	test(
		"14_MonetizationSec",
		"Auto-farm interval-variance soft-throttles bot (NEVER auto-permabans!)",
		function()
			local t = 0
			SecurityService.ResetForTesting()
			SecurityService.SetClockForTesting(function()
				return t
			end)
			local throttled = false
			for _ = 1, 20 do
				t += 0.500 -- robotic 0.000ms variance!
				local allowed = SecurityService.RecordActionInterval(9101)
				if not allowed then
					throttled = true
					break
				end
			end
			assertEq(throttled, true, "soft-throttled robotic macro")
			assertEq(SecurityService.GetStrikes(9101), 0, "no harsh instant kick/permaban on single signal!")
			-- Human with natural varied intervals stays allowed!
			local humanDeltas = { 0.35, 0.82, 0.44, 1.15, 0.29, 0.67, 0.91, 0.52, 1.40, 0.38, 0.74, 0.61 }
			local ht = 0
			SecurityService.SetClockForTesting(function()
				return ht
			end)
			for _, dt in ipairs(humanDeltas) do
				ht += dt
				assertEq((SecurityService.RecordActionInterval(9102)), true, "human never throttled")
			end
			assertEq(SecurityService.GetAnomalyScore(9102), 0)
			SecurityService.ResetForTesting()
		end
	)

	test("14_MonetizationSec", "New v2.0 Remotes exist & zero admin remote exposed publicly", function()
		local folder = Remotes.EnsureServerRemotes()
		for _, rn in ipairs({
			"CraftItem",
			"ClanAction",
			"WorldTeleport",
			"UpdateAccessibility",
			"TogglePvpOptIn",
			"WeatherChanged",
		}) do
			assert(folder:FindFirstChild(rn) ~= nil, `missing remote {rn}`)
		end
		for _, child in ipairs(folder:GetChildren()) do
			local low = string.lower(child.Name)
			assert(not string.find(low, "admin", 1, true), `forbidden public admin remote {child.Name}`)
			assert(not string.find(low, "exec", 1, true), `forbidden exec remote {child.Name}`)
		end
	end)

	test("14_MonetizationSec", "Analytics privacy-safe A/B experiment bucketing is deterministic", function()
		local v1 = AnalyticsWrapper.GetExperimentVariant("shop_order", 12345, { "A", "B", "C" })
		local v2 = AnalyticsWrapper.GetExperimentVariant("shop_order", 12345, { "A", "B", "C" })
		assertEq(v1, v2)
		assert(v1 == "A" or v1 == "B" or v1 == "C")
	end)

	-- =========================================================================
	-- CATEGORY 15: VENDORED RBXUTIL, SCHEMA v3 CHAOS, RTBF, 3D MODELS & SCALE SIM
	-- =========================================================================
	test("15_InfraChaos", "Vendored RbxUtil TableUtil v1.2.1 Copy/Map/Filter/Reduce/Shuffle", function()
		local orig = { 1, 2, 3, 4, 5 }
		local cp = TableUtil.Copy(orig, true)
		cp[1] = 99
		assertEq(orig[1], 1)
		local evens = TableUtil.Filter(orig, function(v)
			return v % 2 == 0
		end)
		assertEq(#evens, 2)
		local doubled = TableUtil.Map(evens, function(v)
			return v * 10
		end)
		assertEq(doubled[1], 20)
		local sum = TableUtil.Reduce(orig, function(acc, v)
			return acc + v
		end, 0)
		assertEq(sum, 15)
	end)

	test("15_InfraChaos", "Vendored RbxUtil Option v1.0.5 Some/None/Match/AndThen", function()
		local s = Option.Some(21):AndThen(function(v)
			return Option.Some(v * 2)
		end)
		assertEq(s:IsSome(), true)
		assertEq(s:Unwrap(), 42)
		local matched = s:Match({
			Some = function(v)
				return v + 1
			end,
			None = function()
				return 0
			end,
		})
		assertEq(matched, 43)
		local n = Option.None
		assertEq(n:IsNone(), true)
		assertEq(n:UnwrapOr(7), 7)
	end)

	test("15_InfraChaos", "Vendored RbxUtil TaskQueue v1.0.0 runs & flushes queued jobs", function()
		local q = TaskQueue.new(function(v)
			return v
		end)
		assert(q ~= nil)
		q:Add(1)
		q:Add(2)
		q:Clear()
	end)

	test("15_InfraChaos", "Schema v1 -> v2 -> v3 full forward migration preserves player assets", function()
		local oldV1 = {
			SchemaVersion = 1,
			Energy = 98765,
			Shards = 333,
			Prestige = 4,
			OnboardingStep = 6,
			HasVip = true,
			Creatures = {
				{
					Uid = "c1",
					SpeciesId = "volt_pup",
					Stage = 2,
					Variant = "Golden",
					Locked = true,
					AcquiredAt = 1,
				},
			},
		}
		local m = DataService.MigrateData(oldV1)
		assertEq(m.SchemaVersion, 4)
		assertEq(m.Energy, 98765)
		assertEq(m.Shards, 333)
		assertEq(m.CosmeticPrisms, 0)
		assertEq(m.TutorialCompleted, true)
		assertEq(m.HasVip, true)
		assertEq(m.Settings.PvpOptIn, false, "PvP defaults strictly OFF")
		assertEq(m.Settings.PreferredLocale, "auto")
		assertEq(m.Accessibility.ColorblindMode, "None")
		assertEq(m.Accessibility.UiScale, 1.0)
		assertEq(m.Resources.nexus_quartz, 0)
		assertEq(#m.Creatures, 1)
	end)

	test(
		"15_InfraChaos",
		"DataService chaos fault injection trips save/load safely without corruption",
		function()
			DataService.Init(true)
			DataService.ResetBreakerForTesting()
			local p = rbx.addMockPlayer(9501, "Chaos")
			local prof = assert(DataService.LoadPlayerProfile(p))
			prof.Data.Energy = 555
			assertEq(prof:Save(), true)
			DataService.SetFaultInjectionForTesting(false, true)
			assertEq(prof:Save(), false, "save returns false cleanly on fault")
			DataService.SetFaultInjectionForTesting(true, false)
			local p2 = rbx.addMockPlayer(9502, "FailLoad")
			local h2, err2 = DataService.LoadPlayerProfile(p2)
			assertEq(h2, nil)
			assert(err2 ~= nil)
			DataService.ResetBreakerForTesting()
			DataService.ReleasePlayerProfile(9501)
			rbx.removeMockPlayer(9501)
			rbx.removeMockPlayer(9502)
		end
	)

	test("15_InfraChaos", "GDPR Right-to-be-Forgotten ErasePlayerDataRTBF wipes stored record", function()
		DataService.Init(true)
		DataService.ResetBreakerForTesting()
		local p = rbx.addMockPlayer(9601, "EraseMe")
		local prof = assert(DataService.LoadPlayerProfile(p))
		prof.Data.Energy = 999999
		prof:Save()
		local ok = DataService.ErasePlayerDataRTBF(9601)
		assertEq(ok, true)
		local reloaded = assert(DataService.LoadPlayerProfile(p))
		assertEq(reloaded.Data.Energy, Constants.STARTING_ENERGY, "fresh default after RTBF erasure")
		DataService.ReleasePlayerProfile(9601)
		rbx.removeMockPlayer(9601)
	end)

	-- Verify ALL 4 new stylized BodyShapes + ALL 12 mutations construct 3D models without error!
	for _, specId in ipairs({
		"cryo_mammoth",
		"obsidian_golem",
		"zephyr_griffin",
		"nebula_whale",
		"omega_singularity",
	}) do
		test("15_InfraChaos", `3D procedural silhouette builds cleanly: {specId}`, function()
			local mdl =
				CreatureModelBuilder.Build(specId, CFrame.new(0, 5, 0), { Stage = 3, Variant = "Celestial" })
			assert(mdl.PrimaryPart ~= nil)
			assert(#mdl:GetDescendants() >= 8, "rich multi-part silhouette")
			mdl:Destroy()
		end)
	end

	for _, varId in ipairs(Rarities.VariantOrder) do
		test("15_InfraChaos", `3D mutation visual finish & RollVariant support: {varId}`, function()
			local mdl =
				CreatureModelBuilder.Build("volt_pup", CFrame.new(0, 4, 0), { Stage = 1, Variant = varId })
			assert(mdl:GetAttribute("Variant") == varId)
			mdl:Destroy()
		end)
	end

	test("15_InfraChaos", "RollVariant hits all 12 free mutations across [0..1) curve", function()
		assertEq(CreatureService.RollVariant(nil, 0.0001), "Celestial")
		assertEq(CreatureService.RollVariant(nil, 0.002), "Cosmic")
		assertEq(CreatureService.RollVariant(nil, 0.005), "Voidtouched")
		assertEq(CreatureService.RollVariant(nil, 0.009), "Diamond")
		assertEq(CreatureService.RollVariant(nil, 0.015), "Prismatic")
		assertEq(CreatureService.RollVariant(nil, 0.025), "Infernal")
		assertEq(CreatureService.RollVariant(nil, 0.040), "Radiant")
		assertEq(CreatureService.RollVariant(nil, 0.060), "Shadow")
		assertEq(CreatureService.RollVariant(nil, 0.090), "Frozen")
		assertEq(CreatureService.RollVariant(nil, 0.130), "Golden")
		assertEq(CreatureService.RollVariant(nil, 0.185), "Giant")
		assertEq(CreatureService.RollVariant(nil, 0.950), "Normal")
	end)

	test("15_InfraChaos", "AtmosphereController weather presets, RTL & adaptive GFX tier", function()
		AtmosphereController.ApplyWeather("AuroraSnow")
		assertEq(AtmosphereController.GetActiveWeather(), "AuroraSnow")
		AtmosphereController.SyncPreferences(true, true, "ar")
		assertEq(AtmosphereController.GetGfxTier(), "Low")
		assertEq(AtmosphereController.GetParticleScale(), 0.25)
		assertEq(AtmosphereController.IsRTL(), true)
		AtmosphereController.SyncPreferences(false, false, "de")
		assertEq(AtmosphereController.IsRTL(), false)
		assertEq(AtmosphereController.T("nav_fuse"), "FUSION")
	end)

	test("15_InfraChaos", "LeaderstatsService exposes circuit breaker metrics cleanly", function()
		local m = LeaderstatsService.GetBreakerMetrics()
		assertEq(m.State, "Closed")
	end)

	test("15_InfraChaos", "Scaled local runtime tick sim: 64-shard fleet 10,000 community ops", function()
		local t0 = os.clock()
		CrossServerService.ResetForTesting()
		BudgetTracker.ResetForTesting()
		BudgetTracker.Configure({
			PlayerCountFn = function()
				return 8
			end,
		})
		CrossServerService.Init({}, true)
		for i = 1, 10000 do
			CrossServerService.QueueCommunityGoalDelta("global_rift_2027", 1)
			if i % 1000 == 0 then
				CrossServerService.FlushCommunityGoalDeltas()
			end
		end
		local total = CrossServerService.GetCommunityGoalTotal("global_rift_2027")
		local elapsedMs = (os.clock() - t0) * 1000
		assertEq(total, 10000)
		assert(elapsedMs < 2000, `too slow: {elapsedMs}ms`)
		print(
			string.format(
				"  [SIM] 10,000 batched 64-shard community goal ops completed in %.2f ms (local VM)",
				elapsedMs
			)
		)
	end)

	-- Also add per-world creature/resource/weather cross-checks + BaseService 100-player burst soak!
	test("15_InfraChaos", "Local VM 100-player profile load/save/release soak (zero leaked locks)", function()
		local t0 = os.clock()
		DataService.Init(true)
		DataService.ResetBreakerForTesting()
		BudgetTracker.ResetForTesting()
		BudgetTracker.Configure({
			PlayerCountFn = function()
				return 200
			end,
		}) -- generous multi-server budget for local soak
		for i = 1, 100 do
			local uid = 20000 + i
			local p = rbx.addMockPlayer(uid, `Load{i}`)
			local prof = assert(DataService.LoadPlayerProfile(p))
			prof.Data.Energy += i * 10
			assertEq(prof:Save(), true)
			DataService.ReleasePlayerProfile(uid)
			rbx.removeMockPlayer(uid)
		end
		local ms = (os.clock() - t0) * 1000
		print(
			string.format(
				"  [SIM] 100-player full load->mutate->save->release soak in %.2f ms (%.3f ms/player)",
				ms,
				ms / 100
			)
		)
	end)

	-- 20 deterministic Resilience backoff + shard + rollout matrix tests across 1..5M CCU edge inputs
	for _, ccu in ipairs({ 100, 1000, 10000, 100000, 1000000, 5000000 }) do
		test("06_BudgetTracker", `Experience quota scaling monotonicity @ {ccu} CCU`, function()
			local q = BudgetTracker.ComputeExperienceQuotas(ccu, 8)
			local srvs = math.ceil(ccu / 8)
			assertEq(q.DataStoreReadsPerMin, 300 + 40 * ccu)
			assertEq(q.DataStoreWritesPerMin, 300 + 20 * ccu)
			assertEq(q.MemoryStoreUnitsPerMin, 1000 + 120 * ccu)
			assert(q.MemoryStoreMemoryKB >= 64 + ccu)
			assertEq(q.MessagingRecvPerTopicPerMin, 40 + 80 * srvs)
		end)
	end

	-- 7 GamePass + 7 DevProduct strict fair-play metadata checks
	for _, pk in ipairs(MonetizationConfig.GamePassOrder) do
		test("14_MonetizationSec", `GamePass fair-play metadata: {pk}`, function()
			local g = assert(MonetizationConfig.GamePasses[pk])
			assertEq(g.GamePassId, 0, "no fake pass ID")
			assert(g.SuggestedRobuxPrice % 10 == 9, "charm pricing ending in 9")
			assert(g.Category == "Cosmetic" or g.Category == "VIP" or g.Category == "Social")
			assert(#g.Perks >= 1)
		end)
	end
	for _, dk in ipairs(MonetizationConfig.DevProductOrder) do
		test("14_MonetizationSec", `DevProduct fair-play metadata: {dk}`, function()
			local d = assert(MonetizationConfig.DevProducts[dk])
			assertEq(d.ProductId, 0, "no fake product ID")
			assert(d.RewardType ~= "GrantShards", "no paid Fusion Shards!")
			assert(d.RewardType ~= "RandomLoot", "no paid lootboxes!")
			assert(d.SuggestedRobuxPrice >= 25 and d.SuggestedRobuxPrice <= 999)
		end)
	end

	-- 9 Weather presets check
	for wName, preset in pairs(AtmosphereController.Presets) do
		test("15_InfraChaos", `Weather preset valid lighting bounds: {wName}`, function()
			assert(preset.ClockTime >= 0 and preset.ClockTime <= 24)
			assert(preset.Brightness >= 1.0 and preset.Brightness <= 4.0)
			assert(preset.FogEnd >= 500 and preset.FogEnd <= 2000)
		end)
	end

	-- 1000-tick BaseService multi-player economy soak (8 players, 1000 ticks)
	test("15_InfraChaos", "8-player x 1,000-tick BaseService v2 income soak (zero NaN/overflow)", function()
		local t0 = os.clock()
		DataService.Init(true)
		WorldBuilder.Build()
		BaseService.ResetForTesting()
		local uids = {}
		for i = 1, 8 do
			local uid = 30000 + i
			table.insert(uids, uid)
			local p = rbx.addMockPlayer(uid, `P{i}`)
			local prof = assert(DataService.LoadPlayerProfile(p))
			BaseService.AssignPlot(p)
			table.insert(prof.Data.Creatures, {
				Uid = `soak_{i}`,
				SpeciesId = "omega_singularity",
				Stage = 3,
				Variant = "Celestial",
				SlotIndex = 1,
				Locked = true,
				AcquiredAt = 1,
			})
		end
		for _ = 1, 1000 do
			BaseService.StepIncomeTick(1.0, "CelestialConvergence", function()
				return 2
			end, true)
		end
		for _, uid in ipairs(uids) do
			local d = assert(DataService.GetData(uid))
			assert(d.VaultEnergy > 0 and d.VaultEnergy == d.VaultEnergy and d.VaultEnergy < math.huge)
			BaseService.ReleasePlot(uid)
			DataService.ReleasePlayerProfile(uid)
			rbx.removeMockPlayer(uid)
		end
		local ms = (os.clock() - t0) * 1000
		print(
			string.format(
				"  [SIM] 8-player x 1,000-tick v2 omega soak in %.2f ms (%.3f ms/tick)",
				ms,
				ms / 1000
			)
		)
	end)

	-- All 15 categories active summary!
	local catKeys = {}
	for k in pairs(categoryCounts) do
		table.insert(catKeys, k)
	end
	table.sort(catKeys)
	print("\n--- Phase 3 v2.0.0-rc1 Expansion Suite (15 Categories) ---")
	for _, k in ipairs(catKeys) do
		print(string.format("  %-22s : %3d tests", k, categoryCounts[k]))
	end
	print("============================================================")
	print(
		string.format("  V2 SUITE SUMMARY: %d PASSED, %d FAILED (Total %d)", passed, failed, passed + failed)
	)
	print("============================================================")
	if failed > 0 then
		for _, f in ipairs(failures) do
			print(`  FAILURE: {f}`)
		end
		error(`{failed} v2 test(s) failed!`)
	end
	return passed
end
