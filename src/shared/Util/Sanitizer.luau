--!strict
--[[
	Sanitizer.luau
	STEAL & SURVIVE 2027 — Strict inbound RemoteEvent payload sanitization.
	Every client argument is treated as untrusted input.
]]

local MathUtil = require(script.Parent.MathUtil)

local Sanitizer = {}

function Sanitizer.ExpectString(value: any, maxLen: number?, minLen: number?): string?
	if type(value) ~= "string" then
		return nil
	end
	local lo = minLen or 1
	local hi = maxLen or 64
	if #value < lo or #value > hi then
		return nil
	end
	-- Reject control characters (except space)
	if string.find(value, "[%c]") ~= nil then
		return nil
	end
	return value
end

function Sanitizer.ExpectInt(value: any, minVal: number, maxVal: number): number?
	if not MathUtil.IsFiniteNumber(value) then
		return nil
	end
	local n = value :: number
	if math.floor(n) ~= n then
		return nil
	end
	if n < minVal or n > maxVal then
		return nil
	end
	return n
end

function Sanitizer.ExpectNumber(value: any, minVal: number, maxVal: number): number?
	if not MathUtil.IsFiniteNumber(value) then
		return nil
	end
	local n = value :: number
	if n < minVal or n > maxVal then
		return nil
	end
	return n
end

function Sanitizer.ExpectBool(value: any): boolean?
	if type(value) ~= "boolean" then
		return nil
	end
	return value
end

function Sanitizer.ExpectEnum(value: any, allowed: { [string]: boolean } | { string }): string?
	local s = Sanitizer.ExpectString(value, 64, 1)
	if not s then
		return nil
	end
	local tbl = allowed :: { [any]: any }
	if tbl[s] == true then
		return s
	end
	-- Backward-compatible support for sequence allowlists (e.g. { "LOW", "MEDIUM", "HIGH" })
	for i = 1, #tbl do
		if tbl[i] == s then
			return s
		end
	end
	return nil
end

function Sanitizer.ExpectStringArray(value: any, exactOrMaxLen: number, maxItemLen: number): { string }?
	if type(value) ~= "table" then
		return nil
	end
	local out: { string } = {}
	local count = 0
	for k, v in pairs(value) do
		if type(k) ~= "number" or math.floor(k) ~= k or k < 1 or k > exactOrMaxLen then
			return nil
		end
		local item = Sanitizer.ExpectString(v, maxItemLen, 1)
		if not item then
			return nil
		end
		count += 1
		out[k] = item
	end
	if count == 0 or count > exactOrMaxLen then
		return nil
	end
	-- Reject sparse arrays
	for i = 1, count do
		if out[i] == nil then
			return nil
		end
	end
	return out
end

function Sanitizer.TrimWhitespace(text: string): string
	return string.match(text, "^%s*(.-)%s*$") or ""
end

return Sanitizer
