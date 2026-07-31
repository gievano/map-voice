local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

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
-- Set this last so clients know all synchronization data is ready.
Lighting:SetAttribute("DayNightStartServerTime", startServerTime)

local function getClockTime()
    local elapsed = Workspace:GetServerTimeNow() - startServerTime
    return (START_CLOCK_TIME + elapsed * 24 / CYCLE_DURATION) % 24
end

-- Keep an authoritative server value available to gameplay scripts.
-- Visual smoothness is handled locally by DayNightClient.
while true do
    Lighting.ClockTime = getClockTime()
    task.wait(1)
end
