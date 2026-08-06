--[[
	TimeController — Server module to manage day/night cycle
	Modes:
	- auto: cycle 0-24 looping (default)
	- lock: freeze at specific hour
]]

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local TimeController = {}
TimeController._mode = "auto" -- "auto" or "lock"
TimeController._lockedHour = 12
TimeController._cycleDuration = 300

local startServerTime = Workspace:GetServerTimeNow()
local startClockTime = Lighting:GetAttribute("DayNightStartClockTime") or 6

-- Replicate state untuk client
Lighting:SetAttribute("TimeControlMode", TimeController._mode)
Lighting:SetAttribute("TimeControlLockedHour", TimeController._lockedHour)

function TimeController:setMode(mode)
	assert(mode == "auto" or mode == "lock", "Mode harus 'auto' atau 'lock'")
	self._mode = mode
	Lighting:SetAttribute("TimeControlMode", mode)
	if mode == "lock" then
		self:setLockedHour(self._lockedHour)
	end
end

function TimeController:getMode()
	return self._mode
end

function TimeController:setLockedHour(hour)
	hour = math.clamp(hour, 0, 23.999)
	self._lockedHour = hour
	Lighting:SetAttribute("TimeControlLockedHour", hour)
	if self._mode == "lock" then
		Lighting.ClockTime = hour
	end
end

function TimeController:getLockedHour()
	return self._lockedHour
end

function TimeController:getCurrentTime()
	if self._mode == "lock" then
		return self._lockedHour
	else
		local elapsed = Workspace:GetServerTimeNow() - startServerTime
		return (startClockTime + elapsed * 24 / self._cycleDuration) % 24
	end
end

return TimeController
