local CaptureService = game:GetService("CaptureService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local PhotoViewpointEvent = ReplicatedStorage:WaitForChild("PhotoViewpointEvent")

local gui = playerGui:WaitForChild("PhotoModeGui")
local topBar = gui:WaitForChild("TopBar")
local bottomBar = gui:WaitForChild("BottomBar")
local titleLabel = topBar:WaitForChild("TitleLabel")
local poseButton = bottomBar:WaitForChild("PoseButton")
local poseMenu = gui:WaitForChild("PoseMenu")
local standButton = poseMenu:WaitForChild("StandButton")
local sitButton = poseMenu:WaitForChild("SitButton")
local captureButton = bottomBar:WaitForChild("CaptureButton")
local exitButton = bottomBar:WaitForChild("ExitButton")
local countdownLabel = gui:WaitForChild("CountdownLabel")
local statusLabel = gui:WaitForChild("StatusLabel")
local flash = gui:WaitForChild("Flash")

local sessionActive = false
local captureBusy = false
local exiting = false
local currentSpot
local savedCameraState
local savedGuiStates = {}
local savedCoreGuiStates = {}
local hiddenParts = {}
local hiddenBillboards = {}
local focusPosition
local captureRequestId = 0
local photoIdleTrack
local photoAnimateScript
local photoAnimateWasEnabled
local currentPhotoPose = "Stand"
local poseChangeId = 0

local CORE_GUI_TYPES = {
	Enum.CoreGuiType.PlayerList,
	Enum.CoreGuiType.Health,
	Enum.CoreGuiType.Backpack,
	Enum.CoreGuiType.Chat,
	Enum.CoreGuiType.EmotesMenu,
}

local controls
pcall(function()
	local playerModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
	controls = playerModule:GetControls()
end)

local setStatus

local function stopPhotoTrack()
	poseChangeId += 1
	if photoIdleTrack then
		photoIdleTrack:Stop(0.1)
		photoIdleTrack:Destroy()
		photoIdleTrack = nil
	end
end

local function stopPhotoIdle()
	stopPhotoTrack()
	if photoAnimateScript and photoAnimateScript.Parent then
		photoAnimateScript.Enabled = photoAnimateWasEnabled
	end
	photoAnimateScript = nil
	photoAnimateWasEnabled = nil
	currentPhotoPose = "Stand"
end

local function updatePoseButtons()
	local activeColor = Color3.fromRGB(67, 145, 210)
	local normalColor = Color3.fromRGB(43, 47, 61)
	standButton.BackgroundColor3 = if currentPhotoPose == "Stand" then activeColor else normalColor
	sitButton.BackgroundColor3 = if currentPhotoPose == "Sit" then activeColor else normalColor
	poseButton.Text = "Pose: " .. currentPhotoPose
end

local function startPhotoIdle(character)
	stopPhotoIdle()
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not humanoid or not animator then
		return
	end

	local animateScript = character:FindFirstChild("Animate")
	if animateScript and animateScript:IsA("LocalScript") then
		photoAnimateScript = animateScript
		photoAnimateWasEnabled = animateScript.Enabled
		animateScript.Enabled = false
	end
	for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
		track:Stop(0.1)
	end
	currentPhotoPose = "Stand"
	updatePoseButtons()
end

local function applyPhotoPose(pose)
	if not sessionActive or captureBusy or (pose ~= "Stand" and pose ~= "Sit") then
		return
	end

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not humanoid or not animator then
		return
	end

	stopPhotoTrack()
	currentPhotoPose = pose
	poseMenu.Visible = false
	updatePoseButtons()
	PhotoViewpointEvent:FireServer("Pose", pose)

	if pose == "Stand" then
		setStatus("Standing still — ready for the photo.")
		return
	end

	local sitAnimation = Instance.new("Animation")
	sitAnimation.Name = "PhotoSitAnimation"
	sitAnimation.AnimationId = if humanoid.RigType == Enum.HumanoidRigType.R15
		then "rbxassetid://2506281703"
		else "rbxassetid://178130996"
	local success, sitTrack = pcall(function()
		return animator:LoadAnimation(sitAnimation)
	end)
	sitAnimation:Destroy()
	if not success or not sitTrack then
		currentPhotoPose = "Stand"
		updatePoseButtons()
		PhotoViewpointEvent:FireServer("Pose", "Stand")
		setStatus("Sit pose is unavailable for this avatar.")
		return
	end

	sitTrack.Name = "PhotoSitAnimation"
	sitTrack.Priority = Enum.AnimationPriority.Action
	sitTrack.Looped = true
	photoIdleTrack = sitTrack
	local requestId = poseChangeId
	sitTrack:Play(0.1, 1, 1)
	setStatus("Sitting still — ready for the photo.")

	task.spawn(function()
		for _ = 1, 30 do
			if sitTrack.Length > 0 or requestId ~= poseChangeId then
				break
			end
			RunService.Heartbeat:Wait()
		end
		if requestId ~= poseChangeId or photoIdleTrack ~= sitTrack or not sitTrack.IsPlaying then
			return
		end
		if sitTrack.Length > 0 then
			sitTrack.TimePosition = math.clamp(sitTrack.Length * 0.8, 0, math.max(0, sitTrack.Length - 0.03))
		end
		sitTrack:AdjustSpeed(0)
	end)
end

setStatus = function(message)
	statusLabel.Text = message or ""
end

local function setControlsEnabled(enabled)
	if not controls then
		return
	end
	if enabled then
		controls:Enable()
	else
		controls:Disable()
	end
end

local function hideOtherInterfaces()
	savedGuiStates = {}
	for _, child in ipairs(playerGui:GetChildren()) do
		if child:IsA("ScreenGui") and child ~= gui then
			savedGuiStates[child] = child.Enabled
			child.Enabled = false
		end
	end

	savedCoreGuiStates = {}
	for _, coreGuiType in ipairs(CORE_GUI_TYPES) do
		local success, enabled = pcall(function()
			return StarterGui:GetCoreGuiEnabled(coreGuiType)
		end)
		if success then
			savedCoreGuiStates[coreGuiType] = enabled
			pcall(function()
				StarterGui:SetCoreGuiEnabled(coreGuiType, false)
			end)
		end
	end
end

local function restoreOtherInterfaces()
	for screenGui, wasEnabled in pairs(savedGuiStates) do
		if screenGui.Parent then
			screenGui.Enabled = wasEnabled
		end
	end
	savedGuiStates = {}

	for coreGuiType, wasEnabled in pairs(savedCoreGuiStates) do
		pcall(function()
			StarterGui:SetCoreGuiEnabled(coreGuiType, wasEnabled)
		end)
	end
	savedCoreGuiStates = {}
end

local function hideOtherPlayers()
	for _, otherPlayer in ipairs(Players:GetPlayers()) do
		if otherPlayer ~= player and otherPlayer.Character then
			for _, descendant in ipairs(otherPlayer.Character:GetDescendants()) do
				if descendant:IsA("BasePart") then
					if hiddenParts[descendant] == nil then
						hiddenParts[descendant] = descendant.LocalTransparencyModifier
					end
					descendant.LocalTransparencyModifier = 1
				elseif descendant:IsA("BillboardGui") then
					if hiddenBillboards[descendant] == nil then
						hiddenBillboards[descendant] = descendant.Enabled
					end
					descendant.Enabled = false
				end
			end
		end
	end
end

local function restoreOtherPlayers()
	for part, oldTransparency in pairs(hiddenParts) do
		if part.Parent then
			part.LocalTransparencyModifier = oldTransparency
		end
	end
	hiddenParts = {}

	for billboard, wasEnabled in pairs(hiddenBillboards) do
		if billboard.Parent then
			billboard.Enabled = wasEnabled
		end
	end
	hiddenBillboards = {}
end

local function saveCamera(camera)
	savedCameraState = {
		camera = camera,
		cameraType = camera.CameraType,
		cameraSubject = camera.CameraSubject,
		cframe = camera.CFrame,
		focus = camera.Focus,
		fieldOfView = camera.FieldOfView,
	}
end

local function restoreCamera(immediate)
	local state = savedCameraState
	savedCameraState = nil
	if not state then
		return
	end

	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end

	RunService:UnbindFromRenderStep("PhotoViewpointFocus")
	camera.CameraType = Enum.CameraType.Scriptable

	if not immediate then
		local tween = TweenService:Create(
			camera,
			TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
			{CFrame = state.cframe, FieldOfView = state.fieldOfView}
		)
		tween:Play()
		tween.Completed:Wait()
	else
		camera.CFrame = state.cframe
		camera.FieldOfView = state.fieldOfView
	end

	camera.Focus = state.focus
	if state.cameraSubject and state.cameraSubject.Parent then
		camera.CameraSubject = state.cameraSubject
	end
	camera.CameraType = state.cameraType
end

local function flashScreen()
	flash.Visible = true
	flash.BackgroundTransparency = 0.12
	local tween = TweenService:Create(
		flash,
		TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{BackgroundTransparency = 1}
	)
	tween:Play()
	tween.Completed:Once(function()
		flash.Visible = false
	end)
end

local function cleanupSession(immediate, notifyServer)
	if not sessionActive and not exiting then
		return
	end

	sessionActive = false
	captureBusy = false
	exiting = true
	captureRequestId += 1
	countdownLabel.Visible = false
	poseMenu.Visible = false
	gui.Enabled = false
	stopPhotoIdle()

	restoreCamera(immediate)
	restoreOtherPlayers()
	restoreOtherInterfaces()
	setControlsEnabled(true)

	currentSpot = nil
	focusPosition = nil
	exiting = false

	if notifyServer then
		PhotoViewpointEvent:FireServer("Exit")
	end
end

local function enterSession(spot)
	if sessionActive or exiting or not spot or not spot:IsA("Model") then
		return
	end

	local cameraPoint = spot:FindFirstChild("PhotoCameraPoint")
	local subjectPoint = spot:FindFirstChild("PhotoSubjectPoint")
	local camera = Workspace.CurrentCamera
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not camera or not cameraPoint or not subjectPoint or not rootPart then
		PhotoViewpointEvent:FireServer("Exit")
		return
	end

	currentSpot = spot
	sessionActive = true
	captureBusy = false
	exiting = false
	saveCamera(camera)
	hideOtherInterfaces()
	if spot:GetAttribute("HideOtherPlayers") ~= false then
		hideOtherPlayers()
	end
	setControlsEnabled(false)
	startPhotoIdle(character)

	local displayName = spot:GetAttribute("DisplayName") or "Photo Viewpoint"
	titleLabel.Text = string.upper(displayName)
	poseMenu.Visible = false
	currentPhotoPose = "Stand"
	updatePoseButtons()
	setStatus("Standing still — choose a pose or take the photo.")
	gui.Enabled = true

	focusPosition = rootPart.Position + Vector3.new(0, 1.5, 0)
	local targetCFrame = CFrame.lookAt(cameraPoint.Position, focusPosition)
	local targetFieldOfView = spot:GetAttribute("FieldOfView") or 55
	local transitionTime = spot:GetAttribute("TransitionTime") or 0.8

	camera.CameraType = Enum.CameraType.Scriptable
	camera.Focus = CFrame.new(focusPosition)
	RunService:BindToRenderStep(
		"PhotoViewpointFocus",
		Enum.RenderPriority.Camera.Value + 1,
		function()
			local currentCamera = Workspace.CurrentCamera
			if sessionActive and currentCamera and focusPosition then
				currentCamera.Focus = CFrame.new(focusPosition)
			end
		end
	)

	local tween = TweenService:Create(
		camera,
		TweenInfo.new(transitionTime, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{CFrame = targetCFrame, FieldOfView = targetFieldOfView}
	)
	tween:Play()
end

local function finishCapture(requestId, capture)
	if requestId ~= captureRequestId or not sessionActive then
		return
	end

	captureBusy = false
	captureButton.Active = true
	captureButton.AutoButtonColor = true
	gui.Enabled = true
	flashScreen()

	if not capture then
		setStatus("Capture is unavailable here. Try again in the published experience.")
		return
	end

	setStatus("Screenshot ready — choose where to save it.")
	local saveSuccess = pcall(function()
		CaptureService:PromptSaveCapturesToGallery({capture}, function()
			if sessionActive then
				setStatus("Photo captured.")
			end
		end)
	end)
	if not saveSuccess then
		setStatus("Photo captured, but the gallery prompt is unavailable on this device.")
	end
end

local function takePhoto()
	poseMenu.Visible = false
	if not sessionActive or captureBusy or exiting then
		return
	end

	captureBusy = true
	captureButton.Active = false
	captureButton.AutoButtonColor = false
	setStatus("Get ready…")

	task.spawn(function()
		for number = 3, 1, -1 do
			if not sessionActive then
				captureBusy = false
				return
			end
			countdownLabel.Text = tostring(number)
			countdownLabel.Visible = true
			task.wait(0.75)
		end

		countdownLabel.Visible = false
		if not sessionActive then
			captureBusy = false
			return
		end

		hideOtherPlayers()
		gui.Enabled = false
		RunService.RenderStepped:Wait()
		RunService.RenderStepped:Wait()

		captureRequestId += 1
		local requestId = captureRequestId
		local success, errorMessage = pcall(function()
			CaptureService:TakeScreenshotCaptureAsync(function(capture)
				task.defer(finishCapture, requestId, capture)
			end, {})
		end)

		if not success then
			gui.Enabled = true
			captureBusy = false
			captureButton.Active = true
			captureButton.AutoButtonColor = true
			setStatus("Capture is unavailable here: " .. tostring(errorMessage))
			return
		end

		task.delay(8, function()
			if requestId == captureRequestId and captureBusy and sessionActive then
				gui.Enabled = true
				captureBusy = false
				captureButton.Active = true
				captureButton.AutoButtonColor = true
				setStatus("Capture timed out. Try again in the published experience.")
			end
		end)
	end)
end

poseButton.MouseButton1Click:Connect(function()
	if sessionActive and not captureBusy then
		poseMenu.Visible = not poseMenu.Visible
	end
end)

standButton.MouseButton1Click:Connect(function()
	applyPhotoPose("Stand")
end)

sitButton.MouseButton1Click:Connect(function()
	applyPhotoPose("Sit")
end)

captureButton.MouseButton1Click:Connect(function()
	takePhoto()
end)

exitButton.MouseButton1Click:Connect(function()
	if not exiting then
		cleanupSession(false, true)
	end
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if sessionActive and not processed
		and (input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB) then
		cleanupSession(false, true)
	end
end)

PhotoViewpointEvent.OnClientEvent:Connect(function(action, payload)
	if action == "Enter" then
		enterSession(payload)
	elseif action == "ForceExit" then
		local message = type(payload) == "string" and payload or ""
		cleanupSession(true, false)
		if message ~= "" then
			pcall(function()
				StarterGui:SetCore("SendNotification", {
					Title = "Photo Viewpoint",
					Text = message,
					Duration = 3,
				})
			end)
		end
	elseif action == "Denied" then
		pcall(function()
			StarterGui:SetCore("SendNotification", {
				Title = "Photo Viewpoint",
				Text = tostring(payload),
				Duration = 3,
			})
		end)
	end
end)

player.CharacterAdded:Connect(function()
	if sessionActive or exiting then
		cleanupSession(true, false)
	end
end)
