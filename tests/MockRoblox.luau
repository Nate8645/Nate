--[[
	MockRoblox.luau
	Headless Roblox Engine Runtime Mock for executing real STEAL & SURVIVE 2027
	Luau modules inside the official Luau 0.748 CLI VM.

	NOTE: This file is test infrastructure ONLY (never shipped inside .rbxl/.rbxlx).
	Clearly distinguish local mock-runtime tests from live Roblox Studio playtests.
]]

local MockRoblox = {}

-- Signal implementation
local function newSignal()
	local sig = { _listeners = {} }
	function sig:Connect(fn)
		local conn = { Connected = true, _fn = fn }
		table.insert(self._listeners, conn)
		function conn:Disconnect()
			conn.Connected = false
		end
		return conn
	end
	function sig:Fire(...)
		local snapshot = {}
		for _, c in ipairs(self._listeners) do
			if c.Connected then
				table.insert(snapshot, c._fn)
			end
		end
		for _, fn in ipairs(snapshot) do
			fn(...)
		end
	end
	return sig
end

-- Vector3
local Vector3MT = {}
Vector3MT.__index = function(self, k)
	if k == "Magnitude" then
		return math.sqrt(self.X * self.X + self.Y * self.Y + self.Z * self.Z)
	elseif k == "Unit" then
		local m = math.sqrt(self.X * self.X + self.Y * self.Y + self.Z * self.Z)
		if m < 1e-9 then
			return setmetatable({ X = 0, Y = 0, Z = 0 }, Vector3MT)
		end
		return setmetatable({ X = self.X / m, Y = self.Y / m, Z = self.Z / m }, Vector3MT)
	end
	return nil
end
Vector3MT.__add = function(a, b)
	return setmetatable({ X = a.X + b.X, Y = a.Y + b.Y, Z = a.Z + b.Z }, Vector3MT)
end
Vector3MT.__sub = function(a, b)
	return setmetatable({ X = a.X - b.X, Y = a.Y - b.Y, Z = a.Z - b.Z }, Vector3MT)
end
Vector3MT.__mul = function(a, b)
	if type(a) == "number" then
		return setmetatable({ X = a * b.X, Y = a * b.Y, Z = a * b.Z }, Vector3MT)
	elseif type(b) == "number" then
		return setmetatable({ X = a.X * b, Y = a.Y * b, Z = a.Z * b }, Vector3MT)
	end
	return setmetatable({ X = a.X * b.X, Y = a.Y * b.Y, Z = a.Z * b.Z }, Vector3MT)
end

local Vector3Lib = {
	new = function(x, y, z)
		return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, Vector3MT)
	end,
	zero = setmetatable({ X = 0, Y = 0, Z = 0 }, Vector3MT),
	one = setmetatable({ X = 1, Y = 1, Z = 1 }, Vector3MT),
}

-- Vector2
local Vector2Lib = {
	new = function(x, y)
		return { X = x or 0, Y = y or 0 }
	end,
}

-- CFrame (accurate 3D rigid transform with 3x3 rotation matrix!)
local CFrameMT = {}
local function makeCF(x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22)
	return setmetatable({
		_pos = Vector3Lib.new(x, y, z),
		_r = { r00 or 1, r01 or 0, r02 or 0, r10 or 0, r11 or 1, r12 or 0, r20 or 0, r21 or 0, r22 or 1 },
	}, CFrameMT)
end
CFrameMT.__index = function(self, k)
	if k == "Position" then
		return self._pos
	elseif k == "X" then
		return self._pos.X
	elseif k == "Y" then
		return self._pos.Y
	elseif k == "Z" then
		return self._pos.Z
	elseif k == "RightVector" then
		local r = self._r
		return Vector3Lib.new(r[1], r[4], r[7])
	elseif k == "UpVector" then
		local r = self._r
		return Vector3Lib.new(r[2], r[5], r[8])
	elseif k == "LookVector" then
		local r = self._r
		return Vector3Lib.new(-r[3], -r[6], -r[9])
	elseif k == "Inverse" then
		return function(cf)
			local r = cf._r
			local p = cf._pos
			-- Orthonormal rigid inverse: R^T and -(R^T * p)
			local ix = -(r[1] * p.X + r[4] * p.Y + r[7] * p.Z)
			local iy = -(r[2] * p.X + r[5] * p.Y + r[8] * p.Z)
			local iz = -(r[3] * p.X + r[6] * p.Y + r[9] * p.Z)
			return makeCF(ix, iy, iz, r[1], r[4], r[7], r[2], r[5], r[8], r[3], r[6], r[9])
		end
	elseif k == "ToObjectSpace" then
		return function(cf, other)
			return cf:Inverse() * other
		end
	end
	return nil
