--!strict
--[[
	ObjectPool.luau
	STEAL & SURVIVE 2027 (v2.0.0-rc1) — Generic Zero-Spike Object Pool.

	Designed for mobile performance (30–60 FPS targets on low-end smartphones):
	reuses VFX parts, floating damage/gain labels, confetti particles, and
	transient Lua tables instead of allocating & garbage-collecting every frame.
]]

export type PoolConfig<T> = {
	Name: string,
	Create: () -> T,
	Reset: ((item: T) -> ())?,
	DestroyItem: ((item: T) -> ())?,
	InitialSize: number?,
	MaxSize: number?,
}

export type PoolMetrics = {
	Name: string,
	Available: number,
	InUse: number,
	MaxSize: number,
	TotalCreated: number,
	TotalReused: number,
	TotalDiscarded: number,
	ReuseRatio: number,
}

export type Pool<T> = {
	Acquire: (self: Pool<T>) -> T,
	Release: (self: Pool<T>, item: T) -> boolean,
	Prewarm: (self: Pool<T>, count: number) -> (),
	Clear: (self: Pool<T>) -> (),
	GetMetrics: (self: Pool<T>) -> PoolMetrics,
}

local ObjectPool = {}

function ObjectPool.new<T>(cfg: PoolConfig<T>): Pool<T>
	local name = cfg.Name
	local createFn = cfg.Create
	local resetFn = cfg.Reset
	local destroyFn = cfg.DestroyItem
	local maxSize = math.max(1, math.floor(cfg.MaxSize or 64))

	local freeList: { T } = {}
	local activeSet: { [any]: boolean } = {}
	local inUse = 0
	local totalCreated = 0
	local totalReused = 0
	local totalDiscarded = 0

	local self = {} :: any

	function self:Prewarm(count: number)
		local target = math.min(maxSize, math.max(0, math.floor(count)))
		while #freeList < target do
			local obj = createFn()
			totalCreated += 1
			table.insert(freeList, obj)
		end
	end

	function self:Acquire(): T
		local obj: T
		local n = #freeList
		if n > 0 then
			obj = freeList[n]
			freeList[n] = nil :: any
			totalReused += 1
		else
			obj = createFn()
			totalCreated += 1
		end
		activeSet[obj] = true
		inUse += 1
		return obj
	end

	function self:Release(item: T): boolean
		-- Guard against double-release corruption!
		if not activeSet[item] then
			return false
		end
		activeSet[item] = nil
		inUse = math.max(0, inUse - 1)
		if resetFn then
			pcall(resetFn, item)
		end
		if #freeList < maxSize then
			table.insert(freeList, item)
		else
			totalDiscarded += 1
			if destroyFn then
				pcall(destroyFn, item)
			end
		end
		return true
	end

	function self:Clear()
		if destroyFn then
			for _, obj in ipairs(freeList) do
				pcall(destroyFn, obj)
			end
		end
		table.clear(freeList)
		table.clear(activeSet)
		inUse = 0
	end

	function self:GetMetrics(): PoolMetrics
		local totalAcq = totalCreated + totalReused
		return {
			Name = name,
			Available = #freeList,
			InUse = inUse,
			MaxSize = maxSize,
			TotalCreated = totalCreated,
			TotalReused = totalReused,
			TotalDiscarded = totalDiscarded,
			ReuseRatio = if totalAcq > 0 then totalReused / totalAcq else 0,
		}
	end

	if cfg.InitialSize and cfg.InitialSize > 0 then
		self:Prewarm(cfg.InitialSize)
	end

	return self :: Pool<T>
end

return ObjectPool
