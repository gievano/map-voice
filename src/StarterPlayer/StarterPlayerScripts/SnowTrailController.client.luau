--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer

local UPDATE_INTERVAL = 0.125
local FULL_DETAIL_DISTANCE = 60
local MAX_RENDER_DISTANCE = 100
local MIN_WALK_SPEED = 1

type CharacterEffect = {
	character: Model,
	humanoid: Humanoid,
	rootPart: BasePart,
	attachment: Attachment,
	dustEmitter: ParticleEmitter,
	grainEmitter: ParticleEmitter,
	farStep: boolean,
}

local effectsByPlayer: {[Player]: CharacterEffect} = {}
local updateAccumulator = 0

local function removeOldTrailObjects(character: Model)
	for _, descendant in character:GetDescendants() do
		if descendant.Name == "SnowTrailAttachment"
			or descendant.Name == "FrostWakeAttachment"
			or descendant.Name == "FrostRibbonLeft"
			or descendant.Name == "FrostRibbonRight"
			or descendant.Name == "FrostRibbonTrail"
			or descendant.Name == "SnowDustAttachment"
		then
			descendant:Destroy()
		end
	end
end

local function getGroundHeight(rootPart: BasePart, humanoid: Humanoid, character: Model): number
	local feet: {BasePart} = {}
	local leftFoot = character:FindFirstChild("LeftFoot") or character:FindFirstChild("Left Leg")
	local rightFoot = character:FindFirstChild("RightFoot") or character:FindFirstChild("Right Leg")

	for _, candidate in {leftFoot, rightFoot} do
		if candidate and candidate:IsA("BasePart") then
			table.insert(feet, candidate)
		end
	end

	if #feet == 0 then
		return -(humanoid.HipHeight + rootPart.Size.Y * 0.5) + 0.22
	end

	local bottomYTotal = 0
	for _, foot in feet do
		bottomYTotal += foot.Position.Y - foot.Size.Y * 0.5
	end

	local averageBottomY = bottomYTotal / #feet
	local groundPoint = Vector3.new(rootPart.Position.X, averageBottomY + 0.18, rootPart.Position.Z)
	return rootPart.CFrame:PointToObjectSpace(groundPoint).Y
end

local function createDustEmitter(attachment: Attachment): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "SnowDustMist"
	emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	emitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(205, 244, 255)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(126, 207, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(103, 156, 235)),
	})
	emitter.LightInfluence = 0.12
	emitter.LightEmission = 0.34
	emitter.Rate = 0
	emitter.Lifetime = NumberRange.new(0.45, 0.7)
	emitter.Speed = NumberRange.new(0.55, 1.15)
	emitter.Acceleration = Vector3.new(0.35, 0.85, 0.15)
	emitter.Drag = 3
	emitter.SpreadAngle = Vector2.new(62, 48)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-24, 24)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.38),
		NumberSequenceKeypoint.new(0.38, 0.72),
		NumberSequenceKeypoint.new(1, 0.12),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.34),
		NumberSequenceKeypoint.new(0.5, 0.58),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.LockedToPart = false
	emitter.Orientation = Enum.ParticleOrientation.FacingCamera
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Enabled = false
	emitter.Parent = attachment
	return emitter
end

