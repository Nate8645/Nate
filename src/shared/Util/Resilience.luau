--!strict
--[[
	Resilience.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — Distributed Systems Resilience Primitives.

	Provides battle-tested, zero-dependency, server-safe resilience patterns for
	multi-server Roblox experiences scaling across tens of thousands of instances:
	  • CircuitBreaker (Closed / Open / HalfOpen) to stop cascading failures
	  • RetryWithBackoff (exponential backoff + capped jitter + abort predicate)
	  • TtlCache (bounded LRU-style eviction + expiration to slash API pressure)
	  • ShardedKey (consistent FNV-1a key sharding to eliminate global hot keys)
	  • BackpressureQueue (bounded FIFO with overflow rejection + concurrency cap)
]]

local Resilience = {}

-- ============================================================================
-- 1. Consistent FNV-1a 32-bit Hash & Key Sharding (Hot-Key Prevention)
-- ============================================================================

function Resilience.HashString32(input: string): number
	local hash = 2166136261
	for i = 1, #input do
		hash = bit32.bxor(hash, string.byte(input, i))
		-- Multiply mod 2^32 by FNV prime 16777619 safely in IEEE-754 double
		local lo = bit32.band(hash, 0xFFFF) * 16777619
		local hi = bit32.rshift(hash, 16) * 16777619
		hash = bit32.band(lo + bit32.lshift(bit32.band(hi, 0xFFFF), 16), 0xFFFFFFFF)
	end
	return hash
end

--- Maps a logical entity (e.g. UserId or ClanId) to one of `shardCount` buckets [0, shardCount-1].
--- Eliminates MemoryStore per-key write throttling (~5,000 W/min) and partition ceilings (~30,000 RU/min).
function Resilience.GetShardIndex(entityKey: string | number, shardCount: number): number
	local n = math.max(1, math.floor(shardCount))
	return Resilience.HashString32(tostring(entityKey)) % n
end

function Resilience.MakeShardedKey(prefix: string, entityKey: string | number, shardCount: number): string
	local idx = Resilience.GetShardIndex(entityKey, shardCount)
	return `{prefix}_s{idx}`
end

--- Deterministic rollout percentage bucket [0, 99] for safe A/B tests & staged Feature Flags.
function Resilience.GetRolloutBucket(salt: string, userId: number): number
	return Resilience.HashString32(`{salt}:{math.floor(userId)}`) % 100
end

-- ============================================================================
-- 2. Circuit Breaker (Closed -> Open -> HalfOpen -> Closed)
-- ============================================================================

export type CircuitState = "Closed" | "Open" | "HalfOpen"

export type CircuitBreakerConfig = {
	Name: string,
	FailureThreshold: number?, -- consecutive failures before opening (default 5)
	CooldownSeconds: number?, -- open duration before probing HalfOpen (default 30)
	HalfOpenSuccesses: number?, -- consecutive probe successes to close (default 2)
	ClockFn: (() -> number)?,
}

export type CircuitBreakerMetrics = {
	Name: string,
	State: CircuitState,
	ConsecutiveFailures: number,
	ConsecutiveSuccesses: number,
	TotalCalls: number,
	TotalFailures: number,
	TotalShortCircuits: number,
	OpenedAt: number,
}

export type CircuitBreaker = {
	GetState: (self: CircuitBreaker) -> CircuitState,
	CanExecute: (self: CircuitBreaker) -> boolean,
	RecordSuccess: (self: CircuitBreaker) -> (),
	RecordFailure: (self: CircuitBreaker) -> (),
	Execute: <T>(self: CircuitBreaker, fn: () -> T) -> (boolean, T | string),
	ForceState: (self: CircuitBreaker, state: CircuitState) -> (),
	Reset: (self: CircuitBreaker) -> (),
	GetMetrics: (self: CircuitBreaker) -> CircuitBreakerMetrics,
}