end
CFrameMT.__mul = function(a, b)
	if getmetatable(b) == CFrameMT then
		local ar, br = a._r, b._r
		local bp = b._pos
		local px = a._pos.X + ar[1] * bp.X + ar[2] * bp.Y + ar[3] * bp.Z
		local py = a._pos.Y + ar[4] * bp.X + ar[5] * bp.Y + ar[6] * bp.Z
		local pz = a._pos.Z + ar[7] * bp.X + ar[8] * bp.Y + ar[9] * bp.Z
		return makeCF(
			px,
			py,
			pz,
			ar[1] * br[1] + ar[2] * br[4] + ar[3] * br[7],
			ar[1] * br[2] + ar[2] * br[5] + ar[3] * br[8],
			ar[1] * br[3] + ar[2] * br[6] + ar[3] * br[9],
			ar[4] * br[1] + ar[5] * br[4] + ar[6] * br[7],
			ar[4] * br[2] + ar[5] * br[5] + ar[6] * br[8],
			ar[4] * br[3] + ar[5] * br[6] + ar[6] * br[9],
			ar[7] * br[1] + ar[8] * br[4] + ar[9] * br[7],
			ar[7] * br[2] + ar[8] * br[5] + ar[9] * br[8],
			ar[7] * br[3] + ar[8] * br[6] + ar[9] * br[9]
		)
	end
	return a
end
local CFrameLib = {
	new = function(a, b, c)
		if type(a) == "table" and a.X ~= nil then
			return makeCF(a.X, a.Y, a.Z)
		end
		return makeCF(a or 0, b or 0, c or 0)
	end,
	Angles = function(rx, ry, rz)
		rx = rx or 0
		ry = ry or 0
		rz = rz or 0
		local cx, sx = math.cos(rx), math.sin(rx)
		local cy, sy = math.cos(ry), math.sin(ry)
		local cz, sz = math.cos(rz), math.sin(rz)
		-- Roblox CFrame.Angles applies Rx * Ry * Rz
		local mx = makeCF(0, 0, 0, 1, 0, 0, 0, cx, -sx, 0, sx, cx)
		local my = makeCF(0, 0, 0, cy, 0, sy, 0, 1, 0, -sy, 0, cy)
		local mz = makeCF(0, 0, 0, cz, -sz, 0, sz, cz, 0, 0, 0, 1)
		return mx * my * mz
	end,
	lookAt = function(at, target, up)
		local dx = target.X - at.X
		local dy = target.Y - at.Y
		local dz = target.Z - at.Z
		local len = math.sqrt(dx * dx + dy * dy + dz * dz)
		if len < 1e-6 then
			return makeCF(at.X, at.Y, at.Z)
		end
		-- Roblox forward = -Z axis
		local zx, zy, zz = -dx / len, -dy / len, -dz / len
		local ux, uy, uz = 0, 1, 0
		if up then
			ux, uy, uz = up.X, up.Y, up.Z
		end
		local rx = uy * zz - uz * zy
		local ry = uz * zx - ux * zz
		local rz = ux * zy - uy * zx
		local rlen = math.sqrt(rx * rx + ry * ry + rz * rz)
		if rlen < 1e-6 then
			return makeCF(at.X, at.Y, at.Z)
		end
		rx, ry, rz = rx / rlen, ry / rlen, rz / rlen
		local vx = zy * rz - zz * ry
		local vy = zz * rx - zx * rz
		local vz = zx * ry - zy * rx
		return makeCF(at.X, at.Y, at.Z, rx, vx, zx, ry, vy, zy, rz, vz, zz)
	end,
}

