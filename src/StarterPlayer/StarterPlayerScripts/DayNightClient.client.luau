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

-- DayNightClient is the single owner of time-driven lighting, atmosphere,
-- fog, post-processing intensity, and the directional sunset glow.
local cc = Lighting:FindFirstChild("SunsetCC")
if not cc or not cc:IsA("ColorCorrectionEffect") then
	cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "SunsetCC"
	cc.Parent = Lighting
end

local sunRays = {}
for _, child in ipairs(Lighting:GetChildren()) do
	if child:IsA("SunRaysEffect") then
		table.insert(sunRays, child)
	end
end
local bloom = Lighting:FindFirstChildOfClass("BloomEffect")

local function preset(values)
	return values
end

local NIGHT = preset({
	glare = 0,
	haze = 0.9,
	density = 0.34,
	ambient = Color3.fromRGB(40, 50, 70),
	outdoorAmbient = Color3.fromRGB(30, 40, 60),
	fogEnd = 800,
	fogColor = Color3.fromRGB(30, 40, 60),
	color = Color3.fromRGB(110, 130, 150),
	decay = Color3.fromRGB(80, 90, 110),
	brightness = 1.3,
	colorShiftTop = Color3.fromRGB(0, 5, 15),
	colorShiftBottom = Color3.fromRGB(0, 0, 10),
	ccTint = Color3.fromRGB(220, 235, 255),
	ccSaturation = -0.05,
	ccContrast = 0.04,
	sunRays = 0.01,
	bloom = 0.7,
	sunGlow = 0,
})

local SUNRISE = preset({
	glare = 0.28,
	haze = 1.1,
	density = 0.33,
	ambient = Color3.fromRGB(150, 160, 185),
	outdoorAmbient = Color3.fromRGB(180, 185, 205),
	fogEnd = 1500,
	fogColor = Color3.fromRGB(205, 205, 225),
	color = Color3.fromRGB(185, 190, 215),
	decay = Color3.fromRGB(235, 155, 110),
	brightness = 1.9,
	colorShiftTop = Color3.fromRGB(40, 16, 4),
	colorShiftBottom = Color3.fromRGB(12, 3, 5),
	ccTint = Color3.fromRGB(255, 244, 238),
	ccSaturation = 0.02,
	ccContrast = 0.02,
	sunRays = 0.1,
	bloom = 1,
	sunGlow = 0.45,
})

local DAY = preset({
	glare = 0.1,
	haze = 0.8,
	density = 0.3,
	ambient = Color3.fromRGB(200, 210, 230),
	outdoorAmbient = Color3.fromRGB(210, 220, 240),
	fogEnd = 2000,
	fogColor = Color3.fromRGB(220, 230, 255),
	color = Color3.fromRGB(200, 200, 200),
	decay = Color3.fromRGB(150, 150, 150),
	brightness = 2.2,
	colorShiftTop = Color3.fromRGB(0, 0, 0),
	colorShiftBottom = Color3.fromRGB(0, 0, 0),
	ccTint = Color3.new(1, 1, 1),
	ccSaturation = 0,
	ccContrast = 0,
	sunRays = 0.08,
	bloom = 1.05,
	sunGlow = 0,
})

local GOLDEN_HOUR = preset({
	glare = 0.35,
	haze = 1,
	density = 0.31,
	ambient = Color3.fromRGB(185, 180, 205),
	outdoorAmbient = Color3.fromRGB(220, 205, 200),
	fogEnd = 1750,
	fogColor = Color3.fromRGB(210, 190, 205),
	color = Color3.fromRGB(190, 200, 225),
	decay = Color3.fromRGB(245, 170, 115),
	brightness = 2.25,
	colorShiftTop = Color3.fromRGB(55, 24, 6),
	colorShiftBottom = Color3.fromRGB(20, 5, 8),
	ccTint = Color3.fromRGB(255, 248, 242),
	ccSaturation = 0.02,
	ccContrast = 0.015,
	sunRays = 0.13,
	bloom = 1.1,
	sunGlow = 0.5,
})

local SUNSET = preset({
	glare = 0.55,
	haze = 1.15,
	density = 0.33,
	ambient = Color3.fromRGB(145, 135, 170),
	outdoorAmbient = Color3.fromRGB(190, 170, 205),
	fogEnd = 1500,
	fogColor = Color3.fromRGB(165, 140, 190),
	color = Color3.fromRGB(140, 155, 220),
	decay = Color3.fromRGB(165, 110, 190),
	brightness = 2.05,
	colorShiftTop = Color3.fromRGB(40, 10, 2),
	colorShiftBottom = Color3.fromRGB(18, 3, 10),
	ccTint = Color3.fromRGB(245, 230, 255),
	ccSaturation = -0.03,
	ccContrast = 0.035,
	sunRays = 0.16,
	bloom = 1.15,
	sunGlow = 1,
})

