local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Catalog = require(ReplicatedStorage:WaitForChild("WardrobeCatalog"))
local WardrobeRequest = ReplicatedStorage:WaitForChild("WardrobeRequest")

local gui = playerGui:WaitForChild("WardrobeGui")
local wardrobeButton = gui.WardrobeButton
local backdrop = gui.Backdrop
local panel = gui.MainPanel
local openScale = panel.OpenScale
local header = panel.Header
local content = panel.Content
local previewPanel = content.PreviewPanel
local viewport = previewPanel.AvatarViewport
local previewWorld = viewport.PreviewWorld
local previewStatus = viewport.PreviewStatus
local selectionPanel = content.SelectionPanel
local tabBar = selectionPanel.TabBar
local genderDropdown = selectionPanel.GenderDropdown
local genderToggle = genderDropdown.ToggleButton
local genderMenu = genderDropdown.Menu
local optionsScroll = selectionPanel.OptionsScroll
local optionsGrid = optionsScroll.OptionsGrid
local emptyState = selectionPanel.EmptyState
local footer = panel.Footer
local restoreButton = footer.RestoreButton
local wearButton = footer.WearButton
local statusLabel = footer.StatusLabel

local COLORS = {
	normal = Color3.fromRGB(38, 42, 56),
	selected = Color3.fromRGB(76, 132, 190),
	selectedDark = Color3.fromRGB(48, 92, 138),
	stroke = Color3.fromRGB(80, 80, 100),
	selectedStroke = Color3.fromRGB(130, 195, 255),
	text = Color3.fromRGB(235, 238, 245),
	muted = Color3.fromRGB(155, 165, 185),
	disabled = Color3.fromRGB(63, 66, 77),
	success = Color3.fromRGB(135, 220, 170),
	error = Color3.fromRGB(245, 145, 145),
}

local GENDER_COLORS = {
	button = Color3.fromRGB(54, 50, 76),
	hover = Color3.fromRGB(68, 63, 94),
	selected = Color3.fromRGB(70, 64, 98),
	stroke = Color3.fromRGB(139, 127, 190),
}

local selectedBySlot = {}
local cardsByKey = {}
local activeCategory = "Full Sets"
local activeGender = "Female"
local originalDescription
local originalRigType = Enum.HumanoidRigType.R15
local previewModel
local previewHeight = 5
local previewCenter = Vector3.new(0, 2.5, 0)
local previewBasePivot = CFrame.new()
local previewReady = false
local previewRequestId = 0
local rotationY = 0
local dragging = false
local lastPointerX = 0
local requestBusy = false
local appliedSelectionSignature = ""
local isOpen = false
local poseGuiWasEnabled

panel.Active = true
viewport.Active = true

local previewCamera = Instance.new("Camera")
previewCamera.Name = "PreviewCamera"
previewCamera.FieldOfView = 35
previewCamera.Parent = viewport
viewport.CurrentCamera = previewCamera

local function setStatus(message, tone)
	statusLabel.Text = message or ""
	statusLabel.TextColor3 = tone == "success" and COLORS.success
		or tone == "error" and COLORS.error
		or COLORS.muted
end

local function getSelectedKeys()
	local keys = {}
	for _, item in ipairs(Catalog.Items) do
		local selectionSlot = Catalog.GetSelectionSlot(item)
		if selectedBySlot[selectionSlot] == item.Key then
			table.insert(keys, item.Key)
		end
	end
	return keys
end

local function getSelectionSignature()
	return table.concat(getSelectedKeys(), "|")
end

local function setButtonEnabled(button, enabled, enabledColor)
	button.Active = enabled
	button.Interactable = enabled
	button.AutoButtonColor = enabled
	button.BackgroundColor3 = enabled and enabledColor or COLORS.disabled
	button.TextColor3 = enabled and COLORS.text or COLORS.muted
end

local function updateActions()
	setButtonEnabled(
		wearButton,
		originalDescription ~= nil
			and previewReady
			and getSelectionSignature() ~= appliedSelectionSignature
			and not requestBusy,
		COLORS.selected
	)
	setButtonEnabled(
		restoreButton,
		originalDescription ~= nil and not requestBusy,
		COLORS.normal
	)
	wearButton.Text = requestBusy and "Please wait…" or "Wear Selection"
end

