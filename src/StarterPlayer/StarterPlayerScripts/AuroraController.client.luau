--[[
	AuroraController - World-anchored particle curtains for night time
	- Three fixed sky sectors with two layers each surround the frozen pond
	- Aurora fades in after 20:15 and out before 05:30
	- Uses logical server-controlled time and preserves the procedural sky
]]

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

-- Config
local AURORA_START = 20.25
local AURORA_FULL = 21
local AURORA_FADE_OUT = 4.75
local AURORA_END = 5.5

-- State
local auroraActive = false
local auroraAlpha = 0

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

-- The persistent rig lives in Workspace so its placement is editable in Studio
-- and identical for every player. Emitters are local visual effects.
local AURORA_TEXTURE = "rbxassetid://110170832236629"
local auroraRig = Workspace:WaitForChild("AuroraRig")

local curtainConfigs = {
	{
		sectorName = "EastArc",
		partName = "Main",
		name = "EastMainEmitter",
		maxRate = 18,
		size = 90,
		squash = 0.85,
		opacity = 0.65,
		timeScale = 0.58,
		phase = 0,
		swaySpeed = 0.1,
		colors = {
			Color3.fromRGB(75, 235, 145),
			Color3.fromRGB(110, 255, 205),
			Color3.fromRGB(65, 185, 195),
		},
	},
	{
		sectorName = "EastArc",
		partName = "Wispy",
		name = "EastWispyEmitter",
		maxRate = 14,
		size = 125,
		squash = 1.7,
		opacity = 0.3,
		timeScale = 0.52,
		phase = 1.3,
		swaySpeed = 0.07,
		colors = {
			Color3.fromRGB(70, 165, 215),
			Color3.fromRGB(115, 225, 220),
			Color3.fromRGB(125, 115, 205),
		},
	},
	{
		sectorName = "NorthArc",
		partName = "Main",
		name = "NorthMainEmitter",
		maxRate = 14,
		size = 80,
		squash = 0.75,
		opacity = 0.52,
		timeScale = 0.62,
		phase = 2.4,
		swaySpeed = 0.11,
		colors = {
			Color3.fromRGB(65, 220, 125),
			Color3.fromRGB(105, 245, 185),
			Color3.fromRGB(65, 165, 195),
		},
	},
	{
		sectorName = "NorthArc",
		partName = "Wispy",
		name = "NorthWispyEmitter",
		maxRate = 11,
		size = 115,
		squash = 1.6,
		opacity = 0.25,
		timeScale = 0.5,
		phase = 3.5,
		swaySpeed = 0.06,
		colors = {
			Color3.fromRGB(70, 140, 205),
			Color3.fromRGB(105, 205, 225),
			Color3.fromRGB(140, 105, 205),
		},
	},
	{
		sectorName = "WestArc",
		partName = "Main",
		name = "WestMainEmitter",
		maxRate = 10,
		size = 75,
		squash = 0.7,
		opacity = 0.4,
		timeScale = 0.68,
		phase = 4.6,
		swaySpeed = 0.13,
		colors = {
			Color3.fromRGB(65, 200, 115),
			Color3.fromRGB(95, 225, 170),
			Color3.fromRGB(65, 140, 180),
		},
	},
	{
		sectorName = "WestArc",
		partName = "Wispy",
		name = "WestWispyEmitter",
		maxRate = 8,
		size = 105,
		squash = 1.5,
		opacity = 0.2,
		timeScale = 0.54,
		phase = 5.7,
		swaySpeed = 0.08,
		colors = {
			Color3.fromRGB(70, 130, 195),
			Color3.fromRGB(105, 190, 215),
			Color3.fromRGB(125, 100, 190),
		},
	},
}

local curtains = {}
for _, config in ipairs(curtainConfigs) do
	local sector = auroraRig:WaitForChild(config.sectorName)
	local part = sector:WaitForChild(config.partName)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = config.name
	emitter.Brightness = 1.55
	emitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, config.colors[1]),
		ColorSequenceKeypoint.new(0.5, config.colors[2]),
		ColorSequenceKeypoint.new(1, config.colors[3]),
	})
	emitter.Drag = 0
	emitter.Lifetime = NumberRange.new(5, 8)
	emitter.LightEmission = 0.75
	emitter.LightInfluence = 0
	emitter.LockedToPart = false
	emitter.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
	emitter.Rate = 0
	emitter.Rotation = NumberRange.new(-6, 6)
	emitter.RotSpeed = NumberRange.new(-0.45, 0.45)
	emitter.Shape = Enum.ParticleEmitterShape.Box
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, config.size * 0.85, config.size * 0.16),
		NumberSequenceKeypoint.new(0.55, config.size, config.size * 0.22),
		NumberSequenceKeypoint.new(1, config.size * 0.9, config.size * 0.16),
	})
	emitter.Speed = NumberRange.new(0)
	emitter.SpreadAngle = Vector2.zero
	emitter.Squash = NumberSequence.new({
		NumberSequenceKeypoint.new(0, config.squash, 0.22),
		NumberSequenceKeypoint.new(1, config.squash * 0.9, 0.22),
	})
	emitter.Texture = AURORA_TEXTURE
	emitter.TimeScale = config.timeScale
	emitter.Transparency = NumberSequence.new(1)
	emitter.Enabled = false
	emitter.Parent = part

	table.insert(curtains, {
		config = config,
		part = part,
		baseCFrame = part.CFrame,
		emitter = emitter,
		lastAppliedAlpha = -1,
	})
