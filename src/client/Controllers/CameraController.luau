--!strict
--[[
	CameraController.luau
	STEAL & SURVIVE 2027 (v2.3.0-rc1 — NEXT GENERATION VISUAL EXPERIENCE)
	Optional, smooth, comfort-first camera presentation controller.

	STRICT PLAYER-CONTROL GUARANTEES:
	  • NEVER permanently locks or hijacks the player's camera
	  • Always restores Enum.CameraType.Custom on completion, cancellation, or error
	  • Respects ReducedMotion (disables sweeping motion automatically)
	  • Zero sudden jarring camera shake
	  • Maximum single cinematic duration capped at MAX_TRANSITION_SEC (4.0 s)
]]

local TweenService = game:GetService("TweenService")

local CameraController = {}

export type CameraMode = "Default" | "Inspect" | "Evolution" | "BaseShowcase" | "Intro" | "Victory"

local MAX_TRANSITION_SEC = 4.0

-- v3.0.0-rc3.1: Comfort-first third-person avatar framing (standard R6/R15 avatars stay 100% undistorted!)
-- Replaces Roblox's 128..400-stud max zoom & 70-deg wide FOV so avatars read warmly & heroically beside pets/bases.
local COMFORT_FOV = 62
local COMFORT_MIN_ZOOM = 7
local COMFORT_MAX_ZOOM = 38
local COMFORT_CAMERA_OFFSET = Vector3.new(0, 0.75, 0)

local currentMode: CameraMode = "Default"
local reducedMotion = false
local activeToken = 0
local savedFov = COMFORT_FOV
local lastFocusPos: Vector3? = nil
local restoreCount = 0

local function getCamera(): Camera?
	return workspace.CurrentCamera
end

function CameraController.GetComfortFramingConfig(): {
	FieldOfView: number,
	MinZoom: number,
	MaxZoom: number,
	CameraOffsetY: number,
}
	return {
		FieldOfView = COMFORT_FOV,
		MinZoom = COMFORT_MIN_ZOOM,
		MaxZoom = COMFORT_MAX_ZOOM,
		CameraOffsetY = COMFORT_CAMERA_OFFSET.Y,
	}
end

--- Applies comfortable, player-controlled camera framing without distorting standard R6/R15 avatars.
function CameraController.ApplyComfortFraming(player: Player?)
	savedFov = COMFORT_FOV
	local cam = getCamera()
	if cam then
		pcall(function()
			cam.CameraType = Enum.CameraType.Custom
			cam.FieldOfView = COMFORT_FOV
		end)
	end
	if player then
		pcall(function()
			player.CameraMinZoomDistance = COMFORT_MIN_ZOOM
			player.CameraMaxZoomDistance = COMFORT_MAX_ZOOM
		end)
		local char = player.Character
		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then
				pcall(function()
					hum.CameraOffset = COMFORT_CAMERA_OFFSET
				end)
			end
		end
	end
end

function CameraController.SetReducedMotion(enabled: boolean)
	reducedMotion = enabled
	if enabled and currentMode ~= "Default" then
		CameraController.RestoreDefaultCamera()
	end
end

function CameraController.IsReducedMotion(): boolean
	return reducedMotion
end

function CameraController.GetMode(): CameraMode
	return currentMode
end

function CameraController.GetLastFocus(): Vector3?
	return lastFocusPos
end

function CameraController.GetRestoreCount(): number
	return restoreCount
end

--- Immediately cancels any running presentation and restores full Roblox player camera control.
function CameraController.RestoreDefaultCamera()
	activeToken += 1
	currentMode = "Default"
	lastFocusPos = nil
	restoreCount += 1
	local cam = getCamera()
	if cam then
		pcall(function()
			cam.CameraType = Enum.CameraType.Custom
			cam.FieldOfView = savedFov
		end)
	end
end

function CameraController.CancelTransition()
	CameraController.RestoreDefaultCamera()