local function clearPreview()
	for _, child in ipairs(previewWorld:GetChildren()) do
		child:Destroy()
	end
	previewModel = nil
end

local function preparePreviewModel(model)
	model.Name = "WardrobePreview"
	local rootPart = model:FindFirstChild("HumanoidRootPart")

	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BaseScript")
			or descendant:IsA("Tool")
			or descendant:IsA("ForceField")
			or descendant:IsA("BillboardGui")
			or descendant:IsA("SurfaceGui") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			-- Anchor only the root. Avatar welds need every other part free so
			-- hair, faces, rigid accessories, and layered clothing can assemble.
			descendant.Anchored = descendant == rootPart
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
		elseif descendant:IsA("Humanoid") then
			descendant.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			descendant.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		end
	end
end

local function rotatePreview()
	if previewModel then
		local rotationAroundCenter = CFrame.new(previewCenter)
			* CFrame.Angles(0, rotationY, 0)
			* CFrame.new(-previewCenter)
		previewModel:PivotTo(rotationAroundCenter * previewBasePivot)
	end
end

local function getBodyBounds(model)
	local minimum = Vector3.new(math.huge, math.huge, math.huge)
	local maximum = Vector3.new(-math.huge, -math.huge, -math.huge)
	local foundBodyPart = false

	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BasePart")
			and descendant.Name ~= "HumanoidRootPart"
			and not descendant:FindFirstAncestorOfClass("Accessory") then
			local halfSize = descendant.Size * 0.5
			local position = descendant.Position
			minimum = Vector3.new(
				math.min(minimum.X, position.X - halfSize.X),
				math.min(minimum.Y, position.Y - halfSize.Y),
				math.min(minimum.Z, position.Z - halfSize.Z)
			)
			maximum = Vector3.new(
				math.max(maximum.X, position.X + halfSize.X),
				math.max(maximum.Y, position.Y + halfSize.Y),
				math.max(maximum.Z, position.Z + halfSize.Z)
			)
			foundBodyPart = true
		end
	end

	if not foundBodyPart then
		return Vector3.new(-2, 0, -1), Vector3.new(2, 6, 1)
	end
	return minimum, maximum
end

local function framePreviewModel(model)
	model:PivotTo(CFrame.new())

	local minimum, maximum = getBodyBounds(model)
	local bodySize = maximum - minimum
	local bodyCenter = (minimum + maximum) * 0.5

	previewHeight = math.max(bodySize.Y, 1)
	previewCenter = Vector3.new(0, previewHeight * 0.5, 0)

	local translation = previewCenter - bodyCenter
	model:PivotTo(CFrame.new(translation) * model:GetPivot())
	previewBasePivot = model:GetPivot()
	rotationY = 0
	rotatePreview()

	local topPadding = math.max(previewHeight * 0.22, 0.8)
	local bottomPadding = math.max(previewHeight * 0.05, 0.2)
	local framedHeight = previewHeight + topPadding + bottomPadding
	local cameraTarget = previewCenter + Vector3.new(
		0,
		(topPadding - bottomPadding) * 0.5,
		0
	)

	local viewportSize = viewport.AbsoluteSize
	local aspectRatio = math.max(viewportSize.X / math.max(viewportSize.Y, 1), 0.5)
	local verticalHalfFov = math.rad(previewCamera.FieldOfView) * 0.5
	local horizontalHalfFov = math.atan(math.tan(verticalHalfFov) * aspectRatio)
	local verticalDistance = (framedHeight * 0.5) / math.tan(verticalHalfFov)
	local horizontalDistance = (math.max(bodySize.X * 0.65, 1.5)) / math.tan(horizontalHalfFov)
	local distance = math.clamp(
		math.max(verticalDistance, horizontalDistance) * 1.05,
		6,
		20
	)

	previewCamera.CFrame = CFrame.lookAt(
		cameraTarget + Vector3.new(0, 0, -distance),
		cameraTarget
	)
end