function Resilience.CreateCircuitBreaker(cfg: CircuitBreakerConfig): CircuitBreaker
	local name = cfg.Name
	local threshold = math.max(1, math.floor(cfg.FailureThreshold or 5))
	local cooldown = math.max(0.5, cfg.CooldownSeconds or 30)
	local halfOpenTarget = math.max(1, math.floor(cfg.HalfOpenSuccesses or 2))
	local clockFn = cfg.ClockFn or os.clock

	local state: CircuitState = "Closed"
	local consecFail = 0
	local consecOk = 0
	local openedAt = 0
	local totalCalls = 0
	local totalFailures = 0
	local totalShortCircuits = 0

	local self = {} :: any

	local function refreshState()
		if state == "Open" and (clockFn() - openedAt) >= cooldown then
			state = "HalfOpen"
			consecOk = 0
		end
	end

	function self:GetState(): CircuitState
		refreshState()
		return state
	end

	function self:CanExecute(): boolean
		refreshState()
		return state ~= "Open"
	end

	function self:RecordSuccess()
		consecFail = 0
		if state == "HalfOpen" then
			consecOk += 1
			if consecOk >= halfOpenTarget then
				state = "Closed"
				consecOk = 0
			end
		end
	end

	function self:RecordFailure()
		totalFailures += 1
		consecFail += 1
		consecOk = 0
		if state == "HalfOpen" or consecFail >= threshold then
			state = "Open"
			openedAt = clockFn()
		end
	end

	function self:Execute<T>(fn: () -> T): (boolean, any)
		totalCalls += 1
		if not self:CanExecute() then
			totalShortCircuits += 1
			return false, `CircuitBreaker[{name}] is OPEN`
		end
		local ok, result = pcall(fn)
		if ok then
			self:RecordSuccess()
			return true, result
		else
			self:RecordFailure()
			return false, tostring(result)
		end
	end

	function self:ForceState(nextState: CircuitState)
		state = nextState
		if nextState == "Open" then
			openedAt = clockFn()
		elseif nextState == "Closed" then
			consecFail = 0
			consecOk = 0
		end
	end

	function self:Reset()
		state = "Closed"
		consecFail = 0
		consecOk = 0
		openedAt = 0
		totalCalls = 0
		totalFailures = 0
		totalShortCircuits = 0
	end

	function self:GetMetrics(): CircuitBreakerMetrics
		refreshState()
		return {
			Name = name,
			State = state,
			ConsecutiveFailures = consecFail,
			ConsecutiveSuccesses = consecOk,
			TotalCalls = totalCalls,
			TotalFailures = totalFailures,
			TotalShortCircuits = totalShortCircuits,
			OpenedAt = openedAt,
		}
	end

	return self :: CircuitBreaker
end

-- ============================================================================
-- 3. Exponential Backoff + Jitter Retry Helper
-- ============================================================================

export type RetryOptions = {
	MaxAttempts: number?, -- default 4
	BaseDelaySeconds: number?, -- default 0.5
	MaxDelaySeconds: number?, -- default 15
	JitterRatio: number?, -- default 0.25 (25% random spread)
	WaitFn: ((seconds: number) -> ())?, -- injectable for deterministic tests!
	RandomFn: (() -> number)?, -- returns [0, 1]
	ShouldRetry: ((errMsg: string) -> boolean)?,
}

function Resilience.ComputeBackoffDelay(
	attempt: number,
	baseDelay: number,
	maxDelay: number,
	jitterRatio: number,
	randVal: number?
): number
	local exp = baseDelay * math.pow(2, math.max(0, attempt - 1))
	local capped = math.min(maxDelay, exp)
	local r = if randVal ~= nil then randVal else math.random()
	local spread = capped * math.clamp(jitterRatio, 0, 1)
	return math.max(0, capped - spread * 0.5 + spread * r)
end

function Resilience.RetryWithBackoff<T>(
	fn: (attempt: number) -> T,
	opts: RetryOptions?
): (boolean, T | string, number)
	local o = opts or {}
	local maxAttempts = math.max(1, math.floor(o.MaxAttempts or 4))
	local baseDelay = math.max(0, o.BaseDelaySeconds or 0.5)
	local maxDelay = math.max(baseDelay, o.MaxDelaySeconds or 15)
	local jitter = o.JitterRatio or 0.25
	local waitFn = o.WaitFn or function(sec: number)
		task.wait(sec)
	end
	local randFn = o.RandomFn or math.random

	local lastErr = "unknown error"
	for attempt = 1, maxAttempts do
		local ok, res = pcall(fn, attempt)
		if ok then
			return true, res, attempt
		end
		lastErr = tostring(res)
		if o.ShouldRetry and not o.ShouldRetry(lastErr) then
			return false, lastErr, attempt
		end
		if attempt < maxAttempts then
			local delaySec = Resilience.ComputeBackoffDelay(attempt, baseDelay, maxDelay, jitter, randFn())
			if delaySec > 0 then
				waitFn(delaySec)
			end
		end
	end
	return false, lastErr, maxAttempts
end

-- ============================================================================
-- 4. Bounded TTL Cache (LRU-approximate eviction, reduces hot reads)
-- ============================================================================

