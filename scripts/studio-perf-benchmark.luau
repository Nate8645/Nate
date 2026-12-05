--!strict
--[[
	studio-perf-benchmark.luau
	STEAL & SURVIVE 2027 (v3.0.0-rc9) — REAL 30-SECOND HARDWARE PERFORMANCE LOGGER!

	Run in Roblox Studio CLIENT Command Bar on target Windows 11 PC:
	  Hardware profile: AMD Athlon 3000G (2C/4T) · 8 GB DDR4 · NVIDIA GT 1030 · Windows 11 · NVMe SSD
	  Suggested runs:
	    1. 1280x720  Low graphics    -> save Output as `results/perf-720p-low.txt`
	    2. 1280x720  Medium graphics -> save Output as `results/perf-720p-med.txt`
	    3. 1920x1080 Low graphics    -> save Output as `results/perf-1080p-low.txt`
	    4. 1920x1080 Medium graphics -> save Output as `results/perf-1080p-med.txt`
	  (Walk around spawn, open base, trigger dash, open panels, or fight boss while sampling!)
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local DURATION_SEC = 30.0
local cam = workspace.CurrentCamera
local vp = if cam then cam.ViewportSize else Vector2.new(0, 0)
local quality = "Unknown"
pcall(function()
	quality = tostring((UserSettings():GetService("UserGameSettings") :: any).SavedQualityLevel)
end)

print("=========================================================================")
print(`[SS27-PERF] Starting {DURATION_SEC}s REAL hardware benchmark (move around / fight boss now!)...`)
print(
	`[SS27-PERF] Viewport={math.floor(vp.X)}x{math.floor(vp.Y)} | Quality={quality} | Players={#Players:GetPlayers()}`
)

local dts: { number } = {}
local memSamples: { number } = {}
local t0 = os.clock()
local nextMemAt = t0
local conn = RunService.RenderStepped:Connect(function(dt: number)
	if dt > 0 and dt < 5 then
		table.insert(dts, dt)
	end
	local now = os.clock()
	if now >= nextMemAt then
		nextMemAt = now + 1.0
		table.insert(memSamples, Stats:GetTotalMemoryUsageMb())
	end
end)

while os.clock() - t0 < DURATION_SEC do
	task.wait(0.25)
end
conn:Disconnect()

table.sort(dts)
local n = #dts
local sumDt = 0
for _, d in ipairs(dts) do
	sumDt += d
end
local avgDt = if n > 0 then sumDt / n else 0
local p95Dt = if n > 0 then dts[math.max(1, math.floor(n * 0.95))] else 0
local p99Dt = if n > 0 then dts[math.max(1, math.floor(n * 0.99))] else 0
local maxDt = if n > 0 then dts[n] else 0

local peakMem, sumMem = 0, 0
for _, m in ipairs(memSamples) do
	sumMem += m
	if m > peakMem then
		peakMem = m
	end
end
local avgMem = if #memSamples > 0 then sumMem / #memSamples else 0

local parts = 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("BasePart") then
		parts += 1
	end
end
local streaming = false
pcall(function()
	streaming = workspace.StreamingEnabled
end)

local function round1(x: number): number
	return math.floor(x * 10 + 0.5) / 10
end

local payload = {
	kind = "SS27_PERF_BENCH",
	version = "3.0.0-rc9",
	duration_sec = round1(os.clock() - t0),
	viewport = `{math.floor(vp.X)}x{math.floor(vp.Y)}`,
	quality_level = quality,
	players_in_server = #Players:GetPlayers(),
	workspace_parts = parts,
	streaming_enabled = streaming,
	frames = n,
	fps_avg = if avgDt > 0 then round1(1 / avgDt) else 0,
	fps_p5_low = if p95Dt > 0 then round1(1 / p95Dt) else 0,
	fps_p1_low = if p99Dt > 0 then round1(1 / p99Dt) else 0,
	fps_min = if maxDt > 0 then round1(1 / maxDt) else 0,
	frametime_avg_ms = round1(avgDt * 1000),
	frametime_p99_ms = round1(p99Dt * 1000),
	frametime_max_ms = round1(maxDt * 1000),
	memory_avg_mb = round1(avgMem),
	memory_peak_mb = round1(peakMem),
	note = "Record Windows Task Manager CPU% / GPU% / System RAM alongside this JSON.",
}

print(
	`[SS27-PERF] DONE: avg={payload.fps_avg} FPS | 1% low={payload.fps_p1_low} FPS | min={payload.fps_min} FPS | avgMs={payload.frametime_avg_ms} | peakMem={payload.memory_peak_mb} MB | parts={parts}`
)
print(`[SS27-PERF-JSON] {HttpService:JSONEncode(payload)}`)
print("=========================================================================")
return payload