local function refreshPreview()
	previewRequestId += 1
	local requestId = previewRequestId
	previewReady = false
	updateActions()

	if not originalDescription then
		previewStatus.Text = "Loading your avatar…"
		previewStatus.Visible = true
		return
	end

	previewStatus.Text = "Updating preview…"
	previewStatus.Visible = true
	local description = Catalog.BuildDescription(originalDescription, getSelectedKeys())

	task.spawn(function()
		local success, result = pcall(function()
			return Players:CreateHumanoidModelFromDescriptionAsync(description, originalRigType)
		end)
		description:Destroy()

		if requestId ~= previewRequestId then
			if success and result then
				result:Destroy()
			end
			return
		end

		if not success then
			warn("[WardrobeUI] Preview failed:", result)
			clearPreview()
			previewStatus.Text = "Preview unavailable"
			previewReady = false
			updateActions()
			return
		end

		clearPreview()
		previewModel = result
		preparePreviewModel(previewModel)
		previewModel.Parent = previewWorld

		framePreviewModel(previewModel)

		previewStatus.Visible = false
		previewReady = true
		updateActions()
	end)
end

local function updateCardVisuals()
	for key, card in pairs(cardsByKey) do
		local item = Catalog.ByKey[key]
		local selected = selectedBySlot[Catalog.GetSelectionSlot(item)] == key
		card.BackgroundColor3 = selected and COLORS.selectedDark or COLORS.normal
		card.SelectionStroke.Color = selected and COLORS.selectedStroke or COLORS.stroke
		card.SelectionStroke.Thickness = selected and 2.5 or 1
		card.Checkmark.Visible = selected
	end
end

local function createCard(item, layoutOrder)
	local card = Instance.new("ImageButton")
	card.Name = item.Key
	card.LayoutOrder = layoutOrder
	card.BackgroundColor3 = COLORS.normal
	card.BorderSizePixel = 0
	card.Image = ""
	card.AutoButtonColor = false
	card.ZIndex = 14
	card.Parent = optionsScroll

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 9)
	corner.Parent = card

	local stroke = Instance.new("UIStroke")
	stroke.Name = "SelectionStroke"
	stroke.Color = COLORS.stroke
	stroke.Thickness = 1
	stroke.Parent = card

	local thumbnail = Instance.new("ImageLabel")
	thumbnail.Name = "Thumbnail"
	thumbnail.Position = UDim2.fromOffset(7, 7)
	thumbnail.Size = UDim2.new(1, -14, 0, 105)
	thumbnail.BackgroundColor3 = Color3.fromRGB(24, 27, 37)
	thumbnail.BorderSizePixel = 0
	thumbnail.Image = string.format("rbxthumb://type=Asset&id=%d&w=420&h=420", item.AssetId)
	thumbnail.ScaleType = Enum.ScaleType.Fit
	thumbnail.ZIndex = 15
	thumbnail.Parent = card
	local thumbnailCorner = Instance.new("UICorner")
	thumbnailCorner.CornerRadius = UDim.new(0, 7)
	thumbnailCorner.Parent = thumbnail

	local subtype = Instance.new("TextLabel")
	subtype.Position = UDim2.fromOffset(8, 116)
	subtype.Size = UDim2.new(1, -16, 0, 14)
	subtype.BackgroundTransparency = 1
	subtype.Text = item.Subtype
	subtype.TextColor3 = Color3.fromRGB(145, 190, 235)
	subtype.TextSize = 10
	subtype.Font = Enum.Font.GothamBold
	subtype.TextXAlignment = Enum.TextXAlignment.Left
	subtype.ZIndex = 15
	subtype.Parent = card

	local label = Instance.new("TextLabel")
	label.Position = UDim2.fromOffset(8, 131)
	label.Size = UDim2.new(1, -16, 0, 28)
	label.BackgroundTransparency = 1
	label.Text = item.DisplayName
	label.TextColor3 = COLORS.text
	label.TextSize = 11
	label.Font = Enum.Font.GothamMedium
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.ZIndex = 15
	label.Parent = card

	local checkmark = Instance.new("TextLabel")
	checkmark.Name = "Checkmark"
	checkmark.AnchorPoint = Vector2.new(1, 0)
	checkmark.Position = UDim2.new(1, -10, 0, 10)
	checkmark.Size = UDim2.fromOffset(25, 25)
	checkmark.BackgroundColor3 = COLORS.selected
	checkmark.BorderSizePixel = 0
	checkmark.Text = "✓"
	checkmark.TextColor3 = Color3.new(1, 1, 1)
	checkmark.TextSize = 14
	checkmark.Font = Enum.Font.GothamBold
	checkmark.Visible = false
	checkmark.ZIndex = 16
	checkmark.Parent = card
	local checkCorner = Instance.new("UICorner")
	checkCorner.CornerRadius = UDim.new(1, 0)
	checkCorner.Parent = checkmark

	card.MouseButton1Click:Connect(function()
		if requestBusy then
			return
		end
		local selectionSlot = Catalog.GetSelectionSlot(item)
		if selectedBySlot[selectionSlot] == item.Key then
			selectedBySlot[selectionSlot] = nil
		else
			for existingSlot, existingKey in pairs(selectedBySlot) do
				local existingItem = Catalog.ByKey[existingKey]
				if existingItem and Catalog.ItemsConflict(existingItem, item) then
					selectedBySlot[existingSlot] = nil
				end
			end
			selectedBySlot[selectionSlot] = item.Key
		end
		setStatus("")
		updateCardVisuals()
		refreshPreview()
	end)

	cardsByKey[item.Key] = card
