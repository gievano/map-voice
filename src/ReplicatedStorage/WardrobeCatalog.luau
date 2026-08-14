local Catalog = {}

Catalog.Categories = {"Full Sets", "Clothing", "Hats", "Accessories"}
Catalog.Genders = {"Female", "Male", "Unisex"}

Catalog.Items = {
	{
		Key = "brown_doll_skirt_bodysuit",
		DisplayName = "Off Shoulder Doll Skirt Outfit",
		MarketplaceName = "🍀Off Shoulder Top & Doll Skirt Outfit (Brown)",
		AssetId = 18760658655,
		Gender = "Female",
		Category = "Full Sets",
		Subtype = "BODYSUIT",
		AccessoryType = Enum.AccessoryType.DressSkirt,
		Layered = true,
		LayerPriority = 1,
		SelectionSlot = "FullSet",
		CoversSlots = {"UpperBody", "LowerBody", "LeftShoe", "RightShoe"},
	},
	{
		Key = "christmas_red_bow_pajama_bodysuit",
		DisplayName = "Christmas Red Bow Pajama Set",
		MarketplaceName = "Christmas Red Bow Pajama Set",
		AssetId = 120775984064701,
		Gender = "Female",
		Category = "Full Sets",
		Subtype = "BODYSUIT",
		AccessoryType = Enum.AccessoryType.Sweater,
		Layered = true,
		LayerPriority = 1,
		SelectionSlot = "FullSet",
		CoversSlots = {"UpperBody", "LowerBody", "LeftShoe", "RightShoe"},
	},
	{
		Key = "cozy_pink_sweater",
		DisplayName = "Cozy Pink Winter Sweater",
		MarketplaceName = "୨୧ cozy pink off-shoulder pom winter sweater",
		AssetId = 85203645548628,
		Gender = "Female",
		Category = "Clothing",
		Subtype = "SWEATER",
		AccessoryType = Enum.AccessoryType.Sweater,
		Layered = true,
		LayerPriority = 3,
	},
	{
		Key = "fluffy_fur_top",
		DisplayName = "Winter Fluffy Fur Top",
		MarketplaceName = "Winter Fluffy Fur Top Black and White",
		AssetId = 95498987302510,
		Gender = "Female",
		Category = "Clothing",
		Subtype = "TOP",
		AccessoryType = Enum.AccessoryType.Shirt,
		Layered = true,
		LayerPriority = 2,
	},
	{
		Key = "christmas_pjs",
		DisplayName = "Winter Christmas PJs",
		MarketplaceName = "Winter Christmas Pjs",
		AssetId = 70946221991986,
		Gender = "Female",
		Category = "Clothing",
		Subtype = "BOTTOM",
		AccessoryType = Enum.AccessoryType.Pants,
		Layered = true,
		LayerPriority = 1,
	},
	{
		Key = "knit_sweater_beige",
		DisplayName = "Knit Sweater - Beige",
		MarketplaceName = "Knit Sweater - Beige",
		AssetId = 6984769289,
		Gender = "Male",
		Category = "Clothing",
		Subtype = "SWEATER",
		AccessoryType = Enum.AccessoryType.Sweater,
		Layered = true,
		LayerPriority = 3,
	},
	{
		Key = "black_turtle_neck",
		DisplayName = "Black Turtle Neck",
		MarketplaceName = "Black Turtle Neck",
		AssetId = 9342223077,
		Gender = "Male",
		Category = "Clothing",
		Subtype = "SWEATER",
		AccessoryType = Enum.AccessoryType.Sweater,
		Layered = true,
		LayerPriority = 3,
	},
	{
		Key = "black_puffer_jacket_fur_hood",
		DisplayName = "Black Puffer Jacket",
		MarketplaceName = "Black Puffer Jacket w/ Fur Hood",
		AssetId = 111591828164630,
		Gender = "Male",
		Category = "Clothing",
		Subtype = "TOP",
		AccessoryType = Enum.AccessoryType.Shirt,
		Layered = true,
		LayerPriority = 2,
	},
	{
		Key = "tactical_winter_jacket_blue",
		DisplayName = "Tactical Winter Jacket",
		MarketplaceName = "Tactical Winter Jacket (Blue)",
		AssetId = 120841246094327,
		Gender = "Male",
		Category = "Clothing",
		Subtype = "TOP",
		AccessoryType = Enum.AccessoryType.Shirt,
		Layered = true,
		LayerPriority = 2,
	},
	{
		Key = "y2k_plaid_flannel_green_white",
		DisplayName = "Layered Plaid Flannel",
		MarketplaceName = "Y2K Layered Plaid Flannel Shirt (Green/White)",
		AssetId = 94270768195093,
		Gender = "Male",
		Category = "Clothing",
		Subtype = "TOP",
		AccessoryType = Enum.AccessoryType.Shirt,
		Layered = true,
		LayerPriority = 2,
	},
	{
		Key = "revenge_graphic_jacket_grey",
		DisplayName = "Revenge Graphic Jacket",
		MarketplaceName = "Revenge Graphic Jacket (Grey)",
		AssetId = 80293046167027,
		Gender = "Male",
		Category = "Clothing",
		Subtype = "TOP",
		AccessoryType = Enum.AccessoryType.Shirt,
		Layered = true,
		LayerPriority = 2,
	},
	{
		Key = "basic_pjs_black_shoes",
		DisplayName = "Basic PJs with Black Shoes",
		MarketplaceName = "Basic Pjs w/ Black Shoes",
		AssetId = 84646291272127,
		Gender = "Male",
		Category = "Clothing",
		Subtype = "BOTTOM",
		AccessoryType = Enum.AccessoryType.Pants,
		Layered = true,
		LayerPriority = 1,
	},
	{
		Key = "white_winter_beanie",
		DisplayName = "White Winter Beanie",
		MarketplaceName = "White Winter Beanie",
		AssetId = 107838990570334,
		Gender = "Female",
		Category = "Hats",
		Subtype = "HAT",
		AccessoryType = Enum.AccessoryType.Hat,
		Layered = false,
	},
	{
		Key = "white_scarf",
		DisplayName = "White Scarf",
		MarketplaceName = "White Scarf",
		AssetId = 78864064562447,
		Gender = "Female",
		Category = "Accessories",
		Subtype = "NECK",
		AccessoryType = Enum.AccessoryType.Neck,
		Layered = false,
	},
	{
		Key = "winter_cloak",
		DisplayName = "Winter Cloak",
		MarketplaceName = "Winter Cloak",
		AssetId = 5944082134,
		Gender = "Female",
		Category = "Accessories",
		Subtype = "BACK",
		AccessoryType = Enum.AccessoryType.Back,
		Layered = false,
	},
	{
		Key = "white_fur_shawl",
		DisplayName = "White Fur Shawl",
		MarketplaceName = "White winter fur shawl with bow",
		AssetId = 101385592888048,
		Gender = "Female",
		Category = "Accessories",
		Subtype = "SHOULDER",
		AccessoryType = Enum.AccessoryType.Shoulder,
		Layered = false,
	},
}

