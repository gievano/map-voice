local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- The server owns the shared clock; clients render it smoothly every frame.
local CYCLE_DURATION = 300
local START_CLOCK_TIME = 6

local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
if not atmosphere then
    atmosphere = Instance.new("Atmosphere")
    atmosphere.Parent = Lighting
end

local startServerTime = Workspace:GetServerTimeNow()

Lighting.ClockTime = START_CLOCK_TIME
Lighting:SetAttribute("DayNightCycleDuration", CYCLE_DURATION)
Lighting:SetAttribute("DayNightStartClockTime", START_CLOCK_TIME)
Lighting:SetAttribute("DayNightStartServerTime", startServerTime)

-- TimeController integration
local TimeController = require(ReplicatedStorage:WaitForChild("TimeController"))
local timeControlEvent = ReplicatedStorage:WaitForChild("TimeControlEvent")

-- Handle client requests
timeControlEvent.OnServerEvent:Connect(function(player, action, value)
	if action == "setMode" then
		TimeController:setMode(value)
	elseif action == "setHour" then
		TimeController:setLockedHour(value)
	end
end)

local function getClockTime()
    local elapsed = Workspace:GetServerTimeNow() - startServerTime
    return (START_CLOCK_TIME + elapsed * 24 / CYCLE_DURATION) % 24
end

-- Keep an authoritative server value available to gameplay scripts.
-- Visual smoothness is handled locally by DayNightClient.
while true do
	if TimeController:getMode() == "auto" then
		Lighting.ClockTime = getClockTime()
	else
		-- Lock mode: clock frozen at locked hour
		Lighting.ClockTime = TimeController:getLockedHour()
	end
	task.wait(1)
end
