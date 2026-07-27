--[[
	EmoteConfig
	Defines available emotes for the emote wheel.
	To add a new emote, just add a new entry to the table below.
	Each emote needs: name (display name), emoji (icon), animId (Roblox animation ID), and key (number key shortcut).
]]

local Emotes = {
	{
		name = "Wave",
		emoji = "👋",
		animId = "rbxassetid://507770239",
		key = Enum.KeyCode.One,
	},
	{
		name = "Point",
		emoji = "👉",
		animId = "rbxassetid://507770453",
		key = Enum.KeyCode.Two,
	},
	{
		name = "Dance",
		emoji = "💃",
		animId = "rbxassetid://507771019",
		key = Enum.KeyCode.Three,
	},
	{
		name = "Laugh",
		emoji = "😂",
		animId = "rbxassetid://507770818",
		key = Enum.KeyCode.Four,
	},
}

return Emotes