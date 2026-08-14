local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local NORMAL_SPEED = 16
local SPRINT_SPEED = 30

local player = Players.LocalPlayer
local humanoid
local character
local sprinting = false
local lastState
local elapsed = 0

local function movementState()
	if character and character:GetAttribute("WinterGliding") then
		return "Glide", 0
	end
	if sprinting then return "Sprint", SPRINT_SPEED end
	return "Walk", NORMAL_SPEED
end

local function updateSpeed()
	if not humanoid then return end
	local state, speed = movementState()
	if state ~= lastState then
		lastState = state
		humanoid.WalkSpeed = speed
	end
end

local function bindCharacter(newCharacter)
	character = newCharacter
	humanoid = newCharacter:WaitForChild("Humanoid")
	newCharacter:GetAttributeChangedSignal("WinterGliding"):Connect(function()
		lastState = nil
		updateSpeed()
	end)
	lastState = nil
	updateSpeed()
end

UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.LeftControl then
		sprinting = true
		lastState = nil
		updateSpeed()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftControl then
		sprinting = false
		lastState = nil
		updateSpeed()
	end
end)

RunService.Heartbeat:Connect(function(deltaTime)
	elapsed += deltaTime
	if elapsed >= 0.1 then
		elapsed = 0
		updateSpeed()
	end
end)

if player.Character then bindCharacter(player.Character) end
player.CharacterAdded:Connect(bindCharacter)
