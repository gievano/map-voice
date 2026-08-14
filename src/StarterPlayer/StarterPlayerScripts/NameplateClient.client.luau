local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local NameplateConfig = require(ReplicatedStorage:WaitForChild("NameplateConfig"))

local NAMEPLATE_NAME = "CustomNameplate"
local REFERENCE_DISTANCE = 18
local MIN_DISTANCE_SCALE = 0.42
local DISTANCE_SCALE_EXPONENT = 0.55
local MIN_VERTICAL_OFFSET = 1.5
local MAX_VERTICAL_OFFSET = 2.55
local VERTICAL_OFFSET_BASE = 1.32
local VERTICAL_OFFSET_PER_STUD = 0.01

local activeNameplates = {}
local playerConnections = {}

local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

local function createTextLabel(parent, properties)
	local label = Instance.new("TextLabel")
	label.Name = properties.name
	label.BackgroundTransparency = 1
	label.Position = properties.position
	label.Size = properties.size
	label.Font = properties.font
	label.Text = properties.text
	label.TextColor3 = properties.color
	label.TextSize = properties.textSize
	label.TextStrokeColor3 = properties.strokeColor or Color3.fromRGB(8, 12, 22)
	label.TextStrokeTransparency = properties.strokeTransparency
	label.TextXAlignment = properties.alignment or Enum.TextXAlignment.Center
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Parent = parent
	return label
end

local function createBillboard(head, style)
	local billboard = Instance.new("BillboardGui")
	billboard.Name = NAMEPLATE_NAME
	billboard.Adornee = head
	billboard.AlwaysOnTop = true
	billboard.LightInfluence = 0
	billboard.MaxDistance = style.maxDistance
	billboard.Size = style.billboardSize
	billboard.StudsOffsetWorldSpace = Vector3.new(
		style.studsOffset.X,
		MIN_VERTICAL_OFFSET,
		style.studsOffset.Z
	)
	billboard.Parent = head

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.AnchorPoint = Vector2.new(0.5, 0.5)
	content.BackgroundTransparency = 1
	content.Position = UDim2.fromScale(0.5, 0.5)
	content.Size = UDim2.fromScale(1, 1)
	content.Parent = billboard

	local distanceScale = Instance.new("UIScale")
	distanceScale.Name = "DistanceScale"
	distanceScale.Scale = 1
	distanceScale.Parent = content

	return billboard, content, distanceScale
end

local function renderDefault(player, billboard)
	local nameBar = Instance.new("Frame")
	nameBar.Name = "NameBar"
	nameBar.AnchorPoint = Vector2.new(0.5, 0)
	nameBar.AutomaticSize = Enum.AutomaticSize.X
	nameBar.BackgroundColor3 = Color3.fromRGB(226, 242, 248)
	nameBar.BackgroundTransparency = 0.06
	nameBar.BorderSizePixel = 0
	nameBar.Position = UDim2.new(0.5, 0, 0, 2)
	nameBar.Size = UDim2.fromOffset(0, 30)
	nameBar.Parent = billboard
	addCorner(nameBar, 7)

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = nameBar

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Parent = nameBar

	local fillGradient = Instance.new("UIGradient")
	fillGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(239, 250, 253)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(203, 230, 240)),
	})
	fillGradient.Rotation = 90
	fillGradient.Parent = nameBar

	local border = Instance.new("UIStroke")
	border.Name = "Border"
	border.Color = Color3.fromRGB(145, 197, 216)
	border.Thickness = 1.2
	border.Transparency = 0.16
	border.Parent = nameBar

	local displayName = createTextLabel(nameBar, {
		name = "DisplayName",
		position = UDim2.fromScale(0, 0),
		size = UDim2.fromOffset(0, 30),
		font = Enum.Font.GothamBold,
		text = player.DisplayName,
		color = Color3.fromRGB(29, 52, 67),
		textSize = 17,
		strokeTransparency = 1,
	})
	displayName.AutomaticSize = Enum.AutomaticSize.X

	createTextLabel(billboard, {
		name = "Username",
		position = UDim2.fromOffset(0, 34),
		size = UDim2.new(1, 0, 0, 16),
		font = Enum.Font.Gotham,
		text = "@" .. player.Name,
		color = Color3.fromRGB(46, 73, 91),
		textSize = 11,
		strokeColor = Color3.fromRGB(230, 247, 251),
		strokeTransparency = 0.25,
	})
end