end

local function beginSmoothShot(
	mode: CameraMode,
	focusPos: Vector3,
	camPos: Vector3,
	durationSec: number,
	targetFov: number?,
	autoRestoreAfterSec: number?
): boolean
	if reducedMotion then
		-- Comfort first: never force motion when ReducedMotion is active!
		lastFocusPos = focusPos
		CameraController.RestoreDefaultCamera()
		return false
	end

	local clampedDur = math.clamp(durationSec, 0.15, MAX_TRANSITION_SEC)
	activeToken += 1
	local myToken = activeToken
	currentMode = mode
	lastFocusPos = focusPos

	local cam = getCamera()
	if cam then
		pcall(function()
			if cam.CameraType == Enum.CameraType.Custom then
				savedFov = cam.FieldOfView
			end
			cam.CameraType = Enum.CameraType.Scriptable
			local targetCF = CFrame.lookAt(camPos, focusPos)
			local goal: { [string]: any } = {
				CFrame = targetCF,
				FieldOfView = math.clamp(targetFov or savedFov, 50, 82),
			}
			local okTween = pcall(function()
				local info = TweenInfo.new(clampedDur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				TweenService:Create(cam, info, goal):Play()
			end)
			if not okTween then
				cam.CFrame = targetCF
				cam.FieldOfView = goal.FieldOfView
			end
		end)
	end

	-- Guaranteed safety timeout: camera ALWAYS returns to the player!
	local restoreDelay = math.clamp(autoRestoreAfterSec or (clampedDur + 0.9), 0.25, MAX_TRANSITION_SEC)
	task.delay(restoreDelay, function()
		if activeToken == myToken then
			CameraController.RestoreDefaultCamera()
		end
	end)
	return true
end

--- 3/4 hero close-up inspection shot for a creature (auto-restores or cancels on user input).
function CameraController.InspectCreature(focusPos: Vector3, durationSec: number?): boolean
	local camPos = focusPos + Vector3.new(4.2, 2.4, -5.8)
	return beginSmoothShot("Inspect", focusPos + Vector3.new(0, 1.0, 0), camPos, durationSec or 0.65, 58, 3.5)
end

--- Dramatic low-angle evolution transformation shot (always restores player control!).
function CameraController.PlayEvolutionShowcase(focusPos: Vector3, durationSec: number?): boolean
	local camPos = focusPos + Vector3.new(0, 1.9, -7.2)
	return beginSmoothShot(
		"Evolution",
		focusPos + Vector3.new(0, 1.6, 0),
		camPos,
		durationSec or 0.85,
		54,
		2.8
	)
end

--- Elevated isometric showcase of the player's upgraded HQ base.
function CameraController.ShowcaseBase(baseCF: CFrame, durationSec: number?): boolean
	local focusPos = baseCF.Position + Vector3.new(0, 8, 0)
	local camPos = (baseCF * CFrame.new(28, 26, -34)).Position
	return beginSmoothShot("BaseShowcase", focusPos, camPos, durationSec or 0.9, 64, 2.6)
end

--- Gentle optional welcome glide facing the Central Nexus portal (skippable immediately).
function CameraController.PlayOptionalIntro(spawnPos: Vector3, landmarkPos: Vector3?): boolean
	local target = landmarkPos or Vector3.new(0, 8, 0)
	local camPos = spawnPos + Vector3.new(0, 11, 14)
	return beginSmoothShot("Intro", target, camPos, 1.1, 68, 2.2)
end

--- Brief celebratory pull-back after raid win, boss victory, or milestone completion.
function CameraController.PlayVictoryPresentation(focusPos: Vector3): boolean
	local camPos = focusPos + Vector3.new(6.5, 5.2, -9.5)
	return beginSmoothShot("Victory", focusPos + Vector3.new(0, 2.0, 0), camPos, 0.75, 66, 2.0)
end

return CameraController
