local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local function waitForAtmosphere()
    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
    while not atmosphere do
        Lighting.ChildAdded:Wait()
        atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
    end
    return atmosphere
end

local Atmosphere = waitForAtmosphere()

local NIGHT = {
    glare = 0,
    haze = 1,
    density = 0.35,
    ambient = Color3.fromRGB(40, 50, 70),
    outdoorAmbient = Color3.fromRGB(30, 40, 60),
    fogEnd = 800,
    fogColor = Color3.fromRGB(30, 40, 60),
}

local SUNRISE = {
    glare = 0.2,
    haze = 1.5,
    density = 0.35,
    ambient = Color3.fromRGB(160, 170, 190),
    outdoorAmbient = Color3.fromRGB(170, 180, 200),
    fogEnd = 1500,
    fogColor = Color3.fromRGB(200, 210, 230),
}

local DAY = {
    glare = 0.1,
    haze = 0.8,
    density = 0.3,
    ambient = Color3.fromRGB(200, 210, 230),
    outdoorAmbient = Color3.fromRGB(210, 220, 240),
    fogEnd = 2000,
    fogColor = Color3.fromRGB(220, 230, 255),
}

local SUNSET = {
    glare = 0.3,
    haze = 2,
    density = 0.4,
    ambient = Color3.fromRGB(180, 150, 170),
    outdoorAmbient = Color3.fromRGB(190, 160, 180),
    fogEnd = 1200,
    fogColor = Color3.fromRGB(220, 180, 200),
}

-- Matching presets hold steady; the one-hour gaps blend smoothly.
local KEYFRAMES = {
    { hour = 0, preset = NIGHT },
    { hour = 5, preset = NIGHT },
    { hour = 6, preset = SUNRISE },
    { hour = 7, preset = DAY },
    { hour = 17, preset = DAY },
    { hour = 18, preset = SUNSET },
    { hour = 19, preset = NIGHT },
    { hour = 24, preset = NIGHT },
}

local function applyBlendedPreset(fromPreset, toPreset, alpha)
    Atmosphere.Glare = fromPreset.glare + (toPreset.glare - fromPreset.glare) * alpha
    Atmosphere.Haze = fromPreset.haze + (toPreset.haze - fromPreset.haze) * alpha
    Atmosphere.Density = fromPreset.density + (toPreset.density - fromPreset.density) * alpha
    Lighting.Ambient = fromPreset.ambient:Lerp(toPreset.ambient, alpha)
    Lighting.OutdoorAmbient = fromPreset.outdoorAmbient:Lerp(toPreset.outdoorAmbient, alpha)
    Lighting.FogEnd = fromPreset.fogEnd + (toPreset.fogEnd - fromPreset.fogEnd) * alpha
    Lighting.FogColor = fromPreset.fogColor:Lerp(toPreset.fogColor, alpha)
end

local function updateAtmosphere(clockTime)
    for index = 1, #KEYFRAMES - 1 do
        local current = KEYFRAMES[index]
        local following = KEYFRAMES[index + 1]
        if clockTime >= current.hour and clockTime < following.hour then
            local alpha = (clockTime - current.hour) / (following.hour - current.hour)
            applyBlendedPreset(current.preset, following.preset, alpha)
            return
        end
    end
end

local startServerTime = Lighting:GetAttribute("DayNightStartServerTime")
if startServerTime == nil then
    Lighting:GetAttributeChangedSignal("DayNightStartServerTime"):Wait()
    startServerTime = Lighting:GetAttribute("DayNightStartServerTime")
end

local cycleDuration = Lighting:GetAttribute("DayNightCycleDuration")
local startClockTime = Lighting:GetAttribute("DayNightStartClockTime")

-- Check for time control mode (auto vs lock)
local function getDisplayClockTime()
    local mode = Lighting:GetAttribute("TimeControlMode") or "auto"
    if mode == "lock" then
        return Lighting:GetAttribute("TimeControlLockedHour") or 12
    else
        local elapsed = Workspace:GetServerTimeNow() - startServerTime
        return (startClockTime + elapsed * 24 / cycleDuration) % 24
    end
end

RunService.RenderStepped:Connect(function()
    local clockTime = getDisplayClockTime()
    Lighting.ClockTime = clockTime
    updateAtmosphere(clockTime)
end)