end

-- Three connected spines define distinct aurora lines across the northern sky.
-- Each spine combines a faint continuous core with a wider smoky glow; the
-- existing particles remain the primary source of organic movement and depth.
local spineConfigs = {
	{
		folderName = "LowerArc",
		name = "LowerSpine",
		opacity = 0.2,
		glowOpacity = 0.13,
		widths = {16, 20, 24, 22, 16},
		glowScale = 3.4,
		phase = 2.2,
		colors = {
			Color3.fromRGB(65, 195, 125),
			Color3.fromRGB(85, 225, 175),
			Color3.fromRGB(60, 145, 185),
		},
	},
	{
		folderName = "MainArc",
		name = "MainSpine",
		opacity = 0.28,
		glowOpacity = 0.18,
		widths = {20, 24, 28, 24, 20},
		glowScale = 3.2,
		phase = 0.8,
		colors = {
			Color3.fromRGB(70, 210, 145),
			Color3.fromRGB(95, 235, 205),
			Color3.fromRGB(65, 160, 205),
		},
	},
	{
		folderName = "UpperArc",
		name = "UpperSpine",
		opacity = 0.26,
		glowOpacity = 0.16,
		widths = {22, 28, 32, 28, 22},
		glowScale = 3.6,
		phase = 4,
		colors = {
			Color3.fromRGB(75, 190, 175),
			Color3.fromRGB(95, 220, 205),
			Color3.fromRGB(75, 165, 195),
		},
	},
}

local spineSegments = {}
local arcSpines = auroraRig:WaitForChild("ArcSpines")

for _, config in ipairs(spineConfigs) do
	local arcFolder = arcSpines:WaitForChild(config.folderName)
	local nodes = arcFolder:GetChildren()
	table.sort(nodes, function(left, right)
		return left.Name < right.Name
	end)

	for index = 1, #nodes - 1 do
		local attachment0 = nodes[index]:WaitForChild("ArcAttachment")
		local attachment1 = nodes[index + 1]:WaitForChild("ArcAttachment")
		local segmentLength = (attachment1.WorldPosition - attachment0.WorldPosition).Magnitude

		local function createSpineBeam(layerName, widthScale, opacity, texture)
			local beam = Instance.new("Beam")
			beam.Name = string.format("%s%sSegment%02d", config.name, layerName, index)
			beam.Attachment0 = attachment0
			beam.Attachment1 = attachment1
			beam.Brightness = if texture == "" then 0.7 else 1.05
			beam.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, config.colors[1]),
				ColorSequenceKeypoint.new(0.5, config.colors[2]),
				ColorSequenceKeypoint.new(1, config.colors[3]),
			})
			beam.CurveSize0 = segmentLength / 3
			beam.CurveSize1 = segmentLength / 3
			beam.FaceCamera = true
			beam.LightEmission = 0.75
			beam.LightInfluence = 0
			beam.Segments = 36
			beam.Texture = texture
			beam.TextureLength = 3
			beam.TextureMode = Enum.TextureMode.Wrap
			beam.TextureSpeed = if texture == "" then 0 else 0.008
			beam.Transparency = NumberSequence.new(1)
			beam.Width0 = config.widths[index] * widthScale
			beam.Width1 = config.widths[index] * widthScale
			beam.Enabled = false
			beam.Parent = nodes[index]

			table.insert(spineSegments, {
				beam = beam,
				config = config,
				opacity = opacity,
				index = index,
				count = #nodes - 1,
				lastAppliedAlpha = -1,
			})
		end

		createSpineBeam("Core", 1, config.opacity, "")
		createSpineBeam(
			"Glow",
			config.glowScale,
			config.glowOpacity,
			"rbxasset://textures/particles/smoke_main.dds"
		)
	end
