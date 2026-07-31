local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage:WaitForChild("WardrobeCatalog"))
local WardrobeRequest = ReplicatedStorage:WaitForChild("WardrobeRequest")

local REQUEST_COOLDOWN = 0.35
local states = {}

local function getHumanoid(player)
	local character = player.Character
	if not character then
		return nil
	end
	return character:FindFirstChildOfClass("Humanoid")
end

local function captureOriginal(player)
	local state = states[player]
	if not state or state.originalDescription then
		return state and state.originalDescription
	end

	local humanoid = getHumanoid(player)
	if not humanoid then
		return nil
	end

	local success, description = pcall(function()
		return humanoid:GetAppliedDescription()
	end)
	if success then
		state.originalDescription = description
		return description
	end

	warn("[WardrobeService] Failed to capture original avatar for", player.Name, description)
	return nil
end

local function applyKeys(player, selectedKeys)
	local state = states[player]
	local humanoid = getHumanoid(player)
	if not state or not humanoid or humanoid.Health <= 0 then
		return false, "Character is not ready"
	end

	local original = captureOriginal(player)
	if not original then
		return false, "Original avatar is not ready"
	end

	local validated = Catalog.ValidateSelection(selectedKeys)
	local description = Catalog.BuildDescription(original, validated)

	local success, errorMessage = pcall(function()
		humanoid:ApplyDescriptionResetAsync(description)
	end)
	description:Destroy()

	if not success then
		warn("[WardrobeService] Could not apply wardrobe for", player.Name, errorMessage)
		return false, "Could not load this wardrobe selection"
	end

	state.selectedKeys = validated
	return true, "Winter look equipped"
end

local function restoreOriginal(player)
	local state = states[player]
	local humanoid = getHumanoid(player)
	if not state or not humanoid or humanoid.Health <= 0 then
		return false, "Character is not ready"
	end

	local original = captureOriginal(player)
	if not original then
		return false, "Original avatar is not ready"
	end

	local description = original:Clone()
	local success, errorMessage = pcall(function()
		humanoid:ApplyDescriptionResetAsync(description)
	end)
	description:Destroy()

	if not success then
		warn("[WardrobeService] Could not restore avatar for", player.Name, errorMessage)
		return false, "Could not restore your avatar"
	end

	state.selectedKeys = {}
	return true, "Original avatar restored"
end

local function onCharacterAppearanceLoaded(player, character)
	local state = states[player]
	if not state then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
		or character:WaitForChild("Humanoid", 10)
	if not humanoid then
		return
	end

	if not state.originalDescription then
		captureOriginal(player)
		return
	end

	if #state.selectedKeys > 0 then
		task.defer(function()
			if player.Character == character then
				applyKeys(player, state.selectedKeys)
			end
		end)
	end
end

local function setupPlayer(player)
	states[player] = {
		originalDescription = nil,
		selectedKeys = {},
		lastRequest = 0,
	}

	player.CharacterAppearanceLoaded:Connect(function(character)
		onCharacterAppearanceLoaded(player, character)
	end)

	if player.Character and player:HasAppearanceLoaded() then
		task.defer(onCharacterAppearanceLoaded, player, player.Character)
	end
end

WardrobeRequest.OnServerInvoke = function(player, action, selectedKeys)
	local state = states[player]
	if not state then
		return false, "Wardrobe is not ready"
	end

	local now = os.clock()
	if now - state.lastRequest < REQUEST_COOLDOWN then
		return false, "Please wait a moment"
	end
	state.lastRequest = now

	if action == "apply" then
		return applyKeys(player, selectedKeys)
	elseif action == "restore" then
		return restoreOriginal(player)
	end

	return false, "Unknown wardrobe request"
end

for _, player in ipairs(Players:GetPlayers()) do
	setupPlayer(player)
end
Players.PlayerAdded:Connect(setupPlayer)

Players.PlayerRemoving:Connect(function(player)
	local state = states[player]
	if state and state.originalDescription then
		state.originalDescription:Destroy()
	end
	states[player] = nil
end)
