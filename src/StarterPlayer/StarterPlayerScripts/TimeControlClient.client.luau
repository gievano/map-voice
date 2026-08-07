--[[
	TimeControlClient (LocalScript in StarterPlayerScripts)
	Pattern: Exactly like PoseToggleClient
	- Button trigger show/hide
	- TweenService untuk smooth animation
	- Click outside tutup panel
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Wait untuk GUI
local gui = playerGui:WaitForChild("TimeControlGui")
local button = gui:WaitForChild("TimeSettingButton")
local panel = gui:WaitForChild("TimePanel")

-- Panel elements
local header = panel:WaitForChild("Header")
local closeBtn = header:WaitForChild("CloseButton")
local content = panel:WaitForChild("Content")

local autoBtn = content:WaitForChild("AutoButton")
local lockBtn = content:WaitForChild("LockButton")
local timeValue = content:WaitForChild("TimeValue")
local sliderBg = content:WaitForChild("SliderBg")
local sliderFill = sliderBg:WaitForChild("SliderFill")
local sliderButton = sliderBg:WaitForChild("SliderButton")
local buttonGrid = content:WaitForChild("ButtonGrid")

-- RemoteEvent
local timeControlEvent = ReplicatedStorage:WaitForChild("TimeControlEvent")

-- State
local panelOpen = false
local currentMode = "auto"
local currentHour = 12
local dragging = false

local function formatTime(hour)
	local h = math.floor(hour)
	local m = math.floor((hour - h) * 60)
	return string.format("%02d:%02d", h, m)
end

local function updateModeUI()
	if currentMode == "auto" then
		autoBtn.BackgroundColor3 = Color3.fromRGB(65, 140, 65)
		lockBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
		sliderBg.Visible = false
		content:FindFirstChild("SliderLabel").Visible = false
		content:FindFirstChild("PresetsLabel").Visible = false
		buttonGrid.Visible = false
	else
		autoBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
		lockBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
		sliderBg.Visible = true
		content:FindFirstChild("SliderLabel").Visible = true
		content:FindFirstChild("PresetsLabel").Visible = true
		buttonGrid.Visible = true
	end
end

local function updateSlider(hour)
	currentHour = math.clamp(hour, 0, 23.999)
	local ratio = currentHour / 24
	sliderFill.Size = UDim2.new(ratio, 0, 1, 0)
	sliderButton.Position = UDim2.new(ratio, -8, 0.5, -3)
	timeValue.Text = formatTime(currentHour)
end

local function setMode(mode)
	currentMode = mode
	updateModeUI()
	timeControlEvent:FireServer("setMode", mode)
end

local function setHour(hour)
	updateSlider(hour)
	if currentMode == "lock" then
		timeControlEvent:FireServer("setHour", hour)
	end
end

-- Toggle panel (with tween animation like Pose)
local function togglePanel()
	panelOpen = not panelOpen
	
	if panelOpen then
		print("[TimeControl] Panel opening...")
		panel.Visible = true
		TweenService:Create(panel, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 300, 0, 450),
		}):Play()
	else
		print("[TimeControl] Panel closing...")
		local tween = TweenService:Create(panel, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 300, 0, 0),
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
button.MouseButton1Click:Connect(togglePanel)
closeBtn.MouseButton1Click:Connect(togglePanel)

autoBtn.MouseButton1Click:Connect(function()
	setMode("auto")
end)

lockBtn.MouseButton1Click:Connect(function()
	setMode("lock")
end)

-- Slider handling
local function onSliderDrag(input)
	local relativeX = (input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X
	relativeX = math.clamp(relativeX, 0, 1)
	local hour = relativeX * 24
	setHour(hour)
end

sliderButton.MouseButton1Down:Connect(function()
	dragging = true
end)

sliderButton.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		onSliderDrag(input)
	end
end)

sliderBg.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		onSliderDrag(input)
		setHour(currentHour)
	end
end)

-- Preset buttons
buttonGrid:FindFirstChild("SunriseBtn").MouseButton1Click:Connect(function()
	setMode("lock")
	setHour(6)
end)

buttonGrid:FindFirstChild("DayBtn").MouseButton1Click:Connect(function()
	setMode("lock")
	setHour(12)
end)

buttonGrid:FindFirstChild("SunsetBtn").MouseButton1Click:Connect(function()
	setMode("lock")
	setHour(18)
end)

buttonGrid:FindFirstChild("NightBtn").MouseButton1Click:Connect(function()
	setMode("lock")
	setHour(22)
end)

-- Click outside to close (like Wardrobe pattern)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if panelOpen and input.UserInputType == Enum.UserInputType.MouseButton1 then
		local mousePos = UserInputService:GetMouseLocation()
		local panelPos = panel.AbsolutePosition
		local panelSize = panel.AbsoluteSize
		local btnPos = button.AbsolutePosition
		local btnSize = button.AbsoluteSize
		
		local inPanel = mousePos.X >= panelPos.X and mousePos.X <= panelPos.X + panelSize.X
			and mousePos.Y >= panelPos.Y and mousePos.Y <= panelPos.Y + panelSize.Y
		local inButton = mousePos.X >= btnPos.X and mousePos.X <= btnPos.X + btnSize.X
			and mousePos.Y >= btnPos.Y and mousePos.Y <= btnPos.Y + btnSize.Y
		
		if not inPanel and not inButton then
			togglePanel()
		end
	end
end)

-- Listen for server state updates
Lighting:GetAttributeChangedSignal("TimeControlMode"):Connect(function()
	currentMode = Lighting:GetAttribute("TimeControlMode") or "auto"
	updateModeUI()
end)

Lighting:GetAttributeChangedSignal("TimeControlLockedHour"):Connect(function()
	local hour = Lighting:GetAttribute("TimeControlLockedHour")
	if hour then
		updateSlider(hour)
	end
end)

-- Update time display
RunService.RenderStepped:Connect(function()
	if currentMode == "auto" then
		local logicalClockTime = Lighting:GetAttribute("DayNightLogicalClockTime") or Lighting.ClockTime
		timeValue.Text = formatTime(logicalClockTime)
	end
end)

-- Initialize
local initialMode = Lighting:GetAttribute("TimeControlMode") or "auto"
local initialHour = Lighting:GetAttribute("TimeControlLockedHour") or 12
currentMode = initialMode
updateModeUI()
updateSlider(initialHour)

print("[TimeControl] Client script loaded!")
