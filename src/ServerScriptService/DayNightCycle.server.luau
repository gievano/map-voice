local Lighting = game:GetService("Lighting")

-- Siklus 5 menit = 300 detik untuk 1 hari penuh
local CYCLE_DURATION = 300
local TIME_INCREMENT = 24 / CYCLE_DURATION

-- Setup Atmosphere
local Atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
if not Atmosphere then
    Atmosphere = Instance.new("Atmosphere")
    Atmosphere.Parent = Lighting
end

-- Fase waktu
local function getPhase(hour)
    if hour >= 5 and hour < 7 then
        return "Sunrise"
    elseif hour >= 7 and hour < 17 then
        return "Day"
    elseif hour >= 17 and hour < 19 then
        return "Sunset"
    else
        return "Night"
    end
end

-- Apply atmosfer berdasarkan fase (Winter theme)
local function applyPhase(phase)
    if phase == "Sunrise" then
        Atmosphere.Glare = 0.2
        Atmosphere.Haze = 1.5
        Atmosphere.Density = 0.35
        Lighting.Ambient = Color3.fromRGB(160, 170, 190)
        Lighting.OutdoorAmbient = Color3.fromRGB(170, 180, 200)
        Lighting.FogEnd = 1500
        Lighting.FogColor = Color3.fromRGB(200, 210, 230)
    elseif phase == "Day" then
        Atmosphere.Glare = 0.1
        Atmosphere.Haze = 0.8
        Atmosphere.Density = 0.3
        Lighting.Ambient = Color3.fromRGB(200, 210, 230)
        Lighting.OutdoorAmbient = Color3.fromRGB(210, 220, 240)
        Lighting.FogEnd = 2000
        Lighting.FogColor = Color3.fromRGB(220, 230, 255)
    elseif phase == "Sunset" then
        Atmosphere.Glare = 0.3
        Atmosphere.Haze = 2
        Atmosphere.Density = 0.4
        Lighting.Ambient = Color3.fromRGB(180, 150, 170)
        Lighting.OutdoorAmbient = Color3.fromRGB(190, 160, 180)
        Lighting.FogEnd = 1200
        Lighting.FogColor = Color3.fromRGB(220, 180, 200)
    else -- Night
        Atmosphere.Glare = 0
        Atmosphere.Haze = 1
        Atmosphere.Density = 0.35
        Lighting.Ambient = Color3.fromRGB(40, 50, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(30, 40, 60)
        Lighting.FogEnd = 800
        Lighting.FogColor = Color3.fromRGB(30, 40, 60)
    end
end

-- Mulai dari pagi
Lighting.ClockTime = 6

local lastPhase = ""
while true do
    local currentTime = Lighting.ClockTime
    local newTime = currentTime + TIME_INCREMENT
    if newTime >= 24 then
        newTime = newTime - 24
    end
    Lighting.ClockTime = newTime

    local phase = getPhase(newTime)
    if phase ~= lastPhase then
        applyPhase(phase)
        lastPhase = phase
    end

    task.wait(1)
end
