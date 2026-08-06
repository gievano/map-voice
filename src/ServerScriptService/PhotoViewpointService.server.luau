local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local PhotoSpots = Workspace:WaitForChild("PhotoSpots")
local PhotoViewpointEvent = ReplicatedStorage:WaitForChild("PhotoViewpointEvent")

local activeSessions = {}
local occupiedSpots = {}
local boundPrompts = {}

local function getSpotFromPrompt(prompt)
	local current = prompt.Parent
	while current and current ~= PhotoSpots do
		if current:IsA("Model") and current.Parent == PhotoSpots then
			return current
		end
		current = current.Parent
	end
	return nil
end

local function restoreCharacter(state)
	local humanoid = state.humanoid
	local rootPart = state.rootPart
	if humanoid and humanoid.Parent then
		humanoid.WalkSpeed = state.walkSpeed
		humanoid.JumpPower = state.jumpPower
		humanoid.JumpHeight = state.jumpHeight
		humanoid.AutoRotate = state.autoRotate
	end
	if rootPart and rootPart.Parent then
		if state.standingCFrame then
			rootPart.CFrame = state.standingCFrame
			rootPart.AssemblyLinearVelocity = Vector3.zero
			rootPart.AssemblyAngularVelocity = Vector3.zero
		end
		rootPart.Anchored = state.rootAnchored
	end
	if humanoid and humanoid.Parent and humanoid.Health > 0 then
		humanoid:ChangeState(state.humanoidState or Enum.HumanoidStateType.Running)
	end
end

local function endSession(player, notifyClient, message)
	local state = activeSessions[player]
	if not state then
		return
	end

	activeSessions[player] = nil
	if occupiedSpots[state.spot] == player then
		occupiedSpots[state.spot] = nil
	end
	if state.prompt and state.prompt.Parent then
		state.prompt.Enabled = state.promptWasEnabled
	end
	restoreCharacter(state)

	if notifyClient and player.Parent then
		PhotoViewpointEvent:FireClient(player, "ForceExit", message or "")
	end
end

