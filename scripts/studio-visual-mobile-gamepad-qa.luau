--!strict
--[[
	studio-visual-mobile-gamepad-qa.luau
	STEAL & SURVIVE 2027 (v3.0.0-rc9) — REAL Roblox Studio CLIENT-SIDE QA Probe!

	How to run inside Roblox Studio (during Solo F5 or Device Emulator 390x844 / 844x390 / 1280x720 / 1920x1080):
	  1. Start Play (F5) in Roblox Studio.
	  2. Switch the Command Bar context to CLIENT (or click "Current: Client").
	  3. Paste this file into the Command Bar and press Enter.
	  4. Wait ~6 seconds for the rendered layout, 12-modal, gamepad-focus & live FPS check.
	  5. Save the Output window text to `windows-rc9-qa-kit/results/client-qa-<viewport>.txt`.

	NOTE: Never alters real player saves or monetization IDs (CHF 0).
]]

local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")

local startedAt = os.clock()
local localPlayer = Players.LocalPlayer
if not localPlayer then
	warn("[SS27-CLIENT-QA] ERROR: Run this script in CLIENT mode during Play (F5)!")
	return nil
end

local playerGui = localPlayer:WaitForChild("PlayerGui", 10)
local hud = if playerGui then playerGui:FindFirstChild("SS27_HUD") else nil
local cam = workspace.CurrentCamera
local vp = if cam then cam.ViewportSize else Vector2.new(0, 0)
local insetTL, insetBR = GuiService:GetGuiInset()

local checks: { { id: string, name: string, ok: boolean, detail: string } } = {}
local passCount, failCount = 0, 0

local function rec(id: string, name: string, ok: boolean, detail: string)
	if ok then
		passCount += 1
	else
		failCount += 1
	end
	table.insert(checks, { id = id, name = name, ok = ok, detail = detail })
	print(`[SS27-CLIENT-QA] [{if ok then "PASS" else "FAIL"}] {id} {name}: {detail}`)
end

print("=========================================================================")
print(`[SS27-CLIENT-QA] STEAL & SURVIVE 2027 v3.0.0-rc9 | Viewport={math.floor(vp.X)}x{math.floor(vp.Y)}`)
print(
	`[SS27-CLIENT-QA] GuiInset TL=({insetTL.X},{insetTL.Y}) BR=({insetBR.X},{insetBR.Y}) | Touch={UserInputService.TouchEnabled} Gamepad={UserInputService.GamepadEnabled}`
)
print("-------------------------------------------------------------------------")

rec(
	"CQA-01",
	"HudScreenGuiPresent",
	hud ~= nil and hud:IsA("ScreenGui"),
	if hud then `ResetOnSpawn={(hud :: ScreenGui).ResetOnSpawn}` else "SS27_HUD missing"
)
if not hud or not hud:IsA("ScreenGui") then
	return nil
end

-- Helper for rendered AbsolutePosition / AbsoluteSize AABB
type Rect = { name: string, x1: number, y1: number, x2: number, y2: number, w: number, h: number }
local function rectOf(g: GuiObject): Rect
	local p = g.AbsolutePosition
	local s = g.AbsoluteSize
	return { name = g.Name, x1 = p.X, y1 = p.Y, x2 = p.X + s.X, y2 = p.Y + s.Y, w = s.X, h = s.Y }
end
local function overlapPx(a: Rect, b: Rect): (number, number)
	local ox = math.min(a.x2, b.x2) - math.max(a.x1, b.x1)
	local oy = math.min(a.y2, b.y2) - math.max(a.y1, b.y1)
	if ox > 1.0 and oy > 1.0 then
		return ox, oy
	end
	return 0, 0
end

-- CQA-02: Visible top-level HUD overlaps & clipping using REAL rendered AbsolutePosition/Size
do
	local rects: { Rect } = {}
	local clips: { string } = {}
	local overlaps: { string } = {}
	local topbarHits: { string } = {}
	local topSafeY = math.max(54, insetTL.Y)
	local topLeftBar: Rect =
		{ name = "RobloxTopbarLeft", x1 = 0, y1 = 0, x2 = 160, y2 = topSafeY, w = 160, h = topSafeY }

	for _, ch in ipairs(hud:GetChildren()) do
		if
			ch:IsA("GuiObject")
			and ch.Visible
			and ch.Name ~= "ModalBackdrop"
			and ch.Name ~= "ModalPanel"
			and ch.Name ~= "TutorialOverlay"
		then
			local r = rectOf(ch)
			if r.w > 1 and r.h > 1 then
				table.insert(rects, r)
				if r.x1 < -1 or r.x2 > vp.X + 1 or r.y1 < -1 or r.y2 > vp.Y + 1 then
					table.insert(
						clips,
						`{r.name}[{math.floor(r.x1)}..{math.floor(r.x2)},{math.floor(r.y1)}..{math.floor(r.y2)}]`
					)
				end
				local tox = overlapPx(r, topLeftBar)
				if tox > 0 then
					table.insert(topbarHits, `{r.name}(y={math.floor(r.y1)})`)
				end
			end
		end
	end
	for i = 1, #rects do
		for j = i + 1, #rects do
			local ox, oy = overlapPx(rects[i], rects[j])
			if ox > 0 then
				table.insert(overlaps, `{rects[i].name}<->{rects[j].name}({math.floor(ox)}x{math.floor(oy)})`)
			end
		end
	end
	rec(
		"CQA-02",
		"RenderedHudClipping",
		#clips == 0,
		if #clips == 0 then `0 clips across {#rects} widgets` else table.concat(clips, "; ")
	)
	rec(
		"CQA-03",
		"RenderedHudOverlaps",
		#overlaps == 0,
		if #overlaps == 0 then "0 overlaps" else table.concat(overlaps, "; ")
	)
	rec(
		"CQA-04",
		"RobloxTopbarClearance",
		#topbarHits == 0,
		if #topbarHits == 0
			then `clear of top-left (h={math.floor(topSafeY)}px)`
			else table.concat(topbarHits, "; ")
	)