end

shootingStarPart.Position = auroraRig.EastArc.Wispy.Position + Vector3.new(0, 80, 0)

-- Helper functions
local function smoothstep(alpha)
	alpha = math.clamp(alpha, 0, 1)
	return alpha * alpha * (3 - 2 * alpha)
end

local function getAuroraTargetAlpha(hour)
	if hour >= AURORA_START then
		return smoothstep((hour - AURORA_START) / (AURORA_FULL - AURORA_START))
	end
	if hour < AURORA_END then
		if hour <= AURORA_FADE_OUT then
			return 1
		end
		return 1 - smoothstep((hour - AURORA_FADE_OUT) / (AURORA_END - AURORA_FADE_OUT))
	end
	return 0
end

local function setAuroraEnabled(enabled)
	if auroraActive == enabled then
		return
	end

	auroraActive = enabled
	shootingStar.Enabled = enabled
	for _, curtain in ipairs(curtains) do
		curtain.emitter.Enabled = enabled
	end
	for _, segment in ipairs(spineSegments) do
		segment.beam.Enabled = enabled
	end
	print(if enabled then "[Aurora] Enabling world curtains..." else "[Aurora] Disabling world curtains...")
end

local function updateAuroraAppearance(elapsed)
	local serverTime = Workspace:GetServerTimeNow()

	for index, curtain in ipairs(curtains) do
		local config = curtain.config
		local pulse = 0.9 + math.sin(elapsed * 0.28 + config.phase) * 0.1
		local visibleAlpha = math.clamp(auroraAlpha * pulse, 0, 1)
		curtain.emitter.Rate = config.maxRate * visibleAlpha

		if math.abs(visibleAlpha - curtain.lastAppliedAlpha) >= 0.01
			or visibleAlpha == 0
			or visibleAlpha == 1 then
			curtain.lastAppliedAlpha = visibleAlpha
			local curtainTransparency = 1 - config.opacity * visibleAlpha
			curtain.emitter.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.14, 1),
				NumberSequenceKeypoint.new(0.48, curtainTransparency),
				NumberSequenceKeypoint.new(0.82, math.min(1, curtainTransparency + 0.16)),
				NumberSequenceKeypoint.new(1, 1),
			})
		end

		-- Small synchronized world-space movement keeps the band organic
		-- without changing its geographic location.
		local sway = math.sin(serverTime * config.swaySpeed + config.phase)
		local lift = math.sin(serverTime * config.swaySpeed * 0.65 + index) * 2.5
		curtain.part.CFrame = curtain.baseCFrame
			* CFrame.new(0, lift, 0)
			* CFrame.Angles(0, 0, math.rad(sway * 1.25))
	end

	for _, segment in ipairs(spineSegments) do
		local pulse = 0.94 + math.sin(serverTime * 0.07 + segment.config.phase) * 0.06
		local visibleAlpha = math.clamp(auroraAlpha * pulse, 0, 1)

		if math.abs(visibleAlpha - segment.lastAppliedAlpha) >= 0.01
			or visibleAlpha == 0
			or visibleAlpha == 1 then
			segment.lastAppliedAlpha = visibleAlpha
			local visibleTransparency = 1 - segment.opacity * visibleAlpha

			if segment.index == 1 then
				segment.beam.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.16, visibleTransparency),
					NumberSequenceKeypoint.new(1, visibleTransparency),
				})
			elseif segment.index == segment.count then
				segment.beam.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, visibleTransparency),
					NumberSequenceKeypoint.new(0.84, visibleTransparency),
					NumberSequenceKeypoint.new(1, 1),
				})
			else
				segment.beam.Transparency = NumberSequence.new(visibleTransparency)
			end
		end
	end
end

local function updateAuroraVisuals(elapsed)
	updateAuroraAppearance(elapsed)
end

-- Main loop
local elapsed = 0
RunService.RenderStepped:Connect(function(deltaTime)
	elapsed += deltaTime

	local hour = Lighting:GetAttribute("DayNightLogicalClockTime") or Lighting.ClockTime
	local targetAlpha = getAuroraTargetAlpha(hour)
	local blend = 1 - math.exp(-deltaTime * 2.5)
	auroraAlpha += (targetAlpha - auroraAlpha) * blend

	setAuroraEnabled(targetAlpha > 0.001 or auroraAlpha > 0.005)
	updateAuroraVisuals(elapsed)
end)

print("[Aurora] Controller loaded!")
print("  World-anchored curtains: 20:15-05:30")
print("  Procedural sky, fog, and lighting remain unchanged")
print("  Aurora: Three connected layered spines + six particle curtains + shooting stars")
