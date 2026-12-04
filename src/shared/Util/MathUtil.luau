--!strict
--[[
	MathUtil.luau
	STEAL & SURVIVE 2027 — Safe numeric validation, formatting & weighted sampling.
	Guards against NaN, +/-Inf, negative injection, and floating-point overflow.
]]

local MathUtil = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi" }

function MathUtil.IsFiniteNumber(value: any): boolean
	if type(value) ~= "number" then
		return false
	end
	if value ~= value then -- NaN check
		return false
	end
	if value == math.huge or value == -math.huge then
		return false
	end
	return true
end

function MathUtil.IsPositiveFinite(value: any): boolean
	return MathUtil.IsFiniteNumber(value) and (value :: number) > 0
end

function MathUtil.IsNonNegativeFinite(value: any): boolean
	return MathUtil.IsFiniteNumber(value) and (value :: number) >= 0
end

function MathUtil.SafeAdd(current: number, delta: number, maxCap: number?): number
	if not MathUtil.IsFiniteNumber(current) then
		current = 0
	end
	if not MathUtil.IsFiniteNumber(delta) then
		return current
	end
	local result = current + delta
	if result < 0 then
		result = 0
	end
	local cap = maxCap or 1e15
	if result > cap then
		result = cap
	end
	return result
end

function MathUtil.FormatCompact(amount: number): string
	if not MathUtil.IsFiniteNumber(amount) then
		return "0"
	end
	local negative = amount < 0
	local absVal = math.abs(amount)
	if absVal < 1000 then
		local rounded = math.floor(absVal + 0.0001)
		return if negative then `-{rounded}` else tostring(rounded)
	end

	local tier = 1
	while absVal >= 1000 and tier < #SUFFIXES do
		absVal /= 1000
		tier += 1
	end

	local formatted: string
	if absVal >= 100 then
		formatted = string.format("%.0f%s", absVal, SUFFIXES[tier])
	elseif absVal >= 10 then
		formatted = string.format("%.1f%s", absVal, SUFFIXES[tier])
	else
		formatted = string.format("%.2f%s", absVal, SUFFIXES[tier])
	end
	-- Strip trailing .0 / .00 for clean HUD readability
	formatted = string.gsub(formatted, "%.0+([A-Za-z]+)$", "%1")
	return if negative then `-{formatted}` else formatted
end

function MathUtil.FormatTimer(seconds: number): string
	if not MathUtil.IsFiniteNumber(seconds) or seconds <= 0 then
		return "0s"
	end
	local total = math.ceil(seconds)
	local mins = math.floor(total / 60)
	local secs = total % 60
	if mins > 0 then
		return string.format("%d:%02d", mins, secs)
	end
	return `{secs}s`
end

export type WeightedEntry<T> = {
	Item: T,
	Weight: number,
}

function MathUtil.PickWeighted<T>(entries: { WeightedEntry<T> }, roll01: number?): T?
	local totalWeight = 0
	for _, entry in ipairs(entries) do
		if MathUtil.IsPositiveFinite(entry.Weight) then
			totalWeight += entry.Weight
		end
	end
	if totalWeight <= 0 then
		return nil
	end

	local r = if roll01 ~= nil then math.clamp(roll01, 0, 0.9999999) else math.random()
	local target = r * totalWeight
	local cumulative = 0
	for _, entry in ipairs(entries) do
		if MathUtil.IsPositiveFinite(entry.Weight) then
			cumulative += entry.Weight
			if target <= cumulative then
				return entry.Item
			end
		end
	end

	return entries[#entries].Item
end

function MathUtil.DistanceXZ(x1: number, z1: number, x2: number, z2: number): number
	local dx = x1 - x2
	local dz = z1 - z2
	return math.sqrt(dx * dx + dz * dz)
end

return MathUtil