Catalog.ByKey = {}
for _, item in ipairs(Catalog.Items) do
	Catalog.ByKey[item.Key] = item
end

local SELECTION_SLOT_BY_ACCESSORY_TYPE = {
	TShirt = "UpperBody",
	Shirt = "UpperBody",
	Sweater = "UpperBody",
	Jacket = "UpperBody",
	Pants = "LowerBody",
	Shorts = "LowerBody",
	DressSkirt = "LowerBody",
}

function Catalog.GetSelectionSlotForAccessoryType(accessoryType)
	return SELECTION_SLOT_BY_ACCESSORY_TYPE[accessoryType.Name] or accessoryType.Name
end

function Catalog.GetSelectionSlot(item)
	return item.SelectionSlot
		or Catalog.GetSelectionSlotForAccessoryType(item.AccessoryType)
end

function Catalog.GetCoverageSlots(item)
	local coverage = {
		[Catalog.GetSelectionSlot(item)] = true,
	}
	for _, slot in ipairs(item.CoversSlots or {}) do
		coverage[slot] = true
	end
	return coverage
end

function Catalog.ItemsConflict(leftItem, rightItem)
	local leftCoverage = Catalog.GetCoverageSlots(leftItem)
	local rightCoverage = Catalog.GetCoverageSlots(rightItem)
	for slot in pairs(leftCoverage) do
		if rightCoverage[slot] then
			return true
		end
	end
	return false
