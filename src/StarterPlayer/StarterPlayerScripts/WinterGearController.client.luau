local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local CONFIG = {
	["Ice Skates"] = {
		materials = {[Enum.Material.Ice] = true, [Enum.Material.Glacier] = true},
		acceleration = 30,
		drag = 0.45,
		maxSpeed = 22,
	},
	Skis = {
		materials = {[Enum.Material.Snow] = true},
		acceleration = 24,
		drag = 0.16,
		maxSpeed = 30,
		downhill = 0.35,
	},
}

local character
local humanoid
local root
local activeGear
local connectedTools = setmetatable({}, {__mode = "k"})
local gliding = false
local glideVelocity = Vector3.zero

local function setGliding(value)
	if gliding == value then return end
	gliding = value
	if value and root then
		local velocity = root.AssemblyLinearVelocity
		glideVelocity = Vector3.new(velocity.X, 0, velocity.Z)
	else
		glideVelocity = Vector3.zero
	end
	if character then character:SetAttribute("WinterGliding", value) end
end

local function clearVisuals()
	if not character then return end
	local visuals = character:FindFirstChild("WinterGearVisuals")
	if visuals then visuals:Destroy() end
end

local function weldedPart(folder, foot, className, name, size, color, material, relativeCFrame)
	local part = Instance.new(className)
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = material
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Massless = true
	local base = root and CFrame.fromMatrix(foot.Position, root.CFrame.XVector, root.CFrame.YVector, root.CFrame.ZVector) or foot.CFrame
	part.CFrame = base * relativeCFrame
	part.Parent = folder

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = foot
	weld.Part1 = part
	weld.Parent = part
	return part
end

local function feet()
	if not character then return {} end
	local left = character:FindFirstChild("LeftFoot") or character:FindFirstChild("Left Leg")
	local right = character:FindFirstChild("RightFoot") or character:FindFirstChild("Right Leg")
	return {left, right}
end

local function buildSkates(folder)
	for _, foot in ipairs(feet()) do
		if foot and foot:IsA("BasePart") then
			local bootHeight = math.min(foot.Size.Y + 0.08, 0.78)
			local bootSize = Vector3.new(math.max(foot.Size.X + 0.1, 0.9), bootHeight, math.max(foot.Size.Z + 0.12, 1.25))
			local bootY = -foot.Size.Y / 2 + bootHeight / 2
			weldedPart(folder, foot, "Part", "SkateBoot", bootSize, Color3.fromRGB(22, 55, 88), Enum.Material.SmoothPlastic, CFrame.new(0, bootY, 0))
			weldedPart(folder, foot, "Part", "SkateBlade", Vector3.new(0.12, 0.16, 1.75), Color3.fromRGB(190, 232, 242), Enum.Material.Metal, CFrame.new(0, -(foot.Size.Y / 2 + 0.1), -0.08))
			weldedPart(folder, foot, "WedgePart", "SkateToe", Vector3.new(0.12, 0.28, 0.34), Color3.fromRGB(190, 232, 242), Enum.Material.Metal, CFrame.new(0, -(foot.Size.Y / 2 + 0.04), -0.94) * CFrame.Angles(math.rad(-18), 0, 0))
		end
	end
end

local function buildSkis(folder)
	for index, foot in ipairs(feet()) do
		if foot and foot:IsA("BasePart") then
			local boardColor = index == 1 and Color3.fromRGB(226, 57, 80) or Color3.fromRGB(39, 184, 220)
			local y = -(foot.Size.Y / 2 + 0.08)
			weldedPart(folder, foot, "Part", "SkiBoard", Vector3.new(0.72, 0.12, 4.5), boardColor, Enum.Material.SmoothPlastic, CFrame.new(0, y, -0.35))
			weldedPart(folder, foot, "WedgePart", "SkiTip", Vector3.new(0.72, 0.38, 0.62), boardColor, Enum.Material.SmoothPlastic, CFrame.new(0, y + 0.11, -2.58) * CFrame.Angles(math.rad(-16), 0, 0))
			weldedPart(folder, foot, "Part", "SkiBinding", Vector3.new(0.62, 0.28, 0.72), Color3.fromRGB(22, 40, 61), Enum.Material.Metal, CFrame.new(0, y + 0.16, 0.08))
		end
	end
end

local function setGear(name)
	setGliding(false)
	clearVisuals()
	activeGear = CONFIG[name] and name or nil
	if not activeGear or not character then
		if character then character:SetAttribute("WinterGear", nil) end
		return
	end

	character:SetAttribute("WinterGear", activeGear)
	local folder = Instance.new("Folder")
	folder.Name = "WinterGearVisuals"
	folder.Parent = character
	if activeGear == "Ice Skates" then
		buildSkates(folder)
	else
		buildSkis(folder)
	end
end

local function connectTool(tool)
	if not tool:IsA("Tool") or not CONFIG[tool.Name] or connectedTools[tool] then return end
	connectedTools[tool] = true
	tool.Equipped:Connect(function() setGear(tool.Name) end)
	tool.Unequipped:Connect(function()
		if activeGear == tool.Name then setGear(nil) end
	end)
end

local function scanTools(container)
	for _, child in ipairs(container:GetChildren()) do connectTool(child) end
	container.ChildAdded:Connect(connectTool)
end

local function bindCharacter(newCharacter)
	setGliding(false)
	character = newCharacter
	humanoid = newCharacter:WaitForChild("Humanoid")
	root = newCharacter:WaitForChild("HumanoidRootPart")
	activeGear = nil
	clearVisuals()
	scanTools(newCharacter)
end

scanTools(player:WaitForChild("Backpack"))
if player.Character then bindCharacter(player.Character) end
player.CharacterAdded:Connect(bindCharacter)

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

RunService.Heartbeat:Connect(function(deltaTime)
	local config = activeGear and CONFIG[activeGear]
	if not config or not character or not humanoid or not root or humanoid.SeatPart then
		setGliding(false)
		return
	end

	local state = humanoid:GetState()
	local grounded = state ~= Enum.HumanoidStateType.Freefall
		and state ~= Enum.HumanoidStateType.Jumping
		and config.materials[humanoid.FloorMaterial]
	if not grounded then
		setGliding(false)
		return
	end

	setGliding(true)
	local velocity = root.AssemblyLinearVelocity
	local horizontal = glideVelocity
	local move = humanoid.MoveDirection

	if move.Magnitude > 0.05 then
		horizontal += move.Unit * config.acceleration * deltaTime
	else
		horizontal *= math.exp(-config.drag * deltaTime)
	end

	if config.downhill then
		rayParams.FilterDescendantsInstances = {character}
		local hit = Workspace:Raycast(root.Position, Vector3.new(0, -6, 0), rayParams)
		if hit then
			local gravity = Vector3.new(0, -Workspace.Gravity, 0)
			local slopeForce = gravity - hit.Normal * gravity:Dot(hit.Normal)
			horizontal += Vector3.new(slopeForce.X, 0, slopeForce.Z) * config.downhill * deltaTime
		end
	end

	if horizontal.Magnitude > config.maxSpeed then
		horizontal = horizontal.Unit * config.maxSpeed
	end
	glideVelocity = horizontal
	root.AssemblyLinearVelocity = Vector3.new(horizontal.X, velocity.Y, horizontal.Z)
end)