-- Color3 / UDim / UDim2 / Sequences
local Color3Lib = {
	fromRGB = function(r, g, b)
		return { R = (r or 0) / 255, G = (g or 0) / 255, B = (b or 0) / 255 }
	end,
	fromHSV = function(h, s, v)
		local hh = (h % 1) * 6
		local c = v * s
		local x = c * (1 - math.abs(hh % 2 - 1))
		local m = v - c
		local r, g, b = 0, 0, 0
		if hh < 1 then
			r, g, b = c, x, 0
		elseif hh < 2 then
			r, g, b = x, c, 0
		elseif hh < 3 then
			r, g, b = 0, c, x
		elseif hh < 4 then
			r, g, b = 0, x, c
		elseif hh < 5 then
			r, g, b = x, 0, c
		else
			r, g, b = c, 0, x
		end
		return { R = r + m, G = g + m, B = b + m }
	end,
	new = function(r, g, b)
		return { R = r or 0, G = g or 0, B = b or 0 }
	end,
}
local UDimLib = {
	new = function(s, o)
		return { Scale = s or 0, Offset = o or 0 }
	end,
}
local UDim2MT = {}
local function makeUDim2(xs, xo, ys, yo)
	return setmetatable(
		{ X = { Scale = xs or 0, Offset = xo or 0 }, Y = { Scale = ys or 0, Offset = yo or 0 } },
		UDim2MT
	)
end
UDim2MT.__add = function(a, b)
	return makeUDim2(
		a.X.Scale + b.X.Scale,
		a.X.Offset + b.X.Offset,
		a.Y.Scale + b.Y.Scale,
		a.Y.Offset + b.Y.Offset
	)
end
UDim2MT.__sub = function(a, b)
	return makeUDim2(
		a.X.Scale - b.X.Scale,
		a.X.Offset - b.X.Offset,
		a.Y.Scale - b.Y.Scale,
		a.Y.Offset - b.Y.Offset
	)
end
local UDim2Lib = {
	new = makeUDim2,
	fromOffset = function(x, y)
		return makeUDim2(0, x or 0, 0, y or 0)
	end,
	fromScale = function(x, y)
		return makeUDim2(x or 0, 0, y or 0, 0)
	end,
}
local ColorSequenceLib = {
	new = function(a, b)
		return { a, b }
	end,
}
local ColorSequenceKeypointLib = {
	new = function(t, c)
		return { Time = t, Value = c }
	end,
}
local NumberSequenceLib = {
	new = function(v)
		return { v }
	end,
}
local NumberSequenceKeypointLib = {
	new = function(t, v)
		return { Time = t, Value = v }
	end,
}
local NumberRangeLib = {
	new = function(a, b)
		return { Min = a, Max = b or a }
	end,
}
local TweenInfoLib = {
	new = function(...)
		return { ... }
	end,
}

-- Dynamic Enum table returning stable token objects
local enumCache = {}
local EnumLib = setmetatable({}, {
	__index = function(_, enumName)
		local group = enumCache[enumName]
		if not group then
			group = setmetatable({}, {
				__index = function(g, itemName)
					local tok = { Name = itemName, EnumType = enumName }
					rawset(g, itemName, tok)
					return tok
				end,
			})
			enumCache[enumName] = group
		end
		return group
	end,
})

-- Instance hierarchy implementation
local BASE_PART_CLASSES = {
	Part = true,
	MeshPart = true,
	SpawnLocation = true,
	WedgePart = true,
	CornerWedgePart = true,
}

