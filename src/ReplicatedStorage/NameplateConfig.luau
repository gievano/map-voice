local NameplateConfig = {}

NameplateConfig.DEFAULT_STYLE = "Default"

NameplateConfig.STYLES = {
	Default = {
		billboardSize = UDim2.fromOffset(230, 54),
		studsOffset = Vector3.new(0, 3.15, 0),
		maxDistance = 70,
	},
	WinterStarlight = {
		billboardSize = UDim2.fromOffset(270, 78),
		studsOffset = Vector3.new(0, 3.35, 0),
		maxDistance = 80,
		title = "WINTER STAR",
	},
}

function NameplateConfig.isValidStyle(styleName)
	return typeof(styleName) == "string" and NameplateConfig.STYLES[styleName] ~= nil
end

function NameplateConfig.getStyle(styleName)
	return NameplateConfig.STYLES[styleName] or NameplateConfig.STYLES[NameplateConfig.DEFAULT_STYLE]
end

return table.freeze(NameplateConfig)