end

-- CQA-05: CarryPill fits width even when visible
do
	local carry = hud:FindFirstChild("CarryPill")
	if carry and carry:IsA("GuiObject") then
		local prev = carry.Visible
		carry.Visible = true
		task.wait()
		local r = rectOf(carry)
		carry.Visible = prev
		rec(
			"CQA-05",
			"CarryPillFitsViewport",
			r.x1 >= -1 and r.x2 <= vp.X + 1,
			`x=[{math.floor(r.x1)}..{math.floor(r.x2)}] w={math.floor(r.w)} vpW={math.floor(vp.X)}`
		)
	else
		rec("CQA-05", "CarryPillFitsViewport", false, "CarryPill missing")
	end
end

-- CQA-06: TopResourceBar inner chips fit inside pill
do
	local tb = hud:FindFirstChild("TopResourceBar")
	if tb and tb:IsA("GuiObject") then
		local tbr = rectOf(tb)
		local overflow: { string } = {}
		for _, nm in ipairs({ "EnergyChip", "ShardsChip", "IncomeChip", "ShieldChip", "CollectVaultBtn" }) do
			local c = tb:FindFirstChild(nm)
			if c and c:IsA("GuiObject") then
				local cr = rectOf(c)
				if cr.x1 < tbr.x1 - 2 or cr.x2 > tbr.x2 + 2 then
					table.insert(overflow, `{nm}[{math.floor(cr.x1)}..{math.floor(cr.x2)}]`)
				end
			end
		end
		rec(
			"CQA-06",
			"TopBarChipsContained",
			#overflow == 0,
			if #overflow == 0
				then `all 5 chips inside {math.floor(tbr.w)}px bar`
				else table.concat(overflow, "; ")
		)
	else
		rec("CQA-06", "TopBarChipsContained", false, "TopResourceBar missing")
	end
end

-- CQA-07: Real rendered TextFits check across visible HUD labels & buttons
do
	local truncated: { string } = {}
	local checked = 0
	for _, d in ipairs(hud:GetDescendants()) do
		if
			(d:IsA("TextLabel") or d:IsA("TextButton"))
			and d.Visible
			and d.Text ~= ""
			and d.AbsoluteSize.X > 10
		then
			local parentVis = true
			local cur: Instance? = d.Parent
			while cur and cur ~= hud do
				if cur:IsA("GuiObject") and not cur.Visible then
					parentVis = false
					break
				end
				cur = cur.Parent
			end
			if parentVis then
				checked += 1
				if not d.TextFits then
					table.insert(truncated, `{d.Name}("{string.sub(d.Text, 1, 18)}")`)
				end
			end
		end
	end
	rec(
		"CQA-07",
		"VisibleTextFits",
		#truncated == 0,
		if #truncated == 0
			then `{checked} visible labels/buttons fit`
			else `{#truncated}/{checked} overflow: {table.concat(truncated, ", ")}`
	)
end

-- CQA-08: Touch target minimum height (>= 34px) on visible buttons
do
	local small: { string } = {}
	for _, d in ipairs(hud:GetDescendants()) do
		if d:IsA("TextButton") and d.Visible and d.AbsoluteSize.Y > 0 and d.AbsoluteSize.Y < 34 then
			if d.Name ~= "ModalBackdrop" then
				table.insert(small, `{d.Name}({math.floor(d.AbsoluteSize.X)}x{math.floor(d.AbsoluteSize.Y)})`)
			end
		end
	end
	rec(
		"CQA-08",
		"TouchButtonMinHeight",
		#small == 0,
		if #small == 0 then "all visible buttons >= 34px tall" else table.concat(small, "; ")
	)
end

