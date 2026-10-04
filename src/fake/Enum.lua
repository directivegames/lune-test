-- Imports Lune's Roblox enums into plain tables that environments can clone for isolated mocks.
-- Keep native EnumItem values so equality and Roblox datatype behavior are preserved.
local nativeEnums = require("@lune/roblox").Enum
local enums = {}

for _, nativeType in ipairs(nativeEnums:GetEnums()) do
	local items = {}

	for _, item in ipairs(nativeType:GetEnumItems()) do
		items[item.Name] = item
	end

	-- Native string representations include "Enum.", while registry keys use only the type name.
	local name = string.sub(tostring(nativeType), #"Enum." + 1)
	enums[name] = items
end

return enums