end

local GENDER_ICONS = {
	Female = "🚺",
	Male = "🚹",
	Unisex = "🚻",
}

local function updateGenderFilterVisuals()
	genderToggle.Text = (GENDER_ICONS[activeGender] or "?") .. "  v"
	for _, child in ipairs(genderMenu:GetChildren()) do
		if child:IsA("TextButton") then
			local selected = child:GetAttribute("Gender") == activeGender
			child.BackgroundColor3 = selected and GENDER_COLORS.selected or COLORS.normal
			child.BackgroundTransparency = selected and 0 or 0.25
			child.TextColor3 = selected and COLORS.text or COLORS.muted
		end
	end
end

local function buildCategory(category)
	cardsByKey = {}
	for _, child in ipairs(optionsScroll:GetChildren()) do
		if child ~= optionsGrid then
			child:Destroy()
		end
	end
	optionsScroll.CanvasPosition = Vector2.zero

	local count = 0
	for index, item in ipairs(Catalog.Items) do
		if item.Category == category and item.Gender == activeGender then
			count += 1
			createCard(item, index)
		end
	end

	optionsScroll.Visible = count > 0
	emptyState.Visible = count == 0
	if count == 0 then
		local genderName = string.lower(activeGender)
		if category == "Full Sets" then
			emptyState.Title.Text = "No " .. genderName .. " full sets yet"
			emptyState.Description.Text = "Curated winter looks will appear here."
		else
			emptyState.Title.Text = "No " .. genderName .. " styles yet"
			emptyState.Description.Text = "Winter wardrobe options will appear here."
		end
	end
	updateCardVisuals()
end

local function setGender(gender)
	if not table.find(Catalog.Genders, gender) then
		return
	end
	activeGender = gender
	genderMenu.Visible = false
	updateGenderFilterVisuals()
	buildCategory(activeCategory)
end

local function setCategory(category)
	genderMenu.Visible = false
	activeCategory = category
	for _, child in ipairs(tabBar:GetChildren()) do
		if child:IsA("TextButton") then
			local selected = child:GetAttribute("Category") == category
			child.BackgroundColor3 = selected and COLORS.selected or COLORS.normal
			child.TextColor3 = selected and COLORS.text or COLORS.muted
			local stroke = child:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Color = selected and COLORS.selectedStroke or COLORS.stroke
			end
		end
	end
	buildCategory(category)
end

local function setOpen(nextOpen)
	if isOpen == nextOpen then
		return
	end
	isOpen = nextOpen
	genderMenu.Visible = false

	if isOpen then
		local poseGui = playerGui:FindFirstChild("PoseGui")
		if poseGui then
			poseGuiWasEnabled = poseGui.Enabled
			poseGui.Enabled = false
		end
		backdrop.Visible = true
		panel.Visible = true
		openScale.Scale = 0.94
		TweenService:Create(
			openScale,
			TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{Scale = 1}
		):Play()
	else
		local tween = TweenService:Create(
			openScale,
			TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{Scale = 0.96}
		)
		tween:Play()
		tween.Completed:Once(function()
			if not isOpen then
				panel.Visible = false
				backdrop.Visible = false
				openScale.Scale = 1
				local poseGui = playerGui:FindFirstChild("PoseGui")
				if poseGui and poseGuiWasEnabled ~= nil then
					poseGui.Enabled = poseGuiWasEnabled
				end
				poseGuiWasEnabled = nil
			end
		end)
	end