local AFTERGLOW = preset({
	glare = 0.35,
	haze = 1.2,
	density = 0.34,
	ambient = Color3.fromRGB(110, 105, 145),
	outdoorAmbient = Color3.fromRGB(150, 135, 175),
	fogEnd = 1250,
	fogColor = Color3.fromRGB(130, 115, 165),
	color = Color3.fromRGB(120, 140, 195),
	decay = Color3.fromRGB(170, 105, 160),
	brightness = 1.7,
	colorShiftTop = Color3.fromRGB(25, 6, 8),
	colorShiftBottom = Color3.fromRGB(12, 2, 10),
	ccTint = Color3.fromRGB(238, 242, 255),
	ccSaturation = -0.04,
	ccContrast = 0.045,
	sunRays = 0.1,
	bloom = 0.95,
	sunGlow = 0.55,
})

local DUSK = preset({
	glare = 0.05,
	haze = 1,
	density = 0.35,
	ambient = Color3.fromRGB(65, 70, 100),
	outdoorAmbient = Color3.fromRGB(60, 70, 105),
	fogEnd = 950,
	fogColor = Color3.fromRGB(75, 80, 115),
	color = Color3.fromRGB(105, 125, 165),
	decay = Color3.fromRGB(90, 100, 135),
	brightness = 1.4,
	colorShiftTop = Color3.fromRGB(4, 5, 18),
	colorShiftBottom = Color3.fromRGB(2, 2, 12),
	ccTint = Color3.fromRGB(225, 235, 255),
	ccSaturation = -0.02,
	ccContrast = 0.045,
	sunRays = 0.03,
	bloom = 0.8,
	sunGlow = 0,
})

-- Extra phases avoid the previous one-hour jump from bright afternoon to dark magenta.
local KEYFRAMES = {
	{hour = 0, preset = NIGHT},
	{hour = 5, preset = NIGHT},
	{hour = 6, preset = SUNRISE},
	{hour = 7, preset = DAY},
	{hour = 15, preset = DAY},
	{hour = 16.5, preset = GOLDEN_HOUR},
	{hour = 17.75, preset = SUNSET},
	{hour = 18.5, preset = SUNSET},
	{hour = 19.25, preset = AFTERGLOW},
	{hour = 20.25, preset = DUSK},
	{hour = 21, preset = NIGHT},
	{hour = 24, preset = NIGHT},
}

local glowPart = Instance.new("Part")
glowPart.Name = "_TimeOfDaySunGlow"
glowPart.Size = Vector3.one
glowPart.Transparency = 1
glowPart.Anchored = true
glowPart.CanCollide = false
glowPart.CanTouch = false
glowPart.CanQuery = false
glowPart.CastShadow = false
glowPart.Parent = Workspace

local glowGui = Instance.new("BillboardGui")
glowGui.Name = "SunGlow"
glowGui.Size = UDim2.fromOffset(220, 220)
glowGui.AlwaysOnTop = false
glowGui.LightInfluence = 0
glowGui.MaxDistance = 500
glowGui.Adornee = glowPart
glowGui.Parent = glowPart

local function createGlowLayer(name, scale, color, opacity, zIndex)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(scale, scale)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.ZIndex = zIndex
	frame.Parent = glowGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = frame
	return {frame = frame, opacity = opacity}
end

local glowLayers = {
	createGlowLayer("OuterGlow", 0.5, Color3.fromRGB(255, 115, 35), 0.015, 1),
	createGlowLayer("MiddleGlow", 0.28, Color3.fromRGB(255, 155, 60), 0.04, 2),
	createGlowLayer("CoreGlow", 0.12, Color3.fromRGB(255, 225, 150), 0.72, 3),
}

local function smoothstep(alpha)
	alpha = math.clamp(alpha, 0, 1)
	return alpha * alpha * (3 - 2 * alpha)
end

local function lerpNumber(fromValue, toValue, alpha)
	return fromValue + (toValue - fromValue) * alpha
end