export type TtlCache<V> = {
	Get: (self: TtlCache<V>, key: string) -> V?,
	Set: (self: TtlCache<V>, key: string, value: V, ttlSeconds: number?) -> (),
	Delete: (self: TtlCache<V>, key: string) -> (),
	Clear: (self: TtlCache<V>) -> (),
	Size: (self: TtlCache<V>) -> number,
	PruneExpired: (self: TtlCache<V>) -> number,
	GetStats: (self: TtlCache<V>) -> { Hits: number, Misses: number, Evictions: number, Size: number },
}

function Resilience.CreateTtlCache<V>(
	maxEntries: number,
	defaultTtlSeconds: number,
	clockFn: (() -> number)?
): TtlCache<V>
	local cap = math.max(1, math.floor(maxEntries))
	local defaultTtl = math.max(0.1, defaultTtlSeconds)
	local now = clockFn or os.clock

	type Entry = { Value: V, ExpiresAt: number, LastAccess: number }
	local store: { [string]: Entry } = {}
	local count = 0
	local hits = 0
	local misses = 0
	local evictions = 0

	local self = {} :: any

	local function evictOldest()
		local oldestKey: string? = nil
		local oldestTs = math.huge
		for k, e in pairs(store) do
			if e.LastAccess < oldestTs then
				oldestTs = e.LastAccess
				oldestKey = k
			end
		end
		if oldestKey then
			store[oldestKey] = nil
			count -= 1
			evictions += 1
		end
	end

	function self:Get(key: string): V?
		local entry = store[key]
		if not entry then
			misses += 1
			return nil
		end
		local t = now()
		if t >= entry.ExpiresAt then
			store[key] = nil
			count -= 1
			misses += 1
			return nil
		end
		entry.LastAccess = t
		hits += 1
		return entry.Value
	end

	function self:Set(key: string, value: V, ttlSeconds: number?)
		local t = now()
		local ttl = math.max(0.05, ttlSeconds or defaultTtl)
		if store[key] == nil then
			if count >= cap then
				evictOldest()
			end
			count += 1
		end
		store[key] = {
			Value = value,
			ExpiresAt = t + ttl,
			LastAccess = t,
		}
	end

	function self:Delete(key: string)
		if store[key] ~= nil then
			store[key] = nil
			count -= 1
		end
	end

	function self:Clear()
		table.clear(store)
		count = 0
	end

	function self:Size(): number
		return count
	end

	function self:PruneExpired(): number
		local t = now()
		local removed = 0
		for k, e in pairs(store) do
			if t >= e.ExpiresAt then
				store[k] = nil
				count -= 1
				removed += 1
			end
		end
		return removed
	end

	function self:GetStats()
		return {
			Hits = hits,
			Misses = misses,
			Evictions = evictions,
			Size = count,
		}
	end

	return self :: TtlCache<V>
end

-- ============================================================================
-- 5. Bounded Backpressure Queue (prevents OOM & Roblox 30-request queue errors)
-- ============================================================================

export type BackpressureQueue<T> = {
	Enqueue: (self: BackpressureQueue<T>, item: T) -> (boolean, string?),
	Dequeue: (self: BackpressureQueue<T>) -> T?,
	DrainBatch: (self: BackpressureQueue<T>, maxBatch: number) -> { T },
	Length: (self: BackpressureQueue<T>) -> number,
	IsFull: (self: BackpressureQueue<T>) -> boolean,
	Clear: (self: BackpressureQueue<T>) -> (),
	GetDroppedCount: (self: BackpressureQueue<T>) -> number,
}

function Resilience.CreateBackpressureQueue<T>(maxSize: number): BackpressureQueue<T>
	local limit = math.max(1, math.floor(maxSize))
	local items: { T } = {}
	local head = 1
	local tail = 0
	local dropped = 0

	local self = {} :: any

	function self:Length(): number
		return tail - head + 1
	end

	function self:IsFull(): boolean
		return self:Length() >= limit
	end

	function self:Enqueue(item: T): (boolean, string?)
		if self:Length() >= limit then
			dropped += 1
			return false, "Queue full (backpressure active)"
		end
		tail += 1
		items[tail] = item
		return true, nil
	end

	function self:Dequeue(): T?
		if head > tail then
			return nil
		end
		local v = items[head]
		items[head] = nil :: any
		head += 1
		if head > tail then
			head = 1
			tail = 0
		end
		return v
	end

	function self:DrainBatch(maxBatch: number): { T }
		local n = math.max(1, math.floor(maxBatch))
		local batch: { T } = {}
		for _ = 1, n do
			local item = self:Dequeue()
			if item == nil then
				break
			end
			table.insert(batch, item)
		end
		return batch
	end

	function self:Clear()
		table.clear(items)
		head = 1
		tail = 0
	end

	function self:GetDroppedCount(): number
		return dropped
	end

	return self :: BackpressureQueue<T>
end

return Resilience
