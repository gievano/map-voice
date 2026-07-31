local Catalog = {}

Catalog.Categories = {"Full Sets", "Clothing", "Hats", "Accessories"}

Catalog.Items = {
	{
		Key = "cozy_pink_sweater",
		DisplayName = "Cozy Pink Winter Sweater",
		MarketplaceName = "୨୧ cozy pink off-shoulder pom winter sweater",
		AssetId = 85203645548628,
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

function Catalog.ValidateSelection(selectedKeys)
	if type(selectedKeys) ~= "table" then
		return {}
	end

	local chosenByType = {}
	for index = 1, math.min(#selectedKeys, #Catalog.Items) do
		local key = selectedKeys[index]
		local item = type(key) == "string" and Catalog.ByKey[key] or nil
		if item then
			chosenByType[item.AccessoryType.Name] = item.Key
		end
	end

	local validated = {}
	for _, item in ipairs(Catalog.Items) do
		if chosenByType[item.AccessoryType.Name] == item.Key then
			table.insert(validated, item.Key)
		end
	end

	return validated
end

function Catalog.BuildDescription(baseDescription, selectedKeys)
	local description = baseDescription:Clone()
	local validated = Catalog.ValidateSelection(selectedKeys)
	local chosenByType = {}

	for _, key in ipairs(validated) do
		local item = Catalog.ByKey[key]
		chosenByType[item.AccessoryType.Name] = item
	end

	local accessories = description:GetAccessories(true)
	local updatedAccessories = {}
	local nextOrder = 0

	for _, accessory in ipairs(accessories) do
		local accessoryType = accessory.AccessoryType
		if accessoryType and not chosenByType[accessoryType.Name] then
			if accessory.Order ~= nil then
				nextOrder += 1
				accessory.Order = nextOrder
			end
			table.insert(updatedAccessories, accessory)
		end
	end

	local layeredSelections = {}
	local rigidSelections = {}
	for _, item in pairs(chosenByType) do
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