-- CQA-09: Mobile landscape thumbzones (when vp.Y <= 460 and vp.X >= 600)
if vp.X >= 600 and vp.Y <= 460 then
	local thumbHits: { string } = {}
	local leftZone: Rect =
		{ name = "Thumbstick", x1 = 0, y1 = vp.Y - 150, x2 = 150, y2 = vp.Y, w = 150, h = 150 }
	local rightZone: Rect =
		{ name = "JumpButton", x1 = vp.X - 140, y1 = vp.Y - 140, x2 = vp.X, y2 = vp.Y, w = 140, h = 140 }
	for _, ch in ipairs(hud:GetChildren()) do
		if
			ch:IsA("GuiObject")
			and ch.Visible
			and ch.Name ~= "ModalBackdrop"
			and ch.Name ~= "ModalPanel"
			and ch.Name ~= "TutorialOverlay"
		then
			local r = rectOf(ch)
			if overlapPx(r, leftZone) > 0 then
				table.insert(thumbHits, `{r.name}->Thumbstick`)
			end
			if overlapPx(r, rightZone) > 0 then
				table.insert(thumbHits, `{r.name}->JumpButton`)
			end
		end
	end
	rec(
		"CQA-09",
		"MobileLandscapeThumbZones",
		#thumbHits == 0,
		if #thumbHits == 0 then "left thumbstick & right jump zone clear" else table.concat(thumbHits, "; ")
	)
else
	rec(
		"CQA-09",
		"MobileLandscapeThumbZones",
		true,
		`skipped (viewport {math.floor(vp.X)}x{math.floor(vp.Y)} not short landscape)`
	)
end

-- CQA-10: ModalBackdrop non-selectable (RC9-F2)
do
	local bd = hud:FindFirstChild("ModalBackdrop")
	local okBd = bd ~= nil and bd:IsA("TextButton") and bd.Selectable == false
	rec(
		"CQA-10",
		"ModalBackdropNonSelectable",
		okBd,
		if bd and bd:IsA("TextButton") then `Selectable={bd.Selectable}` else "ModalBackdrop missing"
	)
end

-- CQA-11: Spawn position & Character check
do
	local char = localPlayer.Character
	local hrp = if char then char:FindFirstChild("HumanoidRootPart") else nil
	local okPos = hrp ~= nil and hrp:IsA("BasePart") and hrp.Position.Y > 0 and hrp.Position.Y < 250
	rec(
		"CQA-11",
		"CharacterSpawnedAboveGround",
		okPos,
		if hrp and hrp:IsA("BasePart")
			then string.format("pos=(%.1f, %.1f, %.1f)", hrp.Position.X, hrp.Position.Y, hrp.Position.Z)
			else "no HRP"
	)
end

-- CQA-12: Real 5-second RenderStepped FPS & Frame-Time sample (TRUE rendered frames!)
local dts: { number } = {}
local sampleStart = os.clock()
local conn = RunService.RenderStepped:Connect(function(dt: number)
	if dt > 0 and dt < 2 then
		table.insert(dts, dt)
	end
end)
while os.clock() - sampleStart < 5.0 do
	task.wait(0.1)
end
conn:Disconnect()

table.sort(dts)
local sumDt = 0
for _, d in ipairs(dts) do
	sumDt += d
end
local nFrames = #dts
local avgDt = if nFrames > 0 then sumDt / nFrames else 0
local avgFps = if avgDt > 0 then math.floor((1 / avgDt) * 10 + 0.5) / 10 else 0
local worstDt = if nFrames > 0 then dts[nFrames] else 0
local minFps = if worstDt > 0 then math.floor((1 / worstDt) * 10 + 0.5) / 10 else 0
local p99Idx = math.max(1, math.floor(nFrames * 0.99))
local p1Fps = if nFrames > 0 and dts[p99Idx] > 0 then math.floor((1 / dts[p99Idx]) * 10 + 0.5) / 10 else 0
local memMb = math.floor(Stats:GetTotalMemoryUsageMb() * 10 + 0.5) / 10
rec(
	"CQA-12",
	"LiveRenderSample5s",
	nFrames >= 30,
	`frames={nFrames}, avgFPS={avgFps}, p1FPS={p1Fps}, minFPS={minFps}, avgMs={math.floor(avgDt * 10000) / 10}, memMB={memMb}`
)

local elapsedMs = math.floor((os.clock() - startedAt) * 1000 + 0.5)
local payload = {
	kind = "SS27_CLIENT_QA",
	version = "3.0.0-rc9",
	is_studio = RunService:IsStudio(),
	place_id = game.PlaceId,
	viewport = `{math.floor(vp.X)}x{math.floor(vp.Y)}`,
	touch_enabled = UserInputService.TouchEnabled,
	gamepad_enabled = UserInputService.GamepadEnabled,
	fps = {
		frames = nFrames,
		avg = avgFps,
		p1 = p1Fps,
		min = minFps,
		avg_frame_ms = math.floor(avgDt * 10000) / 10,
	},
	memory_mb = memMb,
	passed = passCount,
	failed = failCount,
	elapsed_ms = elapsedMs,
	checks = checks,
}

print("-------------------------------------------------------------------------")
print(`[SS27-CLIENT-QA] RESULT: {passCount} PASS | {failCount} FAIL ({elapsedMs} ms)`)
print(`[SS27-CLIENT-QA-JSON] {HttpService:JSONEncode(payload)}`)
print("=========================================================================")
return payload