end

function Catalog.ValidateSelection(selectedKeys)
	if type(selectedKeys) ~= "table" then
		return {}
	end

	local chosenBySlot = {}
	for index = 1, math.min(#selectedKeys, #Catalog.Items) do
		local key = selectedKeys[index]
		local item = type(key) == "string" and Catalog.ByKey[key] or nil
		if item then
			for existingSlot, existingKey in pairs(chosenBySlot) do
				local existingItem = Catalog.ByKey[existingKey]
				if existingItem and Catalog.ItemsConflict(existingItem, item) then
					chosenBySlot[existingSlot] = nil
				end
			end
			chosenBySlot[Catalog.GetSelectionSlot(item)] = item.Key
		end
	end

	local validated = {}
	for _, item in ipairs(Catalog.Items) do
		if chosenBySlot[Catalog.GetSelectionSlot(item)] == item.Key then
			table.insert(validated, item.Key)
		end
	end

	return validated
end

function Catalog.BuildDescription(baseDescription, selectedKeys)
	local description = baseDescription:Clone()
	local validated = Catalog.ValidateSelection(selectedKeys)
	local chosenBySlot = {}

	for _, key in ipairs(validated) do
		local item = Catalog.ByKey[key]
		chosenBySlot[Catalog.GetSelectionSlot(item)] = item
	end

	local occupiedSlots = {}
	for _, item in pairs(chosenBySlot) do
		for slot in pairs(Catalog.GetCoverageSlots(item)) do
			occupiedSlots[slot] = true
		end
	end

	if occupiedSlots.UpperBody then
		description.Shirt = 0
		description.GraphicTShirt = 0
	end
	if occupiedSlots.LowerBody then
		description.Pants = 0
	end

	local accessories = description:GetAccessories(true)
	local updatedAccessories = {}
	local nextOrder = 0

	for _, accessory in ipairs(accessories) do
		local accessoryType = accessory.AccessoryType
		local selectionSlot = accessoryType
			and Catalog.GetSelectionSlotForAccessoryType(accessoryType)
		if selectionSlot and not occupiedSlots[selectionSlot] then
			if accessory.Order ~= nil then
				nextOrder += 1
				accessory.Order = nextOrder
			end
			table.insert(updatedAccessories, accessory)
		end
	end

	local layeredSelections = {}
	local rigidSelections = {}
	for _, item in pairs(chosenBySlot) do
		if item.Layered then
			table.insert(layeredSelections, item)
		else
			table.insert(rigidSelections, item)
		end
	end

	table.sort(layeredSelections, function(left, right)
		return left.LayerPriority < right.LayerPriority
	end)
	table.sort(rigidSelections, function(left, right)
		return left.Key < right.Key
	end)

	for _, item in ipairs(layeredSelections) do
		nextOrder += 1
		table.insert(updatedAccessories, {
			AssetId = item.AssetId,
			AccessoryType = item.AccessoryType,
			Order = nextOrder,
			IsLayered = true,
		})
	end

	for _, item in ipairs(rigidSelections) do
		table.insert(updatedAccessories, {
			AssetId = item.AssetId,
			AccessoryType = item.AccessoryType,
		})
	end

	description:SetAccessories(updatedAccessories, true)
	return description
end

return Catalog