end

local function pointInside(guiObject, point)
	local position = guiObject.AbsolutePosition
	local size = guiObject.AbsoluteSize
	return point.X >= position.X and point.X <= position.X + size.X
		and point.Y >= position.Y and point.Y <= position.Y + size.Y
end

local function sendRequest(action)
	if requestBusy then
		return
	end
	requestBusy = true
	setStatus(action == "apply" and "Equipping…" or "Restoring…")
	updateActions()

	task.spawn(function()
		local callOk, resultOk, message = pcall(function()
			return WardrobeRequest:InvokeServer(action, getSelectedKeys())
		end)
		requestBusy = false

		if callOk and resultOk then
			setStatus(message, "success")
			if action == "apply" then
				appliedSelectionSignature = getSelectionSignature()
			elseif action == "restore" then
				appliedSelectionSignature = ""
				selectedBySlot = {}
				updateCardVisuals()
				refreshPreview()
			end
		else
			setStatus(callOk and (message or "Wardrobe request failed")
				or "Could not contact the wardrobe service", "error")
		end
		updateActions()
	end)
end

local function captureOriginal(character)
	if originalDescription or not character then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
		or character:WaitForChild("Humanoid", 10)
	if not humanoid then
		previewStatus.Text = "Avatar preview unavailable"
		return
	end
	local success, description = pcall(function()
		return humanoid:GetAppliedDescription()
	end)
	if success then
		originalDescription = description
		originalRigType = humanoid.RigType
		refreshPreview()
	else
		previewStatus.Text = "Avatar preview unavailable"
		warn("[WardrobeUI] Could not capture avatar:", description)
	end
end

wardrobeButton.MouseButton1Click:Connect(function()
	setOpen(not isOpen)
end)
header.CloseButton.MouseButton1Click:Connect(function()
	setOpen(false)
end)
backdrop.InputBegan:Connect(function(input)
	if (input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch)
		and not pointInside(panel, input.Position) then
		setOpen(false)
	end
end)

for _, child in ipairs(tabBar:GetChildren()) do
	if child:IsA("TextButton") then
		child.MouseButton1Click:Connect(function()
			setCategory(child:GetAttribute("Category"))
		end)
	end
end

genderToggle.AutoButtonColor = false
genderToggle.BackgroundColor3 = GENDER_COLORS.button
local genderToggleStroke = genderToggle:FindFirstChildOfClass("UIStroke")
if genderToggleStroke then
	genderToggleStroke.Color = GENDER_COLORS.stroke
end

genderToggle.MouseEnter:Connect(function()
	genderToggle.BackgroundColor3 = GENDER_COLORS.hover
end)
genderToggle.MouseLeave:Connect(function()
	genderToggle.BackgroundColor3 = GENDER_COLORS.button
end)
genderToggle.MouseButton1Click:Connect(function()
	genderMenu.Visible = not genderMenu.Visible
end)

for _, child in ipairs(genderMenu:GetChildren()) do
	if child:IsA("TextButton") then
		child.MouseButton1Click:Connect(function()
			setGender(child:GetAttribute("Gender"))
		end)
	end
end

wearButton.MouseButton1Click:Connect(function()
	if wearButton.Interactable then
		sendRequest("apply")
	end
end)
restoreButton.MouseButton1Click:Connect(function()
	if restoreButton.Interactable then
		sendRequest("restore")
	end
end)

viewport.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		lastPointerX = input.Position.X
	end
end)
viewport.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position.X - lastPointerX
		lastPointerX = input.Position.X
		rotationY += delta * 0.012
		rotatePreview()
	end
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if isOpen
		and genderMenu.Visible
		and (input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch)
		and not pointInside(genderToggle, input.Position)
		and not pointInside(genderMenu, input.Position)
	then
		genderMenu.Visible = false
	end

	if not processed and isOpen and input.KeyCode == Enum.KeyCode.Escape then
		setOpen(false)
	end
end)

player.CharacterAppearanceLoaded:Connect(captureOriginal)
task.defer(function()
	local character = player.Character or player.CharacterAdded:Wait()
	if player:HasAppearanceLoaded() then
		captureOriginal(character)
	end
end)

updateGenderFilterVisuals()
setCategory(activeCategory)
setStatus("")
updateActions()
