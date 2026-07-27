--[[
	PoseToggleClient (LocalScript)
	Manages the Pose toggle GUI on the right side of the screen.
	- Click "Pose" button to expand/collapse the pose panel
	- Click "Sit" or "Lay" to toggle that pose on/off
	- Active pose is highlighted in the panel
	- Updates ReplicatedStorage.CurrentPose so EmoteWheelClient can check it
	- Listens for server-initiated pose changes (e.g. unsit by jumping)
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local SetPose = ReplicatedStorage:WaitForChild("SetPose")
local CurrentPose = ReplicatedStorage:WaitForChild("CurrentPose")

local gui = player:WaitForChild("PlayerGui"):WaitForChild("PoseGui")
local poseButton = gui:WaitForChild("PoseButton")
local panel = gui:WaitForChild("Panel")
local sitBtn = panel:WaitForChild("SitButton")
local layBtn = panel:WaitForChild("LayButton")
local closeBtn = panel:WaitForChild("CloseButton")

local panelOpen = false
local currentPose = "none"

-- Colors
local COLOR_NORMAL = Color3.fromRGB(40, 40, 50)
local COLOR_ACTIVE = Color3.fromRGB(60, 140, 220)
local COLOR_STROKE_NORMAL = Color3.fromRGB(80, 80, 100)
local COLOR_STROKE_ACTIVE = Color3.fromRGB(100, 180, 255)

-- Update visual state of buttons
local function updateButtonHighlights()
	-- Sit button
	if currentPose == "sit" then
		sitBtn.BackgroundColor3 = COLOR_ACTIVE
		sitBtn.Stroke.Color = COLOR_STROKE_ACTIVE
		sitBtn.Text = "  Sit  ✓"
	else
		sitBtn.BackgroundColor3 = COLOR_NORMAL
		sitBtn.Stroke.Color = COLOR_STROKE_NORMAL
		sitBtn.Text = "  Sit"
	end

	-- Lay button
	if currentPose == "lay" then
		layBtn.BackgroundColor3 = COLOR_ACTIVE
		layBtn.Stroke.Color = COLOR_STROKE_ACTIVE
		layBtn.Text = "  Lay  ✓"
	else
		layBtn.BackgroundColor3 = COLOR_NORMAL
		layBtn.Stroke.Color = COLOR_STROKE_NORMAL
		layBtn.Text = "  Lay"
	end
end

-- Set the current pose and sync everything
local function setPose(pose)
	currentPose = pose
	CurrentPose.Value = pose
	updateButtonHighlights()
end

-- Toggle panel open/closed
local function togglePanel()
	panelOpen = not panelOpen
	if panelOpen then
		panel.Visible = true
		panel.Size = UDim2.new(0, 200, 0, 0)
		TweenService:Create(panel, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 200, 0, 160),
		}):Play()
	else
		local tween = TweenService:Create(panel, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 200, 0, 0),
		})
		tween:Play()
		tween.Completed:Connect(function()
			if not panelOpen then
				panel.Visible = false
			end
		end)
	end
end

-- Button handlers
poseButton.MouseButton1Click:Connect(togglePanel)

closeBtn.MouseButton1Click:Connect(togglePanel)

sitBtn.MouseButton1Click:Connect(function()
	if currentPose == "sit" then
		-- Toggle off
		SetPose:FireServer("none")
		setPose("none")
	else
		-- Switch to sit (or activate from none)
		SetPose:FireServer("sit")
		setPose("sit")
	end
end)

layBtn.MouseButton1Click:Connect(function()
	if currentPose == "lay" then
		-- Toggle off
		SetPose:FireServer("none")
		setPose("none")
	else
		-- Switch to lay (or activate from none)
		SetPose:FireServer("lay")
		setPose("lay")
	end
end)

-- Listen for server-initiated pose changes (e.g. unsit by jumping)
SetPose.OnClientEvent:Connect(function(pose)
	setPose(pose)
end)

-- Clicking outside the panel closes it
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if panelOpen and input.UserInputType == Enum.UserInputType.MouseButton1 then
		-- Check if click is outside both the panel and the pose button
		local mousePos = UserInputService:GetMouseLocation()
		local panelPos = panel.AbsolutePosition
		local panelSize = panel.AbsoluteSize
		local btnPos = poseButton.AbsolutePosition
		local btnSize = poseButton.AbsoluteSize

		local inPanel = mousePos.X >= panelPos.X and mousePos.X <= panelPos.X + panelSize.X
			and mousePos.Y >= panelPos.Y and mousePos.Y <= panelPos.Y + panelSize.Y
		local inButton = mousePos.X >= btnPos.X and mousePos.X <= btnPos.X + btnSize.X
			and mousePos.Y >= btnPos.Y and mousePos.Y <= btnPos.Y + btnSize.Y

		if not inPanel and not inButton then
			togglePanel()
		end
	end
end)

-- Initialize
updateButtonHighlights()