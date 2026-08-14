local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NameplateConfig = require(ReplicatedStorage:WaitForChild("NameplateConfig"))

local function applyCharacterSettings(character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
end

local function validateStyle(player)
	local styleName = player:GetAttribute("NameplateStyle")
	if not NameplateConfig.isValidStyle(styleName) then
		player:SetAttribute("NameplateStyle", NameplateConfig.DEFAULT_STYLE)
	end
end

local function onPlayerAdded(player)
	validateStyle(player)
	player:GetAttributeChangedSignal("NameplateStyle"):Connect(function()
		validateStyle(player)
	end)

	if player.Character then
		task.defer(applyCharacterSettings, player.Character)
	end
	player.CharacterAdded:Connect(applyCharacterSettings)
end

for _, player in ipairs(Players:GetPlayers()) do
	task.defer(onPlayerAdded, player)
end
Players.PlayerAdded:Connect(onPlayerAdded)