local function createGrainEmitter(attachment: Attachment): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = "SnowDustGrains"
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(248, 253, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(157, 220, 255)),
	})
	emitter.LightInfluence = 0.16
	emitter.LightEmission = 0.28
	emitter.Rate = 0
	emitter.Lifetime = NumberRange.new(0.3, 0.52)
	emitter.Speed = NumberRange.new(0.8, 1.7)
	emitter.Acceleration = Vector3.new(0.2, -1.8, 0.1)
	emitter.Drag = 1.5
	emitter.SpreadAngle = Vector2.new(58, 52)
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.RotSpeed = NumberRange.new(-55, 55)
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(0.35, 0.14),
		NumberSequenceKeypoint.new(1, 0.025),
	})
	emitter.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.08),
		NumberSequenceKeypoint.new(0.7, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	emitter.LockedToPart = false
	emitter.Orientation = Enum.ParticleOrientation.FacingCamera
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Enabled = false
	emitter.Parent = attachment
	return emitter
end

local function clearEffect(trackedPlayer: Player)
	local effect = effectsByPlayer[trackedPlayer]
	if effect and effect.attachment.Parent then
		effect.attachment:Destroy()
	end
	effectsByPlayer[trackedPlayer] = nil
end

local function setupCharacter(trackedPlayer: Player, character: Model)
	clearEffect(trackedPlayer)
	removeOldTrailObjects(character)

	local humanoidInstance = character:WaitForChild("Humanoid", 10)
	local rootInstance = character:WaitForChild("HumanoidRootPart", 10)
	if trackedPlayer.Character ~= character
		or not humanoidInstance
		or not humanoidInstance:IsA("Humanoid")
		or not rootInstance
		or not rootInstance:IsA("BasePart")
	then
		return
	end

	local groundHeight = getGroundHeight(rootInstance, humanoidInstance, character)
	local attachment = Instance.new("Attachment")
	attachment.Name = "SnowDustAttachment"
	attachment.Position = Vector3.new(0, groundHeight, 0.2)
	attachment.Parent = rootInstance

	effectsByPlayer[trackedPlayer] = {
		character = character,
		humanoid = humanoidInstance,
		rootPart = rootInstance,
		attachment = attachment,
		dustEmitter = createDustEmitter(attachment),
		grainEmitter = createGrainEmitter(attachment),
		farStep = false,
	}
end

local function trackPlayer(trackedPlayer: Player)
	trackedPlayer.CharacterAdded:Connect(function(character)
		task.spawn(setupCharacter, trackedPlayer, character)
	end)

	trackedPlayer.CharacterRemoving:Connect(function()
		clearEffect(trackedPlayer)
	end)

	if trackedPlayer.Character then
		task.spawn(setupCharacter, trackedPlayer, trackedPlayer.Character)
	end
end

Players.PlayerAdded:Connect(trackPlayer)
Players.PlayerRemoving:Connect(clearEffect)

for _, trackedPlayer in Players:GetPlayers() do
	trackPlayer(trackedPlayer)
end

RunService.Heartbeat:Connect(function(deltaTime)
	updateAccumulator += deltaTime
	if updateAccumulator < UPDATE_INTERVAL then
		return
	end
	updateAccumulator %= UPDATE_INTERVAL

	local camera = workspace.CurrentCamera
	local localCharacter = localPlayer.Character
	local localRoot = localCharacter and localCharacter:FindFirstChild("HumanoidRootPart")
	local viewerPosition = if camera
		then camera.CFrame.Position
		elseif localRoot and localRoot:IsA("BasePart")
		then localRoot.Position
		else nil

	if not viewerPosition then
		return
	end

	for trackedPlayer, effect in effectsByPlayer do
		if trackedPlayer.Character ~= effect.character
			or not effect.character.Parent
			or not effect.rootPart.Parent
			or effect.humanoid.Health <= 0
		then
			clearEffect(trackedPlayer)
			continue
		end

		local distance = (effect.rootPart.Position - viewerPosition).Magnitude
		if distance > MAX_RENDER_DISTANCE then
			continue
		end

		local velocity = effect.rootPart.AssemblyLinearVelocity
		local horizontalSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
		local state = effect.humanoid:GetState()
		local isWalking = horizontalSpeed >= MIN_WALK_SPEED
			and effect.humanoid.FloorMaterial ~= Enum.Material.Air
			and state ~= Enum.HumanoidStateType.Seated
			and state ~= Enum.HumanoidStateType.Jumping
			and state ~= Enum.HumanoidStateType.Freefall
			and effect.character:GetAttribute("WinterGliding") ~= true

		if not isWalking then
			continue
		end

		if distance <= FULL_DETAIL_DISTANCE then
			effect.dustEmitter:Emit(1)
			effect.grainEmitter:Emit(2)
		else
			effect.farStep = not effect.farStep
			if effect.farStep then
				effect.dustEmitter:Emit(1)
				effect.grainEmitter:Emit(1)
			end
		end
	end
end)