local function beginSession(player, prompt)
	if activeSessions[player] then
		PhotoViewpointEvent:FireClient(player, "Denied", "You are already using a photo spot.")
		return
	end

	local spot = getSpotFromPrompt(prompt)
	local subjectPoint = spot and spot:FindFirstChild("PhotoSubjectPoint")
	local cameraPoint = spot and spot:FindFirstChild("PhotoCameraPoint")
	if not spot or not subjectPoint or not cameraPoint
		or not subjectPoint:IsA("BasePart") or not cameraPoint:IsA("BasePart") then
		PhotoViewpointEvent:FireClient(player, "Denied", "This photo spot is not ready.")
		return
	end

	local occupyingPlayer = occupiedSpots[spot]
	if occupyingPlayer and occupyingPlayer ~= player then
		PhotoViewpointEvent:FireClient(player, "Denied", "This viewpoint is currently in use.")
		return
	end

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not humanoid or not rootPart or humanoid.Health <= 0 then
		PhotoViewpointEvent:FireClient(player, "Denied", "Your character is not ready.")
		return
	end

	local allowedDistance = prompt.MaxActivationDistance + 6
	if (rootPart.Position - subjectPoint.Position).Magnitude > allowedDistance then
		PhotoViewpointEvent:FireClient(player, "Denied", "Move closer to the viewpoint.")
		return
	end

	local state = {
		spot = spot,
		prompt = prompt,
		promptWasEnabled = prompt.Enabled,
		character = character,
		humanoid = humanoid,
		rootPart = rootPart,
		walkSpeed = humanoid.WalkSpeed,
		jumpPower = humanoid.JumpPower,
		jumpHeight = humanoid.JumpHeight,
		autoRotate = humanoid.AutoRotate,
		rootAnchored = rootPart.Anchored,
		humanoidState = humanoid:GetState(),
	}
	activeSessions[player] = state
	occupiedSpots[spot] = player
	prompt.Enabled = false

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = {character, PhotoSpots}

	local rayOrigin = subjectPoint.Position + Vector3.new(0, 10, 0)
	local groundResult = Workspace:Raycast(rayOrigin, Vector3.new(0, -100, 0), raycastParams)
	local groundY = if groundResult
		then groundResult.Position.Y
		else subjectPoint.Position.Y - subjectPoint.Size.Y * 0.5
	local standingHeight = humanoid.HipHeight + rootPart.Size.Y * 0.5 + 0.05
	local rootPosition = Vector3.new(
		subjectPoint.Position.X,
		groundY + standingHeight,
		subjectPoint.Position.Z
	)

	local cameraDirection = Vector3.new(
		cameraPoint.Position.X - rootPosition.X,
		0,
		cameraPoint.Position.Z - rootPosition.Z
	)
	if cameraDirection.Magnitude < 0.01 then
		cameraDirection = Vector3.new(0, 0, -1)
	else
		cameraDirection = cameraDirection.Unit
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if animator then
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			if track.Name == "EmoteAnimation" then
				track:Stop(0.15)
			end
		end
	end

	rootPart.AssemblyLinearVelocity = Vector3.zero
	rootPart.AssemblyAngularVelocity = Vector3.zero
	character:PivotTo(CFrame.lookAt(rootPosition, rootPosition + cameraDirection))
	humanoid:Move(Vector3.zero, false)
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	humanoid.AutoRotate = false
	rootPart.Anchored = true
	state.standingCFrame = rootPart.CFrame
	state.sitOffset = math.clamp(
		humanoid.HipHeight * 0.65 + rootPart.Size.Y * 0.15,
		0.75,
		2.25
	)
	state.currentPose = "Stand"

	PhotoViewpointEvent:FireClient(player, "Enter", spot)

	local timeout = spot:GetAttribute("SessionTimeout") or 120
	task.delay(timeout, function()
		if activeSessions[player] == state then
			endSession(player, true, "Photo session timed out.")
		end
	end)
end

local function setSessionPose(player, pose)
	local state = activeSessions[player]
	if not state or (pose ~= "Stand" and pose ~= "Sit") then
		return
	end

	local rootPart = state.rootPart
	if not rootPart or not rootPart.Parent or not state.standingCFrame then
		return
	end

	state.currentPose = pose
	if pose == "Sit" then
		rootPart.CFrame = state.standingCFrame * CFrame.new(0, -state.sitOffset, 0)
	else
		rootPart.CFrame = state.standingCFrame
	end
	rootPart.AssemblyLinearVelocity = Vector3.zero
	rootPart.AssemblyAngularVelocity = Vector3.zero
end

local function bindPrompt(prompt)
	if boundPrompts[prompt] or not prompt:IsA("ProximityPrompt") then
		return
	end
	if prompt.Name ~= "TakePhotoPrompt" or not getSpotFromPrompt(prompt) then
		return
	end
	boundPrompts[prompt] = true
	prompt.Triggered:Connect(function(player)
		beginSession(player, prompt)
	end)
	prompt.Destroying:Connect(function()
		boundPrompts[prompt] = nil
	end)
end

for _, descendant in ipairs(PhotoSpots:GetDescendants()) do
	bindPrompt(descendant)
end
PhotoSpots.DescendantAdded:Connect(bindPrompt)

PhotoViewpointEvent.OnServerEvent:Connect(function(player, action, payload)
	if action == "Exit" then
		endSession(player, false)
	elseif action == "Pose" then
		setSessionPose(player, payload)
	end
end)

local function setupPlayer(player)
	player.CharacterRemoving:Connect(function(character)
		local state = activeSessions[player]
		if state and state.character == character then
			endSession(player, true)
		end
	end)
end

for _, player in ipairs(Players:GetPlayers()) do
	setupPlayer(player)
end
Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
	endSession(player, false)
end)