local function applyBlendedPreset(fromPreset, toPreset, alpha)
	alpha = smoothstep(alpha)

	Atmosphere.Glare = lerpNumber(fromPreset.glare, toPreset.glare, alpha)
	Atmosphere.Haze = lerpNumber(fromPreset.haze, toPreset.haze, alpha)
	Atmosphere.Density = lerpNumber(fromPreset.density, toPreset.density, alpha)
	Atmosphere.Color = fromPreset.color:Lerp(toPreset.color, alpha)
	Atmosphere.Decay = fromPreset.decay:Lerp(toPreset.decay, alpha)

	Lighting.Ambient = fromPreset.ambient:Lerp(toPreset.ambient, alpha)
	Lighting.OutdoorAmbient = fromPreset.outdoorAmbient:Lerp(toPreset.outdoorAmbient, alpha)
	Lighting.FogEnd = lerpNumber(fromPreset.fogEnd, toPreset.fogEnd, alpha)
	Lighting.FogColor = fromPreset.fogColor:Lerp(toPreset.fogColor, alpha)
	Lighting.Brightness = lerpNumber(fromPreset.brightness, toPreset.brightness, alpha)
	Lighting.ColorShift_Top = fromPreset.colorShiftTop:Lerp(toPreset.colorShiftTop, alpha)
	Lighting.ColorShift_Bottom = fromPreset.colorShiftBottom:Lerp(toPreset.colorShiftBottom, alpha)

	cc.TintColor = fromPreset.ccTint:Lerp(toPreset.ccTint, alpha)
	cc.Saturation = lerpNumber(fromPreset.ccSaturation, toPreset.ccSaturation, alpha)
	cc.Contrast = lerpNumber(fromPreset.ccContrast, toPreset.ccContrast, alpha)
	cc.Brightness = 0

	local totalSunRays = lerpNumber(fromPreset.sunRays, toPreset.sunRays, alpha)
	local perEffectIntensity = if #sunRays > 0 then totalSunRays / #sunRays else 0
	for _, effect in ipairs(sunRays) do
		effect.Intensity = perEffectIntensity
	end
	if bloom then
		bloom.Intensity = lerpNumber(fromPreset.bloom, toPreset.bloom, alpha)
	end

	return lerpNumber(fromPreset.sunGlow, toPreset.sunGlow, alpha)
end

local function updateLighting(clockTime)
	for index = 1, #KEYFRAMES - 1 do
		local current = KEYFRAMES[index]
		local following = KEYFRAMES[index + 1]
		if clockTime >= current.hour and clockTime < following.hour then
			local alpha = (clockTime - current.hour) / (following.hour - current.hour)
			return applyBlendedPreset(current.preset, following.preset, alpha)
		end
	end
	return 0
end

local function updateSunGlow(clockTime, strength)
	glowGui.Enabled = strength > 0.01
	if not glowGui.Enabled then
		return
	end

	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end

	local sunDirection = Lighting:GetSunDirection()
	if clockTime >= 18 and clockTime < 20.25 then
		sunDirection = Vector3.new(sunDirection.X, math.max(sunDirection.Y, 0.045), sunDirection.Z).Unit
	end
	glowPart.Position = camera.CFrame.Position + sunDirection * 120

	for _, layer in ipairs(glowLayers) do
		layer.frame.BackgroundTransparency = 1 - strength * layer.opacity
	end
end

local startServerTime = Lighting:GetAttribute("DayNightStartServerTime")
if startServerTime == nil then
	Lighting:GetAttributeChangedSignal("DayNightStartServerTime"):Wait()
	startServerTime = Lighting:GetAttribute("DayNightStartServerTime")
end

local cycleDuration = Lighting:GetAttribute("DayNightCycleDuration")
local startClockTime = Lighting:GetAttribute("DayNightStartClockTime")

local function getLogicalClockTime()
	local mode = Lighting:GetAttribute("TimeControlMode") or "auto"
	if mode == "lock" then
		return Lighting:GetAttribute("TimeControlLockedHour") or 12
	end

	local elapsed = Workspace:GetServerTimeNow() - startServerTime
	return (startClockTime + elapsed * 24 / cycleDuration) % 24
end

-- Keep the procedural sun close to the horizon through the authored sunset.
-- The server/UI still use logical time; only the local celestial position is remapped.
local function getVisualClockTime(logicalClockTime)
	if logicalClockTime >= 17.5 and logicalClockTime <= 19.25 then
		local alpha = (logicalClockTime - 17.5) / (19.25 - 17.5)
		return lerpNumber(17.5, 18, smoothstep(alpha))
	end

	if logicalClockTime > 19.25 and logicalClockTime < 20.25 then
		local alpha = (logicalClockTime - 19.25) / (20.25 - 19.25)
		return lerpNumber(18, 20.25, smoothstep(alpha))
	end

	return logicalClockTime
end

RunService.RenderStepped:Connect(function()
	local logicalClockTime = getLogicalClockTime()
	local visualClockTime = getVisualClockTime(logicalClockTime)

	Lighting:SetAttribute("DayNightLogicalClockTime", logicalClockTime)
	Lighting.ClockTime = visualClockTime

	local sunGlowStrength = updateLighting(logicalClockTime)
	updateSunGlow(logicalClockTime, sunGlowStrength)
end)
