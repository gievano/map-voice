--[[
	EmoteWheelClient (LocalScript)
	Handles the emote wheel UI:
	- Press "." to toggle the wheel open/closed
	- Click an emote or press its number key to play it
	- Dynamically builds emote buttons from EmoteConfig
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local EmoteConfig = require(ReplicatedStorage:WaitForChild("EmoteConfig"))
local PlayEmote = ReplicatedStorage:WaitForChild("PlayEmote")
local CurrentPose = ReplicatedStorage:WaitForChild("CurrentPose")

-- Get the GUI
local gui = player:WaitForChild("PlayerGui"):WaitForChild("EmoteWheelGui")
local backdrop = gui:WaitForChild("Backdrop")
local container = gui:WaitForChild("WheelContainer")

local wheelOpen = false
local buttons = {}

-- Layout constants
local WHEEL_RADIUS = 160
local BUTTON_SIZE = 100

-- Build emote buttons dynamically from config
local function buildButtons()
	local count = #EmoteConfig
	for i, emote in ipairs(EmoteConfig) do
		-- Calculate circular position
		local angle = (math.pi * 2 / count) * (i - 1) - math.pi / 2
		local xOffset = math.cos(angle) * WHEEL_RADIUS
		local yOffset = math.sin(angle) * WHEEL_RADIUS

		-- Button container
		local btn = Instance.new("TextButton")
		btn.Name = "Emote_" .. emote.name
		btn.Size = UDim2.new(0, BUTTON_SIZE, 0, BUTTON_SIZE)
		btn.AnchorPoint = Vector2.new(0.5, 0.5)
		btn.Position = UDim2.new(0.5, xOffset, 0.5, yOffset)
		btn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
		btn.Text = ""
		btn.Parent = container

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 50)
		corner.Parent = btn

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(80, 80, 100)
		stroke.Thickness = 2
		stroke.Parent = btn

		-- Emoji icon
		local emoji = Instance.new("TextLabel")
		emoji.Name = "Emoji"
		emoji.Size = UDim2.new(1, 0, 0.6, 0)
		emoji.Position = UDim2.new(0, 0, 0, 5)
		emoji.BackgroundTransparency = 1
		emoji.Text = emote.emoji
		emoji.TextSize = 40
		emoji.Font = Enum.Font.GothamBold
		emoji.Parent = btn

		-- Emote name
		local nameLabel = Instance.new("TextLabel")
		nameLabel.Name = "Name"
		nameLabel.Size = UDim2.new(1, 0, 0.3, 0)
		nameLabel.Position = UDim2.new(0, 0, 0.6, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = emote.name
		nameLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
		nameLabel.Font = Enum.Font.GothamMedium
		nameLabel.TextSize = 14
		nameLabel.Parent = btn

		-- Hover effect
		local originalColor = btn.BackgroundColor3
		btn.MouseEnter:Connect(function()
			TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(60, 60, 80)}):Play()
		end)
		btn.MouseLeave:Connect(function()
			TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = originalColor}):Play()
		end)

		-- Click to play emote
		btn.MouseButton1Click:Connect(function()
			PlayEmote:FireServer(emote.animId)
			closeWheel()
		end)

		table.insert(buttons, {button = btn, emote = emote})
	end
end

-- Open the wheel with a fade/scale animation
local function openWheel()
	wheelOpen = true
	gui.Enabled = true

	-- Start from small/transparent and tween to full
	container.Size = UDim2.new(0, 300, 0, 300)
	container.Position = UDim2.new(0.5, -150, 0.5, -150)
	backdrop.BackgroundTransparency = 1

	TweenService:Create(backdrop, TweenInfo.new(0.2), {BackgroundTransparency = 0.5}):Play()
	TweenService:Create(container, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 500, 0, 500),
		Position = UDim2.new(0.5, -250, 0.5, -250),
	}):Play()
end

-- Close the wheel
function closeWheel()
	wheelOpen = false

	TweenService:Create(backdrop, TweenInfo.new(0.15), {BackgroundTransparency = 1}):Play()
	TweenService:Create(container, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = UDim2.new(0, 300, 0, 300),
		Position = UDim2.new(0.5, -150, 0.5, -150),
	}):Play()

	task.wait(0.15)
	if not wheelOpen then
		gui.Enabled = false
	end
end

-- Clicking the backdrop closes the wheel
backdrop.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		closeWheel()
	end
end)

-- Handle input
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	-- Ignore if typing in chat or a TextBox
	if gameProcessed then return end

	-- Toggle with "." key (disabled while a pose is active)
	if input.KeyCode == Enum.KeyCode.Period then
		if CurrentPose.Value ~= "none" then
			return
		end
		if wheelOpen then
			closeWheel()
		else
			openWheel()
		end
		return
	end

	-- Number key shortcuts when wheel is open
	if wheelOpen then
		for _, entry in ipairs(buttons) do
			if input.KeyCode == entry.emote.key then
				PlayEmote:FireServer(entry.emote.animId)
				closeWheel()
				return
			end
		end
	end
end)

-- Build the UI buttons
buildButtons()