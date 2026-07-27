--[[
	EmoteHandler (Server Script)
	Listens for PlayEmote RemoteEvent from clients,
	validates the emote, and plays the animation on the player's character.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayEmote = ReplicatedStorage:WaitForChild("PlayEmote")
local EmoteConfig = require(ReplicatedStorage:WaitForChild("EmoteConfig"))

-- Build a lookup table from animId -> emote entry for fast validation
local emoteLookup = {}
for _, emote in ipairs(EmoteConfig) do
	emoteLookup[emote.animId] = emote
end

PlayEmote.OnServerEvent:Connect(function(player, animId)
	-- Validate the emote exists
	if not emoteLookup[animId] then
		warn("[EmoteHandler] Invalid emote ID from", player.Name)
		return
	end

	local character = player.Character
	if not character then return end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then return end

	-- Stop any currently playing emote animation
	for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
		if track.Name == "EmoteAnimation" then
			track:Stop(0.1)
		end
	end

	-- Load and play the new emote
	local anim = Instance.new("Animation")
	anim.AnimationId = animId
	anim.Name = "EmoteAnimation"

	local track = animator:LoadAnimation(anim)
	track:Play()

	-- Clean up the Animation instance after the track loads
	anim:Destroy()
end)