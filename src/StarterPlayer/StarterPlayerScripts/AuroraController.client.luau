--[[
	AuroraController - Aurora sky + fog + particles for night time
	- Aurora active: 19:00-06:00
	- Heavy fog: 06:00-12:00 (morning)
	- Shooting stars + shimmer particles at night
]]

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

-- Config
local AURORA_START = 19
local AURORA_END = 6
local FOG_MORNING = 400
local FOG_DAY = 2000
local FOG_EVENING = 800

-- State
local auroraActive = false
local regularSky = nil

-- Create aurora sky
local auroraSky = Instance.new("Sky")
auroraSky.Name = "AuroraSky"
auroraSky.SkyboxBk = "rbxassetid://570557514"
auroraSky.SkyboxDn = "rbxassetid://570557775"
auroraSky.SkyboxFt = "rbxassetid://570557559"
auroraSky.SkyboxLf = "rbxassetid://570557620"
auroraSky.SkyboxRt = "rbxassetid://570557671"
auroraSky.SkyboxUp = "rbxassetid://570557727"
auroraSky.StarCount = 5000
auroraSky.MoonAngularSize = 11

-- Create particle container
local particleFolder = Instance.new("Folder")
particleFolder.Name = "AuroraParticles"
particleFolder.Parent = Workspace

-- Shooting stars
local shootingStarPart = Instance.new("Part")
shootingStarPart.Name = "ShootingStars"
shootingStarPart.Size = Vector3.new(1, 1, 1)
shootingStarPart.Transparency = 1
shootingStarPart.Anchored = true
shootingStarPart.CanCollide = false
shootingStarPart.Position = Vector3.new(0, 100, 0)
shootingStarPart.Parent = particleFolder

local shootingStar = Instance.new("ParticleEmitter")
shootingStar.Texture = "rbxasset://textures/particles/sparkles_main.dds"
shootingStar.Rate = 3
shootingStar.Lifetime = NumberRange.new(2, 4)
shootingStar.Speed = NumberRange.new(40, 70)
shootingStar.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.5),
	NumberSequenceKeypoint.new(0.5, 0.8),
	NumberSequenceKeypoint.new(1, 0.2)
})
shootingStar.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.3),
	NumberSequenceKeypoint.new(0.7, 0.6),
	NumberSequenceKeypoint.new(1, 1)
})
shootingStar.Color = ColorSequence.new(Color3.fromRGB(220, 240, 255))
shootingStar.Enabled = false
shootingStar.Parent = shootingStarPart

-- Aurora shimmer
local shimmerPart = Instance.new("Part")
shimmerPart.Name = "AuroraShimmer"
shimmerPart.Size = Vector3.new(1, 1, 1)
shimmerPart.Transparency = 1
shimmerPart.Anchored = true
shimmerPart.CanCollide = false
shimmerPart.Position = Vector3.new(0, 120, 0)
shimmerPart.Parent = particleFolder

local shimmer = Instance.new("ParticleEmitter")
shimmer.Texture = "rbxasset://textures/particles/sparkles_main.dds"
shimmer.Rate = 20
shimmer.Lifetime = NumberRange.new(3, 5)
shimmer.Speed = NumberRange.new(3, 10)
shimmer.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.3),
	NumberSequenceKeypoint.new(0.5, 0.7),
	NumberSequenceKeypoint.new(1, 0.2)
})
shimmer.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.6),
	NumberSequenceKeypoint.new(0.5, 0.3),
	NumberSequenceKeypoint.new(1, 1)
})
shimmer.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 220, 160)), -- Green
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(180, 120, 220)), -- Purple
	ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 160, 220))  -- Blue
})
shimmer.Enabled = false
shimmer.Parent = shimmerPart

-- Helper functions
local function isNight(hour)
	return hour >= AURORA_START or hour < AURORA_END
end

local function getFogEnd(hour)
	if hour >= 6 and hour < 12 then
		return FOG_MORNING -- Thick morning fog
	elseif hour >= 12 and hour < 18 then
		-- Gradual clear
		local t = (hour - 12) / 6
		return FOG_MORNING + (FOG_DAY - FOG_MORNING) * t
	elseif hour >= 18 and hour < 19 then
		return FOG_EVENING
	else
		return FOG_DAY
	end
end

local function enableAurora()
	if auroraActive then return end
	print("[Aurora] Enabling aurora...")
	
	-- Store and remove regular sky
	for _, child in Lighting:GetChildren() do
		if child:IsA("Sky") and child.Name ~= "AuroraSky" then
			regularSky = child
			child.Parent = nil
			break
		end
	end
	
	-- Add aurora
	auroraSky.Parent = Lighting
	
	-- Enable particles
	shootingStar.Enabled = true
	shimmer.Enabled = true
	
	auroraActive = true
end

local function disableAurora()
	if not auroraActive then return end
	print("[Aurora] Disabling aurora...")
	
	-- Remove aurora
	auroraSky.Parent = nil
	
	-- Restore regular sky
	if regularSky then
		regularSky.Parent = Lighting
	end
	
	-- Disable particles
	shootingStar.Enabled = false
	shimmer.Enabled = false
	
	auroraActive = false
end

-- Main loop
local lastNight = false

RunService.Heartbeat:Connect(function()
	local hour = Lighting.ClockTime
	local night = isNight(hour)
	
	-- Toggle aurora
	if night ~= lastNight then
		if night then
			enableAurora()
		else
			disableAurora()
		end
		lastNight = night
	end
	
	-- Update fog smoothly
	local targetFog = night and FOG_EVENING or getFogEnd(hour)
	local currentFog = Lighting.FogEnd
	local delta = targetFog - currentFog
	if math.abs(delta) > 10 then
		Lighting.FogEnd = currentFog + delta * 0.05
	end
end)

-- Initialize
lastNight = isNight(Lighting.ClockTime)
if lastNight then
	enableAurora()
end

print("[Aurora] Controller loaded!")
print("  Aurora: 19:00-06:00")
print("  Fog thick: 06:00-12:00")
print("  Particles: Shooting stars + shimmer")
