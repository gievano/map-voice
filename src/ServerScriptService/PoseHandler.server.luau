--[[
	PoseHandler (Server Script)
	Receives pose requests from clients and applies/removes poses.
	- "sit": Uses Humanoid.Sit = true (player can jump to unsit)
	- "lay": Plays a looping lay animation with movement frozen
	- "none": Removes the current pose and restores normal movement

	Also detects when a player unsits by jumping and notifies the client.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SetPose = ReplicatedStorage:WaitForChild("SetPose")

local LAY_ANIM_ID = "rbxassetid://5230803310"

-- Track each player's original movement values and sit listener
local playerStates = {}

local function clearPose(player)
	local state = playerStates[player]
	if not state then return end

	local character = player.Character
	if character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			-- Restore movement
			humanoid.WalkSpeed = state.walkSpeed
			humanoid.JumpPower = state.jumpPower
			humanoid.JumpHeight = state.jumpHeight
			humanoid.Sit = false

			-- Stop pose animation
			local animator = humanoid:FindFirstChildOfClass("Animator")
			if animator then
				for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
					if track.Name == "PoseAnimation" then
						track:Stop(0.2)
					end
				end
			end
		end
	end

	-- Disconnect sit listener
	if state.sitConn then
		state.sitConn:Disconnect()
		state.sitConn = nil
	end

	playerStates[player] = nil
end

local function applyPose(player, pose)
	local character = player.Character
	if not character then return end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end

	-- Clear any existing pose first
	clearPose(player)

	if pose == "none" then
		return
	end

	-- Store original movement values
	local state = {
		walkSpeed = humanoid.WalkSpeed,
		jumpPower = humanoid.JumpPower,
		jumpHeight = humanoid.JumpHeight,
		sitConn = nil,
	}
	playerStates[player] = state

	if pose == "sit" then
		humanoid.Sit = true

		-- Listen for the player un-sitting by jumping
		state.sitConn = humanoid:GetPropertyChangedSignal("Sit"):Connect(function()
			if not humanoid.Sit then
				-- Player jumped to unsit
				clearPose(player)
				SetPose:FireClient(player, "none")
			end
		end)

	elseif pose == "lay" then
		-- Freeze movement
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
		humanoid.JumpHeight = 0

		-- Play looping lay animation
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if animator then
			local anim = Instance.new("Animation")
			anim.AnimationId = LAY_ANIM_ID
			anim.Name = "PoseAnimation"

			local track = animator:LoadAnimation(anim)
			track.Name = "PoseAnimation"
			track.Looped = true
			track.Priority = Enum.AnimationPriority.Action
			track:Play()

			anim:Destroy()
		end
	end
end

SetPose.OnServerEvent:Connect(function(player, pose)
	applyPose(player, pose)
end)

-- Clean up when players leave
game:GetService("Players").PlayerRemoving:Connect(function(player)
	clearPose(player)
end)

-- Re-apply pose if character respawns while a pose is active
-- (Not needed since poses are toggled off on death/clearPose)
-- But handle character removal:
game:GetService("Players").PlayerRemoving:Connect(function(player)
	playerStates[player] = nil
end)