local function createInstance(className, name)
	local children = {}
	local attrs = {}
	local props = {
		ClassName = className,
		Name = name or className,
		Parent = nil,
		Position = Vector3Lib.new(0, 0, 0),
		Size = Vector3Lib.new(1, 1, 1),
		CFrame = CFrameLib.new(0, 0, 0),
		PrimaryPart = nil,
		Source = "",
		Value = nil,
		Text = "",
		Transparency = 0,
		Enabled = true,
		Visible = true,
		WalkSpeed = 20,
		AssemblyLinearVelocity = Vector3Lib.new(0, 0, 0),
		AssemblyAngularVelocity = Vector3Lib.new(0, 0, 0),
		Anchored = false,
		CanCollide = true,
	}

	if className == "RemoteEvent" then
		props.OnServerEvent = newSignal()
		props.OnClientEvent = newSignal()
	elseif className == "ProximityPrompt" then
		props.Triggered = newSignal()
	elseif className == "TextButton" then
		props.Activated = newSignal()
		props.MouseEnter = newSignal()
		props.MouseLeave = newSignal()
		props.MouseButton1Down = newSignal()
		props.MouseButton1Up = newSignal()
	elseif className == "TextBox" then
		props.FocusLost = newSignal()
		props.Focused = newSignal()
	elseif className == "Sound" then
		props.Ended = newSignal()
		props.IsPlaying = false
	end

	local methods = {}
	function methods:IsA(targetClass)
		if props.ClassName == targetClass or targetClass == "Instance" then
			return true
		end
		if targetClass == "BasePart" and BASE_PART_CLASSES[props.ClassName] then
			return true
		end
		return false
	end
	function methods:FindFirstChild(childName, recursive)
		for _, c in ipairs(children) do
			if c.Name == childName then
				return c
			end
			if recursive then
				local hit = c:FindFirstChild(childName, true)
				if hit then
					return hit
				end
			end
		end
		return nil
	end
	function methods:FindFirstChildOfClass(cls)
		for _, c in ipairs(children) do
			if c.ClassName == cls then
				return c
			end
		end
		return nil
	end
	function methods:WaitForChild(childName, _timeout)
		-- Mirrors real Roblox Engine: WaitForChild(nil) or non-string throws immediately!
		if type(childName) ~= "string" then
			error(`Unable to cast value to string in WaitForChild (got {type(childName)})`)
		end
		return methods.FindFirstChild(self, childName)
	end
	function methods:GetChildren()
		local copy = {}
		for i, c in ipairs(children) do
			copy[i] = c
		end
		return copy
	end
	function methods:GetDescendants()
		local out = {}
		local function walk(list)
			for _, c in ipairs(list) do
				table.insert(out, c)
				walk(c:GetChildren())
			end
		end
		walk(children)
		return out
	end
	function methods:ClearAllChildren()
		for i = #children, 1, -1 do
			children[i].Parent = nil
		end
	end
	function methods:Destroy()
		self:ClearAllChildren()
		self.Parent = nil
	end
	function methods:SetAttribute(k, v)
		attrs[k] = v
	end
	function methods:GetAttribute(k)
		return attrs[k]
	end
	function methods:PivotTo(cf)
		props.CFrame = cf
		props.Position = cf.Position
		if props.PrimaryPart then
			props.PrimaryPart.CFrame = cf
			props.PrimaryPart.Position = cf.Position
		else
			local hrp = methods.FindFirstChild(self, "HumanoidRootPart")
			if hrp then
				hrp.CFrame = cf
				hrp.Position = cf.Position
			end
		end
	end
	function methods:GetPropertyChangedSignal(_prop)
		return newSignal()
	end
	function methods:FireClient(_targetPlayer, ...)
		if props.OnClientEvent then
			props.OnClientEvent:Fire(...)
		end
	end
	function methods:FireAllClients(...)
		if props.OnClientEvent then
			props.OnClientEvent:Fire(...)
		end
	end
	function methods:FireServer(...)
		props._lastServerFire = { ... }
		props._serverFireCount = (props._serverFireCount or 0) + 1
		if props.OnServerEvent then
			local sender = props._mockSender
			if sender then
				props.OnServerEvent:Fire(sender, ...)
			end
		end
	end
	function methods:Play()
		props.IsPlaying = true
	end
	function methods:Stop()
		props.IsPlaying = false
	end
	function methods:_removeChild(target)
		for i, c in ipairs(children) do
			if c == target then
				table.remove(children, i)
				return
			end
		end
	end
	function methods:_addChild(target)
		table.insert(children, target)
	end

	local proxy = {}
	setmetatable(proxy, {
		__index = function(_, k)
			if methods[k] ~= nil then
				return methods[k]
			end
			if props[k] ~= nil then
				return props[k]
			end
			for _, c in ipairs(children) do
				if c.Name == k then
					return c
				end
			end
			return nil
		end,
		__newindex = function(self, k, v)
			if k == "Parent" then
				local old = props.Parent
				if old == v then
					return
				end
				if old ~= nil and old._removeChild then
					old:_removeChild(self)
				end
				props.Parent = v
				if v ~= nil and v._addChild then
					v:_addChild(self)
				end
			elseif k == "CFrame" then
				props.CFrame = v
				if type(v) == "table" and v.Position then
					props.Position = v.Position
				end
			else
				props[k] = v
			end
		end,
		__tostring = function()
			return `{props.ClassName}({props.Name})`
		end,
	})
	return proxy
