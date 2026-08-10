-- DEBUG SPRINT SCRIPT - Left Control

local player = game.Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")

print("Script started!") -- This should appear in Output

local NORMAL_SPEED = 16
local SPRINT_SPEED = 30
local isSprinting = false
local humanoid = nil

local function getHumanoid()
	local character = player.Character
	if character then
		return character:WaitForChild("Humanoid")
	end
	return nil
end

local function startSprint()
	print("startSprint called!") -- Debug
	humanoid = getHumanoid()
	if humanoid then
		print("Humanoid found! Setting speed to " .. SPRINT_SPEED) -- Debug
		humanoid.WalkSpeed = SPRINT_SPEED
		isSprinting = true
	else
		print("Humanoid NOT found!") -- Debug
	end
end

local function stopSprint()
	print("stopSprint called!") -- Debug
	humanoid = getHumanoid()
	if humanoid then
		print("Resetting speed to " .. NORMAL_SPEED) -- Debug
		humanoid.WalkSpeed = NORMAL_SPEED
		isSprinting = false
	end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	print("Key pressed: " .. tostring(input.KeyCode)) -- Debug - shows which key you pressed

	if gameProcessed then 
		print("Game processed the input (you were typing in chat)") -- Debug
		return 
	end

	if input.KeyCode == Enum.KeyCode.LeftControl then
		print("Left Control detected!") -- Debug
		startSprint()
	end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
	print("Key released: " .. tostring(input.KeyCode)) -- Debug

	if gameProcessed then return end

	if input.KeyCode == Enum.KeyCode.LeftControl then
		print("Left Control released!") -- Debug
		stopSprint()
	end
end)

player.CharacterAdded:Connect(function(newCharacter)
	print("Character respawned!") -- Debug
	humanoid = newCharacter:WaitForChild("Humanoid")
	if isSprinting then
		humanoid.WalkSpeed = SPRINT_SPEED
	else
		humanoid.WalkSpeed = NORMAL_SPEED
	end
end)