local function renderWinterStarlight(player, billboard)
	local nameBar = Instance.new("Frame")
	nameBar.Name = "NameBar"
	nameBar.AnchorPoint = Vector2.new(0.5, 0)
	nameBar.AutomaticSize = Enum.AutomaticSize.X
	nameBar.BackgroundColor3 = Color3.fromRGB(225, 242, 250)
	nameBar.BackgroundTransparency = 0.04
	nameBar.BorderSizePixel = 0
	nameBar.Position = UDim2.new(0.5, 0, 0, 4)
	nameBar.Size = UDim2.fromOffset(0, 34)
	nameBar.Parent = billboard
	addCorner(nameBar, 8)

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 8)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = nameBar

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0, 2)
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Parent = nameBar

	local fillGradient = Instance.new("UIGradient")
	fillGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 252, 255)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(215, 236, 249)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 224, 249)),
	})
	fillGradient.Rotation = 8
	fillGradient.Parent = nameBar

	local border = Instance.new("UIStroke")
	border.Name = "StarlightBorder"
	border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	border.Color = Color3.new(1, 1, 1)
	border.Thickness = 1.6
	border.Transparency = 0.06
	border.Parent = nameBar

	local borderGradient = Instance.new("UIGradient")
	borderGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(91, 176, 214)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(151, 122, 210)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(84, 190, 178)),
	})
	borderGradient.Offset = Vector2.new(-1, 0)
	borderGradient.Parent = border

	createTextLabel(nameBar, {
		name = "Star",
		position = UDim2.fromScale(0, 0),
		size = UDim2.fromOffset(24, 34),
		font = Enum.Font.GothamBold,
		text = utf8.char(0x2726),
		color = Color3.fromRGB(62, 132, 173),
		textSize = 20,
		strokeTransparency = 1,
	})

	local displayName = createTextLabel(nameBar, {
		name = "DisplayName",
		position = UDim2.fromScale(0, 0),
		size = UDim2.fromOffset(0, 34),
		font = Enum.Font.GothamBold,
		text = player.DisplayName,
		color = Color3.fromRGB(30, 49, 74),
		textSize = 17,
		strokeTransparency = 1,
		alignment = Enum.TextXAlignment.Left,
	})
	displayName.AutomaticSize = Enum.AutomaticSize.X

	createTextLabel(billboard, {
		name = "Username",
		position = UDim2.fromOffset(0, 41),
		size = UDim2.new(1, 0, 0, 17),
		font = Enum.Font.Gotham,
		text = "@" .. player.Name,
		color = Color3.fromRGB(48, 73, 99),
		textSize = 11,
		strokeColor = Color3.fromRGB(232, 247, 252),
		strokeTransparency = 0.22,
	})

	local shimmerInfo = TweenInfo.new(2.8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true)
	TweenService:Create(borderGradient, shimmerInfo, {Offset = Vector2.new(1, 0)}):Play()
end

local function renderNameplate(player, character)
	local head = character:WaitForChild("Head", 10)
	if not head or player.Parent ~= Players then
		return
	end

	local existing = head:FindFirstChild(NAMEPLATE_NAME)
	if existing then
		existing:Destroy()
	end

	local styleName = player:GetAttribute("NameplateStyle")
	if not NameplateConfig.isValidStyle(styleName) then
		styleName = NameplateConfig.DEFAULT_STYLE
	end

	local style = NameplateConfig.getStyle(styleName)
	local billboard, content, distanceScale = createBillboard(head, style)
	if styleName == "WinterStarlight" then
		renderWinterStarlight(player, content)
	else
		renderDefault(player, content)
	end

	activeNameplates[player] = {
		billboard = billboard,
		head = head,
		distanceScale = distanceScale,
		currentScale = 1,
		currentOffset = MIN_VERTICAL_OFFSET,
		offsetX = style.studsOffset.X,
		offsetZ = style.studsOffset.Z,
	}
end

local function watchPlayer(player)
	local connections = {}

	table.insert(connections, player.CharacterAdded:Connect(function(character)
		renderNameplate(player, character)
	end))

	table.insert(connections, player:GetAttributeChangedSignal("NameplateStyle"):Connect(function()
		if player.Character then
			renderNameplate(player, player.Character)
		end
	end))

	playerConnections[player] = connections
	if player.Character then
		task.defer(renderNameplate, player, player.Character)
	end
end

local function stopWatchingPlayer(player)
	local connections = playerConnections[player]
	if connections then
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		playerConnections[player] = nil
	end
	activeNameplates[player] = nil
end

RunService.RenderStepped:Connect(function(deltaTime)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local cameraPosition = camera.CFrame.Position
	local blend = 1 - math.exp(-deltaTime * 12)

	for player, state in pairs(activeNameplates) do
		if not state.billboard.Parent or not state.head.Parent then
			activeNameplates[player] = nil
			continue
		end

		local distance = (cameraPosition - state.head.Position).Magnitude
		local targetScale = math.clamp(
			(REFERENCE_DISTANCE / math.max(distance, REFERENCE_DISTANCE)) ^ DISTANCE_SCALE_EXPONENT,
			MIN_DISTANCE_SCALE,
			1
		)
		local targetOffset = math.clamp(
			VERTICAL_OFFSET_BASE + distance * VERTICAL_OFFSET_PER_STUD,
			MIN_VERTICAL_OFFSET,
			MAX_VERTICAL_OFFSET
		)

		state.currentScale += (targetScale - state.currentScale) * blend
		state.currentOffset += (targetOffset - state.currentOffset) * blend

		if math.abs(state.distanceScale.Scale - state.currentScale) >= 0.001 then
			state.distanceScale.Scale = state.currentScale
		end
		if math.abs(state.billboard.StudsOffsetWorldSpace.Y - state.currentOffset) >= 0.001 then
			state.billboard.StudsOffsetWorldSpace = Vector3.new(
				state.offsetX,
				state.currentOffset,
				state.offsetZ
			)
		end
	end
end)

for _, player in ipairs(Players:GetPlayers()) do
	watchPlayer(player)
end
Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(stopWatchingPlayer)