end

function MockRoblox.CreateEnvironment()
	local services = {}
	local tags = {}
	local playersList = {}
	local guidSeq = 0
	local delayedTasks = {}
	local capturedWarns = {}

	local gameObj = createInstance("DataModel", "Game")
	local ws = createInstance("Workspace", "Workspace")
	ws._bulkMoveCalls = 0
	ws._bulkMovedParts = 0
	function ws:BulkMoveTo(parts, cframes, _mode)
		ws._bulkMoveCalls += 1
		local n = math.min(#parts, #cframes)
		ws._bulkMovedParts += n
		for i = 1, n do
			parts[i].CFrame = cframes[i]
		end
	end
	ws.Parent = gameObj
	local terrain = createInstance("Terrain", "Terrain")
	terrain._ops = {}
	terrain.WaterColor = Color3Lib.fromRGB(12, 84, 92)
	terrain.WaterReflectance = 0.25
	terrain.WaterTransparency = 0.3
	terrain.WaterWaveSize = 0.15
	terrain.WaterWaveSpeed = 10
	function terrain:Clear()
		terrain._ops = {}
	end
	function terrain:FillBlock(cf, size, mat)
		table.insert(terrain._ops, { kind = "block", cf = cf, size = size, mat = mat })
	end
	function terrain:FillBall(pos, radius, mat)
		table.insert(terrain._ops, { kind = "ball", pos = pos, radius = radius, mat = mat })
	end
	function terrain:FillCylinder(cf, height, radius, mat)
		table.insert(
			terrain._ops,
			{ kind = "cylinder", cf = cf, height = height, radius = radius, mat = mat }
		)
	end
	function terrain:FillWedge(cf, size, mat)
		table.insert(terrain._ops, { kind = "wedge", cf = cf, size = size, mat = mat })
	end
	terrain.Parent = ws
	ws.Terrain = terrain
	services.Workspace = ws

	local function makeService(name)
		local s = createInstance(name, name)
		s.Parent = gameObj
		services[name] = s
		return s
	end

	makeService("ReplicatedStorage")
	makeService("ServerScriptService")
	makeService("ServerStorage")
	makeService("StarterGui")
	makeService("StarterPlayer")
	makeService("Lighting")
	makeService("SoundService")

	local playersSvc = makeService("Players")
	playersSvc.PlayerAdded = newSignal()
	playersSvc.PlayerRemoving = newSignal()
	function playersSvc:GetPlayers()
		local out = {}
		for i, p in ipairs(playersList) do
			out[i] = p
		end
		return out
	end
	function playersSvc:GetPlayerByUserId(uid)
		for _, p in ipairs(playersList) do
			if p.UserId == uid then
				return p
			end
		end
		return nil
	end

	local runSvc = makeService("RunService")
	runSvc.Heartbeat = newSignal()
	function runSvc:IsStudio()
		return true
	end
	function runSvc:IsServer()
		return true
	end

	local httpSvc = makeService("HttpService")
	function httpSvc:GenerateGUID(_wrap)
		guidSeq += 1
		return string.format("a1b2c3d4-%04d-4000-8000-%012d", guidSeq % 10000, guidSeq)
	end

	local collSvc = makeService("CollectionService")
	local tagAddedSignals = {}
	local tagRemovedSignals = {}
	function collSvc:GetInstanceAddedSignal(tag)
		tagAddedSignals[tag] = tagAddedSignals[tag] or newSignal()
		return tagAddedSignals[tag]
	end
	function collSvc:GetInstanceRemovedSignal(tag)
		tagRemovedSignals[tag] = tagRemovedSignals[tag] or newSignal()
		return tagRemovedSignals[tag]
	end
	function collSvc:AddTag(inst, tag)
		tags[tag] = tags[tag] or {}
		for _, existing in ipairs(tags[tag]) do
			if existing == inst then
				return
			end
		end
		table.insert(tags[tag], inst)
		if tagAddedSignals[tag] then
			tagAddedSignals[tag]:Fire(inst)
		end
	end
	function collSvc:RemoveTag(inst, tag)
		local list = tags[tag]
		if not list then
			return
		end
		for i = #list, 1, -1 do
			if list[i] == inst then
				table.remove(list, i)
				if tagRemovedSignals[tag] then
					tagRemovedSignals[tag]:Fire(inst)
				end
				break
			end
		end
	end
	function collSvc:GetTagged(tag)
		return tags[tag] or {}
	end

	local marketSvc = makeService("MarketplaceService")
	marketSvc.PromptGamePassPurchaseFinished = newSignal()
	marketSvc.ProcessReceipt = nil
	marketSvc._ownedPasses = {}
	function marketSvc:UserOwnsGamePassAsync(userId, passId)
		return marketSvc._ownedPasses[userId] ~= nil and marketSvc._ownedPasses[userId][passId] == true
	end
	function marketSvc:PromptGamePassPurchase(_player, _passId)
		return true
	end
	function marketSvc:PromptProductPurchase(_player, _prodId)
		return true
	end

	local policySvc = makeService("PolicyService")
	policySvc._override = {}
	function policySvc:GetPolicyInfoForPlayerAsync(player)
		return policySvc._override[player.UserId]
			or { ArePaidRandomItemsRestricted = false, IsPaidItemTradingAllowed = true }
	end

	local dsSvc = makeService("DataStoreService")
	function dsSvc:GetOrderedDataStore(_name)
		return {
			SetAsync = function() end,
		}
	end

	local analyticsSvc = makeService("AnalyticsService")
	function analyticsSvc:LogOnboardingFunnelStepEvent() end
	function analyticsSvc:LogEconomyEvent() end
	function analyticsSvc:LogCustomEvent() end

	local textSvc = makeService("TextService")
	function textSvc:FilterStringAsync(txt)
		return {
			GetNonChatStringForBroadcastAsync = function()
				return txt
			end,
		}
	end

	local msgSvc = makeService("MessagingService")
	function msgSvc:SubscribeAsync()
		return { Disconnect = function() end }
	end
	function msgSvc:PublishAsync() end

	local memSvc = makeService("MemoryStoreService")
	function memSvc:GetHashMap()
		local m = {}
		return {
			GetAsync = function(_, k)
				return m[k]
			end,
			UpdateAsync = function(_, k, fn)
				m[k] = fn(m[k])
				return m[k]
			end,
		}
	end
	function memSvc:GetSortedMap()
		local m = {}
		return {
			SetAsync = function(_, k, v)
				m[k] = v
			end,
			GetRangeAsync = function()
				return {}
			end,
		}
	end

	local tpSvc = makeService("TeleportService")
	tpSvc.TeleportInitFailed = newSignal()
	function tpSvc:TeleportAsync()
		return { PrivateServerId = "mock_priv" }
	end

	local locSvc = makeService("LocalizationService")
	locSvc.RobloxLocaleId = "en-us"

	local tweenSvc = makeService("TweenService")
	function tweenSvc:Create()
		return {
			Completed = newSignal(),
			Play = function() end,
		}
	end

	local uisSvc = makeService("UserInputService")
	uisSvc.InputBegan = newSignal()
	uisSvc.InputEnded = newSignal()
	uisSvc.GamepadConnected = newSignal()
	uisSvc.GamepadDisconnected = newSignal()
	uisSvc.TouchEnabled = false
	uisSvc.KeyboardEnabled = true
	uisSvc.GamepadEnabled = false
	function uisSvc:GetGamepadConnected()
		return false
	end
	function tweenSvc:SmoothDamp(current, target, velocity, smoothTime, maxSpeed, dt)
		local st = math.max(0.0001, smoothTime or 0.1)
		local delta = dt or 0.016
		local omega = 2 / st
		local x = omega * delta
		local exp = 1 / (1 + x + 0.48 * x * x + 0.235 * x * x * x)
		local change = current - target
		if maxSpeed and maxSpeed < math.huge and type(change) == "number" then
			local maxChange = maxSpeed * st
			change = math.clamp(change, -maxChange, maxChange)
		end
		local temp = (velocity + omega * change) * delta
		local newVel = (velocity - omega * temp) * exp
		local output = (current - change) + (change + temp) * exp
		return output, newVel
	end

	local runSvc = makeService("RunService")
	runSvc.Heartbeat = newSignal()
	runSvc.RenderStepped = newSignal()
	runSvc._isStudio = false
	function runSvc:IsRunning()
		return true
	end
	function runSvc:IsStudio()
		return runSvc._isStudio == true
	end
	function runSvc:IsClient()
		return false
	end
	function runSvc:IsServer()
		return true
	end
	function runSvc:BindToRenderStep() end
	function runSvc:UnbindFromRenderStep() end

	function gameObj:GetService(name)
		return services[name] or makeService(name)
	end
	function gameObj:BindToClose(_fn) end

	local taskLib = {
		wait = function(dt)
			return dt or 0.016
		end,
		spawn = function(fn, ...)
			if type(fn) == "thread" then
				coroutine.resume(fn, ...)
				return fn
			end
			-- Execute RbxUtil Signal coroutine runners inline; defer infinite server loops
			table.insert(delayedTasks, { fn = fn, args = { ... } })
			return fn
		end,
		defer = function(fn, ...)
			if type(fn) == "thread" then
				coroutine.resume(fn, ...)
				return fn
			end
			table.insert(delayedTasks, { fn = fn, args = { ... } })
			return fn
		end,
		delay = function(sec, fn, ...)
			table.insert(delayedTasks, { delay = sec, fn = fn, args = { ... } })
			return fn
		end,
		cancel = function(_thr) end,
	}

	local RandomLib = {
		new = function(_seed)
			local r = {}
			function r:NextNumber(minV, maxV)
				local a = minV or 0
				local b = maxV or 1
				return a + math.random() * (b - a)
			end
			function r:NextInteger(minV, maxV)
				return math.random(minV, maxV)
			end
			return r
		end,
	}

	local function mockTypeof(v)
		if type(v) == "table" then
			local mt = getmetatable(v)
			if mt == Vector3MT then
				return "Vector3"
			end
			if mt == CFrameMT then
				return "CFrame"
			end
			-- Use pcall/rawget because strict classes like RbxUtil Signal error on unknown __index keys
			local okCls, cls = pcall(function()
				return v.ClassName
			end)
			if okCls and type(cls) == "string" then
				local okIsA, isAFn = pcall(function()
					return v.IsA
				end)
				if okIsA and type(isAFn) == "function" then
					return "Instance"
				end
			end
			if rawget(v, "Connected") ~= nil and type(rawget(v, "Disconnect")) == "function" then
				return "RBXScriptConnection"
			end
		end
		return typeof(v)
	end

	local moduleCache = {}
	local customEnv

	local function rbxRequire(modInst)
		if moduleCache[modInst] ~= nil then
			return moduleCache[modInst]
		end
		assert(
			type(modInst) == "table" and modInst.ClassName == "ModuleScript",
			`Invalid require target: {tostring(modInst)}`
		)
		local chunk, err = loadstring(modInst.Source, `@{modInst.Name}.luau`)
		if not chunk then
			error(`Syntax error compiling {modInst.Name}: {tostring(err)}`)
		end
		local modEnv = setmetatable({ script = modInst }, { __index = customEnv })
		setfenv(chunk, modEnv)
		local result = chunk()
		moduleCache[modInst] = result
		return result
	end

	customEnv = setmetatable({
		game = gameObj,
		workspace = ws,
		Instance = { new = createInstance },
		Vector3 = Vector3Lib,
		Vector2 = Vector2Lib,
		CFrame = CFrameLib,
		Color3 = Color3Lib,
		UDim = UDimLib,
		UDim2 = UDim2Lib,
		ColorSequence = ColorSequenceLib,
		ColorSequenceKeypoint = ColorSequenceKeypointLib,
		NumberSequence = NumberSequenceLib,
		NumberSequenceKeypoint = NumberSequenceKeypointLib,
		NumberRange = NumberRangeLib,
		TweenInfo = TweenInfoLib,
		Random = RandomLib,
		Enum = EnumLib,
		task = taskLib,
		typeof = mockTypeof,
		time = os.clock,
		tick = os.clock,
		require = rbxRequire,
		warn = function(...)
			local parts = {}
			for i = 1, select("#", ...) do
				parts[i] = tostring(select(i, ...))
			end
			table.insert(capturedWarns, table.concat(parts, " "))
		end,
	}, { __index = getfenv(0) })

	local function addMockPlayer(userId, name, pos)
		local p = createInstance("Player", name)
		p.UserId = userId
		p.DisplayName = name
		p.Kicked = false
		p.KickReason = nil
		p._friends = {}
		function p:Kick(reason)
			p.Kicked = true
			p.KickReason = reason
		end
		function p:IsFriendsWith(otherUserId)
			return p._friends[otherUserId] == true
		end
		function p:SetFriendForTesting(otherUserId, isFriend)
			p._friends[otherUserId] = isFriend == true
		end
		p._streamRequests = {}
		function p:RequestStreamAroundAsync(targetPos)
			table.insert(p._streamRequests, targetPos)
		end

		local pgui = createInstance("PlayerGui", "PlayerGui")
		pgui.Parent = p

		local char = createInstance("Model", name)
		local hrp = createInstance("Part", "HumanoidRootPart")
		local spawnPos = pos or Vector3Lib.new(0, 4, 0)
		hrp.CFrame = CFrameLib.new(spawnPos)
		hrp.Parent = char
		local hum = createInstance("Humanoid", "Humanoid")
		hum.WalkSpeed = 20
		hum._lastState = nil
		function hum:ChangeState(st)
			hum._lastState = st
		end
		hum.Parent = char
		char.PrimaryPart = hrp
		char.Parent = ws
		p.Character = char
		p.CharacterAdded = newSignal()
		p.Parent = playersSvc

		table.insert(playersList, p)
		return p
	end

	local function removeMockPlayer(userId)
		for i, p in ipairs(playersList) do
			if p.UserId == userId then
				p.Parent = nil
				if p.Character then
					p.Character:Destroy()
				end
				table.remove(playersList, i)
				return
			end
		end
	end

	local function mountSourceTree(entries)
		for _, entry in ipairs(entries) do
			local parts = string.split(entry.path, "/")
			local parent = gameObj:GetService(parts[1])
			for i = 2, #parts - 1 do
				local child = parent:FindFirstChild(parts[i])
				if not child then
					child = createInstance("Folder", parts[i])
					child.Parent = parent
				end
				parent = child
			end
			local leafName = parts[#parts]
			local existing = parent:FindFirstChild(leafName)
			if existing and existing.ClassName == "Folder" and entry.className ~= "Folder" then
				existing.ClassName = entry.className
				existing.Source = entry.source
			else
				local inst = createInstance(entry.className, leafName)
				inst.Source = entry.source
				inst.Parent = parent
			end
		end
	end

	local function runScript(scriptInst)
		assert(
			type(scriptInst) == "table"
				and (scriptInst.ClassName == "Script" or scriptInst.ClassName == "LocalScript"),
			`Invalid script target: {tostring(scriptInst)}`
		)
		local chunk, err = loadstring(scriptInst.Source, `@{scriptInst.Name}.luau`)
		if not chunk then
			error(`Syntax error compiling {scriptInst.Name}: {tostring(err)}`)
		end
		local sEnv = setmetatable({ script = scriptInst }, { __index = customEnv })
		setfenv(chunk, sEnv)
		return chunk()
	end

	return {
		game = gameObj,
		workspace = ws,
		env = customEnv,
		require = rbxRequire,
		runScript = runScript,
		mountSourceTree = mountSourceTree,
		addMockPlayer = addMockPlayer,
		removeMockPlayer = removeMockPlayer,
		getDelayedTasks = function()
			return delayedTasks
		end,
		clearDelayedTasks = function()
			table.clear(delayedTasks)
		end,
		getWarns = function()
			return capturedWarns
		end,
		clearWarns = function()
			table.clear(capturedWarns)
		end,
		Vector3 = Vector3Lib,
		CFrame = CFrameLib,
		Enum = EnumLib,
	}
end

return MockRoblox
